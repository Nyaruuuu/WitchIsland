// Built from House/H/Materials/halo.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/H_halo_s11"
{
    Properties
    {
        _WI_style ("style", Float) = 0.0
        _WI_on ("on", Float) = 1.0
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
float _WI_style;
float _WI_on;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_gain;


void WI_GVertex(){
    float3 v=MODELVIEW_MATRIX[3].xyz;
    float d=length(v);
    wig_gain=smoothstep(.36,((int)_WI_style)==3?2.616:1.34,d);
    float3 dir=normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz);
    if(((int)_WI_style)==3)wig_gain*=smoothstep(.078,.611,dir.z);
    if(((int)_WI_style)==4)wig_gain*=smoothstep(.191,.591,dir.x);
    v+=normalize(-v)*.117;
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(v+float3(VERTEX.xy,0.),1.));
}
void WI_GFragment(){
    float2 p=(UV-.5)*2.;
    float r=dot(p,p);
    float tw=.948+.059*sin(TIME*8.367+MODEL_MATRIX[3].x*11.7);
    float3 b=float3(1.,.352,.068);
    float f=.041*exp(-r*5.)+.247*exp(-r*28.)+.743*exp(-r*212.);
    if(((int)_WI_style)==1||((int)_WI_style)==2){
        b=float3(1.,.563,.186);
        f=.068*exp(-r*5.6)+.291*exp(-r*42.);
    }
    if(((int)_WI_style)==3){
        b=float3(.082,.823,.991);
        f=.064*exp(-r*7.)+.017*exp(-r*4.31);
    }
    if(((int)_WI_style)==4){
        b=float3(1.,.219,.021);
        f=.111*exp(-r*9.)+.026*exp(-r*4.877);
    }
    ALBEDO=b;
    ALPHA=(lerp(_WI_on,_WI_AfterDark,WI_GetNight()*_WI_HasAfterDark))*wig_gain*f*(((int)_WI_style)==0||((int)_WI_style)==4?tw:1.)*(1.-smoothstep(.66,.955,r));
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
    o.f0=wig_gain;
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
    
    wig_gain=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
