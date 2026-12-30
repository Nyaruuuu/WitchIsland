// Built from House/A/motes.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/A_motes_s25"
{
    Properties
    {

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

float _WI_AfterDark,_WI_HasAfterDark;

static float wig_dim;


static const float4x4 to_level=float4x4(float4(0.7071067812,0.,0.7071067812,0.),float4(0.,1.,0.,0.),float4(-0.7071067812,0.,0.7071067812,0.),float4(41.9400000000,0.,-8.9900000000,1.));
static const float4x4 to_room=float4x4(float4(0.7071067812,0.,-0.7071067812,0.),float4(0.,1.,0.,0.),float4(0.7071067812,0.,0.7071067812,0.),float4(-23.2991684401,0.,36.0129483658,1.));

void WI_GVertex(){
    
    float3 center=(WI_Mul(to_room,MODEL_MATRIX))[3].xyz;
    float phase=INSTANCE_CUSTOM.x;
    float t=TIME*(.16+.116*INSTANCE_CUSTOM.y)+phase;
    center+=float3(.105*cos(t),.157*sin(1.74*t),.107*sin(t));
    float3 v=(WI_Mul((WI_Mul(VIEW_MATRIX,to_level)),float4(center,1.))).xyz;
    float d=length(v);
    wig_dim=smoothstep(.48,1.95,d)*(1.-smoothstep(6.4,13.,d))*(.6+.4*sin(phase+TIME*.73));
    float scale=.0071*(1.+INSTANCE_CUSTOM.z*1.32);
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(v+float3(VERTEX.xy*scale,0.),1.));
}
void WI_GFragment(){
    float2 p=UV*2.-((float2)(1.));
    float f=max(0.,1.-dot(p,p));
    ALBEDO=float3(1.,.82,.63);
    ALPHA=.38*wig_dim*f*f;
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
    MODEL_MATRIX[3]=WI_Mul(MODEL_MATRIX,float4(i.customA.xyz,1)); MODELVIEW_MATRIX=mul(MODEL_MATRIX,VIEW_MATRIX);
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
    o.f0=wig_dim;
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
    
    wig_dim=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
