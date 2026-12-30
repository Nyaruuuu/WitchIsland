// Built from House/B/Ward/sunshaft.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Ward_sunshaft_s92"
{
    Properties
    {
        [NoScaleOffset] _WI_chalk ("chalk", 2D) = "white" {}
        _WI_source ("source", Vector) = (0,0,0,0)
        _WI_axis ("axis", Vector) = (0,0,0,0)
        _WI_ink ("ink", Vector) = (0,0,0,0)
        _WI_power ("power", Float) = 0
        _WI_radius ("radius", Float) = 0.143
        _WI_reach ("reach", Float) = 4.63
        _WI_rate ("rate", Float) = 0.072
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Front
            ZWrite Off
            ZTest Always
            Blend SrcAlpha One
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#define WI_ART_DEPTH
#include "../Coordinates.cginc"

Texture2D _WI_chalk;
float3 _WI_source;
float3 _WI_axis;
float3 _WI_ink;
float _WI_power;
float _WI_radius;
float _WI_reach;
float _WI_rate;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_face;


void WI_GVertex(){wig_face=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;}
void WI_GFragment(){
    float3 D=normalize(wig_face-CAMERA_POSITION_WORLD);
    float3 P=CAMERA_POSITION_WORLD-_WI_source;
    float d=dot(D,_WI_axis);
    float c=dot(P,_WI_axis);
    float angle=max(.0001,1.-d*d);
    float t=max(.0,(c*d-dot(P,D))/angle);
    float z=c+d*t;
    float w=_WI_radius+max(.0,z)*_WI_rate;
    float3 offset=(P+D*t)-_WI_axis*z;
    float q=dot(offset,offset)/(w*w);
    if(q>2.43||z>_WI_reach+.35||z<-.21)discard;
    float4 v=WI_ArtPoint(SCREEN_UV);
    float dist=length(v.xyz)/max(.00001,abs(v.w));
    float l=w/sqrt(angle);
    float clip0=smoothstep(-l,l,dist-t)*smoothstep(-.011,.247,t);
    float a=smoothstep(-.088,.064,z)*(1.-smoothstep(_WI_reach-.8,_WI_reach+.2,z));
    float intensity=smoothstep(.22,2.31,t)/(1.+z*.447);
    float sweep=dot(offset,float3(.872,-.184,.38));
    float3 dust=_WI_chalk.Sample(WI_trilinear_repeat_sampler,float2(sweep/w*.39+.004*TIME,z*.199-.026*TIME)).rgb;
    float band=exp(-2.22*q)+.309*exp(-.772*q);
    float grain=.705+.47*dust.g+.122*smoothstep(.43,.49,dust.r)+.147*sin(8.972*sweep/w);
    ALBEDO=_WI_ink*grain;
    ALPHA=clip0*a*intensity*band*_WI_power*min(1.853,.92/sqrt(angle));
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
    float3 f0:TEXCOORD5;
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
    o.f0=wig_face;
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
    
    wig_face=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
