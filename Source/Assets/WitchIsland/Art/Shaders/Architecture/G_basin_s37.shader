// Built from House/G/Materials/basin.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/G_basin_s37"
{
    Properties
    {
        [NoScaleOffset] _WI_rill ("rill", 2D) = "white" {}
        [NoScaleOffset] _WI_slate ("slate", 2D) = "white" {}
        [NoScaleOffset] _WI_courtlight ("courtlight", 2D) = "white" {}
        _WI_pool_radius ("pool_radius", Float) = 1.16
        _WI_count ("count", Float) = 0.0
        [HideInInspector] _WI_ripple_0 ("ripple 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_1 ("ripple 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_2 ("ripple 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_3 ("ripple 3", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_4 ("ripple 4", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_5 ("ripple 5", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_6 ("ripple 6", Vector) = (0,0,0,0)
        [HideInInspector] _WI_ripple_7 ("ripple 7", Vector) = (0,0,0,0)
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
        [NoScaleOffset] _WI_Lamps ("Architectural lamps", 2D) = "black" {}
        [NoScaleOffset] _WI_CastAtlas ("Baked static shadows", 2D) = "white" {}
        [HideInInspector] _WI_LayerMask ("Source layers", Float) = 1
        [HideInInspector] _WI_LightPage ("Lamp lookup offset", Float) = 0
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
Texture2D _WI_rill;
Texture2D _WI_slate;
Texture2D _WI_courtlight;
float _WI_pool_radius;
float _WI_count;
float4 _WI_ripple_0,_WI_ripple_1,_WI_ripple_2,_WI_ripple_3,_WI_ripple_4,_WI_ripple_5,_WI_ripple_6,_WI_ripple_7;
static const float2 wiArray_ripple[8]={(float2)_WI_ripple_0,(float2)_WI_ripple_1,(float2)_WI_ripple_2,(float2)_WI_ripple_3,(float2)_WI_ripple_4,(float2)_WI_ripple_5,(float2)_WI_ripple_6,(float2)_WI_ripple_7};
float _WI_AfterDark,_WI_HasAfterDark;

static float2 wig_location;
static float3 wig_wp;


static const float4x4 to_level=float4x4(float4(-1.0000000000,0.,-0.0000000000,0.),float4(0.,1.,0.,0.),float4(0.0000000000,0.,-1.0000000000,0.),float4(-28.2200000000,0.,7.0550000000,1.));
static const float4x4 to_room=float4x4(float4(-1.0000000000,0.,0.0000000000,0.),float4(0.,1.,0.,0.),float4(-0.0000000000,0.,-1.0000000000,0.),float4(-28.2200000000,0.,7.0550000000,1.));

float3 reflection_in_court(float3 pos,float3 ray,float blur){
    float3 span=lerp(float3(-10.26,.01,-7.79),float3(10.26,12.86,12.20),step(((float3)(0.)),ray));
    float3 delta=(span-pos)/(ray+((float3)(.000002)));
    float d=min(delta.x,min(delta.y,delta.z));
    float3 r=pos+ray*clamp(d,.15,29.)-float3(0.,3.82,0.);
    float3 u=abs(r);
    float2 side;
    float2 pix;
    if(u.x>u.y && u.x>u.z){
        side=r.x>0.?((float2)(0.)):float2(1.,0.);
        pix=float2(sign(r.x)*r.z,-r.y)/u.x;
    }else if(u.z>u.y){
        side=r.z>0.?float2(1.,1.):float2(2.,1.);
        pix=float2(-sign(r.z)*r.x,-r.y)/u.z;
    }else{
        side=r.y>0.?float2(2.,0.):float2(0.,1.);
        pix=float2(-r.x,sign(r.y)*r.z)/max(.001,u.y);
    }
    float2 st=(side+.5+pix*.466258)/float2(3.,2.);
    return _WI_courtlight.SampleLevel(WI_trilinear_clamp_sampler,st,blur).rgb;
}

void WI_GVertex(){ wig_location=VERTEX.xz;wig_wp=VERTEX; }

void WI_GFragment(){
    float t=TIME;
    float2 x=wig_location;
    float rad=length(x);
    float2 a0=_WI_rill.Sample(WI_trilinear_repeat_sampler,x*.385+float2(.022,.016)*t).xy*2.-1.;
    float2 a1=_WI_rill.Sample(WI_trilinear_repeat_sampler,x.yx*float2(.697,.74)+float2(-.021,.038)*t).yx*2.-1.;
    float froth=0.;
    float ring=0.;
    float2 deviation=((float2)(0.));
    for(int i=0;i<((int)_WI_count);i++){
        float2 d=x-wiArray_ripple[i];
        float s=length(d)+.0001;
        float theta=(d.x+a0.x*.018)/(s+.021);
        float phase=s*103.-t*10.23+float(i)*22.82+dot(a0,a1)*1.147+theta*.858+sin(theta*6.+a1.y*1.213)*.339;
        float w=1.-smoothstep(.02,.417,s);
        deviation+=d/s*(.123*sin(phase)*w+.18*sin(phase*.65)*pow(w,6.));
        froth+=1.-smoothstep(.009,.058+a0.x*.019,s);
        ring+=smoothstep(.727,1.,cos(phase))*w*w*(.236+.756*smoothstep(-.071,.259,a1.x+.206*theta));
    }
    float bank=1.-smoothstep(.0,.13,_WI_pool_radius-rad);
    float wiGL_line=1.-smoothstep(.0,.013+a1.y*.017,_WI_pool_radius-rad);
    ring+=.773*wiGL_line;
    float2 ripples=rp_field(RP_WATER,x*.327+t*float2(.021,.062)).rg;
    float2 normal_map=(a0*.061+a1*.041)+deviation+ripples*.087;
    float f=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
    float3 view_ws=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz;
    float3 ray=reflect(-view_ws,normalize(float3(normal_map.x,1.,normal_map.y)));
    float3 image=reflection_in_court(wig_wp,ray,1.219+abs(a1.x)*.57);
    NORMAL=normalize((WI_Mul((WI_Mul(VIEW_MATRIX,to_level)),float4(normalize(float3(normal_map.x,1.,normal_map.y)),0.))).xyz);
    float spark=smoothstep(.77,.83,_WI_slate.Sample(WI_trilinear_repeat_sampler,x*.85+a0*.009-t*.013).g);
    float stars=smoothstep(.447,.572,a1.x)*smoothstep(.34,.56,a0.y);
    float shaft=1.-smoothstep(.125,.389,rad);
    float film=_WI_slate.Sample(WI_trilinear_repeat_sampler,x*.71+normal_map*.097).b;
    float3 pool=lerp(float3(.011,.057,.057),float3(.077,.157,.113),.24+film*.612);
    pool=lerp(pool,float3(.036,.074,.031),bank*.78);
    float2 bed=x+(a0*.037+a1*.015);
    float3 tile=_WI_slate.Sample(WI_trilinear_repeat_sampler,bed*.72).rgb;
    float glitter=pow(clamp(1.-abs(a0.x+a1.y*.887),0.,1.),15.);
    float caustic=glitter*smoothstep(.167,.594,a0.y-.17*a1.x);
    float4 pool_wave=_WI_rose_sheet.Sample(WI_trilinear_repeat_aniso4_sampler,float3((bed+.033*a0)*.439+TIME*float2(.013,-.009),19.));
    caustic=.41*caustic+.86*smoothstep(.328,.84,pool_wave.r+.69*pool_wave.b);
    pool+=float3(.037,.104,.107)*caustic*(1.-shaft);
    pool*=.857+.436*(tile.g-.47)+.28*(tile.b-.41);
    ALBEDO=pool*(1.-.56*shaft)*(.71+film*.341);
    METALLIC=.366+.32*f;
    SPECULAR=.643;
    ROUGHNESS=.067+bank*.067;
    float bubbles=.145*froth+.078*ring+spark*.043+.312*stars+.088*caustic;
    float sheen=.19+f*.653;
    float rim=1.-smoothstep(.271,.573,rad);
    float channel=clamp(1.-dot(-normalize(x),normalize(ray.xz)),0.,1.);
    sheen*=.55+.45*channel;
    float shelter=1.-max(.82*rim,.88*bank);
    EMISSION=(pool*.162+float3(.624,.918,.97)*bubbles+float3(.014,.028,.036)*f)+image*float3(.815,.931,.839)*sheen*shelter;
    ALBEDO*=1.-sheen*.875;
    
    
    IRRADIANCE=float4(lerp(float3(.301,.383,.464),float3(.114,.237,.478),WI_GetNight()),1.);
    float3 eye_ray=WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VERTEX);
    float eye_depth=(WI_Mul(to_room,float4(INV_VIEW_MATRIX[3].xyz,1.))).z;
    float covered=clamp((eye_depth-12.27)/max(.0001,-eye_ray.z),0.,1.);
    float depth_inside=length(VERTEX)*(1.-covered);
    FOG=float4(lerp(float3(.14129,.22494,.21121),float3(.011,.048,.112),WI_GetNight()),1.-exp(-depth_inside*.00229));
    EMISSION*=lerp(((float3)(1.)),float3(.061,.137,.458),WI_GetNight());
    ALBEDO*=lerp(((float3)(1.)),float3(.303,.481,.9),WI_GetNight());
    float3 dir_ws=normalize(WI_Mul(((float3x3)(to_level)),ray));
    float3 canopy=rp_radiance(4,dir_ws,1.17+bank);
    float sparkle=smoothstep(.217,.741,ripples.y+.471*ring);
    EMISSION+=canopy*(.026+.164*f)*shelter*(1.-.724*WI_GetNight());
    EMISSION+=lerp(float3(.103,.168,.171),float3(.018,.031,.070),WI_GetNight())*(sparkle+.57*froth)*(.19+.541*f);
}

#define WI_SUN_SLOT 0
#include "../LampField.cginc"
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
    float2 f0:TEXCOORD5;
    float3 f1:TEXCOORD6;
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
    o.f0=wig_location;
    o.f1=wig_wp;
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
    
    wig_location=i.f0;
    wig_wp=i.f1;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
