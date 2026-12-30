// Built from House/B/Cells/tongue.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Cells_tongue_s97"
{
    Properties
    {
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "Queue"="Geometry" "RenderType"="Opaque" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Off
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_cinder;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_age;
static float wig_heat;
static float wig_air;


void WI_GVertex(){
    float3 flame_base=MODEL_MATRIX[3].xyz;
    float phase=flame_base.x*6.894+flame_base.z*9.113+COLOR.r*6.283;
    float h=UV.y;
    float t=TIME*(6.14+COLOR.g*3.617)+phase;
    float lobes=sin(phase*2.75+TIME*13.417-6.12*h);
    VERTEX.xz*=1.+.123*lobes*h;
    VERTEX.x+=.171*h*h*(sin(t-5.*h)+.311*sin(t*.571+.131));
    VERTEX.z+=.109*h*h*(sin(t*1.314-6.4*h)+.138*lobes);
    VERTEX.y*=1.+(.169*sin(t*1.713)+.097*lobes+.095*sin(t*2.938))*h;
    wig_age=h;
    wig_heat=COLOR.b;
    wig_air=t;
}
void WI_GFragment(){
    float2 v=float2(UV.x*.589+.242*sin(wig_air*.34),wig_age*.942-TIME*.874);
    float wick=_WI_cinder.Sample(WI_trilinear_repeat_sampler,v).g;
    float k=clamp(.938-wig_age*.785+wig_heat*.183+.511*(wick-.5),0.,1.);
    float3 ember=float3(.842,.042,.006);
    float3 amber=float3(1.94,.362,.012);
    float3 gold=float3(3.248,1.258,.127);
    float3 white=float3(4.97,3.392,1.043);
    ALBEDO=lerp(lerp(ember,amber,smoothstep(.171,.253,k)),lerp(gold,white,smoothstep(.826,.922,k)),smoothstep(.57,.647,k));
}


struct WI_VIn
{
    float4 p : POSITION;
    float3 n : NORMAL;
    float4 tint : COLOR;
    float2 uv : TEXCOORD0;
    float2 baked : TEXCOORD1;
    float4 customA : TEXCOORD2;
    float4 customB : TEXCOORD3;
    float4 customC : TEXCOORD4;
    float4 instanced : TEXCOORD5;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct WI_Interpolators
{
    float3 src : TEXCOORD0;
    float3 viewPos : TEXCOORD1;
    float3 viewN : TEXCOORD2;
    float4 fields : TEXCOORD3;
    float4 tint : TEXCOORD4;
    float f0:TEXCOORD5;
    float f1:TEXCOORD6;
    float f2:TEXCOORD7;
    float4 clipPos : SV_POSITION;
    UNITY_VERTEX_OUTPUT_STEREO
};
WI_Interpolators WI_Vert(WI_VIn i)
{
    WI_Interpolators o;
    UNITY_SETUP_INSTANCE_ID(i);
    UNITY_INITIALIZE_OUTPUT(WI_Interpolators,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    WI_Matrices();
    
    VERTEX=WI_G(i.p.xyz);
    NORMAL=WI_G(i.n);
    COLOR=i.tint; UV=i.uv; UV2=i.baked;
    CUSTOM0=i.customA; CUSTOM1=i.customB; CUSTOM2=i.customC;
    INSTANCE_CUSTOM=i.instanced;
    
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=WI_Mul(PROJECTION_MATRIX,float4(o.viewPos,1));
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_age;
    o.f1=wig_heat;
    o.f2=wig_air;
    return o;
}
float4 WI_Frag(WI_Interpolators i,bool facing:SV_IsFrontFace) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    WI_Matrices();
    VERTEX=i.viewPos;
    NORMAL=normalize(i.viewN);
    VIEW=normalize(-i.viewPos);
    UV=i.fields.xy; UV2=i.fields.zw; COLOR=i.tint;
    FRONT_FACING=facing;
    FRAGCOORD=i.clipPos;
    SCREEN_UV=i.clipPos.xy/_ScreenParams.xy;
    ALBEDO=1; ALPHA=1; EMISSION=0; SPECULAR=.5; ROUGHNESS=1; METALLIC=0;
    AO=1; AO_LIGHT_AFFECT=0; DIFFUSE_LIGHT=0; SPECULAR_LIGHT=0;
    FOG=0; IRRADIANCE=0;
    
    wig_age=i.f0;
    wig_heat=i.f1;
    wig_air=i.f2;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
