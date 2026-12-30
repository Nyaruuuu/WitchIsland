// Built from House/W/Materials/corona.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/W_corona_s61"
{
    Properties
    {
        _WI_late ("late", Float) = 0.0
        _WI_bar_length ("bar_length", Float) = 1.0
        _WI_bar_axis ("bar_axis", Vector) = (1.0,0.0,0.0,0)
        _WI_warm ("warm", Float) = 1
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
#define WI_BATH
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
float _WI_late;
float _WI_bar_length;
float3 _WI_bar_axis;
float _WI_warm;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_falloff;


static const float4x4 to_level=float4x4(float4(-1.0000000000,0.,-0.0000000000,0.),float4(0.,1.,0.,0.),float4(0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));
static const float4x4 to_room=float4x4(float4(-1.0000000000,0.,0.0000000000,0.),float4(0.,1.,0.,0.),float4(-0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));

void WI_GVertex(){
    float3 rel=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
    float dist=length(rel);
    float3 a=WI_Mul(((float3x3)((WI_Mul(VIEW_MATRIX,to_level)))),_WI_bar_axis);
    float3 cross_axis=normalize(cross(a,normalize(-rel)+float3(.0001,.0002,.0001)));
    float3 dir=normalize(cross(normalize(-rel),cross_axis));
    float width=length(cross(a,normalize(-rel)));
    wig_falloff=smoothstep(.173,.842,dist)*(.45+.55*width);
    float3 at=rel+min(.192,dist*.19)*normalize(-rel)+VERTEX.x*_WI_bar_length*(dir*.406+a*.594)+VERTEX.y*cross_axis;
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(at,1.));
}
void WI_GFragment(){
    float2 q=(UV-.5)*2.;
    float r=max(0.,abs(q.x)-.334);
    float v=dot(q,q);
    float f=r*r*2.527+q.y*q.y;
    float g=.116*exp(-5.8*v)+.26*exp(-27.14*f)+.29*exp(-167.4*f);
    float fade=1.-smoothstep(.686,1.,v);
    ALBEDO=(_WI_warm>.5)?float3(1.,.906,.734):float3(.873,.936,1.);
    ALPHA=g*fade*wig_falloff*((_WI_warm>.5)?.903:.461)*(1.-((_WI_warm>.5)?.408:.811)*(max(_WI_late,WI_GetNight())));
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
    o.f0=wig_falloff;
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
    
    wig_falloff=i.f0;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
