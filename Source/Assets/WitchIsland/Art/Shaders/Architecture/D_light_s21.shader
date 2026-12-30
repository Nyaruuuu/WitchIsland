// Built from House/D/Materials/light.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/D_light_s21"
{
    Properties
    {
        _WI_source ("source", Float) = 0
        _WI_night ("night", Float) = 0.0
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
float _WI_source;
float _WI_night;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_strength;


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(13.8400000000,0.,-3.8600000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(3.8600000000,0.,13.8400000000,1.));

void WI_GVertex(){
    float3 p=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
    float d=length(p);
    wig_strength=smoothstep(.106,((int)_WI_source)==3?2.184:.914,d);
    float3 facing=normalize(((WI_Mul(to_room,float4(CAMERA_POSITION_WORLD,1.))).xyz)-(WI_Mul(to_room,MODEL_MATRIX))[3].xyz);
    if(((int)_WI_source)==1)wig_strength*=smoothstep(-.03,.512,(WI_Mul(to_room,MODEL_MATRIX))[3].x< -6.?-facing.z:facing.z);
    if(((int)_WI_source)==3)wig_strength*=smoothstep(.062,.771,facing.x);
    
    
    if(((int)_WI_source)==1){
        float4 halo=float4(VERTEX.xy,((WI_Mul(to_room,MODEL_MATRIX))[3].x< -6.?-.104:.214),1.);
        POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,MODELVIEW_MATRIX),halo);
        wig_strength*=smoothstep(.562,1.708,d);
    }else{
        p+=normalize(-p)*.089;
        POSITION=WI_Mul(PROJECTION_MATRIX,float4(p+float3(VERTEX.xy,0.),1.));
    }
}
void WI_GFragment(){
    float2 q=(UV-.5)*2.;
    float e=dot(q,q);
    float t=.956+.052*sin(TIME*6.77+(WI_Mul(to_room,MODEL_MATRIX))[3].x*7.45);
    float3 glow;
    float opacity;
    if(((int)_WI_source)==1){
        glow=float3(1.,.268,.023);
        opacity=(.192*exp(-e*27.971)+.031*exp(-e*6.124))*t*(1.-smoothstep(.269,.392,abs(q.y)));
    }else if(((int)_WI_source)==3){
        glow=float3(.227,.536,.943);
        opacity=(.116*exp(-e*4.621)+.034*exp(-e*3.951))*(1.-.817*(max(_WI_night,WI_GetNight())));
    }else if(((int)_WI_source)==2){
        glow=float3(1.,.539,.199);
        opacity=.12*exp(-e*11.411)+.031*exp(-e*3.878);
    }else{
        glow=float3(1.,.341,.027);
        opacity=(.217*exp(-e*21.62)+.913*exp(-e*147.46)+.039*exp(-e*4.818))*t;
    }
    ALBEDO=glow;
    ALPHA=wig_strength*opacity*(1.-smoothstep(.716,.986,e));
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
    o.f0=wig_strength;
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
    
    wig_strength=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
