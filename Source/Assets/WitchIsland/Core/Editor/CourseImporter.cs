#if UNITY_EDITOR
using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using UnityEditor.AssetImporters;
using UnityEngine;
using UnityEngine.Rendering;
using VA=UnityEngine.Rendering.VertexAttribute;
using VF=UnityEngine.Rendering.VertexAttributeFormat;

// Included verbatim by the Windows build host. The second count belongs
// to the same material. It is the available tail, not a second draw.
[ScriptedImporter(1,"wispan")]
public sealed class CourseImporter:ScriptedImporter {
    internal const string Magic="WIRANGE1";
    [Serializable] sealed class Header {public Entry[] rows=null;}
    [Serializable] sealed class Entry {
        public string label=null;
        public int flags=0,nv=0,ni=0,stride=0;
        public float[] bounds=null;
        public int[] submeshes=null;
    }
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontNotifyMeshUsers;
    static byte[] Block(Stream stream,int length){
        if(length<=0||length>256*1024*1024)throw new InvalidDataException("Course buffer length");
        var bytes=new byte[length];
        for(int p=0;p<length;){
            int n=stream.Read(bytes,p,length-p);
            if(n<=0)throw new EndOfStreamException("Short course buffer");
            p+=n;
        }
        return bytes;
    }
    public override void OnImportAsset(AssetImportContext context){
        using var source=File.OpenRead(context.assetPath);
        using var reader=new BinaryReader(source,Encoding.UTF8,true);
        if(Encoding.ASCII.GetString(reader.ReadBytes(8))!=Magic)throw new InvalidDataException("Unexpected course data");
        int size=reader.ReadInt32();
        if(size<1||size>8*1024*1024)throw new InvalidDataException("Course header size");
        var header=JsonUtility.FromJson<Header>(Encoding.UTF8.GetString(Block(source,size)));
        var index=new TextAsset("Witch Island architectural courses "+header.rows.Length);
        context.AddObjectToAsset("Index",index);context.SetMainObject(index);
        using var data=new DeflateStream(source,CompressionMode.Decompress);
        foreach(var row in header.rows){
            var spans=row.submeshes;
            if(row.flags!=1||row.stride!=32||row.nv<3||row.ni<3||row.ni%3!=0||
               spans.Length!=2||spans[0]<=0||spans[0]%3!=0||spans[1]<0||
               checked(spans[0]+spans[1])!=row.ni||row.bounds.Length!=6)
                throw new InvalidDataException("Invalid architectural course "+row.label);
            var b=row.bounds;
            var bounds=new Bounds();
            bounds.SetMinMax(new(b[0],b[1],b[2]),new(b[3],b[4],b[5]));
            var mesh=new Mesh{name=row.label};
            mesh.SetVertexBufferParams(row.nv,
                new VertexAttributeDescriptor(VA.Position,VF.Float32,3),
                new VertexAttributeDescriptor(VA.Normal,VF.Float16,4),
                new VertexAttributeDescriptor(VA.Color,VF.UNorm8,4),
                new VertexAttributeDescriptor(VA.TexCoord0,VF.Float32,2));
            if(mesh.GetVertexBufferStride(0)!=row.stride)throw new InvalidDataException(row.label);
            byte[] v=Block(data,checked(row.nv*row.stride));
            mesh.SetVertexBufferData(v,0,0,v.Length,0,Fast);
            bool wide=row.nv>65534;
            mesh.SetIndexBufferParams(row.ni,wide?IndexFormat.UInt32:IndexFormat.UInt16);
            byte[] ix=Block(data,checked(row.ni*(wide?4:2)));
            mesh.SetIndexBufferData(ix,0,0,ix.Length,Fast);
            mesh.subMeshCount=1;
            mesh.SetSubMesh(0,new SubMeshDescriptor(0,spans[0],MeshTopology.Triangles){
                bounds=bounds,firstVertex=0,vertexCount=row.nv
            },Fast);
            mesh.bounds=bounds;
            mesh.UploadMeshData(false);
            context.AddObjectToAsset(row.label,mesh);
        }
        if(data.ReadByte()!=-1)throw new InvalidDataException("Unclaimed course bytes");
    }
}
#endif
