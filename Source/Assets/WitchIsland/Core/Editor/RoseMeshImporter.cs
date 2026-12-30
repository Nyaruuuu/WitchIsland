using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Text;
using UnityEditor.AssetImporters;
using UnityEngine;
using UnityEngine.Rendering;
using VA=UnityEngine.Rendering.VertexAttribute;
using VF=UnityEngine.Rendering.VertexAttributeFormat;

// Stable, named subassets. The standalone build host uses exactly this importer too.
// The file contains GPU-ready interleaved streams; no per-vertex objects or model conversion at runtime.
[ScriptedImporter(3,"rosemesh")]
public sealed class RoseMeshImporter : ScriptedImporter
{
    [Serializable] class Header {public Entry[] rows = null;}
    [Serializable] class Entry
    {
        public string label = null;
        public int flags=0,nv=0,ni=0,stride=0;
        public float[] bounds=null;
        public int[] submeshes=null;
    }
    const int Fine=1, UV2=2, Origins=4, Custom=8, Collision=16;
    // Missing TEXCOORD1 can read as TEXCOORD0 on D3D11. Record presence
    // in the unused fourth half of NORMAL without growing the vertex or
    // changing source archives. Only the Windows materials consume it.
    static bool NeedsUvPresence(string path){
        string key=Path.GetFileNameWithoutExtension(path);
        return key.StartsWith("W_",StringComparison.Ordinal)||key.StartsWith("M_",StringComparison.Ordinal)
            ||key.StartsWith("D_",StringComparison.Ordinal)||key.StartsWith("H_",StringComparison.Ordinal)
            ||key.StartsWith("Underkeep_",StringComparison.Ordinal)||key.StartsWith("Openings_",StringComparison.Ordinal)
            ||key.StartsWith("Flanking_",StringComparison.Ordinal);
    }
    static readonly MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontNotifyMeshUsers;
    static byte[] Get(Stream z, int n){
        if(n<=0 || n>256*1024*1024) throw new InvalidDataException("Invalid geometry byte count");
        byte[] b=new byte[n];
        for(int offset=0;offset<n;){
            int k=z.Read(b,offset,n-offset);
            if(k==0)throw new EndOfStreamException("Rose stream ended unexpectedly");
            offset+=k;
        }
        return b;
    }
    public override void OnImportAsset(AssetImportContext context){
        using var f = new FileStream(context.assetPath,FileMode.Open,FileAccess.Read,FileShare.Read,128*1024);
        using var reader=new BinaryReader(f,Encoding.UTF8,true);
        if(Encoding.ASCII.GetString(reader.ReadBytes(8))!="ROSE0061")throw new InvalidDataException("Wrong mesh version");
        var count=reader.ReadInt32();
        if(count<=0||count>8*1024*1024)throw new InvalidDataException("Invalid metadata");
        var hdr=JsonUtility.FromJson<Header>(Encoding.UTF8.GetString(reader.ReadBytes(count)));
        using var z=new DeflateStream(f,CompressionMode.Decompress,true);
        // Unity renames the main object to the file stem. Keep every mesh as a named subasset.
        var summary=new TextAsset("Witch Island mesh archive "+hdr.rows.Length);
        context.AddObjectToAsset("Directory",summary);
        context.SetMainObject(summary);
        bool markMissing=NeedsUvPresence(context.assetPath);
        foreach(var e in hdr.rows){
            bool collider=(e.flags&Collision)!=0;
            var layout=new List<VertexAttributeDescriptor>{new(VA.Position,VF.Float32,3)};
            if(!collider){
                layout.Add(new(VA.Normal,VF.Float16,4));
                layout.Add(new(VA.Color,VF.UNorm8,4));
                layout.Add(new(VA.TexCoord0,(e.flags&Fine)!=0?VF.Float32:VF.Float16,2));
                if((e.flags&UV2)!=0)layout.Add(new(VA.TexCoord1,VF.Float16,2));
                if((e.flags&Origins)!=0)layout.Add(new(VA.TexCoord2,VF.Float32,3));
                if((e.flags&Custom)!=0)layout.Add(new(VA.TexCoord5,VF.Float16,4));
            }
            if(e.nv<=0||e.ni<=0||e.ni%3!=0)throw new InvalidDataException(e.label);
            var b=e.bounds;
            var bounds=new Bounds();
            bounds.SetMinMax(new(b[0],b[1],b[2]),new(b[3],b[4],b[5]));
            var m=new Mesh{name=e.label};
            m.SetVertexBufferParams(e.nv,layout.ToArray());
            if(m.GetVertexBufferStride(0)!=e.stride)throw new InvalidDataException($"Unexpected stream layout {e.label} {m.GetVertexBufferStride(0)} != {e.stride}");
            var v=Get(z,checked(e.nv*e.stride));
            if(markMissing&&!collider&&(e.flags&UV2)==0){
                if(m.GetVertexAttributeOffset(VA.Normal)!=12||m.GetVertexAttributeDimension(VA.Normal)!=4)
                    throw new InvalidDataException("Unexpected vertex normal format "+e.label);
                for(int j=18;j<v.Length;j+=e.stride){
                    if(v[j]!=0||(v[j+1]&0x7f)!=0)throw new InvalidDataException("Occupied normal padding "+e.label);
                    v[j]=0;v[j+1]=0xbc; // -1.0 in little-endian half precision
                }
            }
            m.SetVertexBufferData(v,0,0,v.Length,0,Fast);
            bool wide=e.nv>65534;
            m.SetIndexBufferParams(e.ni,wide?IndexFormat.UInt32:IndexFormat.UInt16);
            var ix=Get(z,checked(e.ni*(wide?4:2)));
            m.SetIndexBufferData(ix,0,0,ix.Length,Fast);
            m.subMeshCount=e.submeshes.Length;
            int baseIndex=0;
            for(int i=0;i<e.submeshes.Length;i++){
                var item=new SubMeshDescriptor(baseIndex,e.submeshes[i],MeshTopology.Triangles){
                    bounds=bounds,firstVertex=0,vertexCount=e.nv
                };
                m.SetSubMesh(i,item,Fast);
                baseIndex+=e.submeshes[i];
            }
            if(baseIndex!=e.ni)throw new InvalidDataException($"Invalid material partitions {e.label}");
            m.bounds=bounds;
            if(!collider)m.UploadMeshData(true);
            context.AddObjectToAsset(e.label,m);

        }
        if(z.ReadByte()!=-1)throw new InvalidDataException("Extra mesh payload");

    }
}
