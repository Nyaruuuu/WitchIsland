#if UNITY_EDITOR
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.SceneManagement;
using UnityEngine;
using Splash=UnityEditor.PlayerSettings.SplashScreen;

internal static class IslandArrivalBuilder {
    const string Art="Assets/WitchIsland/Windows/Interface/";
    internal const string Entry="Assets/WitchIsland/Scenes/Arrival.unity";
    static Texture2D ImportIcon(){
        string path=Art+"Emblem.png";
        if(AssetImporter.GetAtPath(path) is not TextureImporter texture)throw new BuildFailedException("Missing "+path);
        const TextureImporterCompression compression=TextureImporterCompression.Uncompressed;
        if(texture.mipmapEnabled||texture.npotScale!=TextureImporterNPOTScale.None||texture.maxTextureSize!=2048||texture.textureCompression!=compression||
            !texture.alphaIsTransparency||texture.wrapMode!=TextureWrapMode.Clamp||texture.filterMode!=FilterMode.Bilinear){
            texture.npotScale=TextureImporterNPOTScale.None;
            texture.mipmapEnabled=false;texture.maxTextureSize=2048;texture.textureCompression=compression;
            texture.alphaIsTransparency=true;texture.wrapMode=TextureWrapMode.Clamp;texture.filterMode=FilterMode.Bilinear;
            texture.SaveAndReimport();
        }
        return AssetDatabase.LoadAssetAtPath<Texture2D>(path);
    }
    internal static void Create(NamedBuildTarget target){
        var badge=ImportIcon();
        int[] sizes=PlayerSettings.GetIconSizes(target,IconKind.Application);
        if(sizes.Length==0)throw new BuildFailedException("Windows icon sizes unavailable");
        PlayerSettings.SetIcons(target,sizes.Select(_=>badge).ToArray(),IconKind.Application);
        // Configure the isolated Windows player only. The application icon
        // stays independent of the engine's single built-in logo.
        Splash.show=true;
        Splash.showUnityLogo=true;
        Splash.background=null;
        Splash.backgroundPortrait=null;
        Splash.backgroundColor=Color.black;
        Splash.overlayOpacity=0f;
        Splash.unityLogoStyle=Splash.UnityLogoStyle.LightOnDark;
        Splash.animationMode=Splash.AnimationMode.Dolly;
        Splash.logos=new[]{PlayerSettings.SplashScreenLogo.CreateWithUnityLogo(2f)};
        Splash.drawMode=Splash.DrawMode.AllSequential;
        if(!Splash.show||!Splash.showUnityLogo||Splash.logos.Length!=1||!Mathf.Approximately(Splash.logos[0].duration,2f)||
           Splash.drawMode!=Splash.DrawMode.AllSequential||Splash.unityLogoStyle!=Splash.UnityLogoStyle.LightOnDark)
            throw new BuildFailedException("Native Windows splash configuration was not accepted");
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var welcome=new GameObject("Witch Island",typeof(Camera),typeof(AudioListener),typeof(IslandArrival));
        var eye=welcome.GetComponent<Camera>();eye.orthographic=true;eye.nearClipPlane=.1f;eye.farClipPlane=8f;
        eye.backgroundColor=Color.black;eye.clearFlags=CameraClearFlags.SolidColor;
        eye.cullingMask=0;eye.allowHDR=false;eye.allowMSAA=false;eye.useOcclusionCulling=false;
        if(!EditorSceneManager.SaveScene(scene,Entry))throw new BuildFailedException("Cannot save loading scene");
        Debug.Log($"[Arrival] Native Unity {Splash.logos[0].duration:F1}s {Splash.unityLogoStyle} {Splash.animationMode} {Splash.drawMode} {Splash.backgroundColor} overlay={Splash.overlayOpacity} icon sizes="+string.Join(",",sizes));
    }
}
#endif