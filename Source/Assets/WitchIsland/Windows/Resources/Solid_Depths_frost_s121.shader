// Built from House/Depths/frost.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "Hidden/WitchIsland/Solid_Depths_frost_s121"
{
    Properties
    {
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
        _WI_area ("area", Float) = 0
        _WI_vault ("vault", Float) = 0.0
        _WI_open ("open", Float) = 0.0
        _WI_safe ("safe", Float) = 0.0
        _WI_aid ("aid", Float) = 0.0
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
            #pragma vertex WI_Filtered
            #pragma fragment WI_Frag
#include "Assets/WitchIsland/Art/Shaders/Chroma.cginc"
#include "Assets/WitchIsland/Art/Shaders/Coordinates.cginc"
Texture2D _WI_grain;
Texture2D _WI_wash;
Texture2D _WI_plate;
Texture3D _WI_cells;
float3 _WI_visitor;
float _WI_area;
float _WI_vault;
float _WI_open;
float _WI_safe;
float _WI_aid;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_at;
static float3 wig_nrm;
static float3 wig_local;
static int wig_fabric;


static const int rp_joinery[32]={
    RP_WOOD,RP_STAVE,RP_IRON,RP_BRASS,RP_STONE,RP_ROCK,RP_LIME,RP_CLOTH,
    RP_VELVET,RP_HIDE,RP_SLATE,RP_CHINA,RP_VELVET,RP_PAPER,RP_LEAF,RP_GLASS,
    RP_PAINT,RP_PAINT,RP_GLASS,RP_LIME,RP_GLASS,RP_GLASS,RP_PAPER,RP_SLATE,
    RP_ICE,RP_STEEL,RP_ICE,RP_STEEL,RP_IRON,RP_WET,RP_WATER,RP_LIME};
bool rp_is_body(int rpv_stock){
    return rpv_stock<18||rpv_stock>21;
}

RPSurface rp_under_finish(RPSurface r,float3 ink,float3 macro_n,int stock,float alloy,float relief){
    bool worked=stock==2||stock==3||stock==25||stock==27||stock==28;
    if(worked){
        float seal=clamp(.85-alloy,.11,.79);
        r.colour=lerp(ink,r.colour,.57-seal*.26);
        r.metal=lerp(r.metal,alloy,.418+.261*seal);
        r.rough=clamp(r.rough+.093*seal,.119,.976);
    }else if(relief<1.){
        r.colour=lerp(ink,r.colour,relief);
    }
    r.normal=normalize(lerp(macro_n,r.normal,sqrt(relief)));
    return r;
}

float sq(float x){return x*x;}
float sat(float x){return clamp(x,0.,1.);}
float power2(float2 d){return dot(d,d);}
float power3(float3 d){return dot(d,d);}
float lobe(float3 n,float3 dir){return sat(dot(n,normalize(dir)));}
float glint(float3 n,float3 v,float3 l,float f){return pow(sat(dot(n,normalize(v+normalize(l)))),f);}
float hot(float3 p,float3 source){return power3(source-p);}
float shadow(float3 p){
    float3 d=p-WI_FootValue;
    return 1.-.598*exp2(-17.8*power2(d.xz)-6.*abs(d.y));
}
float soot(float3 p,float3 n,float3 origin,float3 scale,float step_len){
    float near=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*1.21*n)/scale).r;
    float far=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*3.04*n)/scale).r;
    return clamp(1.063-near*.685-far*.633,.289,1.);
}
float dust_hash(float2 a){
    float3 t=frac(a.xyx*float3(.12391,.10643,.1361));
    t+=dot(t,t.yxz+33.46);
    return frac(t.x*t.y+t.z*t.x);
}
float upper(float u,float start,float end){return 1.-smoothstep(start,end,u);}
float3 baseink(float3 a){return a*a*(.834+.166*a);}
float3 textile(float3 c,float2 uv,float3 p,float3 n,out float metal,out float gloss,out float rough){
    int m=wig_fabric;
    float3 al=baseink(c);
    float2 q=abs(n.y)>.672?p.xz:(abs(n.x)>.707?p.zy:p.xy);
    float3 brush=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.417).rgb;
    float3 hue=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.1471+brush.rg*.026).rgb;
    metal=0.;
    gloss=.08;
    rough=hue.g;
    if(m==0||m==1||m==15){
        float2 wood=uv*float2(.316,.481);
        if(m==1)wood=uv.yx*float2(.286,.51);
        float3 a=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood).rgb;
        float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood*float2(2.78,2.23)+.341).rgb;
        float figure=1.+(a.r-.491)*(m==15?.842:1.061)+(b.r-.5)*.38;
        float cut=smoothstep(.53,.69,a.r*.714+b.r*.286);
        gloss=(m==15?.631:.199)*(.633+.49*figure);
        rough=.7*a.r+.3*b.r;
        al*=lerp(float3(.89,.857,.873),float3(1.146,1.065,.934),a.g);
        al*=max(.153,figure+.173*cut+.22*(hue.g-.505));
    }else if(m==2||m==3||m==25||m==27){
        metal=m==3?.923:m==25?.882:.624;
        gloss=m==3?.86:m==25?.634:.413;
        float3 oxide=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.337+brush.br*.018).rgb;
        float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.611,1.58)+((float2)(.39))).rgb;
        al*=.604+.422*hue.g+.283*oxide.b+.26*(brush.g-.36)+.264*(scratch.r-.53);
        float rust=upper(.4*oxide.g+.36*scratch.g+.24*hue.g,.186,.349);
        al=lerp(al,al*float3(.51,.797,.822)+float3(.031,.027,.016),rust*.657);
        rough=.44*oxide.g+.36*scratch.g+.2*brush.g;
        gloss*=max(.31,1.+(rough-.5)*1.479);
    }else if(m==7||m==8||m==9||m==12||m==13){
        float weft=dot(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(1.57,2.035)).rg,float2(.7,.3));
        al*=.819+.198*weft+.165*hue.g;
        al+=al*upper(brush.r,.2,.62)*.026;
        gloss=m==9?.314:.07;
        if(m==8||m==12)al*=.856+.32*_WI_wash.Sample(WI_trilinear_repeat_sampler,q*4.).r;
    }else if(m==10){
        gloss=.416;metal=.317;
        al*=.811+.437*hue.g+.23*(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,uv*.518).b-.47);
    }else if(m==22){
        float4 art=_WI_plate.Sample(WI_trilinear_clamp_aniso4_sampler,uv);
        
        al=baseink(art.rgb)*al;
        gloss=.061;
    }else if(m==4){
        float2 grid=q*float2(2.089,4.716);
        grid.x+=.5*WI_Mod(floor(grid.y),2.);
        grid+=(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.921).gb-.48)*float2(.027,.059);
        float2 v=frac(grid);
        float seam=min(min(v.x,1.-v.x)*1.98,min(v.y,1.-v.y));
        float r=dust_hash(floor(grid));
        float fade=upper(length(fwidth(q)),.037,.183);
        float bed=lerp(1.,smoothstep(.011,.044,seam),fade);
        al*=.73+.38*r+.42*(hue.g-.42)+.316*(brush.g-.502);
        al*=lerp(float3(1.165,.839,.797),float3(.889,1.041,1.14),dust_hash(floor(grid)+.462));
        al*=.528+.468*bed;
        al*=1.+.594*(v.y-.5)*bed*fade*upper(seam,.043,.117);
        gloss=.129;
    }else if(m==5||m==6||m==23||m==24||m==29){
        float3 frost=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.567+brush.rg*.046).rgb;
        float mark=.48*hue.g+.31*brush.g+.21*frost.g;
        gloss=m==23?.247:.108;
        al*=.928+.73*(mark-.38)+.246*(frost.b-.492)+.243*(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*1.69).r-.528);
        if(m==24){
            al=lerp(baseink(c),al,.48);
            gloss=.428;
        }
        if(m==29)al*=lerp(float3(.98,.743,.64),float3(.817,1.138,.926),smoothstep(.29,.641,hue.g));
    }else if(m==11){
        gloss=.523;
    }else if(m==14){
        al*=.711+.588*brush.g;
    }
    return max(al,((float3)(.0001)));
}

float rp_linear_lamp(float3 eye,float3 normal0,float3 offset,float3 axis,float span,float softness){
    float3 ray=reflect(-eye,normal0);
    float c=dot(ray,axis);
    float u=(c*dot(ray,offset)-dot(axis,offset))/max(.006,1.-c*c);
    float3 q=offset+axis*clamp(u,-span,span);
    float t=dot(ray,q);
    float3 err=q-t*ray;
    float blur=.044+(.015+.141*softness*softness)*max(.017,t);
    float miss=dot(err,err)/(blur*blur);
    return smoothstep(.0,.17,t)*(.76*exp2(-miss)+.24*exp2(-.116*miss))/(1.+.042*dot(q,q));
}
float3 gleam(float3 n,float3 v,float3 al,float metal,float gloss,float texture_phase,float3 k){
    float3 refl=reflect(-v,n);
    float edge=pow(sat(1.-dot(n,v)),3.15);
    float contour=abs(refl.y-.04+.11*refl.x+.17*refl.z+.129*(texture_phase-.5));
    float sky=smoothstep(.215,.561,refl.y);
    float face=.25+.37*sky+.68*upper(contour,.032,.137)+.26*smoothstep(.612,.672,refl.y);
    float3 spec=lerp(((float3)(.224)),al*1.626+.196,metal);
    return gloss*(k*(edge*.43+float3(.118,.148,.19)*face)*spec);
}
void WI_GVertex(){
    wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_nrm=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_local=VERTEX;
    wig_fabric=int(round(COLOR.a*255.));
}

static const float3 ICE=float3(.413,.724,1.);
static const float3 GAS=float3(.404,.694,.847);
static const float3 GOLD=float3(.971,.692,.294);
float spot(float3 delta,float3 n,float3 view,float falloff,float shine){
    float s=lobe(n,delta);
    return (.083+.53*s+.406*smoothstep(.294,.786,s)+shine*.936*glint(n,view,delta,29.))/(1.+power3(delta)*falloff);
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
    float3 uvp=p;
    if(((int)_WI_area)==1)uvp.y-=_WI_open*3.956;
    float3 al=textile(COLOR.rgb,UV,uvp,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,uvp,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,wig_fabric==23||wig_fabric==24?.685:.912);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    float3 tint=float3(.07,.103,.148)*(.811+.193*n.y);
    float3 refl=reflect(-v,n);
    float up=sat(n.y);
    float ao=shadow(wig_at);
    float high=upper(p.y,1.,7.67);
    float dry=smoothstep(.03,.476,p.y);
    float3 pools=((float3)(0.));
    float bank=smoothstep(12.173,15.96,abs(p.x-41.94));
    
    
    
    float bay=floor((p.x-6.94+.00025)/4.2);
    float2 tile=float2(p.x-(9.04+4.2*bay),WI_Mod(p.z+51.321,9.58)-4.79);
    float crossing=upper(abs(p.z+27.51),3.107,4.512);
    float wings=bank*(1.-crossing);
    float stripe=smoothstep(.85,1.388,abs(tile.x));
    float side=abs(p.z+27.51);
    float endaisle=max(smoothstep(22.278,23.296,side),upper(abs(side-14.05),.462,1.463));
    float2 noise=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*.213).gb;
    if(((int)_WI_area)==0){
        float3 s=float3(27.72,-.27,-37.594);
        float a=soot(p,n,s,float3(28.56,8.415,20.91),.085);
        ao*=lerp(a,1.,smoothstep(13.47,14.072,abs(p.x-41.94)));
        ao*=1.-.608*(1.-_WI_safe)*upper(abs(p.x-46.343),.368,.627)*upper(abs(p.z+30.621),.312,.347)*upper(abs(p.y-1.287),.34,.465);
        ao*=1.-.517*(1.-_WI_aid)*upper(abs(p.x-45.499),.673,.881)*upper(abs(p.z+35.993),.168,.212)*upper(abs(p.y-1.78),.639,.783);
    }
    
    float3 from=float3(p.x<41.94?36.815:46.334,5.976,p.z< -28.342?-35.449:-20.402);
    float facing=spot(from-p,n,v,.121,gloss);
    tint+=GAS*1.115*facing*(1.-bank);
    float3 east=float3(p.x<41.94?28.733:55.128,4.992,p.z< -27.31?-34.7:-20.2);
    tint+=float3(.69,.826,.836)*spot(east-p,n,v,.167,gloss)*.879*(1.-bank);
    float3 top=float3(43.547,4.293,-29.817);
    float key=spot(top-p,n,v,.162,gloss);
    tint+=ICE*1.064*key;
    tint+=float3(.196,.332,.416)*exp2(-.152*sq(p.x-42.018))*(.379+.621*up)*(1.-crossing*.3);
    tint+=float3(.462,.644,.782)*spot(float3(47.846,3.182,-36.738)-p,n,v,.595,gloss)*1.18;
    tint+=GOLD*spot(float3(47.846,1.247,-37.57)-p,n,v,.874,gloss)*.829*_WI_vault;
    tint+=float3(.821,.881,.827)*spot(float3(46.297,1.509,-31.516)-p,n,v,2.862,gloss)*(.213+_WI_safe*.415);
    tint+=float3(.92,.742,.557)*spot(float3(45.596,1.786,-35.37)-p,n,v,2.52,gloss)*(.313+_WI_aid*.584);
    
    float3 tube=float3(p.x-tile.x,4.335,p.z-clamp(tile.y,-2.488,2.488));
    float crossinglight=spot(float3(p.x-tile.x,5.148,-27.521+3.*sign(p.z+27.521))-p,n,v,.213,gloss);
    tint+=float3(.404,.737,.976)*bank*(crossing*crossinglight*.944+(1.-crossing)*spot(tube-p,n,v,.307,gloss));
    tint+=ICE*lerp(.051,.14,stripe)*wings*(.486+.514*up);
    ao*=1.-.491*wings*up*(1.-stripe)*upper(p.y,.241,.431)*(1.-.774*endaisle);
    ao*=1.-.422*bank*upper(min(abs(p.z+52.6),min(abs(p.z+2.4),min(abs(p.x-6.94),abs(p.x-85.34)))),.06,.767)*up;
    ao*=.671+.329*max(dry,up*.839);
    tint*=.579+.421*high;
    float gate=upper(abs(p.x-41.94),2.736,4.4)*upper(abs(p.z+17.319),.714,1.912);
    tint+=gate*float3(.09,.082,.047)*(.441+.681*sat(dot(n,float3(.72,-.55,-.631))));
    tint+=_WI_open*float3(.594,.352,.096)*spot(float3(41.94,2.63,-16.1)-p,n,v,.713,gloss);
    if(((int)_WI_area)==1){
        float3 an=float3(-n.x,n.y,-n.z);
        float occ=soot(wig_local,an,float3(-2.36,-.08,-.56),float3(4.72,6.8,1.12),.02);
        float crease=soot(wig_local+float3(.076,.093,wig_local.z<0.?-.024:.024),an,float3(-2.36,-.08,-.56),float3(4.72,6.8,1.12),.02);
        ao*=.982*pow(occ,1.073)*(.429+.624*crease);
        tint*=float3(.761,.799,.781)*(.72+.314*lobe(n,float3(-.456,.8,-.425)));
        tint+=float3(.117,.143,.246)*exp2(-.732*sq(p.x-41.057)-.314*sq(p.y-4.292));
        tint+=float3(.046,.047,.041)*upper(abs(p.y-3.886),.986,3.24);
        tint+=float3(.103,.079,.03)*spot(float3(40.79,2.247,-20.146)-p,n,v,.115,gloss);
        pools+=float3(.034,.031,.013)*gloss*upper(abs(dot(normalize(float3(.48,.744,.341)),refl)-.29),.019,.16);
        if(p.y>6.8)ao*=.426;
    }
    if(wig_fabric==24){
        float snow=dot(noise,float2(.581,.419));
        float print0=smoothstep(.548,.778,snow+.101*sq(g));
        float track=upper(abs(p.x-42.),1.15,3.25);
        float2 stepdir=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*.517+((float2)(.39))).rg;
        float wind=upper(abs(p.z+27.51),1.,3.4);
        float lead=max(wind,track);
        float band=max(1.-stripe,upper(abs(tile.x)-.962,.039,.69));
        float deposit=sat(bank*(1.-crossing)*band*(1.-endaisle)+sat(1.-ao)*1.932+(.036+stepdir.g*.123)*(1.-lead));
        print0*=.073+.735*deposit;
        float rime=.063*sq(noise.y);
        float depth=1.;
        if(((int)_WI_area)==0){
            float3 dir=normalize(float3(-1.493,2.36,-.824));
            float3 rel=(p-float3(27.72,-.27,-37.594))/float3(28.56,8.415,20.91);
            float3 cast=dir/float3(28.56,8.415,20.91);
            depth=_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*.493).r*.593+_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*.909).r*.531+_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*1.471).r*.485;
            depth=clamp(1.043-1.437*depth,.271,1.);
            depth=lerp(depth,1.,bank);
        }else depth=.527+.473*smoothstep(.86,1.963,abs(tile.x)+.116*stepdir.g);
        ao*=lerp(depth,1.,.144+crossing*.518*bank);
        al=lerp(al,float3(.533,.693,.719),.336*print0*high+rime);
        al*=.79+.186*noise.g;
        tint*=.806+.107*stepdir.r;
        float spill=exp2(-.096*sq(p.z+33.563)-.0078*sq(p.x-45.463));
        tint+=float3(.202,.243,.263)*spill+.08*ICE*wind;
        tint+=float3(.129,.147,.132)*exp2(-.046*sq(p.x-41.94)-.023*sq(p.z+20.343));
        pools=float3(.039,.068,.088)*smoothstep(.142,.673,refl.y)*(.436*noise.x+.541*noise.y)*print0;
        pools+=float3(.018,.031,.043)*(.65+.38*g)*pow(sat(refl.y),1.49)*smoothstep(.123,.631,ao)*(.45+spill);
    }
    if(wig_fabric==3||wig_fabric==25||wig_fabric==2){
        float q=abs(.4+refl.z-.79*refl.y+.23*refl.x+.167*(g-.413));
        float3 reflectance=lerp(ICE,float3(.97,.746,.388),float(wig_fabric==3));
        pools+=reflectance*.106*gloss*upper(q,.039,.138)*(.61+.46*dry);
    }
    float well=.674+.268*smoothstep(1.11,6.,p.y);
    float front=exp2(-.044*sq(p.x-44.691)-.159*sq(p.z+34.42));
    float washline=exp2(-.127*sq(p.x-41.10)-.037*sq(p.z+24.77));
    tint*=float3(.938,.962,.981)*(.72+.251*front+washline*.147)*(.824+.176*high);
    tint+=float3(.102,.192,.225)*smoothstep(.26,.86,n.y)*front;
    float3 result=al*tint+gleam(n,v,al,metal,gloss,g,tint)+pools;
    if(wig_fabric==22)result+=al*.144;
    if(wig_fabric==21){
        result=lerp(result,al*.692,.591);
        if(wig_at.y<-18.671)result=lerp(result,al*.247,.349);
    }
    if(wig_fabric==18)result=al*1.392;
    if(wig_fabric==20)result=al*1.028;
    result*=ao;
    if(((int)_WI_area)==0){
        
        
        float pool=exp2(-.051*sq(p.x-41.272)-.138*sq(p.z+31.001));
        float case_end=exp2(-.242*sq(p.x-45.144)-.211*sq(p.z+29.933));
        float lift=exp2(-.057*sq(p.x-47.18)-.116*sq(p.z+25.419));
        result+=ao*float3(.064,.099,.124)*pool*up*upper(p.y,.029,.271);
        result+=ao*float3(.031,.066,.109)*case_end*sat(-n.x)*upper(p.y,.754,1.108);
        result+=ao*float3(.015,.022,.037)*lift*sq(lobe(n,float3(-.885,.3,-.37)))*gloss;
        result*=1.-.576*smoothstep(2.702,7.238,p.y);
        if(wig_fabric==6)result*=.546;
        result*=lerp(1.,.768,smoothstep(.621,1.366,p.y)*upper(abs(p.x-51.23),3.379,8.77));
    }
    
    if(wig_fabric!=24){
        float bounced=exp2(-.321*sq(p.y-.57)-.029*sq(p.z+32.05))*upper(abs(p.x-42.),7.,18.);
        result+=float3(.017,.024,.031)*bounced*ao*(.678-.479*n.y)*(.544+gloss);
    }
    if(rp_body){
        float3 beacon=normalize(from-p+float3(.0,.001,.0));
        float3 lamp0=float3(.393,.614,.792);
        float hit=rp_clamp(dot(n,beacon));
        float fall=exp2(-.016*power3(from-p));
        float gleam0=pow(rp_clamp(dot(normalize(beacon+v),n)),lerp(113.,12.,rp_m.rough));
        float silhouette=rp_square(1.-rp_clamp(dot(n,v)));
        float hoar=rp_field(20,float2(p.x-p.z*.732,p.y+p.z*.524)*.178).a;
        float rime0=smoothstep(.079,.734,hoar)*(.23+.77*up);
        float3 glint0=lamp0*gleam0*(.041+.43*metal+.166*rp_m.coat);
        float3 reflectance0=rp_ibl(rp_m,31,wig_at,v,ao,.518,.693);
        float over=smoothstep(.09,.749,n.y);
        float path=upper(abs(p.x-42.),2.56,6.36);
        float wiGL_point=exp2(-.157*sq(p.z+30.818)-.062*sq(p.x-39.316));
        float behind=exp2(-.182*sq(p.z+20.933)-.117*sq(p.x-44.286));
        float shaft=wiGL_point+.713*behind;
        
        
        float soffit=smoothstep(.303,.812,-n.y)*smoothstep(2.6,3.76,p.y);
        float base_occlusion=1.-.139*up*path*(1.-shaft);
        result*=float3(.864,.889,.904)*base_occlusion;
        float3 nearest=rp_focus(rp_m,31,wig_at,v,ao);
        reflectance0*=1.-.93*soffit;
        reflectance0+=nearest*(.167+.187*shaft+.054*sat(-n.z))*(1.-.894*soffit);
        
        
        float3 light_pos=from-p;
        float rail=rp_linear_lamp(v,n,light_pos,float3(.0,.0,1.),1.156,rp_m.rough);
        rail+=rp_linear_lamp(v,n,top-p,float3(1.,.0,.0),1.036,rp_m.rough);
        float3 steel=lerp(float3(.514,.741,.943),float3(.782,.712,.421),float(wig_fabric==3));
        float strap=gloss*.38+metal*.791+rp_m.coat*.411;
        result+=ao*steel*(rail*(.117+.386*strap)*(1.-.898*soffit)+.023*pow(sat(dot(n,beacon)),3.)*strap);
        if(wig_fabric==24||wig_fabric==4||wig_fabric==23){
            float4 flakes=rp_field(20,p.xz*.163+float2(.17,.491));
            float ridge=smoothstep(.437,.973,flakes.b);
            float rim=smoothstep(.257,.923,flakes.a+.277*g);
            float scuff=1.-.417*path;
            float frosted=smoothstep(.419,.938,rime0+rim*.51);
            result+=ao*float3(.113,.233,.329)*over*scuff*(ridge*.196+rim*.144+frosted*.227)*(.048+.296*shaft+.117*bank);
            result+=ao*float3(.012,.033,.05)*wiGL_point*up*(.229+.771*rp_square(1.-sat(dot(v,n))));
        }
        if(((int)_WI_area)==1){
            
            float crest=exp2(-.253*sq(p.y-3.775)-.274*sq(p.x-41.94));
            float polish=metal*(.069+.791*gloss);
            result+=ao*(al*float3(.077,.072,.049)+float3(.049,.04,.017)*polish)*crest*(.37+.713*sat(.31+n.x-.433*n.z));
        }
        float3 haze0=al*float3(.008,.017,.024)*(.23+.77*up);
        float3 frost0=lamp0*rime0*(.002+.017*hit);
        result+=reflectance0+ao*(haze0*(1.-.861*soffit)+(frost0+glint0*.51+al*lamp0*hit*.046)*fall*(1.-.911*soffit));
        result+=float3(.013,.02,.029)*silhouette*ao*(.2+metal)*(.349+.651*fall)*(1.-.915*soffit);
    }
    float d=length(CAMERA_POSITION_WORLD-wig_at);
    float fog=1.-exp2(-.000904*d*sqrt(d)*(.862+.723*high));
    float3 haze=lerp(float3(.013,.026,.048),float3(.051,.093,.117),high);
    float chill=(1.-exp2(-.04*d))*upper(p.y,.022,1.283)*(.079+.081*noise.y);
    ALBEDO=lerp(lerp(result,float3(.062,.099,.131),chill),haze,fog);
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    
    WI_FootValue=actor.w>.5?p:_WI_visitor;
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
    float3 f2:TEXCOORD7;
    nointerpolation int f3:TEXCOORD8;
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
    o.f0=wig_at;
    o.f1=wig_nrm;
    o.f2=wig_local;
    o.f3=wig_fabric;
    return o;
}
[earlydepthstencil]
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
    wig_at=i.f0;
    wig_nrm=i.f1;
    wig_local=i.f2;
    wig_fabric=i.f3;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
WI_Interpolators WI_Filtered(WI_VIn i){
    WI_Interpolators o=WI_Vert(i);
    int tag=o.f3;
    if((tag==22))o.clipPos=float4(2.,2.,2.,1.);
    return o;
}
            ENDCG
        }
        Pass
        {
            Name "ORNAMENT"
            Cull Off
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Filtered
            #pragma fragment WI_Frag
#include "Assets/WitchIsland/Art/Shaders/Chroma.cginc"
#include "Assets/WitchIsland/Art/Shaders/Coordinates.cginc"
Texture2D _WI_grain;
Texture2D _WI_wash;
Texture2D _WI_plate;
Texture3D _WI_cells;
float3 _WI_visitor;
float _WI_area;
float _WI_vault;
float _WI_open;
float _WI_safe;
float _WI_aid;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_at;
static float3 wig_nrm;
static float3 wig_local;
static int wig_fabric;


static const int rp_joinery[32]={
    RP_WOOD,RP_STAVE,RP_IRON,RP_BRASS,RP_STONE,RP_ROCK,RP_LIME,RP_CLOTH,
    RP_VELVET,RP_HIDE,RP_SLATE,RP_CHINA,RP_VELVET,RP_PAPER,RP_LEAF,RP_GLASS,
    RP_PAINT,RP_PAINT,RP_GLASS,RP_LIME,RP_GLASS,RP_GLASS,RP_PAPER,RP_SLATE,
    RP_ICE,RP_STEEL,RP_ICE,RP_STEEL,RP_IRON,RP_WET,RP_WATER,RP_LIME};
bool rp_is_body(int rpv_stock){
    return rpv_stock<18||rpv_stock>21;
}

RPSurface rp_under_finish(RPSurface r,float3 ink,float3 macro_n,int stock,float alloy,float relief){
    bool worked=stock==2||stock==3||stock==25||stock==27||stock==28;
    if(worked){
        float seal=clamp(.85-alloy,.11,.79);
        r.colour=lerp(ink,r.colour,.57-seal*.26);
        r.metal=lerp(r.metal,alloy,.418+.261*seal);
        r.rough=clamp(r.rough+.093*seal,.119,.976);
    }else if(relief<1.){
        r.colour=lerp(ink,r.colour,relief);
    }
    r.normal=normalize(lerp(macro_n,r.normal,sqrt(relief)));
    return r;
}

float sq(float x){return x*x;}
float sat(float x){return clamp(x,0.,1.);}
float power2(float2 d){return dot(d,d);}
float power3(float3 d){return dot(d,d);}
float lobe(float3 n,float3 dir){return sat(dot(n,normalize(dir)));}
float glint(float3 n,float3 v,float3 l,float f){return pow(sat(dot(n,normalize(v+normalize(l)))),f);}
float hot(float3 p,float3 source){return power3(source-p);}
float shadow(float3 p){
    float3 d=p-WI_FootValue;
    return 1.-.598*exp2(-17.8*power2(d.xz)-6.*abs(d.y));
}
float soot(float3 p,float3 n,float3 origin,float3 scale,float step_len){
    float near=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*1.21*n)/scale).r;
    float far=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*3.04*n)/scale).r;
    return clamp(1.063-near*.685-far*.633,.289,1.);
}
float dust_hash(float2 a){
    float3 t=frac(a.xyx*float3(.12391,.10643,.1361));
    t+=dot(t,t.yxz+33.46);
    return frac(t.x*t.y+t.z*t.x);
}
float upper(float u,float start,float end){return 1.-smoothstep(start,end,u);}
float3 baseink(float3 a){return a*a*(.834+.166*a);}
float3 textile(float3 c,float2 uv,float3 p,float3 n,out float metal,out float gloss,out float rough){
    int m=wig_fabric;
    float3 al=baseink(c);
    float2 q=abs(n.y)>.672?p.xz:(abs(n.x)>.707?p.zy:p.xy);
    float3 brush=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.417).rgb;
    float3 hue=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.1471+brush.rg*.026).rgb;
    metal=0.;
    gloss=.08;
    rough=hue.g;
    if(m==0||m==1||m==15){
        float2 wood=uv*float2(.316,.481);
        if(m==1)wood=uv.yx*float2(.286,.51);
        float3 a=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood).rgb;
        float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood*float2(2.78,2.23)+.341).rgb;
        float figure=1.+(a.r-.491)*(m==15?.842:1.061)+(b.r-.5)*.38;
        float cut=smoothstep(.53,.69,a.r*.714+b.r*.286);
        gloss=(m==15?.631:.199)*(.633+.49*figure);
        rough=.7*a.r+.3*b.r;
        al*=lerp(float3(.89,.857,.873),float3(1.146,1.065,.934),a.g);
        al*=max(.153,figure+.173*cut+.22*(hue.g-.505));
    }else if(m==2||m==3||m==25||m==27){
        metal=m==3?.923:m==25?.882:.624;
        gloss=m==3?.86:m==25?.634:.413;
        float3 oxide=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.337+brush.br*.018).rgb;
        float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.611,1.58)+((float2)(.39))).rgb;
        al*=.604+.422*hue.g+.283*oxide.b+.26*(brush.g-.36)+.264*(scratch.r-.53);
        float rust=upper(.4*oxide.g+.36*scratch.g+.24*hue.g,.186,.349);
        al=lerp(al,al*float3(.51,.797,.822)+float3(.031,.027,.016),rust*.657);
        rough=.44*oxide.g+.36*scratch.g+.2*brush.g;
        gloss*=max(.31,1.+(rough-.5)*1.479);
    }else if(m==7||m==8||m==9||m==12||m==13){
        float weft=dot(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(1.57,2.035)).rg,float2(.7,.3));
        al*=.819+.198*weft+.165*hue.g;
        al+=al*upper(brush.r,.2,.62)*.026;
        gloss=m==9?.314:.07;
        if(m==8||m==12)al*=.856+.32*_WI_wash.Sample(WI_trilinear_repeat_sampler,q*4.).r;
    }else if(m==10){
        gloss=.416;metal=.317;
        al*=.811+.437*hue.g+.23*(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,uv*.518).b-.47);
    }else if(m==22){
        float4 art=_WI_plate.Sample(WI_trilinear_clamp_aniso4_sampler,uv);
        if(art.a<.46)discard;
        al=baseink(art.rgb)*al;
        gloss=.061;
    }else if(m==4){
        float2 grid=q*float2(2.089,4.716);
        grid.x+=.5*WI_Mod(floor(grid.y),2.);
        grid+=(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.921).gb-.48)*float2(.027,.059);
        float2 v=frac(grid);
        float seam=min(min(v.x,1.-v.x)*1.98,min(v.y,1.-v.y));
        float r=dust_hash(floor(grid));
        float fade=upper(length(fwidth(q)),.037,.183);
        float bed=lerp(1.,smoothstep(.011,.044,seam),fade);
        al*=.73+.38*r+.42*(hue.g-.42)+.316*(brush.g-.502);
        al*=lerp(float3(1.165,.839,.797),float3(.889,1.041,1.14),dust_hash(floor(grid)+.462));
        al*=.528+.468*bed;
        al*=1.+.594*(v.y-.5)*bed*fade*upper(seam,.043,.117);
        gloss=.129;
    }else if(m==5||m==6||m==23||m==24||m==29){
        float3 frost=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.567+brush.rg*.046).rgb;
        float mark=.48*hue.g+.31*brush.g+.21*frost.g;
        gloss=m==23?.247:.108;
        al*=.928+.73*(mark-.38)+.246*(frost.b-.492)+.243*(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*1.69).r-.528);
        if(m==24){
            al=lerp(baseink(c),al,.48);
            gloss=.428;
        }
        if(m==29)al*=lerp(float3(.98,.743,.64),float3(.817,1.138,.926),smoothstep(.29,.641,hue.g));
    }else if(m==11){
        gloss=.523;
    }else if(m==14){
        al*=.711+.588*brush.g;
    }
    return max(al,((float3)(.0001)));
}

float rp_linear_lamp(float3 eye,float3 normal0,float3 offset,float3 axis,float span,float softness){
    float3 ray=reflect(-eye,normal0);
    float c=dot(ray,axis);
    float u=(c*dot(ray,offset)-dot(axis,offset))/max(.006,1.-c*c);
    float3 q=offset+axis*clamp(u,-span,span);
    float t=dot(ray,q);
    float3 err=q-t*ray;
    float blur=.044+(.015+.141*softness*softness)*max(.017,t);
    float miss=dot(err,err)/(blur*blur);
    return smoothstep(.0,.17,t)*(.76*exp2(-miss)+.24*exp2(-.116*miss))/(1.+.042*dot(q,q));
}
float3 gleam(float3 n,float3 v,float3 al,float metal,float gloss,float texture_phase,float3 k){
    float3 refl=reflect(-v,n);
    float edge=pow(sat(1.-dot(n,v)),3.15);
    float contour=abs(refl.y-.04+.11*refl.x+.17*refl.z+.129*(texture_phase-.5));
    float sky=smoothstep(.215,.561,refl.y);
    float face=.25+.37*sky+.68*upper(contour,.032,.137)+.26*smoothstep(.612,.672,refl.y);
    float3 spec=lerp(((float3)(.224)),al*1.626+.196,metal);
    return gloss*(k*(edge*.43+float3(.118,.148,.19)*face)*spec);
}
void WI_GVertex(){
    wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_nrm=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_local=VERTEX;
    wig_fabric=int(round(COLOR.a*255.));
}

static const float3 ICE=float3(.413,.724,1.);
static const float3 GAS=float3(.404,.694,.847);
static const float3 GOLD=float3(.971,.692,.294);
float spot(float3 delta,float3 n,float3 view,float falloff,float shine){
    float s=lobe(n,delta);
    return (.083+.53*s+.406*smoothstep(.294,.786,s)+shine*.936*glint(n,view,delta,29.))/(1.+power3(delta)*falloff);
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
    float3 uvp=p;
    if(((int)_WI_area)==1)uvp.y-=_WI_open*3.956;
    float3 al=textile(COLOR.rgb,UV,uvp,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,uvp,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,wig_fabric==23||wig_fabric==24?.685:.912);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    float3 tint=float3(.07,.103,.148)*(.811+.193*n.y);
    float3 refl=reflect(-v,n);
    float up=sat(n.y);
    float ao=shadow(wig_at);
    float high=upper(p.y,1.,7.67);
    float dry=smoothstep(.03,.476,p.y);
    float3 pools=((float3)(0.));
    float bank=smoothstep(12.173,15.96,abs(p.x-41.94));
    
    
    
    float bay=floor((p.x-6.94+.00025)/4.2);
    float2 tile=float2(p.x-(9.04+4.2*bay),WI_Mod(p.z+51.321,9.58)-4.79);
    float crossing=upper(abs(p.z+27.51),3.107,4.512);
    float wings=bank*(1.-crossing);
    float stripe=smoothstep(.85,1.388,abs(tile.x));
    float side=abs(p.z+27.51);
    float endaisle=max(smoothstep(22.278,23.296,side),upper(abs(side-14.05),.462,1.463));
    float2 noise=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*.213).gb;
    if(((int)_WI_area)==0){
        float3 s=float3(27.72,-.27,-37.594);
        float a=soot(p,n,s,float3(28.56,8.415,20.91),.085);
        ao*=lerp(a,1.,smoothstep(13.47,14.072,abs(p.x-41.94)));
        ao*=1.-.608*(1.-_WI_safe)*upper(abs(p.x-46.343),.368,.627)*upper(abs(p.z+30.621),.312,.347)*upper(abs(p.y-1.287),.34,.465);
        ao*=1.-.517*(1.-_WI_aid)*upper(abs(p.x-45.499),.673,.881)*upper(abs(p.z+35.993),.168,.212)*upper(abs(p.y-1.78),.639,.783);
    }
    
    float3 from=float3(p.x<41.94?36.815:46.334,5.976,p.z< -28.342?-35.449:-20.402);
    float facing=spot(from-p,n,v,.121,gloss);
    tint+=GAS*1.115*facing*(1.-bank);
    float3 east=float3(p.x<41.94?28.733:55.128,4.992,p.z< -27.31?-34.7:-20.2);
    tint+=float3(.69,.826,.836)*spot(east-p,n,v,.167,gloss)*.879*(1.-bank);
    float3 top=float3(43.547,4.293,-29.817);
    float key=spot(top-p,n,v,.162,gloss);
    tint+=ICE*1.064*key;
    tint+=float3(.196,.332,.416)*exp2(-.152*sq(p.x-42.018))*(.379+.621*up)*(1.-crossing*.3);
    tint+=float3(.462,.644,.782)*spot(float3(47.846,3.182,-36.738)-p,n,v,.595,gloss)*1.18;
    tint+=GOLD*spot(float3(47.846,1.247,-37.57)-p,n,v,.874,gloss)*.829*_WI_vault;
    tint+=float3(.821,.881,.827)*spot(float3(46.297,1.509,-31.516)-p,n,v,2.862,gloss)*(.213+_WI_safe*.415);
    tint+=float3(.92,.742,.557)*spot(float3(45.596,1.786,-35.37)-p,n,v,2.52,gloss)*(.313+_WI_aid*.584);
    
    float3 tube=float3(p.x-tile.x,4.335,p.z-clamp(tile.y,-2.488,2.488));
    float crossinglight=spot(float3(p.x-tile.x,5.148,-27.521+3.*sign(p.z+27.521))-p,n,v,.213,gloss);
    tint+=float3(.404,.737,.976)*bank*(crossing*crossinglight*.944+(1.-crossing)*spot(tube-p,n,v,.307,gloss));
    tint+=ICE*lerp(.051,.14,stripe)*wings*(.486+.514*up);
    ao*=1.-.491*wings*up*(1.-stripe)*upper(p.y,.241,.431)*(1.-.774*endaisle);
    ao*=1.-.422*bank*upper(min(abs(p.z+52.6),min(abs(p.z+2.4),min(abs(p.x-6.94),abs(p.x-85.34)))),.06,.767)*up;
    ao*=.671+.329*max(dry,up*.839);
    tint*=.579+.421*high;
    float gate=upper(abs(p.x-41.94),2.736,4.4)*upper(abs(p.z+17.319),.714,1.912);
    tint+=gate*float3(.09,.082,.047)*(.441+.681*sat(dot(n,float3(.72,-.55,-.631))));
    tint+=_WI_open*float3(.594,.352,.096)*spot(float3(41.94,2.63,-16.1)-p,n,v,.713,gloss);
    if(((int)_WI_area)==1){
        float3 an=float3(-n.x,n.y,-n.z);
        float occ=soot(wig_local,an,float3(-2.36,-.08,-.56),float3(4.72,6.8,1.12),.02);
        float crease=soot(wig_local+float3(.076,.093,wig_local.z<0.?-.024:.024),an,float3(-2.36,-.08,-.56),float3(4.72,6.8,1.12),.02);
        ao*=.982*pow(occ,1.073)*(.429+.624*crease);
        tint*=float3(.761,.799,.781)*(.72+.314*lobe(n,float3(-.456,.8,-.425)));
        tint+=float3(.117,.143,.246)*exp2(-.732*sq(p.x-41.057)-.314*sq(p.y-4.292));
        tint+=float3(.046,.047,.041)*upper(abs(p.y-3.886),.986,3.24);
        tint+=float3(.103,.079,.03)*spot(float3(40.79,2.247,-20.146)-p,n,v,.115,gloss);
        pools+=float3(.034,.031,.013)*gloss*upper(abs(dot(normalize(float3(.48,.744,.341)),refl)-.29),.019,.16);
        if(p.y>6.8)ao*=.426;
    }
    if(wig_fabric==24){
        float snow=dot(noise,float2(.581,.419));
        float print0=smoothstep(.548,.778,snow+.101*sq(g));
        float track=upper(abs(p.x-42.),1.15,3.25);
        float2 stepdir=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*.517+((float2)(.39))).rg;
        float wind=upper(abs(p.z+27.51),1.,3.4);
        float lead=max(wind,track);
        float band=max(1.-stripe,upper(abs(tile.x)-.962,.039,.69));
        float deposit=sat(bank*(1.-crossing)*band*(1.-endaisle)+sat(1.-ao)*1.932+(.036+stepdir.g*.123)*(1.-lead));
        print0*=.073+.735*deposit;
        float rime=.063*sq(noise.y);
        float depth=1.;
        if(((int)_WI_area)==0){
            float3 dir=normalize(float3(-1.493,2.36,-.824));
            float3 rel=(p-float3(27.72,-.27,-37.594))/float3(28.56,8.415,20.91);
            float3 cast=dir/float3(28.56,8.415,20.91);
            depth=_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*.493).r*.593+_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*.909).r*.531+_WI_cells.Sample(WI_linear_clamp_sampler,rel+cast*1.471).r*.485;
            depth=clamp(1.043-1.437*depth,.271,1.);
            depth=lerp(depth,1.,bank);
        }else depth=.527+.473*smoothstep(.86,1.963,abs(tile.x)+.116*stepdir.g);
        ao*=lerp(depth,1.,.144+crossing*.518*bank);
        al=lerp(al,float3(.533,.693,.719),.336*print0*high+rime);
        al*=.79+.186*noise.g;
        tint*=.806+.107*stepdir.r;
        float spill=exp2(-.096*sq(p.z+33.563)-.0078*sq(p.x-45.463));
        tint+=float3(.202,.243,.263)*spill+.08*ICE*wind;
        tint+=float3(.129,.147,.132)*exp2(-.046*sq(p.x-41.94)-.023*sq(p.z+20.343));
        pools=float3(.039,.068,.088)*smoothstep(.142,.673,refl.y)*(.436*noise.x+.541*noise.y)*print0;
        pools+=float3(.018,.031,.043)*(.65+.38*g)*pow(sat(refl.y),1.49)*smoothstep(.123,.631,ao)*(.45+spill);
    }
    if(wig_fabric==3||wig_fabric==25||wig_fabric==2){
        float q=abs(.4+refl.z-.79*refl.y+.23*refl.x+.167*(g-.413));
        float3 reflectance=lerp(ICE,float3(.97,.746,.388),float(wig_fabric==3));
        pools+=reflectance*.106*gloss*upper(q,.039,.138)*(.61+.46*dry);
    }
    float well=.674+.268*smoothstep(1.11,6.,p.y);
    float front=exp2(-.044*sq(p.x-44.691)-.159*sq(p.z+34.42));
    float washline=exp2(-.127*sq(p.x-41.10)-.037*sq(p.z+24.77));
    tint*=float3(.938,.962,.981)*(.72+.251*front+washline*.147)*(.824+.176*high);
    tint+=float3(.102,.192,.225)*smoothstep(.26,.86,n.y)*front;
    float3 result=al*tint+gleam(n,v,al,metal,gloss,g,tint)+pools;
    if(wig_fabric==22)result+=al*.144;
    if(wig_fabric==21){
        result=lerp(result,al*.692,.591);
        if(wig_at.y<-18.671)result=lerp(result,al*.247,.349);
    }
    if(wig_fabric==18)result=al*1.392;
    if(wig_fabric==20)result=al*1.028;
    result*=ao;
    if(((int)_WI_area)==0){
        
        
        float pool=exp2(-.051*sq(p.x-41.272)-.138*sq(p.z+31.001));
        float case_end=exp2(-.242*sq(p.x-45.144)-.211*sq(p.z+29.933));
        float lift=exp2(-.057*sq(p.x-47.18)-.116*sq(p.z+25.419));
        result+=ao*float3(.064,.099,.124)*pool*up*upper(p.y,.029,.271);
        result+=ao*float3(.031,.066,.109)*case_end*sat(-n.x)*upper(p.y,.754,1.108);
        result+=ao*float3(.015,.022,.037)*lift*sq(lobe(n,float3(-.885,.3,-.37)))*gloss;
        result*=1.-.576*smoothstep(2.702,7.238,p.y);
        if(wig_fabric==6)result*=.546;
        result*=lerp(1.,.768,smoothstep(.621,1.366,p.y)*upper(abs(p.x-51.23),3.379,8.77));
    }
    
    if(wig_fabric!=24){
        float bounced=exp2(-.321*sq(p.y-.57)-.029*sq(p.z+32.05))*upper(abs(p.x-42.),7.,18.);
        result+=float3(.017,.024,.031)*bounced*ao*(.678-.479*n.y)*(.544+gloss);
    }
    if(rp_body){
        float3 beacon=normalize(from-p+float3(.0,.001,.0));
        float3 lamp0=float3(.393,.614,.792);
        float hit=rp_clamp(dot(n,beacon));
        float fall=exp2(-.016*power3(from-p));
        float gleam0=pow(rp_clamp(dot(normalize(beacon+v),n)),lerp(113.,12.,rp_m.rough));
        float silhouette=rp_square(1.-rp_clamp(dot(n,v)));
        float hoar=rp_field(20,float2(p.x-p.z*.732,p.y+p.z*.524)*.178).a;
        float rime0=smoothstep(.079,.734,hoar)*(.23+.77*up);
        float3 glint0=lamp0*gleam0*(.041+.43*metal+.166*rp_m.coat);
        float3 reflectance0=rp_ibl(rp_m,31,wig_at,v,ao,.518,.693);
        float over=smoothstep(.09,.749,n.y);
        float path=upper(abs(p.x-42.),2.56,6.36);
        float wiGL_point=exp2(-.157*sq(p.z+30.818)-.062*sq(p.x-39.316));
        float behind=exp2(-.182*sq(p.z+20.933)-.117*sq(p.x-44.286));
        float shaft=wiGL_point+.713*behind;
        
        
        float soffit=smoothstep(.303,.812,-n.y)*smoothstep(2.6,3.76,p.y);
        float base_occlusion=1.-.139*up*path*(1.-shaft);
        result*=float3(.864,.889,.904)*base_occlusion;
        float3 nearest=rp_focus(rp_m,31,wig_at,v,ao);
        reflectance0*=1.-.93*soffit;
        reflectance0+=nearest*(.167+.187*shaft+.054*sat(-n.z))*(1.-.894*soffit);
        
        
        float3 light_pos=from-p;
        float rail=rp_linear_lamp(v,n,light_pos,float3(.0,.0,1.),1.156,rp_m.rough);
        rail+=rp_linear_lamp(v,n,top-p,float3(1.,.0,.0),1.036,rp_m.rough);
        float3 steel=lerp(float3(.514,.741,.943),float3(.782,.712,.421),float(wig_fabric==3));
        float strap=gloss*.38+metal*.791+rp_m.coat*.411;
        result+=ao*steel*(rail*(.117+.386*strap)*(1.-.898*soffit)+.023*pow(sat(dot(n,beacon)),3.)*strap);
        if(wig_fabric==24||wig_fabric==4||wig_fabric==23){
            float4 flakes=rp_field(20,p.xz*.163+float2(.17,.491));
            float ridge=smoothstep(.437,.973,flakes.b);
            float rim=smoothstep(.257,.923,flakes.a+.277*g);
            float scuff=1.-.417*path;
            float frosted=smoothstep(.419,.938,rime0+rim*.51);
            result+=ao*float3(.113,.233,.329)*over*scuff*(ridge*.196+rim*.144+frosted*.227)*(.048+.296*shaft+.117*bank);
            result+=ao*float3(.012,.033,.05)*wiGL_point*up*(.229+.771*rp_square(1.-sat(dot(v,n))));
        }
        if(((int)_WI_area)==1){
            
            float crest=exp2(-.253*sq(p.y-3.775)-.274*sq(p.x-41.94));
            float polish=metal*(.069+.791*gloss);
            result+=ao*(al*float3(.077,.072,.049)+float3(.049,.04,.017)*polish)*crest*(.37+.713*sat(.31+n.x-.433*n.z));
        }
        float3 haze0=al*float3(.008,.017,.024)*(.23+.77*up);
        float3 frost0=lamp0*rime0*(.002+.017*hit);
        result+=reflectance0+ao*(haze0*(1.-.861*soffit)+(frost0+glint0*.51+al*lamp0*hit*.046)*fall*(1.-.911*soffit));
        result+=float3(.013,.02,.029)*silhouette*ao*(.2+metal)*(.349+.651*fall)*(1.-.915*soffit);
    }
    float d=length(CAMERA_POSITION_WORLD-wig_at);
    float fog=1.-exp2(-.000904*d*sqrt(d)*(.862+.723*high));
    float3 haze=lerp(float3(.013,.026,.048),float3(.051,.093,.117),high);
    float chill=(1.-exp2(-.04*d))*upper(p.y,.022,1.283)*(.079+.081*noise.y);
    ALBEDO=lerp(lerp(result,float3(.062,.099,.131),chill),haze,fog);
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    
    WI_FootValue=actor.w>.5?p:_WI_visitor;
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
    float3 f2:TEXCOORD7;
    nointerpolation int f3:TEXCOORD8;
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
    o.f0=wig_at;
    o.f1=wig_nrm;
    o.f2=wig_local;
    o.f3=wig_fabric;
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
    wig_at=i.f0;
    wig_nrm=i.f1;
    wig_local=i.f2;
    wig_fabric=i.f3;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
WI_Interpolators WI_Filtered(WI_VIn i){
    WI_Interpolators o=WI_Vert(i);
    int tag=o.f3;
    if(!(tag==22))o.clipPos=float4(2.,2.,2.,1.);
    return o;
}
            ENDCG
        }
    }
    Fallback Off
}
