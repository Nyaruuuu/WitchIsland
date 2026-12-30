using UnityEngine;
using static UnityEngine.Mathf;

// The lens (including spring arm, inspection and chute views) owns visibility.
// No room, collider, mechanical controller or sound source is deactivated.
public sealed class IslandVisibility:MonoBehaviour {
    public const int Well=6,Crown=7;
    public const int Field=8,Castle=9,OuterRoof=10,Cells=11,Depths=12,Magazine=13,Landing=14,
        Studio=15,Lounge=16,Library=17,H=18,D=19,A=20,G=21,M=22,W=23,E=24,L=25,S=26,R=27,P=28,K=29,Doors=30,Tubes=31;
    // The three lodges can be seen through the open warehouse threshold
    // while its overlapping exterior roof still needs to stay hidden.
    // Keep them with the grounds and reserve bit 10 for outer roof skins.
    public const int Cabins=Field;
    const int Outside=(1<<Field)|(1<<Castle)|(1<<OuterRoof);
    const int Down=(1<<Depths)|(1<<Magazine);
    const int Common=63|(1<<Doors);
    public MeshFilter[] owners;
    public Mesh[] near,far;
    public float[] swap;
    public int[] layers;
    public int[] reliefChecks;
    public bool[] moving;
    public string[] upperStops;
    public IslandMasonry facade;
    public IslandCourse[] courses;
    IslandCourse[] courseByOwner;
    bool singleCourses;
    internal IslandCourse CourseAt(int i)=>courseByOwner?[i];
    public Renderer ridge;
    [System.Serializable] public struct Sweep {
        public Renderer render;
        public Bounds local;
        public bool billboard;
    }
    public Sweep[] sweeps;
    bool[] boundFaults;
    long boundChecks;
    int boundFailures;
    static string[] seals;
    [System.Serializable] public struct Reveal {
        public Renderer render;
        public int source,opposite;
        public bool exterior;
    }
    public Reveal[] reveals;
    Bounds[] bounds;
    Renderer[] movers;
    int[] first,next;
    bool[] detail;
    Vector3 lastEye;
    float lastScale;
    int lastMask;
    bool lastFine;
    public int CurrentMask {get;private set;}
    int countFrame=-1,changes;
    public int Changed=>countFrame==Time.frameCount?changes:0;
    public int Detailed {get;private set;}
    public bool forceFull;
    public bool BypassPorts {get;set;}
    public bool NoOcclusion {get;set;}
    public bool KeepDetail {get;set;}
    bool warmProof;
    readonly Plane[] planes=new Plane[6];
    Camera mainEye;
    int revealMask;
    bool revealExterior,knownReveals;

    void OnEnable(){
        Camera.onPreCull+=ShowReveals;
        Camera.onPostRender+=AfterDraw;
    }
    void OnDisable(){
        Camera.onPreCull-=ShowReveals;
        Camera.onPostRender-=AfterDraw;
        mainEye=null;knownReveals=false;
        facade?.Release();
        ReleaseCourses();
        bounds=null;
        if(boundFaults!=null)Debug.Log($"[ViewBounds] checked={boundChecks} renderers={boundFaults.Length} changed={boundFailures}");
    }
    void ReleaseCourses(){
        if(courseByOwner==null)return;
        if(courses!=null)foreach(var part in courses)part?.Release();
        courseByOwner=null;
    }
    void PrepareCourses(){
        ReleaseCourses();
        courseByOwner=new IslandCourse[owners.Length];
        if(courses==null||courses.Length==0)return;
        singleCourses=IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-whole-courses");
        int ready=0;
        foreach(var part in courses){
            if(part==null)continue;
            int i=part.slot;
            if((uint)i>=(uint)owners.Length||courseByOwner[i]!=null||near[i]!=far[i]||
               owners[i].sharedMesh!=near[i]||!part.Bind(near[i]))continue;
            courseByOwner[i]=part;ready++;
        }
        if(ready!=courses.Length)Debug.LogWarning($"[Courses] Full page retained for {courses.Length-ready} incomplete ranges");
        Debug.Log($"[Courses] Ready {ready}/{courses.Length} meshes, single={singleCourses}");
    }
    // Optional study of live Renderer overrides after LOD and chamber
    // updates. Do not write the bounds back during the measurement.
    void CheckOverrides(){
        for(int i=0;i<sweeps.Length;i++){
            var item=sweeps[i];
            Bounds actual=item.render.localBounds;
            boundChecks++;
            if((actual.center-item.local.center).sqrMagnitude<=1e-9f&&
               (actual.extents-item.local.extents).sqrMagnitude<=1e-9f||boundFaults[i])continue;
            boundFaults[i]=true;boundFailures++;
            Debug.LogWarning($"[ViewBounds] frame={Time.frameCount} index={i} {item.render} expected={item.local} actual={actual}");
        }
    }
    // RenderMirrors performs a nested Camera.Render in onPreCull, before
    // the original camera is culled. Its wider mask can hide a reveal
    // still required by the original eye, regardless of callback order.
    void AfterDraw(Camera eye){
        if(mainEye&&eye!=mainEye)ShowReveals(mainEye);
    }
    // The shared cut is a subset of the source mesh. In particular, both
    // rooms can be admitted together during a swing, an inspection or a
    // mirror draw. Never add a second coplanar surface in these cases.
    void ShowReveals(Camera eye){
        if(reveals==null)return;
        int mask=eye.cullingMask;
        var p=eye.transform.position;
        // The metal flashing is one continuous strip around four eaves.
        // It remains visible across the court below the window heads.
        if(ridge){
            bool high=p.x> -17.5f&&p.y>10.55f&&(mask&(1<<OuterRoof))==0;
            if(ridge.forceRenderingOff!=high)ridge.forceRenderingOff=high;
        }
        bool exterior=(mask&(1<<Field))!=0&&IslandSpace.Region(p)=="X";
        if(knownReveals&&mask==revealMask&&exterior==revealExterior)return;
        knownReveals=true;revealMask=mask;revealExterior=exterior;
        for(int i=0;i<reveals.Length;i++){
            var part=reveals[i];
            bool show=((mask&part.opposite)!=0||part.exterior&&exterior)&&(mask&part.source)==0;
            if(part.render.enabled!=show)part.render.enabled=show;
        }
    }
    public void Initialize(){
        BypassPorts=IslandJourney.Flag("wi-norooms");
        NoOcclusion=IslandJourney.Flag("wi-noumbra");
        KeepDetail=IslandJourney.Flag("wi-detail");
        warmProof=IslandJourney.Flag("wi-warmproof");
        seals=upperStops;
        // localBounds overrides are per live renderer. Reapply them on
        // load before using any world bounds for LOD or native culling.
        if(sweeps!=null)foreach(var s in sweeps){
            s.render.localBounds=s.local;
            if(s.billboard)s.render.allowOcclusionWhenDynamic=false;
        }
        if(sweeps!=null&&IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-bounds")){
            boundFaults=new bool[sweeps.Length];
            boundChecks=boundFailures=0;
            Debug.Log($"[ViewBounds] tracking={sweeps.Length}");
        }
        facade?.Initialize();
        PrepareCourses();
        // Scene serialization and the standalone asset pipeline both have
        // to preserve the exact approved index ranges. A damaged derived
        // mesh may fall back to its source, never to a missing surface.
        if(reliefChecks!=null&&reliefChecks.Length>0){
            int ready=0;
            for(int n=0;n+2<reliefChecks.Length;n+=3){
                int i=reliefChecks[n];var mesh=far[i];
                if(mesh&&mesh.vertexCount==reliefChecks[n+1]&&mesh.subMeshCount==1&&mesh.GetIndexCount(0)==reliefChecks[n+2])ready++;
                else far[i]=near[i];
            }
            if(ready*3!=reliefChecks.Length)Debug.LogWarning("[Relief] Damaged mesh, original geometry retained");
            Debug.Log($"[Relief] Ready {ready}/{reliefChecks.Length/3} placements");
        }
        bounds=new Bounds[owners.Length];
        movers=new Renderer[owners.Length];
        detail=new bool[owners.Length];
        first=new int[32];next=new int[owners.Length];
        // Links use index + 1 so a missing layer is naturally empty.
        Detailed=0;
        for(int i=0;i<owners.Length;i++){
            Renderer r=owners[i].GetComponent<Renderer>();
            bounds[i]=r.bounds;
            if(moving==null||moving.Length!=owners.Length||moving[i])movers[i]=r;
            next[i]=first[layers[i]];
            first[layers[i]]=i+1;
            detail[i]=owners[i].sharedMesh==near[i];
            if(detail[i])Detailed++;
        }
        lastMask=0;
    }
    static bool Open(string k)=>IslandSpace.State(k)>.00002f;

    // All surveyed dimensions below are in the original east/up/south
    // frame. Account for the reveal, moving leaf and the near-plane corners.
    // A transparent window or a doorway whose leaf belongs to the next
    // layer must be traversed even when its handle is at rest.
    readonly struct Portal {
        public readonly int a,b,panel;
        public readonly string stop;
        public readonly Bounds opening;
        public readonly float approach;
        public Portal(int a,int b,string stop,float x,float y,float z,float rx,float ry,float rz,float approach=.45f,int panel=-1){
            this.a=a;this.b=b;this.stop=stop;
            this.panel=panel;
            opening=new Bounds(new Vector3(x,y,-z),new Vector3(rx+.17f,ry+.17f,rz+.17f)*2f);
            this.approach=approach*approach;
        }
    }
    // Twelve upper corridor runs share one rendering layer and the six
    // central bays share another. A shared layer is not a line of sight:
    // follow the actual open edges in U/Bays before admitting a distant
    // window, the upper stair, or the grounds. X/Z are east/south metres.
    const int Bays=32,Reading=Bays,Salone=Bays+2,Billiards=Bays+4,Nave=Bays+5,
        Fold=Bays+11,Limes=Bays+12,Atelier=Bays+16;
    static readonly Vector4[] gallery={
        new(6.91f,22.171f,4.03f,7.2f),new(-2.65f,6.91f,2.601f,7.2f),
        new(-13.805f,-2.65f,-5.762f,7.2f),new(-13.805f,-2.65f,-10.655f,-5.762f),
        new(-18.404f,-13.805f,-11.397f,-5.762f),new(-17.253f,-13.805f,-5.762f,15.58f),
        new(-33.622f,-13.805f,-14.645f,-11.397f),new(-50.805f,-33.622f,-14.645f,-11.397f),
        new(-54.027f,-50.805f,-14.645f,-8.786f),new(-54.027f,-48.854f,-8.786f,-5.289f),
        new(-52.039f,-48.854f,-5.289f,6.348f),new(-48.854f,-39.27f,3.093f,6.348f),
        new(-42.525f,-39.27f,6.348f,18.584f),new(-39.27f,-34.784f,15.434f,18.584f),
        new(-34.784f,-31.46f,15.434f,26.14f),new(-31.46f,-22.35f,22.89f,26.14f),
        new(-22.35f,-18.784f,15.58f,26.14f),new(-18.784f,-13.805f,15.58f,18.839f)
    };
    static int LayerOf(int room)=>room<Bays?room:room<=Nave?Crown:Landing;
    static int UpperBay(Vector3 p){
        float score=float.MaxValue;
        int nearest=Salone;
        for(int i=0;i<gallery.Length;i++){
            var b=gallery[i];
            float d=Max(Max(p.x-b.y,b.x-p.x),Max(-p.z-b.w,b.z+p.z));
            if(d<=0)return Bays+i;
            if(d<score){score=d;nearest=Bays+i;}
        }
        return nearest;
    }
    static readonly Portal[][] links=Connections();
    static readonly Bounds OuterGate=new Bounds(new Vector3(-.3f,2.68f,-9.448f),new Vector3(4.23f,5.81f,.61f));
    static Portal[][] Connections(){
        var gates=new System.Collections.Generic.List<Portal>{
            new(H,Well,null,-5.71f,1.51f,-2.87f,.34f,2.17f,2.61f),
            new(H,Salone,null,-2.41f,7.96f,.891f,.53f,1.64f,1.31f,panel:0),
            new(H,R,"Reception",-5.35f,1.28f,2.154f,.32f,1.36f,.78f,1.1f),
            new(H,R,"WestPassage",-5.35f,1.28f,5.99f,.32f,1.36f,.82f,1.1f),
            new(H,E,"CourtPassage",6.53f,1.96f,4.948f,.35f,2.27f,2.18f,1.32f),
            new(E,D,"Dining",11.78f,1.54f,-1.716f,.34f,1.64f,1.17f,1.07f),
            new(E,A,null,30.25f,2.21f,2.72f,4.85f,2.61f,4.85f),
            new(H,L,null,-7.10f,2.07f,-7.448f,.36f,2.18f,1.86f),
            new(L,G,"Garden",-28.22f,1.33f,-5.435f,1.12f,1.43f,.48f),
            new(L,M,"Clinic",-42.75f,1.21f,-9.40f,.69f,1.31f,.41f),
            new(L,W,"Showers",-42.75f,1.16f,-5.697f,.65f,1.25f,.26f),
            new(L,S,"Powder",-19.986f,1.22f,-9.24f,.63f,1.28f,.25f),
            new(L,S,"Storeroom",-36.886f,1.22f,-9.24f,.64f,1.28f,.25f),
            new(L,P,"WestReturn",-48.695f,1.36f,-7.448f,.31f,1.46f,1.03f,.96f),
            new(R,P,null,-15.324f,1.56f,7.35f,1.35f,1.69f,.32f),
            new(Billiards,Lounge,null,-18.69f,8.19f,-7.831f,.51f,1.89f,1.21f,panel:2),
            new(Reading,Library,null,18.355f,8.54f,3.81f,1.79f,2.15f,.65f,panel:1),
            new(Atelier,Studio,null,-22.59f,8.19f,21.025f,.54f,1.89f,1.04f,panel:3),
            new(Nave,G,null,-17.57f,8.79f,1f,.52f,1.54f,.84f),
            new(Nave,G,null,-17.57f,8.79f,8.72f,.52f,1.54f,.84f),
            new(Fold,G,null,-38.94f,8.79f,4.86f,.52f,1.54f,.87f),
            new(Limes,G,null,-38.94f,8.79f,9.55f,.52f,1.54f,.87f),
            new(Studio,G,null,-28.22f,8.48f,14.935f,1.73f,2.25f,.66f),
            new(Lounge,G,null,-28.22f,8.48f,-5.215f,1.73f,2.25f,.66f),
            new(Lounge,G,null,-34.32f,8.68f,-5.215f,1.09f,1.99f,.66f),
            new(Lounge,G,null,-22.12f,8.68f,-5.215f,1.09f,1.99f,.66f),
            // The grounds are an endpoint. A view exiting the foyer must
            // not then pass back through the infirmary behind the castle.
            new(H,Field,"MainDoor",-.3f,2.22f,7.23f,1.59f,2.46f,.46f,3.45f),
            new(P,Field,"SouthGrounds",-15.324f,1.38f,18.69f,1.08f,1.49f,.31f,2.39f),
            new(P,Field,"WestGrounds",-51.929f,1.32f,-7.448f,.31f,1.46f,1.07f,2.39f),
            new(S,Field,"Palmhouse",-28.22f,1.33f,-24.61f,1.19f,1.59f,.36f,2.39f),
            new(K,Field,"Warehouse",-41.05f,1.27f,-28.63f,1.21f,1.41f,.31f,2.39f),
            new(M,Field,null,-50.21f,1.96f,-15.55f,1.97f,2.18f,1.89f),
            // The inclined glass starts at y=3.169, well below the lip.
            new(M,Field,null,-48.34f,4.205f,-10.23f,2.62f,1.09f,1.39f),
            new(G,Field,null,-28.22f,13.92f,4.86f,12.81f,2.79f,12.53f)
        };
        for(int i=0;i<gallery.Length;i++)for(int j=i+1;j<gallery.Length;j++){
            var a=gallery[i];var b=gallery[j];
            float x0=Max(a.x,b.x),x1=Min(a.y,b.y),z0=Max(a.z,b.z),z1=Min(a.w,b.w);
            if(Abs(x1-x0)<.001f&&z1-z0>.03f||Abs(z1-z0)<.001f&&x1-x0>.03f)
                gates.Add(new Portal(Bays+i,Bays+j,null,(x0+x1)*.5f,8.838f,(z0+z1)*.5f,
                    (x1-x0)*.5f+.29f,2.7f,(z1-z0)*.5f+.29f));
        }
        var edges=new Portal[Bays+gallery.Length][];
        for(int i=0;i<edges.Length;i++){
            int count=0;
            foreach(var g in gates)if(g.a==i||g.b==i)count++;
            edges[i]=new Portal[count];count=0;
            foreach(var g in gates)if(g.a==i||g.b==i)edges[i][count++]=g;
        }
        return edges;
    }
    // Conservative rectangular projection of all the openings already
    // crossed. Use the first separated box to choose a stable positive
    // depth axis. Intersect the angular ranges in BOTH transverse axes.
    // If the lens is touching the reveal the whole interval is admissible.
    struct Beam {
        int axis;
        float sign,loX,hiX,loY,hiY,depth;
        static void Range(float d,float r,float near,float far,out float lo,out float hi){
            lo=(d-r)/(d-r<0?near:far);
            hi=(d+r)/(d+r>0?near:far);
        }
        public bool Through(Vector3 p,Bounds b){
            var d=b.center-p;var h=b.extents;
            if(axis==0){
                float x=Abs(d.x)-h.x,y=Abs(d.y)-h.y,z=Abs(d.z)-h.z;
                if(Max(Max(x,y),z)<.18f)return true;
                axis=x>y&&x>z?1:y>z?2:3;
                sign=(axis==1?d.x:axis==2?d.y:d.z)<0?-1:1;
                loX=loY=-1e6f;hiX=hiY=1e6f;
            }
            if(axis==1){
                d=new Vector3(d.y,d.z,d.x);h=new Vector3(h.y,h.z,h.x);
            }else if(axis==2){
                d=new Vector3(d.x,d.z,d.y);h=new Vector3(h.x,h.z,h.y);
            }
            float far=sign*d.z+h.z;
            if(far<depth-.035f)return false;
            depth=Max(depth,sign*d.z-h.z);
            if(depth<.01f)return true;
            Range(d.x,h.x,depth,far,out float x0,out float x1);
            Range(d.y,h.y,depth,far,out float y0,out float y1);
            loX=Max(loX,x0);hiX=Min(hiX,x1);loY=Max(loY,y0);hiY=Min(hiY,y1);
            return loX<=hiX&&loY<=hiY;
        }
    }
    static bool FacingGrounds(Portal gate,Vector3 p){
        float x=p.x,y=p.y,z=-p.z;
        switch(gate.a){
            case H:
                if(z<6.78f)return false;
                float d=Max(0,z-9.32f);
                return Abs(x+.3f)<2.49f+1.62f*d&&y<5.93f+2.67f*d;
            case P:return gate.stop=="WestGrounds"?x< -51.46f:z>18.14f;
            case K:return z< -28.13f;
            case S:return z< -24.04f;
            case M:
                if(gate.opening.center.y<4)return x< -48.52f&&y<5.97f+Max(0,-x-53.22f);
                return y>3.93f&&Abs(z+10.23f)<1.67f+.19f*Max(0,y-11.67f)&&
                       Abs(x+48.34f)<2.84f+.69f*Max(0,y-11.67f);
            case G:
                float h=Max(0,y-16.01f);
                return y>11.37f&&Abs(x+28.22f)<13.11f+6.72f*h&&Abs(z-4.86f)<12.87f+6.58f*h;
            default:return true;
        }
    }
    static int Look(Vector3 p,Plane[] frustum,int room,ulong path=0,Beam beam=default){
        int mask=1<<LayerOf(room);path|=1UL<<room;
        foreach(var gate in links[room]){
            int to=gate.a==room?gate.b:gate.a;
            if((path&(1UL<<to))!=0)continue;
            var box=gate.opening;
            bool inside=box.SqrDistance(p)<(to==Field?.075f:gate.approach);
            if(!inside){
                if(gate.stop!=null&&!Open(gate.stop))continue;
                if(room==Field&&!FacingGrounds(gate,p))continue;
                if(frustum!=null&&!GeometryUtility.TestPlanesAABB(frustum,box))continue;
            }
            var clip=beam;
            if(!clip.Through(p,box))continue;
            if(to==Field){
                // Two separate pairs of leaves, more than two metres
                // apart. At grazing angles only the gatehouse is visible.
                if(room==H){
                    mask|=1<<Castle;
                    if(!clip.Through(p,OuterGate))continue;
                    if((path&(1UL<<Well))!=0&&(-5.58f-p.x)*(6.93f+p.z)>(1.24f-p.x)*(p.z-.64f))continue;
                }
                if(room!=G||p.y>4.05f)mask|=Outside;
                continue;
            }
            // On these hinges the leaf is part of the destination itself.
            // Admit that face but don't look through a closed opaque panel.
            if(!inside&&gate.panel>=0&&seals!=null&&gate.panel<seals.Length&&!string.IsNullOrEmpty(seals[gate.panel])&&!Open(seals[gate.panel])||
               gate.a==E&&gate.b==A&&!Open("Court")&&(room==E||(41.94f-p.x+8.99f-p.z)*.70710678f<14.72f)){
                mask|=1<<LayerOf(to);
                continue;
            }
            mask|=Look(p,frustum,to,path,clip);
        }
        return mask;
    }
    static int Select(Vector3 p,Plane[] frustum){
        int mask=Common;
        string region,upper=null;
        if(IslandSpace.InPipeAt(p)){
            // Inspection still permits a full turn at either entrance.
            // Use the original floor.gd lip heights and keep the kiln
            // behind the chute. Above .586 m the bath lies at south z
            // .247..2.352 and the studio run lies beyond 21 m.
            mask|=(1<<Cells)|(1<<Tubes);
            if(p.y>=6.916f){region="U";upper="studio";}
            else if(p.y>=.586f&&p.z> -4f)region="W";
            else return mask|(1<<W)|(1<<Studio);
        }else{
            region=IslandSpace.Region(p);
            if(region=="U")upper=IslandSpace.Place(p);
        }
        switch(region){
            case "X":
                mask|=Outside|Look(p,frustum,Field);
                if(p.z>49.7f&&p.z<61&&p.x>37.4f&&p.x<52.1f||
                  Open("Hatch")&&p.z>40&&p.z<66&&Abs(p.x-42)<16)mask|=1<<Depths;
                break;
            case "Y":
                mask|=Down;
                if(p.z>49.3f&&p.y> -7.1f)mask|=Outside;
                if(IslandSpace.InDrum(p)||p.z>0&&p.z<29&&p.x>18&&p.x<69)
                    mask|=Look(p,frustum,A);
                break;
            case "B":
                mask|=(1<<Cells)|(1<<Tubes)|(1<<Well);
                if(IslandSpace.LowerStair(p)||p.y> -3.98f&&p.x> -16.65f&&p.x< -5.04f&&p.z>0&&p.z<5.92f)
                    mask|=Look(p,frustum,Well);
                break;
            case "U":
                switch(upper){
                    case "library":mask|=Look(p,frustum,Library);break;
                    case "salon":mask|=Look(p,frustum,Lounge);break;
                    case "studio":mask|=Look(p,frustum,Studio);break;
                    case "G":mask|=Look(p,frustum,G);break;
                    default:mask|=Look(p,frustum,UpperBay(p));break;
                }
                break;
            default:
                int room=region switch{
                    "H"=>H,"E"=>E,"D"=>D,"A"=>A,"G"=>G,"P"=>P,"R"=>R,
                    "S"=>S,"W"=>W,"M"=>M,"K"=>K,_=>L
                };
                mask|=Look(p,frustum,room);
                break;
        }
        // Behind the bath there is a service void between the back
        // wall (z=-1.866) and west passage (z=-3.201). A view inside
        // that gap can see both back faces, the chute and the earth.
        // Guided travel uses the chute's own visibility rules above.
        if(!IslandSpace.InPipeAt(p)&&p.z< -1.84f&&p.z> -3.25f&&p.x> -48.8f&&p.x< -38.76f&&
           p.y> -.345f&&p.y<3.82f)
            mask|=Outside|(1<<W)|(1<<P)|(1<<G);
        if((mask&(1<<G))!=0)mask|=(1<<Castle)|(1<<OuterRoof);
        if((mask&((1<<W)|(1<<Studio)))!=0)mask|=1<<Tubes;
        if((mask&(1<<W))!=0&&Open("Bath"))mask|=1<<Cells;
        if(region=="A")mask|=Down;
        return mask&Envelope(p,region,upper);
    }
    // The outdoor skins occupy some of the same volume as the indoor
    // vaults. The outside land also intersects the moving drum. Keep the
    // same physical version of these rooms in the broad reference draw.
    static int Envelope(Vector3 p,string region,string upper){
        if(region=="A"||region=="Y"&&p.z<37)return ~((1<<Field)|(1<<OuterRoof));
        // The east lip sits at y=11.951 over the Salone ceiling at
        // y=12.052. It cannot be seen from inside via the Nave windows
        // further west (x=-17.57), even when the entire court is admitted.
        if(region=="K"||upper=="library"||p.x> -17.5f&&(region=="U"||region=="H"&&p.y>4.8f))
            return ~(1<<OuterRoof);
        return -1;
    }
    public static int ReferenceMask(Vector3 p){
        string region=IslandSpace.Region(p);
        return Envelope(p,region,region=="U"?IslandSpace.Place(p):null);
    }
    // An upstairs lens can see the sky above the cloister without a
    // sightline to the street. Reject the optimisation as soon as ANY
    // independent ground-level opening, the library or a mirror room
    // is in the actual draw. Do not infer this from the actor's room.
    public static bool ThroughGarden(Camera eye){
        const int court=(1<<G)|(1<<Field);
        const int other=(1<<M)|(1<<P)|(1<<S)|(1<<K)|(1<<W)|(1<<Library)|(1<<Cells)|Down;
        int mask=eye.cullingMask;
        if((mask&court)!=court||(mask&other)!=0||IslandSpace.InPipe||!eye.CompareTag("MainCamera"))return false;
        var p=eye.transform.position;
        if(p.y<=4.05f||p.y>=9.38f)return false;
        if((mask&(1<<H))!=0&&(Open("MainDoor")||p.z< -6.75f&&Abs(p.x+.3f)<2.86f))return false;
        string area=IslandSpace.Region(p);
        return area=="U"||area=="G";
    }
    // Reflections may face away from the main view. Supply a direction-
    // independent union from the physical mirror, not its virtual camera.
    public static int Mask(Vector3 p){
        int mask=Select(p,null);
        if((mask&((1<<S)|(1<<W)))!=0)mask|=1<<L;
        return mask;
    }

    // Match the actual projection, including zoom and high density targets.
    // A reduced render size must not lower the independent player's detail.
    public static float DetailScale(Camera eye){
        float density=Max(1f,eye.pixelHeight/1440f);
        return Clamp(.613f*density/Tan(eye.fieldOfView*Deg2Rad*.5f),.76f,3.65f);
    }
    static bool InBakedVolume(Vector3 p){
        // These are the three authored view volumes in IslandOcclusion.
        return p.y> -1.5f&&p.y<11.5f&&(
              Abs(p.x-1.4f)<17.5f&&Abs(p.z-.7f)<13||
              Abs(p.x+30)<22.5f&&Abs(p.z-1.45f)<25.5f)||
              Abs(p.y+3.5f)<4.25f&&Abs(p.x+25)<26&&Abs(p.z-2)<26.5f;
    }
    public void Present(Camera eye,bool immediate=false){
        if(bounds==null)Initialize();
        mainEye=eye;
        var p=eye.transform.position;
        Plane[] view=null;
        if(!forceFull&&!BypassPorts&&(!IslandSpace.InPipe||p.y>=.586f)){
            GeometryUtility.CalculateFrustumPlanes(eye,planes);view=planes;
        }
        int visible=forceFull?-1:Select(p,view);
        bool baked=!forceFull&&!NoOcclusion&&!IslandSpace.InPipe&&InBakedVolume(p)&&
            !Physics.CheckSphere(p,.245f,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore);
        if(eye.useOcclusionCulling!=baked)eye.useOcclusionCulling=baked;
        if(eye.cullingMask!=visible)eye.cullingMask=visible;
        // Dynamic apertures can immediately admit another floor. Resolve
        // those layers before selecting a single near/far pair for the draw.
        IslandChambers.Present(eye,forceFull);
        CurrentMask=eye.cullingMask;
        // A survey rail or a changed lens can present again before this
        // same frame is drawn. Count both passes, including a reversal.
        int frame=Time.frameCount;
        if(countFrame!=frame){changes=0;countFrame=frame;}
        bool fine=forceFull||KeepDetail;
        // A broad diagnostic draw can expose the last distant page of a
        // room the main camera has not seen for several hundred frames.
        // Re-run the same path with -wi-warmproof to advance hidden LOD
        // histories, without changing the room mask of the normal draw.
        int considered=fine||warmProof?-1:CurrentMask;
        facade?.Present(eye,p,considered,fine);
        float scale=DetailScale(eye);
        bool scan=immediate||lastMask==0||lastFine!=fine||(lastEye-p).sqrMagnitude>.0001f||Abs(lastScale-scale)>.001f;
        for(int layer=0;layer<first.Length;layer++){
            int bit=1<<layer;
            if((considered&bit)==0)continue;
            bool check=scan||(lastMask&bit)==0;
            for(int j=first[layer];j!=0;){
                int i=j-1;j=next[i];
                Renderer mover=movers[i];
                if(!check&&mover is null)continue;
                float sq=(mover is null?bounds[i]:mover.bounds).SqrDistance(p);
                var part=courseByOwner[i];
                if(part!=null){
                    if(part.Present(sq,scale*swap[i],fine,singleCourses))changes++;
                    bool intact=part.starts[part.Level]==0;
                    if(detail[i]!=intact){detail[i]=intact;Detailed+=intact?1:-1;}
                    continue;
                }
                if(ReferenceEquals(near[i],far[i]))continue;
                float d=scale*swap[i]*(detail[i]?1.095f:.93f);
                bool want=fine||sq<d*d;
                if(detail[i]==want)continue;
                detail[i]=want;
                owners[i].sharedMesh=want?near[i]:far[i];
                Detailed+=want?1:-1;changes++;
            }
        }
        if(scan){lastEye=p;lastScale=scale;}
        lastMask=considered;lastFine=fine;
        if(boundFaults!=null)CheckOverrides();
    }
}
