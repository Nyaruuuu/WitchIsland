using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.Rendering;
using Clock=System.Diagnostics.Stopwatch;
using static UnityEngine.Mathf;

// Win64 only. A cell is a broad-phase bound, never a shared LOD decision.
// Use world distances from the original root (including on steep ground).
// The Windows build stores each native fallback as one template and exact placements.
[DefaultExecutionOrder(-110)]
[DisallowMultipleComponent]
public sealed class IslandPlants : MonoBehaviour
{
    // Internal same-frame comparison in IslandTraverse. Preserve distance
    // bands, density, clock and weather. Only bypass frustum rejection.
    public static bool ReferenceRoots {get;set;}
    public static bool ReferenceStems {get;set;}
    public static bool ReferenceMinerals {get;set;}
    // This comparison toggles only the terrain envelope. All other
    // distance, frustum and garden tests retain their current values.
    public static bool ReferenceBank {get;set;}
    // Garden proof draws the control first, before this frame has
    // submitted any instance pages. No changes to visibility or caches.
    internal static bool SkipInstancesForStudy {get;set;}
    [Serializable] public struct Cell
    {
        public Vector3 at,extent;
        // turf is an offset in grass for periodic cells, in crowns for
        // woody cells, or -1 when no secondary bound is necessary.
        public int row,count,kind,turf;
    }
    [Serializable] public struct Tile
    {
        public Vector3 centre,extent;
        public float reachSq;
        public int first,end;
    }
    [Serializable] public struct Tier
    {
        public float beginSq,limitSq;
        public int unit,groupTriangles;
    }
    [Serializable] public sealed class Kind
    {
        public bool periodic,mineral;
        public Tier[] levels;
    }
    [Serializable] public sealed class Surface
    {
        public Mesh mesh;
        public Material material,role,solid;
        public int triangles;
    }
    [HideInInspector] public GameObject[] native;
    [Serializable] public struct Reserve
    {
        public Transform model;
        // Position/scale pairs, excluding the first placement (the template).
        public Vector3[] pairs;
    }
    [HideInInspector] public Reserve[] reserve;
    bool quitting;
    void OnApplicationQuit()=>quitting=true;

    // Exceptional path only. Keep the same parents, names, order, transforms,
    // renderer settings, material references and child LOD bindings.
    void NativeGroups()
    {
        if(reserve!=null&&reserve.Length!=0)
        {
            int groups=0;
            foreach(var entry in reserve)
            {
                var model=entry.model;
                model.SetAsLastSibling();
                string prefix=model.name.Substring(0,model.name.Length-1);
                groups++;
                for(int i=0;i<entry.pairs.Length;i+=2)
                {
                    var instance=Instantiate(model,model.parent,false);
                    instance.name=prefix+(i/2+1);
                    instance.localPosition=entry.pairs[i];
                    instance.localScale=entry.pairs[i+1];
                    groups++;
                }
            }
            reserve=null;
            Debug.Log($"[Reserve] Restored {groups} native groups");
        }
        foreach(var root in native)if(root)root.SetActive(true);
    }
    [HideInInspector] public Tile[] tiles;
    [HideInInspector] public Cell[] cells;
    [HideInInspector] public Kind[] kinds;
    [HideInInspector] public Surface[] surfaces;
    [HideInInspector] public byte[] envelopes;
    // The repeating Tuft table stores only horizontal offsets. The three
    // bytes per placement contain signed terrain Y / 128 and a conservative
    // vertical half-extent / 4. Zero extent is a proven empty footprint.
    [HideInInspector] public byte[] grass;
    // X and Z radius, downward and upward reaches in eighths of a metre.
    [HideInInspector] public byte[] crowns;
    [HideInInspector] public byte[] bankData;
#if UNITY_EDITOR
    // Assembly-only hand-off to IslandLensBuilder. The rendering roots
    // remain the single source of both orientation and positive scale.
    [NonSerialized] public (Vector3 pos,Quaternion yaw,Vector3 scale,Mesh mesh,bool reef)[] cameraMinerals;
#endif

    // Unity may provide both forward and inverse matrices per instance.
    // Leave headroom in the 64 KiB D3D11 instance constant buffer.
    internal const int Pack=480;
    internal sealed class Block
    {
        public readonly Matrix4x4[] matrix=new Matrix4x4[Pack];
        public Vector3 minimum,maximum;
        public int count;
        public Block(){for(int i=0;i<matrix.Length;i++)matrix[i].m11=matrix[i].m33=1;}
    }
    internal sealed class Stream
    {
        public readonly List<Block> pages=new();
        public RenderParams parameters;
        readonly RenderParams shared,specific;
        public Mesh mesh;
        public int page,triangles;
        Block current;
        public Stream(Surface s,int layer,bool roles=false)
        {
            shared=new RenderParams(s.material){
                layer=layer,lightProbeUsage=LightProbeUsage.Off,
                reflectionProbeUsage=ReflectionProbeUsage.Off,
                motionVectorMode=MotionVectorGenerationMode.ForceNoMotion,
                shadowCastingMode=ShadowCastingMode.Off,receiveShadows=false
            };
            var selected=shared;
            if(roles&&s.role!=null)selected.material=s.role;
            if(s.solid!=null)selected.material=s.solid;
            specific=parameters=selected;
            mesh=s.mesh;triangles=s.triangles;
            Reset();
        }
        public void Select(bool control)=>parameters=control?shared:specific;
        public void Reset()
        {
            page=-1;current=null;
        }
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public void Push(in Vector3 at,int address,in Vector3 centre,in Vector3 ext,float coverage=1)
        {
            var b=current;
            if(b==null||b.count>=Pack)
            {
                if(++page==pages.Count)pages.Add(new Block());
                b=current=pages[page];b.count=0;
                b.minimum.x=centre.x-ext.x;b.minimum.y=centre.y-ext.y;b.minimum.z=centre.z-ext.z;
                b.maximum.x=centre.x+ext.x;b.maximum.y=centre.y+ext.y;b.maximum.z=centre.z+ext.z;
            }
            else
            {
                float loX=centre.x-ext.x,loY=centre.y-ext.y,loZ=centre.z-ext.z;
                float hiX=centre.x+ext.x,hiY=centre.y+ext.y,hiZ=centre.z+ext.z;
                if(loX<b.minimum.x)b.minimum.x=loX;
                if(loY<b.minimum.y)b.minimum.y=loY;
                if(loZ<b.minimum.z)b.minimum.z=loZ;
                if(hiX>b.maximum.x)b.maximum.x=hiX;
                if(hiY>b.maximum.y)b.maximum.y=hiY;
                if(hiZ>b.maximum.z)b.maximum.z=hiZ;
            }
            // Instances.cginc recovers these two integers exactly, including
            // when a compacted group crosses a 1024-record texture row.
            ref Matrix4x4 m=ref b.matrix[b.count++];
            m.m00=1+(address&1023)/65536f;
            m.m22=1+(address>>10)/65536f;
            // WI_STEM_BATCH rebuilds the physical Y scale from the root
            // table. Carry a complementary paper-screen cut in the free
            // diagonal here. A mineral carries its continuous vertex morph
            // instead. Keep the transform invertible and positive.
            m.m11=coverage;
            m.m03=at.x;m.m13=at.y;m.m23=at.z;
        }
        public void Submit(Camera view)
        {
            parameters.camera=view;
            for(int i=0;i<=page;i++)
            {
                var b=pages[i];
                var bound=new Bounds();
                bound.SetMinMax(b.minimum,b.maximum);
                parameters.worldBounds=bound;
                Graphics.RenderMeshInstanced(parameters,mesh,0,b.matrix,b.count);
            }
        }
    }

    // Root bounds and the colour/normal streams stay independent of the
    // micro-LOD matrix data. A rejected root never enters an instance page.
    readonly Plane[] planes=new Plane[6];
    // Six direct tests avoid indexing three arrays and making two managed
    // Vector3.Dot calls per plane on every moving camera update.
    internal struct Face
    {
        float x,y,z,d,ax,ay,az;
        public Face(Plane p)
        {
            Vector3 n=p.normal;x=n.x;y=n.y;z=n.z;
            d=p.distance+.025f;ax=Abs(x);ay=Abs(y);az=Abs(z);
        }
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public bool Outside(in Vector3 c,in Vector3 e)
        {
            // Use the same sum on both sides of a grazing frustum plane.
            return ((double)x*c.x+(double)y*c.y+(double)z*c.z)
                +((double)ax*e.x+(double)ay*e.y+(double)az*e.z)+d<0;
        }
    }
    Face left,right,bottom,top,near,far;
    Stream[] streams;
    IslandHarvest harvest;
    bool checkHarvest,skipTiming;
    float[] bounds;
    bool active,fullGroups,trace,noCache,valid,oldReference;
    bool studyRim,oldRim,announcedRim;
    internal bool pivotRocks;
    bool pairedStems;
    bool pairedMinerals,doubleMinerals;
    int[] stoneStreams;
    int stonePairs,stoneControl;
    long stoneRows;
    IslandBank bank;
    bool oldBank;
    int screened;
    int layer,groupsTested,groupsDrawn,instances,draws,triangles,nativeTriangles;
    int referenced,frames,rebuilt;
    double queryTicks,drawTicks;
    Matrix4x4 oldFrustum;
    float oldFactor;
    Vector3 oldEye;
    Camera lastCamera;
    bool started;
    // The lake mask, visible lake material and collision slab are separate
    // from this optional mirror subtree. Never disable them with the mirror.
    GameObject lakeReturn;
    int iceId,udonIceId;
    int driftId,driftFrame=-1;
    Renderer motes,openSea;
    static readonly int Ocean=Shader.PropertyToID("_WI_SubmergedSky");
    MeshCollider deepBed;
    Material bedTint;

    void BindSeabed(string[] args)
    {
        bool study=Has(args,"-wi-study");
        bool restored=!study||!Has(args,"-wi-old-abyss");
        bool bed=restored&&study&&Has(args,"-wi-seabed");
        if(bed)
        {
            var solid=transform.parent?transform.parent.Find("WI_NatureCollision/BedContact_Abyss"):null;
            var land=transform.Find("Terrain");
            var view=land?land.GetComponentInChildren<MeshRenderer>(true):null;
            if(!solid||!solid.TryGetComponent(out deepBed)||!deepBed.sharedMesh||
               !view||!view.sharedMaterial||!view.sharedMaterial.HasProperty("_WI_GroundCull"))
            {
                Debug.LogError("[Plants] Missing sea floor or landscape");
                bed=false;
            }
            else bedTint=view.sharedMaterial;
        }
        Shader.SetGlobalFloat(Ocean,bed?2f:restored?1f:0f);
    }
    void Seabed(Camera cam)
    {
        // This bed is a real collidable surface. Reuse its existing
        // vertex/index buffers, the original placement and terrain paint.
        // The old-state control is drawn first, before any submission.
        if(!bedTint||!cam.CompareTag("MainCamera")||Shader.GetGlobalFloat(Ocean)<1.5f)return;
        var rp=new RenderParams(bedTint){
            camera=cam,layer=layer,shadowCastingMode=ShadowCastingMode.Off,receiveShadows=false,
            lightProbeUsage=LightProbeUsage.Off,reflectionProbeUsage=ReflectionProbeUsage.Off,
            motionVectorMode=MotionVectorGenerationMode.ForceNoMotion
        };
        Graphics.RenderMesh(rp,deepBed.sharedMesh,0,deepBed.transform.localToWorldMatrix);
    }
    // Proof runs only. Keep the book, flowers and all other closed shells
    // on the original renderers and change only culling on temporary copies.
    static IslandPlants pairedShells;
    List<(Renderer view,Material source)> shellChecks;
    Dictionary<Material,Material> shellCopies;
    const string ShellKey="_WI_ClothCull";
    public static bool ReferenceShells
    {
        set
        {
            if(!pairedShells||pairedShells.shellCopies.Count==0)
                throw new InvalidOperationException("No paired shell materials");
            foreach(var m in pairedShells.shellCopies.Values)
                m.SetFloat(ShellKey,(float)(value?CullMode.Off:CullMode.Back));
        }
    }
    void CheckShells(bool paired)
    {
        shellChecks=new();
        shellCopies=new();
        foreach(var view in GetComponentsInChildren<MeshRenderer>(true))
        {
            Material m=view.sharedMaterial;
            if(!m||!m.HasProperty(ShellKey)||m.GetFloat(ShellKey)!=(float)CullMode.Back)continue;
            if(!shellCopies.TryGetValue(m,out Material temp))
            {
                temp=new Material(m);
                if(!paired)temp.SetFloat(ShellKey,(float)CullMode.Off);
                shellCopies.Add(m,temp);
            }
            shellChecks.Add((view,m));
            view.sharedMaterial=temp;
        }
        if(paired)pairedShells=this;
        Debug.Log("[Plants] "+(paired?"Paired":"Two-sided")+" shells "+shellChecks.Count+
                  " renderers "+shellCopies.Count+" materials");
    }
    void UnbindShells()
    {
        if(pairedShells==this)pairedShells=null;
        if(shellChecks==null)return;
        foreach(var item in shellChecks)
            if(item.view&&item.view.sharedMaterial==shellCopies[item.source])item.view.sharedMaterial=item.source;
        foreach(var m in shellCopies.Values)if(m)Destroy(m);
        shellChecks=null;
        shellCopies=null;
    }
    List<(Renderer view,Material source,Material control,string keyword)> waterChecks;
    static IslandPlants pairedWaters;
    bool generalWaters;
    // Only a paired study installs this hook. No changes to the renderers,
    // material property blocks, reflection layers or shadow state between
    // the two renders. Toggle just one keyword per private material copy.
    public static bool ReferenceWaters
    {
        get=>pairedWaters&&pairedWaters.generalWaters;
        set{if(pairedWaters)pairedWaters.SelectWaters(value);}
    }
    // A study compares the normal Unity LOD decision to the source grid
    // in the same camera. Only terrain and cliff groups use this override.
    static IslandPlants pairedRelief;
    LODGroup[] groundChecks;
    struct Crest
    {
        public LODGroup group;
        public float original,coefficient,current;
    }
    Crest[] groundSizes;
    float lastReliefFov;
    bool forcedRelief;
    public static bool ReferenceRelief
    {
        get=>pairedRelief&&pairedRelief.forcedRelief;
        set
        {
            if(pairedRelief)pairedRelief.SelectRelief(value);
            else if(value)throw new InvalidOperationException("Missing terrain control");
        }
    }
    void SelectRelief(bool source)
    {
        if(forcedRelief==source)return;
        forcedRelief=source;
        foreach(var group in groundChecks)if(group)group.ForceLOD(source?0:-1);
    }
    void CheckRelief(bool paired,bool mountain)
    {
        var land=transform.Find("Terrain");
        var cliffs=transform.Find("Coast");
        if(!land||!cliffs)throw new InvalidOperationException("Missing terrain or cliffs");
        var terrain=land.GetComponentsInChildren<LODGroup>(true);
        var rocks=cliffs.GetComponentsInChildren<LODGroup>(true);
        if(terrain.Length==0||rocks.Length==0)throw new InvalidOperationException("No terrain or cliff LODs");
        groundChecks=new LODGroup[terrain.Length+rocks.Length];
        Array.Copy(terrain,groundChecks,terrain.Length);
        Array.Copy(rocks,0,groundChecks,terrain.Length,rocks.Length);
        if(paired)pairedRelief=this;
        if(mountain)
        {
            // Preserve the authored screen-space crossfade. A tall cliff
            // can put the centre below sea level while its top is right
            // under the player. Give that crest its own near margin.
            // On the regular grid the 12.7 cm maximum height error
            // projects to 8 centre pixels at 10.5 m with a 95 degree
            // vertical lens and 1440 rows. Keep at least that margin
            // on the adjoining basalt and shale groups as well.
            float widest=Tan(47.5f*Deg2Rad);
            var ranges=new List<Crest>();
            foreach(var group in groundChecks)
            {
                var levels=group.GetLODs();
                if(levels.Length!=2||levels[0].renderers.Length!=1||group.animateCrossFading||
                    group.fadeMode!=LODFadeMode.CrossFade)continue;
                var b=levels[0].renderers[0].localBounds;
                float radius=b.extents.magnitude+b.center.magnitude;
                float first=Lerp(levels[0].screenRelativeTransitionHeight,1f,levels[0].fadeTransitionWidth);
                float coefficient=(radius+10.5f)*2f*first;
                if(coefficient*widest<=group.size)continue;
                ranges.Add(new Crest{group=group,original=group.size,current=group.size,coefficient=coefficient});
            }
            groundSizes=ranges.ToArray();
            lastReliefFov=-1f;
            Camera.onPreCull+=ScaleRelief;
        }
        Debug.Log($"[Plants] Terrain groups={terrain.Length} cliffs={rocks.Length} paired={paired} eligible={groundSizes?.Length??0}");
    }
    void ScaleRelief(Camera eye)
    {
        // This leaves the default field of view untouched, including all
        // ordinary shore and distant views. Jitter does not change the lens.
        if(!eye||eye.cameraType!=CameraType.Game||eye.orthographic||!eye.CompareTag("MainCamera"))return;
        float fov=eye.fieldOfView;
        if(fov==lastReliefFov)return;
        lastReliefFov=fov;
        float tangent=Tan(.5f*Deg2Rad*fov);
        for(int i=0;i<groundSizes.Length;i++)
        {
            ref var c=ref groundSizes[i];
            float size=Max(c.original,c.coefficient*tangent);
            if(c.current==size)continue;
            c.group.size=size;
            c.current=size;
        }
    }
    void UnbindRelief()
    {
        Camera.onPreCull-=ScaleRelief;
        if(pairedRelief==this)pairedRelief=null;
        if(forcedRelief)SelectRelief(false);
        if(groundSizes!=null)foreach(var c in groundSizes)
            if(c.current!=c.original&&c.group)c.group.size=c.original;
        groundSizes=null;
        groundChecks=null;
    }
    double driftTime,driftX,driftY;
    bool suspended;
    // Keep the original local material for intermediate weather. The two
    // endpoint variants have identical stencil, blend, render queue and z.
    Renderer water;
    // The optics pass may resolve this same plane against the real opaque
    // depth after the return has been copied. Its material keeps the local
    // ice keywords in sync with the current, already simulated weather.
    public static Renderer LakePlane {get; private set;}
    Renderer[] lilies;
    Material pooled,weather;
    int waterState=-1;
    void SelectLake(float ice)
    {
        if(!weather)return;
        int next=ice<=0?0:ice>=1?2:1;
        if(waterState==next)return;
        waterState=next;
        // The margin shader closes each pad during the transition. Drop
        // only the fully covered sheets once its final pixel is gone.
        if(lilies!=null)foreach(var leaf in lilies)if(leaf)leaf.forceRenderingOff=next==2;
        if(next==0)weather.EnableKeyword("WI_LAKE_LIQUID");
        else weather.DisableKeyword("WI_LAKE_LIQUID");
        if(next==2)weather.EnableKeyword("WI_LAKE_SOLID");
        else weather.DisableKeyword("WI_LAKE_SOLID");
        if(trace)Debug.Log("[Plants] Water variant "+(next==0?"liquid":next==2?"solid":"transition"));
    }
    void BindLake(string[] args)
    {
        if(Has(args,"-wi-generic-lake"))return;
        var plane=transform.Find("Water/Lake");
        if(!plane)return;
        water=plane.GetComponent<Renderer>();
        pooled=water?water.sharedMaterial:null;
        if(!pooled||pooled.shader.name!="WitchIsland/Nature/Lake")return;
        var names=pooled.shader.keywordSpace;
        if(!names.FindKeyword("WI_LAKE_LIQUID").isValid||!names.FindKeyword("WI_LAKE_SOLID").isValid)return;
        Texture wind=pooled.GetTexture("_WI_rose_sheet"),paper=pooled.GetTexture("_WI_paper");
        Texture relief=pooled.GetTexture("_WI_relief");
        if(wind&&paper&&relief){
            Shader.SetGlobalTexture("_WI_PoolWind",wind);
            Shader.SetGlobalTexture("_WI_PoolPaper",paper);
            Shader.SetGlobalTexture("_WI_PoolRelief",relief);
            Shader.SetGlobalFloat("_WI_PoolBound",1f);
        }
        weather=new Material(pooled){name="Lake | weather",hideFlags=HideFlags.DontSave};
        var shore=transform.Find("Shore");
        if(shore)
        {
            var sheets=new List<Renderer>();
            foreach(Transform child in shore)
            {
                if(!child.name.StartsWith("Pads_",StringComparison.Ordinal)&&
                   !child.name.StartsWith("Lilies_",StringComparison.Ordinal))continue;
                foreach(var leaf in child.GetComponentsInChildren<Renderer>(true))
                    if(!leaf.forceRenderingOff)sheets.Add(leaf);
            }
            lilies=sheets.ToArray();
        }
        waterState=-1;
        water.sharedMaterial=weather;
        SelectLake(Max(Shader.GetGlobalFloat(iceId),Shader.GetGlobalFloat(udonIceId)));
        LakePlane=water;
    }
    void UnbindLake()
    {
        if(LakePlane==water)LakePlane=null;
        if(lilies!=null)foreach(var leaf in lilies)if(leaf)leaf.forceRenderingOff=false;
        lilies=null;
        if(weather){
            Shader.SetGlobalFloat("_WI_PoolBound",0f);
            Shader.SetGlobalTexture("_WI_PoolWind",(Texture)null);
            Shader.SetGlobalTexture("_WI_PoolPaper",(Texture)null);
            Shader.SetGlobalTexture("_WI_PoolRelief",(Texture)null);
        }
        if(water&&weather&&water.sharedMaterial==weather)water.sharedMaterial=pooled;
        if(weather)Destroy(weather);
        weather=pooled=null;
        water=null;
    }
    // Integrate the camera's local pollen/snow velocity. Multiplying the
    // session clock by a changing speed makes every particle jump as the
    // player crosses the lake rim or switches weather. The authored cloud
    // repeats every 36 metres, so keep the uploaded phase small.
    void Drift(Camera cam)
    {
        if(!cam||cam.cameraType!=CameraType.Game||driftFrame==Time.frameCount)return;
        driftFrame=Time.frameCount;
        var p=cam.transform.position;
        float x=p.x+220f,z=(p.z-10f)*1.32f;
        float ice=Clamp01(Max(Shader.GetGlobalFloat(iceId),Shader.GetGlobalFloat(udonIceId)));
        float snow=ice*SmoothStep(1f,0f,(Sqrt(x*x+z*z)-75f)/30f);
        double now=Time.timeAsDouble;
        double step=now-driftTime;
        driftTime=now;
        driftX=(driftX+step*(.106+.321*snow))%36;
        driftY=(driftY+step*(.069-1.438*snow))%36;
        Shader.SetGlobalVector(driftId,new Vector4((float)driftX,(float)driftY,1f,0f));
    }
    void LakeView(Camera observer,Vector3 eye)
    {
        if(!lakeReturn)return;
        // In heath.gd the entire reflected image fades as the EYE leaves
        // the lake. Objects on the opposite shore must not fall out one by
        // one. Keep a small hysteresis outside the completely faded region.
        const float pool=-18.6f;
        float d2=(eye-new Vector3(-220f,pool,10f)).sqrMagnitude;
        float rise=eye.y-pool;
        // WI_LakeCoverage is identically zero up to +2 cm, including
        // solid ice. Resume before its first nonzero sample, even if
        // the eye crosses both thresholds in a single simulation tick.
        if(d2<153f*153f&&rise>.01f)
        {
            ResumeLake();
            return;
        }
        // A nested wall mirror may bring the subtree back if needed.
        // Never let it take the main camera's return away mid-cull.
        if(d2>156f*156f||rise<-.06f)
        {
            if(suspended||!lakeReturn.activeSelf||observer.cameraType!=CameraType.Game||
               !observer.CompareTag("MainCamera"))return;
            suspended=true;
            lakeReturn.SetActive(false);
            if(trace)Debug.Log(rise<-.06f?"[Plants] Lake reflection under surface":
                                           "[Plants] Lake reflection outside return range");
        }
    }
    void ResumeLake()
    {
        if(!suspended)return;
        suspended=false;
        if(lakeReturn)lakeReturn.SetActive(true);
        if(trace)Debug.Log("[Plants] Lake reflection restored");
    }

    static bool Has(string[] args,string flag)=>Array.IndexOf(args,flag)>=0;
    // Internal A/B capture. Keep the same textures, queue, camera,
    // elevation correction, wind and geometric coverage in both runs.
    void CheckWater(Transform item,string keyword,bool prepare)
    {
        if(!item||!item.TryGetComponent(out Renderer view)||!view.sharedMaterial||
           !view.sharedMaterial.IsKeywordEnabled(keyword))
        {
            Debug.LogError("[Plants] Missing water role "+keyword);
            return;
        }
        if(!prepare)return;
        var source=view.sharedMaterial;
        var control=new Material(source){hideFlags=HideFlags.DontSave};
        waterChecks??=new List<(Renderer,Material,Material,string)>(2);
        waterChecks.Add((view,source,control,keyword));
        view.sharedMaterial=control;
    }
    void SelectWaters(bool general)
    {
        if(generalWaters==general)return;
        if(waterChecks==null||waterChecks.Count!=2)
            throw new InvalidOperationException("Missing sea or spring control");
        // Install the rollback state before the first change. The study's
        // finally block can then restore both keywords on a failed draw.
        generalWaters=general;
        foreach(var part in waterChecks)
        {
            if(general)part.control.DisableKeyword(part.keyword);
            else part.control.EnableKeyword(part.keyword);
        }
        foreach(var part in waterChecks)
            if(part.control.IsKeywordEnabled(part.keyword)==general)
                throw new InvalidOperationException("Failed to set "+part.keyword);
    }
    void Start()
    {
        started=true;
        Activate();
    }
    void OnEnable()
    {
        Shader.SetGlobalFloat("_WI_StandaloneLake",1f);
        iceId=Shader.PropertyToID("_WI_Ice");
        udonIceId=Shader.PropertyToID("_Udon_WI_Ice");
        driftId=Shader.PropertyToID("_WI_MoteDrift");
        driftFrame=-1;
        // The shader wraps these particles into a 36 m box around the
        // viewer, even when looking up from the flight ceiling. Extend
        // only this renderer, leaving the shared seed mesh untouched.
        var seeds=transform.Find("Sky/Dandelion");
        if(seeds&&seeds.TryGetComponent(out motes)){
            Bounds cloud=motes.localBounds;
            Vector3 span=cloud.extents;
            span.y=Max(span.y,1360f);
            cloud.extents=span;
            motes.localBounds=cloud;
        }
        // The final ring reaches 5540 m in the independent Windows view.
        var ocean=transform.Find("Water/Open_Sea");
        if(ocean&&ocean.TryGetComponent(out openSea)){
            Bounds horizon=openSea.localBounds;
            Vector3 span=horizon.extents;
            span.x=span.z=Max(5542f,Max(span.x,span.z));
            horizon.extents=span;
            openSea.localBounds=horizon;
        }
        var args=Environment.GetCommandLineArgs();
        Shader.SetGlobalFloat("_WI_AerialSea",Has(args,"-wi-study")&&Has(args,"-wi-square-sea")?0f:1f);
        Shader.SetGlobalFloat("_WI_AuthoredAxes",Has(args,"-wi-study")&&Has(args,"-wi-inverse-axes")?0f:1f);
        Shader.SetGlobalFloat("_WI_CommonRelief",Has(args,"-wi-study")&&Has(args,"-wi-local-height")?0f:1f);
        Shader.SetGlobalFloat("_WI_LakeInk",Has(args,"-wi-study")&&Has(args,"-wi-raw-lake-ink")?0f:1f);
        BindSeabed(args);
        if(!Has(args,"-wi-study")||!Has(args,"-wi-raw-grass"))
        {
        }
        Shader.SetGlobalFloat("_WI_PaperAddress",Has(args,"-wi-study")&&Has(args,"-wi-shared-grain")?0f:1f);
        if(Has(args,"-wi-study"))
        {
            int mode=Array.IndexOf(args,"-wi-proof");
            bool paired=mode>=0&&mode+1<args.Length&&args[mode+1]=="waters";
            bool relief=mode>=0&&mode+1<args.Length&&args[mode+1]=="relief";
            bool shells=mode>=0&&mode+1<args.Length&&args[mode+1]=="shells";
            if(shells||Has(args,"-wi-double-shells"))CheckShells(shells);
            bool mountain=!Has(args,"-wi-original-crest");
            if(relief||mountain)CheckRelief(relief,mountain);
            bool general=!paired&&Has(args,"-wi-generic-waters");
            CheckWater(ocean,"WI_OPEN_SEA",general||paired);
            CheckWater(transform.Find("Water/Small_Spring"),"WI_SPRING",general||paired);
            if(paired)pairedWaters=this;
            if(general)SelectWaters(true);
            Debug.Log(paired?"[Plants] Sea and spring use paired controls":
                      general?"[Plants] Sea and spring use generic control":"[Plants] Sea and spring use fixed roles");
        }
        else CheckRelief(false,true);
        Camera.onPreCull+=Drift;
        if(started)Activate();
    }
    void OnDisable()
    {
        Camera.onPreCull-=Drift;
        UnbindRelief();
        UnbindShells();
        if(motes)motes.ResetLocalBounds();
        motes=null;
        if(openSea)openSea.ResetLocalBounds();
        openSea=null;
        if(pairedWaters==this)pairedWaters=null;
        generalWaters=false;
        if(waterChecks!=null)
        {
            foreach(var part in waterChecks)
            {
                if(part.view&&part.view.sharedMaterial==part.control)part.view.sharedMaterial=part.source;
                if(part.control)Destroy(part.control);
            }
            waterChecks.Clear();
        }
        Shader.SetGlobalVector(driftId,Vector4.zero);
        Restore();
        // Component disabled on a live island: provide native rendering.
        // Parent disabled: rearm only the templates for the next OnEnable.
        // Never reconstruct the fallback during player shutdown.
        if(!quitting&&gameObject.activeInHierarchy&&!enabled)NativeGroups();
        else if(!quitting)foreach(var root in native)if(root)root.SetActive(true);
        Shader.SetGlobalFloat("_WI_CommonRelief",0f);
        Shader.SetGlobalFloat("_WI_AerialSea",0f);
        Shader.SetGlobalFloat("_WI_StandaloneLake",0f);
        Shader.SetGlobalFloat("_WI_AuthoredAxes",0f);
        deepBed=null;bedTint=null;
        Shader.SetGlobalFloat(Ocean,0f);
        Shader.SetGlobalFloat("_WI_PaperAddress",0f);
        if(pairedStems)Shader.SetGlobalFloat("_WI_FamilyPass",0f);
        if(pairedMinerals)
        {
            Shader.SetGlobalFloat("_WI_MineralPass",0f);
            Debug.Log($"[Minerals] Checked {stonePairs} pairs, {stoneRows} instance rows");
        }
    }
    void Restore()
    {
        if(!active)return;
        Camera.onPreCull-=BeforeCamera;
        active=valid=false;
        harvest?.Dispose();
        harvest=null;
        bank=null;
        ResumeLake();
        UnbindLake();
        lakeReturn=null;
    }
    // Optional cold-start measurement. Never add a warm-up stall to the
    // player. Time only the current root families actually used by the
    // assembled scene and keep this separate from normal motion profiles.
    void HeatStems(bool roles)
    {
        long start=Clock.GetTimestamp();
        var set=new ShaderVariantCollection{hideFlags=HideFlags.HideAndDontSave};
        try
        {
            var seen=new HashSet<string>();
            foreach(var surface in surfaces)
            {
                if(!surface.role)continue;
                var m=roles?surface.role:surface.material;
                string key=roles?"WI_FAMILY_"+RoundToInt(m.GetFloat("_WI_family")):"WI_STEM_BATCH";
                if(!seen.Add(m.shader.name+"/"+key))continue;
                if(!set.Add(new ShaderVariantCollection.ShaderVariant(m.shader,PassType.Normal,key,"INSTANCING_ON")))
                    throw new InvalidOperationException("Stem variant not found "+m.name);
            }
            var ready=Clock.GetTimestamp();
            set.WarmUp();
            double rate=1000.0/Clock.Frequency;
            double elapsed=(Clock.GetTimestamp()-ready)*rate;
            Debug.Log(FormattableString.Invariant($"[StemHeat] families={roles} programs={set.variantCount} setup={(ready-start)*rate:F4}ms heat={elapsed:F4}ms ready={set.isWarmedUp}"));
        }
        catch(Exception ex){Debug.LogWarning("[StemHeat] unavailable "+ex.Message);}
        finally{Destroy(set);}
    }
    void Activate()
    {
        if(active)return;
        var args=Environment.GetCommandLineArgs();
        if(Has(args,"-wi-nativeplants")||!SystemInfo.supportsInstancing)
        {
            NativeGroups();
            Debug.Log("[Plants] Native MeshRenderer / LODGroup path");
            return;
        }
        try
        {
            trace=Has(args,"-wi-plantstats");
            skipTiming=Has(args,"-wi-study")&&Has(args,"-wi-skip-for-time");
            if(skipTiming)Debug.Log("[Plants] Timing control without live instances");
            studyRim=Has(args,"-wi-study")&&Has(args,"-wi-rim");
            pivotRocks=Has(args,"-wi-study")&&Has(args,"-wi-pivot-reefs");
            fullGroups=Has(args,"-wi-plantcells");
            noCache=Has(args,"-wi-plantnocache");
            if(!fullGroups&&Has(args,"-wi-study")&&Has(args,"-wi-bank"))
            {
                if(bankData==null||bankData.Length!=IslandBank.Length)
                    Debug.LogError("[Bank] Missing baked terrain envelope");
                else
                {
                    bank=new IslandBank(bankData);
                    Debug.Log("[Bank] Testing terrain envelope culling");
                }
            }
            if(!Has(args,"-wi-live-reflections"))
            {
                var reflected=transform.Find("WI_LakeReflections");
                if(reflected&&reflected.gameObject.activeSelf)
                {
                    lakeReturn=reflected.gameObject;
                }
            }
            var renderer=native[0].GetComponentInChildren<MeshRenderer>(true);
            layer=renderer.gameObject.layer;
            if(bounds==null)
            {
                if(envelopes==null||envelopes.Length%24!=0||grass==null||grass.Length==0)
                    throw new InvalidOperationException("Reassemble the Windows scene to bake root bounds");
                bounds=new float[envelopes.Length/4];
                Buffer.BlockCopy(envelopes,0,bounds,0,envelopes.Length);
            }
            int proof=Array.IndexOf(args,"-wi-proof");
            bool study=Has(args,"-wi-study");
            pairedStems=study&&proof>=0&&proof+1<args.Length&&args[proof+1]=="stems";
            pairedMinerals=study&&proof>=0&&proof+1<args.Length&&args[proof+1]=="minerals";
            doubleMinerals=study&&Has(args,"-wi-double-minerals");
            stoneControl=-1;stonePairs=0;stoneRows=0;
            var mineral=new List<int>();
            bool roles=pairedStems||study&&Has(args,"-wi-stem-roles");
            int specific=0;
            streams=new Stream[surfaces.Length];
            for(int i=0;i<surfaces.Length;i++)
            {
                Surface s=surfaces[i];
                if(!s.mesh||!s.material||!s.material.enableInstancing||!s.material.shader.isSupported)
                    throw new InvalidOperationException("Unsupported plant surface "+i);
                if(roles&&s.role)
                {
                    if(!s.role.enableInstancing||s.role.shader!=s.material.shader||
                       !s.role.IsKeywordEnabled("WI_FAMILY_"+RoundToInt(s.role.GetFloat("_WI_family"))))
                        throw new InvalidOperationException("Invalid stem family "+i);
                    specific++;
                }
                if(s.solid)
                {
                    if(!s.solid.enableInstancing||s.solid.GetFloat("_WI_MineralCull")!=2f||
                       !s.solid.IsKeywordEnabled("WI_MINERAL")||s.material.GetFloat("_WI_MineralCull")!=0f)
                        throw new InvalidOperationException("Invalid mineral shell "+i);
                    mineral.Add(i);
                }
                streams[i]=new Stream(s,layer,roles);
            }
            stoneStreams=mineral.ToArray();
            if(pairedMinerals||study&&doubleMinerals)
                Debug.Log($"[Minerals] Surfaces={stoneStreams.Length} paired={pairedMinerals} double={doubleMinerals}");
            if(pairedMinerals&&stoneStreams.Length==0)throw new InvalidOperationException("Missing mineral roles");
            if(roles)
            {
                if(specific==0)throw new InvalidOperationException("Reassemble the Windows stem roles");
                Debug.Log("[Plants] Fixed families for "+specific+" streams, paired="+pairedStems);
            }
            if(study&&Has(args,"-wi-stem-heat"))HeatStems(roles);
            foreach(var root in native)
                if(!root||!root.activeSelf)throw new InvalidOperationException("Plant subtree unavailable");
            active=true;
            // Submit the exact current-frame pages. No deferred job or
            // frame of latency. Preserve the scalar path on other targets.
            bool burst=Application.platform==RuntimePlatform.WindowsPlayer&&Unity.Burst.BurstCompiler.IsEnabled;
            if((burst&&!(study&&Has(args,"-wi-scalar-plants")))||(study&&Has(args,"-wi-harvest")))
            {
                checkHarvest=study&&Has(args,"-wi-check-harvest");
                try
                {
                    harvest=new IslandHarvest();
                    harvest.Create(this,bounds);
                    if(!checkHarvest)bounds=null;
                }
                catch(Exception ex)
                {
                    harvest?.Dispose();
                    harvest=null;
                    if(checkHarvest)throw;
                    Debug.LogWarning("[Harvest] Scalar path: "+ex.Message);
                }
            }
            BindLake(args);
            foreach(var root in native)root.SetActive(false);
            Camera.onPreCull+=BeforeCamera;
            Debug.Log($"[Plants] {(fullGroups?"whole groups":"root bounds")} cells={cells.Length} tiles={tiles.Length} surfaces={surfaces.Length} layer={layer} cached={!noCache}");
        }
        catch(Exception ex){Fail(ex);}
    }
    void Fail(Exception ex)
    {
        Restore();
        NativeGroups();
        if(checkHarvest)Debug.LogError("[Harvest] "+ex);
        Debug.LogWarning("[Plants] Reverted to native groups. "+ex.Message);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    bool Visible(in Vector3 c,in Vector3 e)
    {
        return !(left.Outside(c,e)||right.Outside(c,e)||bottom.Outside(c,e)||
                 top.Outside(c,e)||near.Outside(c,e)||far.Outside(c,e));
    }
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    bool CrownVisible(in Vector3 root,int n)
    {
        var centre=root;
        int lo=crowns[n+2],hi=crowns[n+3];
        centre.y+=(hi-lo)*.0625f;
        var extent=new Vector3(crowns[n]*.125f,(hi+lo)*.0625f,crowns[n+1]*.125f);
        return Visible(centre,extent);
    }
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    static bool Beyond(in Vector3 eye,in Vector3 centre,in Vector3 extent,float reachSq)
    {
        float x=Abs(centre.x-eye.x)-extent.x;
        float y=Abs(centre.y-eye.y)-extent.y;
        float z=Abs(centre.z-eye.z)-extent.z;
        if(x<0)x=0;
        if(y<0)y=0;
        if(z<0)z=0;
        return x*x+y*y+z*z>reachSq;
    }

    // A tall reef can be in front of the camera with its pivot 29 m
    // below it. Preserve full contact geometry across the capsule, pivot
    // height and maximum shoulder arm. Reefs within the 8 m size limit
    // already have the full model here (17.824 - 9.75 > 8 m). Schist
    // stays on its authored bands; every Schist bound is below 4.41 m.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static double ReefDistance(double distance,float start,in Vector3 e,double x,double y,double z)
    {
        if(distance<=start||(double)e.x*e.x+(double)e.y*e.y+(double)e.z*e.z<=64.0)return distance;
        x=Math.Abs(x)-e.x;y=Math.Abs(y)-e.y;z=Math.Abs(z)-e.z;
        if(x<0)x=0;
        if(y<0)y=0;
        if(z<0)z=0;
        double square=x*x+y*y+z*z;
        const float secure=9.75f*9.75f,distant=20f*20f;
        if(square>=distant)return distance;
        if(square<=secure)return start;
        double u=(square-secure)/(distant-secure);
        return start+(distance-start)*(u*u*(3f-2f*u));
    }

    // Both collectors must feed the same matrix bits into a draw. Keep
    // the complete interpolation in double until the final carrier or
    // the integer dissolve step. Mineral coverage is continuous.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static double BlendWeight(double sq,float begin,float limit)
    {
        double a=Math.Sqrt(begin);
        double u=(Math.Sqrt(sq)-a)/(Math.Sqrt(limit)-a);
        return u*u*(3.0-2.0*u);
    }

    // Godot Island/phalanx.gd, courtyard mode. Keep an extra 10 cm at
    // the cornice and use 90% of the original slope. The bounds include
    // the entire canopy, wind and LOD cards. Unity's north axis is +Z.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static bool BelowGarden(in Vector3 centre,in Vector3 extent,float slopeSq)
    {
        double above=(double)centre.y+extent.y-10f;
        if(above<0f)return true;
        double dx=Math.Abs((double)centre.x+28.26f)-extent.x-11.9f;
        double dz=Math.Abs((double)centre.z+4.86f)-extent.z-11.8f;
        if(dx<0f)dx=0f;
        if(dz<0f)dz=0f;
        return above*above<slopeSq*(dx*dx+dz*dz);
    }
    internal IslandBank TerrainBank(Camera camera,in Vector3 eye)
    {
        return active&&bank!=null&&!ReferenceBank&&!ReferenceRoots&&bank.Prepare(camera,eye)?bank:null;
    }
    void Collect(Matrix4x4 frustum,float lens,Vector3 eye,bool reference,bool rim,IslandBank relief)
    {
        GeometryUtility.CalculateFrustumPlanes(frustum,planes);
        left=new Face(planes[0]);right=new Face(planes[1]);
        bottom=new Face(planes[2]);top=new Face(planes[3]);
        near=new Face(planes[4]);far=new Face(planes[5]);
        for(int i=0;i<streams.Length;i++)streams[i].Reset();
        groupsTested=groupsDrawn=instances=draws=triangles=nativeTriangles=referenced=0;
        screened=0;
        float bentSq=16.4f*16.4f*lens*lens;
        float slopeSq=0f;
        if(rim)
        {
            float x=Abs(eye.x+28.26f)+11.9f,z=Abs(eye.z+4.86f)+11.8f;
            float h=10.1f-eye.y;
            slopeSq=.81f*Min(.47f*.47f,h*h/(x*x+z*z));
        }
        bool allRoots=fullGroups||reference;
        if(harvest!=null)harvest.Reset();
        for(int j=0;j<tiles.Length;j++)
        {
            ref Tile box=ref tiles[j];
            if(rim&&BelowGarden(box.centre,box.extent,slopeSq))continue;
            if(Beyond(eye,box.centre,box.extent,box.reachSq)||(!reference&&!Visible(box.centre,box.extent)))continue;
            for(int i=box.first;i<box.end;i++)
            {
                ref Cell c=ref cells[i];
                var k=kinds[c.kind];
                groupsTested++;
                if(rim&&BelowGarden(c.at,c.extent,slopeSq))continue;
                var levels=k.levels;
                float reachSq=levels[levels.Length-1].limitSq;
                if(Beyond(eye,c.at,c.extent,reachSq)||(!reference&&!Visible(c.at,c.extent)))continue;
                if(relief!=null&&relief.Hidden(c.at,c.extent,c.turf>=0&&!k.periodic)){screened++;continue;}
                groupsDrawn++;
                referenced+=c.count;
                if(harvest!=null)
                {
                    harvest.Select(i);
                    if(!checkHarvest)continue;
                }
                int end=c.row+c.count;
                int blade=c.turf;
                int submitted=0;
                for(int r=c.row;r<end;r++)
                {
                    int n=6*r;
                    Vector3 p,ext;
                    p.x=bounds[n];p.y=bounds[n+1];p.z=bounds[n+2];
                    ext.x=bounds[n+3];ext.y=bounds[n+4];ext.z=bounds[n+5];
                    if(k.periodic)
                    {
                        int h=grass[blade]+(grass[blade+1]<<8)-32768;
                        int span=grass[blade+2];
                        blade+=3;
                        if(span==0)continue;
                        p.x+=c.at.x;p.z+=c.at.z;
                        p.y=h*(1f/128);ext.y=span*.25f;
                    }
                    double dx=(double)p.x-eye.x,dy=(double)p.y-eye.y,dz=(double)p.z-eye.z;
                    double xz=dx*dx+dz*dz;
                    double distance=xz+dy*dy;
                    if(distance>reachSq||(rim&&BelowGarden(p,ext,slopeSq))||(!allRoots&&!Visible(p,ext)))continue;
                    if(k.mineral&&!pivotRocks)
                        distance=ReefDistance(distance,levels[0].beginSq,ext,dx,dy,dz);
                    // The grass mesh has already collapsed onto its final
                    // three vertices at 16.12 * lens in the horizontal plane.
                    int band=0;
                    if(k.periodic)band=xz<bentSq?0:1;
                    else while(band+1<levels.Length&&distance>=levels[band].limitSq)band++;
                    ref Tier t=ref levels[band];
                    // Reject only the expensive 3D tree. A camera-facing
                    // crown in the overlap band has different corners.
                    bool keep=band!=0||k.periodic||c.turf<0||allRoots||
                        CrownVisible(p,c.turf+4*(r-c.row));
                    if(keep)submitted|=1<<band;
                    if(k.mineral)
                    {
                        // The page already has the next page's exact corner
                        // positions, colours and normals. No double submit.
                        float scale=distance>t.beginSq&&band+1<levels.Length?
                            (float)(1.0+BlendWeight(distance,t.beginSq,t.limitSq)):1f;
                        streams[t.unit].Push(c.at,r,p,ext,scale);
                    }
                    else if(!k.periodic&&distance>t.beginSq)
                    {
                        // Exact integer multiples of 1/256 keep both sides
                        // of the dissolve identical even at a rank boundary.
                        // Wildlife has a single authored level. Its last
                        // metres fade to empty instead of a second mesh.
                        int step=(int)Math.Round(256.0*BlendWeight(distance,t.beginSq,t.limitSq));
                        float cut=step*(1f/512f);
                        if(keep&&step<256)streams[t.unit].Push(c.at,r,p,ext,2+cut);
                        if(step>0&&band+1<levels.Length)
                        {
                            streams[levels[band+1].unit].Push(c.at,r,p,ext,1+cut);
                            submitted|=1<<(band+1);
                        }
                    }
                    else if(keep)streams[t.unit].Push(c.at,r,p,ext);
                }
                if(trace)for(int z=0;z<levels.Length;z++)
                    if((submitted&(1<<z))!=0)nativeTriangles+=levels[z].groupTriangles;
            }
        }
        if(harvest!=null)
        {
            harvest.GatherRoots(eye,rim,allRoots,trace,bentSq,slopeSq,left,right,bottom,top,near,far);
            if(checkHarvest)harvest.Compare(streams);
            if(trace)harvest.Count(streams,out nativeTriangles,out instances,out draws,out triangles);
            return;
        }
        if(trace)foreach(var stream in streams)
        {
            if(stream.page<0)continue;
            int amount=stream.page*Pack+stream.pages[stream.page].count;
            instances+=amount;draws+=stream.page+1;triangles+=amount*stream.triangles;
        }
    }

    void BeforeCamera(Camera cam)
    {
        if(!active||!cam||(cam.cullingMask&(1<<layer))==0)return;
        try
        {
            long begin=trace?Clock.GetTimestamp():0;
            var frustum=cam.cullingMatrix;
            var eye=cam.transform.position;
            float slope=cam.orthographic?1:Tan(.5f*Deg2Rad*cam.fieldOfView);
            // Apply the simulated state before culling pads and before
            // optics takes its material copy, even for manual renders.
            if(weather)SelectLake(Max(Shader.GetGlobalFloat(iceId),Shader.GetGlobalFloat(udonIceId)));
            LakeView(cam,eye);
            if(eye.y< -56f)Seabed(cam);
            if(skipTiming||SkipInstancesForStudy)return;
            float factor=Clamp(.6128f/Max(.0001f,slope),1,1.83f);
            bool reference=ReferenceRoots;
            bool rim=studyRim&&!reference&&IslandVisibility.ThroughGarden(cam);
            var relief=TerrainBank(cam,eye);
            bool behind=relief!=null;
            if(rim&&!announcedRim)
            {
                Debug.Log("[Plants] Testing courtyard roof culling");
                announcedRim=true;
            }
            if(noCache||!valid||lastCamera!=cam||factor!=oldFactor||oldReference!=reference||oldRim!=rim||oldBank!=behind||
                !oldEye.Equals(eye)||!oldFrustum.Equals(frustum))
            {
                Collect(frustum,factor,eye,reference,rim,relief);
                oldReference=reference;oldRim=rim;oldBank=behind;
                oldFrustum=frustum;oldEye=eye;oldFactor=factor;lastCamera=cam;
                valid=true;rebuilt++;
            }
            long ready=trace?Clock.GetTimestamp():0;
            if(pairedStems)
            {
                // Select the program at submission, including cached views
                // and native arrays. Do not reselect a single root or LOD.
                Shader.SetGlobalFloat("_WI_FamilyPass",ReferenceStems?-1f:1f);
                foreach(var pass in streams)pass.Select(ReferenceStems);
            }
            // Shale is a closed outward shell. Retain the mirror material
            // and the original two-sided study path for auxiliary views.
            bool primary=cam.CompareTag("MainCamera");
            bool shared=!primary||doubleMinerals||ReferenceMinerals;
            foreach(int slot in stoneStreams)streams[slot].Select(shared);
            if(pairedMinerals)
            {
                Shader.SetGlobalFloat("_WI_MineralPass",shared?-1f:1f);
                if(primary)
                {
                    int rows=0;
                    foreach(int slot in stoneStreams)
                    {
                        var pass=streams[slot];
                        if(harvest!=null)rows+=harvest.Amount(slot);
                        else if(pass.page>=0)rows+=pass.page*Pack+pass.pages[pass.page].count;
                    }
                    if(ReferenceMinerals)stoneControl=rows;
                    else if(stoneControl>=0)
                    {
                        if(stoneControl!=rows)throw new InvalidOperationException("Mineral pair changed instance count");
                        stoneControl=-1;
                        stoneRows+=rows;
                        if(++stonePairs==1)Debug.Log("[Minerals] First primary pair rows="+rows);
                    }
                }
            }
            if(harvest!=null)harvest.Submit(cam,streams);
            else foreach(var pass in streams)if(pass.page>=0)pass.Submit(cam);
            if(!trace)return;
            queryTicks+=ready-begin;drawTicks+=Clock.GetTimestamp()-ready;
            if(++frames==60)
            {
                double rate=1000.0/(frames*Clock.Frequency);
                if(bank!=null)Debug.Log("[Bank] active="+behind+" cells="+screened);
                Debug.Log(FormattableString.Invariant($"[Plants] view={cam.name} eye={eye:F2} rebuilt={rebuilt}/{frames} cells={groupsDrawn}/{groupsTested} nearRoots={referenced} instances={instances} draws={draws} tris={nativeTriangles}->{triangles} cull={queryTicks*rate:F4}ms submit={drawTicks*rate:F4}ms"));
                frames=rebuilt=0;queryTicks=drawTicks=0;
            }
        }
        catch(Exception ex){Fail(ex);}
    }
}
