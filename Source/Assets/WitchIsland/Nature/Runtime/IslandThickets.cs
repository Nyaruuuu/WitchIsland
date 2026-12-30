using System;
using UnityEngine;
using UnityEngine.Rendering;

// Win64 only. Rivulet sheets are single, irregularly shaped objects. The
// chart is selected by distance to the authored volume, not to its pivot.
// A leaf and its target share one draw and the same wind displacement.
[DefaultExecutionOrder(-109)]
[DisallowMultipleComponent]
public sealed class IslandThickets : MonoBehaviour
{
    [Serializable] public sealed class Patch
    {
        public Bounds area;
        public Renderer view,reflected;
        public MeshFilter filter,image;
        public Mesh near,far;
        public Material high,low,imageHigh,imageLow;
        public float fold,reachSq;
        [NonSerialized] internal bool hidden,fine,screened,skipped;
        [NonSerialized] internal float mix;
    }
    [HideInInspector] public Patch[] patches;
    public static bool SuppressReturns {get;set;}
    static readonly int Fold=Shader.PropertyToID("_WI_FrondFold");
    MaterialPropertyBlock block;
    IslandPlants plants;
    IslandBank previousBank;
    bool study,forceLow,trace,ready,dry,wasDry;
    Vector3 previous;
    float previousFov;
    int mask,ticks;

    void OnEnable()
    {
        if(patches==null||patches.Length==0)return;
        block??=new MaterialPropertyBlock();
        plants=GetComponent<IslandPlants>();
        mask=1<<patches[0].view.gameObject.layer;
        ready=false;
        ticks=0;
        var args=Environment.GetCommandLineArgs();
        study=Array.IndexOf(args,"-wi-study")>=0;
        forceLow=study&&Array.IndexOf(args,"-wi-thickets-low")>=0;
        dry=study&&Array.IndexOf(args,"-wi-thickets-dry")>=0;
        trace=study&&Array.IndexOf(args,"-wi-plantstats")>=0;
        if(trace)
        {
            int copies=0,complete=0,fringe=0,returns=0;
            foreach(var p in patches)
            {
                if(p.reflected&&p.image&&p.imageLow.IsKeywordEnabled("WI_WATER_RETURN")&&
                   p.imageHigh.IsKeywordEnabled("WI_WATER_RETURN")&&
                   p.imageLow.IsKeywordEnabled("WI_FROND_FAR")&&
                   p.imageHigh.IsKeywordEnabled(p.fold>0f?"WI_FROND":"WI_FROND_FAR"))returns++;
                if(p.fold<=0f){fringe++;continue;}
                var m=p.near;
                if(m.isReadable)copies++;
                if(m.HasVertexAttribute(VertexAttribute.TexCoord6)&&m.HasVertexAttribute(VertexAttribute.TexCoord1)&&
                   m.GetVertexAttributeFormat(VertexAttribute.TexCoord1)==VertexAttributeFormat.Float32&&
                   m.GetVertexAttributeDimension(VertexAttribute.TexCoord1)==3&&
                   p.high.IsKeywordEnabled("WI_FROND")&&p.low.IsKeywordEnabled("WI_FROND_FAR"))complete++;
            }
            Debug.Log("[Thickets] patches="+(patches.Length-fringe)+" complete="+complete+" readable="+copies+
                      " low="+forceLow+" fringe="+fringe+" reflected="+returns+" dry="+dry);
        }
        Camera.onPreCull+=Select;
    }

    void OnDisable()
    {
        Camera.onPreCull-=Select;
        if(patches==null)return;
        foreach(var p in patches)
        {
            if(p.view)
            {
                if(p.hidden)p.view.forceRenderingOff=false;
                if(p.mix>0f)p.view.SetPropertyBlock(null);
                if(p.fine)p.view.sharedMaterial=p.low;
            }
            if(p.fine&&p.filter)p.filter.sharedMesh=p.far;
            if(p.reflected)
            {
                if(p.skipped)p.reflected.forceRenderingOff=false;
                if(p.mix>0f)p.reflected.SetPropertyBlock(null);
                if(p.fine)p.reflected.sharedMaterial=p.imageLow;
            }
            if(p.fine&&p.image)p.image.sharedMesh=p.far;
            p.fine=p.hidden=p.screened=p.skipped=false;
            p.mix=0f;
        }
        previousBank=null;
    }

    void Select(Camera eye)
    {
        if(!eye||(eye.cullingMask&mask)==0)return;
        if(eye.cameraType!=CameraType.Game||!eye.CompareTag("MainCamera"))
        {
            // A wall mirror can render recursively before the main camera
            // finishes culling. Fail open for both eyes in this case.
            if(previousBank!=null)
            {
                foreach(var p in patches)if(p.screened)
                    p.view.forceRenderingOff=p.hidden=p.screened=false;
                previousBank=null;
                ready=false;
            }
            return;
        }
        var at=eye.transform.position;
        float fov=eye.fieldOfView;
        var bank=plants?plants.TerrainBank(eye,at):null;
        bool suppress=dry||(study&&SuppressReturns);
        if(ready&&at.Equals(previous)&&fov==previousFov&&bank==previousBank&&suppress==wasDry)return;
        ready=true;
        wasDry=suppress;
        previousBank=bank;
        previous=at;
        previousFov=fov;
        float zoom=Mathf.Clamp(Mathf.Tan(fov*(Mathf.Deg2Rad*.5f))/.6494f,.36f,1.73f);
        float scale=zoom*zoom;
        foreach(var p in patches)
        {
            float distanceSq=p.area.SqrDistance(at);
            bool outside=distanceSq>p.reachSq;
            p.screened=!outside&&bank!=null&&bank.Hidden(p.area.center,p.area.extents+Vector3.one*.54f);
            bool hidden=outside||p.screened;
            if(p.hidden!=hidden)p.view.forceRenderingOff=p.hidden=hidden;
            // Terrain tests are from the direct eye. A reflected ray
            // must still be allowed to reach an otherwise hidden patch.
            bool skip=outside||suppress;
            if(p.skipped!=skip&&p.reflected)p.reflected.forceRenderingOff=p.skipped=skip;
            if(outside)continue;

            float rangeSq=distanceSq*scale;
            bool fine=!forceLow&&rangeSq<p.fold*p.fold;
            if(fine!=p.fine)
            {
                p.filter.sharedMesh=fine?p.near:p.far;
                p.view.sharedMaterial=fine?p.high:p.low;
                if(p.reflected)
                {
                    p.image.sharedMesh=p.filter.sharedMesh;
                    p.reflected.sharedMaterial=fine?p.imageHigh:p.imageLow;
                }
                p.fine=fine;
            }
            float mix=fine?Mathf.SmoothStep(0f,1f,(Mathf.Sqrt(rangeSq)/p.fold-.746f)/.254f):0f;
            if(mix!=p.mix)
            {
                // These renderers have no other overrides. Only the
                // sheets currently rolling toward an edge need a block.
                p.mix=mix;
                if(mix>0f)block.SetFloat(Fold,mix);
                var values=mix>0f?block:null;
                p.view.SetPropertyBlock(values);
                if(p.reflected)p.reflected.SetPropertyBlock(values);
            }
        }
        if(trace&&ticks++%120==0)
        {
            int inRange=0,near=0,rolling=0,returns=0;
            foreach(var p in patches)
            {
                if(p.reflected&&!p.skipped&&p.reflected.gameObject.activeInHierarchy)returns++;
                if(p.hidden)continue;
                inRange++;
                if(p.fine)near++;
                if(p.mix>0f)rolling++;
            }
            Debug.Log("[Thickets] frame="+Time.frameCount+" range="+inRange+" near="+near+" rolling="+rolling+" reflected="+returns);
        }
    }
}
