
#if UNITY_EDITOR
using System;
using System.IO;
using System.Linq;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
// Build-time clone for the standalone scene. Runs after the SDK-free host
// opens its own snapshot and never serialises over the authoring scene.
[BuildCallbackVersion(2)]
public sealed class IslandApertureBake:UnityEditor.Build.IProcessSceneWithReport
{
    public int callbackOrder=>120;
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontValidateIndices;
    static void Require(bool pass,string what){if(!pass)throw new BuildFailedException("Aperture clone: "+what);}
    static bool Edge(int id,Vector3 low,Vector3 high)
    {
        if(id==5695)return low.z<16.31f;
        if(id==5709)return high.x>=27.72f;
        if(id==5710)return low.x<=56.16f;
        return true;
    }
    static IslandChambers.Plate Generate(int id,Mesh original,Transform relative)
    {
        Require(original.subMeshCount==1&&original.vertexBufferCount==1,original.name);
        Require(original.GetVertexAttributeOffset(VertexAttribute.Position)==0&&
            original.GetVertexAttributeFormat(VertexAttribute.Position)==VertexAttributeFormat.Float32,"missing float position");
        int stride=original.GetVertexBufferStride(0);
        var data=new IslandChambers.Plate{whole=original};
        var mesh=new Mesh{name=original.name+" viewed through opening"};
        using var batch=MeshUtility.AcquireReadOnlyMeshData(original);
        var source=batch[0];
        var stream=source.GetVertexData<byte>().ToArray();
        var order=original.indexFormat==IndexFormat.UInt32?
            System.Array.ConvertAll(source.GetIndexData<uint>().ToArray(),x=>(int)x):
            System.Array.ConvertAll(source.GetIndexData<ushort>().ToArray(),x=>(int)x);
        Require(order.Length==original.GetIndexCount(0)&&source.GetSubMesh(0).baseVertex==0,original.name+" baseVertex");
        var world=new Vector3[original.vertexCount];
        var transform=relative.localToWorldMatrix;
        for(int i=0;i<world.Length;i++){
            int off=i*stride;
            world[i]=transform.MultiplyPoint3x4(new Vector3(BitConverter.ToSingle(stream,off),
                BitConverter.ToSingle(stream,off+4),BitConverter.ToSingle(stream,off+8)));
        }
        bool fixedEdge=id<=5710;
        int chunk=IslandChambers.PlateGroupSize;
        int count=fixedEdge?0:(order.Length+chunk-1)/chunk;
        data.volumes=new Bounds[count];
        if(fixedEdge){
            var lut=new System.Collections.Generic.Dictionary<int,int>();
            var selected=new System.Collections.Generic.List<int>();
            for(int i=0;i<order.Length;i+=3){
                Vector3 a=world[order[i]],b=world[order[i+1]],c=world[order[i+2]];
                if(!Edge(id,Vector3.Min(a,Vector3.Min(b,c)),Vector3.Max(a,Vector3.Max(b,c))))continue;
                for(int j=i;j<i+3;j++){
                    int index=order[j];
                    if(!lut.TryGetValue(index,out int mapped)){mapped=lut.Count;lut.Add(index,mapped);}
                    selected.Add(mapped);
                }
            }
            Require(selected.Count>0&&selected.Count<order.Length,original.name+" edge dimensions");
            var clipped=new byte[lut.Count*stride];
            foreach(var x in lut)Buffer.BlockCopy(stream,x.Key*stride,clipped,x.Value*stride,stride);
            stream=clipped;order=selected.ToArray();
        }else{
            for(int j=0;j<count;j++){
                int start=j*chunk,end=Math.Min(start+chunk,order.Length);
                var box=new Bounds(world[order[start]],Vector3.zero);
                for(int i=start+1;i<end;i++)box.Encapsulate(world[order[i]]);
                box.Expand(.08f);
                Require(box.min.x>=-5&&box.max.x<=93&&box.min.y>=-65&&box.max.y<=7&&
                    box.min.z>=-65&&box.max.z<=59,"New bounds exceed cached plane guard");
                data.volumes[j]=box;
            }
        }
        mesh.SetVertexBufferParams(stream.Length/stride,original.GetVertexAttributes());
        Require(mesh.GetVertexBufferStride(0)==stride,original.name+" attribute packing");
        mesh.SetVertexBufferData(stream,0,0,stream.Length,0,Fast);
        mesh.SetIndexBufferParams(order.Length,IndexFormat.UInt32);
        mesh.SetIndexBufferData(order,0,0,order.Length,Fast);
        mesh.subMeshCount=1;
        mesh.SetSubMesh(0,new SubMeshDescriptor(0,order.Length,MeshTopology.Triangles){
           bounds=original.bounds,vertexCount=mesh.vertexCount,firstVertex=0
        },Fast);
        mesh.bounds=original.bounds;
        mesh.UploadMeshData(fixedEdge);
        data.trim=mesh;
        Debug.Log("[Aperture] "+original.name+" tris="+order.Length/3+" blocks="+count+
            " geometryBytes="+(stream.Length+order.Length*4));
        return data;
    }
    public void OnProcessScene(Scene scene,BuildReport report)
    {
        if(!BuildPipeline.isBuildingPlayer||report==null||scene.path!="Assets/WitchIsland/Scenes/Windows.unity")return;
        if(report.summary.platform!=BuildTarget.StandaloneWindows64)return;
        // The controlled host promises a complete set. Keep other build
        // targets untouched, but never mark a partial Windows bake successful.
        try{Prepare(scene);}
        catch(BuildFailedException){throw;}
        catch(Exception e){throw new BuildFailedException(e);}
    }
    static bool MatchesLow(IslandVisibility view,int slot,int id,Mesh low)
    {
        if(!low)return false;
        if(low.name=="R"+id)return true;
        // A corrected distant mesh may replace an authored R asset in the
        // Windows scene. Validate its actual slot and geometry against the
        // assembly manifest and clone the corrected stream, not the old R.
        if(slot<0||low.name!=$"Relief_H{id}_R{id}"||low.subMeshCount!=1)return false;
        var checks=view.reliefChecks;
        if(checks==null||checks.Length%3!=0)return false;
        for(int i=0;i<checks.Length;i+=3)
            if(checks[i]==slot)return checks[i+1]==low.vertexCount&&checks[i+2]==low.GetIndexCount(0);
        return false;
    }
    static void Prepare(Scene scene)
    {
        var roots=scene.GetRootGameObjects();
        var view=roots.SelectMany(x=>x.GetComponentsInChildren<IslandVisibility>(true)).Single();
        var owner=roots.SelectMany(x=>x.GetComponentsInChildren<IslandChambers>(true)).Single();
        var result=new System.Collections.Generic.List<IslandChambers.OpeningMesh>();
        // 5711 is the stationary exchange shell. Its pumps, lift and shutter
        // are distinct renderers and must never share this world-space cache.
        // The new ceiling, door shell and stairs are separate pieces.
        int[] labels=owner.GetComponent<IslandOrrery>()?new[]{5695,5709,5710,5761}:
            new[]{5695,5709,5710,5711,5717,5730,5761};
        for(int area=0;area<owner.zones.Length;area++){
            var s=owner.zones[area];
            foreach(var r in s.renders){
                if(!(r is MeshRenderer target)||!r.TryGetComponent<MeshFilter>(out var f)||!f.sharedMesh)continue;
                string name=f.sharedMesh.name;
                if(name.Length!=5||!int.TryParse(name.Substring(1),out int id)||!labels.Contains(id))continue;
                int k=Array.IndexOf(view.owners,f);
                int j=Array.IndexOf(s.filters,f);
                Require(k>=0||j>=0,"missing pair "+name);
                Mesh high=k>=0?view.near[k]:s.near[j],low=k>=0?view.far[k]:s.far[j];
                Require(high&&high.name=="H"+id&&MatchesLow(view,k,id,low),"inconsistent pair "+name+" at slot "+k);
                var part=new IslandChambers.OpeningMesh{
                    id=id,section=area,renderer=target,filter=f,
                    high=Generate(id,high,target.transform),
                    // Every active Exchange viewpoint lies inside its own
                    // renderer bounds, hence its live LOD distance is zero.
                    // Keep an uncut fallback if its authored bounds change.
                    low=id==5711?new IslandChambers.Plate{whole=low}:Generate(id,low,target.transform)
                };
                result.Add(part);
            }
        }
        Require(result.Select(x=>x.id).Distinct().Count()==labels.Length&&result.Count==labels.Length,
            "expected "+labels.Length+" pairs, got "+result.Count);
        owner.apertures=result.ToArray();
        Debug.Log("[Aperture] prepared "+result.Count+" receiver pairs");
    }
}
#endif
