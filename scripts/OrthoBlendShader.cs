#pragma warning disable S3218
// ReSharper disable MemberHidesStaticFromOuterClass

public static class OrthoBlendShader
{
    public static class ParamNames
    {
        public static readonly StringName Enabled = "OrthoBlendEnabled";
        public static readonly StringName Minimum = "OrthoBlendMinimum";
    }

    public static bool Enabled
    {
        get => GlobalShader.Get<bool>(ParamNames.Enabled);
        set => GlobalShader.Set(ParamNames.Enabled, value);
    }

    public static float Minimum
    {
        get => GlobalShader.Get<float>(ParamNames.Minimum);
        set => GlobalShader.Set(ParamNames.Minimum, value);
    }

    public static void Toggle() => GlobalShader.Toggle(ParamNames.Enabled);
}
