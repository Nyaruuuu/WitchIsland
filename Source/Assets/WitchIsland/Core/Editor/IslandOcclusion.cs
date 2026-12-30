#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEditor.Build;

// Recomputed only in an isolated PC build snapshot. Bake fixed opaque room
// shells, never a closed door, ornament, planted card, LOD proxy or moving cage.
internal static class IslandOcclusion {
    static readonly HashSet<string> Surface=new(StringComparer.Ordinal){
        "Back","Ceiling","Blue","Dark","Paper","Stone","Grout","Plaster","Damask","Wainscot","Suture",
        "Joint","Silk","Deck","Marble","Rug","Carpet","Inlay","Velvet","Oak","Chestnut","Passage"
    };
    static readonly HashSet<string> Rooms=new(StringComparer.Ordinal){
        "H","L","E","R","P","S","Upper","D","G","W","M","K","Underkeep"
    };
    static bool Fixed(Transform t,Transform root){
        while(t&&t.parent!=root){
            string s=t.name;
            if(s.Contains("Door")||s.Contains("Openings")||s.Contains("Pair_")||s.Contains("Cabinet")||
              s.Contains("Casement")||s.Contains("Hatch")||s.Contains("Balcony")||s.Contains("Custodian")||
              s.Contains("Curtain")||s.Contains("Flap")||s.Contains("Portal")||s.Contains("Handle")||
              s.Contains("Switch")||s.Contains("Shutter")||s.Contains("Piano")||s.Contains("Wardrobe")||
              s.Contains("Flame")||s.Contains("Chair")||s.Contains("Lid"))return false;
            t=t.parent;
        }
        return t&&Rooms.Contains(t.name);
    }
    static bool Candidate(MeshRenderer r,HashSet<MeshFilter> swap,Transform root){
        if(!r.enabled||!r.gameObject.activeInHierarchy||!Fixed(r.transform,root))return false;
        if(!r.TryGetComponent<MeshFilter>(out var f)||!f.sharedMesh||swap.Contains(f))return false;
        int at=r.name.LastIndexOf("__",StringComparison.Ordinal);
        if(at<0||!Surface.Contains(r.name.Substring(at+2)))return false;
        Vector3 span=r.bounds.size;
        if((span.x>1.65f?1:0)+(span.y>1.65f?1:0)+(span.z>1.65f?1:0)<2)return false;
        if(f.sharedMesh.vertexCount>24500)return false;
        foreach(var material in r.sharedMaterials)if(!material||material.renderQueue>2100||
          !material.shader.name.StartsWith("WitchIsland/Architecture/",StringComparison.Ordinal))return false;
        return true;
    }
    static void Volume(string label,Vector3 center,Vector3 size){
        var host=GameObject.Find(label) ?? new GameObject(label);
        host.transform.position=center;
        if(!host.TryGetComponent<OcclusionArea>(out var area))area=host.AddComponent<OcclusionArea>();
        area.center=Vector3.zero;area.size=size;
        var data=new SerializedObject(area);
        var volume=data.FindProperty("m_IsViewVolume");
        if(volume!=null){volume.boolValue=true;data.ApplyModifiedPropertiesWithoutUndo();}
    }
    internal static void Bake(Scene scene,Camera camera){
        if(!Application.isBatchMode||scene.path!=IslandPlayerBuild.Scene)
            throw new BuildFailedException("Use the Windows batch build on the island scene.");
        var watch=System.Diagnostics.Stopwatch.StartNew();
        var root=scene.GetRootGameObjects().Single(g=>g.name=="Architecture");
        var sight=scene.GetRootGameObjects().Select(g=>g.GetComponent<IslandVisibility>()).First(v=>v);
        var movable=new HashSet<MeshFilter>(sight.owners);
        int solids=0,triangles=0;
        foreach(var mesh in root.GetComponentsInChildren<MeshRenderer>()){
            if(!Candidate(mesh,movable,root.transform))continue;
            var obj=mesh.gameObject;
            GameObjectUtility.SetStaticEditorFlags(obj,GameObjectUtility.GetStaticEditorFlags(obj)|
                    StaticEditorFlags.OccluderStatic|StaticEditorFlags.OccludeeStatic);
            PrefabUtility.RecordPrefabInstancePropertyModifications(obj);
            ++solids;
            var model=obj.GetComponent<MeshFilter>().sharedMesh;
            for(int s=0;s<model.subMeshCount;s++)triangles+=(int)(model.GetIndexCount(s)/3);
        }
        Volume("Foyer and upper stair",new Vector3(1.4f,5f,.70f),new Vector3(35,13,26));
        Volume("Courtyard and galleries",new Vector3(-30f,5f,1.45f),new Vector3(45,13,51));
        Volume("Underkeep corridors",new Vector3(-25f,-3.5f,2),new Vector3(52,8.5f,53));
        camera.useOcclusionCulling=true;
        Debug.Log($"[Occlusion] solids={solids} triangles={triangles} prepared {watch.Elapsed.TotalSeconds:F2}s");
        if(solids<25||!EditorSceneManager.SaveScene(scene,IslandPlayerBuild.Scene))throw new BuildFailedException("Insufficient occluders");
        if(!StaticOcclusionCulling.Compute()||StaticOcclusionCulling.isRunning)throw new BuildFailedException("Native occlusion bake not completed");
        if(!EditorSceneManager.SaveScene(scene,IslandPlayerBuild.Scene))throw new BuildFailedException("Cannot save native occlusion data");
        AssetDatabase.SaveAssets();
        // The headless editor does not retain a live Umbra viewer. The
        // serialized scene reference and its binary asset are authoritative.
        string data=AssetDatabase.GetDependencies(scene.path,false).SingleOrDefault(f=>f.EndsWith("/OcclusionCullingData.asset",StringComparison.Ordinal));
        if(string.IsNullOrEmpty(data)||!File.Exists(data))throw new BuildFailedException("Scene did not reference its occlusion bake");
        long size=new FileInfo(data).Length;
        string summary=$"solids={solids} triangles={triangles} bytes={size} elapsed={watch.Elapsed.TotalSeconds:F2}";
        File.WriteAllText("Logs/Occlusion.txt",summary);
        Debug.Log("[Occlusion] "+summary);
        if(size<512)throw new BuildFailedException("Native occlusion set is empty");
    }
}
#endif