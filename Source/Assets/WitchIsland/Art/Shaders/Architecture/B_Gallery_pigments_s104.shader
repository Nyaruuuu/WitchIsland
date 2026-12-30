// Built from House/B/Gallery/pigments.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Gallery_pigments_s104"
{
    Properties
    {
        _WI_kind ("kind", Float) = 0
        _WI_feet ("feet", Vector) = (0.0,30.0,0.0,0)
        [NoScaleOffset] _WI_chisel ("chisel", 2D) = "white" {}
        [NoScaleOffset] _WI_streak ("streak", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_silt ("silt", 2D) = "white" {}
        [NoScaleOffset] _WI_dregs ("dregs", 2D) = "white" {}
        [NoScaleOffset] _WI_cloud ("cloud", 2D) = "white" {}
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
        [NoScaleOffset] _WI_strata ("strata", 2D) = "white" {}
        [NoScaleOffset] _WI_umbra ("umbra", 2D) = "white" {}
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
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
float _WI_kind;
float3 _WI_feet;
Texture2D _WI_chisel;
Texture2D _WI_streak;
Texture2D _WI_patina;
Texture2D _WI_hammer;
Texture2D _WI_silt;
Texture2D _WI_dregs;
Texture2D _WI_cloud;
Texture2D _WI_cinder;
Texture2D _WI_strata;
Texture2D _WI_umbra;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;


void WI_GVertex(){
    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz+float3(23.621,5.76,12.805);
    wig_wn=WI_Mul(((float3x3)(MODEL_MATRIX)),NORMAL);
}
float sqr(float a){return a*a;}
float band(float x,float k){return 1./(1.+sqr(x/k));}
float peak(float v){return clamp(v,0.,1.);}

static const int rp_basement[18]={
    RP_STONE,RP_SLATE,RP_STONE,RP_LIME,RP_WOOD,RP_IRON,RP_STEEL,
    RP_BRONZE,RP_BRASS,RP_GILT,RP_PAINT,RP_CLOTH,RP_PAPER,RP_CHINA,
    RP_WET,RP_GLASS,RP_PAINT,RP_WATER};
void WI_GFragment(){
    float3 n=normalize(wig_wn);
    float3 v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 r=reflect(-v,n);
    float edge=pow(1.-peak(dot(VIEW,NORMAL)),3.);
    float3 base=COLOR.rgb;
    float3 bloom=((float3)(0.));
    float rough=.903;
    float mirror=0.;
    float spec=.152;
    float mask=1.;
    float h=wig_wp.y;
    float3 wiTimber=wig_wp+WI_LeafDelta; float3 closedNormal=WI_LeafInverse(n); float2 wall=abs(closedNormal.x)>abs(closedNormal.z)?float2(-wiTimber.z,wiTimber.y):wiTimber.xy;
    if(abs(closedNormal.y)>.682)wall=wiTimber.xz;
    float3 air=_WI_cloud.Sample(WI_trilinear_repeat_sampler,wall*float2(.263,.351)).rgb;
    float3 wear=_WI_dregs.Sample(WI_trilinear_repeat_sampler,wall*float2(.496,.477)+air.bg*.028).rgb;
    float3 chips=_WI_strata.Sample(WI_trilinear_repeat_sampler,wall*.72+air.rg*.026).rgb;
    float west=(1.-smoothstep(-11.,-2.66,wig_wp.x));
    float north=(1.-west)*smoothstep(.3,3.,-wig_wp.z);
    float wet=(1.-smoothstep(.16,.909,h+air.r*.32))*smoothstep(.24,.676,air.g*.782+wear.r*.281);
    if(((int)_WI_kind)==0||((int)_WI_kind)==1||((int)_WI_kind)==2){
        float3 grain=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.838,.861)).rgb;
        float3 pores=_WI_cinder.Sample(WI_trilinear_repeat_sampler,wall*.94).rgb;
        float carved=clamp(.988+.683*(grain.r-.481)+.541*(air.r-.492)+.193*(grain.b-.513)+.28*(chips.r-.377),.42,1.612);
        float seams=.774+grain.g*.392;
        base*=carved*seams;
        float veins=smoothstep(.561,.684,grain.g*.606+air.r*.281+chips.g*.174);
        base+=base*veins*.158;
        float black=peak(1.61*wear.r+.76*chips.b-1.128);
        base*=1.-.321*black;
        if(((int)_WI_kind)==1){
            float3 flood=_WI_silt.Sample(WI_trilinear_repeat_sampler,wall*float2(.69,.627)).rgb;
            base*=.75+.359*flood.r+.377*(flood.b-.36);
            float scratches=smoothstep(.499,.629,chips.b*.384+flood.g*.367+air.b*.256);
            base*=.88+.25*scratches+.29*(chips.r-.521);
            base+=float3(.029,.024,.019)*smoothstep(.58,.69,wear.g*.38+pores.b*.62);
            float sheen=peak(.177+.57*flood.g-.32*grain.b+west*.135);
            bloom+=float3(.056,.047,.036)*(.232+.717*sheen)*edge;
            float wetEdge=smoothstep(.478,.667,air.r*.396+wear.g*.21+flood.r*.421)*(.32+.61*west);
            bloom+=float3(.024,.026,.018)*wetEdge*(.19+.531*edge+.427*band(r.y-.231,.06));
            rough=.708-.067*wetEdge+.241*grain.g-.191*sheen;
            spec=.246+.163*sheen;
        }else{
            
            
            float film=smoothstep(.419,.712,.356*wear.r+.231*air.r+.248*wear.g+.18*pores.g);
            float fleck=smoothstep(.475,.654,.511*chips.b+.153*wear.g+.336*pores.r);
            float grit=clamp(.942+.561*(chips.r-.42)+.369*(chips.b-.501)+.227*(chips.g-.46),.521,1.322);
            float age=((int)_WI_kind)==2?.375:1.;
            float moss=peak(west*.86+north*1.13)*age;
            float tide=peak(wet+.437*film);
            float vein=smoothstep(.547,.669,air.g*.302+chips.r*.098+wear.g*.201+pores.b*.389+.074*tide);
            base*=lerp(1.,grit,.756*age);
            base*=1.-.097*film*age;
            base*=lerp(((float3)(1.)),float3(.507,.763,.433),moss*vein);
            base+=float3(.043,.046,.034)*fleck*(.14+film*.68)*age;
            base+=float3(.031,.044,.009)*moss*smoothstep(.481,.76,pores.g)*vein;
            float runoff=smoothstep(.262,.644,wear.b*.697+chips.b*.236+.173*pores.r);
            base*=1.-.23*tide*runoff*age-.126*moss*peak(1.96*wear.b-.591);
            if(wig_wp.z>3.49&&wig_wp.x> -3.4&&wig_wp.x<1.73){
                float2 side=float2(wig_wp.x,wig_wp.z);
                float2 t0=(side-float2(-2.46,5.454));
                float2 t1=(side-float2(1.16,8.267));
                float2 t2=(side-float2(-2.46,13.46));
                float soot=exp(-2.925*min(dot(t0,t0),min(dot(t1,t1),dot(t2,t2))));
                base*=1.-.466*soot*smoothstep(1.92,2.781,h)*(.39+.98*pores.g);
            }
            float damp=.615*wet+.186*peak(1.56*air.g+wear.r-.784);
            float stain=peak((west*.782+north*.669)*(.37+smoothstep(.312,.651,air.g+.087*pores.r))*(.837+.261*wear.r));
            base=lerp(base,base*float3(.638,.935,.667),stain);
            base=lerp(base,base*float3(.716,.739,.688),damp);
            float cover=smoothstep(.383,.796,wear.g*.653+chips.g*.524);
            base*=1.-.246*cover;
            mask*=1.-.43*(1.-smoothstep(.0,.499,h+pores.b*.093));
            if(((int)_WI_kind)==2){
                base*=1.024+.27*(grain.b-.498);
                bloom+=float3(.021,.017,.009)*edge;
                rough=.725;
                spec=.218;
            }
        }
    }else if(((int)_WI_kind)==3){
        base*=1.231+.521*air.r;
        rough=1.;
        spec=.004;
    }else if(((int)_WI_kind)==4){
        float3 grain=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.523,.932)).rgb;
        float3 scar=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.634,.881)).rgb;
        float3 micro=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.776,2.703)).rgb;
        float lightgrain=.239*(micro.r-.5)+.972*(grain.r-.5)+.379*(grain.g-.482);
        base*=clamp(1.024+1.431*lightgrain+.253*(air.r-.458),.41,1.656);
        base*=1.-.198*scar.r;
        float polish=band(r.y-.591-.16*(grain.g-.5),.103)+.373*edge;
        bloom+=float3(.042,.027,.024)*polish*(.26+grain.r*.394+.367*peak(n.y));
        base+=float3(.032,.018,.008)*sqr(peak(1.95*grain.b-.86));
        rough=.649+.151*scar.g-.228*(micro.b-.49);
        spec=.417;
    }else if(((int)_WI_kind)>=5&&((int)_WI_kind)<=10){
        float3 dent=_WI_hammer.Sample(WI_trilinear_repeat_sampler,wall*1.114+UV*.198).rgb;
        float3 pits=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,wall*.741+UV*.294).rgb;
        float brass=((int)_WI_kind)==8?1.:0.;
        bool enamel=((int)_WI_kind)==10;
        float spot=peak(.275*(dent.r-.46)+.403*(wear.r-.5)+.274*(chips.r-.398)+.473);
        base*=.513+.941*spot;
        float tarnish=smoothstep(.54,.882,pits.r*.52+chips.g*.43+wear.r*.327);
        if(enamel)base=lerp(base,float3(.117,.051,.019),tarnish*.674);
        if(((int)_WI_kind)==7||((int)_WI_kind)==5)base=lerp(base,base*float3(1.682,.758,.511),(.28+.72*tarnish)*spot);
        float shift=.172*(dent.r-.487)+.055*(wear.b-.473);
        float wiGL_line=band(r.y-.446+shift,.084)+.627*band(r.z+.241-shift,.063);
        float glint=pow(peak(dot(r,normalize(float3(-.396,.777,-.473)))),19.);
        float3 hue=lerp(float3(.119,.108,.096),float3(.271,.158,.063),brass);
        bloom+=hue*(.073+.406*edge+.491*wiGL_line+glint)*(.317+.591*spot)*(enamel?.374:1.)*(1.-.477*tarnish);
        rough=.521-.173*brass+.224*(pits.g-.508)+.131*tarnish;
        mirror=enamel?.19:.576+.116*brass;
        spec=.487;
    }else if(((int)_WI_kind)==11){
        base*=.808+.417*air.r+.326*(wear.r-.51);
    }else if(((int)_WI_kind)==13){
        base*=.899+.266*wear.r;
        rough=.39;
        spec=.49;
    }else if(((int)_WI_kind)==14){
        float3 slab=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,wall*float2(.839,.848)).rgb;
        float3 vein=_WI_silt.Sample(WI_trilinear_repeat_sampler,wall*float2(.644,.88)+air.rb*.023).rgb;
        float3 wear2=_WI_cinder.Sample(WI_trilinear_repeat_sampler,wall*.989).rgb;
        base*=.977+.433*(slab.r-.482)+.759*(air.r-.477)+.284*(vein.r-.438);
        float ridge=peak(1.526*slab.g+.44*wear2.r-.827);
        base*=lerp(float3(.823,.871,.908),float3(1.116,1.148,1.173),ridge);
        base+=float3(.012,.011,.009)*peak(n.y)*peak(3.92*wear2.b-1.77);
        bloom+=float3(.026,.033,.042)*(.939*edge+.537*band(r.y-.519,.13))*peak(.48+n.y);
        spec=.27;
        rough=.701+.115*air.r;
    }else if(((int)_WI_kind)==15){
        bloom=base*float3(4.619,3.671,2.981)*(.92+.253*air.r);
        if(length(wig_wp-float3(16.557,7.778,10.316))<.54)bloom=base*float3(.021,.022,.028);
        base*=.022;
    }else if(((int)_WI_kind)==16){
        bloom=float3(4.671,1.509,.231)*(.972+.12*sin(TIME*8.811+wig_wp.x*3.1));
        base*=.06;
    }else if(((int)_WI_kind)==17){
        float3 ripple=_WI_cloud.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*1.519+TIME*float2(.006,-.009)).rgb;
        bloom+=float3(.041,.047,.059)*(.287+edge+.715*band(r.y-.49+.096*ripple.g,.079));
        rough=.19;spec=.71;
    }
    if(h<.041&&n.y>.382){
        float3 field=_WI_umbra.Sample(WI_trilinear_clamp_sampler,(float2(wig_wp.x,-wig_wp.z)+float2(20.,27.))/float2(40.,32.)).rgb;
        mask*=.176+.824*dot(field,float3(.262,.392,.346));
    }
    if(n.y>.34&&(((int)_WI_kind)<5||((int)_WI_kind)==9||((int)_WI_kind)==14)){
        float3 shadow=wig_wp-WI_FootValue;
        float f0=length(shadow.xz);
        mask*=1.-(1.-smoothstep(.0,.87,abs(shadow.y)))*(.56*exp(-sqr(f0/.245))+.172*exp(-sqr(f0/.445)));
    }
    
    float under=smoothstep(14.21,16.11,wig_wp.x)*smoothstep(5.97,6.69,h)*smoothstep(9.257,10.159,wig_wp.z);
    if(((int)_WI_kind)<4)base*=1.-under*.494;
    float range0=length(CAMERA_POSITION_WORLD+float3(23.621,5.76,12.805)-wig_wp);
    float haze=smoothstep(4.6,19.5,range0)*.087;
    float3 mist=lerp(float3(.039,.037,.051),float3(.042,.062,.051),west);
    
    
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int rp_id=rp_basement[((int)_WI_kind)];
    bool rp_active=!(((int)_WI_kind)==15||((int)_WI_kind)==16);
    RPSurface rp_m=WI_LeafSubstrate(base,rp_p,rp_n,rp_id,((int)_WI_kind)==4);
    if(((int)_WI_kind)==4)rp_m=rp_boards(rp_m,base,rp_p,rp_n,UV);
    float rp_vis=rp_clamp(mask);
    float3 rp_extra=((float3)(0.));
    if(rp_active){
        if(rp_id==RP_STONE||rp_id==RP_SLATE||rp_id==RP_WET){
            float4 damp_grain=rp_field(RP_STONE,(rp_p+WI_LeafDelta).xz*.184+(rp_p+WI_LeafDelta).y*.123);
            float damp0=(1.-smoothstep(.046,.913,h+.162*damp_grain.a))*smoothstep(-.486,.473,damp_grain.a);
            rp_m.coat+=.297*damp0;
            rp_m.rough*=1.-.398*damp0;
            rp_m.colour*=lerp(((float3)(1.)),float3(.814,.889,.904),damp0);
        }
        NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
        base=rp_m.colour;
        rough=lerp(rough,rp_m.rough,lerp(.482,.354,rp_m.metal));
        mirror=lerp(mirror,rp_m.metal,.286);
        mask*=rp_m.cavity;
        int rp_region=26;
        float3 rp_local=rp_p;

        rp_extra=.41*rp_focus(rp_m,rp_region,rp_p,rp_v,rp_vis)+rp_ibl(rp_m,rp_region,rp_local,rp_v,rp_vis,.754,.811);
        float well=smoothstep(1.61,4.592,h);
        float3 lower=lerp(float3(.028,.046,.062),float3(.054,.067,.091),well);
        rp_extra+=base*lower*mask*(.272+.728*rp_clamp(.317+rp_n.y))*(1.-haze);
        rp_extra*=1.-haze*.53;
    }
    AO=(0.655+.136*rp_vis)*rp_m.cavity;
    AO_LIGHT_AFFECT=.149;
    ALBEDO=(base*mask*(1.-haze))*float3(.914,.935,.962);
    EMISSION=(bloom*mask+mist*haze)*0.872;
    ROUGHNESS=clamp(rough,.123,1.);
    METALLIC=mirror;
    SPECULAR=spec;
    EMISSION+=rp_extra;
}
void WI_GLight(){
    float cosine=dot(LIGHT,NORMAL);
    
    
    if(cosine>-.176 && ATTENUATION>0.){
        float diffuse=peak((cosine+.176)*.869);
        float banded=.106*smoothstep(.023,.098,diffuse)+.162*smoothstep(.279,.396,diffuse)+.132*smoothstep(.673,.816,diffuse);
        float lit=diffuse*.608+banded;
        float3 radiance=LIGHT_COLOR*ATTENUATION*(1./UNITY_PI);
        DIFFUSE_LIGHT+=radiance*lit*(1.-METALLIC*.72);
        if(ROUGHNESS<.826&&cosine>.0&&ATTENUATION>.0008){
            float gloss=peak(dot(NORMAL,normalize(LIGHT+VIEW)));
            float shine=pow(gloss,lerp(146.,14.,ROUGHNESS));
            float d0=1.-peak(dot(NORMAL,VIEW));
            float fres=d0*d0*d0;
            float3 f0=lerp(((float3)(.016+.045*fres)),ALBEDO*.353+((float3)(.036)),METALLIC);
            SPECULAR_LIGHT+=radiance*f0*(1.0-ROUGHNESS)*max(0.,cosine)*(.723*shine+.411*smoothstep(.46,.67,shine))*(2.07+METALLIC*4.07);
        }
    }
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p+float3(23.621,5.76,12.805);
    
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

#define WI_CUSTOM_DIRECT
#define WI_LIVE_LAMPS
#define WI_B_SHADOWS
#define WI_TORCH_SHADOW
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
    WI_ReceiveContact();
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=WI_Mul(PROJECTION_MATRIX,float4(o.viewPos,1));
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_wp;
    o.f1=wig_wn;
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
    WI_ReceiveContact();
    wig_wp=i.f0;
    wig_wn=i.f1;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
