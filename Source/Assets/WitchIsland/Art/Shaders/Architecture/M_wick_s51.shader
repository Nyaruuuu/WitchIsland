// Built from House/M/Materials/wick.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/M_wick_s51"
{
    Properties
    {
        _WI_wick_power ("wick_power", Float) = 1.0
        [HideInInspector] _WI_AfterDark ("After dark", Float) = 0
        [HideInInspector] _WI_HasAfterDark ("Blend switch", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Off
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha One
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
float _WI_wick_power;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_reach;


void WI_GVertex(){
    float3 o=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
    wig_reach=smoothstep(.176,.972,length(o));
    o+=normalize(-o)*.092;
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(o+float3(VERTEX.xy,0.),1.));
}
void WI_GFragment(){
    float2 v=UV-.5;
    float r=dot(v,v)*4.;
    float f=.168*exp(-r*16.3)+.633*exp(-r*116.)+.034*exp(-r*5.85);
    ALBEDO=float3(1.,.413,.078);
    ALPHA=f*wig_reach*.76*(lerp(_WI_wick_power,_WI_AfterDark,WI_GetNight()*_WI_HasAfterDark));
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
    o.clipPos=POSITION;
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_reach;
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
    
    wig_reach=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
