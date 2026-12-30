using UnityEngine;
using UnityEngine.Rendering;
using static UnityEngine.Mathf;

// One immutable vertex buffer per authored facade patch. All its index
// pages are already resident, only the current slice is submitted. The
// endpoint table makes the outgoing surface meet the next page exactly.
[System.Serializable]
public sealed class IslandMasonry {
    [System.Serializable] public struct Patch {
        public Mesh mesh;
        public Renderer render;
        public int[] offsets;
        public float[] ends;
        public float directRange;
    }
    public Texture2D targets;
    public Patch[] patches;
    public bool DirectPages {get;set;}
    int countFrame=-1,changes;
    public int Changed=>countFrame==Time.frameCount?changes:0;
    public int Blending {get;private set;}
    public int Full {get;private set;}
    public int Ready {get;private set;}
    struct State {
        public int mask,page;
        public float mix;
        public Bounds box;
        public SubMeshDescriptor original;
    }
    State[] states;
    State[] saved;
    bool comparing;
    int savedChanges;
    MaterialPropertyBlock props;
    static readonly int Atlas=Shader.PropertyToID("_WI_SpanArchive");
    static readonly int Stage=Shader.PropertyToID("_WI_span_stage");
    static readonly int Blend=Shader.PropertyToID("_WI_span_mix");
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontValidateIndices|MeshUpdateFlags.DontRecalculateBounds;

    static bool Valid(Patch patch){
        Mesh mesh=patch.mesh;
        if(!mesh||!mesh.isReadable||!patch.render||mesh.subMeshCount!=1||
           mesh.indexFormat!=IndexFormat.UInt16||!mesh.HasVertexAttribute(VertexAttribute.TexCoord2)||
           mesh.GetVertexAttributeFormat(VertexAttribute.TexCoord2)!=VertexAttributeFormat.Float32)return false;
        var material=patch.render.sharedMaterial;
        if(!material||!material.HasProperty(Stage)||!material.HasProperty(Blend))return false;
        var cuts=patch.offsets;var radii=patch.ends;
        if(cuts==null||radii==null||radii.Length<2||cuts.Length!=radii.Length+1||
           cuts[0]!=0||radii[radii.Length-1]!=0||mesh.GetIndexStart(0)!=0||mesh.GetIndexCount(0)!=cuts[1])return false;
        for(int i=0;i<radii.Length;i++){
            if(cuts[i+1]<=cuts[i]||cuts[i+1]%3!=0||
               i<radii.Length-1&&radii[i]<=(i==0?0:radii[i-1]))return false;
        }
        // A build that discarded the additional index ranges must keep
        // its intact first page. Never use an inferred count for a draw.
        using var data=Mesh.AcquireReadOnlyMeshData(mesh);
        return data[0].GetIndexData<ushort>().Length==cuts[radii.Length];
    }
    public void Initialize(){
        if(states!=null||!targets||patches==null||patches.Length==0)return;
        DirectPages=IslandJourney.Flag("wi-directpages");
        states=new State[patches.Length];
        props=new MaterialPropertyBlock();
        Ready=changes=Blending=0;Full=patches.Length;
        countFrame=-1;
        for(int i=0;i<patches.Length;i++){
            Patch patch=patches[i];
            if(!Valid(patch))continue;
            states[i]=new State{
                mask=1<<patch.render.gameObject.layer,box=patch.render.bounds,
                original=patch.mesh.GetSubMesh(0)
            };
            Ready++;
        }
        Shader.SetGlobalTexture(Atlas,targets);
        if(Ready!=patches.Length)Debug.LogWarning($"[Facade] First page retained for {patches.Length-Ready} incomplete patches");
        Debug.Log($"[Facade] Ready {Ready}/{patches.Length} patches, direct={DirectPages}");
    }
    void Apply(int index,int page,float mix){
        ref var s=ref states[index];
        if(s.page==page&&s.mix==mix)return;
        var patch=patches[index];
        if(s.page!=page){
            var slice=s.original;
            if(page!=0){
                slice.indexStart=patch.offsets[page];
                slice.indexCount=patch.offsets[page+1]-slice.indexStart;
                slice.firstVertex=0;
                slice.vertexCount=patch.mesh.vertexCount;
            }
            patch.mesh.SetSubMesh(0,slice,Fast);
            if(s.page==0)Full--;
            if(page==0)Full++;
            changes++;
        }
        if(mix!=s.mix||mix>0&&page!=s.page){
            patch.render.GetPropertyBlock(props);
            props.SetFloat(Stage,mix>0?page+1:0);
            props.SetFloat(Blend,mix);
            patch.render.SetPropertyBlock(props);
            if(s.mix>0)Blending--;
            if(mix>0)Blending++;
        }
        s.page=page;s.mix=mix;
    }
    // A diagnostic draw must leave the normal eye's exact page, endpoint
    // fraction and hysteresis intact. No extra state in ordinary play.
    public void ReferenceView(bool full){
        if(states==null||full==comparing)return;
        if(full){
            saved??=new State[states.Length];
            System.Array.Copy(states,saved,states.Length);
            savedChanges=changes;
        }
        comparing=full;
        for(int i=0;i<states.Length;i++){
            if(states[i].mask==0)continue;
            if(full)Apply(i,0,0);
            else Apply(i,saved[i].page,saved[i].mix);
        }
        if(!full)changes=savedChanges;
    }
    public void Release(){
        if(states==null)return;
        for(int i=0;i<states.Length;i++){
            if(states[i].mask==0||!patches[i].mesh)continue;
            if(patches[i].render)Apply(i,0,0);
            else if(states[i].page!=0)patches[i].mesh.SetSubMesh(0,states[i].original,Fast);
        }
        if(Shader.GetGlobalTexture(Atlas)==targets)Shader.SetGlobalTexture(Atlas,null);
        states=saved=null;props=null;comparing=false;
    }
    public void Present(Camera eye,Vector3 p,int mask,bool fine){
        if(states==null)Initialize();
        if(states==null)return;
        int frame=Time.frameCount;
        if(countFrame!=frame){changes=0;countFrame=frame;}
        float tangent=Tan(eye.fieldOfView*Deg2Rad*.5f);
        float lens=Clamp(tangent/.6494f,.36f,1.73f)/Max(1f,eye.pixelHeight/1440f);
        float oldScale=Clamp(.61f/tangent,.7f,2.2f);
        for(int i=0;i<states.Length;i++){
            ref var s=ref states[i];
            if(s.mask==0||!fine&&(mask&s.mask)==0)continue;
            if(fine){Apply(i,0,0);continue;}
            var patch=patches[i];
            float sq=s.box.SqrDistance(p);
            int last=patch.ends.Length-1;
            if(DirectPages){
                // Diagnostic only. Compare the former two-page decision
                // against the complete authored chain at the same pose.
                float d=oldScale*patch.directRange*(s.page==0?1.095f:.93f);
                Apply(i,sq<d*d?0:last,0);
                continue;
            }
            float distance=Sqrt(sq)*lens;
            int page=0;
            while(page<last&&distance>=patch.ends[page])page++;
            // No moving vertex crosses a discontinuous threshold. A tiny
            // hold at the completed endpoint avoids repeated index changes
            // when a stationary camera settles on a boundary.
            if(page==s.page+1&&distance<patch.ends[s.page]+.08f)page--;
            float mix=0;
            if(page!=last){
                float end=patch.ends[page];
                float u=Clamp01((distance/end-.746f)/.254f);
                mix=u*u*(3f-2f*u);
            }
            Apply(i,page,mix);
        }
    }
}

