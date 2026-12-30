// Built from House/U/beam.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_beam_s72"
{
    Properties
    {
        _WI_picture ("picture", Float) = 0.0
        _WI_source ("source", Vector) = (0,0,0,0)
        _WI_endpoint ("endpoint", Vector) = (0,0,0,0)
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Front
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha One
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#define WI_ART_DEPTH
#include "../Coordinates.cginc"
float _WI_picture;
float3 _WI_source;
float3 _WI_endpoint;

float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;


void WI_GVertex(){
    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
}
void WI_GFragment(){
    float3 q=CAMERA_POSITION_WORLD;
    float4 pt=WI_ArtPoint(SCREEN_UV);
    float3 view_ray=wig_wp-q;
    float3 d=normalize(view_ray)*min(length(view_ray),length(pt.xyz/max(.00001,pt.w)));
    float power=0.;
    float3 gap=_WI_endpoint-_WI_source;
    float skip=frac(52.982*frac(dot(FRAGCOORD.xy,float2(.06711,.005837))));
    for(int j=0;j<18;j++){
        float3 sample0=q+d*((float(j)+skip)/18.)-_WI_source;
        float u=sample0.x/gap.x;
        float2 offset=(sample0.yz-gap.yz*u)/(float2(1.298,2.306)*max(0.,u)+.036);
        float shape=1.-smoothstep(.63,1.,max(abs(offset.x),abs(offset.y)));
        power+=shape*(1.-smoothstep(.911,1.,u))*smoothstep(.0,.129,u)/(.26+u);
    }
    ALBEDO=float3(.746,.748,.883);
    ALPHA=min(.138,power*length(d)*.000662)*_WI_picture*(.923+.073*sin(floor(TIME*16.)*4.653));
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
    o.f0=wig_wp;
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
    
    wig_wp=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
