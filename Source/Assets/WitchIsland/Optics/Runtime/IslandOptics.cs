using UnityEngine;
using UnityEngine.Rendering;
using static UnityEngine.Mathf;

// Built-in Forward, scene-linear. Neither a second geometry pass nor a
// ShadowCaster texture is required for the depth of the actual painted scene.
[ExecuteAlways, DisallowMultipleComponent, RequireComponent(typeof(Camera))]
public sealed class IslandOptics : MonoBehaviour
{
    [HideInInspector] public Shader shader;
    [HideInInspector] public Texture2D canopy, masonry;
    [Range(0,5), Tooltip("0 composite · 1 depth · 2 depth edges · 3 contacts · 4 colour transfer · 5 glow")]
    public int debugMode;
    [Range(0,3), Tooltip("0 automatic · 1 single-sample only · 2 D3D11 depth · 3 colour only")]
    public int depthMode;
    public bool flipDepth;
    public bool contact = true, glow = true, atmosphere = true, deband = true;
    public RenderTexture OpaqueDepth => depth;
    public int NativeDepthStatus => native.Status;
    public int SampleCount { get; private set; }
    public int TargetSamples { get; private set; }
    public RenderTextureFormat LastSourceFormat { get; private set; }
    public float InteriorGlow { get; private set; }
    public int Composites { get; private set; }

    const CameraEvent CaptureEvent = CameraEvent.BeforeForwardAlpha;
    static readonly int External = Shader.PropertyToID("_WI_ExternalTonemap");
    static readonly int CameraDepth = Shader.PropertyToID("_WI_CameraDepth");
    static readonly int LinearDepth = Shader.PropertyToID("_WI_LinearDepth");
    static readonly int ArtDepth = Shader.PropertyToID("_WI_ArtDepth");
    static readonly int ArtDepthMode = Shader.PropertyToID("_WI_ArtDepthMode");
    static readonly int PoolRelay = Shader.PropertyToID("_WI_PoolRelay");
    static readonly int PoolMirror = Shader.PropertyToID("_WI_PoolMirror");
    static readonly int PoolMetres = Shader.PropertyToID("_WI_PoolMetres");
    static readonly int PoolSize = Shader.PropertyToID("_WI_PoolSize");
    static readonly int PoolPlane = Shader.PropertyToID("_WI_PoolPlane");
    static readonly int PoolTest = Shader.PropertyToID("_WI_PoolTest");
    static readonly int PoolStencil = Shader.PropertyToID("_WI_PoolStencil");
    static readonly int PoolWriteMask = Shader.PropertyToID("_WI_PoolWriteMask");
    static readonly int CameraZ = Shader.PropertyToID("_WI_CameraZ");
    static readonly int Resolution = Shader.PropertyToID("_WI_OpticalSize");
    static readonly int DebugId = Shader.PropertyToID("_WI_OpticalDebug");
    static readonly int FlipId = Shader.PropertyToID("_WI_OpticalFlip");
    Camera eye;
    Material paint,mirrorPaint;
    Renderer lake;
    Material lakeSource,lakePaint;
    bool relay,legacyPool,noPoolSky,unboundedAir;
    int lakeVariant=-1;
    RenderTexture depth;
    CommandBuffer capture;
    bool host, activeCapture, moved, nativeCapture;
    readonly IslandDepthCapture native = new IslandDepthCapture();
    public readonly IslandRateLayer Rates=new IslandRateLayer();
    public readonly IslandTemporal Temporal=new IslandTemporal();
    public bool adaptive=true;
    float clipNear, clipFar;
    float prior;
    Vector3 previous;

    static void Release(Object value)
    {
        if (!value) return;
        if (Application.isPlaying) Destroy(value);
        else DestroyImmediate(value);
    }

    void OnEnable()
    {
        eye = GetComponent<Camera>();
        moved = true;
        bool study=Application.isPlaying && IslandJourney.Flag("wi-study");
        legacyPool=study && IslandJourney.Flag("wi-legacy-pool");
        noPoolSky=study && IslandJourney.Flag("wi-no-pool-sky");
        unboundedAir=study && IslandJourney.Flag("wi-unbounded-air");
        // Auxiliary reflections may render during the first simulation
        // update, before the camera's first OnPreCull.
        if (Application.isPlaying && Ensure()) EnableFilm();
    }

    void EnableFilm()
    {
        if (!host) { prior = Shader.GetGlobalFloat(External); host = true; }
        Shader.SetGlobalFloat(External,1f);
    }
    void RestoreFilm()
    {
        if (!host) return;
        Shader.SetGlobalFloat(External,prior);
        host = false;
    }

    void StopCapture()
    {
        ClearArtDepth();
        if (capture!=null)
        {
            if (eye) eye.RemoveCommandBuffer(CaptureEvent,capture);
            capture.Release();
            capture=null;
        }
        native.Close();
        if (depth)
        {
            if (paint) paint.SetTexture(LinearDepth,null);
            if (!nativeCapture) Shader.SetGlobalTexture(CameraDepth,null);
            depth.Release();
            Release(depth);
            depth=null;
        }
        activeCapture=false;
        relay=false;
    }

    void OnApplicationQuit()
    {
        if(!Application.isEditor) Rates.Shutdown();
    }

    void OnDisable()
    {
        Temporal.Close();
        Rates.Close();
        StopCapture();
        RestoreFilm();
        Release(paint);
        Release(mirrorPaint);
        Release(lakePaint);
        lake=null;
        lakePaint=lakeSource=null;
        paint=null;
        mirrorPaint=null;
    }

    bool Ensure()
    {
        if (!eye) eye=GetComponent<Camera>();
        if (!shader || !shader.isSupported) return false;
        if (paint && paint.shader==shader) return true;
        StopCapture();
        Release(paint);
        Release(mirrorPaint);
        mirrorPaint=null;
        paint=new Material(shader) { name="Island optical transfer", hideFlags=HideFlags.HideAndDontSave };
        paint.SetFloat("_WI_NoPoolSky",noPoolSky ? 1f : 0f);
        return true;
    }

    void OnPreCull()
    {
        if (Ensure()){
            EnableFilm();
            Temporal.Prepare(eye,debugMode==0&&depthMode!=3);
        }else RestoreFilm();
    }
    void ClearArtDepth()
    {
        if (!activeCapture) return;
        if (relay) Shader.SetGlobalFloat(PoolRelay,0f);
        Shader.SetGlobalFloat(ArtDepthMode,0f);
        Shader.SetGlobalTexture(ArtDepth,null);
    }
    void OnPostRender()
    {
        ClearArtDepth();
        Temporal.Restore();
    }

    void OnPreRender()
    {
        if (!Ensure()) return;
        EnableFilm();
        int width=Max(1,eye.pixelWidth), height=Max(1,eye.pixelHeight);
        TargetSamples=eye.allowMSAA ? Max(1,QualitySettings.antiAliasing) : 1;
        if (eye.targetTexture) TargetSamples=Max(1,eye.targetTexture.antiAliasing);
        // In Unity 6 BIRP, a resolved MSAA camera can expose the colour
        // channel when a command buffer asks for the depth sub-element.
        // Never bind that view as either Texture2D or Texture2DMS.
        bool useNative=TargetSamples>1 || depthMode==2;
        bool inspect=debugMode==1 || debugMode==2;
        // A minimised surface can shrink to one pixel in either direction.
        // The depth pass needs at least 2x2, as do both lake footprints.
        // Drop all bindings to the previous size, retaining film and glow.
        bool need=width>=2 && height>=2 && depthMode!=3 &&
            (Temporal.Enabled || contact || atmosphere || debugMode>=1 && debugMode<=4);
        if (useNative && (depthMode==1 || !native.Available)) need=false;
        float near=eye.nearClipPlane, far=eye.farClipPlane;
        bool reverse=SystemInfo.usesReversedZBuffer;
        float scale=1f/near-1f/far;
        Vector4 z=new Vector4(reverse ? scale : -scale,reverse ? 1f/far : 1f/near,near,far);
        var previousPaint=lakePaint;
        bool drawLake=need && !useNative && debugMode==0 && !flipDepth && PrepareLake();
        if (!need) StopCapture();
        else if (!activeCapture || !depth || !depth.IsCreated() || depth.width!=width || depth.height!=height ||
                 useNative!=nativeCapture || TargetSamples!=SampleCount || lastInspect!=inspect || lastFlip!=flipDepth ||
                 (useNative && (clipNear!=near || clipFar!=far)))
            Capture(width,height,TargetSamples,useNative,z,drawLake);
        else if (useNative) native.Poll();
        else if (drawLake!=relay || previousPaint!=lakePaint)
        {
            // Entering or leaving the lake changes only the draw list.
            // Keep the depth texture and its previous-frame history alive.
            capture.Clear();
            relay=drawLake;
            RecordCapture(width,height);
        }

        paint.SetVector(CameraZ,z);
        paint.SetVector(Resolution,new Vector4(width,height,1f/width,1f/height));
        paint.SetFloat(FlipId, flipDepth ? 1f : 0f);
        paint.SetFloat(DebugId,debugMode);
        if (activeCapture) paint.SetTexture(LinearDepth,depth);
        Configure();
        Rates.Before(eye,width,height,adaptive&&activeCapture&&debugMode==0,paint,depth,TargetSamples);
        if (relay) Shader.SetGlobalFloat(PoolRelay,1f);
    }

    void Capture(int width, int height, int samples, bool useNative, Vector4 z, bool drawLake)
    {
        StopCapture();
        SampleCount=samples;
        lastInspect=debugMode==1 || debugMode==2;
        lastFlip=flipDepth;
        nativeCapture=useNative;
        clipNear=z.z;
        clipFar=z.w;
        var format=SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.RFloat) ?
            RenderTextureFormat.RFloat : RenderTextureFormat.RHalf;
        depth=new RenderTexture(width,height,0,format,RenderTextureReadWrite.Linear) {
            filterMode=FilterMode.Point, wrapMode=TextureWrapMode.Clamp, name="Island opaque depth (m)",
            hideFlags=HideFlags.HideAndDontSave, antiAliasing=1, enableRandomWrite=useNative, useMipMap=false, autoGenerateMips=false
        };
        if (!depth.Create()) { StopCapture(); return; }
        if (useNative && !native.Open(depth,z)) { StopCapture(); return; }
        capture=new CommandBuffer { name="Island | actual opaque camera depth" };
        relay=drawLake;
        RecordCapture(width,height);
        eye.AddCommandBuffer(CaptureEvent,capture);
        activeCapture=true;
    }

    void RecordCapture(int width, int height)
    {
        var target=new RenderTargetIdentifier(BuiltinRenderTextureType.CameraTarget);
        capture.SetRenderTarget(depth,RenderBufferLoadAction.DontCare,RenderBufferStoreAction.Store);
        if (nativeCapture)
        {
            // Bind the private R32 output once before the event to remove any
            // stale SRV from the previous image effect. Zero means unavailable.
            capture.ClearRenderTarget(false,true,Color.clear);
            capture.SetRenderTarget(target);
            capture.DrawProcedural(Matrix4x4.identity,paint,1,MeshTopology.Triangles,3,1);
            native.Record(capture);
        }
        else
        {
            capture.SetGlobalTexture(CameraDepth,target,RenderTextureSubElement.Depth);
            capture.DrawProcedural(Matrix4x4.identity,paint,0,MeshTopology.Triangles,3,1);
            capture.SetRenderTarget(target);
        }
        OpaqueTransfer(capture,width,height,target);
        // House volume shaders run after this event. Reuse the actual
        // linear eye depth, including cut-outs and moving surfaces. They
        // cannot rely on the separate ShadowCaster camera-depth pass.
        capture.SetGlobalTexture(ArtDepth,new RenderTargetIdentifier(depth));
        capture.SetGlobalFloat(ArtDepthMode,flipDepth ? 2f : 1f);
    }

    void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        try
        {
            if (!paint) { Graphics.Blit(source,destination); return; }
            LastSourceFormat=source.format;
            ++Composites;
            Rates.Trace(source,depth);
            source=Temporal.Resolve(source,depth);
            Composite(source,destination);
        }
        finally
        {
            if (!Application.isPlaying) RestoreFilm();
        }
    }
    [HideInInspector] public ComputeShader halo;
    static readonly int Bright = Shader.PropertyToID("_WI_Bright");
    static readonly int Blur = Shader.PropertyToID("_WI_Blur");
    static readonly int BlurSize = Shader.PropertyToID("_WI_BlurSize");
    static readonly int Highlight = Shader.PropertyToID("_WI_Highlight");
    static readonly int[] Levels = {
        Shader.PropertyToID("_WI_Halo0"),Shader.PropertyToID("_WI_Halo1"),Shader.PropertyToID("_WI_Halo2"),
        Shader.PropertyToID("_WI_Halo3"),Shader.PropertyToID("_WI_Halo4"),Shader.PropertyToID("_WI_Halo5")
    };
    static readonly int Opaque = Shader.PropertyToID("_WI_OpaqueColor");
    static readonly int Half = Shader.PropertyToID("_WI_HalfReturn");
    static readonly int LevelsA = Shader.PropertyToID("_WI_LevelsA");
    static readonly int LevelsB = Shader.PropertyToID("_WI_LevelsB");
    static readonly int MirrorDisplay = Shader.PropertyToID("_WI_MirrorDisplay");
    static readonly int Twilight = Shader.PropertyToID("_WI_Night");
    static readonly int ContactRay = Shader.PropertyToID("_WI_ContactVector");
    static readonly int Projection = Shader.PropertyToID("_WI_Projection");
    static readonly int AisleRows=Shader.PropertyToID("_WI_AisleRows");
    static readonly int Aisle=Shader.PropertyToID("_WI_AisleDay");
    static readonly int Lighting = Shader.PropertyToID("_WI_LightTransfer");
    static readonly int Origin = Shader.PropertyToID("_WI_OpticalEye");
    static readonly int Right = Shader.PropertyToID("_WI_OpticalRight");
    static readonly int Up = Shader.PropertyToID("_WI_OpticalUp");
    static readonly int Back = Shader.PropertyToID("_WI_OpticalBack");
    readonly RenderTexture[] bloom = new RenderTexture[6];
    internal bool StudyIdle()
    {
        foreach (var level in bloom) if (!object.ReferenceEquals(level,null)) return false;
        // LinearDepth is a runtime HLSL resource. GetTexture cannot read
        // a cleared binding absent from ShaderLab Properties. Inspect the
        // actual producer and the bindings left for other cameras instead.
        if (activeCapture) {
            if (!paint || !depth || !depth.IsCreated() || capture==null) return false;
        } else if (!object.ReferenceEquals(depth,null) || capture!=null || relay) return false;
        return !Shader.GetGlobalTexture(ArtDepth) &&
            Shader.GetGlobalFloat(ArtDepthMode)==0f && Shader.GetGlobalFloat(PoolRelay)==0f;
    }
    int kernel = -1, glowWidth, glowHeight;
    float openSky;
    int lastFrame=-1;
    bool lastInspect,lastFlip;
    Vector4 sun;
    bool ColourOnly => depthMode==3 || !activeCapture;
    static Vector3 World(Vector3 v) => new Vector3(v.x,v.y,-v.z);

    static float LakeCoverage(Vector3 eye)
    {
        // Match Nature/Shaders/Instances.cginc and House/Island/heath.gd.
        // A single camera weight also spares the distant house and island
        // from testing every pixel against the plane of an invisible lake.
        float range=Vector3.Distance(eye,new Vector3(-220f,-18.60f,10f));
        return (1f-SmoothStep(0f,1f,InverseLerp(96f,151f,range)))*
            SmoothStep(0f,1f,InverseLerp(-18.58f,-18.43f,eye.y));
    }

    // The original lake pass draws through its stencil and records the
    // water depth. In this path it leaves the reflection colour untouched.
    // Shade the same sheet once, after the existing opaque copy, against
    // that exact depth. The default pass still works without the host.
    bool PrepareLake()
    {
        if (legacyPool || !Application.isPlaying) return false;
        Vector3 p=eye.transform.position;
        if (p.y<=-18.58f || (p-new Vector3(-220f,-18.60f,10f)).sqrMagnitude>=151f*151f)
            return false;
        if (eye.orthographic || eye.stereoEnabled || eye.rect!=new Rect(0,0,1,1) ||
            SystemInfo.graphicsDeviceType!=GraphicsDeviceType.Direct3D11) return false;
        var surface=IslandPlants.LakePlane;
        if (!surface || !surface.enabled || surface.forceRenderingOff ||
            !surface.gameObject.activeInHierarchy || (eye.cullingMask&(1<<surface.gameObject.layer))==0)
            return false;
        Material source=surface.sharedMaterial;
        if (!source || !source.shader.isSupported || !source.HasProperty(PoolWriteMask)) return false;
        if (!lakePaint || lake!=surface || source!=lakeSource)
        {
            Release(lakePaint);
            lake=surface;
            lakeSource=source;
            lakePaint=new Material(source) { name="Lake | reflected pigment", hideFlags=HideFlags.HideAndDontSave };
            lakePaint.SetFloat(PoolTest,(int)CompareFunction.Equal);
            lakePaint.SetFloat(PoolStencil,(int)CompareFunction.Always);
            lakePaint.SetFloat(PoolWriteMask,0f);
            lakeVariant=-1;
        }
        int variant=source.IsKeywordEnabled("WI_LAKE_LIQUID") ? 0 : source.IsKeywordEnabled("WI_LAKE_SOLID") ? 2 : 1;
        if (variant!=lakeVariant)
        {
            lakeVariant=variant;
            if (variant==0) lakePaint.EnableKeyword("WI_LAKE_LIQUID");
            else lakePaint.DisableKeyword("WI_LAKE_LIQUID");
            if (variant==2) lakePaint.EnableKeyword("WI_LAKE_SOLID");
            else lakePaint.DisableKeyword("WI_LAKE_SOLID");
        }
        return true;
    }

    static float HaloReturn(string region)
    {
        return region switch
        {
            "H"=>.81f, "D"=>.88f, "A"=>.35f, "G"=>.29f, "M"=>.38f, "W"=>.32f,
            "L"=>.7f, "P"=>.84f, "E"=>.97f, "S"=>.69f, "R"=>.77f, "K"=>.61f,
            "U"=>.58f, "B"=>.68f, "Y"=>.53f, _=>0f
        };
    }

    // Captured world-space directions, including each local room's rotation.
    static Vector4 Incident(string region, Vector3 eye, float night)
    {
        if (region=="U")
        {
            string place = IslandSpace.Place(eye);
            if (place=="studio" || place=="salon") region="G";
            else if (place=="library") region="library";
        }
        Vector4 d=region switch {
            "X" => new Vector4(-.463312f,.78269f,.415618f,Lerp(2.095f,.298f,night)),
            "G" => new Vector4(-.350506f,.91193f,-.213378f,Lerp(1.841f,.229f,night)),
            "M" => new Vector4(-.453759f,.783944f,.423715f,Lerp(1.063f,.186f,night)),
            "A" => new Vector4(-.844006f,.406737f,.349599f,2.017f),
            "library" => new Vector4(.247113f,.599776f,-.761055f,Lerp(.392f,.101f,night)),
            _ => Vector4.zero
        };
        d.w=.158f*Clamp01(d.w*.635f);
        return d;
    }

    static float LightReach(Vector3 p,float x,float y,float z,float rx,float ry,float rz)
    {
        float outside=Max(Abs(p.x-x)-rx,Max(Abs(p.y-y)-ry,Abs(p.z-z)-rz));
        return 1f-SmoothStep(0,1,outside*(1f/7f));
    }

    void Configure()
    {
        Transform axis=eye.transform;
        Vector3 position=axis.position;
        bool snap=moved || (position-previous).sqrMagnitude>49f;
        previous=position;
        moved=false;
        // Multiple renders of the same lens in an update must see the
        // same lighting. This also keeps paired diagnostic renders honest.
        int frame=Time.frameCount;
        float dt=Application.isPlaying ? (frame==lastFrame ? 0f : Max(0f,Time.deltaTime)) : 1f;
        lastFrame=frame;
        string region=IslandSpace.Region(position);
        float night=Clamp01(Shader.GetGlobalFloat(Twilight));
        float target=HaloReturn(region);
        InteriorGlow=snap ? target : MoveTowards(InteriorGlow,target,dt*4.1f);
        float outdoors=region=="X" ? 1f : 0f;
        openSky=snap ? outdoors : MoveTowards(openSky,outdoors,2.45f*dt);
        Vector4 next=Incident(region,position,night);
        if (next.w==0) { next.x=sun.x; next.y=sun.y; next.z=sun.z; }
        sun=Vector4.Lerp(sun,next,snap ? 1f : dt*8f);
        if (ColourOnly) return;
        Vector3 right=World(axis.right),up=World(axis.up),back=World(-axis.forward);
        Vector4 origin=World(position);
        // Outside the canopy band the shader can reject rays which also
        // finish on this side. Rays entering the band still march in full.
        origin.w=!unboundedAir&&(position.y>28.002f||position.y< -33.002f)?1f:0f;
        paint.SetVector(Origin,origin);
        // Only camera work rejection. The actual limits follow the
        // windows, walls and visible ray, not the room identifier.
        Vector4 rows=Vector4.zero;
        if(atmosphere && night<1f && region!="X" && region!="G" && origin.w==0f)
        {
            rows.x=LightReach(origin,18.92f,2.34f,4.948f,13.6f,4f,4.1f);
            rows.y=LightReach(origin,4.16f,8.51f,5.622f,22.98f,3.42f,10.14f);
            rows.z=LightReach(origin,-26.66f,8.51f,20.9f,16.67f,3.42f,11.96f);
        }
        paint.SetFloat(Aisle,rows.x+rows.y+rows.z>0f ? (1f-night) : 0f);
        paint.SetVector(AisleRows,rows);
        paint.SetVector(Right,right);
        paint.SetVector(Up,up);
        paint.SetVector(Back,back);
        paint.SetVector(ContactRay,new Vector4(Vector3.Dot(right,sun),Vector3.Dot(up,sun),Vector3.Dot(back,sun),sun.w));
        paint.SetVector(Lighting,new Vector4(atmosphere && canopy && masonry ? openSky : 0f,night,
            contact ? Lerp(1.321f,1.257f,openSky) : 0f,relay ? 0f : LakeCoverage(position)));
        Matrix4x4 view=eye.projectionMatrix;
        float sign=(SystemInfo.graphicsUVStartsAtTop && !eye.targetTexture && TargetSamples>1) ? -1f : 1f;
        paint.SetVector(Projection,new Vector4(1f/view.m00,sign/view.m11,view.m02/view.m00,view.m12/view.m11));
        if (relay)
        {
            int w=depth.width,h=depth.height;
            float x=right.y/view.m00,y=up.y/view.m11;
            lakePaint.SetVector(PoolSize,new Vector4(w,h,1f/w,1f/h));
            lakePaint.SetVector(PoolPlane,new Vector4(2f*x/w,2f*y/h,
                (view.m02-1f)*x+(view.m12-1f)*y-back.y,position.y+18.60f));
        }
        paint.SetTexture("_WI_Crown",canopy);
        paint.SetTexture("_WI_Castle",masonry);
    }

    void OpaqueTransfer(CommandBuffer cmd, int width, int height, RenderTargetIdentifier target)
    {
        if (debugMode==1 || debugMode==2) return;
        // The last transparent pass and the UI are deliberately excluded. The
        // tinted return only sees the same opaque surfaces as the depth trace.
        cmd.GetTemporaryRT(Opaque,width,height,0,FilterMode.Point,RenderTextureFormat.DefaultHDR,RenderTextureReadWrite.Linear);
        cmd.GetTemporaryRT(Half,(width+1)/2,(height+1)/2,0,FilterMode.Point,RenderTextureFormat.ARGBHalf,RenderTextureReadWrite.Linear);
        cmd.Blit(target,Opaque);
        if (relay)
        {
            // Read only the camera colour. Its separate depth/stencil
            // attachment rejects the shore, the visitor and floating pads.
            cmd.SetRenderTarget(new RenderTargetIdentifier(Opaque),target);
            cmd.SetGlobalTexture(PoolMirror,target,RenderTextureSubElement.Color);
            cmd.SetGlobalTexture(PoolMetres,new RenderTargetIdentifier(depth));
            cmd.SetGlobalFloat(PoolRelay,2f);
            cmd.DrawRenderer(lake,lakePaint,0,0);
            cmd.SetGlobalFloat(PoolRelay,0f);
            cmd.SetGlobalTexture(PoolMirror,new RenderTargetIdentifier(Texture2D.blackTexture));
            cmd.SetGlobalTexture(PoolMetres,new RenderTargetIdentifier(Texture2D.blackTexture));
        }
        cmd.Blit(Opaque,Half,paint,4);
        cmd.Blit(Opaque,target,paint,5);
        cmd.ReleaseTemporaryRT(Half);
        cmd.ReleaseTemporaryRT(Opaque);
        cmd.SetRenderTarget(target);
    }

    void Glow(RenderTexture source, Material film, float t)
    {
        var a=new Vector4(.67f,1f,Lerp(.83f,.969f,t),Lerp(.54f,.759f,t));
        var b=new Vector4(Lerp(.304f,.482f,t),Lerp(.093f,.229f,t),0f,deband ? 1f : 0f);
        bool show=glow && halo && SystemInfo.supportsComputeShaders &&
            SystemInfo.SupportsRandomWriteOnRenderTextureFormat(RenderTextureFormat.ARGBHalf);
        if (show)
        {
            if (kernel<0)
            {
                bool compact=IslandJourney.Flag("wi-study") && IslandJourney.Flag("wi-oldglow");
                kernel=halo.FindKernel(compact ? "ConvolveSmall" : "Convolve");
                halo.GetKernelThreadGroupSizes(kernel,out uint gx,out uint gy,out _);
                glowWidth=(int)gx;
                glowHeight=(int)gy;
            }
            b.z=Lerp(.331f,.565f,t)/(a.x+a.y+a.z+a.w+b.x+b.y);
            int w=source.width,h=source.height;
            for (int j=0;j<bloom.Length;j++)
            {
                w=Max(1,w/2); h=Max(1,h/2);
                var desc=new RenderTextureDescriptor(w,h,RenderTextureFormat.ARGBHalf,0) {
                    enableRandomWrite=true, useMipMap=false, autoGenerateMips=false, msaaSamples=1, sRGB=false
                };
                bloom[j]=RenderTexture.GetTemporary(desc);
                bloom[j].filterMode=FilterMode.Bilinear;
                bloom[j].wrapMode=TextureWrapMode.Clamp;
                halo.SetVector(BlurSize,new Vector4(w,h,1f/w,1f/h));
                halo.SetVector(Highlight,new Vector4(Lerp(.83f,.905f,t),Lerp(1.21f,.973f,t),j==0 ? 1f : 0f,0f));
                halo.SetTexture(kernel,Bright,j==0 ? source : bloom[j-1]);
                halo.SetTexture(kernel,Blur,bloom[j]);
                halo.Dispatch(kernel,(w+glowWidth-1)/glowWidth,(h+glowHeight-1)/glowHeight,1);
                film.SetTexture(Levels[j],bloom[j]);
            }
        }
        film.SetVector(LevelsA,a);
        film.SetVector(LevelsB,b);
    }

    void ReleaseGlow(Material film)
    {
        for (int i=0;i<bloom.Length;i++)
        {
            if (!bloom[i]) continue;
            film.SetTexture(Levels[i],null);
            RenderTexture.ReleaseTemporary(bloom[i]);
            bloom[i]=null;
        }
    }

    // The two interior mirror pigments were painted against a separate
    // SubViewport's display values. Produce those values before they are
    // mixed into the glass. The player's HDR image is never routed here.
    internal bool FinishMirror(RenderTexture reflection,RenderTexture display)
    {
        if (!isActiveAndEnabled || !host || !paint || !reflection || !display) return false;
        if (!mirrorPaint)
        {
            mirrorPaint=new Material(shader) { name="Island mirror film",hideFlags=HideFlags.HideAndDontSave };
            mirrorPaint.SetFloat(MirrorDisplay,1f);
        }
        var oldTarget=RenderTexture.active;
        bool oldWrite=GL.sRGBWrite;
        try
        {
            var position=eye.transform.position;
            float t=moved || (position-previous).sqrMagnitude>49f ? HaloReturn(IslandSpace.Region(position)) : InteriorGlow;
            GL.sRGBWrite=false;
            Glow(reflection,mirrorPaint,t);
            Graphics.Blit(reflection,display,mirrorPaint,3);
            return true;
        }
        finally
        {
            ReleaseGlow(mirrorPaint);
            RenderTexture.active=oldTarget;
            GL.sRGBWrite=oldWrite;
        }
    }

    void Composite(RenderTexture source,RenderTexture destination)
    {
        bool old=GL.sRGBWrite;
        GL.sRGBWrite=QualitySettings.activeColorSpace==ColorSpace.Linear && (!destination || destination.sRGB);
        try
        {
            if (activeCapture && (debugMode==1 || debugMode==2))
            {
                Graphics.Blit(source,destination,paint,2);
                return;
            }
            if (activeCapture && (debugMode==3 || debugMode==4))
            {
                Graphics.Blit(source,destination);
                return;
            }
            Glow(source,paint,InteriorGlow);
            Graphics.Blit(source,destination,paint,3);
        }
        finally
        {
            GL.sRGBWrite=old;
            ReleaseGlow(paint);
        }
    }
}
