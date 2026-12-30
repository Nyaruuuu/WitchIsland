// Built from House/B/Ward/pigments.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Ward_pigments_s86"
{
    Properties
    {
        [HideInInspector] _WI_home_space_0 ("home_space 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_1 ("home_space 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_2 ("home_space 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_3 ("home_space 3", Vector) = (0,0,0,0)
        _WI_kind ("kind", Float) = 0
        _WI_body ("body", Vector) = (0,0,0,0)
        _WI_wells ("wells", Vector) = (0,0,0,0)
        _WI_grille_angles_a ("grille_angles_a", Vector) = (0.0,0.0,0.0,0.0)
        _WI_grille_angles_b ("grille_angles_b", Vector) = (0.0,0.0,0.0,0)
        _WI_pitch ("pitch", Float) = 3.592
        _WI_span ("span", Float) = 3.346
        _WI_shift ("shift", Float) = 0.338
        [NoScaleOffset] _WI_chisel ("chisel", 2D) = "white" {}
        [NoScaleOffset] _WI_streak ("streak", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_silt ("silt", 2D) = "white" {}
        [NoScaleOffset] _WI_dregs ("dregs", 2D) = "white" {}
        [NoScaleOffset] _WI_cloud ("cloud", 2D) = "white" {}
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
        [NoScaleOffset] _WI_fresco ("fresco", 2D) = "white" {}
        [NoScaleOffset] _WI_coil ("coil", 2D) = "white" {}
        [NoScaleOffset] _WI_strata ("strata", 2D) = "white" {}
        [NoScaleOffset] _WI_umbra ("umbra", 2D) = "white" {}
        _WI_feet ("feet", Vector) = (0.0,50.0,0.0,0)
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
float4 _WI_WardA, _WI_WardB;
float4 _WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3;
float _WI_kind;
float4 _WI_body;
float4 _WI_wells;
float4 _WI_grille_angles_a;
float3 _WI_grille_angles_b;
float _WI_pitch;
float _WI_span;
float _WI_shift;
Texture2D _WI_chisel;
Texture2D _WI_streak;
Texture2D _WI_patina;
Texture2D _WI_hammer;
Texture2D _WI_silt;
Texture2D _WI_dregs;
Texture2D _WI_cloud;
Texture2D _WI_cinder;
Texture2D _WI_fresco;
Texture2D _WI_coil;
Texture2D _WI_strata;
Texture2D _WI_umbra;
float3 _WI_feet;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;
static float3 wig_raw_pos;


void WI_GVertex(){
    wig_raw_pos=VERTEX;
    wig_wp=(WI_Mul((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul(((float3x3)((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)))),NORMAL);
}
float sqr(float a){return a*a;}
float band(float t,float w){return 1./(1.+sqr(t/w));}
float peak(float t){return clamp(t,0.,1.);}

float3 chart(float2 st){return _WI_umbra.Sample(WI_trilinear_clamp_sampler,st/float2(2304.,2048.)).rgb;}
float3 on_wall(float3 p, float3 n, float row, float u, float d){
    float3 wiTone=((float3)(1.));
    bool valid=true;
    if(-p.x>_WI_body.y-.056){
        float wall=0.;
        float a=0.;
        if(abs(n.x)>.69){
            if(d>_WI_body.z-_WI_body.y-.065){wall=2.;a=_WI_span*.5+u;}
            else if(d<.068){a=_WI_span*.5-u;}
            else{valid=false;}
        }else if(abs(n.z)>.69&&abs(u)>_WI_span*.5-.071){
            if(u<0.){wall=1.;a=d;}else{wall=3.;a=_WI_body.z-_WI_body.y-d;}
        }else{valid=false;}
        if(valid)wiTone=chart(float2(608.+234.*wall+57.*max(0.,a),362.+row*188.+min(2.98,p.y)*57.));
    }else if(abs(n.x)>.701&&abs(abs(p.x)-_WI_body.x)<.044&&p.y<2.74){
        if(valid)wiTone=chart(float2(608.+54.*(14.75+p.z*sign(p.x)),8.+176.*step(0.,p.x)+p.y*54.));
    }
    return wiTone;
}

static const int rp_basement[32]={
    RP_WET,RP_STONE,RP_SLATE,RP_SOIL,RP_LIME,RP_WOOD,RP_STAVE,
    RP_VARNISH,RP_PAINT,RP_HIDE,RP_IRON,RP_STEEL,RP_BRASS,RP_WATER,
    RP_PAINT,RP_PAINT,RP_STONE,RP_LIME,RP_TILE,RP_IRON,RP_BRONZE,
    RP_CHINA,RP_GLASS,RP_GLASS,RP_CHINA,RP_PAINT,RP_CLOTH,RP_CLOTH,
    RP_VELVET,RP_CLOTH,RP_PAPER,RP_LEAF};

float grille_light(float3 receiver,int bay,float lateral){
    float3 from=float3(.349,1.919,-1.681);
    float3 axis=float3(-1.323,.0,.1355);
    float a=bay<4?(WI_HasRoomPose()?_WI_WardA:_WI_grille_angles_a)[clamp(bay,0,3)]:(WI_HasRoomPose()?_WI_WardB.xyz:_WI_grille_angles_b)[clamp(bay-4,0,2)];
    float3 face=float3(cos(a),.0,-sin(a));
    float3 side=float3(sin(a),.0,cos(a));
    float3 start=from-axis;
    float3 delta=float3(receiver.x,receiver.y,lateral)-from;
    float den=dot(face,delta);
    if(abs(den)<.0001)return 1.;
    float t=(-.071-dot(face,start))/den;
    if(t<=.0||t>=1.)return 1.;
    float3 through=start+t*delta;
    float2 center=float2(-.4735-dot(through,side),1.137-through.y);
    if(abs(center.x)>.634||abs(center.y)>1.22)return 1.;
    int3 dims=WI_Size3(_WI_rose_depths);
    if(dims.z<=WI_Size2(_WI_rose_sources).y-40)return 1.;
    float2 pix=(.5+center/2.48)*((float2)(dims.xy));
    float softness=1.58+4.788*(1.-t);
    float clear=0.;
    for(int i=0;i<16;i++){
        float leaf=rk_depth(((int2)(floor(pix+softness*rk_disc[i]))),dims.z-1);
        clear+=smoothstep(1.47,1.86,leaf);
    }
    return clear/16.;
}
void WI_GFragment(){
    float3 n=normalize(wig_wn);
    float3 view=normalize((WI_Mul((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz);
    float3 r=reflect(-view,n);
    float nv=peak(dot(VIEW,NORMAL));
    float edge=pow(1.-nv,3.);
    float3 base=COLOR.rgb;
    float3 bloom=((float3)(0.));
    float rough=.858;
    float mirror=0.;
    float spec=.179;
    float mask=1.;
    float direct_mask=1.;
    float h=wig_wp.y;
    float ax=abs(wig_wp.x);
    float y=-wig_wp.z;
    float d=-wig_wp.x-_WI_body.y;
    float room=smoothstep(-.334,.018,d);
    float eye_in=smoothstep(_WI_body.x+.09,_WI_body.y+1.16,-(WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(CAMERA_POSITION_WORLD,1.))).xyz.x);
    float row=clamp(floor(y/_WI_pitch+.5)+3.,0.,6.);
    float u=y-(row-3.)*_WI_pitch;
    float3x3 toBay=(float3x3)float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3);
    float3 wiTimber=wig_wp+mul(WI_LeafDelta,toBay);
    float3 closedNormal=mul(WI_LeafInverse(mul(toBay,n)),toBay);
    float2 wall_uv=abs(closedNormal.x)>abs(closedNormal.z)?float2(-wiTimber.z,wiTimber.y):wiTimber.xy;
    if(abs(closedNormal.y)>.66){wall_uv=wiTimber.xz;}
    if(smoothstep(-.334,.018,-wiTimber.x-_WI_body.y)>.82){wall_uv+=float2(.724,.483)*clamp(floor(-wiTimber.z/_WI_pitch+.5)+3.,0.,6.);}
    float2 v=UV;
    float3 air=_WI_cloud.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.246,.357)).rgb;
    float3 wear=_WI_dregs.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.48,.568)+.033*air.rb).rgb;
    float3 fleck0=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,wall_uv*float2(.591,.587)+air.bg*.021).rgb;
    wear.g=wear.g*.081+fleck0.g*.38+fleck0.r*.362;
    float2 ab=clamp((UV2-((float2)(.101)))/.798,((float2)(0.)),((float2)(1.)));
    if(false||false||((int)_WI_kind)==16||((int)_WI_kind)==17){
        bool cold=false||((int)_WI_kind)==17;
        bool trim=((int)_WI_kind)==16||((int)_WI_kind)==17;
        float3 rock=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.882,.897)).rgb;
        float3 tiny=_WI_cinder.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.986,.966)).rgb;
        float small=rock.b-.5;
        float smoothshade=clamp(.949+.642*(rock.r-.471)+.504*(air.r-.5)+.196*small,.511,1.43);
        float mineral=smoothstep(.394,.87,air.g*.64+rock.g*.36);
        float wash=smoothstep(.356,.699,air.b*.567+tiny.b*.433);
        float salt=.54*smoothstep(.51,.654,wear.r)*wash+.46*wear.g;
        float drops=wear.b*(.496+pow(1.-smoothstep(.0,.851,h),2.));
        float grime=smoothstep(.0,.573+air.r*.253,h);
        rough=.814+.071*grime-.142*salt+.069*small;
        spec=.231+.155*(1.-grime);
        base*=smoothshade*(1.-.073*salt-.08*drops);
        float3 vis=on_wall(wig_wp,n,row,u,d);
        mask=trim?.976:(.263+.737*vis.r*vis.r)*(.57+.43*vis.g);
        if(cold){
            float lateral=abs(n.x)>.71?_WI_span*.5-abs(u):min(d,_WI_body.z-_WI_body.y-d);
            float corner=smoothstep(.0,.483,max(0.,lateral));
            float stain=smoothstep(.452,.661,wear.r*.34+air.r*.56+tiny.g*.178);
            float leak=1.-smoothstep(.05,.755,lateral)+.82*smoothstep(2.04,2.95,h);
            if(!trim){
                base*=.642+.358*corner;
                base*=1.-clamp(stain*leak*.194,.0,.556);
                base*=lerp(float3(.74,.69,.81),((float3)(1.)),grime);
                base*=lerp(float3(1.063,1.016,1.07),float3(.389,.391,.471),smoothstep(1.744,2.998,h));
                base+=float3(.017,.028,.043)*smoothstep(.558,.732,.43*tiny.r+.24*air.r+.35*wear.g);
            }else{
                base*=lerp(float3(.899,.853,1.046),float3(1.233,1.171,1.227),mineral);
                rough=.727;
                
                float tool=.584*fleck0.r+.256*rock.r+.16*tiny.b;
                float mottled=smoothstep(.416,.659,.571*air.r+.28*rock.g+.207*wear.r);
                float etched=smoothstep(.505,.687,tool)*(.306+.694*mottled);
                base*=.878+.234*mottled-.236*(1.-smoothstep(.224,.425,tool));
                base+=float3(.145,.113,.19)*etched;
                base*=1.-.11*smoothstep(.563,.593,wear.r)*smoothstep(.34,.739,fleck0.g);
                bloom+=float3(.021,.015,.038)*etched*smoothstep(-.33,-.11,d);
            }
            bloom+=float3(.0025,.002,.0082)*(.4+grime*.6);
            float aperture=exp(-sqr((u-_WI_shift)*1.277)-sqr((h-.935)*.822)-sqr(d*5.2));
            bloom+=float3(.023,.015,.051)*aperture*(.392+tiny.g);
            if(trim){
                float lip=smoothstep(-.367,-.124,d)*(1.-smoothstep(-.041,.027,d));
                float sheen=lip*(.51+.49*eye_in)*(1.-smoothstep(1.68,2.669,h));
                bloom+=float3(.077,.054,.136)*sheen*(.23+.601*air.r);
            }
        }else{
            
            float rise=smoothstep(.87,2.49,h);
            float rot=wear.g*.099+tiny.b*.191+air.r*.213+air.g*.327+.094*rock.g+.103*fleck0.g+.07*fleck0.r;
            float moss=smoothstep(.479,.637,rot+.057*rise+.047*(1.-grime))*(trim?.217:1.);
            float spill=smoothstep(.449,.588,.572*wear.r+.212*air.b+.25*tiny.r);
            float stained=smoothstep(.506,.648,.458*wear.r+.34*air.r+.26*wear.g+.139*wear.b);
            base*=lerp(float3(1.077,.971,1.023),float3(.448,.741,.427),moss);
            base*=1.-.414*spill*stained-.196*(1.-grime);
            base*=clamp(.945+.747*(fleck0.r-.44)+.433*(fleck0.b-.499)+.279*(fleck0.g-.441),.481,1.348);
            base+=float3(.076,.077,.053)*smoothstep(.624,.703,fleck0.b)*(.27+.73*spill);
            base=lerp(base,base*float3(.422,.51,.406),smoothstep(.583,.616,rot)*smoothstep(.417,.649,wear.r));
            base*=lerp(float3(.768,.74,.79),float3(1.18,1.116,1.119),wash);
            base+=float3(.042,.054,.014)*smoothstep(.603,.658,rot)*smoothstep(.414,.716,air.b);
            base+=float3(.066,.057,.044)*smoothstep(.633,.75,.428*tiny.g+.314*rock.g+.302*wear.r);
            if(!trim){
                base*=lerp(float3(.813,.874,.764),float3(1.074,1.044,1.158),smoothstep(.55,3.591,h));
                if(wig_wp.x>_WI_body.x-.057&&abs(n.x)>.486){
                    float erosion=smoothstep(.378,.721,.36*air.g+.294*air.b+.458*wear.b+.09*fleck0.g);
                    float run=smoothstep(.149,.573,wear.b)*smoothstep(.25,.81,h)*(1.-smoothstep(2.243,2.61,h));
                    float rubble=smoothstep(.39,.681,.45*fleck0.g+.47*fleck0.r+.18*air.r);
                    base*=1.-.492*erosion-.267*run;
                    base=lerp(base,float3(.137,.131,.096)*(.32+fleck0.r),.629*rubble*erosion);
                    bloom+=float3(.041,.066,.051)*run*smoothstep(.23,.793,edge);
                }
                base*=.783+.217*vis.b;
                float patch=.386*air.g+.377*tiny.g+.29*wear.r+.213*(1.-grime);
                rough=clamp(.831-.351*smoothstep(.46,.71,patch)-.14*stained,.286,.95);
                spec=.249+.417*spill;
                bloom+=float3(.0074,.0112,.0053)*(.204+.69*moss);
                float fleck=smoothstep(.646,.687,wear.r*.463+tiny.g*.537);
                bloom+=float3(.083,.103,.064)*fleck*(.15+mineral)*(.231+.788*edge);
            }else{
                base*=float3(.963,1.014,1.046);
            }
        }
        if(UV2.x>.079&&UV2.x<.92){
            float side=min(ab.x,1.-ab.x)*2.316;
            float down=min(ab.y,side);
            float up=min(1.-ab.y,side);
            float st=.55*rock.g+.25*tiny.r+.20*wear.r;
            float sing=peak((.508-st)*5.9+.377);
            float trail=.018+.129*sing+.018*(rock.b-.5);
            float crags=1.-smoothstep(.007,trail+.036*sing+.005,min(down,up));
            float deep=smoothstep(.368,.509,st*.49+tiny.b*.546);
            float chip=(1.-smoothstep(.011,trail+.014,down))*deep;
            float chalk=(1.-smoothstep(.006,trail+.011,up))*peak((.639-rock.r)*4.217);
            base*=1.-chip*.51-(.376+.195*deep)*crags*sing;
            base+=chalk*(cold?float3(.168,.149,.202):float3(.122,.133,.109))*(.22+.794*sing);
            if(cold){
                
                
                float age=.471*rock.r+.301*rock.g+.187*fleck0.g+.062*tiny.r;
                float flake=.636*fleck0.r+.22*rock.r+.144*fleck0.b;
                float facing=smoothstep(.431,.535,age);
                float pit=1.-smoothstep(.325,.411,flake);
                float edgecut=(1.-smoothstep(.012,.023+(.249*pit+.061)*(1.-facing),min(up,down)))*(.407+.593*pit);
                float patch=smoothstep(.552,.579,age)*smoothstep(.438,.501,flake);
                float scuff=smoothstep(.538,.604,flake)*smoothstep(.483,.506,age);
                float angle=peak(.549+.361*air.g+.266*rock.b);
                float amount=trim?.52:.811;
                base*=lerp(1.,.864+.153*facing+.137*patch-.167*pit-.53*edgecut,amount);
                base+=float3(.079,.072,.112)*scuff*amount*(.203+fleck0.g*.683);
                float edgeglow=(1.-smoothstep(.015,.113+.066*fleck0.r,up))*(.287+.713*facing);
                base+=float3(.091,.087,.11)*edgeglow*angle*(.269+scuff+.629*patch);
                float spall=smoothstep(.546,.578,rock.b*.376+fleck0.g*.206+rock.r*.418);
                base+=float3(.07,.052,.071)*spall*angle*(.319+.743*edgeglow)*amount;
                base*=1.-.381*(1.-smoothstep(.123,.146,down+rock.r*.168))*pit;
            }
            float dab=1.-smoothstep(.023,.059,abs(ab.y-.57+((tiny.r-.5)*.577)));
            base+=dab*float3(.031,.03,.026)*smoothstep(.525,.719,rock.g)*.342;
        }
        base*=1.+.266*small;
        bloom+=base*(.022+.043*edge);
    }else if(false||((int)_WI_kind)==3||false){
        float2 f=wig_wp.xz;
        float3 shade=chart((float2(wig_wp.x+5.75,14.25+y)*64.+8.));
        mask=(.116+.884*sqr(shade.r))*(.418+.582*shade.g)*(.671+.329*shade.b);
        float3 stone=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*1.169).rgb;
        float3 grains=_WI_silt.Sample(WI_trilinear_repeat_sampler,f*float2(.571,.663)).rgb;
        float surface=air.g*.285+air.b*.34+.269*grains.g+.108*wear.r;
        float flecks=.457*grains.r+.239*stone.r+.312*air.r;
        float shallow=smoothstep(.416,.672,surface)+.2*smoothstep(.466,.652,flecks);
        if(false||d>-.355){
            float plate=peak(.108+shallow*.591+.156*air.r+.072*grains.b);
            base*=clamp(.976+(flecks-.47)*1.33+.232*(stone.r-.46),.65,1.247);
            base*=lerp(float3(.773,.711,.815),float3(1.09,1.071,1.08),air.g);
            rough=.785-.223*plate+.086*stone.b;
            spec=.214+.39*plate;
            float spill=exp(-sqr((u-_WI_shift)*.748)-sqr(d*.617));
            float grazing=band(r.y-(.48+.074*(stone.r-.5)),.134);
            float polish=smoothstep(.388,.57,grains.g*.49+grains.r*.51);
            float hit=pow(peak(dot(r,normalize(float3(.763,.48,.138)))),10.);
            bloom+=float3(.089,.042,.164)*(.198+grazing*.389)*spill*(.24+polish)*(.35+.65*plate);
            bloom+=float3(.155,.101,.265)*hit*(.124+.876*polish)*plate;
            bloom+=float3(.013,.009,.022)*(.24+plate*.96);
            if(UV2.x>.04){
                float dust=1.-smoothstep(.0,.038,min(ab.x,ab.y));
                base+=float3(.037,.034,.052)*dust*smoothstep(.48,.655,grains.g);
            }
        }else{
            float dust=.48*grains.b+.371*grains.r+.132*air.g;
            float pool=smoothstep(.544,.609,.618*air.g+.18*grains.g+.202*air.b);
            float vein=smoothstep(.42,.59,grains.r*.689+grains.g*.194+wear.r*.113);
            float mid=step(17.,float(((int)_WI_kind)));
            float scale=1.-.573*mid;
            float chip=smoothstep(.546,.628,.49*grains.r+.511*grains.b);
            base*=clamp(.871+(grains.r-.48)*1.862*scale+(air.r-.472)*.791+.331*(stone.r-.451),.308,1.521);
            base*=lerp(float3(1.136,.953,.942),float3(.661,.922,.538),smoothstep(.27,.78,air.g)*(1.-.837*mid));
            base*=1.-.258*wear.g-.317*pool;
            base+=float3(.051,.043,.023)*chip*(1.-mid*.69);
            float3 rugged=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,f*float2(.77,.812)+air.rb*.04).rgb;
            float scale0=.629-.471*mid;
            float trough=smoothstep(.336,.572,rugged.r);
            float peak0=smoothstep(.586,.66,rugged.b);
            base*=lerp(((float3)(1.)),float3(.561,.598,.442),.337*mid);
            base*=clamp(.935+(rugged.r-.429)*(2.13*scale0)+(rugged.b-.51)*scale0+.71*(trough-.616)*scale0,.126,1.31);
            base+=float3(.163,.164,.087)*peak0*scale0*(.346+air.r);
            base*=1.-.31*(1.-mid)*smoothstep(.539,.793,rugged.g);
            pool*=.343+.611*trough;
            base*=1.-.263*smoothstep(.668,1.408,ax+.108*wear.r);
            rough=.789-.542*pool-.159*shallow*scale;
            spec=.22+.431*pool+.14*vein;
            float shot=0.;
            for(int j=0;j<4;j++){
                float3 l=normalize(float3(-.464,3.557,-_WI_wells[j])-wig_wp);
                shot+=pow(peak(dot(r,l)),92.)*exp(-sqr((y-_WI_wells[j])*.189));
            }
            float shimmer=band(r.y-.278+.133*(stone.g-.571),.081);
            bloom+=float3(.041,.054,.032)*(.113+shimmer*.65)*(.24+vein)*(.143+pool);
            bloom+=float3(.507,.486,.324)*(.195+.81*pool)*shot*(.23+chip*.72);
            bloom+=float3(.023,.022,.012)*smoothstep(.45,.524,dust)*(.164+.639*pool);
        }
        if(WI_FootValue.y<1.6){
            float dz=abs(WI_FootValue.y-h);
            float2 delta=wig_wp.xz-WI_FootValue.xz;
            float dot2=dot(delta,delta)/(.026+dz*.143);
            mask*=1.-(.726*exp(-dot2)+.21*exp(-dot2*.209))*(1.-smoothstep(.0,.545,dz));
        }
    }else if(((int)_WI_kind)==4){
        base*=.854+.473*air.g;
        if(h>.074&&room<.25)base*=float3(.721,.834,.628);
        if(h<.06)base*=.571;
        rough=1.;spec=.012;
        bloom+=base*.02;
    }else if(((int)_WI_kind)>=5&&((int)_WI_kind)<10){
        float3 grain=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.512,.923)).rgb;
        float3 fissure=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.619,.883)).rgb;
        float3 micro=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(1.872,2.553)).rgb;
        float lightgrain=.173*(micro.r-.5)+.912*(grain.r-.5)+.339*(grain.g-.482);
        if(((int)_WI_kind)<8){
            float scar=clamp(1.041+1.483*lightgrain+.298*(air.r-.46),.398,1.672);
            float scratch=pow(max(0.,grain.b-.427)*1.751,2.);
            base*=scar*(1.-.179*fissure.r);
            spec=.319;
            rough=.64+.124*fissure.g-.177*(micro.b-.49);
            if(UV2.x>.63&&UV2.y>.103&&UV2.y<.863&&n.y>.8){
                float3 vis=_WI_umbra.Sample(WI_trilinear_clamp_sampler,UV2).rgb;
                mask=.102+.898*smoothstep(.011,.972,.56*vis.r+.44*vis.g);
            }
            float polish=band(r.y-.208+.147*(grain.g-.5),.086);
            float dry=smoothstep(.647,.757,grain.b)*smoothstep(.414,.651,grain.r);
            bloom+=lerp(float3(.036,.033,.021),float3(.052,.032,.075),room)*polish*(.39+.721*grain.r);
            bloom+=float3(.097,.082,.062)*dry*(.188+.67*polish);
            bloom+=base*edge*.069+float3(.004,.003,.002)*scratch;
        }else{
            base*=.923+.191*micro.g;
            bloom+=base*.081;
            rough=.649;
            spec=.284;
        }
        mask*=.51+.49*smoothstep(.0,.133,h);
    }else if(((int)_WI_kind)<=12||((int)_WI_kind)==19||((int)_WI_kind)==20){
        bool brass=((int)_WI_kind)==12;
        bool rusty=((int)_WI_kind)==20;
        bool rod=((int)_WI_kind)==19;
        bool bright_metal=((int)_WI_kind)==11;
        float3 plate=_WI_hammer.Sample(WI_trilinear_repeat_sampler,v*float2(1.493,1.858)).rgb;
        float dent=plate.r-.48;
        float oxide=plate.b*.472+.528*wear.r;
        float blacken=((int)_WI_kind)==10?.37:.169;
        mirror=brass?.51:(bright_metal?.61:.42);
        spec=brass?.636:.571;
        rough=(brass?.407:(bright_metal?.346:.477))+.161*dent+.165*(oxide-.523);
        base*=.634+1.081*dent-.701*blacken*oxide;
        base+=float3(.062,.022,.011)*oxide*blacken;
        if(rusty){
            float3 corrosion=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,float2(-.412*wiTimber.z+.637*wiTimber.x,.786*h)).rgb;
            float pits=smoothstep(.491,.633,.483*oxide+.53*corrosion.r+.141*wear.g);
            base=lerp(base*float3(1.128,.887,.788),float3(.015,.009,.011),.84*pits);
            base+=float3(.217,.096,.036)*smoothstep(.627,.721,.42*wear.r+.58*plate.g);
            rough+=.147*pits;
            float3 pitting=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,float2(-wiTimber.z*.841+wiTimber.x*.887,h*1.221+abs(closedNormal.z)*.004)).rgb;
            base*=clamp(.773+.897*(pitting.r-.412)+.409*(pitting.b-.5),.33,1.371);
            base+=float3(.127,.085,.041)*smoothstep(.64,.718,pitting.b);
        }
        float silver=band(r.y-.472+.137*dent,.093)+.589*band(r.y+.266+.067*dent,.105);
        float bright=band(r.y-.382+.128*dent,.028);
        float blade=pow(peak(dot(r,normalize(float3(.583,.58,-.411)))),38.);
        float window=pow(peak(dot(r,normalize(float3(.821,.311,.198)))),33.);
        float aperture=band(r.z+.226-.026*dent,.059)*peak(r.y+.42);
        float shimmer=.012+.176*edge+.201*silver+1.916*bright+3.072*blade+.241*aperture+.96*window*room;
        float3 tint=brass?float3(.249,.142,.052):lerp(float3(.188,.168,.123),float3(.205,.163,.281),room);
        if(rusty)tint=float3(.187,.084,.043);
        if(rod){
            float glint=pow(peak(dot(r,normalize(float3(.592,.547,-.614)))),29.);
            float grazing=band(r.x-.467+.081*dent,.057)*smoothstep(-.08,.923,n.y+.587);
            shimmer+=.934*glint+.316*grazing;
            tint=lerp(float3(.239,.214,.16),float3(.167,.129,.263),eye_in);
            base*=lerp(float3(1.004,1.091,.736),float3(.474,.351,.597),eye_in);
            shimmer+=1.73*pow(peak(dot(r,normalize(float3(.24,.425,-.79)))),19.);
        }
        bloom+=tint*shimmer*(.234+plate.g*.824)*(((int)_WI_kind)==10?.389:(rusty?.45:.928));
        float polish=band(dot(r,normalize(float3(-.818,.455,-.491)))+.059*dent,.026);
        bloom+=float3(.213,.211,.239)*polish*(.307+.753*plate.g)*(bright_metal?.497:.131);
        bloom+=base*(.094*edge+.021);
        if(rod){
            float source_bar=1.-abs(n.y);
            float well=exp(-sqr((u-_WI_shift)*1.46)-sqr((d+.411)*3.65));
            bloom+=lerp(float3(.161,.165,.084),float3(.183,.135,.287),eye_in)*source_bar*well*pow(1.-nv,2.)*(.536+.92*plate.g);
        }
        if(((int)_WI_kind)==10||((int)_WI_kind)==11){
            float rim=band(n.y-.81+.18*(plate.g-.51),.068);
            float key=band(n.x-.548-.08*(wear.r-.5),.072);
            float stencil=pow(peak(n.x*.513+n.y*.701-n.z*.391),3.);
            bloom+=float3(.094,.078,.154)*(.48*rim+.67*key)*room*stencil;
        }
    }else if(((int)_WI_kind)==13){
        float3 ripple=_WI_cloud.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*1.321+TIME*float2(.005,-.014)).rgb;
        rough=.214+(ripple.r-.5)*.18;
        base*=.388;
        float sheen=band(r.y-.422+(ripple.g-.5)*.197,.102);
        bloom+=lerp(float3(.049,.071,.067),float3(.047,.044,.083),room)*(.224+edge+sheen*.623);
        spec=.685;
    }else if(((int)_WI_kind)==14){
        bloom+=base*float3(.281,.139,.036);
        rough=.798;
    }else if(((int)_WI_kind)==15){
        base*=.013;spec=0.;
        bloom=float3(4.73,1.678,.263)*(.984+.112*sin(TIME*8.83+wig_wp.z*4.16));
    }else if(((int)_WI_kind)==21){
        base*=.796+.274*wear.r;
        spec=.41;
        rough=.521;
        bloom+=base*(.148+.074*air.g);
    }else if(((int)_WI_kind)==22){
        base=((float3)(.0));spec=0.;
        if(h>3.05){
            bloom=float3(7.114,5.476,2.284)*(.637+.577*air.g);
        }else{
            float amber=smoothstep(1.01,1.82,h+.179*air.g-.081*air.r);
            float mist=.595+.42*air.g+.114*fleck0.r+.18*wear.r;
            bloom=lerp(float3(.431,.554,.319),float3(2.34,2.238,1.287),amber)*mist;
        }
    }else if(((int)_WI_kind)==23){
        base*=.521;
        float glint=band(.649*r.y-.499*r.z+.261+.069*(wear.r-.5),.131);
        float gleam=band(.673*r.y-.539*r.z+.417,.028);
        bloom+=float3(.041,.084,.072)*(.174+.291*glint+.39*gleam+.933*edge);
        bloom+=float3(.01,.015,.026)*smoothstep(.371,.592,r.z+.246*r.y);
        rough=.257;spec=.681;mirror=.287;
    }else if(((int)_WI_kind)==24||((int)_WI_kind)==25){
        float speck=smoothstep(.446,.654,.71*wear.r+.271*air.g+.11*wear.g);
        base*=.937-.135*speck-.197*wear.g;
        base*=float3(.897,.847,.879);
        rough=.395+.128*wear.g;
        spec=.513;
        bloom+=float3(.066,.062,.089)*(.412+.641*band(r.y-.28,.143))*(.216+edge*.6);
        mask*=.41+.59*smoothstep(.0,.142,h);
    }else if(((int)_WI_kind)<=30){
        bool sheets=((int)_WI_kind)==26||((int)_WI_kind)==27;
        float3 paint=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*1.131).rgb;
        float3 fold=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(2.373,2.132)).rgb;
        float3 stitch=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*8.92).rgb;
        float thread=(stitch.r-.449)*.236+.297*(fold.g-.465);
        float smudge=paint.r*.448+.371*wear.r+.174*air.r;
        float pad=step(.612,.65*paint.g+.273*fold.g+.077*wear.r);
        base*=clamp(.937+thread+.561*(smudge-.531)+.09*pad,.615,1.38);
        float stress=smoothstep(.311,.716,wear.r*.686+fold.g*.286+.063*wear.g);
        base*=1.-.159*stress;
        if(sheets){
            base*=float3(1.027,.978,1.044);
            float valley=smoothstep(.376,.563,paint.g*.584+fold.r*.426+.283*thread);
            base*=.848+.257*valley;
            float stroke=smoothstep(.179,.221,paint.r*.462*paint.g+.124*thread);
            base*=.952+.142*stroke;
            float foldface=smoothstep(.051,.267,max(.0,n.x*.517+n.y*.375+n.z*.25));
            base*=.893+.191*foldface;
            base*=lerp(.532,1.,smoothstep(.179,.617,abs(n.y)));
            float bottom=1.-smoothstep(.765,.938,h);
            base*=1.-.142*bottom;
            bloom+=float3(.0124,.008,.016)*(.22+.511*air.g);
        }
        rough=((int)_WI_kind)==29?.561:.933;
        spec=((int)_WI_kind)==29?.402:.132;
        bloom+=base*(.037+.099*edge);
    }else{
        base*=.662+.828*air.r;
        bloom+=base*.096;
    }
    if(row==3.&&(false||false)&&room>.95){
        
        float4 paint;
        float amount=0.;
        if(false){
            float2 q=float2((u-.145)/1.724+.5,.5-(d-1.346)/1.724);
            float2 l=clamp(q,((float2)(.0)),((float2)(1.)));
            float2 e=min(l,((float2)(1.))-l);
            paint=_WI_coil.Sample(WI_trilinear_clamp_aniso4_sampler,l+.0018*(fleck0.rg-.5));
            amount=smoothstep(.0,.055,min(e.x,e.y));
            amount+=.238*smoothstep(.41,.582,wear.r)*smoothstep(.278,.534,fleck0.g);
        }else{
            float t=u/_WI_span+.5;
            if(abs(n.z)>.673)t=(d-.288)/4.06;
            float2 q=clamp(float2(t,1.-h/2.933)-.0033*(fleck0.rb-.456),((float2)(.0)),((float2)(1.)));
            if(d>3.458){
                amount=.928;
            }else{
                if(u<0.)q=float2(.76-q.x*.55,q.y*.6);
                else q=float2(.299+.381*q.x,.498+q.y*.421);
                float lateral=abs(n.z)>.693?d:max(.0,abs(u)-.814);
                amount=.681*smoothstep(.466,1.867,lateral+.33*air.g);
            }
            paint=_WI_fresco.Sample(WI_trilinear_clamp_aniso4_sampler,q);
            amount*=smoothstep(.011,.246,h)*(1.-smoothstep(2.463,3.,h));
        }
        float tint=amount*paint.a*clamp(.713+.576*fleck0.r-.244*wear.b,.19,.983);
        base=lerp(base,paint.rgb*(.761+.405*air.g)*1.368,peak(tint));
        bloom+=paint.rgb*tint*.027;
        rough=lerp(rough,.633,tint);
    }
    
    float range0=length((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(CAMERA_POSITION_WORLD,1.))).xyz-wig_wp);
    float entry=(1.-room)*eye_in;
    if(((int)_WI_kind)!=22&&((int)_WI_kind)!=15){
        if(room>.0){
            float dark=room*(1.-smoothstep(-.53,1.72,-(WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(CAMERA_POSITION_WORLD,1.))).xyz.x-_WI_body.x));
            float interior=room*(1.-smoothstep(2.001,3.27,h));
            base*=lerp(((float3)(1.)),float3(.805,.822,.937),room);
            float value=dot(base,float3(.299,.587,.114));
            base=lerp(base,((float3)(value)),room*.233);
            base*=1.-.734*dark;
            bloom*=1.-.859*dark;
            bloom+=float3(.0027,.0022,.0059)*interior*(1.-dark);
            base*=1.-.316*room*smoothstep(2.336,2.977,h);
        }
        if(entry>.0){
            float m=entry*smoothstep(-_WI_body.x-.097,.018,wig_wp.x);
            float gr=dot(base,float3(.271,.591,.138));
            base=lerp(base,gr*float3(.827,.51,1.443),m);
            bloom+=float3(.566,.338,1.271)*m*(.14+gr*2.82+air.r*.317)*(.756+.244*smoothstep(.041,2.,h));
        }
    }
    direct_mask=mask;
    
    
    
    if(room>.0 && ((int)_WI_kind)!=22 && ((int)_WI_kind)!=15){
        float arch_glow=exp2(-2.372*(u+.286)*(u+.286)-.541*(d-.271)*(d-.271));
        float bedding=(((int)_WI_kind)==26||((int)_WI_kind)==27||((int)_WI_kind)==28||((int)_WI_kind)==29)?1.:0.;
        float edge_fall=smoothstep(.266,1.108,abs(u+.27))*.235;
        float fade=.559-.214*smoothstep(.374,2.654,d)-edge_fall*.573;
        fade*=1.-.446*smoothstep(1.863,3.063,h);
        fade+=.479*arch_glow;
        
        float bed_side=smoothstep(.48,1.31,u)*smoothstep(.416,1.311,d);
        fade*=1.-.276*bed_side;
        if(false)fade*=.512+.643*arch_glow;
        fade*=1.-.483*bedding;
        mask*=lerp(1.,max(.197,fade),room);
        if(bedding>.0)base=lerp(base,((float3)(dot(base,float3(.269,.642,.089)))),.422);
        if(false||((int)_WI_kind)==17)base*=float3(.678,.691,.79)+.304*arch_glow;
        if(false||false||((int)_WI_kind)==17){
            float reach=exp(-1.33*(u+.22)*(u+.22)-.64*d*d);
            bloom+=float3(.081,.045,.153)*reach*(.076+.924*eye_in)*smoothstep(.65,1.,room);
        }
    }
    if(room<1.&&false){
        float moss=smoothstep(.283,.862,wear.g*.553+air.g*.447);
        base*=float3(.701,.724,.669)*(.566+.877*moss);
        bloom+=float3(.036,.062,.009)*moss*moss*.46;
    }
    
    float forward=smoothstep(-3.,12.24,y);
    float gold=smoothstep(8.1,14.64,y)*smoothstep(1.8,11.28,range0);
    float haze=(.031+.083*forward+.318*gold)*smoothstep(2.12,21.26,range0)*(1.-eye_in);
    haze*=1.-room*.674;
    float3 veil=lerp(float3(.073,.107,.085),float3(.339,.407,.128),forward);
    veil=lerp(veil,float3(.877,.977,.398),gold);
    float rim=smoothstep(9.187,14.231,y)*(.42+.58*smoothstep(.42,5.2,range0))*(1.-room);
    veil*=.892+.188*air.r;
    
    
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int rp_id=rp_basement[((int)_WI_kind)];
    bool rp_active=!(((int)_WI_kind)==15||((int)_WI_kind)==22);
    RPSurface rp_m=WI_LeafSubstrate(base,rp_p,rp_n,rp_id,((int)_WI_kind)>=5&&((int)_WI_kind)<=7);
    if(((int)_WI_kind)>=5&&((int)_WI_kind)<=7)rp_m=rp_boards(rp_m,base,rp_p,rp_n,UV);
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
        int rp_region=room>.5?25:34;
        float3 rp_local=rp_p;
        if(room>.5)rp_local=rp_center[25]+float3(-u,h-1.58,.859-d);
        rp_extra=(room>.5?.603:.316)*rp_focus(rp_m,rp_region,rp_p,rp_v,rp_vis)+rp_ibl(rp_m,rp_region,rp_local,rp_v,rp_vis,room>.5?.864:.643,.743);
        
        
        float overhead=rp_clamp(.498+.502*rp_n.y);
        float3 cell_fill=lerp(float3(.041,.024,.061),float3(.04,.039,.093),overhead);
        float spill=exp2(-.318*rp_square(u)-.427*rp_square(h-.843));
        float cloth0=((int)_WI_kind)>=26&&((int)_WI_kind)<=29?1.:0.;
        float3 stone_fill=float3(.023,.041,.036)*(.345+.655*overhead);
        rp_extra+=base*lerp(stone_fill,cell_fill*(.263+.571*spill+.349*cloth0),room)*mask;
        rp_extra*=1.-haze*.69;
    }
    AO=(0.62+.136*rp_vis)*rp_m.cavity;
    AO_LIGHT_AFFECT=.149;
    
    
    float dmask=lerp(mask,direct_mask*rp_m.cavity,room*(.211+.361*smoothstep(.438,1.414,d)));
    if(room>.08&&d>-.213&&rp_active){
        float wiGL_pass=grille_light(wig_wp,int(row),-u);
        float light_band=smoothstep(-.213,.493,d);
        
        
        float3 lamp0=float3(.349,1.919,-1.681);
        float plane0=(_WI_body.x+lamp0.x)/max(.001,lamp0.x-wig_wp.x);
        float2 cut=lerp(lamp0.zy,float2(-u,h),plane0)+float2(_WI_shift,-1.81);
        float crown=length(float2(cut.x,max(0.,cut.y)));
        float aperture0=1.-smoothstep(.412,.547,crown);
        float transmission=lerp(.624,1.,aperture0)*(1.-(1.-wiGL_pass)*.858);
        dmask*=lerp(1.,transmission,light_band);
        rp_extra*=1.-light_band*(1.-transmission)*.381;
    }
    ALBEDO=(base*dmask*(1.-.669*haze))*float3(.934,.937,.949);
    ROUGHNESS=clamp(rough,.129,.967);
    METALLIC=mirror;
    SPECULAR=spec;
    EMISSION=(bloom*mask+veil*haze+float3(.14,.179,.059)*rim*rim)*0.876;
    EMISSION+=rp_extra;
}
void WI_GLight(){
    float cosine=dot(LIGHT,NORMAL);
    
    
    if(cosine>-.176 && ATTENUATION>0.){
        float diffuse=peak((cosine+.176)*.869);
        float banded=.106*smoothstep(.023,.098,diffuse)+.162*smoothstep(.279,.396,diffuse)+.132*smoothstep(.673,.816,diffuse);
        float lit=diffuse*.594+banded;
        float3 radiance=LIGHT_COLOR*ATTENUATION*(1./UNITY_PI);
        DIFFUSE_LIGHT+=radiance*lit*(1.-METALLIC*.72);
        if(ROUGHNESS<.826&&cosine>0.){
            float gloss=peak(dot(NORMAL,normalize(LIGHT+VIEW)));
            float shine=pow(gloss,lerp(133.,13.,ROUGHNESS));
            float d0=1.-peak(dot(NORMAL,VIEW));
            float fres=d0*d0*d0;
            float3 f0=lerp(((float3)(.016+.045*fres)),ALBEDO*.468+((float3)(.036)),METALLIC);
            SPECULAR_LIGHT+=radiance*f0*(1.0-ROUGHNESS)*max(0.,cosine)*(.723*shine+.411*smoothstep(.46,.67,shine))*(2.161+METALLIC*4.3);
        }
    }
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(p,1)).xyz;
    p.y=max(0.0,p.y);
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

#define WI_CUSTOM_DIRECT
#define WI_B_SHADOWS
#define WI_WARD_GRILLE
#include "../LampField.cginc"
struct WI_VIn
{
    float4 p : POSITION;
    float4 n : NORMAL;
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
    NORMAL=WI_G(i.n.xyz);
    COLOR=i.tint; UV=i.uv; UV2=(_WI_ExternalTonemap>.5 && i.n.w<0.)?float2(0.,0.):i.baked;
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
    o.f2=wig_raw_pos;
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
    wig_raw_pos=i.f2;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
