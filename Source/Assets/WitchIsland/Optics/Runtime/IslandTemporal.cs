using UnityEngine;
using UnityEngine.Rendering;
using static UnityEngine.Mathf;

// A standalone-only, full-resolution temporal resolve. All samples come from
// the player's actual linear HDR colour target and opaque depth in metres.
// History never includes film, bloom or the ScreenSpaceOverlay canvas.
public sealed class IslandTemporal {
    static readonly int Feet=Shader.PropertyToID("_WI_Feet");
    static readonly int Ice=Shader.PropertyToID("_WI_Ice");
    static readonly int Night=Shader.PropertyToID("_WI_Night");
    static readonly int BathTime=Shader.PropertyToID("_WI_BathNight");
    static readonly int BathSwitch=Shader.PropertyToID("_WI_BathOverride");
    static readonly int SealMoving=Shader.PropertyToID("_SealMoving");
    static readonly int SealLocal=Shader.PropertyToID("_SealLocal");
    static readonly int SealOldView=Shader.PropertyToID("_SealOldView");
    static readonly int SealOldLocal=Shader.PropertyToID("_SealOldLocal");
    public Transform Seal {private get; set;}
    public IslandLeafMotion Leaves {private get;set;}
    Matrix4x4 priorLeaf;
    static readonly int PoolReset=Shader.PropertyToID("_PoolReset");
    static readonly int Dim=Shader.PropertyToID("_Dim");
    static readonly int Ray=Shader.PropertyToID("_Ray");
    static readonly int OldLens=Shader.PropertyToID("_OldLens");
    static readonly int ToOld=Shader.PropertyToID("_ToOld");
    static readonly int Guard=Shader.PropertyToID("_Guard");
    static readonly int Axis=Shader.PropertyToID("_Axis");
    static readonly int Shift=Shader.PropertyToID("_Shift");
    static readonly int Samples=Shader.PropertyToID("_Samples");
    static readonly int Image=Shader.PropertyToID("_Image");
    static readonly int Metres=Shader.PropertyToID("_Metres");
    static readonly int Memory=Shader.PropertyToID("_Memory");
    static readonly int Output=Shader.PropertyToID("_Output");
    static readonly Vector2[] Phase=Offsets();
    internal static Vector2 StudyPhase(int i)=>Phase[i&15];
    static Vector2[] Offsets(){
        float Sequence(int number,int radix){
            float f=1,x=0;
            while(number>0){f/=radix;x+=f*(number%radix);number/=radix;}
            return x;
        }
        var data=new Vector2[16];
        Vector2 mean=Vector2.zero;
        for(int i=0;i<data.Length;i++)mean+=data[i]=new Vector2(Sequence(1+i,2),Sequence(1+i,3));
        for(int i=0;i<data.Length;i++)data[i]-=mean/data.Length;
        return data;
    }
    ComputeShader kernel;
    int resolve,groupWidth,groupHeight;
    RenderTexture previous,next;
    Camera eye;
    bool failed,jittered,prepared,keepThin;
    int width,height,index,count;
    Vector3 oldPosition;
    Quaternion oldRotation;
    Matrix4x4 oldView,projection;
    Vector4 oldLens,oldFeet;
    float oldIce;
    RenderTexture pausedTarget;
    Matrix4x4 pausedLens;
    int pausedMask;
    Vector3 pausedLight;
    bool paused,freezePause;
    Vector2 shake;
    TapProbe study;
    public bool Enabled;
    public bool Ready=>previous&&count>0;
    public int HistoryFrames=>count;
    internal Vector2 StudyOffset=>Enabled&&Ready?shake:Vector2.zero;
    internal bool StudyTargets(int w,int h){
        bool Matches(RenderTexture rt)=>rt&&rt.IsCreated()&&rt.width==w&&rt.height==h;
        return w>=128&&h>=128 ? Matches(previous)&&Matches(next)&&previous!=next :
            !previous&&!next&&!pausedTarget;
    }
    internal void StudyDropHistory(){
        if(previous&&IslandJourney.Flag("wi-study"))previous.Release();
    }
    // Only IslandReview supplies a validated study folder. Small native
    // HDR/depth crops permit deterministic replay of the actual resolver
    // input, including its previous history and sub-pixel phase.
    internal void StudyTaps(string directory){
        if(!IslandJourney.Flag("wi-study"))return;
        string[] args=System.Environment.GetCommandLineArgs();
        int index=System.Array.IndexOf(args,"-wi-taps");
        if(index<0)return;
        if(index+1>=args.Length)throw new System.ArgumentException("Missing -wi-taps x,y,width,height");
        study=new TapProbe(directory,args[index+1]);
    }
    sealed class TapProbe {
        readonly string folder;
        readonly RectInt[] areas;
        readonly AsyncGPUReadbackRequest[] reads;
        int frame;
        public TapProbe(string directory,string regions){
            folder=directory;
            string[] batch=regions.Split('+');
            areas=new RectInt[batch.Length];
            reads=new AsyncGPUReadbackRequest[4*batch.Length];
            for(int i=0;i<batch.Length;i++){
                string[] parts=batch[i].Split(',');
                if(parts.Length!=4)throw new System.ArgumentException("Expected -wi-taps x,y,width,height[+...]");
                areas[i]=new RectInt(int.Parse(parts[0]),int.Parse(parts[1]),int.Parse(parts[2]),int.Parse(parts[3]));
            }
        }
        public void Record(RenderTexture image,RenderTexture depth,RenderTexture memory,RenderTexture output,
                           Matrix4x4 move,Matrix4x4[] seal,params Vector4[] vectors){
            int width=image.width,height=image.height;
            string file=System.IO.Path.Combine(folder,"taps-"+(frame++).ToString("D6")+".bin");
            for(int i=0;i<areas.Length;i++){
                RectInt r=areas[i];
                if(r.x<0||r.y<0||r.width<=0||r.height<=0||r.width>width-r.x||r.height>height-r.y)
                    throw new System.ArgumentOutOfRangeException("Study crop exceeds the native image");
                // The arguments use the review PNG's top-left origin.
                // Texture coordinates below retain the compute shader's Y.
                int y=height-r.y-r.height;
                AsyncGPUReadbackRequest Tap(RenderTexture t,TextureFormat format)=>
                    AsyncGPUReadback.Request(t,0,r.x,r.width,y,r.height,0,1,format);
                reads[4*i]=Tap(image,TextureFormat.RGBAHalf);
                reads[4*i+1]=Tap(depth,TextureFormat.RFloat);
                reads[4*i+2]=Tap(memory,TextureFormat.RGBAHalf);
                reads[4*i+3]=Tap(output,TextureFormat.RGBAHalf);
            }
            using var writer=new System.IO.BinaryWriter(System.IO.File.Create(file));
            // Steady frames keep WIT2. A rotating seal needs its exact
            // camera-relative poses too, or offline replay uses a static door.
            writer.Write(seal==null?0x32544957:0x33544957);
            writer.Write(width);writer.Write(height);writer.Write(areas.Length);
            for(int i=0;i<16;i++)writer.Write(move[i]);
            foreach(var vector in vectors)for(int i=0;i<4;i++)writer.Write(vector[i]);
            if(seal!=null)foreach(var m in seal)for(int i=0;i<16;i++)writer.Write(m[i]);
            for(int i=0;i<areas.Length;i++){
                RectInt r=areas[i];
                writer.Write(r.x);writer.Write(r.y);writer.Write(r.width);writer.Write(r.height);
                for(int k=0;k<4;k++){
                    var request=reads[4*i+k];
                    request.WaitForCompletion();
                    if(request.hasError)throw new System.IO.IOException("Study readback failed for "+file);
                    byte[] data=request.GetData<byte>().ToArray();
                    if(data.Length!=r.width*r.height*(k==1?4:8))
                        throw new System.IO.IOException("Unexpected study surface size in "+file);
                    writer.Write(data);
                }
            }
        }
    }
    public void Restore(){
        if(jittered&&eye){
            eye.ResetProjectionMatrix();
            eye.nonJitteredProjectionMatrix=eye.projectionMatrix;
        }
        jittered=false;
    }
    static void Free(ref RenderTexture tex){
        if(!tex)return;
        tex.Release();
        if(Application.isPlaying)Object.Destroy(tex);else Object.DestroyImmediate(tex);
        tex=null;
    }
    public void Close(){
        Restore();
        Free(ref previous);Free(ref next);
        Leaves?.Close();
        paused=false;pausedTarget=null;
        count=index=0;eye=null;prepared=false;
    }
    void Fail(string detail){
        Close();failed=true;
        Debug.LogWarning("[Witch Island] Temporal resolve unavailable, retaining native colour. "+detail);
    }
    void Allocate(ref RenderTexture tex,string label){
        tex=new RenderTexture(width,height,0,RenderTextureFormat.ARGBHalf,RenderTextureReadWrite.Linear){
            name=label,hideFlags=HideFlags.HideAndDontSave,filterMode=FilterMode.Bilinear,
            enableRandomWrite=true,wrapMode=TextureWrapMode.Clamp,autoGenerateMips=false,useMipMap=false
        };
        if(!tex.Create())throw new System.InvalidOperationException("Cannot allocate "+label);
    }
    public void Prepare(Camera camera,bool allow){
        Restore();prepared=false;
        if(!Enabled||!allow||!Application.isPlaying||failed||camera.orthographic||camera.stereoEnabled||
            camera.rect!=new Rect(0,0,1,1)||camera.pixelWidth<128||camera.pixelHeight<128||
            (camera.targetTexture?camera.targetTexture.antiAliasing>1:camera.allowMSAA&&QualitySettings.antiAliasing>1)){
            if(previous)Close();
            return;
        }
        try{
            if(!kernel){
                kernel=Resources.Load<ComputeShader>("IslandTemporal");
                if(!kernel||!SystemInfo.supportsComputeShaders||!SystemInfo.SupportsRandomWriteOnRenderTextureFormat(RenderTextureFormat.ARGBHalf)){
                    Fail("Compute or FP16 storage unsupported");return;
                }
                resolve=kernel.FindKernel("Accumulate");
                kernel.GetKernelThreadGroupSizes(resolve,out uint x,out uint y,out uint z);
                if(x==0||y==0||z!=1){Fail("Invalid temporal workgroup");return;}
                groupWidth=(int)x;groupHeight=(int)y;
                keepThin=!(IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-nothin"));
                freezePause=!(IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-live-pause"));
            }
            if(!previous||!previous.IsCreated()||!next||!next.IsCreated()||eye!=camera||width!=camera.pixelWidth||height!=camera.pixelHeight){
                Close();eye=camera;width=camera.pixelWidth;height=camera.pixelHeight;
                Allocate(ref previous,"Temporal / history");
                Allocate(ref next,"Temporal / resolved");
            }
            Transform t=eye.transform;
            projection=eye.projectionMatrix;
            if((t.position-oldPosition).sqrMagnitude>1.44f||Quaternion.Angle(oldRotation,t.rotation)>15f||Abs(projection.m11-oldLens.y)>.32f)
                count=index=0;
            shake=Phase[index++ & 15];
            Matrix4x4 shifted=projection;
            shifted.m02-=shake.x*2/width;
            shifted.m12-=shake.y*2/height;
            eye.nonJitteredProjectionMatrix=projection;
            eye.projectionMatrix=shifted;
            jittered=true;prepared=true;
        }catch(System.Exception ex){Fail(ex.Message);}
    }
    public RenderTexture Resolve(RenderTexture hdr,RenderTexture depth){
        if(!prepared)return hdr;
        prepared=false;
        if(!hdr||!depth||hdr.width!=width||hdr.height!=height||depth.width!=width||depth.height!=height){count=0;return hdr;}
        try{
            var t=eye.transform;
            Matrix4x4 view=Matrix4x4.TRS(t.position,t.rotation,Vector3.one);
            // Avoid fabricating sub-pixel motion from inverse-matrix rounding
            // when the lens is stationary, especially far from the house.
            bool still=t.position.Equals(oldPosition)&&t.rotation.Equals(oldRotation);
            Matrix4x4 move=count==0||still?Matrix4x4.identity:oldView*view;
            Vector4 lens=new Vector4(projection.m00,projection.m11,projection.m02,projection.m12);
            Vector4 feet=Shader.GetGlobalVector(Feet);
            float ice=Shader.GetGlobalFloat(Ice);
            // The first paused render always runs in full. On subsequent
            // unchanged pause frames keep the resolved scene, not the UI.
            // Any lens, state, target or size change renders afresh, as
            // does the very first frame after the menu closes.
            if(freezePause&&Time.timeScale==0f){
                var light=new Vector3(Shader.GetGlobalFloat(Night),Shader.GetGlobalFloat(BathTime),
                                      Shader.GetGlobalFloat(BathSwitch));
                if(paused&&count>0&&still&&feet.Equals(oldFeet)&&ice==oldIce&&light.Equals(pausedLight)&&
                    pausedLens.Equals(projection)&&pausedMask==eye.cullingMask&&
                    object.ReferenceEquals(eye.targetTexture,pausedTarget)){
                    index--; // Do not consume a temporal sample on a held frame.
                    return previous;
                }
                paused=true;pausedLight=light;
                pausedTarget=eye.targetTexture;pausedLens=projection;pausedMask=eye.cullingMask;
            }else if(paused){
                paused=false;pausedTarget=null;
            }
            Vector3 actor=t.InverseTransformPoint(feet);
            Vector3 up=t.InverseTransformDirection(Vector3.up);
            Vector3 motion=t.InverseTransformDirection((Vector3)(feet-oldFeet));
            bool relocate=count>0&&feet.w>.5f&&oldFeet.w>.5f&&motion.sqrMagnitude<.85f;
            // The Clockwork's audible tremor can move a stationary observer
            // by a fraction of a millimetre. Keep the actual camera motion
            // for reprojection. The shader also checks each projected speed.
            bool settled=keepThin&&t.rotation.Equals(oldRotation)&&lens.Equals(oldLens)&&
                feet.Equals(oldFeet)&&(t.position-oldPosition).sqrMagnitude<1e-6f;
            Vector4 dimensions=new Vector4(width,height,1f/width,1f/height);
            Vector4 ray=new Vector4(1f/projection.m00,1f/projection.m11,projection.m02,projection.m12);
            Vector4 previousLens=count==0?lens:oldLens;
            Vector4 guard=new Vector4(actor.x,actor.y,actor.z,feet.w);
            Vector4 axis=new Vector4(up.x,up.y,up.z,settled?1:0);
            Vector4 shift=relocate?new Vector4(motion.x,motion.y,motion.z,1):Vector4.zero;
            Vector4 samples=new Vector4(shake.x,shake.y,count,eye.farClipPlane);
            // Ice, collision, the inlet and the visitor can all change in
            // one update. Discard history only in the affected lake volume.
            Vector4 thaw=Vector4.zero;
            if(count>0&&Abs(ice-oldIce)>.5f){
                var center=t.InverseTransformPoint(new Vector3(-220f,-18.60f,10f));
                thaw=new Vector4(center.x,center.y,center.z,110f*110f);
            }
            kernel.SetVector(Dim,dimensions);
            kernel.SetVector(Ray,ray);
            kernel.SetVector(OldLens,previousLens);
            kernel.SetMatrix(ToOld,move);
            kernel.SetVector(Guard,guard);
            kernel.SetVector(Axis,axis);
            kernel.SetVector(Shift,shift);
            kernel.SetVector(Samples,samples);
            kernel.SetVector(PoolReset,thaw);
            // Only the rigid wheel leaf rotates here. Advance its previous
            // pose together with temporal history, never on held pause frames.
            Matrix4x4 leaf=Seal?Seal.localToWorldMatrix:Matrix4x4.identity;
            bool swung=count>0&&Seal&&!leaf.Equals(priorLeaf);
            kernel.SetInt(SealMoving,swung?1:0);
            Matrix4x4[] capture=null;
            if(swung){
                Matrix4x4 local=Seal.worldToLocalMatrix*view,oldInEye=oldView*priorLeaf,fromOld=oldInEye.inverse;
                kernel.SetMatrix(SealLocal,local);
                kernel.SetMatrix(SealOldView,oldInEye);
                kernel.SetMatrix(SealOldLocal,fromOld);
                if(study!=null)capture=new[]{local,oldInEye,fromOld};
            }
            kernel.SetTexture(resolve,Image,hdr);
            kernel.SetTexture(resolve,Metres,depth);
            kernel.SetTexture(resolve,Memory,previous);
            kernel.SetTexture(resolve,Output,next);
            // Each workgroup samples a padded tile before its bounds check.
            // Launch only the tiles covered by the target, including odd edges.
            var moving=Leaves?.Prepare(kernel,resolve,depth,previous,view,oldView,dimensions,lens,previousLens,samples);
            if(Leaves==null){
                kernel.SetTexture(resolve,"_HingeOwners",Texture2D.blackTexture);
                kernel.SetInt("_HingeActive",0);
            }
            try{kernel.Dispatch(resolve,(width+groupWidth-1)/groupWidth,(height+groupHeight-1)/groupHeight,1);}
            finally{if(moving)RenderTexture.ReleaseTemporary(moving);}
            // The first previous target has no contents. Never export it.
            if(study!=null&&count>0){
                try{study.Record(hdr,depth,previous,next,move,capture,dimensions,ray,previousLens,guard,axis,shift,samples,thaw);}
                catch(System.Exception failure){study=null;Debug.LogException(failure);}
            }
            priorLeaf=leaf;
            oldView=view.inverse;oldPosition=t.position;oldRotation=t.rotation;
            oldLens=lens;oldFeet=feet;oldIce=ice;
            (previous,next)=(next,previous);
            count=Min(count+1,128);
            return previous;
        }catch(System.Exception ex){Fail(ex.Message);return hdr;}
    }
}
