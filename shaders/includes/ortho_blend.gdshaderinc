#ifndef ORTHO_BLEND_INCLUDED
#define ORTHO_BLEND_INCLUDED
#include "common.gdshaderinc"

// distance from the camera to the gameplay plane, where the ortho and perspective projections have the same size
global uniform float CameraDistance = 5.4;
global uniform float OrthoBlendMinimum : hint_range(0.0, 1.0) = 0.7;
global uniform bool OrthoBlendEnabled = true;

uniform float ortho_blend : hint_range(0.0, 1.0) = 0;

// Blends the horizontal (camera right) axis of a perspective projection to orthographic.
// Ortho clip x == perspective clip x * depth / CameraDistance, and depth == clip w on a perspective projection.
#define COMPUTE_VERTEX_ORTHO_BLEND_POSITION \
    POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)); \
    POSITION.x *= mix(1.0, POSITION.w / CameraDistance, max(ortho_blend, OrthoBlendMinimum));

#define APPLY_VERTEX_ORTHO_BLEND \
    if (IN_SHADOW_PASS || !OrthoBlendEnabled) { COMPUTE_VERTEX_POSITION } else { COMPUTE_VERTEX_ORTHO_BLEND_POSITION }
#endif
