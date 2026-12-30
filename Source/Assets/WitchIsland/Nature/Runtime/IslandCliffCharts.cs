using System;
using System.Buffers;
using System.IO;
using System.IO.Compression;
using System.Security.Cryptography;
using UnityEngine;
using UnityEngine.Rendering;

// Win64 coast. Every chart is a prefix of the same vertex table. A single
// target per vertex suffices because an edge can disappear only once.
public static class IslandCliffCharts
{
    internal const int Width=40;
    static readonly VertexAttributeDescriptor[] Layout={
        new(VertexAttribute.Position,VertexAttributeFormat.Float32,3),
        new(VertexAttribute.Color,VertexAttributeFormat.UNorm8,4),
        // Keep the endpoint in UV1, excluded from the player's half-UV
        // compression mask. A shore vertex may lie over 450 metres away.
        new(VertexAttribute.TexCoord1,VertexAttributeFormat.Float32,3),
        new(VertexAttribute.TexCoord3,VertexAttributeFormat.SNorm8,4),
        new(VertexAttribute.TexCoord4,VertexAttributeFormat.UNorm8,4),
        new(VertexAttribute.TexCoord5,VertexAttributeFormat.SNorm8,4)
    };

    [Serializable] public sealed class Page
    {
        public int sector,source,part,levels;
        public Bounds area;
        public int[] vertices,triangles;
        public int offset,packed,bytes;
        public Mesh distant;

        public static Page Read(BinaryReader input,out byte[] digest)
        {
            var p=new Page{sector=input.ReadInt32(),source=input.ReadInt32(),
                           part=input.ReadInt32(),levels=input.ReadInt32()};
            var lo=new Vector3(input.ReadSingle(),input.ReadSingle(),input.ReadSingle());
            var hi=new Vector3(input.ReadSingle(),input.ReadSingle(),input.ReadSingle());
            p.area.SetMinMax(new Vector3(lo.x,lo.y,-hi.z),new Vector3(hi.x,hi.y,-lo.z));
            Require(p.levels>=5&&p.levels<=6&&p.area.size.sqrMagnitude>0,"page bounds");
            p.vertices=new int[p.levels];
            p.triangles=new int[p.levels];
            for(int i=0;i<6;i++)
            {
                int n=input.ReadInt32(),t=input.ReadInt32();
                if(i>=p.levels){Require(n==0&&t==0,"padding");continue;}
                Require(n>0&&n<=65534&&t>0&&t<=131068&&
                        (i==0||n<=p.vertices[i-1]&&t<=p.triangles[i-1]),"mesh counts");
                p.vertices[i]=n;
                p.triangles[i]=t;
            }
            p.bytes=input.ReadInt32();
            p.packed=input.ReadInt32();
            digest=input.ReadBytes(32);
            p.offset=checked((int)input.BaseStream.Position);
            Require(digest.Length==32&&p.bytes==26*p.vertices[0]+6*p.triangles[0]&&
                    p.packed>0&&p.packed<=p.bytes+512&&
                    p.offset+p.packed<=input.BaseStream.Length,"page size");
            return p;
        }
    }

    static void Require(bool pass,string label)
    {
        if(!pass)throw new InvalidDataException("Escarpment.bin | "+label);
    }

    // The normal queue has two in-flight charts. Reserve room for both
    // compressed pages, raw bytes and expanded vertices without retaining
    // a whole emergency warp in process-wide worker-thread pools.
    public sealed class Buffers
    {
        internal readonly ArrayPool<byte> bytes=ArrayPool<byte>.Create(1<<20,6);
        internal readonly ArrayPool<ushort> words=ArrayPool<ushort>.Create(1<<19,2);
    }

    public sealed class Chart:IDisposable
    {
        public readonly Page page;
        internal readonly ArrayPool<byte> bytes;
        internal readonly ArrayPool<ushort> words;
        internal byte[] points;
        internal ushort[] faces;

        internal Chart(Page p,Buffers buffers)
        {
            page=p;
            bytes=buffers?.bytes??ArrayPool<byte>.Shared;
            words=buffers?.words??ArrayPool<ushort>.Shared;
        }
        public void Dispose()
        {
            if(points!=null){bytes.Return(points);points=null;}
            if(faces!=null){words.Return(faces);faces=null;}
        }

        // Only the innermost mesh is also a MeshCollider. It has a single
        // submesh and stays readable for Physics.BakeMesh until evicted.
        public Mesh Build(int first,int count,bool physical)
        {
            Require(first>=0&&count>0&&first+count<=page.levels&&(!physical||first==0&&count==1),
                    "tier range");
            int offset=0,indices=0;
            for(int i=0;i<first+count;i++)
            {
                if(i<first)offset+=page.triangles[i]*3;
                else indices+=page.triangles[i]*3;
            }
            int n=page.vertices[first];
            var bounds=page.area;
            bounds.Expand(.14f);
            var storage=Mesh.AllocateWritableMeshData(1);
            const MeshUpdateFlags mode=MeshUpdateFlags.DontRecalculateBounds;
            try
            {
                var data=storage[0];
                data.SetVertexBufferParams(n,Layout);
                data.SetIndexBufferParams(indices,IndexFormat.UInt16);
                Unity.Collections.NativeArray<byte>.Copy(points,0,data.GetVertexData<byte>(),0,Width*n);
                Unity.Collections.NativeArray<ushort>.Copy(faces,offset,data.GetIndexData<ushort>(),0,indices);
                data.subMeshCount=count;
                int start=0;
                for(int i=0;i<count;i++)
                {
                    int length=page.triangles[first+i]*3;
                    data.SetSubMesh(i,new SubMeshDescriptor(start,length,MeshTopology.Triangles)
                    {bounds=bounds,vertexCount=page.vertices[first+i]},mode);
                    start+=length;
                }
            }
            catch{storage.Dispose();throw;}
            var mesh=new Mesh();
            Mesh.ApplyAndDisposeWritableMeshData(storage,mesh,mode);
            mesh.bounds=bounds;
            mesh.UploadMeshData(!physical);
            return mesh;
        }
    }

    // Pure managed work. The streaming thread never calls Unity object APIs.
    public static Chart Decode(Page p,byte[] content,byte[] digest=null,Buffers buffers=null)
    {
        var chart=new Chart(p,buffers);
        byte[] raw=chart.bytes.Rent(p.bytes);
        try
        {
            using(var input=new MemoryStream(content,0,p.packed,false))
            using(var zip=new DeflateStream(input,CompressionMode.Decompress))
            {
                int pos=0;
                while(pos<p.bytes)
                {
                    int n=zip.Read(raw,pos,p.bytes-pos);
                    Require(n>0,"incomplete stream");
                    pos+=n;
                }
                Require(zip.ReadByte()==-1,"extra data");
            }
            if(digest!=null)
            {
                using var sha=SHA256.Create();
                var hash=sha.ComputeHash(raw,0,p.bytes);
                for(int i=0;i<hash.Length;i++)Require(hash[i]==digest[i],"content digest");
            }
            int nv=p.vertices[0],nt=p.triangles[0],total=0;
            foreach(int n in p.triangles)total+=n*3;
            var v=chart.points=chart.bytes.Rent(Width*nv);
            var f=chart.faces=chart.words.Rent(total);
            int End(int i)=>raw[nv*24+i]|(raw[nv*25+i]<<8);
            // Position, pigment and octant-independent signed normal. The
            // original UV is retained in the archive. The stone shader is
            // entirely world-mapped, so it needs no extra UV stream.
            for(int j=0;j<20;j++)
            {
                int src=nv*(j<16?j:j+4);
                for(int i=0,k=j<16?j:j+12;i<nv;i++,k+=Width)v[k]=raw[src+i];
            }
            int tier=p.levels-1;
            for(int i=0,k=0;i<nv;i++,k+=Width)
            {
                while(tier>0&&i>=p.vertices[tier])tier--;
                int goal=End(i);
                Require(goal<p.vertices[tier],"edge target");
                int from=Width*goal;
                Buffer.BlockCopy(v,from,v,k+16,12);
                Buffer.BlockCopy(v,from+12,v,k+32,4);
                Buffer.BlockCopy(v,from+28,v,k+36,3);
                v[k+39]=(byte)tier;
            }
            for(int j=0;j<3;j++)
            {
                int a=26*nv+j*2*nt,b=a+nt;
                for(int i=0,k=j;i<nt;i++,k+=3)
                {
                    int q=raw[a+i]|(raw[b+i]<<8);
                    Require(q<nv,"source index");
                    f[k]=(ushort)q;
                }
            }
            int read=0,written=nt*3;
            for(int i=1;i<p.levels;i++)
            {
                int limit=p.vertices[i],start=written;
                while(read<start)
                {
                    int a=f[read++],b=f[read++],c=f[read++];
                    if(a>=limit)a=End(a);
                    if(b>=limit)b=End(b);
                    if(c>=limit)c=End(c);
                    if(a==b||a==c||b==c)continue;
                    Require(a<limit&&b<limit&&c<limit&&written+3<=total,"collapsed index");
                    f[written++]=(ushort)a;
                    f[written++]=(ushort)b;
                    f[written++]=(ushort)c;
                }
                Require(written-start==p.triangles[i]*3,"collapsed face count");
            }
            return chart;
        }
        catch{chart.Dispose();throw;}
        finally{chart.bytes.Return(raw);}
    }
}
