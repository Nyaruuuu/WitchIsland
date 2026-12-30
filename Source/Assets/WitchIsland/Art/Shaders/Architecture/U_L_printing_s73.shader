// Built from House/U/L/Materials/printing.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_L_printing_s73"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0
        [NoScaleOffset] _WI_spines ("spines", 2D) = "white" {}
        [NoScaleOffset] _WI_vellum ("vellum", 2D) = "white" {}
        [NoScaleOffset] _WI_etch ("etch", 2D) = "white" {}
        [NoScaleOffset] _WI_deck ("deck", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_floor_map ("floor_map", 2D) = "white" {}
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
float _WI_stock;
Texture2D _WI_spines;
Texture2D _WI_vellum;
Texture2D _WI_etch;
Texture2D _WI_deck;
Texture2D _WI_nap;
Texture2D _WI_floor_map;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;


float3 paper_tone(float3 c){
    return lerp(c,((float3)(dot(c,float3(.24,.63,.13)))),.147);
}
float3 cool_fill(float3 body,float3 radiance) {
    float3 t=lerp(float3(.069,.076,.107),float3(.029,.037,.067),WI_GetNight());
    return paper_tone(radiance)*.82+body*t;
}

void WI_GVertex(){wig_wp=VERTEX;}

void WI_GFragment(){
    float3 base=COLOR.rgb;
    float2 paper=float2(wig_wp.x+wig_wp.z*.491,wig_wp.y*.919+wig_wp.z*.703);
    float3 ink=_WI_nap.Sample(WI_trilinear_repeat_sampler,paper*1.327).rgb;
    float3 dust=_WI_nap.Sample(WI_trilinear_repeat_sampler,paper*3.537).rgb;
    float m=0., r=.687, s=.183;
    float3 glint=((float3)(0.));
    float shine=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.8);
    if(((int)_WI_stock)<3){
        float3 tooling=((float3)(0.));
        float crease=1.;
        if(((int)_WI_stock)==0){
            tooling=_WI_spines.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.201).rgb;
            float2 at=frac(UV*float2(16.,4.));
            float cx=abs(at.x-.5);
            crease=(1.-.346*smoothstep(.288,.469,cx))*(.796+.211*smoothstep(.04,.202,at.y));
        }else if(((int)_WI_stock)==1){
            tooling=_WI_vellum.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.109).rgb;
        }
        float3 raw=base;
        float wear=smoothstep(.583,.739,ink.g*.715+dust.r*.402);
        base*=1.+(dust.x-.509)*.528+(ink.y-.489)*.57;
        base=lerp(base,float3(.165,.078,.033),.188*wear);
        base*=1.-tooling.y*.531;
        float3 imprint=lerp(float3(.428,.301,.121),float3(.671,.484,.344),clamp(raw.r*7.7,0.,1.));
        float wax=tooling.r*clamp(1.16-wear*.416+.8*(ink.x-.62),.36,1.);
        base=lerp(base,float3(.384,.216,.082),tooling.z*.672);
        float gold=step(.178,raw.r)*step(.091,raw.g)*step(raw.b,.126);
        float3 foil=lerp(imprint,float3(.159,.068,.023),gold);
        base=lerp(base,foil,.839*wax);
        m=wax*.54;
        s=.246+wax*.157;
        r=.661-.266*wax+(ink.y-.5)*.441;
        glint=base*(.046+shine*.272)+wax*float3(.012,.007,.002);
        base*=crease;
    }else if(((int)_WI_stock)==3){
        float lines=.5+.5*sin(UV.x*2850.+sin(UV.y*64.)*.986+ink.b*3.);
        float fine=1.-smoothstep(.00055,.00232,fwidth(UV.x));
        base*=.93+.754*(ink.b-.5)+.689*(dust.y-.493)+fine*(lines-.588)*.436;
        base*=float3(.89,.827,.733);
        r=.871;
        s=.104;
    }else{
        float3 illustration;
        if(((int)_WI_stock)==4){
            illustration=_WI_etch.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
            float2 st=float2(frac(UV.x*2.),UV.y);
            float2 edge=min(st,1.-st);
            float scorch=1.-smoothstep(.005,.059,min(edge.x,edge.y)+.019*(ink.y-.56)+.013*(dust.b-.53));
            illustration*=1.-float3(.37,.616,.759)*scorch;
        }else{illustration=_WI_deck.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;}
        base*=illustration*(.935+(ink.r-.505)*.451+(dust.g-.466)*.282);
        glint=base*.144;
        s=.126;r=.842;
    }
    
    float x=abs(wig_wp.x);
    float row=WI_Mod(wig_wp.y-.532,.557);
    float shelf=step(1.673,x)*step(wig_wp.y,2.787)*step(.501,wig_wp.y);
    float phase=.673+.327*smoothstep(.0,.057,row)-.306*smoothstep(.342,.526,row);
    float desk=1.-smoothstep(.068,.16,abs(wig_wp.y-.868));
    desk*=1.-smoothstep(.468,.661,min(abs(wig_wp.z-1.027),min(abs(wig_wp.z-8.446),abs(wig_wp.z+10.583))));
    float shade=lerp(.745*phase,1.075,desk);
    base*=lerp(1.,shade,max(shelf,desk));
    float recess=.75+.246*smoothstep(.413,1.442,wig_wp.y);
    AO=.685+.248*phase;
    float3 wash=max(((float3)(0.)),base*recess);
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int cover=((int)_WI_stock)==1?RP_GILT:(((int)_WI_stock)==0||((int)_WI_stock)==2?RP_HIDE:RP_PAPER);
    RPSurface rp_m=rp_surface(wash,rp_p,rp_n,cover);
    wash=rp_m.colour;
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
    r=lerp(r,rp_m.rough,.478);
    ALBEDO=paper_tone(wash);
    ROUGHNESS=r;
    SPECULAR=s;
    METALLIC=m;
    float face_top=exp2(-.293*rp_square(wig_wp.y-2.406));
    float side=exp2(-.537*rp_square(abs(wig_wp.x)-1.433))+.48*exp2(-.73*rp_square(abs(wig_wp.x)-6.267));
    float span=exp2(-.226*rp_square(wig_wp.z-6.132))+exp2(-.226*rp_square(wig_wp.z+2.378))+exp2(-.226*rp_square(wig_wp.z+7.978));
    float bounce=(.227+side*span*.993)*face_top*phase;
    glint+=sqrt(wash)*float3(.047,.028,.016)*bounce;
    float gild=pow(rp_clamp(reflect(-rp_v,rp_m.normal).y+.192),4.);
    if(((int)_WI_stock)==1)glint+=float3(.071,.043,.023)*gild*(.416+bounce);
    EMISSION=cool_fill(wash,glint)+rp_ibl(rp_m,24,rp_p,rp_v,shade,.735,((int)_WI_stock)==1?.776:.639);
    EMISSION+=rp_focus(rp_m,24,rp_p,rp_v,shade)*.433;
}

#define WI_SUN_SLOT 1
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
    NORMAL=normalize(i.viewN);
    VIEW=normalize(-i.viewPos);
    UV=i.fields.xy; UV2=i.fields.zw; COLOR=i.tint;
    FRONT_FACING=facing;
    FRAGCOORD=i.clipPos;
    SCREEN_UV=i.clipPos.xy/_ScreenParams.xy;
    ALBEDO=1; ALPHA=1; EMISSION=0; SPECULAR=.5; ROUGHNESS=1; METALLIC=0;
    AO=1; AO_LIGHT_AFFECT=0; DIFFUSE_LIGHT=0; SPECULAR_LIGHT=0;
    FOG=0; IRRADIANCE=0;
    
    wig_wp=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
