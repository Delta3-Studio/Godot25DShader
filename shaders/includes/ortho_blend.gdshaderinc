#ifndef ORTHO_BLEND_INCLUDED
#define ORTHO_BLEND_INCLUDED
#include "common.gdshaderinc"

global uniform float OrthoBlendMinimum : hint_range(0.0, 1.0) = 0.7;
global uniform bool OrthoBlendEnabled = true;

uniform float ortho_blend : hint_range(0.0, 1.0) = 0;

// Gameplay plane (world z = 0): where the ortho and perspective projections have the same size
#ifndef ORTHO_PLANE_Z
#define ORTHO_PLANE_Z 0.0
#endif

// Depth from the camera to the gameplay plane along the view direction (works for any camera, e.g. the editor's).
// Built-ins: a macro, shader functions can't read them. The max avoids the division by zero of a camera
// parallel to the plane (no meaningful blend there anyway).
#define ORTHO_PLANE_DEPTH \
    (abs(CAMERA_POSITION_WORLD.z - ORTHO_PLANE_Z) / max(abs(CAMERA_DIRECTION_WORLD.z), 1e-4))

// Blends the horizontal (camera right) axis of a perspective projection to orthographic.
// Ortho clip x == perspective clip x * depth / plane depth, and depth == clip w on a perspective projection.
#define COMPUTE_VERTEX_ORTHO_BLEND_POSITION \
    POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)); \
    POSITION.x *= mix(1.0, POSITION.w / ORTHO_PLANE_DEPTH, max(ortho_blend, OrthoBlendMinimum));

#define APPLY_VERTEX_ORTHO_BLEND \
    if (IN_SHADOW_PASS || !OrthoBlendEnabled) { COMPUTE_VERTEX_POSITION } else { COMPUTE_VERTEX_ORTHO_BLEND_POSITION }
#endif
