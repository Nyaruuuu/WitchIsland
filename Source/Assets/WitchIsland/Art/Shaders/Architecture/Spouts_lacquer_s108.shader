// Built from House/Spouts/lacquer.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Spouts_lacquer_s108"
{
    Properties
    {
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_strata ("strata", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        _WI_bath ("bath", Float) = 0.0
        _WI_artist ("artist", Float) = 0.0
        _WI_furnace ("furnace", Float) = 0.0
        _WI_probe ("probe", Float) = 0.0
        _WI_rope ("rope", Float) = 0.0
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
            Cull Off
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_hammer;
Texture2D _WI_strata;
Texture2D _WI_patina;
float _WI_bath;
float _WI_artist;
float _WI_furnace;
float _WI_probe;
float _WI_rope;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_room;


void WI_GVertex(){
    wig_room=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
}
float sq(float x){return x*x;}

void WI_GFragment(){
    float3 vc=CAMERA_POSITION_WORLD-wig_room;
    float d=length(vc);
    float oblique=abs(dot(normalize(NORMAL),normalize(VIEW)));
    float lip=pow(1.-oblique,3.);
    float3 iron=_WI_hammer.Sample(WI_trilinear_repeat_sampler,UV*float2(2.51,.488)).rgb;
    float3 acid=_WI_patina.Sample(WI_trilinear_repeat_sampler,UV*float2(.716,.325)+iron.bg*.009).rgb;
    float3 soot=_WI_strata.Sample(WI_trilinear_repeat_sampler,UV*float2(1.399,.874)).rgb;
    float oil=smoothstep(.455,.64,acid.r*.624+soot.r*.296+iron.g*.08);
    float streak=smoothstep(.334,.772,iron.b*.618+soot.b*.382);
    float heat=1.-smoothstep(-3.,.56,wig_room.y);
    float3 base=COLOR.rgb;
    base*=.786+.244*soot.r+.174*iron.b+.094*acid.g;
    base=lerp(base,base*float3(1.08,.614,.429),oil*.396);
    base*=1.-heat*(.133+.163*soot.g);
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int index0=wig_room.y< -2.?28:(wig_room.y>4.57?23:10);
    RPSurface rp_m=rp_surface(base,rp_p,rp_n,_WI_rope>.5?RP_CLOTH:RP_IRON);
    base=rp_m.colour*rp_m.cavity;
    float3 pale=float3(.771,.831,.962);
    float3 warm=float3(.969,.719,.477);
    float da=length(wig_room-float3(-30.373,7.95,21.777));
    float db=length(wig_room-float3(-41.21,1.012,1.675));
    float dk=length(wig_room-float3(-41.31,-4.95,2.696));
    float wash=_WI_bath/(1.+sq(db*2.316));
    float high=_WI_artist/(1.+sq(da*2.34));
    float low=_WI_furnace/(1.+sq(dk*.913));
    float diffuse=.414+.623*oblique;
    float fleck=(1.-_WI_rope*.934)*(.376+.437*iron.r)*(.422+.414*streak)*(.188+.787*lip);
    float3 skylight=(.048+.039*streak)*pale+wash*float3(.964,.843,.648)*.59+high*float3(.788,.682,.637)*.391+low*warm*.197;
    
    
    float lamp=_WI_probe*1.029/(1.+sq(d*1.447));
    float3 sheen=lerp(warm,pale,smoothstep(-2.,2.81,wig_room.y+acid.g));
    float3 beam=lamp*sheen;
    float3 coat=base*(skylight+beam)*diffuse+fleck*(skylight*.26+beam*.303);
    float etch=smoothstep(.613,.661,iron.g*.53+soot.g*.47);
    float rim=smoothstep(.761,.828,oblique+.14*(iron.g-.5))*(1.-smoothstep(.832,.944,oblique));
    float3 tint=lerp(float3(.90,.985,1.096),float3(1.114,.969,.864),smoothstep(.25,1.24,heat+oil*.34));
    float openness=rp_clamp(.173+.62*rp_luma(skylight)+.197*lamp);
    
    float mouth=smoothstep(.026,.254,rp_luma(skylight));
    coat+=rp_ibl(rp_m,index0,rp_p,rp_v,openness,lerp(.179,.641,mouth),lerp(.267,.518,mouth));
    ALBEDO=coat*tint*(1.-.092*etch)+(.014*rim+.014*lip)*sheen*lamp;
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
    o.f0=wig_room;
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
    
    wig_room=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
