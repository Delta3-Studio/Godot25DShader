#pragma warning disable S3218
// ReSharper disable MemberHidesStaticFromOuterClass

using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

public static class DepthShader
{
    public static class ParamNames
    {
        public static readonly StringName Enabled = "DepthBiasEnabled";
        public static readonly StringName Value = "depth_bias";
    }

    public static bool Enabled
    {
        get => GlobalShader.Get<bool>(ParamNames.Enabled);
        set => GlobalShader.Set(ParamNames.Enabled, value);
    }

    public static void Toggle() => GlobalShader.Toggle(ParamNames.Enabled);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    static void SetInstanceParam(GeometryInstance3D geometry, Variant bias) =>
        geometry.SetInstanceShaderParameter(ParamNames.Value, bias);

    public static void SetBias(GeometryInstance3D geometry, float bias) => SetInstanceParam(geometry, bias);

    public static void SetBias(ReadOnlySpan<GeometryInstance3D> geometries, float bias)
    {
        Variant depthBias = bias;
        ref var current = ref MemoryMarshal.GetReference(geometries);
        ref var limit = ref Unsafe.Add(ref current, geometries.Length);
        while (Unsafe.IsAddressLessThan(ref current, ref limit))
        {
            SetInstanceParam(current, depthBias);
            current = ref Unsafe.Add(ref current, 1);
        }
    }
}
