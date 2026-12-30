using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using Unity.Burst;
using Unity.Collections;
using Unity.Jobs;
using Unity.Mathematics;
using UnityEngine;
using static IslandPlants;
using Clock=System.Diagnostics.Stopwatch;

// CPU-only gather. Keep the existing screen/terrain/cell rejection and
// RenderMeshInstanced path. The inner loop writes the original per-surface
// order and the same 16-float matrix layout into reusable native arrays.
internal sealed class IslandHarvest:IDisposable
{
    struct Span
    {
        public int first,last;
        public bool periodic,mineral;
    }
    struct Chain {public int first,last;}
    struct Batch
    {
        public int next,count;
        public Vector3 min,max;
    }
    [BurstCompile(FloatMode=FloatMode.Strict,FloatPrecision=FloatPrecision.High)]
    struct Gather:IJob
    {
        [ReadOnly] public NativeArray<Cell> cells;
        [ReadOnly] public NativeArray<Span> groups;
        [ReadOnly] public NativeArray<Tier> bands;
        [ReadOnly] public NativeArray<float> boxes;
        [ReadOnly] public NativeArray<byte> turf,canopy;
        [ReadOnly] public NativeArray<int> visible;
        public int size;
        public bool reference,rim,trace,pivotRocks;
        public Vector3 eye;
        public float bentSq,slopeSq;
        public Face left,right,bottom,top,near,far;
        public NativeArray<Chain> heads;
        public NativeArray<Batch> batches;
        public NativeArray<Matrix4x4> matrices;
        public NativeArray<int> total;
        int pages;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        bool Visible(in Vector3 p,in Vector3 e)
        {
            return !(left.Outside(p,e)||right.Outside(p,e)||bottom.Outside(p,e)||
                     top.Outside(p,e)||near.Outside(p,e)||far.Outside(p,e));
        }
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        bool CrownVisible(Vector3 p,int n)
        {
            int lo=canopy[n+2],hi=canopy[n+3];
            p.y+=(hi-lo)*.0625f;
            Vector3 ext=new Vector3(canopy[n]*.125f,(hi+lo)*.0625f,canopy[n+1]*.125f);
            return Visible(p,ext);
        }
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        void Push(int unit,in Vector3 at,int row,in Vector3 centre,in Vector3 ext,float scale=1f)
        {
            var span=heads[unit];
            int i=span.last;
            var b=i<0?default:batches[i];
            if(i<0||b.count==Pack)
            {
                // Signal a complete retry before submitting any page. Never
                // truncate the tail of a plant stream, even for proof cameras.
                if(pages>=batches.Length){pages=batches.Length+1;return;}
                if(i<0)span.first=pages;
                else
                {
                    b.next=pages;
                    batches[i]=b;
                }
                span.last=i=pages++;
                heads[unit]=span;
                b=new Batch{next=-1,min=centre-ext,max=centre+ext};
            }
            else
            {
                b.min.x=math.min(b.min.x,centre.x-ext.x);
                b.min.y=math.min(b.min.y,centre.y-ext.y);
                b.min.z=math.min(b.min.z,centre.z-ext.z);
                b.max.x=math.max(b.max.x,centre.x+ext.x);
                b.max.y=math.max(b.max.y,centre.y+ext.y);
                b.max.z=math.max(b.max.z,centre.z+ext.z);
            }
            var m=new Matrix4x4();
            m.m00=1+(row&1023)/65536f;
            m.m22=1+(row>>10)/65536f;
            m.m11=scale;
            m.m03=at.x;m.m13=at.y;m.m23=at.z;m.m33=1;
            matrices[i*Pack+b.count++]=m;
            batches[i]=b;
        }

        [BurstDiscard] static void Managed(ref int mark){mark=0;}
        public void Execute()
        {
            int compiled=1;
            Managed(ref compiled);
            total[0]=compiled;
            int native=0;
            pages=0;
            for(int i=0;i<heads.Length;i++)heads[i]=new Chain{first=-1,last=-1};
            for(int id=0;id<size;id++)
            {
                if(pages>batches.Length)break;
                var c=cells[visible[id]];
                var g=groups[c.kind];
                float reach=bands[g.last].limitSq;
                int blade=c.turf,submitted=0,end=c.row+c.count;
                for(int r=c.row;r<end;r++)
                {
                    int n=6*r;
                    Vector3 p=new Vector3(boxes[n],boxes[n+1],boxes[n+2]);
                    Vector3 e=new Vector3(boxes[n+3],boxes[n+4],boxes[n+5]);
                    if(g.periodic)
                    {
                        int h=turf[blade]+(turf[blade+1]<<8)-32768;
                        int height=turf[blade+2];
                        blade+=3;
                        if(height==0)continue;
                        p.x+=c.at.x;p.z+=c.at.z;
                        p.y=h*(1f/128);e.y=height*.25f;
                    }
                    double dx=(double)p.x-eye.x,dy=(double)p.y-eye.y,dz=(double)p.z-eye.z;
                    double xz=dx*dx+dz*dz;
                    double d=xz+dy*dy;
                    if(d>reach||rim&&BelowGarden(p,e,slopeSq)||!reference&&!Visible(p,e))continue;
                    if(g.mineral&&!pivotRocks)d=ReefDistance(d,bands[g.first].beginSq,e,dx,dy,dz);
                    int rank=g.first;
                    if(g.periodic)rank+=xz<bentSq?0:1;
                    else while(rank<g.last&&d>=bands[rank].limitSq)rank++;
                    var t=bands[rank];
                    bool keep=rank!=g.first||g.periodic||c.turf<0||reference||CrownVisible(p,c.turf+4*(r-c.row));
                    if(keep)submitted|=1<<(rank-g.first);
                    if(g.mineral)
                    {
                        float scale=d>t.beginSq&&rank<g.last?
                            (float)(1.0+BlendWeight(d,t.beginSq,t.limitSq)):1f;
                        Push(t.unit,c.at,r,p,e,scale);
                    }
                    else if(!g.periodic&&d>t.beginSq)
                    {
                        int step=(int)Math.Round(256.0*BlendWeight(d,t.beginSq,t.limitSq));
                        float cut=step*(1f/512f);
                        if(keep&&step<256)Push(t.unit,c.at,r,p,e,2+cut);
                        if(step>0&&rank<g.last)
                        {
                            Push(bands[rank+1].unit,c.at,r,p,e,1+cut);
                            submitted|=1<<(rank+1-g.first);
                        }
                    }
                    else if(keep)Push(t.unit,c.at,r,p,e);
                }
                if(trace)for(int j=g.first;j<=g.last;j++)
                    if((submitted&(1<<(j-g.first)))!=0)native+=bands[j].groupTriangles;
            }
            total[1]=native;
            total[2]=pages;
        }
    }

    Gather job;
    bool seen,pending;
    int checks,cap;
    long verified,created,gathered;
    public void Create(IslandPlants owner,float[] support)
    {
        long begin=Clock.GetTimestamp();
        const Allocator load=Allocator.Persistent;
        job.pivotRocks=owner.pivotRocks;
        var list=new List<Tier>();
        var spans=new Span[owner.kinds.Length];
        for(int i=0;i<spans.Length;i++)
        {
            var g=owner.kinds[i];
            int first=list.Count;
            list.AddRange(g.levels);
            spans[i]=new Span{first=first,last=list.Count-1,periodic=g.periodic,mineral=g.mineral};
        }
        job.bands=new NativeArray<Tier>(list.ToArray(),load);
        job.groups=new NativeArray<Span>(spans,load);
        job.cells=new NativeArray<Cell>(owner.cells,load);
        job.boxes=new NativeArray<float>(support,load);
        job.turf=new NativeArray<byte>(owner.grass,load);
        job.canopy=new NativeArray<byte>(owner.crowns,load);
        job.visible=new NativeArray<int>(owner.cells.Length,load,NativeArrayOptions.UninitializedMemory);
        job.heads=new NativeArray<Chain>(owner.surfaces.Length,load);
        Reserve(96);
        job.total=new NativeArray<int>(3,load);
        created=Clock.GetTimestamp()-begin;
    }
    void Reserve(int pages)
    {
        if(job.matrices.IsCreated)job.matrices.Dispose();
        if(job.batches.IsCreated)job.batches.Dispose();
        job.batches=new NativeArray<Batch>(pages,Allocator.Persistent,NativeArrayOptions.UninitializedMemory);
        job.matrices=new NativeArray<Matrix4x4>(checked(pages*Pack),Allocator.Persistent,NativeArrayOptions.UninitializedMemory);
    }
    public void Dispose()
    {
        if(job.total.IsCreated)job.total.Dispose();
        if(job.matrices.IsCreated)job.matrices.Dispose();
        if(job.batches.IsCreated)job.batches.Dispose();
        if(job.heads.IsCreated)job.heads.Dispose();
        if(job.visible.IsCreated)job.visible.Dispose();
        if(job.canopy.IsCreated)job.canopy.Dispose();
        if(job.turf.IsCreated)job.turf.Dispose();
        if(job.boxes.IsCreated)job.boxes.Dispose();
        if(job.cells.IsCreated)job.cells.Dispose();
        if(job.groups.IsCreated)job.groups.Dispose();
        if(job.bands.IsCreated)job.bands.Dispose();
        job=default;
        if(checks>0)Debug.Log($"[Harvest] Verified {checks} rebuilt views, {verified} instance matrices");
    }
    public void Reset()=>job.size=0;
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public void Select(int i)=>job.visible[job.size++]=i;

    public void GatherRoots(Vector3 eye,bool rim,bool whole,bool trace,float bent,float slope,
                            Face left,Face right,Face bottom,Face top,Face near,Face far)
    {
        job.eye=eye;
        job.rim=rim;
        job.reference=whole;
        job.trace=trace;
        job.bentSq=bent;
        job.slopeSq=slope;
        job.left=left;job.right=right;job.bottom=bottom;job.top=top;job.near=near;job.far=far;
        // Run synchronously. There is no queue, fence wait or one-frame
        // lag between the current camera and its draw list.
        long begin=trace||!seen?Clock.GetTimestamp():0;
        job.Run();
        while(job.total[2]>job.batches.Length)
        {
            Reserve(checked(job.batches.Length*2));
            job.Run();
        }
        if(!seen||(trace&&cap!=job.matrices.Length))
        {
            gathered=Clock.GetTimestamp()-begin;
            cap=job.matrices.Length;
            pending=true;
            seen=true;
        }
    }
    public int Amount(int slot)
    {
        int rows=0;
        for(int k=job.heads[slot].first;k>=0;k=job.batches[k].next)rows+=job.batches[k].count;
        return rows;
    }
    public void Count(Stream[] streams,out int native,out int roots,out int draws,out int triangles)
    {
        native=job.total[1];
        roots=triangles=0;
        draws=job.total[2];
        for(int i=0;i<streams.Length;i++)
            for(int k=job.heads[i].first;k>=0;k=job.batches[k].next)
            {
                int n=job.batches[k].count;
                roots+=n;triangles+=n*streams[i].triangles;
            }
    }
    public void Submit(Camera view,Stream[] streams)
    {
        long begin=pending?Clock.GetTimestamp():0;
        var rows=job.matrices;
        for(int i=0;i<streams.Length;i++)
        {
            var s=streams[i];
            var parameters=s.parameters;
            parameters.camera=view;
            for(int k=job.heads[i].first;k>=0;k=job.batches[k].next)
            {
                var b=job.batches[k];
                var bounds=new Bounds();
                bounds.SetMinMax(b.min,b.max);
                parameters.worldBounds=bounds;
                Graphics.RenderMeshInstanced(parameters,s.mesh,0,rows,b.count,k*Pack);
            }
        }
        if(pending)
        {
            double rate=1000.0/Clock.Frequency;
            double submit=(Clock.GetTimestamp()-begin)*rate;
            Debug.Log(FormattableString.Invariant($"[Harvest] Burst={job.total[0]} capacity={cap} pages={job.total[2]} create={created*rate:F4}ms run={gathered*rate:F4}ms submit={submit:F4}ms"));
            pending=false;
            created=0;
        }
    }
    public void Compare(Stream[] streams)
    {
        for(int i=0;i<streams.Length;i++)
        {
            var s=streams[i];
            int page=0;
            for(int k=job.heads[i].first;k>=0;k=job.batches[k].next)
            {
                if(page>s.page)throw new InvalidOperationException("Harvest extra page "+i);
                var b=job.batches[k];
                var a=s.pages[page++];
                if(a.count!=b.count||!a.minimum.Equals(b.min)||!a.maximum.Equals(b.max))
                    throw new InvalidOperationException("Harvest envelope "+i);
                for(int j=0;j<b.count;j++)
                {
                    var x=a.matrix[j];var y=job.matrices[k*Pack+j];
                    if(x.Equals(y))continue;
                    int field=0;
                    while(field<16&&x[field].Equals(y[field]))field++;
                    string detail=field<16?$" field={field} expected={x[field]:R} actual={y[field]:R}":"";
                    throw new InvalidOperationException($"Harvest placement {i}/{page}/{j}{detail} eye={job.eye:F6}");
                }
                verified+=b.count;
            }
            if(page!=s.page+1)throw new InvalidOperationException("Harvest missing page "+i);
        }
        checks++;
    }
}
