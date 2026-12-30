// Built from House/A/woodlight.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/A_woodlight_s26"
{
    Properties
    {
        [NoScaleOffset] _WI_vitrail ("vitrail", 2D) = "white" {}
        [NoScaleOffset] _WI_fabric ("fabric", 2D) = "white" {}
        [NoScaleOffset] _WI_gel ("gel", 2D) = "white" {}
        [NoScaleOffset] _WI_shadow_map ("shadow_map", 2D) = "white" {}
        _WI_tint ("tint", Vector) = (0,0,0,0)
        _WI_surface_kind ("surface_kind", Float) = 0.0
        _WI_rough ("rough", Float) = 0
        _WI_metal ("metal", Float) = 0
        _WI_luminous ("luminous", Float) = 0
        _WI_velvet ("velvet", Float) = 0
        _WI_variegate ("variegate", Float) = 0
        _WI_arcade ("arcade", Float) = 0
        _WI_corbel ("corbel", Float) = 0
        _WI_lectern ("lectern", Float) = 0
        _WI_stair ("stair", Float) = 0
        _WI_paving ("paving", Float) = 0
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
Texture2D _WI_vitrail;
Texture2D _WI_fabric;
Texture2D _WI_gel;
Texture2D _WI_shadow_map;
float4 _WI_tint;
float _WI_surface_kind;
float _WI_rough;
float _WI_metal;
float _WI_luminous;
float _WI_velvet;
float _WI_variegate;
float _WI_arcade;
float _WI_corbel;
float _WI_lectern;
float _WI_stair;
float _WI_paving;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_local;
static float3 wig_world;
static float3 wig_hue;
static float wig_sunmask;
static float wig_copper;


static const float4x4 to_level=float4x4(float4(0.7071067812,0.,0.7071067812,0.),float4(0.,1.,0.,0.),float4(-0.7071067812,0.,0.7071067812,0.),float4(41.9400000000,0.,-8.9900000000,1.));
static const float4x4 to_room=float4x4(float4(0.7071067812,0.,-0.7071067812,0.),float4(0.,1.,0.,0.),float4(0.7071067812,0.,0.7071067812,0.),float4(-23.2991684401,0.,36.0129483658,1.));

float east_square(float a){return a*a;}
float4 east_slide(float3 p){
        float window_dist=max(0.,7.128-p.z);
        float2 projection=float2(p.x+.185*window_dist,p.y+1.128*window_dist);
        float bay=clamp(floor((projection.x-7.174)/4.584),0.,4.);
        float delta=projection.x-(7.174+bay*4.584+2.292);
        delta=abs(delta)-1.089;
        if(projection.x>25.51)delta=min(abs(projection.x-26.721),abs(projection.x-28.754));
        float rise=max(0.,projection.y-3.04);
        float e=.581-(sqrt(east_square(abs(delta)+.452)+east_square(rise))-.452);
        float fall=min(e,projection.y-1.166);
        float blend=.065+.083*window_dist;
        float2 uv=float2(.5+delta/1.162,1.-(projection.y-1.166)*1.5/1.162);
        float3 gem=_WI_vitrail.SampleLevel(WI_trilinear_repeat_sampler,uv,2.64+.706*window_dist).rgb;
        float3 dye=clamp(.291+gem*4.135,((float3)(.288)),((float3)(1.681)));
        return float4(dye,smoothstep(-blend,blend,fall));
}

float3 east_air(float3 p,float3 eye0,float day){
        
        float distance_eye=distance(eye0,p);
        float3 v=normalize(eye0-p);
        float ink=0.;
        float3 ray=eye0-p;
        
        
        float unresolved=smoothstep(.733,2.218,abs(ray.x-.185*ray.z)/7.);
        for(int it=0;it<7;it++){
            float3 q=p+ray*((float(it)+.5)/7.);
            float dist=7.128-q.z;
            float hh=q.y+1.128*dist;
            float xx=q.x+.185*dist;
            float kx=abs(WI_Mod(xx-7.174,4.584)-2.292);
            float slit=lerp(1.-smoothstep(.23,.726,abs(kx-1.089)),.417,unresolved);
            float span=smoothstep(.05,.38,dist)*(1.-smoothstep(1.824,3.655,dist));
            float m=smoothstep(1.08,1.406,hh)*(1.-smoothstep(3.28,4.148,hh));
            
            float crossing=smoothstep(18.724,19.074,36.01294837+.70710678*(q.z-q.x));
            ink+=crossing*slit*span*m*smoothstep(6.811,7.967,xx)*(1.-smoothstep(28.7,29.87,xx));
        }
        float mist=min(1.,ink*.173*min(distance_eye*.32,1.83))*(1.-.745*abs(v.z));
        return float3(.0037,.00585,.0084)*mist*day*smoothstep(.481,8.557,distance_eye);
}

void WI_GVertex(){
    wig_local=VERTEX;
    UV+=_WI_variegate*(float2((WI_Mul(to_room,MODEL_MATRIX))[0].x,(WI_Mul(to_room,MODEL_MATRIX))[0].z)*float2(2.31,2.62));
    wig_world=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.0))).xyz;
}

void WI_GFragment(){
    float3 n=normalize((WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(NORMAL,0.0))).xyz);
    float below=1.-smoothstep(-5.61,-.663,wig_world.y);
    float r=length(wig_world.xz);
    float top=smoothstep(.55,.99,n.y);
    float circle=1.0-smoothstep(9.2,12.45,r);
    float high=smoothstep(2.90,4.2,wig_world.y);
    float above=smoothstep(8.0,14.5,wig_world.y);
    float low=1.0-smoothstep(0.25,1.04,wig_world.y);
    float contact=_WI_shadow_map.Sample(WI_trilinear_clamp_sampler,wig_world.xz/36.0+((float2)(.5))).r;
    float ao=lerp(1.0,contact,low*(.58+.42*top));
    float indirect=1.0-(1.0-high)*(1.0-circle)*.20;
    float3 dye=_WI_fabric.Sample(WI_trilinear_repeat_aniso4_sampler,UV).rgb*_WI_tint.rgb;
    float3 albedo=dye;
    
    float sx=dot(wig_world.xz,float2(.92387953,.38268343));
    float sy=wig_world.y-dot(wig_world.xz,float2(-.38268343,.92387953))*.445228685;
    float3 beam=_WI_gel.Sample(WI_trilinear_clamp_sampler,float2(.5+sx/32.,(sy+5.)/16.)).rgb;
    wig_hue=lerp(beam*1.19,float3(.77,.72,.91),.36);
    wig_sunmask=0.06+0.94*smoothstep(.01,.27,dot(beam,float3(.276,.539,.185)));
    wig_sunmask*=1.-above;
    
    albedo*=lerp(float3(.87,.84,.91),((float3)(1.)),top*.63+high*.34);
    albedo*=lerp(1.,.54,above)*lerp(1.,indirect,.39);
    
    float slope=0.;
    float reveal=0.;
    if((_WI_corbel>.5)) {
        slope=smoothstep(.76,.824,n.y)*(1.-smoothstep(.854,.932,n.y))*smoothstep(1.,1.16,wig_world.y);
        slope*=1.-smoothstep(3.25,3.36,wig_world.y);
        reveal=clamp((3.235-wig_world.y)*.488,0.,1.);
        albedo*=lerp(1.,.51+.49*reveal,slope);
    }
    if((_WI_paving>.5)) {
        
        float dais=smoothstep(1.32,1.38,wig_world.y)*(1.-smoothstep(1.40,1.49,wig_world.y));
        float pavement=1.-smoothstep(.38,.51,wig_world.y);
        float across=smoothstep(.27,1.97,abs(sx));
        float wash=.31*wig_sunmask+.69*across;
        float3 skylight=lerp(float3(.39,.495,.795),float3(1.16,1.,.85),wash);
        float joint=1.-smoothstep(1.27,1.56,r);
        albedo*=lerp(((float3)(1.)),skylight*(1.-.245*joint),top*dais);
        float3 floor_light=lerp(float3(.68,.724,.855),float3(1.094,.994,.884),wig_sunmask);
        float base_shade=1.-smoothstep(2.43,3.26,r);
        
        float open_floor=top*pavement*(.12+.52*contact);
        albedo*=lerp(((float3)(1.)),floor_light*(1.-.14*base_shade),open_floor);
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    RPSurface rp_m=WI_LeafSubstrate(albedo,rp_p,rp_n,((int)_WI_surface_kind),((int)_WI_surface_kind)==RP_VARNISH||((int)_WI_surface_kind)==RP_WOOD);
    if(((int)_WI_surface_kind)==RP_VARNISH||((int)_WI_surface_kind)==RP_WOOD)rp_m=rp_boards(rp_m,albedo,rp_p,rp_n,UV);
    albedo=rp_m.colour;
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
    ao*=rp_m.cavity;
    ALBEDO=albedo*ao;
    METALLIC=lerp(_WI_metal,rp_m.metal,.224);
    ROUGHNESS=lerp(_WI_rough,rp_m.rough,lerp(.581,.264,rp_m.metal));
    AO=indirect;
    AO_LIGHT_AFFECT=.48;
    float edge=pow(clamp(1.-dot(VIEW,NORMAL),.0,1.),3.);
    wig_copper=_WI_metal;
    float3 sky=reflect(-normalize((WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,.0))).xyz),n);
    float band=smoothstep(.04,.30,sky.y)*(1.-smoothstep(.47,.83,sky.y));
    float3 reflected=lerp(float3(.49,.30,.23),float3(.56,.61,.88),smoothstep(.23,.41,sky.y));
    float step_light=1.-smoothstep(.84,.998,cos(12.*atan2(sky.x+.00001,sky.z)));
    
    float theta=atan2(wig_world.x+.00002,wig_world.z);
    float bay=cos(16.*theta);
    float lower=smoothstep(8.8,12.3,r)*(1.-smoothstep(1.42,3.65,wig_world.y));
    float3 bounce=float3(.43,.184,.112)*lower*(.78+.16*bay);
    bounce+=float3(.25,.12,.15)*slope*reveal;
    bounce+=float3(.22,.21,.282)*high*smoothstep(12.1,15.27,r)*(1.-above)*(.6-.36*cos(12.*theta));
    bounce+=float3(.115,.094,.114)*above;
    
    bounce+=float3(.102,.119,.147)*lower;
    
    bounce+=float3(.243,.247,.323)*_WI_velvet*top*(1.-lower)*(1.-smoothstep(.01,.07,wig_world.y));
    if((_WI_stair>.5)) bounce+=float3(.11,.099,.13)*(1.-high);
    EMISSION=albedo*(ao*(_WI_luminous+bounce*.619)+edge*(.046+_WI_velvet*.088));
    if((_WI_lectern>.5)) {
        float upright=(1.-top)*smoothstep(.395,.68,wig_world.y)*(1.-smoothstep(1.06,1.36,wig_world.y));
        EMISSION+=ao*upright*(.145*dye+float3(.0046,.0023,.0031));
    }
    if(_WI_arcade>.5) {
        
        float q=clamp((wig_world.y-8.369)*.375,.0,1.);
        float rise=(1.35-sqrt(1.8225-1.4*q))/.7;
        float dist=abs(wig_local.x)+2.943*rise*rise;
        float edge_light=1.-smoothstep(2.994,3.822,dist);
        float rim=smoothstep(14.38,15.23,-wig_local.z);
        float fall=smoothstep(3.66,4.15,wig_world.y)*(1.-smoothstep(10.8,11.42,wig_world.y));
        float3 stain=lerp(float3(1.,.681,.445),float3(.432,.69,1.17),smoothstep(4.43,7.1,wig_world.y));
        float facing=.575+.425*smoothstep(.08,.82,abs(dot(n.xz,normalize(wig_world.xz))));
        float cast=fall*edge_light*(.03+.97*rim*rim);
        EMISSION+=stain*cast*(float3(.049,.057,.088)+1.619*albedo)*facing;
    }
    
    float dome=max(0.,sky.y);
    if((_WI_corbel>.5)) {
        float catchlight=.224*reveal*reveal*(.15+.85*dome*dome*dome);
        catchlight*=.93+.022*(sy-wig_world.y);
        EMISSION+=float3(1.,.58,.704)*(.68+4.2*dye)*ao*catchlight*slope;
    }
    if((_WI_lectern>.5)) {
        float wax=top*smoothstep(1.16,1.41,wig_world.y);
        EMISSION+=float3(1.,.73,.76)*ao*wax*(.003+.015*smoothstep(.05,.61,dome));
    }
    
    float polish=smoothstep(.37,.72,_WI_metal);
    float slot=1.-smoothstep(.043,.127,abs(sky.y-.455));
    float glint=1.-smoothstep(.024,.105,abs(sky.y+.39));
    float lamp=pow(max(.0,1.-abs(.447*sky.z+.894*sky.x)),14.);
    EMISSION+=polish*(float3(.46,.45,.388)*slot*(.316+.597*step_light)
        +float3(.117,.085,.046)*glint+float3(.146,.129,.083)*lamp)*ao;
    EMISSION+=ao*band*(.19+.81*step_light)*reflected*((.021+edge*.108)*(1.-_WI_rough)+_WI_metal*.53*_WI_tint.rgb)*(.44+.56*high+.48*circle);
    
    float skirt=smoothstep(8.741,12.23,r)*(1.-smoothstep(2.86,3.876,wig_world.y));
    float side0=smoothstep(-.41,.79,dot(n.xz,-normalize(wig_world.xz+((float2)(.001)))));
    float high_lip=smoothstep(.418,2.632,wig_world.y);
    float rib0=.293+.707*rp_clamp(.48+.911*n.y);
    float3 counterlight=lerp(float3(.359,.153,.064),float3(.146,.241,.518),high_lip);
    float shine0=rp_square(1.-abs(dot(rp_m.normal,rp_v)));
    EMISSION+=ao*skirt*side0*(.095+.327*rib0)*counterlight*(albedo*(.511+1.56*high_lip)+(.016+.111*shine0)*rp_m.coat);
    
    
    
    float aperture=rp_clamp(.28+.72*wig_sunmask);
    float return_view=rp_clamp(.28+.51*top+.39*high);
    float openness=(.56+.44*aperture)*(.496+.504*return_view);
    EMISSION+=rp_ibl(rp_m,11,rp_p,rp_v,ao*openness,.69,.794);
    float3 clerestory=rp_focus(rp_m,11,rp_p,rp_v,ao);
    EMISSION+=clerestory*(.101+clamp(beam*1.736,((float3)(.0)),((float3)(.908))))*(1.-above)*(1.-below);
    float3 stained=beam*(.045+.153*wig_sunmask)*(.336+.664*top);
    
    
    float denom=max(.002,dot(sky.xz,sky.xz));
    float nearwall=dot(wig_world.xz,sky.xz);
    float tglass=(sqrt(max(.0,nearwall*nearwall+denom*(226.9-r*r)))-nearwall)/denom;
    float3 toglass=wig_world+sky*tglass;
    float lane=abs(frac(atan2(toglass.x,toglass.z)*1.909859+.5)-.5)*2.;
    float height0=(toglass.y-7.99)*.251;
    float jamb=1.-smoothstep(.648,.973,lane+.311*rp_square(max(.0,height0)));
    float crown=1.-smoothstep(.684,1.1,abs(height0));
    float3 colour0=lerp(float3(1.,.492,.141),float3(.184,.453,1.),smoothstep(-.58,.147,height0));
    float fresnel=rp_square(1.-rp_clamp(dot(rp_m.normal,rp_v)));
    float sheen0=clamp(.131+rp_m.coat*.561+rp_m.metal*.723+fresnel*.379,.0,1.1);
    float polished=1.-smoothstep(.386,.787,rp_m.rough);
    EMISSION+=colour0*jamb*crown*sheen0*(.011+.101*polished)*ao*(1.-below)*(1.-above)*smoothstep(.03,.19,sky.y);
    EMISSION+=(albedo+.049)*ao*stained*(1.-above)*(1.-below);
    float3 ray_origin=(WI_Mul(to_room,float4(CAMERA_POSITION_WORLD,1.))).xyz;
    float3 span=wig_world-ray_origin;
    float extent=length(span);
    float3 diffuse_air=((float3)(.0));
    for(int r0=0;r0<7;r0++){
        float3 X=ray_origin+span*((float(r0)+.5)/7.);
        float2 uv0=float2(.5+dot(X.xz,float2(.92387953,.38268343))/32.,(X.y+5.-dot(X.xz,float2(-.38268343,.92387953))*.445228685)/16.);
        float inside=(1.-smoothstep(10.6,14.4,length(X.xz)))*smoothstep(.1,2.7,X.y)*(1.-smoothstep(8.,11.3,X.y));
        float3 filter_light=_WI_gel.SampleLevel(WI_trilinear_clamp_sampler,uv0,3.16).rgb;
        diffuse_air+=inside*filter_light*smoothstep(.053,.416,rp_luma(filter_light));
    }
    EMISSION+=diffuse_air*(.00166/7.)*min(22.,extent)*(1.-below);
    float daylight0=1.-WI_GetNight();
    
    
    if(daylight0>.001){
        EMISSION+=east_air(rp_p,CAMERA_POSITION_WORLD,daylight0);
        if(wig_world.z>17.31&&wig_world.y<.12&&top>.25){
            
            
            float run=max(.0,18.929-wig_world.z);
            float through=max(.0,18.745-wig_world.z);
            float far_jamb=abs(wig_world.x+run*(1.185/.815));
            float near_jamb=abs(wig_world.x+through*(1.185/.815));
            float headroom=2.75-wig_world.y-run*(1.128/.576292);
            float boundary=min(headroom,1.114-max(far_jamb,near_jamb));
            float penumbra=.074+run*.167;
            float port=smoothstep(-penumbra,penumbra,boundary)*(1.-smoothstep(.92,1.57,run));
            float3 dir=normalize(float3(.185,1.128,1.));
            float4 slide=east_slide(rp_p);
            float power=slide.a*port*max(.0,dot(dir,rp_m.normal))*daylight0;
            float3 stain0=lerp(((float3)(1.)),slide.rgb,.833);
            float3 glow0=albedo+float3(.062,.047,.042);
            EMISSION+=glow0*float3(6.613,5.116,5.73)*stain0*power*1.12*ao;
        }
    }
    
    IRRADIANCE=float4(float3(0.1451,0.1318,0.1633),1.);
    float3 eye_ray=WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VERTEX);
    float eye_depth=(WI_Mul(to_room,float4(INV_VIEW_MATRIX[3].xyz,1.))).z;
    float covered=clamp((eye_depth-18.867)/max(.0001,-eye_ray.z),0.,1.);
    float depth_inside=length(VERTEX)*(1.-covered);
    FOG=float4(float3(0.11505,0.11505,0.16219),1.-exp(-depth_inside*.00053));
    if(below>.001){
        
        
        float3 pos=(WI_Mul(to_level,float4(wig_world,1.))).xyz;
        float3 normal_world=WI_Mul(((float3x3)(to_level)),n);
        float3 hatch=normalize(float3(-.496,.817,-.384));
        float lift=.14+.57*max(0.,dot(normal_world,hatch));
        float warm=.19+.8*max(0.,dot(normal_world,float3(.758,.316,.518)));
        float3 WI_GLight=float3(.214,.342,.429)*lift+float3(.482,.221,.094)*warm;
        float rim=pow(max(0.,1.-abs(dot(normal_world,normalize(CAMERA_POSITION_WORLD-pos)))),2.3);
        float3 coat=dye*(.091+WI_GLight*1.221)+float3(.22,.194,.169)*_WI_metal*(.11+.74*rim);
        EMISSION=lerp(EMISSION,coat,below);
        IRRADIANCE.rgb*=1.-below;
        ALBEDO*=1.-below*.99;
        wig_sunmask*=1.-below;
        FOG=lerp(FOG,float4(.047,.048,.067,1.-exp(-depth_inside*.0086)),below);
    }
}
void WI_GLight(){
    float ndl=max(0.,dot(NORMAL,LIGHT));
    float face=.74*ndl+.26*smoothstep(.11,.34,ndl);
    float3 tone=(LIGHT_IS_DIRECTIONAL?wig_hue:((float3)(1.0)))*LIGHT_COLOR*ATTENUATION/UNITY_PI;
    float occ=LIGHT_IS_DIRECTIONAL?wig_sunmask:1.;
    DIFFUSE_LIGHT+=tone*face*occ*(1.-.38*wig_copper);
    float3 h=normalize(LIGHT+VIEW);
    float hl=max(0.,dot(NORMAL,h));
    float shine=pow(hl,lerp(165.,9.,ROUGHNESS));
    float art=.67*shine+.33*smoothstep(.45,.62,shine);
    SPECULAR_LIGHT+=tone*occ*art*SPECULAR_AMOUNT*lerp(((float3)(1.)),ALBEDO,wig_copper)*(.10+.87*wig_copper)*(1.-ROUGHNESS)*smoothstep(.0,.22,ndl);
}

#define WI_CUSTOM_DIRECT
#define WI_COURT_SUN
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
    float3 f2:TEXCOORD7;
    float f3:TEXCOORD8;
    float f4:TEXCOORD9;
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
    o.f0=wig_local;
    o.f1=wig_world;
    o.f2=wig_hue;
    o.f3=wig_sunmask;
    o.f4=wig_copper;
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
    
    wig_local=i.f0;
    wig_world=i.f1;
    wig_hue=i.f2;
    wig_sunmask=i.f3;
    wig_copper=i.f4;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
