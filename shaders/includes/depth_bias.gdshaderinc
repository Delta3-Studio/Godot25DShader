#ifndef DEPTH_BIAS_INCLUDED
#define DEPTH_BIAS_INCLUDED
#include "common.gdshaderinc"

#ifndef DEPTH_EPSILON
#define DEPTH_EPSILON 1e-5
#endif

#ifndef DEPTH_INSTANCE_INDEX
#define DEPTH_INSTANCE_INDEX 0
#endif

global uniform bool DepthBiasEnabled = true;

// view space offset in meters, positive moves toward the camera (only the depth changes, not the screen position)
instance uniform float depth_bias : hint_range(-5.0, 5.0, 0.001), instance_index(DEPTH_INSTANCE_INDEX) = 0.0;

void applyDepthBias(inout vec4 position, mat4 projection)
{
    // w <= 0: behind the camera (clipped anyway, and the clamp range would be invalid)
    if (!DepthBiasEnabled || depth_bias == 0.0 || position.w <= 0.0) return;

    // view space depth of the vertex (perspective: from w, precise; orthographic: from z)
    bool perspective = projection[2][3] != 0.0;
    float view_z = perspective
        ? (position.w - projection[3][3]) / projection[2][3]
        : (position.z - projection[3][2]) / projection[2][2];

    // project the depth offset (view z grows toward the camera), keeping the screen position (x, y, w)
    float biased_view_z = min(view_z + depth_bias, -DEPTH_EPSILON);
    float biased_clip_z = projection[2][2] * biased_view_z + projection[3][2];
    float biased_clip_w = projection[2][3] * biased_view_z + projection[3][3];
    float biased_z = biased_clip_z / biased_clip_w * position.w;
    float limit = DEPTH_EPSILON * position.w;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    position.z = clamp(biased_z, -position.w + limit, position.w - limit);
#else
    position.z = clamp(biased_z, limit, position.w - limit);
#endif
}

// View space z (negative) of a depth buffer sample without this instance's depth bias.
// Screen space effects (e.g. edge detection) read the biased depth, which changes their depth deltas:
// the raw depth is non-linear, so a view space offset scales its differences.
float getUnbiasedViewZ(vec2 screen_uv, float raw_depth, mat4 inv_projection)
{
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    raw_depth = raw_depth * 2.0 - 1.0;
#endif
    vec4 view = inv_projection * vec4(screen_uv * 2.0 - 1.0, raw_depth, 1.0);
    float view_z = view.z / view.w;
    return DepthBiasEnabled ? view_z - depth_bias : view_z;
}

// Depth buffer value of a view space z
float getRawDepth(float view_z, mat4 projection)
{
    float clip_z = projection[2][2] * view_z + projection[3][2];
    float clip_w = projection[2][3] * view_z + projection[3][3];
    float ndc_z = clip_z / clip_w;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    return ndc_z * 0.5 + 0.5;
#else
    return ndc_z;
#endif
}

#define APPLY_VERTEX_DEPTH_BIAS \
    if (!IN_SHADOW_PASS) { applyDepthBias(POSITION, PROJECTION_MATRIX); }

#undef DEPTH_EPSILON
#undef DEPTH_INSTANCE_INDEX
#endif
