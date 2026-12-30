// Built from House/U/window.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_window_s69"
{
    Properties
    {
        [NoScaleOffset] _WI_dust ("dust", 2D) = "white" {}
        _WI_inside ("inside", Float) = 1
        [NoScaleOffset] _WI_courtlight ("courtlight", 2D) = "white" {}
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
Texture2D _WI_dust;
float _WI_inside;
Texture2D _WI_courtlight;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_vn;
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

void WI_GVertex(){
    wig_vn=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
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
    float3 n=normalize(wig_vn);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_wp);
    float fresnel=pow(1.-abs(dot(n,v)),2.);
    float3 ray=reflect(-v,n);
    float3 marks=_WI_dust.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.889).rgb;
    float WI_GLight=smoothstep(.14,.291,ray.y)*(1.-smoothstep(.309,.381,ray.y));
    float3 shade=lerp(float3(.14,.131,.17),float3(.171,.239,.303),marks.r)+float3(.107,.093,.061)*WI_GLight;
    if((_WI_inside>.5)){
        shade=lerp(float3(.023,.011,.014),float3(.163,.083,.041),marks.r*.304+max(0.,ray.y)*.144);
        shade+=float3(.128,.078,.056)*WI_GLight*marks.g;
        float rail=1.-smoothstep(.1,.25,abs(ray.y+.123-.067*ray.x));
        shade+=float3(.053,.038,.033)*rail*(.539+.47*marks.g);
    }else if(abs(wig_wp.z-5.04)<10.322 && CAMERA_POSITION_WORLD.z>-5.32 && CAMERA_POSITION_WORLD.z<15.04){
        float3 q=(WI_Mul(to_room,float4(wig_wp,1.))).xyz;
        shade=lerp(shade,reflection_in_court(q,WI_Mul(((float3x3)(to_room)),ray),1.92),.678);
    }
    int probe=(_WI_inside>.5)?(wig_wp.z>12.?23:22):(wig_wp.z>12.?0:4);
    float3 transmitted=shade*lerp(((float3)(1.)),float3(.138,.275,.462),WI_GetNight());
    ALBEDO=rp_pane(transmitted,wig_wp,n,v,probe,.981,.177);
    ALPHA=clamp(.057+.411*fresnel+.127*smoothstep(.44,.847,marks.g),.04,.496);
    if((_WI_inside>.5))ALPHA=.188+.418*fresnel+.106*marks.b;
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
    o.f0=wig_vn;
    o.f1=wig_wp;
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
    
    wig_vn=i.f0;
    wig_wp=i.f1;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
