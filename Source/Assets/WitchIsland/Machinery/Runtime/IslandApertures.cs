using System;
using Unity.Collections;
using UnityEngine;
using static UnityEngine.Mathf;

// Only the isolated Windows player builder supplies aperture meshes. Generated slices have no colliders,
// renderers or materials of their own. The original renderer and draw order
// are retained; clipping edits only a private index buffer on static pieces.
public sealed partial class IslandChambers
{
    public const int PlateGroupSize=128*3;
    const float EyePad=.125f;
    // The upper face of the store ceiling is visible through narrow seams
    // between the exchange floor and the steel walkways. Its top is -24.09.
    const float StoreRoof=-24.10f;
    [Serializable] public sealed class Plate
    {
        public Mesh whole, trim;
        public Bounds[] volumes;
        [NonSerialized] NativeArray<int> order;
        [NonSerialized] bool[] mask;
        [NonSerialized] public bool ceilingOnly;
        internal int Count=>order.IsCreated?order.Length:0;
        internal bool Mutable=>volumes!=null&&volumes.Length>0&&trim&&trim.isReadable;
        internal void Capture()
        {
            // The build-time copy always has a single UInt32 submesh. Close
            // the read-only view before changing the mesh, or Unity must keep
            // a second copy of its vertices as well as its indices.
            using(var source=Mesh.AcquireReadOnlyMeshData(trim)){
                var indices=source[0].GetIndexData<int>();
                if(trim.indexFormat!=UnityEngine.Rendering.IndexFormat.UInt32 ||
                    indices.Length!=whole.GetIndexCount(0)||trim.GetIndexCount(0)!=whole.GetIndexCount(0))
                    throw new InvalidOperationException("Unexpected aperture index layout "+trim.name);
                order=new NativeArray<int>(indices,Allocator.Persistent);
            }
            mask??=new bool[volumes.Length];
            for(int i=0;i<mask.Length;i++)mask[i]=true;
        }
        internal void Return()
        {
            // Restore the private copy's original order before returning its
            // storage. Re-entry and re-enabling must start from all triangles.
            try {
                if(whole&&trim&&trim.isReadable&&trim.GetIndexCount(0)!=order.Length)
                    Publish(order,order.Length);
            }finally{
                order.Dispose();
                order=default;
                ceilingOnly=false;
            }
        }

        static bool Framed(Plane[] planes,Vector3 c,Vector3 e)
        {
            for(int i=0;i<6;i++){
                Plane q=planes[i];
                Vector3 n=q.normal;
                if(Vector3.Dot(n,c)+q.distance+Abs(n.x)*e.x+Abs(n.y)*e.y+Abs(n.z)*e.z<-.44f)return false;
            }
            return true;
        }
        static bool Portal(Vector3 p,Vector3 c,Vector3 e,float height,float x,float z,float rx,float rz)
        {
            float top=c.y+e.y;
            if(top>=height || p.y<=height+.10f+EyePad)return true;
            // Include every eye in the cached cell. Crossing scales increase
            // monotonically with eye height and receiver height separately.
            float a=(p.y+EyePad-height)/(p.y+EyePad-top);
            float b=(p.y-EyePad-height)/(p.y-EyePad-c.y+e.y);
            return Crosses(p.x,c.x-e.x,c.x+e.x,a,b,x,rx+EyePad)&&
                Crosses(p.z,c.z-e.z,c.z+e.z,a,b,z,rz+EyePad);
        }
        static bool Drain(Vector3 p,Vector3 c,Vector3 e)
        {
            const float plane=1.345f-IslandSpace.Tail;
            float edge=c.z+e.z;
            if(edge>=plane||p.z<=plane+.15f+EyePad)return true;
            float a=(p.z+EyePad-plane)/(p.z+EyePad-edge);
            float b=(p.z-EyePad-plane)/(p.z-EyePad-c.z+e.z);
            return Crosses(p.x,c.x-e.x,c.x+e.x,a,b,Center,1.62f+EyePad)&&
                Crosses(p.y,c.y-e.y,c.y+e.y,a,b,-20.26f,1.92f+EyePad);
        }
        static bool Admit(int id,Plane[] planes,Vector3 p,Bounds b,bool simple)
        {
            Vector3 c=b.center,e=b.extents;
            if(!Framed(planes,c,e))return false;
            // The exchange surrounds the observer. Its walls and arch span
            // the full room, so only reject groups outside the padded lens.
            if(simple||id==5711)return true;
            if(id==5761)return Drain(p,c,e);
            if(id==5730&&c.y+e.y>=StoreRoof)return true;
            // The western stair can be seen both from its own landing and
            // diagonally down the central shaft when the carrier is absent.
            if(Portal(p,c,e,-23.687f,Center,Axis,4.81f,4.81f))return true;
            return Portal(p,c,e,-21.766f,Center-7.56f,Axis-5.4f,5.10f,1.68f);
        }
        void Publish(NativeArray<int> source,int count)
        {
            const UnityEngine.Rendering.MeshUpdateFlags flags=
                UnityEngine.Rendering.MeshUpdateFlags.DontRecalculateBounds|
                UnityEngine.Rendering.MeshUpdateFlags.DontValidateIndices;
            trim.SetIndexBufferData(source,0,0,count,flags);
            var desc=new UnityEngine.Rendering.SubMeshDescriptor(0,count,MeshTopology.Triangles);
            desc.bounds=whole.bounds;desc.firstVertex=0;desc.vertexCount=trim.vertexCount;
            trim.SetSubMesh(0,desc,flags);
        }
        public void Prepare(IslandChambers host,int id,Plane[] planes,Vector3 eye,bool simple,bool ceiling)
        {
            if(!order.IsCreated)host.Capture(this,false);
            ceilingOnly=ceiling;
            bool changed=false;
            for(int i=0;i<volumes.Length;i++){
                bool keep=ceiling?volumes[i].center.y+volumes[i].extents.y>=StoreRoof:Admit(id,planes,eye,volumes[i],simple);
                if(mask[i]!=keep){mask[i]=keep;changed=true;}
            }
            if(!changed)return;
            CutUploads++;
            var compact=host.PackingBuffer();
            int written=0,start=-1;
            // Consecutive runs are copied intact. Ties at coplanar seams see
            // exactly the original triangle order, including cut-out decals.
            for(int i=0;i<=mask.Length;i++){
                if(i<mask.Length&&mask[i]){
                    if(start<0)start=i*PlateGroupSize;
                }else if(start>=0){
                    int count=System.Math.Min(i*PlateGroupSize,order.Length)-start;
                    NativeArray<int>.Copy(order,start,compact,written,count);
                    written+=count;
                    start=-1;
                }
            }
            // Keep a valid submesh even when no block crossed the apertures.
            if(written==0){NativeArray<int>.Copy(order,compact,3);written=3;}
            Publish(compact,written);
        }
    }
    [Serializable] public sealed class OpeningMesh
    {
        public int id,section;
        public MeshRenderer renderer;
        public MeshFilter filter;
        public Plate high,low;
        [NonSerialized] bool comparingLow;
        public void InspectDetail(bool compare)
        {
            // The global LOD audit knows about whole meshes. A bound
            // aperture uses a private index buffer and needs the same
            // substitution before the reference camera's pre-cull.
            if(compare){
                comparingLow=filter&&low!=null&&low.trim&&high!=null&&high.whole&&filter.sharedMesh==low.trim;
                if(comparingLow)filter.sharedMesh=high.whole;
            }else if(comparingLow){
                if(filter)filter.sharedMesh=low.trim;
                comparingLow=false;
            }
        }
        internal Plate Level(Mesh m)=>m&&high!=null&&low!=null?
            (m==high.whole||m==high.trim?high:m==low.whole||m==low.trim?low:null):null;
        public int Select(IslandChambers host,bool enabled,Plane[] planes,Vector3 p,bool moved,bool simple,bool ceiling=false)
        {
            // On scene unload the filter may already be a destroyed Unity
            // object even though its managed wrapper is still referenced.
            if(!filter||high==null||low==null)return 0;
            var m=filter.sharedMesh;
            if(!m)return 0;
            Plate plate=Level(m);
            if(plate==null||!plate.whole||!plate.trim)return 0;
            if(!enabled){
                if(m==plate.trim)filter.sharedMesh=plate.whole;
                return 0;
            }
            if(plate.volumes!=null&&plate.volumes.Length!=0){
                if(!plate.trim.isReadable){
                    if(m==plate.trim)filter.sharedMesh=plate.whole;
                    return 0;
                }
                // The fixed ceiling subset survives turns and small moves.
                // Recompute the portal mask as soon as the store is visible.
                if(m!=plate.trim||plate.ceilingOnly!=ceiling||moved&&!ceiling)
                    plate.Prepare(host,id,planes,p,simple,ceiling);
            }
            if(m!=plate.trim)filter.sharedMesh=plate.trim;
            return ((int)plate.whole.GetIndexCount(0)-(int)plate.trim.GetIndexCount(0))/3;
        }
    }
    public OpeningMesh[] apertures;
    public static int CutTriangles {get;private set;}
    public static bool NoClip;
    public static int CutEvaluations {get;private set;}
    public static int CutUploads {get;private set;}
    Camera finalEye;
    bool finalGallery,finalTrim,finalCeiling;
    // Transition study only. The same detail level can be represented by a
    // whole mesh or its private cut. Do not reuse the previous view's indices
    // at the new pose. The active camera will reapply any current cut in
    // BeforeFinalCull, or leave the source intact outside the clipping region.
    public static Mesh SourceMesh(Mesh mesh)
    {
        if(!mesh||!active||active.apertures==null)return mesh;
        foreach(var part in active.apertures){
            if(part==null)continue;
            if(part.high!=null&&part.high.trim==mesh)return part.high.whole;
            if(part.low!=null&&part.low.trim==mesh)return part.low.whole;
        }
        return mesh;
    }
    void InspectCutDetail(bool compare)
    {
        if(apertures==null)return;
        for(int i=0;i<apertures.Length;i++)apertures[i]?.InspectDetail(compare);
    }
    // There is one final lens and each upload finishes copying before the
    // next plate runs. All mutable LODs share one linear staging area.
    NativeArray<int> packed;
    Camera bufferEye;
    int resident,peakIndices,captured,primed,returned,serviceFrame=-1;
    void Capture(Plate p,bool ahead)
    {
        p.Capture();
        captured++;
        if(ahead)primed++;
        resident+=p.Count;
        peakIndices=Math.Max(peakIndices,resident+(packed.IsCreated?packed.Length:0));
    }
    NativeArray<int> PackingBuffer()
    {
        if(!packed.IsCreated){
            int capacity=0;
            foreach(var a in apertures){
                if(a==null)continue;
                if(a.high!=null&&a.high.Mutable)capacity=Math.Max(capacity,(int)a.high.whole.GetIndexCount(0));
                if(a.low!=null&&a.low.Mutable)capacity=Math.Max(capacity,(int)a.low.whole.GetIndexCount(0));
            }
            packed=new NativeArray<int>(capacity,Allocator.Persistent,NativeArrayOptions.UninitializedMemory);
            peakIndices=Math.Max(peakIndices,resident+capacity);
        }
        return packed;
    }
    bool Return(Plate p)
    {
        if(p==null||p.Count==0)return false;
        resident-=p.Count;
        returned++;
        p.Return();
        return true;
    }
    void Retire(bool all)
    {
        if(apertures!=null)foreach(var a in apertures){
            if(a==null)continue;
            if(Return(a.high)&&!all)break;
            if(Return(a.low)&&!all)break;
        }
        if(resident==0&&packed.IsCreated){
            packed.Dispose();
            packed=default;
        }
    }
    void ServiceBuffers(Camera eye)
    {
        if(serviceFrame==Time.frameCount)return;
        Vector3 p=eye.transform.position;
        float x=Abs(p.x-Center);
        // Outside the store and its approaches no index copies are needed.
        // Leave room to turn back at a doorway without discarding the LODs.
        if(p.y>=-7f||p.y<=-29f||x>=20f||p.z<=-5f||p.z>=24f){
            if(resident!=0){
                serviceFrame=Time.frameCount;
                ReleaseCuts();
                Retire(false);
            }
            return;
        }
        if(!finalEye||Bypass||NoClip||eye.orthographic||p.y>=-8.5f||p.y<=-24.5f||
            x>=17f||p.z<=-1.9f||p.z>=20.5f)return;
        serviceFrame=Time.frameCount;
        ReadOptions();
        if(NoClip||fringeOnly)return;
        // One selected level per approach frame. A warp shortcuts this path
        // and prepares any missing data at the point of use instead.
        foreach(var a in apertures){
            if(a==null||a.id<=5710||!a.filter||skipExchange&&a.id==5711)continue;
            var level=a.Level(a.filter.sharedMesh);
            if(level==null||level.Count!=0||!level.Mutable)continue;
            Capture(level,true);
            break;
        }
    }
    void WatchCuts(){
        if(apertures==null||apertures.Length==0)return;
        Camera.onPreCull-=BeforeFinalCull;
        Camera.onPreCull+=BeforeFinalCull;
        CutTriangles=CutEvaluations=CutUploads=0;
        peakIndices=captured=primed=returned=0;
        serviceFrame=-1;
        exchangeDraws=exchangeUploads=exchangePeak=0;
        exchangeSavings=0;
    }
    void StopWatching(){
        Camera.onPreCull-=BeforeFinalCull;
        finalEye=bufferEye=null;
        ReleaseCuts();
        Retire(true);
        if(IslandJourney.Flag("wi-clipstats"))
            Debug.Log("[Aperture] native peak bytes="+((long)peakIndices*4)+
                " loads="+captured+" ahead="+primed+" returned="+returned+" pending="+resident);
        if(IslandJourney.Flag("wi-clipstats"))
            Debug.Log("[Aperture] evaluations="+CutEvaluations+" index uploads="+CutUploads+
                " exchange views="+exchangeDraws+" uploads="+exchangeUploads+
                " mean saved="+exchangeSavings/Math.Max(1,exchangeDraws)+" peak saved="+exchangePeak);
    }
    void BeforeFinalCull(Camera eye)
    {
        // Advance and a survey pin can set two fields of view in one frame.
        // Submit once, at the final lens. Never modify a mirror camera.
        if(!this||!eye)return;
        if(!finalEye||eye!=finalEye){
            if(!finalEye&&resident!=0&&eye==bufferEye)ServiceBuffers(eye);
            return;
        }
        bufferEye=eye;
        ServiceBuffers(eye);
        if((!finalGallery&&!finalTrim)||Bypass||NoClip||eye.orthographic){ReleaseCuts();return;}
        SelectCuts(eye,eye.transform.position);
    }
    bool cutReady,fringeOnly,frustumOnly,optionsReady,skipExchange;
    int exchangeDraws,exchangeUploads,exchangePeak;
    long exchangeSavings;
    readonly Plane[] lastPlanes=new Plane[6];
    Vector3 lastPosition;
    void ReleaseCuts()
    {
        if(!cutReady||apertures==null)return;
        for(int i=0;i<apertures.Length;i++)if(apertures[i]!=null)
            apertures[i].Select(this,false,planes,default,false,false);
        CutTriangles=0;
        cutReady=false;
    }
    bool NeedsRebuild(Vector3 p)
    {
        Vector3 d=p-lastPosition;
        if(!cutReady||Abs(d.x)>EyePad||Abs(d.y)>EyePad||Abs(d.z)>EyePad)return true;
        // Bound the change of each signed plane distance over a box enclosing
        // every tested stair, shaft and drain block. Keep the old selection
        // while that expansion is smaller than the cached frustum guard.
        for(int i=0;i<6;i++){
            Plane a=planes[i],b=lastPlanes[i];
            Vector3 n=a.normal-b.normal;
            float delta=(a.distance-b.distance)+44f*n.x-29f*n.y-3f*n.z;
            if(delta+49f*Abs(n.x)+36f*Abs(n.y)+62f*Abs(n.z)>.39f)return true;
        }
        return false;
    }
    void ReadOptions()
    {
        if(!optionsReady){
            optionsReady=true;
            NoClip=NoClip||IslandJourney.Flag("wi-noclip");
            fringeOnly=IslandJourney.Flag("wi-fringe");
            frustumOnly=IslandJourney.Flag("wi-frustumonly");
            skipExchange=IslandJourney.Flag("wi-noexchangeclip");
            Debug.Log("[Aperture] pairs="+apertures.Length+" off="+NoClip+" fringeOnly="+fringeOnly+
                " frustumOnly="+frustumOnly+" skipExchange="+skipExchange);
        }
    }
    void SelectCuts(Camera eye,Vector3 p)
    {
        if(apertures==null||apertures.Length==0)return;
        ReadOptions();
        if(NoClip||eye.orthographic){ReleaseCuts();return;}
        GeometryUtility.CalculateFrustumPlanes(eye,planes);
        bool moved=NeedsRebuild(p);
        if(moved){
            CutEvaluations++;
            for(int j=0;j<6;j++)lastPlanes[j]=planes[j];
            cutReady=true;lastPosition=p;
        }
        int saved=0;
        for(int i=0;i<apertures.Length;i++){
            var item=apertures[i];
            if(item==null||!item.renderer||skipExchange&&item.id==5711)continue;
            bool fringe=item.id<=5710;
            bool ceiling=item.id==5730&&finalCeiling;
            bool use=!item.renderer.forceRenderingOff&&
                (fringe?zones[item.section].hidden:ceiling||finalGallery&&!fringeOnly&&p.y> -21.13f);
            int before=CutUploads;
            int omitted=item.Select(this,use,lastPlanes,lastPosition,moved,frustumOnly,ceiling);
            saved+=omitted;
            if(use&&item.id==5711){
                exchangeDraws++;
                exchangeUploads+=CutUploads-before;
                exchangeSavings+=omitted;
                exchangePeak=Math.Max(exchangePeak,omitted);
            }
        }
        CutTriangles=saved;
    }
}
