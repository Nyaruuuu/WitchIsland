// Built from House/B/Kiln/pigments.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Kiln_pigments_s100"
{
    Properties
    {
        [HideInInspector] _WI_home_space_0 ("home_space 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_1 ("home_space 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_2 ("home_space 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_3 ("home_space 3", Vector) = (0,0,0,0)
        _WI_kind ("kind", Float) = 0
        _WI_hinge ("hinge", Float) = 0
        [NoScaleOffset] _WI_chisel ("chisel", 2D) = "white" {}
        [NoScaleOffset] _WI_streak ("streak", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_silt ("silt", 2D) = "white" {}
        [NoScaleOffset] _WI_dregs ("dregs", 2D) = "white" {}
        [NoScaleOffset] _WI_cloud ("cloud", 2D) = "white" {}
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
        [NoScaleOffset] _WI_oxide ("oxide", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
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
float4 _WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3;
float _WI_kind;
float _WI_hinge;
Texture2D _WI_chisel;
Texture2D _WI_streak;
Texture2D _WI_patina;
Texture2D _WI_hammer;
Texture2D _WI_silt;
Texture2D _WI_dregs;
Texture2D _WI_cloud;
Texture2D _WI_cinder;
Texture2D _WI_oxide;
Texture2D _WI_wash;
Texture2D _WI_strata;
Texture2D _WI_umbra;
float3 _WI_feet;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;
static float3 wig_raw_pos;
static float3 wig_raw_n;


static const int CLAY=0;
static const int JOINT=1;
static const int VERDIGRIS=2;
static const int CEILING=3;
static const int DUCT=4;
static const int CONCRETE=5;
static const int FURNACE=6;
static const int FIRECLAY=7;
static const int PAINT=8;
static const int CAST=9;
static const int IRON=10;
static const int STEEL=11;
static const int BRASS=12;
static const int RUST=13;
static const int VALVE=14;
static const int DRUM=15;
static const int BIN=16;
static const int CABLE=17;
static const int OAK=18;
static const int FILM=19;
static const int WRAP=20;
static const int DIAL=21;
static const int INK=22;
static const int ENAMEL=23;
static const int LUMINOUS=24;
static const int WIREGLASS=25;
static const int ASH=26;
static const int VELLUM=27;
static const int CORD=28;
static const int BEYOND=29;

void WI_GVertex(){
    wig_raw_pos=VERTEX;
    wig_raw_n=NORMAL;
    wig_wp=(WI_Mul((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul(((float3x3)((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)))),NORMAL);
}
float sqr(float a){return a*a;}
float band(float t,float w){return 1./(1.+sqr(t/w));}
float peak(float t){return clamp(t,0.,1.);}

float3 chart(float2 start,float2 xy,float resolution){
    return _WI_umbra.Sample(WI_trilinear_clamp_sampler,(start+xy*resolution)/2048.).rgb;
}
float occlusion(float3 x){
    return (.17+.83*x.r*x.r)*(.46+.54*x.g)*(.714+.286*x.b);
}
float3 return_wall(float3 p){
    float3 wiTone=float3(.769,.807,.49);
    bool valid=true;
    if(abs(p.x+4.37)<.088){
        if(valid)wiTone=chart(float2(880.,8.),float2(6.115+p.y,p.z),96.);
    }else if(abs(p.y-2.925)<.088){
        if(valid)wiTone=chart(float2(880.,400.),float2(4.37+p.x,p.z),96.);
    }else if(abs(p.x-4.37)<.088){
        if(valid)wiTone=chart(float2(880.,792.),float2(2.925-p.y,p.z),96.);
    }else if(abs(p.y+6.115)<.088){
        if(valid)wiTone=chart(float2(880.,1184.),float2(4.37-p.x,p.z),96.);
    }
    return wiTone;
}
float remnant(float x,float d){return 1.-smoothstep(0.,d,abs(x));}

static const int rp_basement[30]={
    RP_STONE,RP_LIME,RP_BRONZE,RP_LIME,RP_IRON,RP_STONE,RP_IRON,
    RP_STONE,RP_PAINT,RP_IRON,RP_IRON,RP_STEEL,RP_BRASS,RP_BRONZE,
    RP_PAINT,RP_IRON,RP_STEEL,RP_HIDE,RP_WOOD,RP_PAINT,RP_CLOTH,
    RP_CHINA,RP_PAPER,RP_CHINA,RP_GLASS,RP_GLASS,RP_SOIL,RP_PAPER,
    RP_CLOTH,RP_LIME};
void WI_GFragment(){
    float3 n=normalize(wig_wn);
    float3 view=normalize(WI_Mul(((float3x3)((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),INV_VIEW_MATRIX)))),VIEW));
    float3 refl=reflect(-view,n);
    float nv=peak(dot(VIEW,NORMAL));
    float edge=pow(1.-nv,3.);
    float3 base=COLOR.rgb;
    float3 bloom=((float3)(0.));
    float rough=.87;
    float mirror=0.;
    float spec=.2;
    float mask=1.;
    float h=wig_wp.y;
    float ax=abs(wig_wp.x);
    float y=-wig_wp.z;
    float3 p=float3(wig_wp.x,y,h);
    float3 raw=float3(wig_raw_pos.x,-wig_raw_pos.z,wig_raw_pos.y);
    float2 planar=abs(wig_raw_n.x)>abs(wig_raw_n.z)?raw.yz+float2(.38,0.):raw.xz;
    if(abs(wig_raw_n.y)>.69){planar=raw.xy+float2(.0,.758);}
    float3 air=_WI_cloud.Sample(WI_trilinear_repeat_sampler,planar*float2(.271,.252)).rgb;
    float3 drift=_WI_wash.Sample(WI_trilinear_repeat_aniso4_sampler,planar*float2(.471,.474)+.008*air.rb).rgb;
    float pat=air.r*.69+drift.r*.31;
    float foot=distance(WI_FootValue.xz,wig_wp.xz);
    float3 grad=((float3)(0.));
    float bump=0.;
    if(false){
        float3 stone=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.854,.841)).rgb;
        float3 powder=_WI_silt.Sample(WI_trilinear_repeat_sampler,UV*float2(1.863,1.732)).rgb;
        float3 mark=_WI_dregs.Sample(WI_trilinear_repeat_sampler,(p.xy+mul(float4(WI_LeafDelta,0.),float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3)).xz*float2(1.,-1.))*float2(1.814,2.317)+.127*air.rb).rgb;
        float3 vis=chart(((float2)(8.)),p.xy+float2(4.37,6.115),96.);
        float2 ab=clamp((UV2-.102)/.796,((float2)(0.)),((float2)(1.)));
        float2 boundary=min(ab,1.-ab)*float2(.427,.228);
        float dist=min(boundary.x,boundary.y);
        float corner=(1.-smoothstep(.0,.076,dist));
        float seam=smoothstep(.0,.015,dist);
        float chip=smoothstep(.558,.671,.342*drift.g+.483*mark.r+.175*stone.g);
        float side=1.-smoothstep(.579,1.016,n.y);
        float border=clamp(1.-.149*corner-.136*side-.087*(1.-seam),.52,1.04);
        float soot=1.-smoothstep(-.23,.427,max(ax-1.244,max(-y-.45,y-2.26))+.18*air.b-.117);
        float wear=smoothstep(.487,.711,mark.r+.14*(stone.r-.5))*(.54+.46*mark.b);
        float stain=1.-smoothstep(.315,.511,air.g*.647+drift.r*.353);
        base*=border*(.934+.622*(stone.r-.49)+.415*(powder.r-.5)+.532*(pat-.497)+.321*(powder.b-.5));
        base*=1.-.205*stain-.179*soot-.191*wear;
        base=lerp(base,base*float3(.536,.571,.608),chip*mark.g*.81);
        base+=float3(.025,.021,.019)*powder.g*(mark.g*.4+corner*.148);
        base*=float3(.371,.451,.532);
        mask=occlusion(vis)*(.83+.17*smoothstep(0.,.728,min(4.37-ax,min(y+6.115,2.925-y))));
        float indent=smoothstep(.025,.07,dist)*smoothstep(.407,.536,powder.r);
        float cleave=remnant(dist-.008,.005)*smoothstep(.265,.51,mark.r);
        float sand=mark.g*mark.g*powder.b;
        base*=1.-.226*cleave-.053*indent-.162*sand;
        
        float rim=remnant(dist-.0062+.008*(drift.r-.468),.0065);
        float pore=smoothstep(.533,.657,mark.g*.453+powder.r*.323+stone.b*.224)*smoothstep(.423,.588,drift.r);
        float cornerlight=.199+.462*step(ab.y,.45)+.318*step(.54,ab.x);
        float shine=smoothstep(-.5,.9,y+3.)*exp(-sqr((p.x-.57)*.411));
        base*=1.-.346*pore-.137*remnant(dist-.019,.009);
        bloom+=float3(.056,.045,.036)*rim*cornerlight*shine*(.61+.4*powder.g);
        rough=clamp(.514+.751*(stone.b-.486)+.197*chip+.097*stain+.227*corner,.237,.874);
        float pool=pow(max(0.,dot(refl,normalize(float3(-.489,3.239,2.605)-wig_wp))),22.);
        bloom+=float3(.024,.019,.017)*pool*(1.-corner)*(.274+.937*powder.g+.311*mark.r);
        float glaze=pow(peak(dot(refl,normalize(float3(-.483,2.314,-.412)-wig_wp))),17.);
        bloom+=float3(.023,.018,.014)*glaze*seam*seam*(.131+.58*stone.g);
        float tread=peak(1.-.478*length(p.xy-float2(.366,-1.743)));
        base*=1.+.129*tread-.097*mark.g;
        bump=powder.r*.48+stone.b*.769+.169*seam+drift.g*.369;
    }else if(false||((int)_WI_kind)==CEILING){
        bool roof=((int)_WI_kind)==CEILING;
        float3 lime=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,planar*float2(.426,.392)+.021*air.rg).rgb;
        float3 alba=_WI_dregs.Sample(WI_trilinear_repeat_sampler,planar*float2(.376,.296)+.01*air.bg).rgb;
        float3 pits=_WI_cinder.Sample(WI_trilinear_repeat_sampler,planar*.728+drift.rg*.009).rgb;
        float3 vis=return_wall(p);
        if(roof){
            vis=h>3.846&&y<.747?chart(float2(8.,892.),float2(p.x+4.37,.746-y),96.):float3(.952,.738,.463);
        }
        float dcorner=min(4.37-ax,min(2.925-y,y+6.115));
        float run=abs(n.x)>.5?min(2.925-y,y+6.115):4.37-ax;
        float joint=remnant(h-.852,.016)*smoothstep(.2,.92,drift.r+.281);
        float limebase=1.-smoothstep(.01,.487+.547*air.r-.158*drift.b,h);
        float top=3.865-.454*step(.744,y);
        float charcoal=smoothstep(top-.923,top-.073,h+.237*(drift.b-.438)+.427*(air.b-.452));
        float washdown=pow(drift.b,1.51)*(.36+.64*air.b)+alba.b*.236;
        float water=smoothstep(.576,.761,air.b*.644+lime.g*.243+washdown*.313);
        float shadow=1.-smoothstep(.01,.711+.187*drift.b,run);
        if(roof){limebase=0.;charcoal=.213;shadow=.585*(1.-smoothstep(.01,.717,dcorner));}
        float salt=smoothstep(.425,.689,lime.g*.43+.257*pits.g+.157*alba.r+.19*drift.g)*(.532+.468*pits.b);
        float patchy=smoothstep(.489,.583,air.r*.381+drift.r*.323+lime.r*.296);
        float g=clamp(.854+.527*(air.r-.5)+.192*(drift.r-.474)+.198*(lime.r-.458)+.183*(pits.r-.5)+.076*patchy,.44,1.524);
        base*=g;
        base=lerp(base,float3(.254,.244,.179)*(.309+lime.r*.825),salt*.295+alba.g*.076);
        base*=1.-.194*water-.233*washdown-.134*joint;
        base*=float3(.993,.682,.759);
        if(!roof){
            base=lerp(base,((float3)(dot(base,float3(.254,.677,.069)))),.139);
            base*=1.-.109*water+.123*salt;
            if(y>2.852){
                
                float lower=1.-smoothstep(1.63,2.07,h);
                float leak=smoothstep(1.489,1.703,p.x+.637*(h-.952)+.137*(lime.b-.505));
                float veil=smoothstep(2.031,2.883,p.x);
                base*=lerp(1.106,1.392,leak*lower);
                base*=1.-.287*(1.-leak)*smoothstep(.671,.997,p.x)*(1.-veil)*lower;
                bloom+=float3(.013,.016,.008)*leak*lower*(1.-veil)*salt;
            }
            float wallband=peak((1.-shadow)*(.718+.291*air.r));
            base+=float3(.035,.039,.026)*(pits.r-.45)*wallband;
        }
        base*=.971;
        base*=1.-.634*charcoal;
        base*=1.-.389*shadow;
        base*=1.-.551*limebase;
        mask=occlusion(vis);
        if(!roof&&h<.843){base*=float3(.816,.827,.848);}
        rough=.845+.137*lime.b-.162*water;
        bump=lime.r*.724+drift.g*.513+.31*pits.b;
    }else if(((int)_WI_kind)==CONCRETE||((int)_WI_kind)==FIRECLAY){
        float3 rock=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,planar*float2(1.171,1.297)).rgb;
        float3 grit=_WI_silt.Sample(WI_trilinear_repeat_sampler,planar*1.881).rgb;
        base*=.931+.391*(rock.r-.44)+.641*(grit.r-.51)+.674*(pat-.49);
        rough=.827;
        if(((int)_WI_kind)==CONCRETE&&y>-.536&&h>.043){
            float3 vis=chart(float2(1328.,1594.),float2(1.234+p.x,y+.388),158.);
            mask=occlusion(vis);
            base*=float3(.291,.367,.391);
        }
        if(((int)_WI_kind)==FIRECLAY){
            float3 vis=float3(.817,.806,1.);
            if(n.y>.71&&h<.157){
                vis=chart(float2(1784.,512.),p.xy+float2(.77,-.125),154.);
            }else if(n.z>.74&&y>1.74){
                vis=chart(float2(1784.,1261.),float2(.77+p.x,h-.128),154.);
            }else if(abs(n.x)>.74&&ax>.71&&ax<.803){
                vis=chart(float2(1030.,p.x<0.?1594.:1810.),float2(p.x<0.?y-.13:1.881-y,h-.128),154.);
            }
            mask=.568+.432*occlusion(vis);
            float carbon=peak(1.06*(smoothstep(.727,1.313,h+drift.b*.196)+.416*(1.-smoothstep(.13,.42,h))));
            base*=1.-.759*carbon;
            base*=.894+.233*smoothstep(.2,.7,drift.g+.151*rock.g);
        }
        bump=grit.g+.671*rock.r;
    }else if(((int)_WI_kind)==FURNACE||(((int)_WI_kind)>=PAINT&&((int)_WI_kind)<=BIN)||((int)_WI_kind)==DUCT){
        
        bool shell=((int)_WI_kind)==FURNACE;
        bool blue=((int)_WI_kind)==PAINT||((int)_WI_kind)==BIN||((int)_WI_kind)==DUCT;
        bool steel=((int)_WI_kind)==STEEL||((int)_WI_kind)==BRASS;
        bool casting=((int)_WI_kind)==CAST||((int)_WI_kind)==IRON;
        bool red=((int)_WI_kind)==RUST||((int)_WI_kind)==VALVE||((int)_WI_kind)==DRUM;
        float2 mat=planar*float2(.749,.786);
        float3 oxide0=_WI_oxide.Sample(WI_trilinear_repeat_aniso4_sampler,mat+.007*air.rg).rgb;
        float3 pits=_WI_hammer.Sample(WI_trilinear_repeat_sampler,planar*float2(1.477,1.29)+air.rb*.013).rgb;
        float3 tarnish=_WI_dregs.Sample(WI_trilinear_repeat_sampler,planar*float2(.822,.593)).rgb;
        float3 wax=_WI_silt.Sample(WI_trilinear_repeat_sampler,planar*float2(1.945,2.19)).rgb;
        float3 film=_WI_oxide.Sample(WI_trilinear_repeat_aniso4_sampler,planar*float2(1.94,2.07)+.061*air.rg).rgb;
        float drip=tarnish.b*.372+drift.b*.661;
        float scale=oxide0.r*.488+pat*.323+film.r*.189;
        float bloom0=smoothstep(.456,.615,scale+.046*drip);
        float expose=peak(.77*smoothstep(.524,.641,oxide0.r+.147*(pits.b-.167))+.567*smoothstep(.571,.71,film.r)*(.339+.661*oxide0.b));
        float body=1.;
        float local=1.;
        float shadow=1.;
        float burnt=0.;
        float polish=.47;
        float straight=0.;
        float cavity=lerp(.693,1.,UV2.x);
        if(shell){
            float3 vis=((float3)(1.));
            bool door=raw.y<-.054;
            if(door){
                
                float a=min(.411-abs(raw.x),.432-abs(raw.z-.628));
                straight=1.-smoothstep(.0,.026,abs(a));
                shadow=.781+.219*smoothstep(-.015,.083,a);
                cavity=1.;
            }else if(y<.033&&n.z>.928&&h<1.205){
                vis=chart(float2(8.,1800.),float2(p.x+.899,h),180.);
            }else if(h<1.676&&ax>.891&&abs(n.x)>.95){
                vis=chart(float2(p.x>0.?356.:689.,1800.),float2(p.x>0.?y:2.029-y,h),133.);
            }else if(n.z>.93&&abs(y-.705)<.026&&h>1.49&&ax<.294){
                vis=chart(float2(1784.,806.),float2(p.x+.29,h-1.491),226.);
            }else if(n.y>.95&&abs(h-(1.428+.137*(y-.245)))<.026&&ax<.908){
                vis=chart(float2(1758.,1594.),float2(p.x+.899,(y-.245)*1.00934),151.);
            }
            float polish0=smoothstep(.031,.192,h);
            local*=.473+.527*polish0;
            local*=.673+.327*smoothstep(.0,.491,3.407-h);
            float bottom=1.-smoothstep(.0,.483,h+.257*(air.b-.511));
            float slant=smoothstep(1.201,1.438,h)*(1.-smoothstep(1.491,1.606,h));
            burnt=peak(.547*bottom+.346*slant+.44*smoothstep(2.811,3.407,h)+.236*drip);
            float old=clamp((oxide0.r-.441)*.469+(air.r-.501)*1.48+(drift.r-.459)*.193+.078*expose,-.437,.62);
            float repair=smoothstep(-.102,.082,-old);
            float scar=peak(smoothstep(.092,.144,old+.092*burnt-.086*float(door))+.326*expose);
            float3 green=base*float3(.873,1.048,.974);
            float3 iron=base*float3(.347,.233,.242)*(.96+.757*(oxide0.b-.49));
            base=lerp(lerp(base,green,.81*repair),iron,scar*.868);
            base*=.897+.694*(wax.g-.5)+.361*(air.b-.51);
            base*=lerp(float3(.79,.797,.807),float3(1.106,1.05,.998),abs(n.x));
            float heel=1.-smoothstep(.064,.516,h+.112*(pat-.51));
            base*=1.-burnt*.203-.469*heel;
            if(door){
                local*=.675+.325*smoothstep(.173,.723,h);
                base*=float3(.891,.923,.991);
            }
            float eyelight=exp(-sqr((raw.x-.101)/.487)-sqr((h-.748)/.539))*float(door);
            if(eyelight>0.){base+=float3(.012,.018,.016)*eyelight;}
            mirror=.314-.251*scar;
            rough=.458+.372*scar+.135*(oxide0.r-.413);
            polish=.499;
            float diagonal=smoothstep(1.172,1.217,h)*(1.-smoothstep(1.381,1.452,h))*float(raw.y<.27);
            float gleam=diagonal*(1.-smoothstep(.423,.974,abs(raw.x-.031)))*(.421+.433*oxide0.b+.282*drift.r);
            base+=float3(.031,.05,.03)*gleam*(1.02-.485*scar);
            float rubline=1.-smoothstep(0.,.038,abs(h-1.174));
            base*=1.-.264*rubline;
            float dustcatch=1.-smoothstep(.11,.662,abs(raw.x+.128)+.358*(air.b-.429));
            base*=1.+dustcatch*diagonal*.382;
            if(raw.y>0.&&h>1.412&&n.y>.954){base*=1.279;}
            if(door){
                float rub=smoothstep(.214,.497,drift.b+oxide0.b*.371)*remnant(raw.x-.318,.139)*remnant(raw.z-.666,.287);
                local*=1.-.233*rub;
                float under=remnant(raw.x-.264,.128)*remnant(raw.z-.617,.259);
                base*=1.-.374*under;
            }else if(abs(y)<.031){
                float near_lid=max(abs(p.x)-.431,abs(h-.643)-.504);
                float hinge_shade=1.-smoothstep(-.053,.134,near_lid);
                shadow*=1.-.736*hinge_shade*(1.-smoothstep(0.,.82,(WI_HasRoomPose()?_WI_RoomPose.z:_WI_hinge)));
            }
            mask=.334+.666*occlusion(vis);
        }else if(blue){
            float3 vis=((float3)(1.));
            bool panel=raw.x>1.893&&raw.x<2.809&&raw.y>.614&&raw.y<.673&&raw.z<1.931&&n.z>.934;
            if(panel){
                vis=chart(float2(1784.,8.),float2(p.x-1.9065,h),251.);
                mask=.34+.66*occlusion(vis);
            }
            if(((int)_WI_kind)==DUCT&&abs(h-3.407)<.021&&y>.731&&n.y<-.82){
                vis=chart(float2(8.,1570.),float2(p.x+4.37,2.925-y),96.);
                mask=.36+.64*occlusion(vis);
            }
            if(((int)_WI_kind)==PAINT){
                base*=float3(.797,.851,.992);
                if(raw.x>1.866&&raw.x<2.889&&raw.y>.521&&raw.y<1.516){
                    local*=.324+.588*smoothstep(.117,1.507,h);
                    local*=1.-.376*smoothstep(2.576,3.407,h);
                }
            }
            if(((int)_WI_kind)==DUCT){base*=float3(.69,.731,.828);}
            float oxidation=smoothstep(.53,.618,scale+.083*film.r+.057*drip);
            float peels=peak(oxidation*.413+expose*.66);
            float3 under=((int)_WI_kind)==DUCT?float3(.206,.084,.039):float3(.197,.117,.065);
            under*=.84+.716*(oxide0.b-.5);
            base*=1.-.189*drip-.089*bloom0;
            base=lerp(base,under,peels*(((int)_WI_kind)==BIN?.32:.618));
            base*=.636+.364*smoothstep(.0,.411,h);
            mirror=.13+.057*peels;
            rough=.546+.162*peels;
            if(((int)_WI_kind)==PAINT&&raw.y<-5.78){cavity=1.;}
        }else if(red){
            float delam=smoothstep(.411,.592,scale+.081*pits.b);
            float3 worn=base*float3(.393,.466,.533);
            base=lerp(base,worn,delam*.482+.291*expose);
            base=lerp(base,float3(.234,.146,.061),film.b*tarnish.g*.168);
            base*=1.-.176*drip;
            base*=((int)_WI_kind)==RUST?float3(.451,.561,.741):(((int)_WI_kind)==DRUM?float3(.65,.673,.768):float3(.704,.746,.955));
            rough=.511+.191*expose;
            mirror=.176;
            if(((int)_WI_kind)==DRUM){
                base*=float3(.976,.907,1.079);
                if(abs(n.x)>.877&&p.x< -2.36&&y>-.746){base*=float3(.657,.739,.724);}
                float vin=peak(dot(n,normalize(float3(.863,.196,.65))));
                base*=.616+.446*pow(vin,3.78);
                base*=1.-.243*remnant(h-.398,.063)*float(raw.y<-.82);
                bloom+=float3(.024,.018,.019)*pow(vin,19.)*.62;
                local*=.535+.465*smoothstep(.0,.446,h);
                mirror=.259;
                rough=.381+.241*delam;
            }else if(((int)_WI_kind)==VALVE){
                base*=float3(1.193,.964,.951);
                rough=.44+.193*expose;
            }
        }else{
            float blemish=peak(expose*.858+.451*bloom0);
            rough=(steel?.329:.462)+blemish*(steel?.173:.272);
            mirror=(steel?.512:.376)*(1.-.536*blemish);
            polish=steel?.991:.589;
            base*=1.-.238*drip-.17*blemish;
            base=lerp(base,base*float3(1.101,.578,.328),blemish*.417);
        }
        float scale2=.91+.408*(pat-.48)+.785*(oxide0.g-.49)+.292*(tarnish.r-.486)+.712*(pits.r-.49);
        base*=clamp(scale2+.452*(film.g-.48)+.31*(drift.g-.428),.461,1.671);
        base*=1.-.217*straight;
        
        float streaks=smoothstep(.35,.531,oxide0.b+.12*pits.g)*.433+.467;
        float wet=band(refl.y-.22+.115*(oxide0.b-.5),.064)+.592*band(refl.y-.41,.027);
        float cone=peak(dot(refl,normalize(float3(-.489,3.239,2.605)-wig_wp)));
        float spec0=pow(cone,22.);
        bloom+=float3(.042,.046,.042)*streaks*polish*(.367*wet+.73*edge)*(.46+mirror);
        bloom+=float3(.054,.052,.041)*spec0*streaks*polish;
        
        float vf=pow(peak(dot(n,normalize(float3(.504,.318,.793)))),14.);
        float glint=band(refl.x+.632+.049*(drift.r-.483),.127);
        if(((int)_WI_kind)==CAST&&abs(raw.x)<.91&&raw.y>.11&&raw.y<.19&&h<1.27){glint=0.;}
        float band0=peak(1.-abs(h-1.816)*.37);
        float cool=pow(peak(dot(n,normalize(float3(-.48,.477,.746)))),29.);
        if(steel||casting||((int)_WI_kind)==RUST||((int)_WI_kind)==VALVE){
            bloom+=float3(.031,.035,.033)*(glint*.579+.411*vf+.579*cool)*(.427+.439*oxide0.b)*band0;
        }
        if(((int)_WI_kind)==CAST&&p.y>.116&&p.y<.213&&abs(p.x)<.916&&h<1.341){bloom*=.071;}
        if(((int)_WI_kind)==RUST){
            float lamp=pow(peak(dot(n,normalize(float3(.533,.609,.636)))),3.);
            base*=.742+.469*lamp;
            mirror=.343;
            rough=.419+.139*oxide0.r;
        }
        float keycatch=pow(peak(dot(n,normalize(float3(-.374,.811,.452)))),6.);
        if(steel||casting||shell){
            float3 halfmetal=((int)_WI_kind)==BRASS?float3(.06,.042,.013):float3(.03,.032,.03);
            float hard=remnant(refl.x-.333,.108)*smoothstep(.06,.63,oxide0.b);
            hard*=steel?.863:.3;
            if(shell){hard*=.411*(1.-smoothstep(.11,.18,rough-.364));}
            if(abs(raw.x)<.89&&raw.y>.13&&raw.y<.173&&h<1.27){hard*=.057;}
            bloom+=halfmetal*(.163*vf+.512*hard+.373*keycatch)*smoothstep(.384,.51,film.b+.084*drift.r);
            if(((int)_WI_kind)==STEEL&&h>1.63&&ax<.256){base*=float3(.976,1.132,1.152);}
        }
        if(shell||blue||red||casting){
            base*=.976+.753*(film.g-.457)+.219*(oxide0.b-.521);
        }
        mask*=cavity*shadow*local;
        bump=oxide0.r*.725+oxide0.g*.222+film.r*.315+.281*drift.g+.153*pits.r;
    }else if(((int)_WI_kind)==OAK||((int)_WI_kind)==CORD){
        float3 grain=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.691,1.166)).rgb;
        float3 peel=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.16,1.317)).rgb;
        base*=clamp(1.+1.387*(grain.r-.482)+.671*(pat-.491)+.371*(grain.b-.5)-.358*peel.g,.331,1.492);
        base=lerp(base,base*float3(.781,.834,.914),peel.r*.787);
        rough=.699-.222*grain.r+.166*peel.r;
        mask=.56+.44*UV2.x;
        if(((int)_WI_kind)==CORD){mask=.797;rough=.866;}
        bump=grain.r+peel.g*.561;
    }else if(((int)_WI_kind)==FILM||((int)_WI_kind)==WRAP){
        float3 grain=_WI_cinder.Sample(WI_trilinear_repeat_sampler,UV*2.281).rgb;
        float3 wrinkle=_WI_wash.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.873,.49)).rgb;
        float fold=smoothstep(.286,.694,wrinkle.b+.361*(grain.r-.477));
        float lip=smoothstep(.466,.631,wrinkle.g*.592+grain.g*.408);
        float pleat=pow(peak(dot(n,normalize(float3(.565,.793,.291)))),3.);
        base=lerp(base,float3(.261,.279,.316),.154+.181*edge)*float3(.492,.567,.651);
        base*=.735+.278*pleat+.532*(grain.g-.494)+.234*lip+.132*fold;
        float dry=smoothstep(.472,.653,grain.b*.47+wrinkle.r*.613);
        base=lerp(base,base*float3(.913,.897,.769),dry*.713);
        base+=float3(.012,.013,.012)*lip;
        mask=(.591+.409*UV2.x)*(.673+.327*smoothstep(.01,.432,h));
        rough=.449+.145*grain.g;
        bloom+=float3(.021,.026,.028)*(.688*edge+.341*pleat);
        bump=grain.r*.615+.566*wrinkle.g;
        rough-=.121*lip;
    }else if(((int)_WI_kind)==DIAL||((int)_WI_kind)==WIREGLASS||((int)_WI_kind)==ENAMEL){
        base*=.932+.527*(pat-.458)+.32*(drift.r-.473);
        if(((int)_WI_kind)==DIAL){base*=float3(.411,.431,.56);}
        if(((int)_WI_kind)==ENAMEL){base*=float3(.491,.533,.591);}
        rough=((int)_WI_kind)==ENAMEL?.267:.457;
        float glass=band(refl.y-.396+.11*refl.x,.16)+.891*edge;
        bloom+=float3(.043,.048,.053)*glass;
        if(((int)_WI_kind)==WIREGLASS){
            base*=.571;
            bloom+=float3(.019,.028,.034)*(.83+.324*air.b);
            rough=.335;
        }
        if(((int)_WI_kind)==ENAMEL){bloom+=base*.042;}
    }else if(((int)_WI_kind)==LUMINOUS){
        base=float3(.31,.302,.297);
        bloom=raw.x>3.4?float3(1.062,1.653,1.475):float3(2.361,1.861,1.162);
        bloom*=.71+.51*nv;
    }else if(((int)_WI_kind)==ASH||((int)_WI_kind)==VELLUM){
        float3 dry=_WI_silt.Sample(WI_trilinear_repeat_sampler,planar*2.477).rgb;
        base*=clamp(.949+.891*(dry.r-.5)+.814*(drift.r-.473)+.64*(dry.b-.5),.396,1.631);
        if(((int)_WI_kind)==VELLUM){
            float3 dust=_WI_strata.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.566).rgb;
            base*=.729+.432*dust.r-.132*dust.g;
            base=lerp(base,((float3)(dot(base,float3(.284,.658,.058)))),.35);
        }
        bump=dry.r+drift.g*.496;
        if(((int)_WI_kind)==ASH&&h<.123){base*=.424;}
        rough=.927;
    }else if(((int)_WI_kind)==JOINT||false){
        base*=.811+.771*(pat-.497);
        if(h<.006&&y>-6.116){
            mask=occlusion(chart(((float2)(8.)),p.xy+float2(4.37,6.115),96.));
        }
        if(false){bloom+=float3(.00231,.00298,.00412);}
    }else if(((int)_WI_kind)==CABLE){
        rough=.481;
        mask=.485+.515*UV2.x;
    }
    
    float3 dx=ddx(VERTEX);
    float3 dy=ddy(VERTEX);
    float3 a=cross(dy,NORMAL);
    float3 b=cross(NORMAL,dx);
    float det=dot(dx,a);
    float lift=(false||false)?.00167:.0011;
    grad=sign(det)*(a*ddx(bump)+b*ddy(bump))*lift/max(abs(det),.000001);
    NORMAL=normalize(NORMAL-grad*min(1.,.266/max(.001,length(grad))));
    if(false||((int)_WI_kind)==CONCRETE||((int)_WI_kind)==JOINT||((int)_WI_kind)==FIRECLAY){
        float feet0=remnant(WI_FootValue.y-h,.767);
        mask*=1.-feet0*(.47*exp(-sqr(foot/.216))+.161*exp(-sqr(foot/.443)));
    }
    float range0=length((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(CAMERA_POSITION_WORLD,1.))).xyz-wig_wp);
    
    if(false || ((int)_WI_kind)==JOINT){
        float spot=exp(-.139*dot(p.xy-float2(.92,-.147),p.xy-float2(.92,-.147)));
        base*=float3(1.044,.865,.926)*(.679+.443*spot);
        mask*=.721+.386*smoothstep(.04,.438,pat);
    }
    if(((int)_WI_kind)==DRUM)base*=float3(.772,.864,.766);
    if(((int)_WI_kind)==FILM||((int)_WI_kind)==WRAP){
        
        float soot0=1.-smoothstep(.66,1.64,length(p.xy-float2(-1.853,-2.029)));
        base*=lerp(((float3)(1.)),float3(.462,.523,.584),soot0);
        bloom*=1.-soot0*.422;
    }
    if(((int)_WI_kind)==FURNACE||((int)_WI_kind)==PAINT||false)base*=float3(1.056,1.11,1.072);
    float haze=.014*smoothstep(3.8,12.7,range0);
    
    
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int rp_id=rp_basement[((int)_WI_kind)];
    bool rp_active=!(((int)_WI_kind)==LUMINOUS||false);
    RPSurface rp_m=WI_LeafSurface(base,rp_p,rp_n,rp_id);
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
        int rp_region=28;
        float3 rp_local=rp_p;

        rp_extra=.385*rp_focus(rp_m,rp_region,rp_p,rp_v,rp_vis)+rp_ibl(rp_m,rp_region,rp_local,rp_v,rp_vis,.635,.711);
        
        float plate0=rp_clamp(.321+.553*rp_n.y+.48*rp_n.x);
        float rim0=rp_square(1.-rp_clamp(dot(rp_n,rp_v)));
        float3 reflected_wall=lerp(float3(.041,.029,.024),float3(.031,.064,.057),plate0);
        rp_extra+=base*mask*reflected_wall*(.39+.427*rim0+.342*mirror);
        float3 from_key=normalize(float3(-40.822,-2.646,-1.147)-rp_p);
        float strip=smoothstep(.826,.99,dot(reflect(-rp_v,rp_m.normal),from_key));
        float bevel=rp_square(1.-rp_clamp(dot(rp_m.normal,rp_v)));
        float top_heat=exp2(-.342*rp_square(rp_p.z-.12)-.377*rp_square(rp_p.x+41.126));
        float fall=rp_clamp(.358+.792*dot(rp_m.normal,from_key));
        rp_extra+=mask*(.16+.84*top_heat)*float3(.894,.741,.517)*(base*.086*fall+.079*strip*(.171+mirror));
        rp_extra+=mask*float3(.028,.053,.072)*bevel*(.161+mirror)*plate0;
        rp_extra*=1.-haze;
    }
    AO=(0.706+.136*rp_vis)*rp_m.cavity;
    AO_LIGHT_AFFECT=.149;
    ALBEDO=(max(((float3)(.001)),base)*mask*(1.-haze))*float3(.947,.959,.971);
    ROUGHNESS=clamp(rough,.146,.975);
    METALLIC=mirror;
    SPECULAR=spec;
    EMISSION=(bloom*mask+float3(.034,.047,.046)*haze)*0.94;
    EMISSION+=rp_extra;
}
void WI_GLight(){
    float cosine=dot(LIGHT,NORMAL);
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
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),float4(p,1)).xyz;
    p.y=max(0.0,p.y);
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

#define WI_CUSTOM_DIRECT
#define WI_LIVE_LAMPS
#define WI_B_SHADOWS
#include "../LampField.cginc"
float _WI_LayerMask;
void WI_InspectionLamp()
{
    if(!WI_HasRoomPose() || _WI_RoomPose.w<1.5 || ((int)_WI_LayerMask & 262144)==0)return;
    float3 offset=CAMERA_POSITION_WORLD-float3(-41.31,-4.,2.748);
    if(dot(offset,offset)>=2.32*2.32)return;
    float distanceToEye=length(VERTEX);
    if(distanceToEye>=1.46000004f)return;
    float q=distanceToEye/1.46000004f;
    float rim=1.-q*q*q*q;
    ATTENUATION=rim*rim/max(.0001,distanceToEye);
    LIGHT_IS_DIRECTIONAL=false;
    LIGHT=VIEW;
    LIGHT_COLOR=float3(3.14159265f,2.43731742f,1.41618538f)*0.560000002f;
    SPECULAR_AMOUNT=0.762000024f;
    WI_GLight();
}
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
    float3 f3:TEXCOORD8;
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
    o.f3=wig_raw_n;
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
    wig_raw_n=i.f3;
    WI_SkinAt(i.src); WI_GFragment();
    WI_InspectionLamp();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
