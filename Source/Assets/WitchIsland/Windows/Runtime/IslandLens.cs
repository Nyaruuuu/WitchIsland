using System;
using UnityEngine;
using UnityEngine.SceneManagement;
using static UnityEngine.Mathf;

public sealed partial class IslandJourney {
    [Serializable] public struct Lip {public Vector3 origin,inward; public float width;}
    public Lip[] windows;
    static float Curve(float x,float lo,float hi)=>SmoothStep(0,1,InverseLerp(lo,hi,x));
    // The controller hulls also serve interactions, acoustics and
    // first-person travel. A separate static query scene covers only camera
    // clearance at raised trim, solid branches, steps and mineral surfaces.
    [HideInInspector] public MeshCollider lensSolids,lensRamps,lensIvy;
    // Only used in the isolated query scene. No layer collision matrix changes.
    public const int IvyLayer=2;
    [NonSerialized] int ivyEscapes;
    [NonSerialized] bool guardLeaf;
    [NonSerialized] int nearChecks,nearMoves,leafCaps,leafClears;
    [NonSerialized] float nearPeak;
    Vector3 lastLeafShift;
    bool hasLeafShift;
    [HideInInspector] public LensBed[] lensBeds;
    [HideInInspector] public Transform reefForms;
    [HideInInspector] public IslandReefBeds reefContacts;
    [Serializable] public struct LensRock {
        public Vector3 position;
        public float width,height,yaw;
    }
    [Serializable] public sealed class LensBed {
        public LensRock[] roots;
        public MeshCollider[] copies;
        public float radius,vertical,reach;
        public bool shore;
        public const float Load=11f, Retire=12.25f;
        [NonSerialized] int[] owners;
        [NonSerialized] bool[] present;
        [NonSerialized] int live,peak,joins,leaves;
        internal void Setup(){
            owners=new int[copies.Length];
            present=new bool[roots.Length];
        }
        bool Close(in LensRock rock,Vector3 point,float range){
            Vector3 d=point-rock.position;
            if(Abs(d.y)>range+1.5f+vertical*rock.height)return false;
            float limit=range+radius*rock.width;
            return d.x*d.x+d.z*d.z<=limit*limit;
        }
        internal int Refresh(Vector3 point){
            // Retain nearby static shapes. A pooled collider must be
            // inactive before its transform changes, and it never leaves
            // its assigned physics scene. The pool covers the largest overlap
            // in the entire authored placement table, not just a test path.
            for(int i=live-1;i>=0;i--){
                int id=owners[i];
                if(Close(in roots[id],point,Retire))continue;
                present[id]=false;
                var copy=copies[i];
                copy.gameObject.SetActive(false);
                live--;
                copies[i]=copies[live];owners[i]=owners[live];copies[live]=copy;
                leaves++;
            }
            int lo=0,hi=roots.Length;
            while(lo<hi){
                int mid=lo+((hi-lo)>>1);
                if(roots[mid].position.x<point.x-reach)lo=mid+1;else hi=mid;
            }
            for(int i=lo;i<roots.Length&&roots[i].position.x<=point.x+reach;i++){
                if(present[i]||!Close(in roots[i],point,Load))continue;
                ref readonly var rock=ref roots[i];
                var tr=copies[live].transform;
                tr.localScale=new Vector3(rock.width,rock.height,rock.width);
                tr.SetPositionAndRotation(rock.position,Quaternion.Euler(0,rock.yaw,0));
                tr.gameObject.SetActive(true);
                present[i]=true;owners[live++]=i;joins++;
            }
            peak=Max(peak,live);
            return live;
        }
        internal string Report()=> $"{roots.Length} {(shore?"reef":"view")} roots {peak}/{copies.Length} active peak +{joins}/-{leaves}";
    }
    [NonSerialized] bool useBeds,solidReefs,sampledReefs;
    [NonSerialized] Vector3 lastReef;
    [NonSerialized] int bedChecks,reefChecks;
    [NonSerialized] double bedTime,bedPeak;
    // Refresh before placement, each movement step and a first-person warp.
    // A single pool follows the feet, never the current camera or a mirror.
    // All of the roots in this group originally had solid collision.
    internal void GroundMinerals(Vector3 feet){
        if(closingLens)return;
        if(!didLens)PrepareLens();
        if(!solidReefs||sampledReefs&&(feet-lastReef).sqrMagnitude<=.5625f)return;
        double start=Testing?Time.realtimeSinceStartupAsDouble:0d;
        sampledReefs=true;lastReef=feet;
        foreach(var bed in lensBeds)if(bed.shore)bed.Refresh(feet);
        if(Testing){
            double ms=(Time.realtimeSinceStartupAsDouble-start)*1000d;
            reefChecks++;bedPeak=Math.Max(bedPeak,ms);bedTime+=ms;
        }
    }
    [NonSerialized] Scene lensRoom;
    [NonSerialized] PhysicsScene lensTests;
    [NonSerialized] bool hasLens,didLens,closingLens;
    [NonSerialized] Bounds lensBounds;
    readonly Collider[] lensProbe=new Collider[1];
    void PrepareLens(){
        if(didLens)return;
        didLens=true;
        // Split the optional player hulls while the entire hierarchy is
        // inactive. The remaining decorative forms stay in the local scene.
        bool minerals=lensBeds!=null&&lensBeds.Length>0;
        int expected=0;
        if(minerals)foreach(var bed in lensBeds)if(bed.shore)expected+=bed.roots.Length;
        bool shore=expected>0&&!(Testing&&Flag("wi-no-reef-hulls"));
        solidReefs=shore&&reefForms&&reefContacts&&reefContacts.supplied==expected&&
            reefContacts.UseReefs(true);
        if(shore&&!solidReefs)Debug.LogWarning("[Lens] coastal replacement unavailable, keeping original Canopy");
        if(solidReefs){
            reefForms.SetParent(null,false);
            foreach(var bed in lensBeds)if(bed.shore)bed.Setup();
            reefForms.gameObject.SetActive(true);
            Physics.SyncTransforms();
        }
        if(Testing&&Flag("wi-no-lens-geometry")){
            Debug.Log("[Lens] supplemental camera solids bypassed");
            return;
        }
        if(!lensSolids||!lensSolids.sharedMesh||lensSolids.transform.parent||lensSolids.gameObject.activeSelf){
            Debug.LogWarning("[Lens] missing or invalid camera geometry root");
            return;
        }
        double start=Testing?Time.realtimeSinceStartupAsDouble:0;
        var root=lensSolids.gameObject;
        var mesh=lensSolids.sharedMesh;
        lensRoom=SceneManager.CreateScene("Lens queries",new CreateSceneParameters(LocalPhysicsMode.Physics3D));
        SceneManager.MoveGameObjectToScene(root,lensRoom);
        lensTests=lensRoom.GetPhysicsScene();
        lensBounds=mesh.bounds;
        bool steps=lensRamps&&!(Testing&&Flag("wi-no-lens-stairs"));
        if(steps){
            lensRamps.gameObject.SetActive(true);
            lensBounds.Encapsulate(lensRamps.sharedMesh.bounds);
        }
        bool ivy=lensIvy&&!(Testing&&Flag("wi-no-lens-ivy"));
        if(ivy){
            guardLeaf=!(Testing&&Flag("wi-no-lens-reach"));
            lensIvy.gameObject.SetActive(true);
            lensBounds.Encapsulate(lensIvy.sharedMesh.bounds);
        }
        useBeds=minerals&&!(Testing&&Flag("wi-no-lens-stones"));
        if(useBeds){
            if(!solidReefs&&reefForms)reefForms.gameObject.SetActive(true);
            foreach(var bed in lensBeds)if(!solidReefs||!bed.shore)bed.Setup();
        }
        root.SetActive(true);
        lensBounds.Expand(.24f);
        hasLens=true;
        if(Testing){
            double ms=(Time.realtimeSinceStartupAsDouble-start)*1000;
            if(ivy)Debug.Log($"[Lens] wall ivy {lensIvy.sharedMesh.vertexCount} vertices, {lensIvy.sharedMesh.GetIndexCount(0)/3} triangles"+
                $" mesh={UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(lensIvy.sharedMesh)}"+
                $" collider={UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(lensIvy)}");
            Debug.Log($"[Lens] vertices={mesh.vertexCount} triangles={mesh.GetIndexCount(0)/3} prepare={ms:F2} ms"+
                      $" mesh={UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(mesh)}"+
                      $" collider={UnityEngine.Profiling.Profiler.GetRuntimeMemorySizeLong(lensSolids)}"+
                      $" steps={steps} stones={useBeds} reefHulls={solidReefs}"+
                      $" isolated={lensTests.IsValid()&&root.scene==lensRoom&&gameObject.scene!=lensRoom}");
        }
    }
    void OnApplicationQuit(){closingLens=true;}
    void OnDestroy(){
        if(Testing&&hasLens&&lensIvy)Debug.Log($"[Lens] ivy escapes={ivyEscapes}, eye guard={guardLeaf} near={nearChecks} limited={nearMoves} peak={nearPeak:F5}m secondary={leafCaps} clear={leafClears}");
        if(Testing&&(useBeds||solidReefs)){
            Debug.Log($"[Lens] mineral scans={bedChecks} reefScans={reefChecks} total={bedTime:F3} ms peak={bedPeak:F3} ms");
            foreach(var bed in lensBeds)Debug.Log("[Lens] "+bed.Report());
        }
        if(hasLens&&!closingLens&&Application.isPlaying&&lensRoom.IsValid()&&lensRoom.isLoaded&&SceneManager.sceneCount>1)
            SceneManager.UnloadSceneAsync(lensRoom);
        if(solidReefs&&!closingLens&&Application.isPlaying){
            if(reefContacts)reefContacts.UseReefs(false);
            if(reefForms){
                reefForms.gameObject.SetActive(false);
                Destroy(reefForms.gameObject);
            }
        }
        closingLens=true;
        hasLens=solidReefs=useBeds=false;
    }
    const float CameraRadius=.115f;
    float Sweep(Vector3 from,Vector3 diff,float radius=CameraRadius){
        float size=diff.magnitude;
        if(size<.0001f)return 1;
        Vector3 direction=diff/size;
        bool blocked=Physics.SphereCast(from,radius,direction,out var hit,size,Obstacles,QueryTriggerInteraction.Ignore);
        float reach=blocked?hit.distance:size;
        if(blocked)return Max(0,(reach-.028f)/size);
        return 1;
    }
    public void Fly(bool enabled){
        if(flight==enabled||observe!=0||IslandSpace.InPipe)return;
        flight=enabled;
        face=yaw;rate=pace=0;velocity=Vector3.zero;
        swimming=jogging=walking=false;grounded=Survey(.04f);
        travelAudio.Reset();
        ResetLens();
    }
    void ResetLens(){
        PrepareLens();
        hasLeafShift=false;
    }
    static void NearestFacade(Vector3 head,Vector3 direction,ref float nearest,ref Vector3 away){
        // A narrow buttress can leave the central ray between two wall
        // faces for several frames. Seek support across the head width.
        if(Physics.SphereCast(head,.176f,direction,out var hit,nearest,Obstacles,QueryTriggerInteraction.Ignore)&&
            Vector3.Dot(direction,hit.normal)<-.45f&&hit.distance<nearest){
            nearest=hit.distance;
            away=-direction;
        }
    }
    // With the head inside a vine, shortening a boom cast in the forward
    // direction can leave the eye on the back of the next leaf. Find the
    // outside surface from the air, including during camera transitions.
    // Never change the head, the player capsule or interaction ray origins.
    float NearGuard(){
        float tan=Tan(eye.fieldOfView*Deg2Rad*.5f);
        return eye.nearClipPlane*Sqrt(1+tan*tan*(1+eye.aspect*eye.aspect))+.006f;
    }
    const int Vines=1<<IvyLayer;
    Vector3 FacadeEye(Vector3 head,Vector3 origin,float space,float guard){
        const float reach=.52f;
        if(lensBounds.SqrDistance(head)>reach*reach||
           lensTests.OverlapSphere(head,reach,lensProbe,Vines,QueryTriggerInteraction.Ignore)==0)return Vector3.zero;
        if(Testing)++nearChecks;
        float nearest=.61f;
        Vector3 away=Vector3.zero;
        NearestFacade(head,Vector3.right,ref nearest,ref away);
        NearestFacade(head,Vector3.left,ref nearest,ref away);
        NearestFacade(head,Vector3.forward,ref nearest,ref away);
        NearestFacade(head,Vector3.back,ref nearest,ref away);
        if(away.sqrMagnitude<.5f)return Vector3.zero;
        // Start beyond the whole clump, including the extra rolling
        // radius. A sphere already inside the art misses its first hit.
        const float pad=.172f,travel=.605f;
        float range=Min(.42f,.296f-Vector3.Dot(origin-head,away));
        if(range<=0||!lensTests.SphereCast(origin+away*(pad+travel),guard+pad+.025f,
            -away,out var leaf,travel,Vines,QueryTriggerInteraction.Ignore))return Vector3.zero;
        return away*(Min(range,Max(0,travel-leaf.distance))*(1-Curve(space,.54f,.84f)));
    }
    float ClearLeafPath(Vector3 origin,Vector3 movement,float guard){
        float length=movement.magnitude;
        if(length<.0001f)return 1;
        // The vine surface lies on the player's side of the wall and
        // occasionally beyond the shoulder. Recheck the real architectural
        // collision scene and all other dedicated camera blockers.
        float fraction=Sweep(origin,movement,guard);
        if(lensTests.SphereCast(origin,guard,movement/length,out var hit,
            length,~Vines,QueryTriggerInteraction.Ignore))
            fraction=Min(fraction,Max(0,(hit.distance-.009f)/length));
        return fraction;
    }
    Vector3 LeafEye(Vector3 head,Vector3 origin,float space,float dt){
        if(space>=.84f){
            hasLeafShift=false;
            return origin;
        }
        float guard=NearGuard();
        Vector3 aim=FacadeEye(head,origin,space,guard);
        Vector3 move=hasLeafShift?Vector3.MoveTowards(lastLeafShift,aim,2.7f*dt):aim;
        hasLeafShift=true;
        // A quick turn into a decorated corner can outrun the soft
        // envelope. Reserve only the actual near plane in that case.
        if(move!=aim&&aim.sqrMagnitude>1e-9f&&
           lensTests.OverlapSphere(origin+move,guard,lensProbe,Vines,QueryTriggerInteraction.Ignore)>0){
            if(Testing)++leafCaps;
            Vector3 axis=aim.normalized;
            const float reach=.48f;
            if(lensTests.SphereCast(origin+reach*axis,guard+.003f,-axis,out var hit,
                reach,Vines,QueryTriggerInteraction.Ignore)){
                float safe=Min(aim.magnitude,reach-hit.distance);
                if(safe>Vector3.Dot(move,axis)){
                    move=axis*safe;
                    if(Testing)++leafClears;
                }
            }
        }
        if(move.sqrMagnitude>1e-9f){
            float cap=Radius-guard-.004f;
            Vector3 joint=origin-head+Vector3.up*(Eye-Height+Radius);
            if(cap<=0||(joint+move).sqrMagnitude>cap*cap||joint.sqrMagnitude>cap*cap){
                move*=ClearLeafPath(origin,move,guard);
                // Avoid exposing a wall around a corner with a residual
                // offset when the support changes at the end of a sweep.
                if(move.sqrMagnitude>1e-9f&&ClearLeafPath(head,origin+move-head,guard)<1f&&
                   ClearLeafPath(head,origin-head,guard)>=1f){
                    Vector3 best=Vector3.zero;
                    for(int j=0;j<4;j++){
                        Vector3 mid=(best+move)*.5f;
                        if(ClearLeafPath(head,origin+mid-head,guard)>=1f)best=mid;else move=mid;
                    }
                    move=best;
                }
            }
            if(Testing){++nearMoves;nearPeak=Max(nearPeak,move.magnitude);}
        }
        lastLeafShift=move;
        return origin+move;
    }
    void Lens(float dt){
        Transform view=eye.transform;
        Vector3 head=Head;
        if(flight||IslandSpace.InPipe||observe!=0){
            hasLeafShift=false;
            eye.fieldOfView=preferences.fov;
            if(observe!=0)head=Travel(dt);
            view.SetPositionAndRotation(head,Quaternion.Euler(-pitch,yaw,0));
            return;
        }
        eye.fieldOfView=preferences.fov;
        var axis=Quaternion.Euler(0,yaw,0);
        float walk=travelAudio.Bob;
        float phase=travelAudio.Phase;
        var faceOffset=axis*new Vector3(-.0029f*walk*Sin(phase*PI),.0048f*walk*Cos(phase*2*PI),.091f+.037f*Curve(-pitch*Deg2Rad,.51f,1.46f));
        var origin=head+faceOffset*Sweep(head,faceOffset);
        Vector3 pos=hasLens&&guardLeaf?LeafEye(head,origin,Vector3.Distance(origin,head),dt):origin;
        view.SetPositionAndRotation(pos,Quaternion.Euler(-pitch,yaw,0));
    }
    static readonly Vector3 Tree=new(-165,-16.89f,-16),Gate=new(41.94f,-21.6f,17.153f);
    int observe;
    Vector3 from,stop,to;
    float backYaw,backPitch,travel;
    bool leave;
    // Leave the slot on the opening command, before the eased gate mesh
    // starts to rise. A closing gate isn't ready until it has settled.
    bool Shut=>machinery&&machinery.gateFraction==0f&&machinery.gateTarget==0f;
    int Inspection(){
        if(flight||swimming||!grounded||IslandSpace.InPipe)return 0;
        Vector3 offset=Feet-Tree;
        var forward=Quaternion.Euler(0,yaw,0)*Vector3.forward;
        if(Abs(offset.y)<.19f&&offset.x>1.523f&&offset.x<3.461f&&Abs(offset.z)<.448f&&forward.x<-.66f)return 1;
        offset=Feet-Gate;
        return Abs(offset.y)<.095f&&offset.z>.279f&&offset.z<1.899f&&Abs(offset.x)<.503f&&forward.z<-.684f&&Shut?2:0;
    }
    void Inspect(int kind){
        from=Head;
        Vector3 target=kind==1?Tree+new Vector3(.056f,.736f,0):Gate+new Vector3(0,.986f,.319f);
        Vector3 joint=new Vector3(from.x,target.y,from.z);
        if(kind==1)joint.z=Tree.z;else joint.x=Gate.x;
        stop=Vector3.Lerp(from,joint,Sweep(from,joint-from));
        if(Vector3.Distance(joint,stop)>.02f)return;
        to=Vector3.Lerp(stop,target,Sweep(stop,target-stop));
        if(Vector3.Distance(to,target)>.059f)return;
        observe=kind;backYaw=yaw;backPitch=pitch;
        yaw=kind==1?-90:180;
        pitch=(kind==1?-.068f:-.143f)*Rad2Deg;
        velocity=Vector3.zero;pace=rate=travel=0;leave=false;
    }
    Vector3 Travel(float dt){
        if(!grounded||observe==2&&!Shut)leave=true;
        float a=Vector3.Distance(from,stop),b=Vector3.Distance(stop,to);
        travel=MoveTowards(travel,leave?0:a+b,dt*(observe==1?4.15f:2.83f));
        float u=(a+b)*Curve(travel,0,a+b);
        if(leave&&travel<.0001f){
            observe=0;yaw=backYaw;pitch=backPitch;ResetLens();
        }
        return u<a?Vector3.Lerp(from,stop,u/Max(.001f,a)):Vector3.Lerp(stop,to,(u-a)/Max(.001f,b));
    }
}
