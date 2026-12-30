using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using Unity.Collections;
using Unity.Jobs;
using UnityEngine;
using UnityEngine.Rendering;
using Page=IslandCliffCharts.Page;
using Chart=IslandCliffCharts.Chart;
using Stopwatch=System.Diagnostics.Stopwatch;

// Standalone coast. The permanent outer charts close every page before
// streaming starts. Original sector renderers and colliders remain the
// fallback if either the supplement or the local chart is unavailable.
[DefaultExecutionOrder(-111)]
[DisallowMultipleComponent]
public sealed class IslandEscarpment:MonoBehaviour
{
    [Serializable] public sealed class Sector
    {
        public Bounds area;
        public Renderer near,far;
        public MeshCollider coarse;
        public Material paint;
        [NonSerialized] internal Block[] members;
        [NonSerialized] internal bool replaced,drawing,warm,solid;
    }

    internal sealed class Block
    {
        public Page page;
        public Sector group;
        public Mesh full,middle;
        public MeshCollider shell;
        public Task<Chart> task;
        public JobHandle cook;
        public bool baking,held;
        // Both meshes are owned here. Their references are cleared on
        // eviction, so this test needs no engine call per dormant page.
        public bool high=>full is not null;
        public bool resident=>middle is not null;
        public bool needsHigh=>!high&&(group.warm||eyeSq<Detail*Detail);
        public float progress,eyeSq;
        public int tier;
        public float fold;
    }

    // Include the maximum shoulder extension, predicted arc, capsule and
    // remaining movement in the current substep. The 8.5 m lead beyond
    // that ring starts background cooking before normal travel reaches it.
    const float Guard=12f,Contact=20.5f,Retain=32f;
    const float Prefetch=75f,Release=92f;
    const float Detail=15f,DetailRelease=25f;
    const MeshColliderCookingOptions Options=MeshColliderCookingOptions.CookForFasterSimulation|
            MeshColliderCookingOptions.EnableMeshCleaning|MeshColliderCookingOptions.WeldColocatedVertices|
            MeshColliderCookingOptions.UseFastMidphase;
    static readonly float[] Bands={10f,24f,55f,124f,271f};
    static readonly int Roll=Shader.PropertyToID("_WI_CliffRoll");
    static IslandEscarpment active;
    public static bool ReferenceCoast {get;set;}
    // Study readings are sampled after the main camera, never by an
    // auxiliary reflection. Counts refer only to the replacement pages.
    public struct Snapshot
    {
        public int resident,highest,cold,draws,triangles,urgent,swaps;
        public double cpuMs,contactMs;
    }
    public static Snapshot Metrics
    {
        get
        {
            var a=active;
            if(!a||!a.study)return default;
            return new Snapshot {
                resident=a.loads-a.drops,highest=a.detailed-a.retired,
                cold=a.coldPages,draws=a.submitted,triangles=a.triangles,
                urgent=a.urgent,swaps=a.changes,cpuMs=a.frameMs,
                contactMs=a.contactTick==Time.frameCount?a.contactMs:0
            };
        }
    }
    [HideInInspector] public TextAsset archive;
    [HideInInspector] public Sector[] sectors;
    [HideInInspector] public Page[] pages;
    readonly Plane[] planes=new Plane[6];
    readonly List<Block> pending=new();
    Block[] blocks;
    IslandCliffCharts.Buffers buffers;
    NativeArray<byte> source;
    MaterialPropertyBlock properties;
    IslandPlants plants;
    Vector3 lastFeet,lastEye;
    bool running,study,trace,looked,stepped,dirty,preheating,draining;
    bool refining,serialUpload;
    float lastScale;
    int layer,tick=-1,lastSeen,loads,drops,urgent,changes,discarded;
    int detailed,retired,submitted,triangles,screened,coldPages,contactTick=-1;
    double frameMs,contactMs;

    struct Bake:IJob
    {
        public int mesh;
        public void Execute()=>Physics.BakeMesh(mesh,false,Options);
    }

    public static void Prepare(in Vector3 feet)
    {
        if(active==null||!active.running)return;
        if(active.stepped&&(feet-active.lastFeet).sqrMagnitude<.16f)return;
        long begin=active.study?Stopwatch.GetTimestamp():0;
        try
        {
            active.ContactAt(feet);
            if(active.study)
            {
                if(active.contactTick!=Time.frameCount)
                {
                    active.contactTick=Time.frameCount;
                    active.contactMs=0;
                }
                active.contactMs+=(Stopwatch.GetTimestamp()-begin)*(1000.0/Stopwatch.Frequency);
            }
        }
        catch(Exception e){active.Fail(e);}
    }

    void OnEnable()
    {
        if(!archive||sectors==null||sectors.Length==0||pages==null||pages.Length==0)return;
        var args=Environment.GetCommandLineArgs();
        study=Array.IndexOf(args,"-wi-study")>=0;
        serialUpload=study&&Array.IndexOf(args,"-wi-coast-serial")>=0;
        trace=study&&Array.IndexOf(args,"-wi-plantstats")>=0;
        if(study&&Array.IndexOf(args,"-wi-old-coast")>=0)return;
        try
        {
            source=archive.GetData<byte>();
            plants=GetComponent<IslandPlants>();
            layer=sectors[0].near.gameObject.layer;
            properties??=new MaterialPropertyBlock();
            blocks=new Block[pages.Length];
            int[] counts=new int[sectors.Length];
            foreach(var page in pages)
            {
                if(!page.distant||page.distant.subMeshCount!=page.levels-3||
                        !page.distant.HasVertexAttribute(VertexAttribute.TexCoord5)||
                        !page.distant.HasVertexAttribute(VertexAttribute.TexCoord1)||
                        page.distant.GetVertexAttributeFormat(VertexAttribute.TexCoord1)!=VertexAttributeFormat.Float32||
                        page.distant.GetVertexAttributeDimension(VertexAttribute.TexCoord1)!=3||
                        page.offset<0||page.packed<=0||page.offset>source.Length-page.packed)
                    throw new InvalidDataException("Coast page or outer mesh");
                counts[page.sector]++;
            }
            for(int j=0;j<counts.Length;j++)
            {
                var sector=sectors[j];
                if(!sector.near||!sector.far||!sector.coarse||!sector.paint||
                    !sector.coarse.enabled||!sector.paint.IsKeywordEnabled("WI_ESCARPMENT")||counts[j]==0)
                    throw new InvalidDataException("Coast sector "+j);
                sector.members=new Block[counts[j]];
            }
            for(int i=0;i<blocks.Length;i++)
            {
                var page=pages[i];
                var sector=sectors[page.sector];
                var item=blocks[i]=new Block{page=page,group=sector,eyeSq=float.MaxValue,tier=page.levels-1};
                sector.members[--counts[page.sector]]=item;
            }
            buffers=new IslandCliffCharts.Buffers();
            running=true;
            stepped=looked=preheating=draining=refining=false;
            tick=-1;
            active=this;
            Camera.onPreCull+=View;
            if(trace)
            {
                long distant=0,allocated=0;
                foreach(var p in pages)
                {
                    distant+=p.vertices[3]*IslandCliffCharts.Width;
                    for(int i=3;i<p.levels;i++)distant+=p.triangles[i]*6;
                    allocated+=UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(p.distant);
                }
                Debug.Log("[Coast] "+pages.Length+" pages, "+sectors.Length+" sectors, "+source.Length+
                          " packed bytes, outerGeometry="+distant+" outerProfiler="+allocated);
            }
        }
        catch(Exception e){Fail(e);}
    }

    void OnDisable()=>Stop();
    void Fail(Exception e)
    {
        Debug.LogError("[Coast] Restoring native groups. "+e.Message);
        Stop();
    }
    void Stop()
    {
        Camera.onPreCull-=View;
        if(active==this)active=null;
        if(!running){blocks=null;source=default;buffers=null;return;}
        running=false;
        foreach(var sector in sectors)
        {
            if(sector==null)continue;
            Replace(sector,false);
            Switch(sector,false);
            sector.warm=sector.drawing=false;
        }
        Sync();
        foreach(var q in pending)
        {
            try{q.task.GetAwaiter().GetResult().Dispose();}
            catch(Exception e){Debug.LogWarning("[Coast] "+e.Message);}
            q.task=null;
        }
        pending.Clear();
        foreach(var q in blocks)ReleaseBlock(q);
        foreach(var sector in sectors)sector.members=null;
        blocks=null;
        buffers=null;
        source=default;
        if(trace)Debug.Log("[Coast] loaded="+loads+" released="+drops+" detailed="+detailed+" retired="+retired+
                           " immediate="+urgent+" contact swaps="+changes+" discarded="+discarded);
    }

    static void Replace(Sector g,bool visible)
    {
        if(g.replaced==visible)return;
        g.replaced=visible;
        if(g.near)g.near.forceRenderingOff=visible;
        if(g.far)g.far.forceRenderingOff=visible;
    }

    // No engine object crosses the compressed-data worker boundary.
    static Chart Expand(IslandCliffCharts.Buffers pool,Page page,byte[] bytes)
    {
        try{return IslandCliffCharts.Decode(page,bytes,null,pool);}
        finally{pool.bytes.Return(bytes);}
    }
    void Request(Block q)
    {
        if(q.task!=null||q.resident&&!q.needsHigh)return;
        var p=q.page;
        var pool=buffers;
        var bytes=pool.bytes.Rent(p.packed);
        try
        {
            NativeArray<byte>.Copy(source,p.offset,bytes,0,p.packed);
            q.task=Task.Run(()=>Expand(pool,p,bytes));
        }
        catch{pool.bytes.Return(bytes);throw;}
        pending.Add(q);
    }

    void Accept(Block q)
    {
        pending.Remove(q);
        var job=q.task;
        q.task=null;
        using var data=job.GetAwaiter().GetResult();
        // The eye may have teleported while this page was inflating.
        if(!q.group.warm&&q.eyeSq>Release*Release){discarded++;return;}
        refining=true;
        // A page only approaching the outer transition does not need
        // the most expensive level or a readable physical copy yet.
        if(!q.resident)
        {
            q.middle=data.Build(1,2,false);
            loads++;
        }
        if(q.needsHigh)
        {
            q.full=data.Build(0,1,true);
            detailed++;
        }
        if(q.group.warm)BakeContact(q);
    }

    static void BakeContact(Block q)
    {
        if(q.baking||q.shell||!q.high)return;
        q.cook=new Bake{mesh=q.full.GetInstanceID()}.Schedule();
        q.baking=true;
    }
    static void Attach(Block q)
    {
        if(q.shell)return;
        if(q.baking){q.cook.Complete();q.baking=false;}
        var item=new GameObject("Escarpment_"+q.page.source+"_"+q.page.part);
        item.transform.SetParent(q.group.coarse.transform.parent,false);
        item.layer=q.group.coarse.gameObject.layer;
        q.shell=item.AddComponent<MeshCollider>();
        q.shell.enabled=false;
        q.shell.cookingOptions=Options;
        q.shell.sharedMesh=q.full;
    }
    void ReleaseContact(Block q)
    {
        if(q.baking){q.cook.Complete();q.baking=false;}
        if(q.shell)
        {
            q.shell.enabled=false;
            q.shell.sharedMesh=null;
            Destroy(q.shell.gameObject);
            q.shell=null;
        }
        if(q.high){Destroy(q.full);q.full=null;retired++;}
    }
    void ReleaseBlock(Block q)
    {
        ReleaseContact(q);
        if(q.resident){Destroy(q.middle);q.middle=null;drops++;}
    }

    void Switch(Sector g,bool fine)
    {
        if(g.solid==fine)return;
        // Change the entire sector between simulations. No query sees a
        // hole or two intersecting shells while its neighbours are loading.
        if(fine)foreach(var q in g.members)Attach(q);
        if(g.coarse)g.coarse.enabled=!fine;
        foreach(var q in g.members)if(q.shell)q.shell.enabled=fine;
        g.solid=fine;
        dirty=true;
        changes++;
    }
    void Sync()
    {
        if(!dirty)return;
        Physics.SyncTransforms();
        dirty=false;
    }
    void Warm(Sector g,bool now)
    {
        if(g.solid)return;
        g.warm=true;
        foreach(var q in g.members)
        {
            if(q.high)BakeContact(q);
            else if(now)Request(q);
        }
        bool done=true;
        foreach(var q in g.members)
        {
            if(now&&q.task!=null){urgent++;Accept(q);}
            if(!q.high||q.baking&&!q.cook.IsCompleted)done=false;
        }
        if(done||now)Switch(g,true);
        else preheating=true;
    }
    void ContactAt(in Vector3 feet)
    {
        stepped=true;
        lastFeet=feet;
        foreach(var g in sectors)
        {
            float d=g.area.SqrDistance(feet);
            if(d<Retain*Retain)
            {
                d=float.MaxValue;
                foreach(var q in g.members)d=Mathf.Min(d,q.page.area.SqrDistance(feet));
            }
            if(d<Contact*Contact)Warm(g,d<Guard*Guard);
            else if(g.warm&&d>Retain*Retain)
            {
                g.warm=false;
                draining=true;
                Switch(g,false);
            }
        }
        Sync();
    }

    void Service()
    {
        // Upload independently of the draw path. Contact prefetch begins
        // at the full physical distance even on a wide lens looking away.
        // Upload older ready pages first. A newly queued decode used to
        // overtake an already finished page on every turn of the queue.
        // A second near-field page can use remaining upload time. Never
        // wait for unfinished work in the render callback.
        if(serialUpload)
        {
            for(int i=pending.Count-1;i>=0;i--)if(pending[i].task.IsCompleted)
            {
                Accept(pending[i]);
                break;
            }
        }
        else if(pending.Count>0)
        {
            long begin=Stopwatch.GetTimestamp();
            bool uploaded=false;
            for(int i=0;i<pending.Count;)
            {
                var page=pending[i];
                if(!page.task.IsCompleted){i++;continue;}
                if(uploaded&&!page.group.warm&&page.eyeSq>=Prefetch*Prefetch)break;
                Accept(page);
                if(uploaded||Stopwatch.GetTimestamp()-begin>=Stopwatch.Frequency/2000)break;
                uploaded=true;
            }
        }
        preheating=false;
        foreach(var g in sectors)if(g.warm&&!g.solid)Warm(g,false);
        Sync();
        draining=false;
        foreach(var q in blocks)
            if(q.resident&&!q.group.warm&&q.eyeSq>DetailRelease*DetailRelease&&(!q.held||q.tier>=1))
            {
                if(q.baking&&!q.cook.IsCompleted)draining=true;
                else if(q.eyeSq>Release*Release&&(!q.held||q.tier>=3))ReleaseBlock(q);
                else if(q.high)ReleaseContact(q);
            }
        while(pending.Count<2)
        {
            float best=float.MaxValue;
            Block next=null;
            foreach(var q in blocks)
            {
                if(q.task!=null||q.resident&&!q.needsHigh)continue;
                float score=q.group.warm?q.page.area.SqrDistance(lastFeet)-1e6f:q.eyeSq;
                if(score>=best||score>=Prefetch*Prefetch)continue;
                best=score;
                next=q;
            }
            if(next==null)break;
            Request(next);
        }
    }

    void UpdateLevel(Block q,float slope,bool snap,bool advance)
    {
        int cap=q.page.levels-1;
        int nearest=q.high?0:q.resident?1:3;
        int i=nearest;
        while(i<cap&&slope>=Bands[i])i++;
        float target=i;
        if(i<cap)target+=Mathf.SmoothStep(0,1,(slope/Bands[i]-.746f)/.254f);
        if(snap||!q.held||q.progress<nearest)q.progress=target;
        else if(advance)q.progress=Mathf.MoveTowards(q.progress,target,Time.unscaledDeltaTime*11.5f);
        q.tier=Mathf.Min((int)q.progress,cap);
        q.fold=q.progress-q.tier;
        q.held=true;
        if(q.progress!=target)refining=true;
    }
    void Paint(Camera cam,Sector g,IslandBank relief=null,bool measure=false)
    {
        if(g.members.Length>1)
        {
            var area=g.area;
            area.Expand(2.4f);
            if(!GeometryUtility.TestPlanesAABB(planes,area))return;
        }
        var rp=new RenderParams(g.paint){
            camera=cam,layer=layer,shadowCastingMode=ShadowCastingMode.Off,receiveShadows=false,
            lightProbeUsage=LightProbeUsage.Off,reflectionProbeUsage=ReflectionProbeUsage.Off,
            motionVectorMode=MotionVectorGenerationMode.ForceNoMotion,matProps=properties
        };
        foreach(var q in g.members)
        {
            var area=q.page.area;
            // Cover an extra pixel at the widest permitted projection in
            // case a jittered lens shares a non-jittered culling matrix.
            area.Expand(2.4f);
            if(!GeometryUtility.TestPlanesAABB(planes,area))continue;
            if(relief!=null&&relief.Hidden(area.center,area.extents)){screened++;continue;}
            int i=q.tier;
            Mesh mesh=i==0?q.full:i<3?q.middle:q.page.distant;
            int sub=i==0?0:i<3?i-1:i-3;
            rp.worldBounds=area;
            properties.SetFloat(Roll,i+q.fold*.5f);
            Graphics.RenderMesh(rp,mesh,sub,Matrix4x4.identity);
            if(measure)
            {
                submitted++;
                triangles+=q.page.triangles[i];
                if((!q.resident&&q.eyeSq<55f*55f)||(!q.high&&q.eyeSq<10f*10f))coldPages++;
            }
        }
    }
    void Indoor()
    {
        if(tick==Time.frameCount)return;
        // Do not churn every time a narrow doorway leaves the viewport.
        // A jump to the interior releases distant pages even if the Field
        // layer will not be drawn again for the entire visit.
        if(looked)
        {
            if(Time.frameCount-lastSeen<=8&&(!stepped||(lastFeet-lastEye).sqrMagnitude<Guard*Guard))return;
            foreach(var g in sectors){g.drawing=false;Replace(g,false);}
            foreach(var q in blocks){q.eyeSq=float.MaxValue;q.held=false;}
            looked=false;
            draining=true;
        }
        if(pending.Count==0&&!draining&&!preheating)return;
        tick=Time.frameCount;
        Service();
        if(trace&&tick%120==0)Stats();
    }
    void Stats()
    {
        int close=0,resident=0,contacts=0,cold=0;
        long graphical=0,readable=0,allocated=0;
        foreach(var q in blocks)
        {
            if(q.resident)
            {
                resident++;
                var p=q.page;
                graphical+=p.vertices[1]*IslandCliffCharts.Width+(p.triangles[1]+p.triangles[2])*6;
                allocated+=UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(q.middle);
                if(q.high)
                {
                    contacts++;
                    int contact=p.vertices[0]*IslandCliffCharts.Width+p.triangles[0]*6;
                    readable+=contact;
                    graphical+=contact;
                    allocated+=UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(q.full);
                }
                else if(q.eyeSq<10*10)cold++;
            }
            else if(q.eyeSq<55*55)cold++;
            if(q.held&&q.tier==0)close++;
        }
        Debug.Log("[Coast] step="+tick+" resident="+resident+" highest="+contacts+" close="+close+" pending="+pending.Count+
                  " loading="+cold+" promotions="+loads+" drops="+drops+" emergency="+urgent+" contact="+changes+
                  " innerGeometry="+graphical+" readable="+readable+" innerProfiler="+allocated+" discarded="+discarded+
                  " detailed="+detailed+" retired="+retired+" draws="+submitted+" triangles="+triangles+" screened="+screened);
    }
    void View(Camera cam)
    {
        if(!running||!cam)return;
        bool measure=false;
        long start=0;
        try
        {
            bool main=cam.cameraType==CameraType.Game&&cam.CompareTag("MainCamera");
            measure=main&&study;
            if(measure)
            {
                start=Stopwatch.GetTimestamp();
                submitted=triangles=screened=coldPages=0;
            }
            if((cam.cullingMask&(1<<layer))==0)
            {
                if(main)Indoor();
                return;
            }
            GeometryUtility.CalculateFrustumPlanes(cam.cullingMatrix,planes);
            if(!main)
            {
                foreach(var s in sectors)if(s.replaced)Paint(cam,s);
                return;
            }
            if(study&&(ReferenceCoast||IslandPlants.ReferenceRelief))
            {
                foreach(var s in sectors)Replace(s,false);
                return;
            }
            Vector3 eye=cam.transform.position;
            var relief=plants?plants.TerrainBank(cam,eye):null;
            bool advance=tick!=Time.frameCount;
            float moved=(eye-lastEye).sqrMagnitude;
            bool snap=!looked||moved>4f*4f;
            lastSeen=Time.frameCount;
            float scale=Mathf.Clamp(Mathf.Tan(cam.fieldOfView*(Mathf.Deg2Rad*.5f))/.6494f,.36f,1.73f);
            // Rotation and projection jitter change the render frustum
            // but not any distance band. Keep their culling camera-local.
            bool select=!looked||moved>0||refining||scale!=lastScale;
            lastEye=eye;
            lastScale=scale;
            looked=true;
            float scaleSq=scale*scale;
            refining=false;
            foreach(var s in sectors)
            {
                if(select)
                {
                    bool any=false;
                    bool distant=(!s.drawing||snap)&&s.area.SqrDistance(eye)*scaleSq>272f*272f;
                    foreach(var q in s.members)
                    {
                        if(distant)
                        {
                            q.eyeSq=float.MaxValue;
                            q.held=false;
                            continue;
                        }
                        q.eyeSq=q.page.area.SqrDistance(eye)*scaleSq;
                        UpdateLevel(q,Mathf.Sqrt(q.eyeSq),snap,advance);
                        any|=q.tier<q.page.levels-1;
                    }
                    s.drawing=any;
                }
                Replace(s,s.drawing);
                if(s.drawing)Paint(cam,s,relief,measure);
            }
            if(advance)
            {
                tick=Time.frameCount;
                if(select||pending.Count>0||preheating||draining)Service();
                if(trace&&tick%120==0)Stats();
            }
        }
        catch(Exception e){Fail(e);}
        finally
        {
            if(measure)frameMs=(Stopwatch.GetTimestamp()-start)*(1000.0/Stopwatch.Frequency);
        }
    }
}
