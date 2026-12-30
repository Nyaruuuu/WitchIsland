// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
float4 _WI_MoteDrift;
static float wig_opacity;
static float3 wig_col;








void WI_GVertex(){
    float3 seed=MODEL_MATRIX[3].xyz;
    float dr=length((_WI_island_view.xz-float2(-220.,-10.))*float2(1.,1.32));
    float snow=WI_GetIce()*(1.-smoothstep(75.,105.,dr));
    float3 WI_GVertex=seed;
    float a=seed.x*.782+seed.z*.417;
    WI_GVertex.x+=sin(a+TIME*.462)*.451+(_WI_MoteDrift.z>.5?_WI_MoteDrift.x:TIME*lerp(.106,.427,snow));
    WI_GVertex.z+=cos(TIME*.614+a)*.571;
    WI_GVertex.y+=(_WI_MoteDrift.z>.5?_WI_MoteDrift.y:TIME*lerp(.069,-1.369,snow))+sin(a+TIME*.621)*.339;
    WI_GVertex=WI_Mod(WI_GVertex-_WI_island_view+((float3)(18.)),36.)+_WI_island_view-((float3)(18.));
    float life=frac(seed.z);
    float w=length(WI_GVertex-_WI_island_view);
    float size=(.011+.032*life)*lerp(1.,1.582,snow);
    float ground=_WI_relief.SampleLevel(WI_linear_clamp_sampler,WI_GVertex.xz/1025.+.5,0.).r;
    float lamp=smoothstep(.65,.83,life)*WI_GetNight()*(1.-snow);
    float blink=lerp(.41+.31*sin(a+TIME*1.37),1.,snow);
    float clear=smoothstep(.43,2.5,w)*(1.-smoothstep(11.,17.9,w));
    float field=1.-smoothstep(1.6,6.,WI_GVertex.y-ground);
    float water=(abs(WI_GVertex.x+220.)<85.&&abs(WI_GVertex.z+10.)<65.)?-18.6:-56.;
    float sunk=smoothstep(.16,2.4,water-_WI_island_view.y);
    field=max(field,sunk);
    wig_opacity=blink*clear*smoothstep(-.02,.31,WI_GVertex.y-ground)*lerp((.16+.58*lamp+.51*(1.-smoothstep(68.,91.,dr)))*field,1.,snow);
    wig_opacity*=smoothstep(.17,.72,life+snow);
    wig_opacity*=1.-.719*sunk;
    wig_opacity*=1.-.28*snow;
    if(WI_GVertex.y<13. && abs(WI_GVertex.x-2.)<58. && abs(WI_GVertex.z+2.)<30.){
        if(WI_GVertex.z<10.2 || WI_GVertex.x< -12.5 && WI_GVertex.x> -45.)wig_opacity=0.;
    }
    
    
    if(abs(WI_GVertex.z+56.)<3.34 && WI_GVertex.y<3.61){
        float cx=41.94+10.35*clamp(round((WI_GVertex.x-41.94)/10.35),-1.,1.);
        float outside=max(abs(WI_GVertex.x-cx)-2.944,abs(WI_GVertex.z+56.)-2.781);
        wig_opacity*=smoothstep(.0,.253,outside);
    }
    wig_col=lerp(lerp(float3(1.37,1.286,.91),float3(.76,1.052,.281)*2.,lamp),float3(1.26,1.61,2.17),snow);
    float4 q=WI_Mul(VIEW_MATRIX,float4(WI_GVertex,1.));
    q.xy+=(UV-((float2)(.5)))*size*(1.+1.2*lamp);
    POSITION=WI_Mul(PROJECTION_MATRIX,q);
}
void WI_GFragment(){
    float2 q=UV-.5;
    float d=dot(q,q);
    ALBEDO=wig_col;
    ALPHA=wig_opacity*(.776*exp2(-d*24.)+.216*exp2(-d*12.))*(1.-smoothstep(.095,.242,d));
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float wig_opacity:TEXCOORD2;
    float3 wig_col:TEXCOORD3;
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
    WI_GVertex();
    o.wig_opacity=wig_opacity;
    o.wig_col=wig_col;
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
    wig_opacity=incoming.wig_opacity;
    wig_col=incoming.wig_col;
    WI_GFragment();
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
