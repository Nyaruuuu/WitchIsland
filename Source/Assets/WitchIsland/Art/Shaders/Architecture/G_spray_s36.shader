// Built from House/G/Materials/spray.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/G_spray_s36"
{
    Properties
    {
        [NoScaleOffset] _WI_rill ("rill", 2D) = "white" {}
        _WI_pearl ("pearl", Float) = 0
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
Texture2D _WI_rill;
float _WI_pearl;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;
static float wig_bubble;


void WI_GVertex(){
    wig_wp=VERTEX;
    wig_bubble=1.;
    if((_WI_pearl>.5)){
        float q=frac(TIME*(2.+UV.x*3.)+UV.x*313.);
        VERTEX.y+=UV.y*(4.0*q*(1.-q)-.842);
        VERTEX.x+=.038*(q-.5)*sin(UV.x*362.);
        VERTEX.z+=.038*(q-.5)*cos(UV.x*362.);
        wig_bubble=sin(q*3.14159);
    }else{
        float w=1.-abs(UV.y*2.-1.);
        VERTEX.xz+=float2(.0047,.0033)*w*sin(TIME*10.0+wig_wp.x*3.71+wig_wp.y*27.);
    }
}
void WI_GFragment(){
    float f=1.-abs(dot(NORMAL,VIEW));
    float2 uv=float2(wig_wp.x*2.35+wig_wp.z*3.86+UV.x*.22,wig_wp.y*.317+TIME*.877-UV.y*.077);
    float r=_WI_rill.Sample(WI_trilinear_repeat_sampler,uv).r;
    float bands=smoothstep(.014,.57,r)*.283+f*f*.531;
    float shard=pow(max(0.,1.-abs(r-.61)*3.6),5.);
    float fresh=_WI_rill.Sample(WI_trilinear_repeat_sampler,float2(wig_wp.y*1.326+TIME*.969+uv.x*.472,uv.x*.447)).r;
    float broken=smoothstep(.15,.641,fresh);
    float3 col=lerp(float3(.06,.225,.198),float3(.697,.921,.947),clamp(bands+smoothstep(.554,.87,r)*.39,.0,1.));
    ALBEDO=(_WI_pearl>.5)?float3(.953,1.068,1.068)*(.512+.53*UV.x):col+float3(.426,.524,.479)*shard;
    float crest=smoothstep(.187,.991,abs(dot(NORMAL,VIEW)));
    float pendant=shard*broken*(.22+.78*crest);
    ALBEDO+=float3(.243,.323,.361)*(pendant+bands*.278);
    ALBEDO*=lerp(((float3)(1.)),float3(.043,.118,.389),WI_GetNight());
    ALPHA=(_WI_pearl>.5)?wig_bubble*.924:clamp(.052+bands*.237+(.239*shard+.187*smoothstep(.655,.98,r))*broken,0.,.599);
    
    ALPHA*=smoothstep(.071,.547,length(VERTEX));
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
    float f1:TEXCOORD6;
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
    o.f1=wig_bubble;
    return o;
}
float4 WI_Frag(WI_Interpolators i,bool facing:SV_IsFrontFace) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    WI_Matrices();
    VERTEX=i.viewPos;
    NORMAL=normalize(i.viewN)*(!facing && _WI_ExternalTonemap>.5?-1.:1.);
    VIEW=normalize(-i.viewPos);
    UV=i.fields.xy; UV2=i.fields.zw; COLOR=i.tint;
    FRONT_FACING=facing;
    FRAGCOORD=i.clipPos;
    SCREEN_UV=i.clipPos.xy/_ScreenParams.xy;
    ALBEDO=1; ALPHA=1; EMISSION=0; SPECULAR=.5; ROUGHNESS=1; METALLIC=0;
    AO=1; AO_LIGHT_AFFECT=0; DIFFUSE_LIGHT=0; SPECULAR_LIGHT=0;
    FOG=0; IRRADIANCE=0;
    
    wig_wp=i.f0;
    wig_bubble=i.f1;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
