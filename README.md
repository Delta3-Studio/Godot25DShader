# Godot 2.5 Shaders

> Usage sample for https://godotshaders.com/shader/orthographic-blending-wip

## Ortho Blending
Prevent perspective from warping models near the screen edges

**Parameters:**
- _global **bool**_ `DepthBiasEnabled`: enables or disables the effect globally
- _global **float**_ `CameraDistance`: distance from the camera to the gameplay plane, where the ortho and perspective projections have the same size
- _global **float (0..1)**_ `OrthoBlendMinimum`: the minimum blending allowed
- _**ortho_blend (0..1)**_ `depth_bias`: the amount of blending applied

## Depth Bias
Depth sorting for 3D objects

**Parameters:**
- _global **bool**_ `DepthBiasEnabled`: enables or disables the effect globally
- _instance **float**_ `depth_bias`: sets the bias value in meters
