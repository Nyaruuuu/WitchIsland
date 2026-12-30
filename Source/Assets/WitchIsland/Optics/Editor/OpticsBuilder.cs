using System;
using UnityEditor;
using UnityEngine;

public static class OpticsBuilder
{
    // Attach only to the standalone player's main camera. Reflection, shadow
    // and SDK cameras remain free of image effects.
    public static void Attach(Camera eye)
    {
        if (!eye) throw new ArgumentNullException(nameof(eye));
        const string folder = "Assets/WitchIsland/Optics/Shaders/";
        var shader = AssetDatabase.LoadAssetAtPath<Shader>(folder+"IslandOptics.shader");
        if (!shader || ShaderUtil.ShaderHasError(shader))
            throw new InvalidOperationException("Standalone optical shader unavailable");
        var canopy = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/WitchIsland/Art/Generated/Chroma/Canopy.asset");
        var masonry = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/WitchIsland/Art/Generated/Chroma/ShadowRG.asset");
        if (!canopy || !masonry) throw new InvalidOperationException("Missing canopy or masonry visibility atlas");
        var effects = eye.GetComponent<IslandOptics>();
        if (!effects) effects = eye.gameObject.AddComponent<IslandOptics>();
        effects.shader = shader;
        effects.halo = AssetDatabase.LoadAssetAtPath<ComputeShader>(folder+"IslandGlow.compute");
        if (!effects.halo) throw new InvalidOperationException("Missing optical glow kernel");
        effects.canopy = canopy;
        effects.masonry = masonry;
        eye.allowHDR = true;
        EditorUtility.SetDirty(eye);
        EditorUtility.SetDirty(effects);
    }
}
