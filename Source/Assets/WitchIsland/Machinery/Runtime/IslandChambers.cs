using System;
using UnityEngine;
using static UnityEngine.Mathf;

// Windows only. Render admission follows Depths' moving apertures and the final
// camera, never the actor's feet. All scene nodes and colliders remain live.
public sealed partial class IslandChambers : MonoBehaviour
{
    public const int Court=0, Porch=1, Stairs=2, Lift=3, Landing=4, Works=5,
        Cold=6, Racks=7, Gallery=8, Store=9, Culvert=10, East=11, FirstBed=12;
    const int A=1<<IslandVisibility.A, D=1<<IslandVisibility.Depths, M=1<<IslandVisibility.Magazine;
    const float Center=41.94f, Axis=8.99f, Shutter=-6.493f;
    public static bool Bypass, KeepDetail;
    public static int Hidden {get; private set;}
    public static int Reduced {get; private set;}
    public static int Admitted {get; private set;}
    static IslandChambers active;

    [Serializable] public sealed class Section
    {
        public Renderer[] renders;
        public MeshFilter[] filters;
        public Renderer[] movers;
        public Mesh[] near, far;
        public float[] ranges;
        [NonSerialized] public bool hidden;
        [NonSerialized] bool[] coarse;
        internal bool IsReduced(int index)=>coarse!=null&&coarse[index];
        public Renderer fringe;
        public MeshFilter featured;
        [NonSerialized] bool partial;
        [NonSerialized] Transform[] surfaces;
        [NonSerialized] Vector3[] restPose;
        public void Deflect(WIMachinery driver,int key,float offset)
        {
            if(surfaces==null){
                surfaces=new Transform[renders.Length];
                restPose=new Vector3[renders.Length];
                for(int i=0;i<renders.Length;i++){
                    Renderer r=renders[i];
                    if(!r)continue;
                    var t=r.transform;
                    // The wheel sets have their own phase and suspension.
                    // Never translate a support, a collision or a moving axle.
                    if(t.childCount!=0 || r.TryGetComponent<Collider>(out _) ||
                       driver.rollers.Length>0&&Array.IndexOf(driver.rollers,t,key*8,8)>=0 ||
                       driver.links.Length>0&&Array.IndexOf(driver.links,t,key*4,4)>=0)continue;
                    surfaces[i]=t;
                    restPose[i]=t.localPosition;
                }
            }
            Vector3 shift=Vector3.up*offset;
            for(int i=0;i<surfaces.Length;i++)if(surfaces[i])surfaces[i].localPosition=restPose[i]+shift;
        }
        // A shared wall can be seen from the neighbouring room. Keep only
        // its renderer while the rest of the chamber remains hidden.
        public void Set(bool visible,bool keepFringe=false)
        {
            bool retain=!visible&&keepFringe;
            if(hidden==!visible&&partial==retain)return;
            if(hidden!=!visible){
                hidden=!visible;
                Hidden+=hidden?renders.Length:-renders.Length;
                for(int i=0;i<renders.Length;i++)if(renders[i])renders[i].forceRenderingOff=hidden;
            }
            if(fringe&&partial!=retain){
                fringe.forceRenderingOff=hidden&&!retain;
                Hidden+=retain?-1:1;
            }
            partial=retain;
        }
        public void Detail(Vector3 p,float scale,bool reset,bool onDisplay=false)
        {
            if(filters.Length==0||!reset&&hidden&&!partial)return;
            if(coarse==null)coarse=new bool[filters.Length];
            for(int i=0;i<filters.Length;i++){
                if(!reset&&hidden&&movers[i]!=fringe)continue;
                float d=ranges[i]*scale*(coarse[i]?.93f:1.095f);
                // Bounds follow the lift, platforms, trucks, jack screws and gears.
                bool low=!reset&&(!onDisplay||filters[i]!=featured)&&movers[i].bounds.SqrDistance(p)>d*d;
                if(low==coarse[i])continue;
                coarse[i]=low;
                if(filters[i])filters[i].sharedMesh=low?far[i]:near[i];
                Reduced+=low?1:-1;
            }
        }
        public void InspectDetail(bool compare)
        {
            if(coarse==null)return;
            // A second draw must not advance the hysteresis or change the
            // stored state of moving meshes outside the current view.
            for(int i=0;i<coarse.Length;i++)if(coarse[i]&&filters[i])
                filters[i].sharedMesh=compare?near[i]:far[i];
        }
    }
    // Allocated only by the internal transition study. Compare an actual
    // LOD decision at the present pose, never a stale transform or a trimmed
    // index buffer left over from the previous camera.
    public sealed class DetailStudy
    {
        struct Entry
        {
            public Section section;
            public int index,code,layer;
            public bool visible,reduced;
            public Mesh actual,other;
            public MeshFilter Filter=>section.filters[index];
            public bool Visible()
            {
                Renderer r=section.movers[index];
                return r&&r.enabled&&!r.forceRenderingOff&&r.gameObject.activeInHierarchy&&Filter;
            }
        }
        Entry[] items;
        int[] changed;
        int count,applied;
        public int Capacity=>items?.Length??0;
        public void Prime()
        {
            if(!IslandJourney.Flag("wi-study")||!active)
                throw new InvalidOperationException("Missing Windows chamber study");
            Restore();
            var blocks=active.zones;
            int n=0;
            foreach(var s in blocks)n+=s.filters.Length;
            if(items==null||items.Length!=n){items=new Entry[n];changed=new int[n];}
            count=0;
            int at=0;
            for(int k=0;k<blocks.Length;k++){
                var s=blocks[k];
                for(int j=0;j<s.filters.Length;j++){
                    // Negative IDs leave the non-negative building list intact.
                    ref var e=ref items[at++];
                    e=new Entry{section=s,index=j,code=-(k*10000+j+1),
                        layer=1<<s.movers[j].gameObject.layer,reduced=s.IsReduced(j)};
                    e.visible=e.Visible();
                }
            }
        }
        public int Capture(int fromMask,int toMask)
        {
            if(items==null||applied!=0)throw new InvalidOperationException("Unbalanced chamber study");
            count=0;
            for(int i=0;i<items.Length;i++){
                ref var e=ref items[i];
                bool low=e.section.IsReduced(e.index),visible=e.Visible();
                if(low!=e.reduced&&visible&&e.visible&&(fromMask&toMask&e.layer)!=0){
                    e.actual=e.Filter.sharedMesh;
                    e.other=(e.reduced?e.section.far:e.section.near)[e.index];
                    changed[count++]=i;
                }
                e.reduced=low;e.visible=visible;
            }
            return count;
        }
        public void Append(int[] destination,int offset)
        {
            for(int i=0;i<count;i++)destination[offset+i]=items[changed[i]].code;
        }
        public void Apply()
        {
            while(applied<count){
                var e=items[changed[applied++]];
                e.Filter.sharedMesh=e.other;
            }
        }
        public void Restore()
        {
            while(applied>0){
                var e=items[changed[--applied]];
                if(e.Filter)e.Filter.sharedMesh=e.actual;
            }
        }
    }
    public WIMachinery machine;
    public Section[] zones;
    readonly Plane[] planes=new Plane[6];
    // The steel face flexes on its mounts. The collision leaf, rack,
    // spindle centres, cabinet and inspection anchor stay on their tracks.
    Transform gateFace;
    Vector3 gateRest;
    bool gateMoving;
    internal static Vector3 GateFaceTravel=>active && active.gateFace ?
        active.gateFace.localPosition-active.gateRest:Vector3.zero;
    void ResetGateFace()
    {
        if(gateMoving && gateFace)gateFace.localPosition=gateRest;
        gateMoving=false;
    }
    void PresentGate()
    {
        if(!machine.RackActive){ResetGateFace();return;}
        if(!gateFace){
            var root=machine.rig[18];
            var face=root.Find("Portcullis_gate");
            if(!face||face.childCount!=0||face.TryGetComponent<Collider>(out _)||
               !face.TryGetComponent<MeshRenderer>(out _))return;
            gateFace=face;
            gateRest=face.localPosition;
        }
        var f=machine.RackForce(0);
        float shear=Max(-machine.gate*WIMachinery.GateStroke,.00054f*f.y+.00145f*f.z);
        float flex=.0022f*f.y+.0041f*f.z;
        gateFace.localPosition=gateRest+new Vector3(0,shear,flex);
        gateMoving=true;
    }

    int lastBed=-1;
    float lastOffset;
    void Deflect(int key,float offset)
    {
        if(key==lastBed&&lastOffset==offset)return;
        if(lastBed>=0&&key!=lastBed)zones[FirstBed+lastBed].Deflect(machine,lastBed,0);
        if(key>=0)zones[FirstBed+key].Deflect(machine,key,offset);
        lastBed=key;lastOffset=offset;
    }
    bool live,checkingDetail;
    void OnEnable(){BindMovingBodies();WatchCuts();active=this;Hidden=Reduced=Admitted=0;}
    // Indices follow Tools/Machinery/generate.py RIG. The cab's roof and
    // shutter belong to its moving body. Landing shutters move independently.
    // Keep this list common to body setup and the study of actual contacts.
    internal static void VisitBodies(WIMachinery m,Action<Transform> bind)
    {
        foreach(var deck in m.beds)bind(deck);
        var rig=m.rig;
        for(int i=0;i<=5;i++)bind(rig[i]); // Lodge leaves, shelf, lip and hatch
        bind(rig[10]); // Cage
        for(int i=11;i<=13;i++)bind(rig[i]); // Ward, vault door and vent
        for(int i=15;i<=18;i++)bind(rig[i]); // Cabinets and portcullis
        for(int i=20;i<=23;i++)bind(rig[i]); // Waterway door, hoist and iris
        for(int i=26;i<=29;i++)bind(rig[i]); // Telescopic rams
        bind(m.shutterBoxes[0].transform);
        bind(m.shutterBoxes[1].transform);
    }
    bool boundBodies;
    void BindMovingBodies()
    {
        if(boundBodies||!Application.isPlaying||!machine)return;
        bool study=IslandJourney.Flag("wi-study");
        if(!study||!IslandJourney.Flag("wi-moving-machine"))return;
        int roots=0,parts=0;
        void Bind(Transform anchor)
        {
            var body=anchor.gameObject.AddComponent<Rigidbody>();
            body.isKinematic=true;
            body.useGravity=false;
            body.interpolation=RigidbodyInterpolation.None;
            var shapes=anchor.GetComponentsInChildren<Collider>(true);
            foreach(var c in shapes)if(c.attachedRigidbody!=body||c is MeshCollider mesh&&!mesh.convex)
                throw new InvalidOperationException("Invalid mechanism shape "+c.name);
            roots++;parts+=shapes.Length;
        }
        VisitBodies(machine,Bind);
        Physics.SyncTransforms();
        boundBodies=true;
        Debug.Log($"[Chambers] Moving bodies={roots} compound shapes={parts}");
    }
    void OnDisable(){ResetGateFace();StopWatching();if(active==this){Deflect(-1,0);Restore();active=null;}}
    void Restore()
    {
        EndReference();
        finalEye=null;ReleaseCuts();
        if(!live)return;
        for(int i=0;i<zones.Length;i++){
            zones[i].Set(true);
            zones[i].Detail(default,1f,true);
        }
        Admitted=0;
        live=false;
    }
    void EndReference()
    {
        if(!checkingDetail)return;
        for(int i=0;i<zones.Length;i++)zones[i].InspectDetail(false);
        InspectCutDetail(false);
        checkingDetail=false;
    }
    // Internal paired renders isolate admission from mesh resolution. The
    // caller restores the main lens with Present(), even if a draw fails.
    public static void ReferenceView(Camera eye,bool fullDetail)
    {
        var c=active;
        if(!c||!eye||!c.live)return;
        if(fullDetail){
            c.checkingDetail=true;
            c.InspectCutDetail(true);
            for(int i=0;i<c.zones.Length;i++)c.zones[i].InspectDetail(true);
        }else{
            c.finalEye=null;c.ReleaseCuts();
            for(int i=0;i<c.zones.Length;i++)c.zones[i].Set(true);
        }
    }
    public static void Present(Camera eye,bool full)
    {
        var c=active;
        if(!c)return;
        c.EndReference();
        c.Deflect(c.machine.DeflectedBed,c.machine.Deflection);
        c.PresentGate();
        if(full||Bypass||!eye||(eye.cullingMask&(A|D|M))==0){
            c.Restore();
            return;
        }
        c.Paint(eye);
    }
    bool Opening(float x,float y,float z,float rx,float ry,float rz)
    {
        var box=new Bounds(new Vector3(x,y,z),new Vector3(rx+.15f,ry+.15f,rz+.15f)*2f);
        return GeometryUtility.TestPlanesAABB(planes,box);
    }
    // A tilted frustum can overlap all six support planes of an arch
    // behind the eye. Check its four extreme rays against the wall normal.
    // Unity's plane order is left, right, bottom, top, near, far.
    bool RearWallInFront()
    {
        for(int side=0;side<2;side++){
            for(int edge=2;edge<4;edge++){
                Vector3 ray=Vector3.Cross(planes[side].normal,planes[edge].normal);
                float toward=Vector3.Dot(ray,planes[4].normal);
                if(Abs(toward)<.0001f || ray.z*toward>=-.0001f)return true;
            }
        }
        return false;
    }
    // Project a whole interval, including both near and far limits, through
    // a wall or floor cut. Never reject a box touching the plane or the eye.
    static bool Crosses(float origin,float low,float high,float s0,float s1,float aperture,float half)
    {
        float a=(low-origin)*s0,b=(low-origin)*s1;
        float c=(high-origin)*s0,d=(high-origin)*s1;
        float left=origin+Min(Min(a,b),Min(c,d));
        float right=origin+Max(Max(a,b),Max(c,d));
        return left<=aperture+half&&right>=aperture-half;
    }
    static bool AcrossWing(float x,float z,float wall,float gap,float x0,float x1,float z0,float z1)
    {
        float a=(wall-x)/(x0-x), b=(wall-x)/(x1-x);
        return a<=0||a>=1||b<=0||b>=1||Crosses(z,z0,z1,a,b,27.51f,gap);
    }
    // From the cold hall, project a generous bound of each complete load
    // (plate, underframe, fixtures) through the full structural opening.
    // Keep near, moving and grazing silhouettes, even with the shutter
    // closed. Never narrow the opening to the lower inspection slit.
    static bool BehindMouth(Vector3 eye,Vector3 bed)
    {
        const float rake=5.0f;
        float wall=eye.z-17.153f, depth=eye.z-bed.z;
        if(depth-rake<=wall||wall<=0f)return true;
        return Crosses(eye.x,bed.x-rake,bed.x+rake,wall/(depth+rake),wall/(depth-rake),Center,3.43f);
    }
    void Paint(Camera eye)
    {
        var m=machine;
        Vector3 p=eye.transform.position;
        int mask=eye.cullingMask;
        float x=p.x,y=p.y,z=p.z,dx=Abs(x-Center),dz=Abs(z-Axis);
        bool under=IslandSpace.Underground(p), drum=IslandSpace.InDrum(p);
        bool open=m.iris>.0001f;
        // The transition from the well to the court is governed by the two
        // live iris halves, not the height of the player's body or the lift.
        bool plant=IslandSpace.InVault(p),outfall=IslandSpace.InWaterway(p);
        bool upWell=y>=Shutter-.30f&&drum || open&&plant;
        bool threshold=under?upWell:(mask&A)!=0;
        bool court=threshold&&(under||(Center-x+Axis-z)*.70710678f<15.621f||IslandSpace.State("Court")>0);
        // Through the paired court doors, an E/H observer can see the active
        // bed too. Its renderers are on the independent Magazine layer.
        int expanded=mask;
        if(court)expanded|=A|M;
        bool lower=under&&y< -4.17f;
        bool beam=z>49.3f&&x>=38.3f&&x<=50.911f;
        bool passage=m.vaultLeaf>0||m.louvre>0;
        bool well=lower&&(z>37f||m.surgery>0&&passage);
        bool stairs=beam||(p-new Vector3(Center,.456f,56f)).sqrMagnitude<335f||well;
        bool lift=beam&&y<.944f||well;
        bool works=lower&&(z>.51f||passage&&m.gate>0&&m.sluice>0);
        bool cellar=under&&y> -24.02f&&y< -10.1f&&(z>.51f||m.sluice>0);
        bool wing=x<28.14f||x>55.71f;
        bool access=z<37.84f||passage||wing||x>49.827f;
        bool throat=(m.busy||open)&&court;
        bool transit=m.surgery>0&&m.vaultLeaf>0;
        // The entire engine hall is a single, tall volume. Both the rim
        // under the deck and the high winding train are visible from the
        // inspection slit. Never clip a load against a former floor.
        bool nearGate=dx<3.36f&&z<18.83f;
        bool inGallery=plant&&z<16.43f&&y> -23.62f&&y< -12.33f;
        bool shaft=y<-.30f&&drum&&(y<=Shutter+.30f||open);
        if(under||throat)GeometryUtility.CalculateFrustumPlanes(eye,planes);
        bool fromAbove=throat&&open&&Opening(Center,Shutter,Axis,4.27f,.31f,4.27f);
        bool sight=shaft||fromAbove;
        bool throughGate=(under||sight)&&Opening(Center,-16.12f,17.153f,3f,5.82f,.92f);
        bool interior=plant||sight||nearGate&&cellar;
        // Inside the operations booth, a closed leaf AND closed louvre
        // hide the whole intermediate room. Share its existing portal test.
        bool sealedBooth=!access&&x>=37.88f&&z<45.69f&&y>=-21.66f&&y<=-18.36f;
        bool throughPane=!sealedBooth&&(cellar||well)&&(z<46.063f||transit)&&
            (m.gate>.0001f?throughGate:Opening(Center,-20.907f,17.15f,.66f,.624f,.82f));
        bool show=interior||throughPane||outfall&&(m.sluice>.0001f||z>IslandSpace.Outfall-2.81f);
        // From the gate and the viewing slit, the hall may already be
        // visible while the lens is still in the cold room. Pass the same
        // sightline through the real shutter to the court and its dome.
        // Never infer that the lift platform itself seals the opening.
        if(under && open && show && !court &&
           Opening(Center,Shutter,Axis,4.27f,.31f,4.27f)){
            court=threshold=throat=true;
            expanded|=A|M;
        }
        bool room=show;
        bool cold=cellar&&(access||x<37.88f)||(interior||outfall)&&throughGate;
        if((plant||outfall)&&throughGate&&m.gate>.001f){
            works|=passage;
            cellar=true;
        }
        if(fromAbove)expanded|=D;
        if(expanded!=mask)eye.cullingMask=expanded;
        bool racks=cellar&&(z>.51f||m.gate>0)&&access;
        if(inGallery){
            // Both LODs of the central frame begin at z=16.317. The two
            // outer banks are sealed behind the sides of the exchange.
            if(z<16.29f&&!eye.orthographic&&!RearWallInFront())cold=throughGate=false;
            if(!throughGate)racks=works=well=stairs=lift=false;
        }
        // Only the central hall connects the two insulated wings. The west
        // aperture is wider and twice as high as its eastern counterpart.
        bool east=racks;
        bool westMouth=false,eastMouth=false;
        if(racks){
            westMouth=Opening(27.97f,-18.91f,27.51f,.62f,3.13f,3.86f);
            eastMouth=Opening(55.91f,-20.31f,27.51f,.62f,1.76f,1.97f);
            if(x>28.35f&&!westMouth)racks=false;
            if(x<55.54f&&!eastMouth)east=false;
        }
        bool culvert=outfall||room&&(z<IslandSpace.Outfall+2.84f||
            Opening(Center,-19.45f,IslandSpace.Outfall,2.316f,2.35f,.81f));
        if(cellar&&!plant&&y> -21.64f&&y< -14.21f&&z>2.63f&&z<52.31f){
            // From the bottom of either aisle, two openings must line up.
            // Retain the entire cold hall: it supplies the wing-side lining.
            if(x<27.58f&&x>7.11f){
                east&=westMouth&&AcrossWing(x,z,27.97f,4.06f,55.69f,56.11f,25.47f,29.55f);
                if(!westMouth||!AcrossWing(x,z,27.97f,4.06f,38.77f,45.11f,16.23f,18.19f))room=show=culvert=false;
            }else if(x>56.31f&&x<85.17f){
                racks&=eastMouth&&AcrossWing(x,z,55.91f,2.17f,27.76f,28.18f,23.45f,31.57f);
                if(!eastMouth||!AcrossWing(x,z,55.91f,2.17f,38.77f,45.11f,16.23f,18.19f))room=show=culvert=false;
            }
        }
        bool gallery=show||throat;
        bool store=gallery;
        bool project=gallery&&!interior&&!outfall&&!throat&&!eye.orthographic&&z>19.6f;
        int bits=(court?1<<Court:0)|(threshold?1<<Porch:0)|(stairs?1<<Stairs:0)|
            (lift?1<<Lift:0)|(well?1<<Landing:0)|(works?1<<Works:0)|
            (cold?1<<Cold:0)|(racks?1<<Racks:0)|(east?1<<East:0)|(gallery?1<<Gallery:0)|
            (store?1<<Store:0)|(culvert?1<<Culvert:0);
        int displayed=0;
        for(int i=0;i<m.beds.Length;i++){
            Vector3 bed=m.beds[i].position;
            float peak=bed.y+m.heights[i];
            bool presented=court&&peak> -6.998f;
            if(presented)displayed|=1<<(FirstBed+i);
            bool tray=gallery||presented;
            if(tray&&project&&!presented)tray=BehindMouth(p,bed);
            if(tray)bits|=1<<(FirstBed+i);
        }
        // Both original LODs include the trim at z=2.40..2.64 and the
        // cryostat rails, which span z=2.40..26.04. These are outside
        // the adjoining room's doorway tests but inside the exchange.
        // Trim remains visible from the low walk, either threshold and
        // the viewing slit, including outside the plate clipping volume.
        bool lining=gallery&&(sight||y> -24.15f&&y< -10.1f&&x>27.56f&&x<56.25f);
        bool westTrim=lining&&Opening(28.00f,-17.79f,2.42f,.24f,4.28f,.41f);
        bool eastTrim=lining&&Opening(55.88f,-17.79f,2.42f,.24f,4.28f,.41f);
        bool frame=lining&&(westTrim||eastTrim||
            Opening(28.00f,-17.79f,13.25f,.16f,3.94f,10.93f)||
            Opening(55.88f,-17.79f,14.22f,.16f,3.94f,11.89f));
        bool sideWall=cellar&&wing&&!gallery&&Opening(x<Center?27.82f:56.06f,-17.91f,8.99f,.34f,4.42f,8.22f);
        bool ceiling=false;
        float scale=IslandVisibility.DetailScale(eye);
        for(int i=0;i<zones.Length;i++){
            bool visible=(bits&(1<<i))!=0;
            var section=zones[i];
            section.Set(visible,i==Cold?frame:i==Racks?westTrim:i==East?eastTrim:
                i==Gallery&&sideWall);
            section.Detail(p,scale,KeepDetail,(displayed&(1<<i))!=0);
        }
        finalEye=eye;finalGallery=inGallery&&z>1.42f;finalCeiling=ceiling;
        finalTrim=frame||westTrim||eastTrim||ceiling;
        Admitted=bits;
        live=true;
    }
}
