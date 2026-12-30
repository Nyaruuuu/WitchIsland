// Built from House/G/Materials/weathering.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/G_weathering_s29"
{
    Properties
    {
        _WI_aperture ("aperture", Float) = 0.0
        [NoScaleOffset] _WI_pigment ("pigment", 2D) = "white" {}
        [NoScaleOffset] _WI_cleft ("cleft", 2D) = "white" {}
        [NoScaleOffset] _WI_bark ("bark", 2D) = "white" {}
        [NoScaleOffset] _WI_cloud ("cloud", 2D) = "white" {}
        [NoScaleOffset] _WI_ground ("ground", 2D) = "white" {}
        [NoScaleOffset] _WI_courtlight ("courtlight", 2D) = "white" {}
        _WI_stock ("stock", Float) = 0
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
float _WI_aperture;
Texture2D _WI_pigment;
Texture2D _WI_cleft;
Texture2D _WI_bark;
Texture2D _WI_cloud;
Texture2D _WI_ground;
Texture2D _WI_courtlight;
float _WI_stock;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;
static float3 wig_wn;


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
    wig_wp=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul(WI_Mul(((float3x3)(to_room)),MODEL_NORMAL_MATRIX),NORMAL);
}

void WI_GFragment(){
    float3 base=COLOR.rgb;
    float y=wig_wp.y;
    float rad=length(wig_wp.xz);
    float2 uv=UV;
    float3 bound=_WI_ground.Sample(WI_trilinear_clamp_sampler,wig_wp.xz/25.6+.5).rgb;
    if(((int)_WI_stock)==5 || ((int)_WI_stock)==3 || ((int)_WI_stock)==6){
        uv=wig_wp.xz+float2(.37,1.08)*wig_wp.y;
    }
    float3 coat=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,uv*.552).rgb;
    float3 earth=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*.167).rgb;
    float3 large=_WI_cloud.Sample(WI_trilinear_repeat_sampler,uv*.109+float2(.147,.262)).rgb;
    float v=coat.r-.529;
    float rough=.845;
    float metal=0.;
    float shine=.188;
    float3 low=((float3)(0.));
    float ao=1.;
    if(((int)_WI_stock)==1){ 
        float damp=clamp(.172+large.g*.43+coat.g*.42-y*.047,0.,1.);
        float track=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,uv*float2(.47,.074)).b;
        float oxide=smoothstep(.67,.931,coat.g*.67+large.g*.47+track*.26+coat.r*.116);
        base*=1.+v*1.677+(large.r-.52)*.27+(track-.51)*.337;
        base=lerp(base,base*float3(.395,.555,.374),oxide*(.19+damp));
        base*=float3(.701,.779,.753);
        float3 pock=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,uv*1.146).rgb;
        float stress=smoothstep(.58,.845,coat.g*.587+large.g*.371+pock.g*.238+.068*track);
        base*=1.-.147*stress;
        base*=lerp(float3(.858,.916,.862),((float3)(1.)),smoothstep(5.46,8.87,y));
        base*=1.-.215*(1.-smoothstep(.079,.51,abs(y-5.37)));
        base+=float3(.036,.043,.027)*smoothstep(.84,.89,pock.b*.563+coat.b*.483+large.b*.239);
        base*=lerp(float3(.46,.638,.522),((float3)(1.0)),smoothstep(.7,7.3,y));
        ao*=.64+.36*smoothstep(0.,2.53,y);
    }else if(((int)_WI_stock)==2){ 
        float3 fleck=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,uv*1.979).rgb;
        float islands=1.-smoothstep(.385,.56,large.g*.546+earth.b*.45+v*.29+(coat.g-.48)*.264);
        float beds=1.-smoothstep(.198,.755,abs(rad-2.433)-.56);
        
        float weather=coat.g*.35+fleck.b*.174+earth.g*.243+(1.-bound.b)*.431-islands*.086-beds*.038;
        float fringe=smoothstep(3.22,5.213,rad);
        float grass=1.-smoothstep(.421,.566,weather-.038*fringe);
        float velvet=1.-smoothstep(.404,.465,weather-.026*fringe);
        float3 moss=lerp(float3(.022,.059,.009),float3(.115,.174,.036),pow(coat.r,1.39));
        base=base*(1.0+1.677*v+.641*(fleck.r-.524)+.236*(large.r-.58));
        base*=float3(.597,.609,.656);
        moss*=.78+fleck.b*.428;
        base=lerp(base,moss,grass*.575+.414*velvet);
        base*=lerp(float3(.417,.455,.478),float3(1.01,.992,.979),bound.g);
        float gate=smoothstep(4.074,7.559,wig_wp.z)*(1.-smoothstep(1.782,3.28,abs(wig_wp.x)));
        base*=1.-gate*clamp(.392+(coat.g-.51)*.587+(large.b-.5)*.628,0.,.671);
        float scallop=smoothstep(.402,.72,coat.b*.623+fleck.b*.461+earth.g*.276);
        float speck=smoothstep(.573,.681,fleck.g*.731+coat.g*.313);
        base*=.886+.145*scallop+.099*speck;
        base=lerp(base,base*float3(.499,.622,.393),speck*islands);
        float dapples=smoothstep(.418,.679,.551*earth.b+.263*large.g+.212*coat.r);
        base*=1.-islands*.204;
        base*=1.-fringe*(.064+.271*dapples);
        ao*=.73+.27*smoothstep(1.301,1.697,rad);
        ao*=.75+.25*smoothstep(.033,.779,abs(rad-2.431));
        rough=.74+grass*.211;
        shine=.116;
    }else if(((int)_WI_stock)==3){ 
        float film=smoothstep(.515,.649,coat.g*.641+large.r*.36+coat.b*.23-y*.058+v*.12);
        float3 deposit=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,uv*2.711).rgb;
        float silt=smoothstep(.603,.789,deposit.g*.518+coat.b*.54+deposit.b*.24);
        base*=.76+v*1.148+.236*(coat.b-.52)+.683*(deposit.r-.524);
        base*=1.-.239*silt;
        base=lerp(base,base*float3(.21,.463,.242),film*.412);
        rough=.691;
        shine=.343;
        if(y<.288){base*=float3(.418,.544,.453);rough=.234;}
    }else if(((int)_WI_stock)==4){ 
        
        
        float3 wiTimber=wig_wp+(WI_Mul(to_room,float4(WI_LeafDelta,0.))).xyz; float2 main_ax=float2(wiTimber.x+wiTimber.z*.664,wiTimber.y+.36*wiTimber.z);
        float2 cross_ax=float2(wiTimber.z-wiTimber.x*.76,wiTimber.y-.37*wiTimber.x);
        float3 micro=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,main_ax*2.314+coat.rb*.042).rgb;
        float3 spot=_WI_pigment.Sample(WI_trilinear_repeat_aniso4_sampler,cross_ax*.883+micro.gb*.049).rgb;
        float3 stria=_WI_bark.Sample(WI_trilinear_repeat_sampler,uv*float2(.76,1.381)+.054*spot.rg).rgb;
        float3 thread=_WI_bark.Sample(WI_trilinear_repeat_sampler,float2((main_ax.x-cross_ax.x*.13)*2.07,main_ax.y*.875)+.065*micro.gr).rgb;
        float carving=smoothstep(.58,.76,spot.b*.51+micro.g*.25+stria.g*.236+.29*thread.b);
        float seam=smoothstep(.58,.731,spot.g*.25+micro.b*.64+thread.r*.33);
        float lichens=smoothstep(.878,.965,spot.g*.531+micro.g*.514+earth.b*.233+thread.g*.187+(1.-smoothstep(.22,1.66,y))*.212);
        float flecks=smoothstep(.62,.698,micro.b*.77+spot.b*.31+thread.g*.088);
        base*=clamp(.87+(stria.r-.52)*1.126+(thread.r-.515)*1.097+(.165*carving-.127*seam)+.611*(micro.r-.512),.27,1.799);
        base=lerp(base,base*float3(.546,.877,.31)+float3(.036,.092,.011),lichens*.889);
        base+=float3(.075,.068,.042)*flecks*carving;
        base*=.567+.414*smoothstep(.2,2.94,y);
        low=base*float3(.16,.181,.139);
        shine=.055;
    }else if(((int)_WI_stock)==5){ 
        metal=.418;
        base*=.591+(coat.b-.446)*.429;
        base=lerp(base,float3(.133,.063,.028),smoothstep(.678,.873,coat.g*.568+coat.b*.467)*.54);
        rough=.45+.422*(coat.g-.562);
        shine=.336;
        float spec=pow(1.-max(dot(NORMAL,VIEW),.0),3.);
        low=base*.085+float3(.035,.046,.051)*(.088+max(0.,wig_wn.y)*.429+.981*spec);
        if(wig_wp.x>3.4 && wig_wp.x<6.36 && y<1.2 && abs(wig_wp.z-.71)<1.68){
            float3 rv=reflect(-(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz,normalize(wig_wn));
            low+=reflection_in_court(wig_wp,rv,3.725)*(.041+.144*spec);
        }
    }else if(((int)_WI_stock)==6){
        metal=.708;rough=.311;shine=.61;
        base*=1.+v*.931;
    }else if(((int)_WI_stock)==7){ 
        float3 stria=_WI_bark.Sample(WI_trilinear_repeat_sampler,float2(uv.x*1.287,uv.y*.322)).rgb;
        base*=1.+(stria.b-.54)*.59+(stria.g-.469)*.442;
        rough=.508;shine=.319;
    }else if(((int)_WI_stock)==8){ 
        float3 view_ws=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz;
        float3 r=reflect(-view_ws,normalize(wig_wn));
        float edge=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
        float3 reflected=reflection_in_court(wig_wp,r+float3(coat.r-.52,coat.b-.5,0.)*.008,2.187);
        float pane=frac(uv.x*.811+uv.y*.355);
        float band=smoothstep(.527,.566,pane)*(1.-smoothstep(.661,.705,pane));
        float glint=smoothstep(.728,.736,pane)*(1.-smoothstep(.749,.758,pane));
        base*=.262+.298*band+.141*glint;
        low=float3(.036,.058,.079)+reflected/(1.+reflected*1.561)*(.469+.49*edge);
        low*=.88+.24*coat.r;
        low+=float3(.016,.026,.032)*(band+.48*glint);
        rough=.219;shine=.238;metal=.063;
    }else if(((int)_WI_stock)==9){
        base*=.65+v*1.79+earth.g*.385;
        base=lerp(base,base*float3(.74,.884,.675),smoothstep(.29,.713,coat.g));
        shine=.07;
    }else{
        base*=.805+v*1.123+(coat.b-.495)*.31;
        if(((int)_WI_stock)==10){base*=float3(.601,.636,.699);rough=.724;shine=.161;}
    }
    if(((int)_WI_stock)<4 || ((int)_WI_stock)>8){
        float2 nm=_WI_cleft.Sample(WI_trilinear_repeat_sampler,uv*(((int)_WI_stock)==1?.579:.8)).rg-.5;
        float3 off=abs(wig_wn.y)>.618 ? float3(nm.x,0.,nm.y):float3(nm.x*abs(wig_wn.z),nm.y,nm.x*abs(wig_wn.x));
        NORMAL=normalize(NORMAL+(WI_Mul((WI_Mul(VIEW_MATRIX,to_level)),float4(off,0.))).xyz*.325);
    }
    float periphery=max(smoothstep(5.2,9.34,abs(wig_wp.x)),max(smoothstep(4.19,7.96,-wig_wp.z),smoothstep(5.2,10.46,wig_wp.z)));
    ao*=1.-.391*periphery*(1.-smoothstep(1.08,6.64,y));
    ao*=1.-.268*(1.-smoothstep(.0,.255,y))*float(((int)_WI_stock)==4 || ((int)_WI_stock)==5 || ((int)_WI_stock)==0);
    if(((int)_WI_stock)==2 || ((int)_WI_stock)==9){
        base*=bound.r;
        ao*=lerp(.603,1.,bound.r);
    }else if(((int)_WI_stock)==3){
        base*=.863+.132*smoothstep(.179,.324,y);
    }else if(((int)_WI_stock)==1 || ((int)_WI_stock)==0){
        float along=max(abs(wig_wp.x),1.0);
        float alcove=1.-smoothstep(1.31,3.33,along);
        base*=1.-alcove*.29*(1.-smoothstep(4.98,6.68,y))*smoothstep(3.99,5.34,y);
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int profile=RP_STONE;
    if(((int)_WI_stock)==2)profile=RP_SLATE;
    if(((int)_WI_stock)==3)profile=rad<2.26?RP_WET:RP_LIME;
    if(((int)_WI_stock)==4)profile=RP_BARK;
    if(((int)_WI_stock)==5)profile=RP_IRON;
    if(((int)_WI_stock)==6)profile=RP_BRASS;
    if(((int)_WI_stock)==7)profile=RP_VARNISH;
    if(((int)_WI_stock)==8)profile=RP_GLASS;
    if(((int)_WI_stock)==9)profile=RP_SOIL;
    if(((int)_WI_stock)==10)profile=RP_SLATE;
    RPSurface face=WI_LeafSurface(base,rp_p,rp_n,profile);
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),face.normal));
    base=face.colour;
    AO=ao*face.cavity;
    AO_LIGHT_AFFECT=.31;
    rough=lerp(rough,face.rough,lerp(.603,.281,face.metal));
    metal=lerp(metal,face.metal,.219);
    ALBEDO=max(((float3)(.001)),base);
    float portal=smoothstep(8.42,12.026,wig_wp.z)*(1.-smoothstep(.94,2.746,abs(wig_wp.x)));
    if(((int)_WI_stock)==7||((int)_WI_stock)==6){
        low+=base*float3(.227,.154,.095)*portal*(1.-smoothstep(2.41,3.89,y));
    }
    if(((int)_WI_stock)==2){
        low+=float3(.065,.042,.022)*portal*(.046+.954*_WI_aperture)*(.36+.83*coat.g)*(.433+.567*bound.r);
    }
    EMISSION=low*float3(.923,.941,.954);
    
    float pool_bounce=exp2(-.173*rad*rad)*(1.-rp_clamp(wig_wn.y));
    EMISSION+=base*ao*float3(.039,.082,.089)*pool_bounce;
    ROUGHNESS=rough;
    SPECULAR=shine;
    METALLIC=metal;
    
    
    IRRADIANCE=float4(lerp(float3(.291,.371,.471),float3(.112,.238,.481),WI_GetNight()),1.);
    float3 eye_ray=WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VERTEX);
    float eye_depth=(WI_Mul(to_room,float4(INV_VIEW_MATRIX[3].xyz,1.))).z;
    float covered=clamp((eye_depth-12.27)/max(.0001,-eye_ray.z),0.,1.);
    float depth_inside=length(VERTEX)*(1.-covered);
    FOG=float4(lerp(float3(.14129,.22494,.21121),float3(.011,.048,.112),WI_GetNight()),1.-exp(-depth_inside*.00229));
    EMISSION*=lerp(((float3)(1.)),float3(.061,.137,.458),WI_GetNight());
    ALBEDO*=lerp(((float3)(1.)),float3(.303,.481,.9),WI_GetNight());
    float well=exp2(-.068*rad*rad);
    float open_sky=smoothstep(-.6,.56,wig_wn.y+.13);
    float edge_light=well*(.28+.72*open_sky);
    float3 sky_key=lerp(float3(.082,.083,.049),float3(.017,.028,.059),WI_GetNight());
    EMISSION+=base*sky_key*ao*edge_light;
    EMISSION+=rp_ibl(face,4,rp_p,rp_v,ao,.481,.595);
    if(((int)_WI_stock)==3 && rad<2.26){
        float bounce=smoothstep(.12,.558,face.fleck+.256*coat.g);
        float wiGL_line=pow(1.-rp_clamp(dot(rp_n,rp_v)),2.);
        float4 water_light=_WI_rose_sheet.Sample(WI_trilinear_repeat_aniso4_sampler,float3(wig_wp.xz*.431+wig_wp.y*.179+float2(.013,-.009)*TIME,19.));
        float blink=smoothstep(.28,.812,water_light.g+.47*water_light.r);
        EMISSION+=float3(.025,.058,.067)*blink*ao*(1.-WI_GetNight()*.96)*(.33+.67*pool_bounce);
        EMISSION+=float3(.006,.014,.018)*(1.-.92*WI_GetNight())*(.417+.583*wiGL_line)*(.35+.77*bounce)*ao;
        float silver=rp_clamp(dot(rp_n,normalize(float3(-.747,.649,.35))));
        EMISSION+=sqrt(max(base,((float3)(0.))))*float3(.053,.078,.089)*(.26+.74*silver)*(.31+.69*wiGL_line)*ao*(1.-.922*WI_GetNight());
        float edge=smoothstep(.14,.811,dot(rp_n,normalize(float3(.47,.749,.213))));
        float rim=rp_square(1.-rp_clamp(dot(rp_n,rp_v)));
        float peak=rp_clamp(.193+.31*y+.697*rim);
        float3 stone=lerp(float3(.833,.739,.443),float3(.29,.591,1.),WI_GetNight());
        EMISSION+=stone*(.019+.179*base)*(1.-.943*WI_GetNight())*ao*peak*(.231+.763*edge)*(.61+.39*blink);

    }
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
