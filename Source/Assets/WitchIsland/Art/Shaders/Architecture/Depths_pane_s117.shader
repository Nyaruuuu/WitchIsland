// Built from House/Depths/pane.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Depths_pane_s117"
{
    Properties
    {
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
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
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_wash;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_position;


void WI_GVertex(){wig_position=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;}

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
    float3 a=normalize(CAMERA_POSITION_WORLD-wig_position);
    float k=smoothstep(.48,.936,1.-abs(a.z));
    float fleck=_WI_wash.Sample(WI_trilinear_repeat_sampler,wig_position.xy*.788).r;
    float reflection=smoothstep(.27,.293,a.y+a.x*.613+fleck*.021)*.253;
    
    
    float2 dir=float2(a.x/(.23+abs(a.z)),a.y);
    float3 haze=_WI_wash.Sample(WI_trilinear_repeat_sampler,dir*float2(1.924,3.173)+float2(.141,.65)).rgb;
    float clouds=smoothstep(.425,.727,.661*haze.r+.214*fleck+.125*haze.g);
    float upper=smoothstep(1.994,2.533,wig_position.y-.938*a.y+(fleck-.49)*.103)*step(.0,a.z);
    float3 sky=lerp(float3(.186,.576,1.226),float3(1.338,1.471,1.734),clouds);
    float3 dusk=lerp(float3(.077,.079,.174),float3(.173,.187,.364),clouds)*(.853+.213*fleck);
    float3 jade=float3(.279,.931,.542);
    float3 norm0=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    float offset0=round((wig_position.x-31.59)/10.35)-1.;
    float3 proxy=wig_position-float3(offset0*10.35,0.,0.);
    float3 transmitted=lerp(lerp(jade,sky,upper),dusk,WI_GetNight());
    ALBEDO=rp_pane(transmitted,proxy,norm0,a,29,.97,.186);
    float rim=1.-smoothstep(.31,.674,abs(wig_position.y-2.186));
    ALPHA=clamp(.046+.223*k+(.062+.339*step(.0,a.z))*WI_GetNight()+.02*fleck+reflection*.46+(.018+.063*rim)*(1.-WI_GetNight())+upper*lerp(.761,.211,WI_GetNight()),.0,.923);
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
    NORMAL=normalize(i.viewN)*(!facing && _WI_ExternalTonemap>.5?-1.:1.);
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
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
