// Built from House/D/Materials/glass.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/D_glass_s19"
{
    Properties
    {
        [NoScaleOffset] _WI_stains ("stains", 2D) = "white" {}
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        _WI_night ("night", Float) = 0
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "Queue"="Geometry" "RenderType"="Opaque" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Back
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_stains;
Texture2D _WI_grain;
float _WI_night;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_position;


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(13.8400000000,0.,-3.8600000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(3.8600000000,0.,13.8400000000,1.));

void WI_GVertex(){
    wig_position=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
}

float3 rp_pane(float3 rpv_source,float3 rpv_p,float3 rpv_n,float3 rpv_v,int rpv_cell,float rpv_glass,float rpv_fog){
    float2 rpv_uv=float2(rpv_p.x-rpv_p.z*.751,rpv_p.y+.247*rpv_p.z);
    float4 rpv_texture=rp_field(RP_CHINA,rpv_uv*.544);
    float3 rpv_perturb=float3(rpv_texture.r,rpv_texture.g,rpv_texture.a)*(.019+.038*rpv_fog);
    float3 rpv_ray=reflect(-rpv_v,normalize(rpv_n+rpv_perturb));
    float rpv_edge=rp_square(1.-abs(dot(rpv_n,rpv_v)));
    float3 rpv_high=rp_radiance(rpv_cell,rp_box(rpv_cell,rpv_p,rpv_ray,.179+.24*rpv_fog),1.28+1.883*rpv_fog);
    float rpv_f=.086+.337*rpv_edge;
    float3 rpv_clear=rpv_source*(.993-.076*rpv_edge+.082*rpv_texture.a);
    rpv_clear+=rpv_high*rpv_f*(1.-.328*rpv_fog);
    float rpv_shoulder=smoothstep(.243,.86,abs(rpv_ray.y));
    float rpv_border=rpv_edge*(.217+.783*rpv_shoulder);
    float3 rpv_low=lerp(float3(.035,.071,.126),float3(.12,.071,.044),WI_GetNight());
    rpv_clear+=rpv_low*rpv_border*(1.-.52*rpv_fog);
    return lerp(rpv_source,rpv_clear,rpv_glass);
}

void WI_GFragment(){
    float2 v=float2(UV.x,1.-UV.y);
    float2 q=float2(v.x*1.366,v.y);
    float2 lozenge=float2(q.x-q.y,q.x+q.y)/.307;
    float2 id=floor(lozenge+float2(.07,-.07));
    float m=frac(sin(dot(id,float2(7.642,32.231)))*374.79);
    float3 stain=_WI_stains.Sample(WI_trilinear_repeat_sampler,v*float2(1.58,.896)).rgb;
    float3 crest=_WI_grain.Sample(WI_trilinear_repeat_sampler,wig_position.zy*.339).rgb;
    float precip=smoothstep(.566,.754,crest.r*.484+stain.g*.371+stain.r*.34);
    float f=clamp(.44*(v.y+.39)+.119*crest.g,.0,1.);
    float3 glass=lerp(float3(.343,.61,.792),float3(.967,1.384,1.48),f);
    float crack=step(.793,m);
    glass=lerp(glass,float3(.339,.576,.723),.253*crack);
    float lead=1.-smoothstep(.0,.018,min(v.x,1.36-v.x));
    glass*=.984+.287*(m-.516)-.183*precip-.352*lead;
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    float3 transmitted=glass*lerp(float3(.882,1.024,1.112),float3(.068,.108,.207),(max(_WI_night,WI_GetNight())));
    ALBEDO=rp_pane(transmitted,rp_p,rp_n,rp_v,8,1.-lead,.267);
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
    o.f0=wig_position;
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
    
    wig_position=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
