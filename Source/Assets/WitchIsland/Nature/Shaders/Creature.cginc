// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
float _WI_animal;
static float3 wig_point;
static float3 wig_face;
static float wig_exposure;







void WI_GVertex(){
    float3 centre=MODEL_MATRIX[3].xyz;
    float seed=centre.x*.176+centre.z*.641;
    float3 local=VERTEX;
    float3 normal=NORMAL;
    float pitch;
    float dir;
    float3 course;
    if(((int)_WI_animal)==0){
        float t=TIME*(1.1+.196*sin(seed))+seed;
        pitch=.276+.71*sin(31.*TIME+seed+sin(13.*TIME+seed*.61));
        course=float3(cos(t)*1.127,.792+.271*sin(1.41*t)+.078*sin(t*4.),sin(t*.82));
        dir=atan2(-sin(t),-.827*cos(t*.82));
        local*=1.-.967*max(WI_GetNight(),rime(centre.xz));
    }else{
        float t=TIME*.309+seed;
        float radius=22.5+5.3*sin(seed*6.31);
        pitch=.191+.591*sin(TIME*14.6+seed)*smoothstep(-.6,-.21,cos(t*2.7));
        course=float3(cos(t)*radius,3.27*sin(1.81*t),sin(t)*radius);
        dir=t+3.141593;
        local*=1.-.996*WI_GetNight();
    }
    float angle=sign(local.x)*pitch*UV.y;
    local.xy=float2(cos(angle)*local.x-sin(angle)*local.y,sin(angle)*local.x+cos(angle)*local.y);
    local.xz=float2(cos(dir)*local.x-sin(dir)*local.z,sin(dir)*local.x+cos(dir)*local.z);
    wig_point=centre+course+local*length(MODEL_MATRIX[1].xyz);
    if(((int)_WI_animal)==0)wig_point.y=y_at(wig_point.xz)+course.y+local.y;
    POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_point,1.));
    wig_face=normal;
    wig_exposure=1.-.791*_WI_shade.SampleLevel(WI_trilinear_clamp_sampler,((wig_point.xz/1024.333+.5)*(3073./3076.)),0.).r;
}
void WI_GFragment(){
    float3 m=normalize(wig_face);
    float3 f=stain(pigment(COLOR.rgb),m,wig_exposure,1.,.0);
    ALBEDO=distance_wash(f+pigment(COLOR.rgb)*.271,wig_point);
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_point:TEXCOORD2;
    float3 wig_face:TEXCOORD3;
    float wig_exposure:TEXCOORD4;
    #if defined(WI_STEM_BATCH) || defined(LOD_FADE_CROSSFADE)
    nointerpolation float3 wiRank:TEXCOORD15;
    #endif
    UNITY_VERTEX_OUTPUT_STEREO
};
NatureOutput NatureVert(NatureInput source)
{
    NatureOutput o;
    UNITY_SETUP_INSTANCE_ID(source);
    UNITY_INITIALIZE_OUTPUT(NatureOutput,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    if(!WI_SetupRoot(source,false))
    {
        o.svpos=float4(2.,2.,2.,1.);
        return o;
    }
    #if defined(WI_STEM_BATCH)
    // MultiMesh modulates vertex colour by its per-instance pigment.
    // Keep the alpha channel for the original material's occlusion.
    COLOR.rgb*=INSTANCE_CUSTOM.rgb;
    #endif
    WI_GVertex();
    o.wig_point=wig_point;
    o.wig_face=wig_face;
    o.wig_exposure=wig_exposure;
    #if defined(WI_STEM_BATCH)
    o.wiRank=float3(paper_origin(MODEL_MATRIX[3].xz),unity_ObjectToWorld._m11);
    #elif defined(LOD_FADE_CROSSFADE)
    o.wiRank=float3(0.,0.,unity_LODFade.x);
    #endif
    o.svpos=POSITION;
    o.coords=UV;
    o.tint=COLOR;
    return o;
}
float4 NatureFrag(NatureOutput incoming, bool front:SV_IsFrontFace):SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(incoming);
    CAMERA_POSITION_WORLD=WI_G(_WorldSpaceCameraPos);
    TIME=_Time.y;
    COLOR=incoming.tint;
    FRONT_FACING=front;
    FRAGCOORD=incoming.svpos;
    UV=incoming.coords;
    ALPHA=1.;
    #if defined(WI_STEM_BATCH)
    // Both sides address the same root and the same rank tile. Incoming
    // keeps ranks below the cut. Outgoing keeps their exact complement.
    [branch] if(incoming.wiRank.z>1.){
        float rank=paper_screen(FRAGCOORD.xy+incoming.wiRank.xy);
        bool leaving=incoming.wiRank.z>=2.;
        float cut=2.*(incoming.wiRank.z-(leaving?2.:1.));
        clip(leaving?rank-cut:cut-rank);
    }
    #elif defined(LOD_FADE_CROSSFADE)
    float amount=incoming.wiRank.z;
    float rank=paper_screen(FRAGCOORD.xy);
    clip(amount-(amount>0.?rank:-rank));
    #endif
    wig_point=incoming.wig_point;
    wig_face=incoming.wig_face;
    wig_exposure=incoming.wig_exposure;
    WI_GFragment();
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
