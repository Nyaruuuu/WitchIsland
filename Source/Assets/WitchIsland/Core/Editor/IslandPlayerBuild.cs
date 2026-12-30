#if UNITY_EDITOR
using System;
using System.IO;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;

// This project contains a single standalone target. The authoring scene is
// playable as-is. The callbacks also install the moving assemblies in Play.
public static class IslandPlayerBuild {
    public const string Scene="Assets/WitchIsland/Scenes/Windows.unity";
    const BuildTarget win=BuildTarget.StandaloneWindows64;
    static void Check(bool ok,string detail){if(!ok)throw new BuildFailedException(detail);}
    [MenuItem("Witch Island/Open island")]
    public static void Open(){
        if(!EditorApplication.isPlayingOrWillChangePlaymode && EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo())
            EditorSceneManager.OpenScene(Scene,OpenSceneMode.Single);
    }
    public static void Build(){
        Check(Application.isBatchMode,"Run Tools/Build/Build-Windows.ps1 outside the editor.");
        string outDir=Environment.GetEnvironmentVariable("WITCH_PUBLIC_BUILD");
        Check(!string.IsNullOrEmpty(outDir)&&Path.IsPathRooted(outDir)&&Path.GetFileName(outDir)=="Windows","Missing Windows build directory");
        var target=NamedBuildTarget.Standalone;
        Prepare();
        var scene=EditorSceneManager.OpenScene(Scene,OpenSceneMode.Single);
        var view=scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<Camera>()).Single(c=>c.CompareTag("MainCamera"));
        IslandOcclusion.Bake(scene,view);
        string audit=Audit(scene);
        EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        GC.Collect();EditorUtility.UnloadUnusedAssetsImmediate();
        Directory.CreateDirectory(outDir);
        var plan=new BuildPlayerOptions{scenes=new[]{IslandArrivalBuilder.Entry,Scene},locationPathName=Path.Combine(outDir,"WitchIsland.exe"),
            target=win,options=BuildOptions.CompressWithLz4|BuildOptions.StrictMode|BuildOptions.DetailedBuildReport};
        var apis=PlayerSettings.GetGraphicsAPIs(win);
        Check(!PlayerSettings.GetUseDefaultGraphicsAPIs(win)&&apis.Length==1&&
              apis[0]==GraphicsDeviceType.Direct3D11&&PlayerSettings.colorSpace==ColorSpace.Linear,
              "Direct Windows launch requires D3D11 and linear colour.");
        Check(PlayerSettings.fullScreenMode==FullScreenMode.FullScreenWindow&&
              PlayerSettings.defaultScreenWidth==2560&&PlayerSettings.defaultScreenHeight==1440,
              "Windows player defaults differ from the normal entry.");
        Debug.Log("[Public] Direct launch: D3D11, linear, 2560x1440 FullScreenWindow before player preferences");
        var report=BuildPipeline.BuildPlayer(plan);
        var a=report.summary;
        string output=$"Windows {PlayerSettings.GetScriptingBackend(target)} {a.result} elapsed={a.totalTime.TotalSeconds:F2}s bytes={a.totalSize} warnings={a.totalWarnings} errors={a.totalErrors}";
        Debug.Log("[Public] "+output);
        File.WriteAllText(Path.Combine("Logs","BuildSummary.txt"),audit+"\n"+output);
        var paths=report.packedAssets.SelectMany(x=>x.contents).Select(x=>x.sourceAssetPath)
            .Where(x=>!string.IsNullOrWhiteSpace(x)).Distinct().OrderBy(s=>s).ToArray();
        File.WriteAllLines(Path.Combine("Logs","PackedPaths.txt"),paths);
        Check(a.result==BuildResult.Succeeded&&File.Exists(plan.locationPathName),output);
    }
    public static string Audit(Scene scene){
        int count=0,draw=0,broken=0,missing=0;
        foreach(var g in scene.GetRootGameObjects()){
            foreach(var t in g.GetComponentsInChildren<Transform>(true)){
                count++;missing+=GameObjectUtility.GetMonoBehavioursWithMissingScriptCount(t.gameObject);
            }
            foreach(var r in g.GetComponentsInChildren<Renderer>(true)){
                draw++;
                if(r.sharedMaterials.Any(m=>!m||!m.shader||m.shader.name=="Hidden/InternalErrorShader")||(r is SkinnedMeshRenderer sk&&!sk.sharedMesh)||(r.TryGetComponent<MeshFilter>(out var f)&&!f.sharedMesh)){
                    if(++broken<8) Debug.LogError("[Public] Missing resource on "+r.name);
                }
            }
        }
        string audit=$"[Public] transforms={count} renderers={draw} missing scripts={missing} broken={broken}";
        Debug.Log(audit);
        Check(missing+broken==0&&draw>=6000,audit);
        var players=scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<IslandJourney>(true)).ToArray();
        Check(players.Length==1 && players[0].body && players[0].eye && players[0].audioScene,"Missing controller, camera or audio");
        var roots=scene.GetRootGameObjects();
        Debug.Log("[Audit] skinned="+roots.Sum(o=>o.GetComponentsInChildren<SkinnedMeshRenderer>(true).Length)+
             " animators="+roots.Sum(o=>o.GetComponentsInChildren<Animator>(true).Length));
        return audit;
    }
    // Run once when refreshing the generated startup scene or player settings.
    [MenuItem("Witch Island/Refresh Windows configuration")]
    public static void Prepare(){
        if(!Application.isBatchMode && (EditorApplication.isPlayingOrWillChangePlaymode ||
            !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()))return;
        Check(Application.unityVersion=="6000.0.67f1" && EditorUserBuildSettings.activeBuildTarget==win,"Use Unity 6000.0.67f1 Win64");
        var target=NamedBuildTarget.Standalone;
        PlayerSettings.companyName="WitchIslandPublic";
        PlayerSettings.productName="Witch Island Public";
        PlayerSettings.SetApplicationIdentifier(target,"org.witchisland.exploration");
        PlayerSettings.bundleVersion="1.0.0";
        PlayerSettings.fullScreenMode=FullScreenMode.FullScreenWindow;
        PlayerSettings.defaultScreenWidth=2560;PlayerSettings.defaultScreenHeight=1440;
        PlayerSettings.resizableWindow=true;PlayerSettings.runInBackground=false;
        PlayerSettings.enableFrameTimingStats=true;
        PlayerSettings.colorSpace=ColorSpace.Linear;
        // Empty overrides from the world template produce zero-length MSVC
        // arguments. Normalize only that exact pair when migrating the project.
        if(PlayerSettings.GetAdditionalIl2CppArgs()?.Trim()=="--compiler-flags=\"\" --linker-flags=\"\""){
            PlayerSettings.SetAdditionalIl2CppArgs(string.Empty);
            Debug.Log("[Public] Using native IL2CPP compiler and linker defaults.");
        }
        PlayerSettings.SetScriptingBackend(target,ScriptingImplementation.IL2CPP);
        PlayerSettings.SetManagedStrippingLevel(target,ManagedStrippingLevel.Minimal);
        // Windows selects the graphics device before startup scripts run.
        // A player started directly must have the same API as the old launcher.
        PlayerSettings.SetUseDefaultGraphicsAPIs(win,false);
        PlayerSettings.SetGraphicsAPIs(win,new[]{GraphicsDeviceType.Direct3D11});
        PlayerSettings.SetStaticBatchingForPlatform(BuildTarget.StandaloneWindows64,false);
        PlayerSettings.SetDynamicBatchingForPlatform(BuildTarget.StandaloneWindows64,false);
        PlayerSettings.stripEngineCode=false;
        PlayerSettings.MTRendering=true;
        // The isolated Windows player is pinned to D3D11. Unity's default
        // Split mode falls back to client worker jobs on this API. Ask for
        // the supported jobified renderer when producing the public player.
        PlayerSettings.graphicsJobs=true;
        PlayerSettings.graphicsJobMode=GraphicsJobMode.Legacy;
        Debug.Log($"[Public] graphicsJobs={PlayerSettings.graphicsJobs} mode={PlayerSettings.graphicsJobMode} D3D11");
        QualitySettings.antiAliasing=0;
        QualitySettings.vSyncCount=0;
        QualitySettings.shadowDistance=0;
        QualitySettings.anisotropicFiltering=AnisotropicFiltering.Enable;
        QualitySettings.streamingMipmapsActive=false;
        QualitySettings.asyncUploadTimeSlice=8;QualitySettings.asyncUploadBufferSize=64;
        QualitySettings.lodBias=1.0f;
        Check(!GraphicsSettings.currentRenderPipeline,"Unexpected SRP");
        IslandArrivalBuilder.Create(target);
        var scene=EditorSceneManager.OpenScene(Scene,OpenSceneMode.Single);
        var view=scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<Camera>()).Single(c=>c.CompareTag("MainCamera"));
        if(!view.GetComponent<IslandOptics>()||!view.GetComponent<IslandOptics>().halo){
            OpticsBuilder.Attach(view);
            Check(EditorSceneManager.SaveScene(scene,Scene),"Cannot save the client-only optical pass");
        }
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(IslandArrivalBuilder.Entry,true),new EditorBuildSettingsScene(Scene,true)};
        Directory.CreateDirectory("Logs");
        AssetDatabase.SaveAssets();
        var deps=AssetDatabase.GetDependencies(new[]{IslandArrivalBuilder.Entry,Scene},true).Distinct().OrderBy(q=>q).ToArray();
        File.WriteAllLines("Logs/ScenePaths.txt",deps);
        Debug.Log($"[Public] {deps.Length} asset dependencies. "+Audit(scene));
    }
}
// Inject the gate's dedicated recordings into the player scene copy only.
// No Resources folder, runtime path lookup or edit of the authored scene.
public sealed class IslandVaultRecordingPack : IProcessSceneWithReport
{
    public int callbackOrder=>92;
    public void OnProcessScene(Scene scene,BuildReport report)
    {
        if(report==null||report.summary.platform!=BuildTarget.StandaloneWindows64||
           scene.path!=IslandPlayerBuild.Scene)return;
        var audio=scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<IslandAudio>(true)).Single();
        audio.PackVaultRecordings();
        Debug.Log("[Windows vault] packed 6 dedicated recordings");
    }
}

// Only the in-memory Windows build scene is packed. The source scene, manifest,
// renderer audit, native authoring groups and reflected shore stay intact.
public sealed class IslandNativeReserve : IProcessSceneWithReport
{
    public int callbackOrder=>100;
    public void OnProcessScene(Scene scene,BuildReport report)
    {
        if(report==null||report.summary.platform!=BuildTarget.StandaloneWindows64||
           scene.path!=IslandPlayerBuild.Scene)return;
        var plants=scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<IslandPlants>(true)).Single();
        if(plants.reserve!=null&&plants.reserve.Length>0)throw new BuildFailedException("Already packed native vegetation");
        var runs=new List<IslandPlants.Reserve>();
        int groups=0,draw=0,templates=0;
        foreach(var area in plants.native)
        {
            var all=area.transform.Cast<Transform>().ToArray();
            for(int start=0;start<all.Length;)
            {
                var model=all[start];
                string prefix=model.name;
                int next=start+1;
                if(prefix.EndsWith("_0",StringComparison.Ordinal))
                {
                    prefix=prefix.Substring(0,prefix.Length-1);
                    while(next<all.Length&&all[next].name==prefix+(next-start))
                    {
                        if(!SameGroup(model,all[next]))
                            throw new BuildFailedException("Non-uniform native group: "+all[next].name);
                        next++;
                    }
                }
                int tiers=model.GetComponentsInChildren<MeshRenderer>(true).Length;
                templates+=tiers;
                draw+=tiers*(next-start);
                groups+=next-start;
                var pairs=new Vector3[2*(next-start-1)];
                for(int k=start+1,idx=0;k<next;k++)
                {
                    pairs[idx++]=all[k].localPosition;
                    pairs[idx++]=all[k].localScale;
                }
                runs.Add(new IslandPlants.Reserve{model=model,pairs=pairs});
                // Reverse destruction avoids quadratic sibling shifts on large fields.
                for(int k=next-1;k>start;k--)UnityEngine.Object.DestroyImmediate(all[k].gameObject);
                start=next;
            }
        }
        if(groups!=plants.cells.Length||runs.Count!=plants.kinds.Length)
            throw new BuildFailedException("Native vegetation layout changed. Check generated groups.");
        plants.reserve=runs.ToArray();
        Debug.Log($"[Reserve] groups={groups}->{runs.Count} renderers={draw}->{templates} exact placement pairs={groups-runs.Count}");
    }

    // Only collapse homogeneous, procedurally generated LOD groups. Check the
    // topology, renderer bindings, LOD thresholds and per-level local frames.
    static bool SameGroup(Transform a,Transform b)
    {
        if(!a.TryGetComponent(out LODGroup ga)||!b.TryGetComponent(out LODGroup gb)||
           ga.enabled!=gb.enabled||ga.size!=gb.size||!ga.localReferencePoint.Equals(gb.localReferencePoint)||
           ga.fadeMode!=gb.fadeMode||ga.animateCrossFading!=gb.animateCrossFading||
           ga.lodCount!=gb.lodCount||a.childCount!=b.childCount)return false;
        for(int k=-1;k<a.childCount;k++)
        {
            var x=k<0?a:a.GetChild(k);
            var y=k<0?b:b.GetChild(k);
            if(k>=0&&(x.name!=y.name||x.childCount!=0||y.childCount!=0||
               !x.localPosition.Equals(y.localPosition)||!x.localScale.Equals(y.localScale)))return false;
            if(!x.localRotation.Equals(y.localRotation)||x.gameObject.layer!=y.gameObject.layer||
               x.gameObject.activeSelf!=y.gameObject.activeSelf||x.GetComponents<Component>().Length!=(k<0?4:3)||
               y.GetComponents<Component>().Length!=(k<0?4:3)||
               !x.TryGetComponent(out MeshFilter fx)||!y.TryGetComponent(out MeshFilter fy)||fx.sharedMesh!=fy.sharedMesh||
               !x.TryGetComponent(out MeshRenderer rx)||!y.TryGetComponent(out MeshRenderer ry)||rx.enabled!=ry.enabled||
               rx.shadowCastingMode!=ry.shadowCastingMode||rx.receiveShadows!=ry.receiveShadows||
               rx.lightProbeUsage!=ry.lightProbeUsage||rx.reflectionProbeUsage!=ry.reflectionProbeUsage||
               rx.motionVectorGenerationMode!=ry.motionVectorGenerationMode||!rx.sharedMaterials.SequenceEqual(ry.sharedMaterials))return false;
        }
        var u=ga.GetLODs();
        var v=gb.GetLODs();
        for(int k=0;k<u.Length;k++)
        {
            if(u[k].screenRelativeTransitionHeight!=v[k].screenRelativeTransitionHeight||
               u[k].fadeTransitionWidth!=v[k].fadeTransitionWidth||u[k].renderers.Length!=v[k].renderers.Length)return false;
            for(int i=0;i<u[k].renderers.Length;i++)
            {
                var x=u[k].renderers[i].transform;
                var y=v[k].renderers[i].transform;
                if(x==a?y!=b:x.parent!=a||y.parent!=b||x.GetSiblingIndex()!=y.GetSiblingIndex())return false;
            }
        }
        return true;
    }
}
#endif
