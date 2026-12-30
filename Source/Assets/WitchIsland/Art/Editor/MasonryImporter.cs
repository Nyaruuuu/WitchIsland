#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Text;
using UnityEditor;
using UnityEditor.AssetImporters;
using UnityEngine;
using UnityEngine.Rendering;
using VA=UnityEngine.Rendering.VertexAttribute;
using VF=UnityEngine.Rendering.VertexAttributeFormat;

// The Windows facade keeps one vertex stream per patch. Each index slice
// refers to an authored page. Only the visible slice is ever submitted.
[ScriptedImporter(1,"wipage")]
public sealed class MasonryImporter : ScriptedImporter
{
    [Serializable] internal class Header
    {
        public string revision=null;
        public int width=0,height=0,patches=0;
        public Entry[] rows=null;
    }
    [Serializable] internal class Entry
    {
        public string path=null,label=null;
        public int nv=0;
        public float[] bounds=null,ends=null;
        public int[] offsets=null;
    }
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontNotifyMeshUsers;
    static byte[] Read(Stream stream,int count)
    {
        if(count<=0||count>256*1024*1024)throw new InvalidDataException("Invalid facade data length");
        byte[] data=new byte[count];
        for(int at=0;at<count;){
            int n=stream.Read(data,at,count-at);
            if(n==0)throw new EndOfStreamException("Incomplete facade stream");
            at+=n;
        }
        return data;
    }
    public override void OnImportAsset(AssetImportContext ctx)
    {
        using var file=new FileStream(ctx.assetPath,FileMode.Open,FileAccess.Read,FileShare.Read,128*1024);
        using var reader=new BinaryReader(file,Encoding.UTF8,true);
        if(Encoding.ASCII.GetString(Read(file,8))!="WIPAGE01")throw new InvalidDataException("Wrong facade version");
        int size=reader.ReadInt32();
        if(size>1024*1024)throw new InvalidDataException("Invalid facade directory");
        string json=Encoding.UTF8.GetString(Read(file,size));
        var directory=JsonUtility.FromJson<Header>(json);
        var summary=new TextAsset(json);
        ctx.AddObjectToAsset("Directory",summary);ctx.SetMainObject(summary);
        using var stream=new DeflateStream(file,CompressionMode.Decompress,true);
        if(directory.rows.Length==0){
            if(directory.width!=2048||directory.height<1||directory.height>4096)
                throw new InvalidDataException("Invalid facade endpoints");
            var targets=new Texture2D(directory.width,directory.height,TextureFormat.RGBAFloat,false,true){
                name="FacadeEndpoints",filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp,anisoLevel=0
            };
            targets.LoadRawTextureData(Read(stream,checked(directory.width*directory.height*16)));
            targets.Apply(false,true);
            ctx.AddObjectToAsset(targets.name,targets);
        }
        foreach(var row in directory.rows){
            int stages=row.ends.Length;
            if(row.nv<1||row.nv>65534||stages<2||stages>4||row.offsets.Length!=stages+1||
               row.offsets[0]!=0||row.ends[stages-1]!=0)throw new InvalidDataException(row.path);
            for(int i=0;i<stages;i++)
                if(row.offsets[i+1]<=row.offsets[i]||row.offsets[i+1]%3!=0||
                   (i<stages-1&&row.ends[i]<=(i==0?0:row.ends[i-1])))throw new InvalidDataException(row.path);
            var b=row.bounds;
            var bounds=new Bounds();
            bounds.SetMinMax(new(b[0],b[1],b[2]),new(b[3],b[4],b[5]));
            var m=new Mesh{name=row.label};
            m.SetVertexBufferParams(row.nv,
                new VertexAttributeDescriptor(VA.Position,VF.Float32,3),
                new VertexAttributeDescriptor(VA.Normal,VF.Float16,4),
                new VertexAttributeDescriptor(VA.Color,VF.UNorm8,4),
                new VertexAttributeDescriptor(VA.TexCoord0,VF.Float32,2),
                new VertexAttributeDescriptor(VA.TexCoord2,VF.Float32,1));
            if(m.GetVertexBufferStride(0)!=36||m.GetVertexAttributeOffset(VA.TexCoord2)!=32)
                throw new InvalidDataException("Unexpected facade vertex layout for "+row.path);
            var vertices=Read(stream,checked(row.nv*36));
            m.SetVertexBufferData(vertices,0,0,vertices.Length,0,Fast);
            int count=row.offsets[stages];
            m.SetIndexBufferParams(count,IndexFormat.UInt16);
            var indices=Read(stream,checked(count*2));
            m.SetIndexBufferData(indices,0,0,indices.Length,Fast);
            m.subMeshCount=1;
            m.SetSubMesh(0,new SubMeshDescriptor(0,row.offsets[1],MeshTopology.Triangles){
                bounds=bounds,firstVertex=0,vertexCount=row.nv
            },Fast);
            m.bounds=bounds;
            // Keep readable for descriptor changes. Vertex and index bytes are
            // immutable. Only indexStart and indexCount change in the player.
            m.UploadMeshData(false);
            ctx.AddObjectToAsset(row.label,m);
        }
        if(stream.ReadByte()!=-1)throw new InvalidDataException("Trailing facade data");
    }
}
public static class MasonryBuilder
{
    const string Root="Assets/WitchIsland/Art/Masonry";
    public static Dictionary<string,(Mesh mesh,int[] offsets,float[] ends)> Open(out Texture2D targets)
    {
        targets=null;
        var result=new Dictionary<string,(Mesh mesh,int[] offsets,float[] ends)>(StringComparer.Ordinal);
        string[] files=Directory.Exists(Root)?Directory.GetFiles(Root,"*.wipage"):Array.Empty<string>();
        if(files.Length==0){
            Debug.LogWarning("[Facade] No Windows page data. Using legacy facade meshes.");
            return result;
        }
        string revision=null;
        int pageCount=0,expected=0;
        foreach(string file in files){
            string path=file.Replace('\\','/');
            var objects=AssetDatabase.LoadAllAssetsAtPath(path);
            var directory=AssetDatabase.LoadMainAssetAtPath(path) as TextAsset;
            if(!directory)throw new InvalidDataException("Missing facade directory "+path);
            var header=JsonUtility.FromJson<MasonryImporter.Header>(directory.text);
            if(string.IsNullOrEmpty(header.revision)||header.patches<1||
               (revision!=null&&(revision!=header.revision||expected!=header.patches)))
                throw new InvalidDataException("Mixed facade archives. Regenerate Tools/Art/masonry.py.");
            revision=header.revision;expected=header.patches;
            var index=new Dictionary<string,Mesh>(StringComparer.Ordinal);
            foreach(var obj in objects){
                if(obj is Texture2D tex){
                    if(targets||tex.format!=TextureFormat.RGBAFloat||tex.width!=2048)
                        throw new InvalidDataException("Invalid facade atlas "+path);
                    targets=tex;
                }else if(obj is Mesh m)index.Add(m.name,m);
            }
            foreach(var row in header.rows){
                var mesh=index[row.label];
                if(!mesh.isReadable||mesh.vertexCount!=row.nv||mesh.subMeshCount!=1||
                   mesh.GetIndexCount(0)!=row.offsets[1]||mesh.GetVertexAttributeOffset(VA.TexCoord2)!=32)
                    throw new InvalidDataException("Incomplete facade mesh "+row.path);
                using(var data=Mesh.AcquireReadOnlyMeshData(mesh)){
                    if(data[0].GetIndexData<ushort>().Length!=row.offsets[row.ends.Length])
                        throw new InvalidDataException("Lost facade index pages "+row.path);
                }
                result.Add(row.path,(mesh,row.offsets,row.ends));
                pageCount+=row.ends.Length;
            }
        }
        if(!targets||result.Count!=expected)throw new InvalidDataException("Incomplete facade archive");
        Debug.Log($"[Facade] {result.Count} patches, {pageCount} pages, {targets.width}x{targets.height} endpoints");
        return result;
    }
}
#endif
