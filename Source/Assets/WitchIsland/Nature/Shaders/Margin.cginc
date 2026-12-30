// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
#if defined(WI_FROND) || defined(WI_FROND_FAR)
static const float _WI_kind=1.;
#else
float _WI_kind;
#endif
static float3 wig_p;
static float3 wig_facing;
static float3 wig_tone;
#if defined(WI_FROND) || defined(WI_FROND_FAR)
float _WI_FrondReach;
float _WI_FrondFold;
#endif










void WI_GVertex(){

    wig_p=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_facing=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_tone=COLOR.rgb;
    if(((int)_WI_kind)==1){
        float sway=smoothstep(-18.94,-18.14,wig_p.y)*(.61+.39*sat(UV.y));
        wig_p.x+=.027*wind_grain(wig_p)*sway;
    }
    if(((int)_WI_kind)==0||((int)_WI_kind)==2)wig_p.y+=.0067*(_WI_StandaloneLake>.5?1.-WI_GetIce():1.)*sin(.67*wig_p.x+.48*wig_p.z+TIME*1.29);
    POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_p,1.));
}
void WI_GFragment(){
    if(WI_GetIce()>0.&&(((int)_WI_kind)==0||((int)_WI_kind)==2)){
        if(_WI_StandaloneLake>.5){
            float covered=smoothstep(.14,.86,WI_GetIce());
            clip(paper_screen(FRAGCOORD.xy+float2(17.,31.))-covered);
        }else if(WI_GetIce()>.5)discard;
    }
    
    float3 n=normalize(wig_facing);
    if(((int)_WI_kind)!=3)n=normalize(.51*n+float3(0.,.69,0.));
    float d=length(_WI_island_view-wig_p);
    float3 c=pigment(wig_tone);
    float4 band=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,wig_p.xz*.129+float2(.031,.12)*wig_p.y);
    float3 shadow=_WI_shade.Sample(WI_trilinear_clamp_sampler,((wig_p.xz/1024.333+.5)*(3073./3076.))).rgb;
    float key=stroke_sun(wig_p,max(.0,wig_p.y+18.6),shadow,band.g);
    if(((int)_WI_kind)==3){
        float ledge=smoothstep(.34,.617,.36*n.y+.697*band.a);
        c*=lerp(float3(.731,.839,1.013),float3(1.081,1.062,.94),ledge);
        c=lerp(c,float3(.081,.177,.109),.68*smoothstep(.47,.69,n.y*.371+band.r*.63));
        c*=.662+.338*smoothstep(-18.6,-18.32,wig_p.y);
    }else if(((int)_WI_kind)==0){
        c*=.921+.183*band.r;
        c+=float3(.015,.052,.027)*smoothstep(.6,.844,band.b);
    }else{
        c=c*float3(1.067,1.083,1.024)+float3(.016,.027,.021);
    }
    float3 WI_GLight=shade_watercolour(c,n,key,.96-.41*shadow.g,.237*shadow.b,.53,band.r);
    if(((int)_WI_kind)<3)WI_GLight+=c*float3(.136,.193,.194)*(.91-.73*WI_GetNight());
    if(d<9.)WI_GLight*=.09+.91*moving_shade(wig_p);
    WI_GLight=bank_light(WI_GLight,wig_p,.66*band.r+.34*band.a);
    ALBEDO=scenic_air(WI_GLight,wig_p,length(wig_p-_WI_island_view));
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_p:TEXCOORD2;
    float3 wig_facing:TEXCOORD3;
    float3 wig_tone:TEXCOORD4;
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
    #if defined(WI_FROND)
    // Unfold the full chart in world space, before the source wind
    // and lighting. Every surviving corner lands on a far mesh vertex.
    float t=saturate(_WI_FrondFold);
    if(t>0.){
        float3 goal=WI_G(source.endpoint)+WI_PlantAnchor();
        float4 pigmentGoal=source.pigment*float4(1.25,1.25,1.25,1.);
        VERTEX=t<1.?lerp(VERTEX,goal,t):goal;
        COLOR=t<1.?lerp(COLOR,pigmentGoal,t):pigmentGoal;
        UV=t<1.?lerp(UV,source.uvEnd,t):source.uvEnd;
        float3 arc=t<1.?lerp(NORMAL,source.axisEnd.xyz,t):source.axisEnd.xyz;
        if(dot(arc,arc)>.00001)NORMAL=arc;
    }
    #endif
    WI_GVertex();
    o.wig_p=wig_p;
    o.wig_facing=wig_facing;
    o.wig_tone=wig_tone;
    WI_ReflectionWave(wig_p);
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
    wig_p=incoming.wig_p;
    wig_facing=incoming.wig_facing;
    wig_tone=incoming.wig_tone;
    #if defined(WI_WATER_RETURN)
    clip(wig_p.y-POOL+.024);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    #if defined(WI_FROND) || defined(WI_FROND_FAR)
    float span=distance(_WI_island_view,wig_p);
    float loss=smoothstep(.868*_WI_FrondReach,1.13*_WI_FrondReach,span);
    float rank0=frac(52.982*frac(dot(floor(FRAGCOORD.xy),float2(.06711056,.00583715))));
    clip(rank0-loss);
    #endif
    WI_GFragment();
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_p);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
