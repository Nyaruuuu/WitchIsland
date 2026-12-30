using System;
using UnityEngine;
using UnityEngine.Experimental.Rendering;
using UnityEngine.Rendering;
using static UnityEngine.Mathf;

// Full-resolution depth, geometry, transparent passes, post-processing and UI.
// Only the opaque colour pass of the Windows camera is allowed to vary shading.
// The two viewport events are exclusive to this standalone player.
public sealed class IslandRateLayer {
    const CameraEvent StartEvent=CameraEvent.BeforeForwardOpaque,StopEvent=CameraEvent.AfterForwardOpaque;
    static readonly int Subject=Shader.PropertyToID("_WI_Feet");
    readonly IslandRateLibrary driver=new IslandRateLibrary();
    CommandBuffer start,stop;
    RenderTexture map,history,tracedDepth;
    Camera camera;
    Material binder;
    int width,height,tw,th;
    int flush,update,reproject;
    Vector3 position;
    Quaternion rotation;
    Vector4 projection;
    float fov;
    bool initialized,bad,visible,confirmed,awaitingRecovery,skipReprojection,roundedArc;
    ComputeShader compute;
    bool flagged;
        float sensitivity=.4f,motion,guard=.106f;
    public bool Bypass;
    public bool Active=>map&&driver.Status>0;
    public string Status=>map?$"status={driver.Status} frames={driver.Frames} {tw}x{th}":bad?"off":"idle";
    public RenderTexture Tiles=>map;
    // Close also runs for resolution and AA changes. Shutdown retires the
    // final camera generation and prevents reopening during player teardown.
    // The render-thread release owns the bounded D3D11 completion fence.
    public void Shutdown(){
        flagged=true;
        initialized=true;
        Close();
    }
    void Detach(){
        if(camera){
            if(start!=null)camera.RemoveCommandBuffer(StartEvent,start);
            if(stop!=null)camera.RemoveCommandBuffer(StopEvent,stop);
        }
        if(start!=null){start.Release();start=null;}
        if(stop!=null){stop.Release();stop=null;}
    }
    internal bool StudyRetire(){
        if(!IslandJourney.Flag("wi-study")||!map||driver.Status!=3||driver.Frames<=0)return false;
        Detach();
        driver.StudyExpire();
        return true;
    }
    internal bool StudyExpired=>driver.Status==-4;
    internal bool StudyRecovered=>driver.Status==3&&driver.Frames>0;
    public void Close(){
        Detach();
        driver.Close();
        if(map){map.Release();UnityEngine.Object.Destroy(map);map=null;}
        if(history){history.Release();UnityEngine.Object.Destroy(history);history=null;}
        camera=null;tracedDepth=null;visible=false;confirmed=false;
    }
    void FallBack(string message){
        if(!bad)Debug.LogWarning("[Witch Island] Hardware shading rate disabled, using full precision. "+message);
        bad=true;Close();
    }
    RenderTexture Surface(string name,GraphicsFormat fmt){
        var desc=new RenderTextureDescriptor(tw,th,fmt,0){
            dimension=TextureDimension.Tex2D,volumeDepth=1,msaaSamples=1,
            autoGenerateMips=false,useMipMap=false,enableRandomWrite=true,sRGB=false
        };
        return new RenderTexture(desc){
            hideFlags=HideFlags.HideAndDontSave,name=name,filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp
        };
    }
    void ResetTiles(){
        tracedDepth=null;
        compute.SetTexture(flush,"_Rates",map);
        compute.SetTexture(flush,"_Memory",history);
        compute.SetVector("_Size",new Vector4(width,height,tw,th));
        compute.Dispatch(flush,(tw+7)/8,(th+7)/8,1);
    }
    bool Open(Camera view,int w,int h){
        if(!compute){
            compute=Resources.Load<ComputeShader>("IslandRates");
            if(!compute){bad=true;return false;}
            flush=compute.FindKernel("ClearRates");update=compute.FindKernel("UpdateRates");
            reproject=compute.FindKernel("ReprojectRates");
        }
        Close();
        width=w;height=h;tw=(w+15)/16;th=(h+15)/16;
        map=Surface("Tile shading",GraphicsFormat.R8_UInt);
        history=Surface("Stroke history",GraphicsFormat.R32_UInt);
        if(!map.Create()||!history.Create()||!driver.Setup(map,width,height)){
            FallBack(driver.StatusText);return false;
        }
        ResetTiles();
        camera=view;
        start=new CommandBuffer{name="Witch Island | begin native tile shading"};
        stop=new CommandBuffer{name="Witch Island | restore full shading"};
        // The preceding miniature silhouette pass draws into its own 512x512 surface.
        start.SetRenderTarget(BuiltinRenderTextureType.CameraTarget);
        start.SetViewport(new Rect(0,0,w,h));
        start.DrawProcedural(Matrix4x4.identity,binder,1,MeshTopology.Triangles,3,1);
        driver.Begin(start);driver.End(stop);
        camera.AddCommandBuffer(StartEvent,start);
        camera.AddCommandBuffer(StopEvent,stop);
        position=view.transform.position;rotation=view.transform.rotation;fov=view.fieldOfView;
        return true;
    }
    // The depth target remains valid until BeforeForwardAlpha overwrites it.
    // Reuse that previous-frame depth to place the small rate grid on the
    // current lens. Keep the original grid in the history UAV for Trace.
    void Reproject(Transform lens,Vector4 next){
        Matrix4x4 toOld=Matrix4x4.TRS(position,rotation,Vector3.one).inverse*
            Matrix4x4.TRS(lens.position,lens.rotation,Vector3.one);
        compute.SetMatrix("_RateView",toOld);
        compute.SetVector("_RateLens",next);
        compute.SetVector("_RateOldLens",projection);
        compute.SetVector("_Size",new Vector4(width,height,tw,th));
        compute.SetTexture(reproject,"_Rates",map);
        compute.SetTexture(reproject,"_Memory",history);
        compute.SetTexture(reproject,"_Metres",tracedDepth);
        compute.Dispatch(reproject,(tw+7)/8,(th+7)/8,1);
    }
    float LensArc(Quaternion current){
        if(rotation.Equals(current))return 0f;
        float arc=Quaternion.Angle(rotation,current);
        if(arc>0f||roundedArc)return arc;
        // Unity rounds a small but visible turn to zero (up to 7 px at
        // the edge at 1440p). Use the shorter quaternion chord in that
        // interval. For rotations below .2 degrees its angle error is
        // less than 3e-8 degrees. Equivalent q and -q give zero motion.
        float sign=Quaternion.Dot(rotation,current)<0f?-1f:1f;
        float x=current.x-sign*rotation.x,y=current.y-sign*rotation.y;
        float z=current.z-sign*rotation.z,w=current.w-sign*rotation.w;
        return 2f*Rad2Deg*Sqrt(x*x+y*y+z*z+w*w);
    }
    public void Before(Camera view,int w,int h,bool allow,Material paint,RenderTexture linear,int samples){
        binder=paint;
        if(!initialized){
            initialized=true;
            flagged=Application.isEditor||!Application.isPlaying||!driver.Available||
                IslandJourney.Flag("wi-novrs")||!SystemInfo.supportsComputeShaders||
                !SystemInfo.IsFormatSupported(GraphicsFormat.R8_UInt,GraphicsFormatUsage.LoadStore)||
                !SystemInfo.IsFormatSupported(GraphicsFormat.R32_UInt,GraphicsFormatUsage.LoadStore);
            if(!flagged){
                skipReprojection=IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-noratewarp");
                roundedArc=IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-rounded-arc");
                var cmd=Environment.GetCommandLineArgs();int at=Array.IndexOf(cmd,"-wi-vrs-weight");
                if(at>=0&&at<cmd.Length-1&&float.TryParse(cmd[at+1],System.Globalization.NumberStyles.Float,System.Globalization.CultureInfo.InvariantCulture,out var k))
                    sensitivity=Clamp(k,.4f,1.18f);
                at=Array.IndexOf(cmd,"-wi-depth-guard");
                if(IslandJourney.Flag("wi-study")&&at>=0&&at<cmd.Length-1&&float.TryParse(cmd[at+1],System.Globalization.NumberStyles.Float,System.Globalization.CultureInfo.InvariantCulture,out var g))
                    guard=Clamp(g,0f,2f);
            }
        }
        if(flagged||bad)return;
        if(!allow||view.orthographic||view.stereoEnabled||w<128||h<128||view.rect!=new Rect(0,0,1,1)){
            if(map)Close();
            return;
        }
        try{
            int status=map?driver.Status:0;
            if(status<0){
                // A Unity device reset retires the native ticket even if
                // the managed texture still reports its old dimensions.
                // Only an expired ticket may be replaced. Require an actual
                // completed opaque pass before allowing another recovery.
                if(status!=-4||awaitingRecovery){
                    FallBack(driver.StatusText+" "+driver.LastError+" "+driver.TargetWidth+"x"+driver.TargetHeight+" aa="+driver.Samples);
                    return;
                }
                awaitingRecovery=true;
                Close();
            }
            if(!map||view!=camera||width!=w||height!=h||!map.IsCreated()||!history.IsCreated()){
                if(!Open(view,w,h))return;
            }else if(!confirmed&&driver.Frames>0){
                awaitingRecovery=false;
                Debug.Log("[Witch Island] Native tile shading "+Status);confirmed=true;
            }
            var lens=view.transform;
            float travel=(lens.position-position).sqrMagnitude,arc=LensArc(lens.rotation);
            var p=view.projectionMatrix;
            float sign=SystemInfo.graphicsUVStartsAtTop&&!view.targetTexture&&samples>1?-1f:1f;
            var next=new Vector4(p.m00,p.m11*sign,p.m02,p.m12*sign);
            motion=Clamp01(arc*.58f+travel*27f);
            if(Bypass||visible||Abs(fov-view.fieldOfView)>1f||travel>.13f||arc>4.6f||
                (!object.ReferenceEquals(tracedDepth,null) &&
                    (!tracedDepth||linear!=tracedDepth||!tracedDepth.IsCreated()||projection.y*next.y<0f)))
                ResetTiles();
            else if(!skipReprojection&&tracedDepth&&
                (travel>1e-8f||arc>0f||Abs(projection.x-next.x)>.0001f||Abs(projection.y-next.y)>.0001f))
                Reproject(lens,next);
            projection=next;
            fov=view.fieldOfView;rotation=lens.rotation;position=lens.position;
            visible=true;
        }catch(Exception e){FallBack(e.Message);}
    }
    public void Trace(RenderTexture hdr,RenderTexture linear){
        if(!map||!camera||!visible||bad)return;
        visible=false;
        if(hdr.width!=width||hdr.height!=height||!linear){ResetTiles();return;}
        try{
            var eye=camera.transform;
            Vector4 feet=Shader.GetGlobalVector(Subject);
            var p=eye.InverseTransformPoint(new Vector3(feet.x,feet.y,feet.z));
            Vector3 up=eye.InverseTransformDirection(Vector3.up);
            compute.SetVector("_Actor",new Vector4(p.x,p.y,p.z,feet.w));
            compute.SetVector("_Up",new Vector4(up.x,up.y,up.z,0));
            compute.SetVector("_Projection",new Vector4(1f/projection.x,1f/projection.y,sensitivity,0f));
            compute.SetVector("_RateLens",projection);
            compute.SetVector("_Size",new Vector4(width,height,tw,th));
            compute.SetVector("_Motion",new Vector4(motion,Bypass?1:0,guard,1));
            compute.SetTexture(update,"_Rates",map);compute.SetTexture(update,"_Memory",history);
            compute.SetTexture(update,"_Image",hdr);compute.SetTexture(update,"_Metres",linear);
            compute.Dispatch(update,tw,th,1);
            tracedDepth=linear;
        }catch(Exception e){FallBack(e.Message);}
    }
}
