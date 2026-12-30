// Built from House/D/Materials/mist.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/D_mist_s22"
{
    Properties
    {
        [NoScaleOffset] _WI_plume ("plume", 2D) = "white" {}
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
            Blend SrcAlpha OneMinusSrcAlpha
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_plume;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_amount;


void WI_GVertex(){
    float3 q=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
    wig_amount=smoothstep(.23,1.,length(q));
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(q+float3(VERTEX.xy,0.),1.));
}
void WI_GFragment(){
    float reach=1.-UV.y;
    float2 offset=float2(.146*sin(6.81*reach+TIME*2.3),TIME*.287);
    float3 a=_WI_plume.Sample(WI_trilinear_repeat_sampler,UV*float2(.673,.467)+offset).rgb;
    float d=(UV.x-.5+.11*sin(TIME*2.488+reach*7.3)+.39*(a.x-.5))/(.057+.221*reach);
    float wave=exp(-d*d)*smoothstep(.0,.082,reach)*(1.-smoothstep(.11,1.,reach));
    ALBEDO=float3(.854,.773,.676);
    ALPHA=wig_amount*.249*wave*smoothstep(.4,.691,a.g*.74+a.b*.34);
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
    o.f0=wig_amount;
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
    
    wig_amount=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
