// Built from House/M/Materials/glass.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/M_glass_s44"
{
    Properties
    {
        [NoScaleOffset] _WI_stains ("stains", 2D) = "white" {}
        _WI_variant ("variant", Float) = 0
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
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_stains;
float _WI_variant;
float _WI_night;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(-43.3820000000,0.,-12.9230000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(-12.9230000000,0.,43.3820000000,1.));

void WI_GVertex(){wig_wp=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;}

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
    float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.95);
    float3 v=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz;
    float3 wiTimber=wig_wp+(WI_Mul(to_room,float4(WI_LeafDelta,0.))).xyz; float2 uv=((int)_WI_variant)==0?float2(-wiTimber.z,wiTimber.x+wiTimber.y):float2(wiTimber.x-wiTimber.z,wiTimber.y);
    float3 cloudy=_WI_stains.Sample(WI_trilinear_repeat_sampler,uv*.674).rgb;
    float fine=_WI_stains.Sample(WI_trilinear_repeat_sampler,uv*3.072+cloudy.r*.031).g;
    float score=smoothstep(.677,.853,fine)*.282+smoothstep(.481,.704,cloudy.r)*.461;
    float reflective=0.;
    float3 hue=float3(.281,.459,.744);
    float opacity=.08;
    if(((int)_WI_variant)==2){
        float2 q=abs(UV-.5);
        float edge=pow(max(q.x,q.y)*2.,5.);
        float glare=uv.x*.619+uv.y*.747+v.z*.703+v.y;
        reflective=.76*(1.-smoothstep(.0,.29,abs(frac(glare)-.51)))+.19*(1.-smoothstep(.0,.057,abs(frac(glare)-.799)));
        opacity=.177+.077*score+.38*rim+edge*.167+reflective*.119;
        hue=float3(.024,.022,.027)+float3(.056,.072,.112)*reflective+float3(.042,.027,.014)*score;
    }else{
        opacity=(((int)_WI_variant)==0?.247:.377)+.249*rim+score*.361;
        hue=lerp(float3(.184,.369,.769),float3(.594,.816,1.294),score);
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    float3 transmitted=hue*lerp(((float3)(1.)),float3(.143,.194,.26),(max(_WI_night,WI_GetNight())));
    ALBEDO=rp_pane(transmitted,rp_p,rp_n,rp_v,9,.95,.166);
    ALPHA=clamp(opacity,.035,.79);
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
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
