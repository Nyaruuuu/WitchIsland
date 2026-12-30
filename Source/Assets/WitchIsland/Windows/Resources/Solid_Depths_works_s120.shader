// Built from House/Depths/works.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "Hidden/WitchIsland/Solid_Depths_works_s120"
{
    Properties
    {
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
        _WI_area ("area", Float) = 0
        _WI_lift_y ("lift_y", Float) = -3.864
        _WI_passage ("passage", Float) = 0.0
        _WI_tree ("tree", Float) = 0.0
        _WI_grille ("grille", Float) = 0.0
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
float _WI_lift_y;
float _WI_passage;
float _WI_tree;
float _WI_grille;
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

static const float3 FLAME=float3(1.,.658,.341);
static const float3 PEARL=float3(1.,.812,.627);
static const float3 INK=float3(.389,.648,.956);
float3 patch(float3 p,float3 n,float3 v,float3 WI_GLight,float3 c,float range,float polish){
    float3 d=WI_GLight-p;
    float r=dot(d,d);
    float fall=1./(1.+r*range);
    float h=lobe(n,d);
    float highlight=glint(n,v,d,31.);
    return c*fall*(.089+h*.47+.372*smoothstep(.123,.571,h)+.892*polish*highlight);
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 uvp=wig_at;
    if(((int)_WI_area)==0)uvp.y-=_WI_lift_y;
    if(((int)_WI_area)==2&&wig_fabric==4)uvp*=float3(1.802,1.742,1.802);
    float3 sealOrigin=MODEL_MATRIX[3].xyz;
    bool sealLeaf=((int)_WI_area)==1 && all(abs(sealOrigin-float3(48.555,-21.6,-37.566))<.001);
    float3 sealX=-MODEL_MATRIX[0].xyz;
    float3 sealZ=-MODEL_MATRIX[2].xyz;
    if(sealLeaf){
        uvp=sealOrigin+wig_local*float3(-1.,1.,-1.);
        n=float3(dot(n,sealX),n.y,dot(n,sealZ));
    }
    float3 al=textile(COLOR.rgb,UV,uvp,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,uvp,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,((int)_WI_area)==2&&wig_fabric==4?.348:(wig_fabric==23?.562:.913));
        al=rp_m.colour;
        if(sealLeaf){
            float3 detail=rp_m.normal;
            rp_m.normal=detail.x*sealX+float3(0.,detail.y,0.)+detail.z*sealZ;
        }
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    if(((int)_WI_area)==2&&wig_fabric==4){
        float calm=dot(al,float3(.291,.571,.138));
        al=lerp(((float3)(calm))*float3(1.167,.986,.943),al,.369);
    }
    float ao=shadow(wig_at),up=sat(n.y);
    float3 k;
    float3 veil=float3(.036,.034,.041);
    float shine=1.;
    float duct=0.;
    if(((int)_WI_area)==0){
        float3 p=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
        float3 nl=float3(-n.z,n.y,n.x);
        float3 vl=float3(-v.z,v.y,v.x);
        if(abs(p.z-1.517)<.157 && p.z>1.385){p.y=wig_at.y+(wig_at.y< -12.?21.6:3.864);}
        if(p.z<1.387){
            ao*=soot(p,nl,float3(-2.01,-.24,-2.71),float3(4.10,3.63,4.32),.03);
            ao*=.53+.47*smoothstep(.0,.421,p.y+up*.14);
        }
        k=float3(.133,.118,.149)*(.92+.38*n.y);
        float phase=.995+.019*sin(4.13*TIME);
        float3 w=float3(-1.612,1.716,lerp(-1.821,.715,smoothstep(-.966,-.14,p.z)));
        k+=patch(p,nl,vl,w,FLAME*(1.628*phase),3.225,gloss);
        k+=patch(p,nl,vl,w*float3(-1.,1.,1.),FLAME*(1.855*phase),3.112,gloss);
        k+=patch(p,nl,vl,float3(.198,1.94,-.12),PEARL*.752,2.065,gloss);
        k+=float3(.117,.094,.094)*up;
        k=lerp(k,float3(.253,.213,.196)*(.871+.303*sat(-n.y+n.x)),smoothstep(1.277,1.427,p.z));
        k*=float3(.733,.777,.916);
        float axle=clamp(1.48-.635*abs(p.x)-.48*abs(p.y-.967),.28,1.);
        if(p.z< -2.005){k*=.394+.642*axle;ao*=.774+.212*smoothstep(-2.37,-2.19,p.z);}
        if(p.z> -1.582&&p.z<1.162)k+=float3(.105,.101,.091)*up;
        if(wig_fabric==22&&p.y<1.01)k+=PEARL*.539;
        if(p.y>2.301&&p.z<1.366){
            float edge=smoothstep(2.301,2.498,p.y);
            float3 fill=float3(.338,.239,.297)*(.64+.47*nl.y);
            fill+=float3(.231,.223,.341)*patch(p,nl,vl,float3(.365,4.294,-1.32),((float3)(1.)),.553,gloss);
            fill+=float3(.202,.12,.074)*upper(abs(p.x),.055,1.801)*up;
            k=lerp(k,fill,edge);
        }
        shine=1.122;
    }else if(((int)_WI_area)==1){
        float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        ao*=soot(p,n,float3(37.46,-.28,-46.41),float3(12.768,4.368,9.408),.056);
        ao*=.642+.358*smoothstep(0.,.496,p.y+.161*up);
        k=float3(.045,.039,.052)*(.918+.245*n.y);
        
        
        float3 left=float3(49.279,2.832,clamp(p.z,-41.335,-40.213));
        float3 dial=float3(clamp(p.x,47.771,48.408),2.904,-38.329);
        float3 pipe_light=float3(clamp(p.x,45.809,46.261),2.916,-38.358);
        float3 old=float3(.945,.799,.658);
        k+=patch(p,n,v,left,old*1.184,1.381,gloss);
        k+=patch(p,n,v,dial,old*1.011,1.341,gloss);
        k+=patch(p,n,v,pipe_light,old*.927,1.318,gloss);
        k+=patch(p,n,v,float3(39.946,2.77,-38.335),PEARL*1.083,.706,gloss);
        k+=patch(p,n,v,float3(38.461,2.838,-42.51),PEARL*.939,.928,gloss);
        k+=patch(p,n,v,float3(p.x<43.72?39.793:47.781,2.939,-45.52),PEARL*.641,1.477,gloss);
        k+=patch(p,n,v,float3(48.79,1.136,-40.712),float3(.097,.165,.183),6.72,gloss);
        k+=patch(p,n,v,float3(48.28,1.382,-41.035),float3(.324,.267,.197),1.462,.1);
        k+=patch(p,n,v,float3(46.388,1.222,-38.727),float3(.198,.123,.113),2.346,.1);
        if(up>.74 && p.y<.017 && wig_fabric==23){
            float2 slab=frac((p.xz+float2(-37.794,46.016))*float2(11./12.013,9./8.24));
            float seam=min(min(slab.x,1.-slab.x),min(slab.y,1.-slab.y));
            al*=lerp(.13,1.,smoothstep(.003,.009,seam));
            k+=float3(.072,.058,.047)*(upper(seam,.007,.012));
        }
        k+=float3(.911,.763,.678)*up*(.037+exp2(-.474*power2(p.xz-float2(46.934,-40.784))));
        bool sealReveal=abs(p.x-47.846)<.735 && p.y<2.249 && p.z> -37.872 && p.z< -37.259;
        if(sealLeaf||sealReveal){
            float3 cold=float3(47.846,1.634,-34.86)-p;
            float facing=saturate(dot(n,normalize(cold)));
            k+=INK*_WI_passage*(.024+.29*facing)/(1.+.37*dot(cold,cold));
        }else k+=_WI_passage*patch(p,n,v,float3(47.846,1.634,-37.11),INK,1.04,gloss);
        k+=patch(p,n,v,float3(46.613,1.345,-38.417),PEARL*.181,3.261,gloss);
        if(wig_fabric==6){
            float2 q=abs(n.x)>.63?p.zy:p.xy;
            float3 stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.447,.165)+.561).rgb;
            float cut=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*float2(1.139,.316)+stain.rr*.126).g;
            float streaks=upper(.518*stain.b+.482*cut,.244,.504);
            al*=lerp(float3(1.12,1.121,1.195),float3(.754,.757,.798),streaks);
        }
        
        if(p.x>49.795&&p.z< -37.297&&p.z> -42.849&&p.y>2.193&&p.y<2.908){
            float reach0=max(0.,p.x-49.791)+max(0.,p.z+42.012);
            float reach1=abs(p.z+37.30);
            float3 wall=float3(.022,.022,.032)+float3(.143,.119,.093)*exp2(-3.25*reach0)+float3(.09,.175,.251)*exp2(-1.654*reach1);
            duct=smoothstep(49.796,49.963,p.x);
            k=lerp(k,wall,duct);
            ao=lerp(ao,.73,smoothstep(49.808,50.19,p.x));
        }
        if(p.x>48.31&&p.z< -41.612&&p.z> -43.03){
            
            ao*=1.-_WI_grille*.72*up*exp2(-31.43*sq(p.x-49.117)-47.*sq(max(0.,abs(p.z+42.412)-.322)))*upper(p.y,.034,.316);
        }
        if(p.z> -38.178){
            float exposure=1.;
            if(sealLeaf||sealReveal)exposure=.095+.67*saturate(n.z);
            k+=float3(.123,.182,.269)*smoothstep(-37.69,-37.29,p.z)*exposure;
        }
        shine=.572;
    }else{
        float loft=step(-12.,wig_at.y);
        float3 p=float3(wig_at.x-41.94,wig_at.y+lerp(21.60,3.864,loft),wig_at.z+53.36);
        float3 q=float3(wig_at.x,wig_at.y,wig_at.z);
        k=float3(.115,.091,.097)*(.846+.243*n.y);
        k+=patch(p,n,v,float3(1.754,1.802,-1.042),FLAME*.697,1.39,gloss);
        k+=patch(p,n,v,float3(1.754,1.802,1.13),FLAME*.77,1.39,gloss);
        k+=patch(p,n,v,float3(4.153,2.362,.467),PEARL*.734,.934,gloss);
        if(loft<.5)k+=patch(p,n,v,p.z<4.558?float3(5.963,2.795,3.48):float3(3.168,2.781,6.036),PEARL*1.43,1.138,gloss)*smoothstep(1.313,2.376,p.z);
        if(loft>.5){
            float stair=smoothstep(.716,1.934,-p.z);
            k+=stair*patch(q,n,v,float3(44.43,-.697,-56.842),FLAME*1.584,2.182,gloss);
            k+=stair*patch(q,n,v,float3(43.995,-1.059,-58.683),FLAME*1.167,2.268,gloss);
            k+=stair*patch(q,n,v,float3(47.967,-1.301,-58.727),PEARL*1.299,1.146,gloss);
            k+=patch(q,n,v,float3(50.236,-2.009,-52.719),PEARL*1.082,1.231,gloss);
            k+=float3(.42,.419,.468)*(.74-.311*WI_GetNight())*exp2(-.47*power3(q-float3(44.039,.431,-55.162)))*(.331+.669*up);
            float ledge=smoothstep(.0,.355,min(abs(q.x-44.666),abs(q.x-43.536)));
            ao*=lerp(1.,.423+.577*ledge,stair*upper(p.x,2.638,2.964)*smoothstep(1.288,1.421,p.y)*up);
        }else k+=patch(p,n,v,float3(3.326,1.476,7.731),PEARL*_WI_tree*.591,1.91,gloss);
        ao*=.486+.514*smoothstep(.0,.358,p.y+.131*up);
        float sides=smoothstep(.0,.49,min(abs(abs(p.z)-2.016),abs(abs(p.x-3.213)-1.302)));
        ao*=.661+.339*max(sides,1.-up);
        ao*=1.-.387*exp2(-4.5*sq(p.x-1.64)-2.39*abs(p.y))*up;
        k*=float3(.554,.592,.688);
        k+=float3(.015,.026,.045)*(.35+up);
        float ledge=exp2(-3.34*sq(abs(p.z)-1.836)-.782*sq(p.x-1.83));
        ao*=1.-.48*ledge;
        if(abs(p.z)<2.044&&p.x>1.591&&p.x<8.62&&p.y<3.08){
            k+=float3(.093,.088,.093)*exp2(-1.631*sq(p.y-1.219)-.208*sq(p.x-2.03));
            if(wig_fabric==4){
                k*=1.-.617*exp2(-3.418*sq(p.x-1.622)-1.134*sq(1.761-abs(p.z)));
                k*=1.-.368*smoothstep(2.241,3.12,p.y);
                if(p.y<.157)k*=.47+.53*smoothstep(.0,.182,p.y);
            }
            if(p.y<.036&&up>.821){
                float2 stepper=(p.xz-float2(1.573,-2.023))*float2(2.592,5.19);
                stepper.x+=.5*WI_Mod(floor(stepper.y),2.);
                float2 slot=abs(frac(stepper)-.5);
                al*=.412+.588*upper(max(slot.y,slot.x),.466,.491);
                k*=float3(.823,.958,1.119);
                k+=PEARL*.054*exp2(-.493*sq(p.x-2.083)-.748*sq(p.z));
            }
            if(p.x<1.986){
                float rim=smoothstep(1.412,1.883,abs(p.z));
                float arch=upper(abs(p.z),1.262,1.581);
                float neck=smoothstep(2.08,2.327,p.y);
                if(wig_fabric==3||wig_fabric==0){
                    k*=1.-.316*neck*arch;
                    k*=float3(.782,.819,.87)+.084*up;
                    al=lerp(al,((float3)(dot(al,float3(.261,.615,.124)))),.179);
                }
                k+=float3(.176,.17,.162)*rim*(.372+sat(n.x))*(1.-neck);
                float crown=neck*arch*upper(p.y,2.591,2.785);
                k+=float3(.286,.218,.169)*crown*sat(n.x+.135);
                float highlight=exp2(-10.7*sq(abs(p.z)-1.294)-1.241*sq(p.y-1.883));
                k+=float3(.104,.093,.074)*highlight*(.58+.34*sat(n.x));
                if(abs(p.z)>1.557&&p.y<.628)k*=float3(.646,.734,.791);
                k*=1.-.19*smoothstep(2.45,3.048,p.y);
            }
            if(loft>.5&&p.z< -1.186){
                if(wig_fabric==7){
                    float fold=smoothstep(.043,.891,n.x-.267*n.z);
                    float roll=sin(43.693*p.z+9.438*p.x-5.623*p.y+1.791*sin(4.309*p.x-2.121*p.y)+g*.921);
                    k+=float3(.071,.073,.089)*smoothstep(.218,2.19,p.y)*(.36+.757*fold);
                    k*=(.686+.484*fold)*(.84+.189*roll);
                }
                if(wig_fabric==4||up>.76)ao*=1.-.625*exp2(-4.94*sq(p.x-2.129)-12.84*sq(p.z+1.969));
            }
        }
        if(p.x<=1.422 && p.x>=-3.30 && abs(p.z)<1.986 && (q.y<-.606 || (q.y<.233 && p.z> -1.618 && p.z<.928)) && q.y>=-22.402){
            // Stagger the cool spill on the rear brick and the warmer,
            // reflected light on the guide. No emissive tubes in the well.
            float rear=1.-smoothstep(-2.91,-1.58,p.x);
            float face=sat(dot(n,normalize(float3(.594,.764,-.253))));
            float hot=exp2(-.437*sq(q.y+17.84)-.882*sq(p.z+.469));
            float cold=exp2(-.695*sq(q.y+1.631)-.353*sq(p.z+.201));
            float cove=exp2(-.048*sq(q.y+10.69));
            float3 fill=lerp(float3(.176,.166,.226),float3(.213,.196,.208),rear);
            k=fill*(.641+.571*face+.251*up);
            k+=float3(.064,.084,.152)*cove*(.62+face);
            float onWall=smoothstep(1.55,1.954,abs(p.z));
            k+=float3(.094,.064,.061)*onWall*(.32+.68*exp2(-.73*sq(p.x+.74)));
            // Blue return above the working gear, warm bounce from the
            // case and the car. Soft edges cross the old landing divide.
            k+=float3(.103,.132,.261)*rear*exp2(-.203*sq(q.y+7.41)-.31*sq(p.z-.21));
            k+=float3(.235,.195,.181)*exp2(-.284*sq(q.y-_WI_lift_y-2.21))*(.326+.597*face);
            float3 glint=float3(.592,.484,.416)*hot+float3(.497,.527,.786)*cold;
            glint+=float3(.292,.383,.711)*exp2(-1.18*sq(q.y+16.69)-.62*sq(p.z-.317));
            k+=glint*(.229+.614*rear)*(.247+.776*face);
            float3 lampRay=normalize(float3(-1.91,1.025,.03)-float3(p.x,0.,p.z));
            k+=glint*pow(sat(dot(n,normalize(lampRay+v+float3(0.,.001,0.)))),12.)*metal*.48;
            float seam=smoothstep(.0,.167,min(p.x+3.28,min(1.425-p.x,1.992-abs(p.z))));
            ao=.704+.296*seam;
            al=lerp(al,dot(al,float3(.24,.481,.279)).xxx,.138+.058*metal);
            if(abs(n.y)>.85 && (q.y>.217 || abs(q.y+.611)<.005 || q.y< -22.379)){
                // The uninterrupted iron closure at the head and pit is
                // visible from close underneath. Read the plate returns
                // in the light, with no additional depth in the lid sweep.
                float2 edges=(frac((p.xz+float2(.148,.0))/float2(1.16,.976))-.5)*float2(1.16,.976);
                float edge=min(abs(edges.x),abs(edges.y));
                float grout=1.-smoothstep(.001,.005,edge);
                float flange=1.-smoothstep(.0,.016,abs(edge-.021));
                float warm=exp2(-.445*sq(p.x+1.26)-.68*sq(p.z-.144));
                float contact=1.-smoothstep(.0,.37,min(1.957-abs(p.z),1.43-p.x));
                al=al*(1.-grout*.58)+float3(.032,.025,.023)*(.85+.21*g+.42*flange-.58*grout);
                k+=lerp(float3(.213,.193,.209),float3(.635,.565,.612),warm)*(1.-.475*contact);
            }
        }
        shine=.581;
    }
    float3 result=(al*k+gleam(n,v,al,metal,gloss,g,k)*shine)*ao;
    if(((int)_WI_area)==0&&metal>.05){
        float band=wig_at.x+1.113*(wig_at.y-_WI_lift_y)-wig_at.z*.47+g*.152;
        float sheen=smoothstep(.44,.84,sin(band*6.7));
        result+=lerp(float3(.099,.128,.173),float3(.248,.17,.091),metal)*gloss*(.06+.388*sheen)*ao;
    }
    if(((int)_WI_area)==0){
        float3 m0=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
        if(m0.z< -2.047){
            float2 ring=m0.xy-float2(-.012,1.091);
            result*=.483+.379*upper(length(ring),.438,1.271);
            float shade=1.-.578*smoothstep(.966,1.982,m0.y)*smoothstep(.012,.501,m0.x);
            float toast=exp2(-8.73*sq(m0.x+.206)-5.359*sq(m0.y-1.011));
            result*=shade;
            result+=(float3(.088,.05,.014)*toast+.011*max(up,sat(n.x)))*gloss*ao;
            if(m0.z< -2.395)result*=.6;
            if(m0.z> -2.158)result*=float3(.934,.756,.652);
            result*=.681+.36*smoothstep(.093,.419,m0.y);
        }
        if(m0.y>1.995&&m0.y<2.364&&m0.z<1.181){
            float frame=upper(abs(m0.x),.451,.491)*upper(abs(m0.z+.428),.476,.512);
            float base=upper(abs(m0.x),.756,.822)*upper(abs(m0.z+.428),.751,.844);
            result*=1.+.711*base-1.311*frame;
            result+=float3(.014,.012,.013)*(1.-frame)*base;
            if(m0.y<2.243&&m0.y>2.139)result+=float3(.043,.033,.021)*base*.59;
        }
        if(m0.z>1.38){
            float anchor_y=wig_at.y+(wig_at.y< -12.?21.6:3.864);
            float streak=exp2(-1.088*sq(anchor_y-1.093)-.41*sq(m0.x));
            result*=float3(.418,.436,.421)+.108*streak;
            result+=al*float3(.062,.061,.051)*streak;
        }
        if(m0.y>1.74&&m0.z<1.311)result*=1.-.509*smoothstep(1.766,2.311,m0.y);
        if(abs(m0.x)>.61 && m0.y<1.23 && m0.z<.41&&m0.x>0.){
            float plinth=upper(abs(m0.x-1.025),.163,.239)*upper(m0.z,-1.6,-1.526)*smoothstep(-2.105,-2.05,m0.z);
            float3 antique=float3(.046,.057,.037);
            result+=antique*plinth*(.052+.133*g+.091*up);
            result*=1.-.28*plinth;
            if(wig_fabric==22)result=result*1.53+float3(.081,.067,.052);
        }
        if(m0.z<1.363&&m0.y<.032&&up>.812){
            float wiGL_line=upper(abs(m0.z+.542),1.612,1.885);
            float polished=upper(abs(abs(m0.x)-1.306),.07,.22);
            result+=float3(.037,.027,.022)*wiGL_line*smoothstep(.46,1.432,abs(m0.x));
            result+=float3(.018,.014,.01)*wiGL_line*polished;
            float lacquer=smoothstep(.98,1.333,abs(m0.x))*upper(abs(m0.x),1.583,1.703);
            result+=float3(.084,.063,.044)*lacquer*exp2(-1.482*sq(m0.z+.63))*(.783+.456*g);
            result+=float3(.013,.012,.014)*(.72+.24*g)*wiGL_line;
            result*=float3(.583,.508,.445)+.141*lacquer;
        }
        if(abs(m0.x)>1.609&&m0.z> -2.331&&m0.z<1.187&&m0.y>0.&&m0.y<2.2){
            float lamp=exp2(-2.704*sq(m0.y-1.59));
            result+=float3(.12,.092,.053)*lamp*sat(abs(n.z))*(.41+.664*g);
        }
        if(m0.z< -2.276&&m0.y>1.32&&m0.x>.13){
            result*=.58+.23*smoothstep(-2.39,-2.271,m0.z);
        }
    }
    if(wig_fabric==18)result=al*(((int)_WI_area)==1?.855:2.126);
    if(wig_fabric==20)result=al*(((int)_WI_area)==0?.473:1.057);
    if(wig_fabric==20 && ((int)_WI_area)==1){
        float scan=.963+.037*cos(305.88*wig_local.y+TIME*.256);
        float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        float2 face=p.z< -40.615?float2((p.z+41.262)/.174,(p.y-1.275)/.106):float2((p.z+40.192)/.152,(p.y-1.258)/.129);
        float cathode=exp2(-.992*power2(face));
        result=al*float3(.74,.79,.841)*(.125+.469*cathode)*scan+float3(.003,.008,.009)*upper(abs(face.y+.38),.055,.482);
        result*=float3(.883,.865,.823);
        float3 curve=normalize(n+float3(.0,face.y*.142,face.x*.136));
        float edge_glint=rp_square(1.-sat(dot(v,curve)));
        float tube0=rp_linear_lamp(v,curve,float3(48.089,2.904,-38.329)-p,float3(1.,0.,0.),.332,.27);
        result+=float3(.03,.117,.149)*(.143*cathode+.141*edge_glint)+float3(.266,.356,.409)*tube0;
        result+=float3(.024,.046,.052)*exp2(-8.*sq(face.y-.58+.12*face.x))*cathode;
    }
    if(((int)_WI_area)==1){
        float3 wp=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        float3 plate=sealLeaf?uvp:wp;
        float around=exp2(-.831*sq(wp.x-49.4)-.534*sq(wp.z+41.012));
        if(wig_fabric==22&&wp.y>2.02&&wp.x>49.){
            
            float pearl=exp2(-10.01*sq(wp.z+41.603)-2.3*sq(wp.y-2.354));
            result*=float3(.838,.751,.708)+pearl*float3(.197,.27,.311);
            result+=float3(.09,.071,.057)*pearl*(.49+.5*al.r);
        }
        if(wig_fabric==13||wig_fabric==22)result*=float3(.765,.859,.98);
        if(up>.707&&wig_fabric==22&&wp.y<.054){
            float2 sheet=float2(wp.x-wp.z*.387,wp.x*.387+wp.z);
            float3 toned=lerp(al,((float3)(dot(al,float3(.302,.607,.091)))),.614)*float3(.169,.142,.131)*(.582+.561*k)*(.721+.279*ao);
            float crease=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,sheet*float2(.37,1.436)).g;
            float grain0=_WI_wash.Sample(WI_trilinear_repeat_sampler,sheet*4.722).r;
            result=toned*(.516+.647*crease+.487*grain0);
        }
        if(wig_fabric==6||wig_fabric==2||wig_fabric==25||wig_fabric==23||wig_fabric==0){
            float stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.x-plate.z,plate.y+plate.z*.169)*.376).g;
            result*=float3(.922,.946,.968);
            float fall=smoothstep(-42.971,-41.416,wp.z);
            float east=smoothstep(47.981,49.,wp.x);
            result*=1.-.227*east*(1.-fall);
            result+=float3(.021,.017,.012)*east*exp2(-1.236*sq(wp.z+40.77)-1.26*sq(wp.y-2.67))*ao;
            result+=float3(.021,.018,.014)*exp2(-1.327*sq(wp.z+37.788)-.876*sq(wp.x-48.01)-1.563*sq(wp.y-2.72));
            result*=.912+.188*stain;
        }
        if(wig_fabric==3)result*=.472;
        result*=1.-.233*smoothstep(1.91,3.,wp.y)*step(.59,-n.y);
        if(wig_fabric==6||wig_fabric==2||wig_fabric==25){
            float strain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.y,plate.x-plate.z)*.664).g;
            result*=.963+.088*strain;
        }
        if(wp.y<.988 && wig_fabric==0)result+=float3(.01,.008,.006)*around*ao;
        if(wig_fabric==13&&wp.z<-41.95)result+=float3(.052,.043,.032)*ao*(.41+.61*max(up,sat(-n.x)));
        if(wp.y>=.161&&wp.y<3.12 && wp.x>=45.009){
            float abrasive=_WI_wash.Sample(WI_trilinear_repeat_sampler,float2(plate.x-plate.z,plate.y)*float2(3.143,.636)).r;
            float etch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.z+plate.x,plate.y)*float2(2.943,6.714)-.225).g;
            if(wig_fabric==6){
                result*=.672+.619*abrasive+.129*etch;
                float rust=exp2(-3.463*sq(wp.x-49.78)-2.444*sq(wp.z+39.614));
                result*=1.-.439*rust*smoothstep(.39,.496,abrasive);
            }
            if(wig_fabric==2||wig_fabric==25||wig_fabric==0||wig_fabric==3){
                result*=.854+.186*abrasive+.133*etch;
                float patina=smoothstep(.554,.751,etch+abrasive*.214-.103);
                result+=al*float3(.017,.013,.011)*patina*ao;
            }
            float over=exp2(-2.786*sq(wp.x-49.613)-.689*sq(wp.z+40.918)-.724*sq(wp.y-2.789));
            float lamp=exp2(-3.279*sq(wp.x-48.098)-2.416*sq(wp.z+37.974)-1.584*sq(wp.y-2.884));
            float ray=exp2(-.921*sq(wp.z+40.616)-.799*sq(wp.y-2.128)-1.354*sq(wp.x-49.359));
            float mask=wig_fabric==6?1.0:(wig_fabric==22?.086:.31);
            result+=float3(.081,.068,.054)*(.471*over+lamp*.64+.139*ray)*(.54+ao*.46)*mask;
            if(wig_fabric==13&&wp.z< -41.971)result+=float3(.012,.015,.018)*ao;
            if(wig_fabric==20)result*=float3(.917,.796,.839);
        }
        if(wp.y<.04 && wig_fabric==23)result*=.658+.733*exp2(-.212*sq(wp.x-46.127)-.393*sq(wp.z+40.313));
        if(wp.y>3.049)result*=.541;
        if(wp.x>48.81&&wp.z< -39.44&&wp.z> -42.01&&wp.y>.838&&wp.y<1.506){
            float tube_light=exp2(-2.723*sq(wp.x-49.32)-.515*sq(wp.z+41.021));
            if(wig_fabric==2||wig_fabric==25)result*=1.+tube_light*(.562+.631*sat(-n.x)+.149*up);
            if(wig_fabric==20)result+=float3(.014,.014,.012)*tube_light;
        }
        if(wp.z> -38.47&&wp.y>.278&&wp.x>46.788&&wp.x<48.81){
            float press=upper(abs(wp.x-47.846),.64,.79)*upper(abs(wp.y-1.177),.841,1.184);
            
            float cast=smoothstep(-37.97,-37.83,wp.z)*upper(wp.z,-37.701,-37.65);
            if(wig_fabric==2||wig_fabric==25)result*=1.+press*(-.199-.165*cast+.225*n.y-.128*n.x);
        }
        if(wp.y<2.16&&wp.z< -42.069&&wp.x>49.18&&wp.y>.961&&wig_fabric==2)result*=1.17;
        if(wp.y<.799&&wp.x>49.401&&wp.z< -39.41)result*=.84;
        if(wp.z<-41.01 && wp.x>49.2 && wp.y>2.13 && wig_fabric==6)result*=.826;
    }
    float d=length(CAMERA_POSITION_WORLD-wig_at);
    if(rp_body){
        
        float3 probe_p=((int)_WI_area)==0?float3(wig_at.x,wig_at.y-_WI_lift_y-3.86,wig_at.z):wig_at;
        int index0=((int)_WI_area)==0?33:30;
        bool inset=((int)_WI_area)==2&&wig_fabric==4;
        float enamel=rp_clamp(.171+.414*metal+.293*rp_m.coat);
        float3 spill=rp_ibl(rp_m,index0,probe_p,v,ao,((int)_WI_area)==0?.769:(inset?.547:.722),.454+.53*enamel);
        if(index0==30){
            
            
            
            float3 keep=((int)_WI_area)==1?lerp(float3(.973,.971,.975),float3(.904,.913,.927),smoothstep(.41,.969,-n.y)):(inset?float3(1.024,1.025,1.019):float3(.981,.985,.99));
            result*=keep;
            float panel_lobe=((int)_WI_area)==1?lerp(.426,.249,abs(n.y)):(inset?.198:.327);
            spill+=rp_focus(rp_m,30,wig_at,v,ao)*panel_lobe;
            if(((int)_WI_area)==1){
                float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
                float3 left=float3(49.279,2.832,-40.774)-p;
                float3 lock=float3(48.089,2.904,-38.329)-p;
                float3 strip=float3(46.031,2.916,-38.358)-p;
                float shine=rp_linear_lamp(v,n,left,float3(0.,0.,1.),.561,rp_m.rough);
                float rail0=rp_linear_lamp(v,n,lock,float3(1.,0.,0.),.368,rp_m.rough);
                rail0+=rp_linear_lamp(v,n,strip,float3(1.,0.,0.),.277,rp_m.rough);
                float peak=sat(dot(n,normalize(lock))+.17);
                float3 ivory=float3(.953,.796,.641);
                float3 blue=float3(.793,.837,.891);
                float3 wash0=ivory*(.409+.427*peak)/(1.+.529*dot(lock,lock));
                wash0+=blue*.49/(1.+1.32*dot(strip,strip));
                float polished=(.031+metal*.376+.211*rp_m.coat)*smoothstep(-.994,-.281,n.y);
                float3 tubeLight=ivory*shine+blue*rail0;
                if(sealLeaf){
                    float unshaded=1.-smoothstep(-37.72,-37.18,p.z);
                    float3 tint=al/max(max(al.r,al.g),max(al.b,.01));
                    tubeLight*=lerp(float3(1.,1.,1.),tint,.52*metal)*(.14+.67*unshaded);
                }
                spill+=ao*(tubeLight*polished+al*wash0*(.106+.123*peak));
                
                
                float crt=exp2(-5.491*sq(p.x-48.524)-7.24*sq(p.y-1.044)-1.749*sq(p.z+40.794));
                spill+=ao*(.046+.698*al)*float3(.036,.144,.124)*crt*sat(.46+.67*n.y+.41*n.x);
            }
        }else{
            
            
            float3 car=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
            float3 nc=float3(-n.z,n.y,n.x);
            float3 vc=float3(-v.z,v.y,v.x);
            float3 origin=float3(sign(car.x)*1.612,1.716,lerp(-1.821,.715,smoothstep(-.966,-.14,car.z)));
            float tube=rp_linear_lamp(vc,nc,origin-car,float3(.0,1.,.0),.246,rp_m.rough);
            float warm=exp2(-1.51*sq(abs(car.x)-1.573)-1.384*sq(car.y-1.687));
            float top=exp2(-.531*sq(car.x)-.45*sq(car.z+.616)-1.13*sq(car.y-.284));
            result*=float3(.963,.982,.996);
            spill+=ao*(float3(1.,.729,.487)*(.139*al*warm+(.107+.421*metal)*tube)+top*al*float3(.063,.088,.128)*sat(n.y));
        }
        float3 overhead=((int)_WI_area)==0?float3(.122,.084,.041):float3(.124,.096,.071);
        float upper_plane=smoothstep(-.479,.873,n.y);
        float highlight=rp_square(1.-sat(dot(n,v)))*(.131+.673*metal);
        float panel=((int)_WI_area)==2?exp2(-.059*sq(wig_at.x-44.774)-.063*sq(wig_at.z+41.319)):1.;
        float3 cool=float3(.043,.068,.089)*sat(.31+.693*n.z);
        result*=lerp(1.,rp_m.cavity,inset?.14:.313);
        
        
        float reflected=((int)_WI_area)==1?.224:(inset?.116:.261);
        reflected*=1.-duct;
        spill*=1.-.973*duct;
        result+=spill+al*ao*(overhead*(.17+.66*upper_plane)*panel+cool*.54)*reflected;
        result+=float3(.009,.009,.01)*highlight*ao*panel*(1.-.93*duct);
    }
    ALBEDO=lerp(result,veil,1.-exp2(-.00197*d*sqrt(d)));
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
float _WI_lift_y;
float _WI_passage;
float _WI_tree;
float _WI_grille;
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

static const float3 FLAME=float3(1.,.658,.341);
static const float3 PEARL=float3(1.,.812,.627);
static const float3 INK=float3(.389,.648,.956);
float3 patch(float3 p,float3 n,float3 v,float3 WI_GLight,float3 c,float range,float polish){
    float3 d=WI_GLight-p;
    float r=dot(d,d);
    float fall=1./(1.+r*range);
    float h=lobe(n,d);
    float highlight=glint(n,v,d,31.);
    return c*fall*(.089+h*.47+.372*smoothstep(.123,.571,h)+.892*polish*highlight);
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 uvp=wig_at;
    if(((int)_WI_area)==0)uvp.y-=_WI_lift_y;
    if(((int)_WI_area)==2&&wig_fabric==4)uvp*=float3(1.802,1.742,1.802);
    float3 sealOrigin=MODEL_MATRIX[3].xyz;
    bool sealLeaf=((int)_WI_area)==1 && all(abs(sealOrigin-float3(48.555,-21.6,-37.566))<.001);
    float3 sealX=-MODEL_MATRIX[0].xyz;
    float3 sealZ=-MODEL_MATRIX[2].xyz;
    if(sealLeaf){
        uvp=sealOrigin+wig_local*float3(-1.,1.,-1.);
        n=float3(dot(n,sealX),n.y,dot(n,sealZ));
    }
    float3 al=textile(COLOR.rgb,UV,uvp,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,uvp,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,((int)_WI_area)==2&&wig_fabric==4?.348:(wig_fabric==23?.562:.913));
        al=rp_m.colour;
        if(sealLeaf){
            float3 detail=rp_m.normal;
            rp_m.normal=detail.x*sealX+float3(0.,detail.y,0.)+detail.z*sealZ;
        }
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    if(((int)_WI_area)==2&&wig_fabric==4){
        float calm=dot(al,float3(.291,.571,.138));
        al=lerp(((float3)(calm))*float3(1.167,.986,.943),al,.369);
    }
    float ao=shadow(wig_at),up=sat(n.y);
    float3 k;
    float3 veil=float3(.036,.034,.041);
    float shine=1.;
    float duct=0.;
    if(((int)_WI_area)==0){
        float3 p=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
        float3 nl=float3(-n.z,n.y,n.x);
        float3 vl=float3(-v.z,v.y,v.x);
        if(abs(p.z-1.517)<.157 && p.z>1.385){p.y=wig_at.y+(wig_at.y< -12.?21.6:3.864);}
        if(p.z<1.387){
            ao*=soot(p,nl,float3(-2.01,-.24,-2.71),float3(4.10,3.63,4.32),.03);
            ao*=.53+.47*smoothstep(.0,.421,p.y+up*.14);
        }
        k=float3(.133,.118,.149)*(.92+.38*n.y);
        float phase=.995+.019*sin(4.13*TIME);
        float3 w=float3(-1.612,1.716,lerp(-1.821,.715,smoothstep(-.966,-.14,p.z)));
        k+=patch(p,nl,vl,w,FLAME*(1.628*phase),3.225,gloss);
        k+=patch(p,nl,vl,w*float3(-1.,1.,1.),FLAME*(1.855*phase),3.112,gloss);
        k+=patch(p,nl,vl,float3(.198,1.94,-.12),PEARL*.752,2.065,gloss);
        k+=float3(.117,.094,.094)*up;
        k=lerp(k,float3(.253,.213,.196)*(.871+.303*sat(-n.y+n.x)),smoothstep(1.277,1.427,p.z));
        k*=float3(.733,.777,.916);
        float axle=clamp(1.48-.635*abs(p.x)-.48*abs(p.y-.967),.28,1.);
        if(p.z< -2.005){k*=.394+.642*axle;ao*=.774+.212*smoothstep(-2.37,-2.19,p.z);}
        if(p.z> -1.582&&p.z<1.162)k+=float3(.105,.101,.091)*up;
        if(wig_fabric==22&&p.y<1.01)k+=PEARL*.539;
        if(p.y>2.301&&p.z<1.366){
            float edge=smoothstep(2.301,2.498,p.y);
            float3 fill=float3(.338,.239,.297)*(.64+.47*nl.y);
            fill+=float3(.231,.223,.341)*patch(p,nl,vl,float3(.365,4.294,-1.32),((float3)(1.)),.553,gloss);
            fill+=float3(.202,.12,.074)*upper(abs(p.x),.055,1.801)*up;
            k=lerp(k,fill,edge);
        }
        shine=1.122;
    }else if(((int)_WI_area)==1){
        float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        ao*=soot(p,n,float3(37.46,-.28,-46.41),float3(12.768,4.368,9.408),.056);
        ao*=.642+.358*smoothstep(0.,.496,p.y+.161*up);
        k=float3(.045,.039,.052)*(.918+.245*n.y);
        
        
        float3 left=float3(49.279,2.832,clamp(p.z,-41.335,-40.213));
        float3 dial=float3(clamp(p.x,47.771,48.408),2.904,-38.329);
        float3 pipe_light=float3(clamp(p.x,45.809,46.261),2.916,-38.358);
        float3 old=float3(.945,.799,.658);
        k+=patch(p,n,v,left,old*1.184,1.381,gloss);
        k+=patch(p,n,v,dial,old*1.011,1.341,gloss);
        k+=patch(p,n,v,pipe_light,old*.927,1.318,gloss);
        k+=patch(p,n,v,float3(39.946,2.77,-38.335),PEARL*1.083,.706,gloss);
        k+=patch(p,n,v,float3(38.461,2.838,-42.51),PEARL*.939,.928,gloss);
        k+=patch(p,n,v,float3(p.x<43.72?39.793:47.781,2.939,-45.52),PEARL*.641,1.477,gloss);
        k+=patch(p,n,v,float3(48.79,1.136,-40.712),float3(.097,.165,.183),6.72,gloss);
        k+=patch(p,n,v,float3(48.28,1.382,-41.035),float3(.324,.267,.197),1.462,.1);
        k+=patch(p,n,v,float3(46.388,1.222,-38.727),float3(.198,.123,.113),2.346,.1);
        if(up>.74 && p.y<.017 && wig_fabric==23){
            float2 slab=frac((p.xz+float2(-37.794,46.016))*float2(11./12.013,9./8.24));
            float seam=min(min(slab.x,1.-slab.x),min(slab.y,1.-slab.y));
            al*=lerp(.13,1.,smoothstep(.003,.009,seam));
            k+=float3(.072,.058,.047)*(upper(seam,.007,.012));
        }
        k+=float3(.911,.763,.678)*up*(.037+exp2(-.474*power2(p.xz-float2(46.934,-40.784))));
        bool sealReveal=abs(p.x-47.846)<.735 && p.y<2.249 && p.z> -37.872 && p.z< -37.259;
        if(sealLeaf||sealReveal){
            float3 cold=float3(47.846,1.634,-34.86)-p;
            float facing=saturate(dot(n,normalize(cold)));
            k+=INK*_WI_passage*(.024+.29*facing)/(1.+.37*dot(cold,cold));
        }else k+=_WI_passage*patch(p,n,v,float3(47.846,1.634,-37.11),INK,1.04,gloss);
        k+=patch(p,n,v,float3(46.613,1.345,-38.417),PEARL*.181,3.261,gloss);
        if(wig_fabric==6){
            float2 q=abs(n.x)>.63?p.zy:p.xy;
            float3 stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.447,.165)+.561).rgb;
            float cut=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*float2(1.139,.316)+stain.rr*.126).g;
            float streaks=upper(.518*stain.b+.482*cut,.244,.504);
            al*=lerp(float3(1.12,1.121,1.195),float3(.754,.757,.798),streaks);
        }
        
        if(p.x>49.795&&p.z< -37.297&&p.z> -42.849&&p.y>2.193&&p.y<2.908){
            float reach0=max(0.,p.x-49.791)+max(0.,p.z+42.012);
            float reach1=abs(p.z+37.30);
            float3 wall=float3(.022,.022,.032)+float3(.143,.119,.093)*exp2(-3.25*reach0)+float3(.09,.175,.251)*exp2(-1.654*reach1);
            duct=smoothstep(49.796,49.963,p.x);
            k=lerp(k,wall,duct);
            ao=lerp(ao,.73,smoothstep(49.808,50.19,p.x));
        }
        if(p.x>48.31&&p.z< -41.612&&p.z> -43.03){
            
            ao*=1.-_WI_grille*.72*up*exp2(-31.43*sq(p.x-49.117)-47.*sq(max(0.,abs(p.z+42.412)-.322)))*upper(p.y,.034,.316);
        }
        if(p.z> -38.178){
            float exposure=1.;
            if(sealLeaf||sealReveal)exposure=.095+.67*saturate(n.z);
            k+=float3(.123,.182,.269)*smoothstep(-37.69,-37.29,p.z)*exposure;
        }
        shine=.572;
    }else{
        float loft=step(-12.,wig_at.y);
        float3 p=float3(wig_at.x-41.94,wig_at.y+lerp(21.60,3.864,loft),wig_at.z+53.36);
        float3 q=float3(wig_at.x,wig_at.y,wig_at.z);
        k=float3(.115,.091,.097)*(.846+.243*n.y);
        k+=patch(p,n,v,float3(1.754,1.802,-1.042),FLAME*.697,1.39,gloss);
        k+=patch(p,n,v,float3(1.754,1.802,1.13),FLAME*.77,1.39,gloss);
        k+=patch(p,n,v,float3(4.153,2.362,.467),PEARL*.734,.934,gloss);
        if(loft<.5)k+=patch(p,n,v,p.z<4.558?float3(5.963,2.795,3.48):float3(3.168,2.781,6.036),PEARL*1.43,1.138,gloss)*smoothstep(1.313,2.376,p.z);
        if(loft>.5){
            float stair=smoothstep(.716,1.934,-p.z);
            k+=stair*patch(q,n,v,float3(44.43,-.697,-56.842),FLAME*1.584,2.182,gloss);
            k+=stair*patch(q,n,v,float3(43.995,-1.059,-58.683),FLAME*1.167,2.268,gloss);
            k+=stair*patch(q,n,v,float3(47.967,-1.301,-58.727),PEARL*1.299,1.146,gloss);
            k+=patch(q,n,v,float3(50.236,-2.009,-52.719),PEARL*1.082,1.231,gloss);
            k+=float3(.42,.419,.468)*(.74-.311*WI_GetNight())*exp2(-.47*power3(q-float3(44.039,.431,-55.162)))*(.331+.669*up);
            float ledge=smoothstep(.0,.355,min(abs(q.x-44.666),abs(q.x-43.536)));
            ao*=lerp(1.,.423+.577*ledge,stair*upper(p.x,2.638,2.964)*smoothstep(1.288,1.421,p.y)*up);
        }else k+=patch(p,n,v,float3(3.326,1.476,7.731),PEARL*_WI_tree*.591,1.91,gloss);
        ao*=.486+.514*smoothstep(.0,.358,p.y+.131*up);
        float sides=smoothstep(.0,.49,min(abs(abs(p.z)-2.016),abs(abs(p.x-3.213)-1.302)));
        ao*=.661+.339*max(sides,1.-up);
        ao*=1.-.387*exp2(-4.5*sq(p.x-1.64)-2.39*abs(p.y))*up;
        k*=float3(.554,.592,.688);
        k+=float3(.015,.026,.045)*(.35+up);
        float ledge=exp2(-3.34*sq(abs(p.z)-1.836)-.782*sq(p.x-1.83));
        ao*=1.-.48*ledge;
        if(abs(p.z)<2.044&&p.x>1.591&&p.x<8.62&&p.y<3.08){
            k+=float3(.093,.088,.093)*exp2(-1.631*sq(p.y-1.219)-.208*sq(p.x-2.03));
            if(wig_fabric==4){
                k*=1.-.617*exp2(-3.418*sq(p.x-1.622)-1.134*sq(1.761-abs(p.z)));
                k*=1.-.368*smoothstep(2.241,3.12,p.y);
                if(p.y<.157)k*=.47+.53*smoothstep(.0,.182,p.y);
            }
            if(p.y<.036&&up>.821){
                float2 stepper=(p.xz-float2(1.573,-2.023))*float2(2.592,5.19);
                stepper.x+=.5*WI_Mod(floor(stepper.y),2.);
                float2 slot=abs(frac(stepper)-.5);
                al*=.412+.588*upper(max(slot.y,slot.x),.466,.491);
                k*=float3(.823,.958,1.119);
                k+=PEARL*.054*exp2(-.493*sq(p.x-2.083)-.748*sq(p.z));
            }
            if(p.x<1.986){
                float rim=smoothstep(1.412,1.883,abs(p.z));
                float arch=upper(abs(p.z),1.262,1.581);
                float neck=smoothstep(2.08,2.327,p.y);
                if(wig_fabric==3||wig_fabric==0){
                    k*=1.-.316*neck*arch;
                    k*=float3(.782,.819,.87)+.084*up;
                    al=lerp(al,((float3)(dot(al,float3(.261,.615,.124)))),.179);
                }
                k+=float3(.176,.17,.162)*rim*(.372+sat(n.x))*(1.-neck);
                float crown=neck*arch*upper(p.y,2.591,2.785);
                k+=float3(.286,.218,.169)*crown*sat(n.x+.135);
                float highlight=exp2(-10.7*sq(abs(p.z)-1.294)-1.241*sq(p.y-1.883));
                k+=float3(.104,.093,.074)*highlight*(.58+.34*sat(n.x));
                if(abs(p.z)>1.557&&p.y<.628)k*=float3(.646,.734,.791);
                k*=1.-.19*smoothstep(2.45,3.048,p.y);
            }
            if(loft>.5&&p.z< -1.186){
                if(wig_fabric==7){
                    float fold=smoothstep(.043,.891,n.x-.267*n.z);
                    float roll=sin(43.693*p.z+9.438*p.x-5.623*p.y+1.791*sin(4.309*p.x-2.121*p.y)+g*.921);
                    k+=float3(.071,.073,.089)*smoothstep(.218,2.19,p.y)*(.36+.757*fold);
                    k*=(.686+.484*fold)*(.84+.189*roll);
                }
                if(wig_fabric==4||up>.76)ao*=1.-.625*exp2(-4.94*sq(p.x-2.129)-12.84*sq(p.z+1.969));
            }
        }
        if(p.x<=1.422 && p.x>=-3.30 && abs(p.z)<1.986 && (q.y<-.606 || (q.y<.233 && p.z> -1.618 && p.z<.928)) && q.y>=-22.402){
            // Stagger the cool spill on the rear brick and the warmer,
            // reflected light on the guide. No emissive tubes in the well.
            float rear=1.-smoothstep(-2.91,-1.58,p.x);
            float face=sat(dot(n,normalize(float3(.594,.764,-.253))));
            float hot=exp2(-.437*sq(q.y+17.84)-.882*sq(p.z+.469));
            float cold=exp2(-.695*sq(q.y+1.631)-.353*sq(p.z+.201));
            float cove=exp2(-.048*sq(q.y+10.69));
            float3 fill=lerp(float3(.176,.166,.226),float3(.213,.196,.208),rear);
            k=fill*(.641+.571*face+.251*up);
            k+=float3(.064,.084,.152)*cove*(.62+face);
            float onWall=smoothstep(1.55,1.954,abs(p.z));
            k+=float3(.094,.064,.061)*onWall*(.32+.68*exp2(-.73*sq(p.x+.74)));
            // Blue return above the working gear, warm bounce from the
            // case and the car. Soft edges cross the old landing divide.
            k+=float3(.103,.132,.261)*rear*exp2(-.203*sq(q.y+7.41)-.31*sq(p.z-.21));
            k+=float3(.235,.195,.181)*exp2(-.284*sq(q.y-_WI_lift_y-2.21))*(.326+.597*face);
            float3 glint=float3(.592,.484,.416)*hot+float3(.497,.527,.786)*cold;
            glint+=float3(.292,.383,.711)*exp2(-1.18*sq(q.y+16.69)-.62*sq(p.z-.317));
            k+=glint*(.229+.614*rear)*(.247+.776*face);
            float3 lampRay=normalize(float3(-1.91,1.025,.03)-float3(p.x,0.,p.z));
            k+=glint*pow(sat(dot(n,normalize(lampRay+v+float3(0.,.001,0.)))),12.)*metal*.48;
            float seam=smoothstep(.0,.167,min(p.x+3.28,min(1.425-p.x,1.992-abs(p.z))));
            ao=.704+.296*seam;
            al=lerp(al,dot(al,float3(.24,.481,.279)).xxx,.138+.058*metal);
            if(abs(n.y)>.85 && (q.y>.217 || abs(q.y+.611)<.005 || q.y< -22.379)){
                // The uninterrupted iron closure at the head and pit is
                // visible from close underneath. Read the plate returns
                // in the light, with no additional depth in the lid sweep.
                float2 edges=(frac((p.xz+float2(.148,.0))/float2(1.16,.976))-.5)*float2(1.16,.976);
                float edge=min(abs(edges.x),abs(edges.y));
                float grout=1.-smoothstep(.001,.005,edge);
                float flange=1.-smoothstep(.0,.016,abs(edge-.021));
                float warm=exp2(-.445*sq(p.x+1.26)-.68*sq(p.z-.144));
                float contact=1.-smoothstep(.0,.37,min(1.957-abs(p.z),1.43-p.x));
                al=al*(1.-grout*.58)+float3(.032,.025,.023)*(.85+.21*g+.42*flange-.58*grout);
                k+=lerp(float3(.213,.193,.209),float3(.635,.565,.612),warm)*(1.-.475*contact);
            }
        }
        shine=.581;
    }
    float3 result=(al*k+gleam(n,v,al,metal,gloss,g,k)*shine)*ao;
    if(((int)_WI_area)==0&&metal>.05){
        float band=wig_at.x+1.113*(wig_at.y-_WI_lift_y)-wig_at.z*.47+g*.152;
        float sheen=smoothstep(.44,.84,sin(band*6.7));
        result+=lerp(float3(.099,.128,.173),float3(.248,.17,.091),metal)*gloss*(.06+.388*sheen)*ao;
    }
    if(((int)_WI_area)==0){
        float3 m0=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
        if(m0.z< -2.047){
            float2 ring=m0.xy-float2(-.012,1.091);
            result*=.483+.379*upper(length(ring),.438,1.271);
            float shade=1.-.578*smoothstep(.966,1.982,m0.y)*smoothstep(.012,.501,m0.x);
            float toast=exp2(-8.73*sq(m0.x+.206)-5.359*sq(m0.y-1.011));
            result*=shade;
            result+=(float3(.088,.05,.014)*toast+.011*max(up,sat(n.x)))*gloss*ao;
            if(m0.z< -2.395)result*=.6;
            if(m0.z> -2.158)result*=float3(.934,.756,.652);
            result*=.681+.36*smoothstep(.093,.419,m0.y);
        }
        if(m0.y>1.995&&m0.y<2.364&&m0.z<1.181){
            float frame=upper(abs(m0.x),.451,.491)*upper(abs(m0.z+.428),.476,.512);
            float base=upper(abs(m0.x),.756,.822)*upper(abs(m0.z+.428),.751,.844);
            result*=1.+.711*base-1.311*frame;
            result+=float3(.014,.012,.013)*(1.-frame)*base;
            if(m0.y<2.243&&m0.y>2.139)result+=float3(.043,.033,.021)*base*.59;
        }
        if(m0.z>1.38){
            float anchor_y=wig_at.y+(wig_at.y< -12.?21.6:3.864);
            float streak=exp2(-1.088*sq(anchor_y-1.093)-.41*sq(m0.x));
            result*=float3(.418,.436,.421)+.108*streak;
            result+=al*float3(.062,.061,.051)*streak;
        }
        if(m0.y>1.74&&m0.z<1.311)result*=1.-.509*smoothstep(1.766,2.311,m0.y);
        if(abs(m0.x)>.61 && m0.y<1.23 && m0.z<.41&&m0.x>0.){
            float plinth=upper(abs(m0.x-1.025),.163,.239)*upper(m0.z,-1.6,-1.526)*smoothstep(-2.105,-2.05,m0.z);
            float3 antique=float3(.046,.057,.037);
            result+=antique*plinth*(.052+.133*g+.091*up);
            result*=1.-.28*plinth;
            if(wig_fabric==22)result=result*1.53+float3(.081,.067,.052);
        }
        if(m0.z<1.363&&m0.y<.032&&up>.812){
            float wiGL_line=upper(abs(m0.z+.542),1.612,1.885);
            float polished=upper(abs(abs(m0.x)-1.306),.07,.22);
            result+=float3(.037,.027,.022)*wiGL_line*smoothstep(.46,1.432,abs(m0.x));
            result+=float3(.018,.014,.01)*wiGL_line*polished;
            float lacquer=smoothstep(.98,1.333,abs(m0.x))*upper(abs(m0.x),1.583,1.703);
            result+=float3(.084,.063,.044)*lacquer*exp2(-1.482*sq(m0.z+.63))*(.783+.456*g);
            result+=float3(.013,.012,.014)*(.72+.24*g)*wiGL_line;
            result*=float3(.583,.508,.445)+.141*lacquer;
        }
        if(abs(m0.x)>1.609&&m0.z> -2.331&&m0.z<1.187&&m0.y>0.&&m0.y<2.2){
            float lamp=exp2(-2.704*sq(m0.y-1.59));
            result+=float3(.12,.092,.053)*lamp*sat(abs(n.z))*(.41+.664*g);
        }
        if(m0.z< -2.276&&m0.y>1.32&&m0.x>.13){
            result*=.58+.23*smoothstep(-2.39,-2.271,m0.z);
        }
    }
    if(wig_fabric==18)result=al*(((int)_WI_area)==1?.855:2.126);
    if(wig_fabric==20)result=al*(((int)_WI_area)==0?.473:1.057);
    if(wig_fabric==20 && ((int)_WI_area)==1){
        float scan=.963+.037*cos(305.88*wig_local.y+TIME*.256);
        float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        float2 face=p.z< -40.615?float2((p.z+41.262)/.174,(p.y-1.275)/.106):float2((p.z+40.192)/.152,(p.y-1.258)/.129);
        float cathode=exp2(-.992*power2(face));
        result=al*float3(.74,.79,.841)*(.125+.469*cathode)*scan+float3(.003,.008,.009)*upper(abs(face.y+.38),.055,.482);
        result*=float3(.883,.865,.823);
        float3 curve=normalize(n+float3(.0,face.y*.142,face.x*.136));
        float edge_glint=rp_square(1.-sat(dot(v,curve)));
        float tube0=rp_linear_lamp(v,curve,float3(48.089,2.904,-38.329)-p,float3(1.,0.,0.),.332,.27);
        result+=float3(.03,.117,.149)*(.143*cathode+.141*edge_glint)+float3(.266,.356,.409)*tube0;
        result+=float3(.024,.046,.052)*exp2(-8.*sq(face.y-.58+.12*face.x))*cathode;
    }
    if(((int)_WI_area)==1){
        float3 wp=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
        float3 plate=sealLeaf?uvp:wp;
        float around=exp2(-.831*sq(wp.x-49.4)-.534*sq(wp.z+41.012));
        if(wig_fabric==22&&wp.y>2.02&&wp.x>49.){
            
            float pearl=exp2(-10.01*sq(wp.z+41.603)-2.3*sq(wp.y-2.354));
            result*=float3(.838,.751,.708)+pearl*float3(.197,.27,.311);
            result+=float3(.09,.071,.057)*pearl*(.49+.5*al.r);
        }
        if(wig_fabric==13||wig_fabric==22)result*=float3(.765,.859,.98);
        if(up>.707&&wig_fabric==22&&wp.y<.054){
            float2 sheet=float2(wp.x-wp.z*.387,wp.x*.387+wp.z);
            float3 toned=lerp(al,((float3)(dot(al,float3(.302,.607,.091)))),.614)*float3(.169,.142,.131)*(.582+.561*k)*(.721+.279*ao);
            float crease=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,sheet*float2(.37,1.436)).g;
            float grain0=_WI_wash.Sample(WI_trilinear_repeat_sampler,sheet*4.722).r;
            result=toned*(.516+.647*crease+.487*grain0);
        }
        if(wig_fabric==6||wig_fabric==2||wig_fabric==25||wig_fabric==23||wig_fabric==0){
            float stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.x-plate.z,plate.y+plate.z*.169)*.376).g;
            result*=float3(.922,.946,.968);
            float fall=smoothstep(-42.971,-41.416,wp.z);
            float east=smoothstep(47.981,49.,wp.x);
            result*=1.-.227*east*(1.-fall);
            result+=float3(.021,.017,.012)*east*exp2(-1.236*sq(wp.z+40.77)-1.26*sq(wp.y-2.67))*ao;
            result+=float3(.021,.018,.014)*exp2(-1.327*sq(wp.z+37.788)-.876*sq(wp.x-48.01)-1.563*sq(wp.y-2.72));
            result*=.912+.188*stain;
        }
        if(wig_fabric==3)result*=.472;
        result*=1.-.233*smoothstep(1.91,3.,wp.y)*step(.59,-n.y);
        if(wig_fabric==6||wig_fabric==2||wig_fabric==25){
            float strain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.y,plate.x-plate.z)*.664).g;
            result*=.963+.088*strain;
        }
        if(wp.y<.988 && wig_fabric==0)result+=float3(.01,.008,.006)*around*ao;
        if(wig_fabric==13&&wp.z<-41.95)result+=float3(.052,.043,.032)*ao*(.41+.61*max(up,sat(-n.x)));
        if(wp.y>=.161&&wp.y<3.12 && wp.x>=45.009){
            float abrasive=_WI_wash.Sample(WI_trilinear_repeat_sampler,float2(plate.x-plate.z,plate.y)*float2(3.143,.636)).r;
            float etch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(plate.z+plate.x,plate.y)*float2(2.943,6.714)-.225).g;
            if(wig_fabric==6){
                result*=.672+.619*abrasive+.129*etch;
                float rust=exp2(-3.463*sq(wp.x-49.78)-2.444*sq(wp.z+39.614));
                result*=1.-.439*rust*smoothstep(.39,.496,abrasive);
            }
            if(wig_fabric==2||wig_fabric==25||wig_fabric==0||wig_fabric==3){
                result*=.854+.186*abrasive+.133*etch;
                float patina=smoothstep(.554,.751,etch+abrasive*.214-.103);
                result+=al*float3(.017,.013,.011)*patina*ao;
            }
            float over=exp2(-2.786*sq(wp.x-49.613)-.689*sq(wp.z+40.918)-.724*sq(wp.y-2.789));
            float lamp=exp2(-3.279*sq(wp.x-48.098)-2.416*sq(wp.z+37.974)-1.584*sq(wp.y-2.884));
            float ray=exp2(-.921*sq(wp.z+40.616)-.799*sq(wp.y-2.128)-1.354*sq(wp.x-49.359));
            float mask=wig_fabric==6?1.0:(wig_fabric==22?.086:.31);
            result+=float3(.081,.068,.054)*(.471*over+lamp*.64+.139*ray)*(.54+ao*.46)*mask;
            if(wig_fabric==13&&wp.z< -41.971)result+=float3(.012,.015,.018)*ao;
            if(wig_fabric==20)result*=float3(.917,.796,.839);
        }
        if(wp.y<.04 && wig_fabric==23)result*=.658+.733*exp2(-.212*sq(wp.x-46.127)-.393*sq(wp.z+40.313));
        if(wp.y>3.049)result*=.541;
        if(wp.x>48.81&&wp.z< -39.44&&wp.z> -42.01&&wp.y>.838&&wp.y<1.506){
            float tube_light=exp2(-2.723*sq(wp.x-49.32)-.515*sq(wp.z+41.021));
            if(wig_fabric==2||wig_fabric==25)result*=1.+tube_light*(.562+.631*sat(-n.x)+.149*up);
            if(wig_fabric==20)result+=float3(.014,.014,.012)*tube_light;
        }
        if(wp.z> -38.47&&wp.y>.278&&wp.x>46.788&&wp.x<48.81){
            float press=upper(abs(wp.x-47.846),.64,.79)*upper(abs(wp.y-1.177),.841,1.184);
            
            float cast=smoothstep(-37.97,-37.83,wp.z)*upper(wp.z,-37.701,-37.65);
            if(wig_fabric==2||wig_fabric==25)result*=1.+press*(-.199-.165*cast+.225*n.y-.128*n.x);
        }
        if(wp.y<2.16&&wp.z< -42.069&&wp.x>49.18&&wp.y>.961&&wig_fabric==2)result*=1.17;
        if(wp.y<.799&&wp.x>49.401&&wp.z< -39.41)result*=.84;
        if(wp.z<-41.01 && wp.x>49.2 && wp.y>2.13 && wig_fabric==6)result*=.826;
    }
    float d=length(CAMERA_POSITION_WORLD-wig_at);
    if(rp_body){
        
        float3 probe_p=((int)_WI_area)==0?float3(wig_at.x,wig_at.y-_WI_lift_y-3.86,wig_at.z):wig_at;
        int index0=((int)_WI_area)==0?33:30;
        bool inset=((int)_WI_area)==2&&wig_fabric==4;
        float enamel=rp_clamp(.171+.414*metal+.293*rp_m.coat);
        float3 spill=rp_ibl(rp_m,index0,probe_p,v,ao,((int)_WI_area)==0?.769:(inset?.547:.722),.454+.53*enamel);
        if(index0==30){
            
            
            
            float3 keep=((int)_WI_area)==1?lerp(float3(.973,.971,.975),float3(.904,.913,.927),smoothstep(.41,.969,-n.y)):(inset?float3(1.024,1.025,1.019):float3(.981,.985,.99));
            result*=keep;
            float panel_lobe=((int)_WI_area)==1?lerp(.426,.249,abs(n.y)):(inset?.198:.327);
            spill+=rp_focus(rp_m,30,wig_at,v,ao)*panel_lobe;
            if(((int)_WI_area)==1){
                float3 p=float3(wig_at.x,wig_at.y+21.6,wig_at.z);
                float3 left=float3(49.279,2.832,-40.774)-p;
                float3 lock=float3(48.089,2.904,-38.329)-p;
                float3 strip=float3(46.031,2.916,-38.358)-p;
                float shine=rp_linear_lamp(v,n,left,float3(0.,0.,1.),.561,rp_m.rough);
                float rail0=rp_linear_lamp(v,n,lock,float3(1.,0.,0.),.368,rp_m.rough);
                rail0+=rp_linear_lamp(v,n,strip,float3(1.,0.,0.),.277,rp_m.rough);
                float peak=sat(dot(n,normalize(lock))+.17);
                float3 ivory=float3(.953,.796,.641);
                float3 blue=float3(.793,.837,.891);
                float3 wash0=ivory*(.409+.427*peak)/(1.+.529*dot(lock,lock));
                wash0+=blue*.49/(1.+1.32*dot(strip,strip));
                float polished=(.031+metal*.376+.211*rp_m.coat)*smoothstep(-.994,-.281,n.y);
                float3 tubeLight=ivory*shine+blue*rail0;
                if(sealLeaf){
                    float unshaded=1.-smoothstep(-37.72,-37.18,p.z);
                    float3 tint=al/max(max(al.r,al.g),max(al.b,.01));
                    tubeLight*=lerp(float3(1.,1.,1.),tint,.52*metal)*(.14+.67*unshaded);
                }
                spill+=ao*(tubeLight*polished+al*wash0*(.106+.123*peak));
                
                
                float crt=exp2(-5.491*sq(p.x-48.524)-7.24*sq(p.y-1.044)-1.749*sq(p.z+40.794));
                spill+=ao*(.046+.698*al)*float3(.036,.144,.124)*crt*sat(.46+.67*n.y+.41*n.x);
            }
        }else{
            
            
            float3 car=float3(-wig_at.z-53.36,wig_at.y-_WI_lift_y,wig_at.x-41.94);
            float3 nc=float3(-n.z,n.y,n.x);
            float3 vc=float3(-v.z,v.y,v.x);
            float3 origin=float3(sign(car.x)*1.612,1.716,lerp(-1.821,.715,smoothstep(-.966,-.14,car.z)));
            float tube=rp_linear_lamp(vc,nc,origin-car,float3(.0,1.,.0),.246,rp_m.rough);
            float warm=exp2(-1.51*sq(abs(car.x)-1.573)-1.384*sq(car.y-1.687));
            float top=exp2(-.531*sq(car.x)-.45*sq(car.z+.616)-1.13*sq(car.y-.284));
            result*=float3(.963,.982,.996);
            spill+=ao*(float3(1.,.729,.487)*(.139*al*warm+(.107+.421*metal)*tube)+top*al*float3(.063,.088,.128)*sat(n.y));
        }
        float3 overhead=((int)_WI_area)==0?float3(.122,.084,.041):float3(.124,.096,.071);
        float upper_plane=smoothstep(-.479,.873,n.y);
        float highlight=rp_square(1.-sat(dot(n,v)))*(.131+.673*metal);
        float panel=((int)_WI_area)==2?exp2(-.059*sq(wig_at.x-44.774)-.063*sq(wig_at.z+41.319)):1.;
        float3 cool=float3(.043,.068,.089)*sat(.31+.693*n.z);
        result*=lerp(1.,rp_m.cavity,inset?.14:.313);
        
        
        float reflected=((int)_WI_area)==1?.224:(inset?.116:.261);
        reflected*=1.-duct;
        spill*=1.-.973*duct;
        result+=spill+al*ao*(overhead*(.17+.66*upper_plane)*panel+cool*.54)*reflected;
        result+=float3(.009,.009,.01)*highlight*ao*panel*(1.-.93*duct);
    }
    ALBEDO=lerp(result,veil,1.-exp2(-.00197*d*sqrt(d)));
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
