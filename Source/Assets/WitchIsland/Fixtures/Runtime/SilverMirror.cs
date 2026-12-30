using System;
using UnityEngine;
using static UnityEngine.Mathf;

// Both the broken bath glass and the three washstand panels have authored UVs
// for an off-axis view of one common plane. Its actual chips stay in the mesh.
internal sealed class SilverMirror : IDisposable
{
    readonly Renderer surface;
    readonly Vector3 centre, normal, right;
    readonly Quaternion facing;
    readonly int width, height;
    readonly bool bath,raw,bathMirror;
    readonly float rise, span;
    readonly Plane[] planes = new Plane[6];
    readonly MaterialPropertyBlock properties = new MaterialPropertyBlock();
    static readonly int Reflection = Shader.PropertyToID("_WI_reflection");
    static readonly int Live = Shader.PropertyToID("_WI_live");
    static readonly int VisitorMirror = Shader.PropertyToID("_WI_VisitorMirror");
    static readonly int BathMirror = Shader.PropertyToID("_WI_BathMirror");
    Camera lens;
    RenderTexture target, display;
    Vector3 last;
    float live;
    int idle,lastFrame=-1;
    bool finished,displayFailed;
    public int Frames { get; private set; }

    public SilverMirror(Renderer pane, Vector3 point, Vector3 front, bool broken)
    {
        surface = pane;
        centre = point;
        normal = front.normalized;
        right = Vector3.Cross(Vector3.up,normal).normalized;
        facing = Quaternion.LookRotation(normal,Vector3.up);
        bath = broken;
        raw = IslandJourney.Flag("wi-study") && IslandJourney.Flag("wi-rawmirror");
        bathMirror = broken && !(IslandJourney.Flag("wi-study") && IslandJourney.Flag("wi-glass-lights"));
        width = bath ? 486 : 928;
        height = bath ? 346 : 267;
        rise = bath ? .494f : .969f;
        span = bath ? rise*width/height : 3.369f;
    }

    bool Ensure()
    {
        if (target && target.IsCreated()) return true;
        if (!lens)
        {
            var capture = new GameObject(bath ? "Rain Chamber reflection" : "Linen washstand reflection");
            capture.hideFlags = HideFlags.HideAndDontSave;
            lens = capture.AddComponent<Camera>();
            lens.enabled = false;
            lens.allowMSAA = false;
            lens.useOcclusionCulling = false;
            lens.renderingPath = RenderingPath.Forward;
            lens.depthTextureMode = DepthTextureMode.None;
        }
        if (!target)
        {
            var format = SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.ARGBHalf)
                ? RenderTextureFormat.ARGBHalf : RenderTextureFormat.ARGB32;
            target = new RenderTexture(width,height,24,format,RenderTextureReadWrite.Linear)
            {
                name = lens.name, hideFlags = HideFlags.HideAndDontSave, filterMode = FilterMode.Bilinear,
                wrapMode = TextureWrapMode.Clamp, autoGenerateMips = false, useMipMap = false, antiAliasing = 1
            };
        }
        if (!target.Create()) return false;
        lens.targetTexture = target;
        lens.allowHDR = target.format == RenderTextureFormat.ARGBHalf;
        return true;
    }

    bool EnsureDisplay()
    {
        if (display && display.IsCreated()) return true;
        // Store already encoded values as ordinary data. The original
        // glass shaders perform their own colour mixing on those values.
        if (!display)
            display = new RenderTexture(width,height,0,RenderTextureFormat.ARGB32,RenderTextureReadWrite.Linear)
            {
                name = lens.name+" / pigment", hideFlags = HideFlags.HideAndDontSave, filterMode = FilterMode.Bilinear,
                wrapMode = TextureWrapMode.Clamp, autoGenerateMips = false, useMipMap = false, antiAliasing = 1
            };
        if (display.Create()) return true;
        displayFailed = true;
        Debug.LogWarning("[Witch Island] Mirror display target unavailable, retaining the direct reflection.");
        return false;
    }

    void Display(float amount, bool refresh)
    {
        if (!refresh && live==amount) return;
        live = amount;
        surface.GetPropertyBlock(properties);
        properties.SetFloat(Live,amount);
        var image = finished ? display : target;
        if (image && image.IsCreated()) properties.SetTexture(Reflection,image);
        surface.SetPropertyBlock(properties);
    }

    static float Smooth(float a, float b, float t) => SmoothStep(0f,1f,InverseLerp(a,b,t));

    // The linen panes are visible diagonally through the open door
    // beyond the old radius. Preserve the full image up to that point.
    const float LinenFull = 10.4f, LinenEnd = 10.86f;

    public void Update(Camera source, bool moving)
    {
        if (!source || source==lens) return;
        Vector3 eye = source.transform.position;
        var delta = eye-centre;
        float depth = Vector3.Dot(delta,normal);
        float amount = 0f;
        if (surface && surface.enabled && !surface.forceRenderingOff && surface.gameObject.activeInHierarchy &&
            (source.cullingMask & (1<<surface.gameObject.layer))!=0 &&
            depth>(bath ? .056f : .063f) && delta.sqrMagnitude<(bath ? 44.89f : LinenEnd*LinenEnd))
        {
            float r = delta.magnitude;
            // An angular test against the diagonal FOV can submit the entire
            // reflection while the glass is already above or below the screen.
            // Keep a small guard around the actual panes for edge pixels.
            GeometryUtility.CalculateFrustumPlanes(source,planes);
            Bounds area = surface.bounds;
            area.Expand(.05f);
            if (GeometryUtility.TestPlanesAABB(planes,area))
                amount = bath ? (1f-Smooth(4.813f,6.688f,r))*Smooth(.088f,.326f,depth/r)
                              : (1f-Smooth(LinenFull,LinenEnd,r))*Smooth(.093f,.316f,depth/r);
        }
        if (amount<(bath ? .0001f : .002f))
        {
            if (surface) Display(0f,false);
            return;
        }
        // The reflected view looks back into the room. A portal culled by
        // the player can still be visible in the glass. Sample at the pane
        // on the room side, not from the virtual eye behind the wall.
        int mask = (source.cullingMask | IslandVisibility.Mask(centre+normal*.12f)) & ~(1<<5);
        source.TryGetComponent<IslandOptics>(out var optics);
        bool finish = !raw && !displayFailed && optics && optics.isActiveAndEnabled;
        bool ready = lens && lens.cullingMask==mask && target && target.IsCreated() &&
            finished==finish && (!finished || (display && display.IsCreated()));
        if (ready && live>0f && (last-eye).sqrMagnitude<.0000005f &&
            (Time.timeScale==0f || Time.frameCount==lastFrame || !moving && ++idle <= (bath ? 7 : 5)))
        {
            Display(amount,false);
            return;
        }
        if (!Ensure()) { Display(0f,false); return; }
        last = eye;
        idle = 0;

        // Reflect the eye only. Keep axes fixed to the actual silvering plane.
        // The near rectangle is that plane expanded to the clipping offset.
        float near = depth+(bath ? .012f : .023f);
        float far = near+(bath ? 17.3f : 9.4f);
        float rate = near/depth;
        float x = -Vector3.Dot(right,delta);
        float y = -delta.y;
        lens.transform.SetPositionAndRotation(eye-2f*depth*normal,facing);
        lens.nearClipPlane = near;
        lens.farClipPlane = far;
        lens.aspect = (float)width/height;
        lens.projectionMatrix = Matrix4x4.Frustum((x-span*.5f)*rate,(x+span*.5f)*rate,
            (y-rise*.5f)*rate,(y+rise*.5f)*rate,near,far);
        lens.cullingMask = mask;
        lens.backgroundColor = source.backgroundColor;
        lens.clearFlags = CameraClearFlags.SolidColor;
        bool prior = surface.forceRenderingOff;
        float previousMirror = Shader.GetGlobalFloat(VisitorMirror);
        float previousBath = Shader.GetGlobalFloat(BathMirror);
        surface.forceRenderingOff = true;
        try
        {
            // The original reflection layers exclude the direct lights
            // of the main visitor camera, while retaining room radiance.
            Shader.SetGlobalFloat(VisitorMirror,1f);
            // The Rain Chamber's W/silver.gd lens includes the painted
            // walls, but excludes the rail lamps' own instance layer.
            Shader.SetGlobalFloat(BathMirror,bathMirror ? 1f : 0f);
            lens.Render();
        }
        finally
        {
            Shader.SetGlobalFloat(BathMirror,previousBath);
            Shader.SetGlobalFloat(VisitorMirror,previousMirror);
            surface.forceRenderingOff = prior;
        }
        finished = finish && EnsureDisplay() && optics.FinishMirror(target,display);
        lastFrame = Time.frameCount;
        Frames++;
        Display(amount,true);
    }

    public void Dispose()
    {
        if (surface) surface.SetPropertyBlock(null);
        if (lens)
        {
            lens.targetTexture = null;
            UnityEngine.Object.Destroy(lens.gameObject);
            lens = null;
        }
        if (target)
        {
            target.Release();
            UnityEngine.Object.Destroy(target);
            target = null;
        }
        if (display)
        {
            display.Release();
            UnityEngine.Object.Destroy(display);
            display = null;
        }
    }
}
