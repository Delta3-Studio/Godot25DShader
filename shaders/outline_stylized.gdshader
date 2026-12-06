shader_type spatial;
render_mode unshaded;

// pixel sampling radius
uniform float scale = 1.0;

// outline dilation after computation
uniform float outline_spread = 1.0;

uniform vec4 _Color : source_color = vec4(0.0, 1.0, 0.0, 1.0);

uniform float _DepthNormalThreshold = 0.1;
uniform float _DepthNormalThresholdScale = 3.;
uniform float _DepthThreshold = 1.5;
uniform float _NormalThreshold = 2.0;

// Compare view-space (linear) depth instead of the raw buffer value: keeps the outline thickness stable with
// distance, but _DepthThreshold must be re-tuned when enabling it.
uniform bool linear_depth = false;

uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_linear, repeat_disable;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, filter_linear, repeat_disable;

#include "includes/depth_bias.gdshaderinc"
#include "includes/ortho_blend.gdshaderinc"

void vertex() {
    APPLY_VERTEX_ORTHO_BLEND
    APPLY_VERTEX_DEPTH_BIAS
}

// Depth without this instance's depth bias, so the thresholds don't change with the bias
float read_depth(vec2 uv, mat4 projection, mat4 inv_projection) {
    float view_z = getUnbiasedViewZ(uv, texture(DEPTH_TEXTURE, uv).r, inv_projection);
    return linear_depth ? -view_z : getRawDepth(view_z, projection);
}

void fragment() {
    float half_scale_floor = floor(scale * 0.5);
    float half_scale_ceil = ceil(scale * 0.5);
    vec2 texel_size = 1.0 / VIEWPORT_SIZE;

    // Compute UV coordinates
    vec2 bottom_left_uv  = SCREEN_UV - texel_size * half_scale_floor;
    vec2 top_right_uv    = SCREEN_UV + texel_size * half_scale_ceil;
    vec2 bottom_right_uv = SCREEN_UV + vec2(texel_size.x * half_scale_ceil, -texel_size.y * half_scale_floor);
    vec2 top_left_uv     = SCREEN_UV + vec2(-texel_size.x * half_scale_floor, texel_size.y * half_scale_ceil);

    // Normals
    vec3 normal0 = texture(normal_roughness_texture, bottom_left_uv).rgb;
    vec3 normal1 = texture(normal_roughness_texture, top_right_uv).rgb;
    vec3 normal2 = texture(normal_roughness_texture, bottom_right_uv).rgb;
    vec3 normal3 = texture(normal_roughness_texture, top_left_uv).rgb;

    // Depth
    float depth0 = read_depth(bottom_left_uv, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
    float depth1 = read_depth(top_right_uv, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
    float depth2 = read_depth(bottom_right_uv, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
    float depth3 = read_depth(top_left_uv, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);

    vec3 viewNormal = normal0 * 2. - 1.;
    float NdotV = 1. - dot(viewNormal, VIEW);

    // Return a value in the 0...1 range depending on where NdotV lies
    // between _DepthNormalThreshold and 1.
    float normalThreshold01 = clamp((NdotV - _DepthNormalThreshold) / (1. - _DepthNormalThreshold), 0.0, 1.0);
    // Scale the threshold, and add 1 so that it is in the range of 1..._NormalThresholdScale + 1.
    float normalThreshold = normalThreshold01 * _DepthNormalThresholdScale + 1.;

    float depthThreshold = _DepthThreshold * depth0 * normalThreshold;

    float edgeDepth = length(vec2(depth1 - depth0, depth3 - depth2)) * 100.;
    edgeDepth = float(edgeDepth > depthThreshold);

    vec3 normalFiniteDifference0 = normal1 - normal0;
    vec3 normalFiniteDifference1 = normal3 - normal2;

    float edgeNormal = sqrt(dot(normalFiniteDifference0, normalFiniteDifference0) + dot(normalFiniteDifference1, normalFiniteDifference1));
    edgeNormal = float(edgeNormal > _NormalThreshold);

    float dilated_edge = max(edgeDepth, edgeNormal);

    if (dilated_edge < 1.0) {
        vec2 spread = texel_size * outline_spread;
        vec2 offsets[4] = vec2[](
            vec2(spread.x, 0.0),
            vec2(-spread.x, 0.0),
            vec2(0.0, spread.y),
            vec2(0.0, -spread.y)
        );

        for (int i = 0; i < 4; i++) {
            vec2 offset_uv = SCREEN_UV + offsets[i];
            float depth_n = read_depth(offset_uv, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
            vec3 normal_n = texture(normal_roughness_texture, offset_uv).rgb;
            float edge_depth_n = float(abs(depth_n - depth0) * 100.0 > _DepthThreshold);
            float edge_normal_n = float(length(normal_n - normal0) > _NormalThreshold);
            dilated_edge = max(dilated_edge, max(edge_depth_n, edge_normal_n));
        }
    }

    ALBEDO = _Color.rgb;
    ALPHA = _Color.a * dilated_edge;
}
