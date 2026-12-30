// Built from House/B/Cells/afterglow.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Cells_afterglow_s98"
{
    Properties
    {
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
        _WI_kind ("kind", Float) = 0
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
Texture2D _WI_cinder;
float _WI_kind;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_seed;
static float wig_fade;


void WI_GVertex(){
    wig_seed=MODEL_MATRIX[3].x*3.619+MODEL_MATRIX[3].z*3.782;
    float d=distance(MODEL_MATRIX[3].xyz,CAMERA_POSITION_WORLD);
    wig_fade=smoothstep(.11,.54,d);
    MODELVIEW_MATRIX=WI_Mul(VIEW_MATRIX,float4x4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]));
}
void WI_GFragment(){
    float2 uv=UV-.5;
    float t=TIME;
    float c=.919+.071*sin(wig_seed+t*7.711)+.047*sin(t*13.316-wig_seed*3.);
    float d=length(uv*float2(1.,.86));
    float bright=exp(-14.*d)+.4*exp(-5.692*d)*max(0.,1.-d*2.121);
    float3 col=lerp(float3(.706,.139,.011),float3(1.33,.667,.113),smoothstep(.39,.972,bright));
    if(((int)_WI_kind)==1)col=lerp(float3(.62,.138,.077),float3(1.16,.608,.23),smoothstep(.41,.975,bright));
    float3 glow=col*bright*c*(((int)_WI_kind)==0?.515:(((int)_WI_kind)==1?.692:.257));
    if(((int)_WI_kind)!=2){
        float2 q=float2(uv.x*1.03,-uv.y);
        q.x+=q.y*(sin(t*3.74+wig_seed+q.y*16.)*.091+.037);
        float3 st=_WI_cinder.Sample(WI_trilinear_repeat_sampler,q*float2(2.963,2.28)+float2(wig_seed,-t*.327)).rgb;
        float a=.75*st.y+.25*st.z;
        float w=length((q-float2(0.,.049))*float2(1.9,.963));
        float fire=smoothstep(.562,.674,a+.49-w*4.086);
        float b=(((int)_WI_kind)==1?.161:.453);
        glow+=lerp(float3(.786,.099,.013),float3(1.34,.716,.097),smoothstep(.006,.734,a))*fire*c*b;
        if(((int)_WI_kind)==0){
            float column=smoothstep(.033,.142,q.y)*(1.-smoothstep(.153,.417,q.y))*exp(-20.*abs(q.x));
            glow+=float3(.114,.091,.09)*column*smoothstep(.329,.619,a);
            glow+=float3(.89,.165,.008)*column*1.31*smoothstep(.762,.931,st.r);
        }
    }
    ALBEDO=glow;
    ALPHA=wig_fade*(1.-smoothstep(.37,.492,d));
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
    o.f0=wig_seed;
    o.f1=wig_fade;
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
    
    wig_seed=i.f0;
    wig_fade=i.f1;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
