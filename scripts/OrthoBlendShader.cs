#pragma warning disable S3218
// ReSharper disable MemberHidesStaticFromOuterClass

public static class OrthoBlendShader
{
    public static class ParamNames
    {
        public static readonly StringName Enabled = "OrthoBlendEnabled";
        public static readonly StringName CameraDistance = "CameraDistance";
        public static readonly StringName Minimum = "OrthoBlendMinimum";
    }

    public static bool Enabled
    {
        get => GlobalShader.Get<bool>(ParamNames.Enabled);
        set => GlobalShader.Set(ParamNames.Enabled, value);
    }

    public static float CameraDistance
    {
        get => GlobalShader.Get<float>(ParamNames.CameraDistance);
        set
        {
            value = Mathf.Abs(value);
            if (!Mathf.IsEqualApprox(CameraDistance, value))
                GlobalShader.Set(ParamNames.CameraDistance, value);
        }
    }

    public static float Minimum
    {
        get => GlobalShader.Get<float>(ParamNames.Minimum);
        set => GlobalShader.Set(ParamNames.Minimum, value);
    }

    public static void Toggle() => GlobalShader.Toggle(ParamNames.Enabled);
    public static void Init() => CameraDistance = FrameBoxesSettings.Camera.Distance;
}
