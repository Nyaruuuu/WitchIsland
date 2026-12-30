// Built from House/B/Cells/pigments.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/B_Cells_pigments_s94"
{
    Properties
    {
        _WI_lock_case ("lock_case", Float) = 0.0
        [HideInInspector] _WI_home_space_0 ("home_space 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_1 ("home_space 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_2 ("home_space 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_home_space_3 ("home_space 3", Vector) = (0,0,0,0)
        _WI_kind ("kind", Float) = 0
        _WI_axes ("axes", Vector) = (0,0,0,0)
        _WI_clear_half ("clear_half", Vector) = (0,0,0,0)
        _WI_division ("division", Vector) = (0,0,0,0)
        _WI_body ("body", Vector) = (0,0,0,0)
        [NoScaleOffset] _WI_chisel ("chisel", 2D) = "white" {}
        [NoScaleOffset] _WI_streak ("streak", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_silt ("silt", 2D) = "white" {}
        [NoScaleOffset] _WI_dregs ("dregs", 2D) = "white" {}
        [NoScaleOffset] _WI_cloud ("cloud", 2D) = "white" {}
        [NoScaleOffset] _WI_cinder ("cinder", 2D) = "white" {}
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
float _WI_lock_case;
float4 _WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3;
float _WI_kind;
float4 _WI_axes;
float4 _WI_clear_half;
float3 _WI_division;
float4 _WI_body;
Texture2D _WI_chisel;
Texture2D _WI_streak;
Texture2D _WI_patina;
Texture2D _WI_hammer;
Texture2D _WI_silt;
Texture2D _WI_dregs;
Texture2D _WI_cloud;
Texture2D _WI_cinder;
Texture2D _WI_umbra;
float3 _WI_feet;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;
static float3 wig_raw_pos;


int row_at(float along){
    return int(step(_WI_division.x,along)+step(_WI_division.y,along)+step(_WI_division.z,along));
}

void WI_GVertex(){
    wig_raw_pos=VERTEX;
    wig_wp=(WI_Mul((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul(((float3x3)((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),MODEL_MATRIX)))),NORMAL);
}
float sqr(float a){return a*a;}
float band(float t,float w){return 1./(1.+sqr(t/w));}
float peak(float t){return clamp(t,0.,1.);}
float stone_relief(float3 p,float3 n){
    float2 spot=((float2)(0.));
    float z=-p.z;
    float ax=abs(p.x);
    if(ax>_WI_body.y-.067){
        int idx=row_at(z);
        float row=float(idx);
        float halfwidth=_WI_clear_half[idx];
        float slot=row+step(0.,p.x)*4.;
        float across=sign(p.x)*(p.z+_WI_axes[idx]);
        float d=ax-_WI_body.y;
        float start=0.;
        float a=0.;
        if(abs(n.x)>.69){
            if(d>_WI_body.z-_WI_body.y-.124){start=2.;a=halfwidth+across;}
            else if(d<.21){a=halfwidth-across;}else return 1.;
        }else if(abs(n.z)>.69&&abs(across)>halfwidth-.133){
            if(across<0.){start=1.;a=d;}else{start=3.;a=_WI_body.z-ax;}
        }else return 1.;
        spot=float2(1290.+306.*start+max(0.,a)*47.,416.+slot*196.+p.y*47.);
    }else if(abs(n.x)>.7&&abs(ax-_WI_body.x)<.026){
        spot=float2(1290.+48.*clamp(12.45-z*sign(p.x),0.,24.88),8.+196.*step(0.,p.x)+46.*p.y);
    }else return 1.;
    float3 v=_WI_umbra.Sample(WI_trilinear_clamp_sampler,spot/float2(2560.,2048.)).rgb;
    float l=dot(v,float3(.61,.255,.135));
    return lerp(.38,1.,l*l*(2.-l));
}

static const int rp_basement[16]={
    RP_STONE,RP_STONE,RP_SLATE,RP_SOIL,RP_LIME,RP_WOOD,RP_STAVE,
    RP_VARNISH,RP_PAINT,RP_GILT,RP_IRON,RP_STEEL,RP_BRASS,RP_WATER,
    RP_PAINT,RP_PAINT};
void WI_GFragment(){
    float3 n=normalize(wig_wn);
    float3 view=normalize((WI_Mul((WI_Mul(float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3),INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz);
    float3 r=reflect(-view,n);
    float nv=clamp(dot(VIEW,NORMAL),.0,1.);
    float edge=pow(1.-nv,3.);
    float3 base=COLOR.rgb;
    float3 bloom=((float3)(0.));
    float rough=.864;
    float mirror=.0;
    float spec=.163;
    float h=wig_wp.y;
    float ax=abs(wig_wp.x);
    float ay=abs(wig_wp.z);
    float room=smoothstep(_WI_body.x+.075,_WI_body.y+.125,ax);
    float3x3 toBay=(float3x3)float4x4(_WI_home_space_0,_WI_home_space_1,_WI_home_space_2,_WI_home_space_3);
    float3 wiTimber=wig_wp+mul(WI_LeafDelta,toBay);
    float3 closedNormal=mul(WI_LeafInverse(mul(toBay,n)),toBay);
    float2 wall_uv=abs(closedNormal.x)>abs(closedNormal.z)?float2(-wiTimber.z,wiTimber.y):wiTimber.xy;
    if(abs(closedNormal.y)>.66){wall_uv=wiTimber.xz;}
    if((((int)_WI_kind)==1||((int)_WI_kind)==2)&&abs(wiTimber.x)>_WI_body.y-.077){
        float bay=float(row_at(-wiTimber.z))+step(0.,wiTimber.x)*4.;
        wall_uv+=float2(.863*bay,.479*bay);
    }
    float2 v=UV;
    float3 air=_WI_cloud.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.258,.349)).rgb;
    float3 wear=_WI_dregs.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.51,.527)+.034*air.rb).rgb;
    float mask=1.;
    
    float2 ab=clamp((UV2-((float2)(.101)))/.798,((float2)(0.)),((float2)(1.)));
    if(((int)_WI_kind)==0||((int)_WI_kind)==1){
        bool cold=((int)_WI_kind)==1;
        float3 rock=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.824,.876)).rgb;
        float3 tiny=_WI_cinder.Sample(WI_trilinear_repeat_sampler,wall_uv*float2(.917,.953)).rgb;
        float small=rock.b-.5;
        float xsign=step(.501,rock.g*.366+air.g*.399+tiny.g*.235);
        float smoothshade=clamp(.918+.723*(rock.r-.43)+.466*(air.r-.5)+.283*(tiny.r-.5)+.044*xsign,.63,1.31);
        float mineral=smoothstep(.399,.93,air.g*.68+rock.g*.32);
        float wash=smoothstep(.354,.742,air.b*.57+tiny.b*.43);
        float salt=.49*smoothstep(.52,.63,wear.r)*wash+.57*wear.g;
        float drops=wear.b*(.49+pow(1.-smoothstep(.0,.81,h),2.));
        float3 chroma=cold?lerp(float3(.812,.903,1.02),float3(1.09,1.13,1.136),mineral):lerp(float3(.786,.876,.871),float3(1.235,1.017,.883),mineral);
        base*=smoothshade*chroma*(1.-.093*salt-.047*drops);
        base+=float3(.02,.021,.023)*mineral*max(small*4.,.0);
        float grime=smoothstep(.0,.83+air.r*.39,h);
        base*=lerp(cold?float3(.434,.561,.708):float3(.483,.414,.396),((float3)(1.)),grime);
        rough=.818+.119*grime-.184*salt+.073*small;
        spec=.209+.214*(1.-grime);
        mask=stone_relief(wig_wp,n);
        if(cold){
            int idx=row_at(-wig_wp.z);
            float border=abs(-wig_wp.z-_WI_axes[idx]);
            float lateral=abs(n.x)>.71?_WI_clear_half[idx]-border:min(ax-_WI_body.y,_WI_body.z-ax);
            float corner=smoothstep(.0,.628,max(0.,lateral));
            base*=.536+.464*corner;
            float leaks=(1.-smoothstep(.072,.83,lateral))+.81*smoothstep(2.28,3.458,h);
            float stains=smoothstep(.461,.644,wear.r*.324+air.r*.561+wear.g*.215);
            base*=1.-clamp(stains*leaks*.174,.0,.557);
            float sponge=clamp(.7*wear.g+.27*air.g+.36*tiny.g,0.,1.);
            float brush=smoothstep(.605,.75,sponge)*(.052+.156*clamp(leaks,.0,1.));
            base*=1.-brush;
            base=lerp(base,((float3)(dot(base,float3(.24,.46,.30)))),.154);
            base*=float3(1.022,.969,.939);
            base*=.817+.196*smoothstep(.544,.943,air.r+air.b*.589);
            base+=(.026*float3(.5,.761,.829))*smoothstep(.573,.705,tiny.r*.51+rock.b*.49);
            base*=lerp(float3(1.03,1.04,1.082),float3(.379,.487,.629),smoothstep(2.097,3.515,h));
            bloom+=float3(.002,.0034,.0076)*(1.-grime)+float3(.003,.007,.011)*mineral*.39;
        }else{
            
            float flame_z=min(min(abs(wig_wp.z),abs(wig_wp.z-4.24)),abs(wig_wp.z+8.48));
            float falloff=exp(-sqr(flame_z*1.085)-sqr((h-1.733)*.953));
            bloom+=float3(.096,.041,.016)*falloff*(.23+air.y*.751)*smoothstep(2.167,2.417,ax);
            float soot=exp(-sqr(flame_z*.832)*1.8)*(smoothstep(2.25,4.18,h))*(.576+tiny.g*.82);
            base*=1.-.32*soot;
            base=lerp(base,((float3)(dot(base,float3(.32,.5,.18)))),.17);
            base*=lerp(float3(.94,1.067,1.139),float3(.129,.205,.351),smoothstep(2.467,4.784,h));
            bloom+=float3(.0027,.0061,.012)*smoothstep(2.662,3.884,h)*(.472+mineral)*(.28+.72*abs(n.x));
            float shadowinside=1.-smoothstep(8.246,10.491,wig_wp.z);
            base*=.78+.22*shadowinside;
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
            base+=chalk*(cold?float3(.134,.176,.181):float3(.127,.081,.059))*(.22+.794*sing);
            float dab=1.-smoothstep(.023,.059,abs(ab.y-.57+((tiny.r-.5)*.577)));
            base+=dab*float3(.031,.03,.026)*smoothstep(.525,.719,rock.g)*.342;
        }
        base*=1.+.266*small;
        bloom+=base*(.024+.049*edge);
    }else if(((int)_WI_kind)==2||((int)_WI_kind)==3){
        bool cellar=((int)_WI_kind)==2;
        float2 f=wig_wp.xz;
        float3 shade=_WI_umbra.Sample(WI_trilinear_clamp_sampler,(float2(f.x+9.75,11.-f.y)*64.+8.)/float2(2560.,2048.)).rgb;
        float occlusion=peak(.02+shade.r*1.02);
        float shade_mix=cellar?(.399+.601*shade.g):(.187+.478*shade.g+.335*shade.b);
        mask=clamp((.152+.848*occlusion*occlusion)*shade_mix,.055,1.);
        float3 stone=_WI_chisel.Sample(WI_trilinear_repeat_aniso4_sampler,v*1.379).rgb;
        float3 grains=_WI_silt.Sample(WI_trilinear_repeat_sampler,f*float2(.58,.627)).rgb;
        float surface=air.g*.31+air.b*.34+.259*grains.g+.093*wear.r;
        float flecks=.456*grains.r+.228*stone.r+.316*air.r;
        float shallow=smoothstep(.407,.669,surface)+.27*smoothstep(.474,.486,surface+.06*(wear.r-.5));
        if(cellar){
            float plate=peak(.23+shallow*.611+.147*air.r+.092*grains.b);
            base*=clamp(.899+(flecks-.43)*1.36+.18*(stone.r-.47),.61,1.329)*float3(1.,1.07,1.09);
            base*=lerp(float3(.668,.718,.773),float3(1.03,1.083,1.064),air.g);
            spec=.248+.383*plate;
            rough=.743-.316*plate+.076*stone.b;
            float edge0=.033+.133*edge;
            float cut=1.-smoothstep(.063,.445,abs(r.x-.48*sign(wig_wp.x))+.087*grains.g);
            float sheen=band(r.y-(.347+.052*(stone.r-.5)),.117);
            float reflection=dot(r,normalize(float3(-.594*sign(wig_wp.x),.528,-.061)));
            bloom+=float3(.217,.355,.483)*edge0*(.277+cut*.688+sheen*.447)*plate;
            bloom+=float3(.071,.115,.123)*pow(peak(reflection),8.)*plate*plate*.53;
            bloom+=float3(.012,.025,.042)*smoothstep(.44,.52,surface)*plate*(.441+air.b);
            int idx=row_at(-wig_wp.z);
            float row=float(idx);
            float lateral=sign(wig_wp.x)*(wig_wp.z+_WI_axes[idx]);
            float side=step(0.,wig_wp.x);
            float k0=(row==2.&&side==0.)||(side==1.&&row!=2.)?1.:-1.;
            float lightwell=exp(-sqr((ax-_WI_body.z+1.705)*.819)-sqr((lateral-k0*(_WI_clear_half[idx]-1.469))*.895));
            float polished=smoothstep(.43,.493,grains.g*.445+grains.r*.37+wear.r*.185);
            bloom+=float3(.084,.119,.126)*lightwell*(.18+plate*polished*1.129);
            bloom+=float3(.051,.075,.078)*sheen*polished*lightwell;
            float spill=step(.079,UV2.x)*(1.-smoothstep(.018,.076,min(ab.y,1.-ab.y)));
            float glaze=smoothstep(.529,.579,.334*grains.b+.304*air.g+.362*grains.r);
            bloom+=float3(.072,.098,.118)*glaze*spill*(.213+.624*lightwell+.17*plate);
        }else{
            base*=clamp(.729+1.21*(grains.r-.488)+.573*(air.r-.522)+.149*(stone.g-.487),.451,1.31);
            base*=lerp(float3(.78,.91,.94),float3(1.146,1.025,.97),air.b);
            base*=float3(.857,1.11,1.07)*(.968-.16*wear.g);
            float dust=smoothstep(.526,.565,.495*grains.b+.367*grains.r+.138*air.b);
            float gleam=exp(-sqr((ax-1.737)*.957)-sqr((wig_wp.z-4.434)*.774));
            float mica=smoothstep(.412,.569,.404*grains.b+.33*grains.r+.266*stone.b);
            bloom+=float3(.099,.054,.019)*gleam*(.421+.957*mica);
            base+=float3(.031,.023,.007)*dust;
            base*=1.-.313*smoothstep(1.21,2.5,ax+.332*wear.r);
            rough=.841-.21*shallow;
            spec=.183+.207*shallow;
            bloom+=float3(.018,.019,.021)*(.22+peak(shallow)*.42)*(.45+edge);
        }
        if(WI_FootValue.y<1.6){
            float dz=abs(WI_FootValue.y-h);
            float2 delta=wig_wp.xz-WI_FootValue.xz;
            float dot2=dot(delta,delta)/(.026+dz*.143);
            mask*=1.-(.726*exp(-dot2)+.21*exp(-dot2*.209))*(1.-smoothstep(.0,.545,dz));
        }
    }else if(((int)_WI_kind)==4){
        base*=.83+.36*air.g;
        if(ax>_WI_body.y-.065 && h>.015){base*=float3(1.04,1.21,1.11)*(.86+.42*wear.r);}
        if(h>2.83 && ax<2.814)base*=.54;
        rough=1.;
        spec=.016;
        if(h<.049)base*=.669;
        bloom+=base*.051;
    }else if(((int)_WI_kind)<10){
        float3 grain=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.567,.94)).rgb;
        float3 fissure=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(.619,.883)).rgb;
        float3 micro=_WI_streak.Sample(WI_trilinear_repeat_aniso4_sampler,v*float2(1.978,2.73)).rgb;
        float lightgrain=.196*(micro.r-.5)+.917*(grain.r-.5)+.327*(grain.g-.5);
        float scar=clamp(.97+1.587*lightgrain+.321*(air.r-.451),.39,1.59);
        float scratch=pow(max(0.,grain.b-.442)*1.752,2.);
        base*=scar;
        spec=.263;rough=.709-(micro.b-.5)*.33;
        if(((int)_WI_kind)==8 || ((int)_WI_kind)==9){
            float2 xy0=float2(-wig_raw_pos.z,wig_raw_pos.y);
            float3 old=_WI_patina.Sample(WI_trilinear_repeat_aniso4_sampler,xy0.yx*float2(.614,1.288)).rgb;
            float distress=fissure.r*1.104+old.r*.688+.209*wear.r;
            distress*=.704+smoothstep(.13,.71,old.b)*.24+(.282*(1.-smoothstep(.077,.494,wig_raw_pos.y)));
            if(((int)_WI_kind)==8){
                float3 weathered=lerp(float3(.006,.003,.018),float3(.045,.022,.041),.543*old.b);
                base=lerp(base*float3(1.001,1.23,1.071),weathered,smoothstep(.22,.791,distress)*.957);
                base*=1.-.569*peak(old.g+.314*fissure.g);
                float3 pock=_WI_hammer.Sample(WI_trilinear_repeat_sampler,xy0*float2(2.2,1.149)).rgb;
                float exposed=smoothstep(.736,.851,pock.b*.324+old.r*.33+fissure.r*.31+wear.g*.14);
                base=lerp(base,float3(.056,.036,.027)*(.73+grain.r),exposed*.69);
                base+=float3(.039,.081,.079)*smoothstep(.717,.84,fissure.b)*.717;
                base*=.949+.341*old.b-.217*(smoothstep(.26,.36,grain.b)-smoothstep(.38,.47,grain.b));
                rough-=.203*old.b;
                float dryedge=smoothstep(.621,.793,grain.g*.376+wear.r*.374+old.b*.329);
                base+=float3(.068,.08,.045)*dryedge;
                bloom+=float3(.0037,.009,.011)*(.452+old.b)*(.694+.646*grain.g);
            }else{
                base=lerp(base,float3(.022,.044,.061),peak(distress+.47*old.g)*.709);
                bloom+=base*.044;
            }
        }else if(((int)_WI_kind)==7){
            base*=1.+.128*n.y;
            if(UV2.x>.002&&UV2.y>.63&&UV2.y<.968&&n.y>.815){
                float3 vis=_WI_umbra.Sample(WI_trilinear_clamp_sampler,UV2).rgb;
                mask*=.052+.948*smoothstep(.049,.986,.514*vis.r+.486*vis.g);
            }
            float high=band(r.y-.344+(grain.r-.5)*.097,.093);
            bloom+=float3(.062,.068,.075)*(.205+.96*high)*(.31+.49*grain.b)*max(.0,n.y)*room;
            base*=float3(1.07,1.,.927);
            float nick=smoothstep(.656,.772,grain.b)*smoothstep(.449,.57,grain.g);
            nick+=.318*smoothstep(.622,.747,micro.b)*smoothstep(.453,.548,micro.g);
            bloom+=float3(.119,.127,.147)*nick*(.183+.724*high);
            rough=.589-.096*grain.g;
            spec=.351;
            bloom+=float3(.023,.029,.033)*(.142+edge*1.119)*(.28+grain.g);
        }else{
            base*=(1.-.13*fissure.r)*float3(1.075,1.03,.941);
            float flush=band(r.y-.169+.126*(grain.r-.5),.073)*room;
            bloom+=float3(.037,.037,.046)*flush*(.561+grain.r);
            base*=float3(.945,.959,.967);
            float touched=band(r.y-.27+.105*(grain.g-.5),.089);
            if(((int)_WI_kind)==5&&ax>_WI_body.x-.688&&ax<_WI_body.y){
                bloom+=float3(.043,.031,.018)*(.517+grain.g)*(.25+.75*touched)*(1.-room);
            }
            if(((int)_WI_kind)==6)base+=float3(.042,.029,.017)*grain.r;
            rough=.673+.091*fissure.g;
        }
        bloom+=base*edge*.08+float3(.006,.004,.003)*scratch;
        mask*=.64+.36*smoothstep(.0,.122,h);
    }else if(((int)_WI_kind)<=12){
        bool brass=((int)_WI_kind)==12;
        float3 plate=_WI_hammer.Sample(WI_trilinear_repeat_sampler,v*float2(1.825,2.163)).rgb;
        float dent=plate.r-.46;
        float oxide=plate.b*.53+.47*wear.r;
        float blacken=((int)_WI_kind)==10?.385:.181;
        mirror=brass?.47:(((int)_WI_kind)==11?.582:.45);
        spec=brass?.723:.568;
        rough=(brass?.401:(((int)_WI_kind)==11?.344:.491))+.174*dent+.176*(oxide-.5);
        base*=.667+.765*dent-.635*blacken*oxide;
        base+=float3(.062,.022,.011)*oxide*blacken;
        float silver=band(r.y-.427+.156*dent,.081)+.618*band(r.y+.265+.054*dent,.113);
        float bright=band(r.y-.376+.122*dent,.028);
        float flare=pow(peak(dot(r,normalize(float3(.438*sign(wig_wp.x),.337,-.73)))),21.);
        float blade=pow(peak(dot(r,normalize(float3(.377*sign(wig_wp.x),.673,.639)))),19.);
        float aperture=band(r.z+.228-.051*dent,.062)*peak(r.y+.6);
        float shimmer=.029+.268*edge+.502*silver+1.621*bright+2.483*blade+.592*aperture+1.338*flare;
        float3 tint=brass?float3(.251,.156,.067):lerp(float3(.194,.152,.119),float3(.162,.196,.236),room);
        bloom+=tint*shimmer*(.314+plate.g*.814)*(((int)_WI_kind)==10?.493:1.);
        float polish=band(dot(r,normalize(float3(-.818,.455,-.491)))+.059*dent,.064);
        bloom+=float3(.238,.224,.205)*polish*(.347+.781*plate.g)*(((int)_WI_kind)==11?.879:.417);
        bloom+=base*(.087*edge+.008);
    }else if(((int)_WI_kind)==13){
        float2 u=wig_wp.xz*float2(1.34,1.11);
        float3 ripple=_WI_cloud.Sample(WI_trilinear_repeat_sampler,u+TIME*float2(.003,-.014)).rgb;
        rough=.183+(ripple.r-.55)*.145;
        base*=.57;
        float shimmer=band(r.y-.345+(ripple.g-.5)*.27,.089);
        bloom+=float3(.055,.072,.102)*(.24+edge+shimmer*.51);
        spec=.631;
    }else if(((int)_WI_kind)==14){
        bloom+=base*float3(.137,.061,.021);
        rough=.684;
    }else{
        base*=.003;spec=0.;
        bloom=float3(3.717,1.363,.182)*(.878+.14*sin(TIME*9.+wig_wp.z*4.));
    }
    
    
    
    
    if(((int)_WI_kind)<14){
        float trim=smoothstep(2.184,3.431,h);
        if(room>.0){
            float lower=1.-smoothstep(.25,1.782,h);
            float water=smoothstep(.315,.876,air.g*.56+wear.b*.44);
            if(((int)_WI_kind)==1||((int)_WI_kind)==2){
                base*=lerp(((float3)(1.)),float3(.698,.879,.821)*(.764+.474*water),room);
                base+=float3(.011,.029,.012)*lower*room*.513;
                bloom+=float3(.002,.009,.005)*lower*room;
            }
            
            
            float gleam=room*smoothstep(.661,.823,h)*(1.-smoothstep(.866,1.056,h));
            if(((int)_WI_kind)==5||((int)_WI_kind)==7||((int)_WI_kind)==10||((int)_WI_kind)==11){
                float rub=gleam*(.17+.83*max(.0,n.y))*(.348+.793*air.g);
                bloom+=float3(.032,.058,.065)*rub;
                base*=1.+room*.066;
            }
            if(((int)_WI_kind)==1){
                float wet0=smoothstep(.25,.767,wear.r*.53+air.g*.47);
                base*=lerp(((float3)(1.)),float3(.974,.968,1.022)*(.658+.794*wet0),room);
            }
            if(((int)_WI_kind)==2)base*=lerp(((float3)(1.)),float3(1.131,1.056,1.186),room);
            if(((int)_WI_kind)==1)base*=lerp(((float3)(1.)),float3(1.032,1.076,.964),room);
            if(((int)_WI_kind)==2)bloom+=float3(.005,.009,.012)*room;
            if(((int)_WI_kind)==7 || ((int)_WI_kind)==11){
                base*=lerp(((float3)(1.)),float3(.834,.897,.824),room);
                bloom+=float3(.039,.036,.028)*room*smoothstep(.793,.855,h)*(.29+.71*edge);
            }
            mask*=1.-.493*trim*room;
            if(((int)_WI_kind)==2)mask*=.76;
        }
        if(room<1.){
            float cold=1.-room;
            float cone=smoothstep(1.982,3.363,h);
            float rim_wall=smoothstep(1.712,2.659,ax);
            mask*=1.-(.111+.284*rim_wall+.141*cone)*cold;
            float pool=exp2(-.343*min(pow(abs(wig_wp.z-4.24),2.),min(wig_wp.z*wig_wp.z,pow(abs(wig_wp.z+8.48),2.))));
            float reflected=cold*(.171+.829*pool)*exp2(-.41*(h-1.4)*(h-1.4));
            if(((int)_WI_kind)==0||((int)_WI_kind)==5||((int)_WI_kind)==8){
                bloom+=reflected*float3(.089,.057,.028)*(.231+.714*wear.r);
            }
            if(((int)_WI_kind)==8)base*=lerp(((float3)(1.)),float3(.92,1.15,1.07),cold);
            if(((int)_WI_kind)==3)bloom+=float3(.023,.026,.019)*reflected;
            if(((int)_WI_kind)==0){
                base*=lerp(((float3)(1.)),float3(.968,.771,.796),cold);
                bloom+=float3(.004,.005,.014)*cone*cold;
            }
            if(((int)_WI_kind)==8){
                base*=lerp(((float3)(1.)),float3(.673,.820,.971),cold);
                bloom+=float3(.004,.011,.017)*cold*(.46+.88*wear.g);
            }
            if(((int)_WI_kind)==6||((int)_WI_kind)==5)base*=lerp(((float3)(1.)),float3(.756,.854,.841),cold);
            if(((int)_WI_kind)==3)base*=lerp(((float3)(1.)),float3(.691,.744,.689),cold);
            if(((int)_WI_kind)==5||((int)_WI_kind)==6)mask*=1.-.269*cold;
            if(((int)_WI_kind)==2||((int)_WI_kind)==3)mask*=1.-.152*cold;
        }
    }
    
    if(_WI_lock_case>.5 && (((int)_WI_kind)==10 || ((int)_WI_kind)==12)){
        float brass=((int)_WI_kind)==12?1.0:.746;
        float3 satin=float3(.453,.28,.126)*(.624+.793*air.r);
        base=lerp(base,satin,brass*.733);
        float tick=band(r.y-.171+(wear.r-.5)*.052,.093);
        bloom+=float3(.226,.142,.066)*(.314+edge*.891+max(0.,n.y)*.822+tick*.43)*brass*(.68+.738*wear.g);
        rough=.389;
        mirror=.375;
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int rp_id=rp_basement[((int)_WI_kind)];
    bool rp_active=!(((int)_WI_kind)==15);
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
        int rp_region=27;
        float3 rp_local=rp_p;

        rp_extra=.479*rp_focus(rp_m,rp_region,rp_p,rp_v,rp_vis)+rp_ibl(rp_m,rp_region,rp_local,rp_v,rp_vis,.737,.776);
        float lantern_height=exp2(-.941*rp_square(h-1.83));
        float reflected_slate=rp_clamp(.43+.57*rp_n.y);
        rp_extra+=base*mask*float3(.026,.047,.074)*(.291+.709*reflected_slate)*(.537+.463*room);
        rp_extra+=base*mask*float3(.063,.032,.014)*lantern_height*(1.-reflected_slate);
        float graze0=rp_square(1.-rp_clamp(dot(rp_v,rp_m.normal)));
        float3 lamp0=rp_p.x> -2.431?float3(.294,-3.561,16.338):float3(-4.946,-3.561,17.27);
        if(rp_p.x< -10.752)lamp0=rp_p.x> -14.562?float3(-14.112,-3.561,16.223):float3(-14.926,-3.561,16.752);
        if(rp_p.z<10.7)lamp0.z=21.308-lamp0.z;
        float3 dir0=lamp0-rp_p;
        float wall0=rp_clamp(.41+.645*dot(normalize(dir0),rp_m.normal));
        float gloss0=pow(rp_clamp(dot(reflect(-rp_v,rp_m.normal),normalize(dir0))),24.);
        float pool0=exp2(-.298*dot(dir0,dir0));
        rp_extra+=mask*pool0*float3(1.,.559,.247)*(.193*base*(.071+wall0)+.073*graze0*mirror+.263*gloss0*(mirror+.132));
    }
    AO=(0.79+.136*rp_vis)*rp_m.cavity;
    AO_LIGHT_AFFECT=.149;
    ALBEDO=(base*mask)*float3(.826,.874,.964);
    ROUGHNESS=clamp(rough,.112,.971);
    METALLIC=mirror;
    SPECULAR=spec;
    EMISSION=(bloom*mask)*.756;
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
#define WI_LIVE_LAMPS
#define WI_B_SHADOWS
#define WI_TORCH_SHADOW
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
