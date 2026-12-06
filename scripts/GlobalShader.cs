using JetBrains.Annotations;

public static class GlobalShader
{
    // cached: RenderingServer.GlobalShaderParameterGet is editor only (errors at runtime)
    static readonly Dictionary<StringName, Variant> _values = [];

    [PublicAPI]
    public static void Set(StringName name, Variant value)
    {
        RenderingServer.GlobalShaderParameterSet(name, value);
        if (!Engine.IsEditorHint())
            _values[name] = value;
    }

    [PublicAPI]
    public static T Get<[MustBeVariant] T>(StringName name) => Get(name).As<T>();

    [PublicAPI]
    public static Variant Get(StringName name)
    {
        if (Engine.IsEditorHint())
            return RenderingServer.GlobalShaderParameterGet(name);

        return _values.TryGetValue(name, out var value) ? value : ResetDefault(name);
    }

    [PublicAPI]
    public static void Toggle(StringName name) => Set(name, !Get<bool>(name));

    [PublicAPI]
    public static T GetDefault<[MustBeVariant] T>(StringName name) => GetDefault(name).As<T>();

    [PublicAPI]
    public static Variant GetDefault(StringName name) =>
        ProjectSettings.Singleton.GetShaderGlobalDefault(name) is { VariantType: not Variant.Type.Nil } result
            ? result
            : throw new InvalidOperationException($"Default value for shader global '{name}' is not set.");

    [PublicAPI]
    public static Variant ResetDefault(StringName name)
    {
        var defaultValue = GetDefault(name);
        Set(name, defaultValue);
        return defaultValue;
    }
}
