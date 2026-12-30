#if UNITY_EDITOR
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using Unity.Collections;
using System;
using System.Collections.Generic;
using System.Linq;
using System.IO;
using System.Text;

// Operations_lab is a single, non-readable renderer, including the face
// of the desk. Remove just the old dummy parts from BOTH desktop LODs.
// Never modify an imported geometry page, authoring scene or shared rig.
public sealed class IslandConsoleFit:IProcessSceneWithReport {
    public int callbackOrder=>94;
    const string Ink="Assets/WitchIsland/Windows/ConsoleInk";
    static void Check(bool ok,string issue){
        if(!ok)throw new BuildFailedException("[Console] "+issue);
    }
    // Two 8 mm vertical strips belong to the uninterrupted wall ABOVE
    // the cold-room opening. Their original merged boxes ran to floor level.
    // Trim only the lower cap and the lower ends of their side faces. The cut
    // at 2.30 m lies inside the existing head rail (2.250 .. 2.347).
    static void FitJamb(Mesh source, Mesh copy, NativeArray<byte> stream,
                        NativeArray<Vector3> points, NativeArray<int> triangles, bool fine){
        int stride=source.GetVertexBufferStride(0), offset=source.GetVertexAttributeOffset(VertexAttribute.Position);
        Check(source.GetVertexAttributeFormat(VertexAttribute.Position)==VertexAttributeFormat.Float32 &&
              source.GetVertexAttributeDimension(VertexAttribute.Position)==3 && (stride|offset)%4==0,
              "Recheck seal jamb vertex format.");
        using var fitted=new NativeArray<byte>(stream,Allocator.TempJob);
        var raw=fitted.Reinterpret<float>(1);
        var joint=new byte[points.Length];
        int left=0,right=0,faces=0;
        for(int i=0;i<points.Length;i++){
            var pos=points[i];
            if(Mathf.Abs(Mathf.Abs(pos.z-37.795f)-.004f)>.0002f)continue;
            int side=Mathf.Abs(Mathf.Abs(pos.x-47.214f)-.004f)<.0002f?1:
                     Mathf.Abs(Mathf.Abs(pos.x-48.388f)-.004f)<.0002f?2:0;
            if(side==0)continue;
            joint[i]=(byte)side;
            if(Mathf.Abs(pos.y-3.176f)<.0002f)continue;
            int y=(i*stride+offset)/4+1;
            Check(Mathf.Abs(pos.y)<.0002f&&raw[y]==pos.y,"Unexpected seal joint.");
            raw[y]=2.30f;
            if(side==1)left++;else right++;
        }
        for(int k=0;k<triangles.Length;k+=3){
            int x=joint[triangles[k]],y=joint[triangles[k+1]],z=joint[triangles[k+2]];
            if((x|y|z)==0)continue;
            Check(x==y&&x==z,"Seal joint shares a triangle with the wall.");
            faces++;
        }
        Check(left==right&&left==(fine?12:4)&&faces==(fine?24:8),
              $"Recheck opening in {source.name}: {left}/{right} ends, {faces} triangles");
        copy.SetVertexBufferData(fitted,0,0,fitted.Length,0,MeshUpdateFlags.DontRecalculateBounds);
        Debug.Log($"[Seal] {source.name}: shortened {faces} seam triangles at 2.30 m");
    }
    static Mesh Strip(Transform owner,Mesh source,bool fine){
        Check(source.subMeshCount==1&&source.vertexBufferCount==1&&
              source.vertexCount==(fine?168983:50204)&&source.GetIndexCount(0)==(fine?342645:97629),
              "Operations geometry changed. Re-survey its parts before fitting the desk.");
        using var read=MeshUtility.AcquireReadOnlyMeshData(source);
        var data=read[0];
        using var p=new NativeArray<Vector3>(source.vertexCount,Allocator.Temp);
        using var index=new NativeArray<int>((int)source.GetIndexCount(0),Allocator.Temp);
        data.GetVertices(p);data.GetIndices(index,0);
        var parts=new byte[p.Length];
        for(int j=0;j<p.Length;j++){
            Vector3 a=(owner.TransformPoint(p[j])-IslandConsole.Base)*1000;
            float x=-a.x,y=a.y,z=a.z;
            if(z<134||z>167)continue;
            if(x>=-169&&x<=11&&y>=18&&y<=106&&z<=166)parts[j]=1;
            if(x>=-168&&x<=157&&y>=-96&&y<=-14&&z>=141)parts[j]=2;
        }
        int screen=0,buttons=0;
        var kept=new List<int>(index.Length);
        for(int i=0;i<index.Length;i+=3){
            int a=index[i],b=index[i+1],c=index[i+2];
            if(parts[a]!=0&&parts[a]==parts[b]&&parts[a]==parts[c]){
                if(parts[a]==1)screen++;else buttons++;
            }else{
                kept.Add(a);kept.Add(b);kept.Add(c);
            }
        }
        Check(screen==(fine?112:32)&&buttons==(fine?1364:292),
              $"Unexpected original control layout {source.name} {screen}/{buttons}");
        // Retain the surveyed vertex streams, UV precision, bounds and
        // original order of every surviving triangle (including fasteners).
        var copy=new Mesh{name=source.name+" Console"};
        copy.SetVertexBufferParams(source.vertexCount,source.GetVertexAttributes());
        var bytes=data.GetVertexData<byte>();
        FitJamb(source,copy,bytes,p,index,fine);
        copy.indexFormat=source.indexFormat;
        copy.SetIndices(kept,MeshTopology.Triangles,0,false);
        copy.bounds=source.bounds;
        return copy;
    }
    public void OnProcessScene(Scene scene,BuildReport report){
        if(scene.path!=IslandPlayerBuild.Scene||report!=null&&report.summary.platform!=BuildTarget.StandaloneWindows64)return;
        T One<T>() where T:Component=>scene.GetRootGameObjects().SelectMany(o=>o.GetComponentsInChildren<T>(true)).Single();
        var game=One<IslandJourney>();
        var sight=One<IslandVisibility>();
        var pin=game.machinery;
        Check(!game.station&&pin.platformNames.Length==14&&pin.markKey[17]=="remote","Panel binding");
        var owner=pin.marks[17].Find("Operations_lab").GetComponent<MeshFilter>();
        int id=Array.IndexOf(sight.owners,owner);
        Check(id>=0&&sight.near[id]==owner.sharedMesh&&owner.sharedMesh.name=="H5690","Missing room LOD pair");
        var fine=Strip(owner.transform,sight.near[id],true);
        var coarse=Strip(owner.transform,sight.far[id],false);
        for(int i=0;i<sight.reliefChecks.Length;i+=3){
            if(sight.reliefChecks[i]!=id)continue;
            Check(sight.reliefChecks[i+1]==coarse.vertexCount&&sight.reliefChecks[i+2]==97629,"Unexpected relief");
            sight.reliefChecks[i+2]=(int)coarse.GetIndexCount(0);
        }
        owner.sharedMesh=sight.near[id]=fine;sight.far[id]=coarse;
        var raw=File.ReadAllBytes(Ink+".bytes");
        int count=BitConverter.ToInt32(raw,0);
        Check(count+4+512*1024==raw.Length&&Encoding.UTF8.GetString(raw,4,count)==string.Join("\n",pin.platformNames),
              "Names differ. Rebuild the readout strips with Tools/Machinery/ConsoleInk.py.");
        var bitmap=new byte[512*1024];
        Buffer.BlockCopy(raw,4+count,bitmap,0,bitmap.Length);
        var ink=new Texture2D(512,1024,TextureFormat.R8,true,true) {
            name="Station transfers",wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Trilinear
        };
        ink.SetPixelData(bitmap,0);ink.Apply(true,true);
        var shader=AssetDatabase.LoadAssetAtPath<Shader>(Ink+".shader");
        Check(shader&&!ShaderUtil.ShaderHasError(shader),"Missing display shader");
        var mount=new GameObject("Docket selector"){layer=owner.gameObject.layer};
        mount.transform.SetParent(owner.transform,false);
        mount.transform.position=IslandConsole.Base;
        mount.transform.rotation=Quaternion.Euler(0,180,0);
        var desk=game.station=mount.AddComponent<IslandConsole>();
        desk.room=owner.GetComponent<MeshRenderer>();
        desk.enamel=new Material(shader){name="Readout glass",mainTexture=ink};
        Check((desk.Surface-pin.marks[17].TransformPoint(pin.markPoint[17])).magnitude<.02f,"Switch offset");
        Debug.Log($"[Console] LOD {id}, desk-only triangles removed 1476/324, retained {fine.GetIndexCount(0)/3}/{coarse.GetIndexCount(0)/3}. 14 names checked.");
    }
}
#endif
