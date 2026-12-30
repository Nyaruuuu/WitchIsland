// Built from House/Depths/moss.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "Hidden/WitchIsland/Solid_Depths_moss_s127"
{
    Properties
    {
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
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

float beam(float3 d,float3 n,float3 view,float f,float gloss){
    float v=lobe(n,d);
    return (.049+.671*v+.4*smoothstep(.026,.31,v)+.91*gloss*glint(n,view,d,38.))/(1.+f*power3(d));
}
float lantern(float3 p,float3 n,float3 v,float g,float x,float h,float dz){
    float3 r=float3(x,h,6.103+dz*sign(p.z-6.103))-p;
    return beam(r,n,v,1.76,g)*1.732+.026/(.021+power3(r));
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=wig_at+float3(0.,21.6,0.);
    float3 al=textile(COLOR.rgb,UV,p,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,p,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,wig_fabric==4?.728:1.);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    float ao=soot(p,n,float3(27.52,-1.97,-1.22),float3(45.08,6.958,12.544),.098);
    float3 a=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*.258+p.y*.047).rgb;
    float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*.454+p.y*.149).rgb;
    float near=upper(p.y+.238*a.g,-.797,.031);
    float water=upper(p.y,-1.379,-1.083);
    float wet=near*(.39+.61*smoothstep(.336,.6,.519*b.g+.383*a.r+.098*g));
    float canopy=1.-smoothstep(1.5,4.32,p.y);
    float3 blue=float3(.248,.368,.438);
    float3 amber=float3(.946,.647,.337);
    float r=abs(p.z-6.103);
    float3 glow=float3(.083,.104,.107)*(.668+.39*n.y);
    glow+=blue*(.172+.239*lobe(n,float3(-.643,.814,.049)))*(.52+.48*canopy);
    float cold=sin(1.276*p.x+p.z*.932+.409*sin(2.*p.z+TIME));
    glow+=float3(.072,.163,.104)*exp2(-.69*power2(float2(.361*r,p.y+1.391)))*(.81-.56*n.y)*(.611+.132*cold);
    float t=0.;
    if(p.x<50.){
        t+=lantern(p,n,v,gloss,34.386,1.763,4.521);
        t+=lantern(p,n,v,gloss,38.594,1.763,4.521)*.468;
        t+=lantern(p,n,v,gloss,28.239,.282,2.443);
    }
    if(p.x>43.){
        t+=lantern(p,n,v,gloss,48.589,1.138,2.793);
        t+=lantern(p,n,v,gloss,55.217,1.138,2.793);
        t+=lantern(p,n,v,gloss,71.635,1.435,2.443)*.281;
    }
    glow+=amber*t*.857;
    float arch=exp2(-.221*sq(p.x-52.213))+.582*exp2(-.151*sq(p.x-59.521));
    glow+=float3(.352,.351,.313)*arch*(.314+.817*max(0.,-n.x))*smoothstep(1.251,3.151,p.y);
    if(p.z<4.61&&p.x>40.){
        float tread=exp2(-.209*sq(p.x-45.995)-.62*sq(p.z-3.226))*upper(p.y,.813,1.421);
        glow+=float3(.279,.23,.189)*tread*(.567+.39*n.y+.163*sat(n.z));
    }
    float fair=smoothstep(46.233,47.231,p.x)*upper(p.x,61.251,67.014);
    float panel=smoothstep(2.696,2.894,r)*upper(r,3.161,3.517)*fair;
    float spots=exp2(-.135*sq(p.x-49.55))+.556*exp2(-.114*sq(p.x-55.806));
    glow+=float3(.209,.23,.201)*panel*(.53+.367*spots)*(.39+.675*smoothstep(-1.497,1.145,p.y))*max(.39,abs(n.z));
    glow+=float3(.195,.184,.147)*upper(abs(r-2.96),.09,.48)*upper(abs(p.x-47.046),.04,.43)*(.48+.51*abs(n.x));
    glow+=float3(.096,.102,.077)*fair*upper(p.y,1.127,3.375)*(.67+.36*n.y);
    if(p.z<3.6){
        glow+=float3(.914,.675,.392)*beam(float3(41.94,2.737,-.496)-p,n,v,.56,gloss)*1.492;
        glow+=float3(.381,.621,.671)*beam(float3(41.94,2.677,1.33)-p,n,v,.766,gloss)*1.28;
    }
    float high=smoothstep(3.267,3.938,r);
    float bay=smoothstep(39.005,42.138,p.x)*upper(p.x,46.735,47.133);
    glow*=1.-.538*bay*high*upper(p.y,1.721,3.428);
    glow*=1.-.487*smoothstep(2.648,4.94,p.y)*(.596+.404*bay);
    glow*=1.-.531*smoothstep(66.89,71.158,p.x)*upper(r,1.942,2.573);
    if(wig_fabric==5||wig_fabric==29||wig_fabric==4||wig_fabric==6){
        al=lerp(al,al*float3(.42,.87,.47),(.071+.62*near)*smoothstep(.448,.584,.6*g+.4*a.r));
        al*=.952+.496*(g-.47);
        float damp=smoothstep(.2,.69,.44*a.g+.56*g);
        float height=smoothstep(-.854,-.148,p.y+1.26*g)*upper(p.y+g*.972,2.321,3.089);
        al=lerp(al,al*float3(.726,.896,.866),panel*height*damp);
        al=lerp(al,al*float3(.529,.922,.472),smoothstep(2.326,2.796,p.y+.543*g)*smoothstep(.49,.638,.62*g+.38*a.g)*.923);
        if(p.x<47.38&&p.x>39.11&&p.y<.582&&r>2.801&&abs(n.z)>.646){
            float2 wetuv=p.xy*float2(1.891,.507);
            float run=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wetuv*float2(1.392,1.)).g;
            float washout=_WI_wash.Sample(WI_trilinear_repeat_sampler,wetuv).g;
            al*=lerp(.621,1.131,smoothstep(.24,.636,run*.613+.387*washout));
        }
        if(p.y<-.821&&n.y>.218){
            float pond=smoothstep(.398,.666,g*.447+.553*b.g);
            al*=lerp(((float3)(1.)),float3(1.29,1.218,.819),.281+damp*.531);
            al*=lerp(((float3)(1.)),float3(.598,.921,.413),.86*pond);
        }
    }
    if(wig_fabric==29||wig_fabric==23){
        gloss+=wet*.417;
        al*=1.-.41*wet;
    }
    if(p.y<.12&&p.x>28.&&p.z>2.78){
        float curb=upper(abs(r-3.096),.138,.626);
        float gap=upper(abs(p.x-31.118),.598,.807)+upper(abs(p.x-(p.z<6.1?43.956:45.579)),1.429,1.918);
        ao*=1.-.624*curb*near*smoothstep(.12,.667,n.y);
        ao*=1.-.491*gap*upper(r,1.54,1.987)*near*upper(p.y,-1.139,-1.116);
    }
    if(wig_fabric==31)al*=.15;
    float3 spec=gleam(n,v,al,metal,gloss,g,glow);
    spec+=wet*float3(.056,.112,.086)*pow(1.-sat(dot(n,v)),4.);
    if(wig_fabric==29&&r>2.866&&p.x>46.986&&abs(n.y)<.978){
        float v=smoothstep(.137,.868,abs(n.z));
        al=lerp(al,float3(.169,.158,.119)*(.429+.839*g+.28*a.g),.37*(.578+.422*v));
        ao=lerp(ao,max(.61,ao),.658);
    }
    float3 result=(al*glow+spec)*ao*shadow(wig_at);
    result=lerp(result,float3(.009,.017,.013)*(.353+.662*g),water*.672);
    if(wig_fabric==18||wig_fabric==19)result=al*float3(3.11,2.219,3.296)*lerp(1.,.37,smoothstep(56.,71.,p.x));
    if(wig_fabric==21){
        float spangle=smoothstep(.191,.659,sin(2.431*p.x+9.71*p.z+TIME*1.37)*.28+.49);
        result=al*(.149+.432*spangle);
    }
    if(p.x>41.911&&p.z>2.13&&p.z<10.11){
        float side_mix=upper(r,1.908,2.674);
        float3 near_color=lerp(float3(.842,.85,.893),float3(.618,.631,.713),1.-canopy);
        if(p.y<-.542)near_color*=lerp(((float3)(1.)),float3(.861,.739,.673),upper(p.x,46.277,48.514));
        result*=near_color*(1.-.167*side_mix*water);
        if(wig_fabric==31)result*=.217;
        if(p.x>46.33&&p.y>-.863){
            float poolx=exp2(-2.243*min(sq(p.x-48.589),sq(p.x-55.217))-2.179*sq(p.y-1.14)-.713*sq(r-2.873));
            result+=float3(.127,.083,.034)*poolx*ao;
        }
    }
    result+=float3(.017,.018,.016)*smoothstep(.16,.866,g)*upper(abs(r-2.827),.117,.86)*fair*upper(p.y,1.58,2.73)*ao;
    float ringwall=smoothstep(2.589,2.965,r)*upper(r,3.107,3.435)*smoothstep(40.66,42.108,p.x)*upper(p.x,46.671,47.217);
    result*=1.+.428*ringwall;
    if(wig_fabric==5||wig_fabric==29||wig_fabric==6||wig_fabric==4){
        float stone0=smoothstep(.31,.671,.64*a.g+.36*b.g);
        float lean=upper(abs(r-2.99),.14,.31)*fair*upper(p.y,1.991,2.698);
        float2 cut=float2(p.x,p.y);
        float3 calc=_WI_wash.Sample(WI_trilinear_repeat_sampler,cut*float2(.343,.431)).rgb;
        float split=smoothstep(.362,.628,.522*calc.g+.253*g+.225*calc.r);
        if(wig_fabric==29&&lean>.001&&p.y>-.913){
            float irregular=smoothstep(.29,.714,.362*g+.369*calc.r+.269*b.b);
            float mortar=1.-sat(abs(n.z)*.998);
            result=lerp(result,result*(.412+.578*irregular+.327*split)+float3(.068,.062,.043)*irregular*ao*abs(n.z),lean);
            result*=1.-.26*lean*mortar;
            result*=lerp(((float3)(1.)),float3(1.091,1.007,.892),lean);
        }
        if(wig_fabric==5&&lean>.001)result*=1.-.447*lean;
        float beam0=exp2(-.371*sq(p.x-43.44)-.262*sq(p.y-1.226));
        float dim=lerp(.27,.081,stone0)*smoothstep(3.121,3.789,r);
        result*=1.-.49*beam0*dim-.39*dim;
        float sidelobe=upper(p.y,1.36,2.916)*smoothstep(3.51,4.645,r);
        result*=1.-.46*sidelobe*upper(p.x,45.9,48.19);
        result*=lerp(((float3)(1.)),float3(1.147,1.016,.952)*(.676+.726*split),ringwall);
        result*=1.-.639*smoothstep(67.46,71.1,p.x)*upper(r,1.972,2.372);
        result*=1.-.47*ringwall*upper(p.y,.152,.29)*upper(1.-n.y,.29,.7);
    }
    if(wig_fabric==2){
        float edge0=upper(r,2.389,3.189)*smoothstep(67.,70.95,p.x);
        result*=.742-.653*edge0;
    }
    if(p.x>47.&&p.x<66.9&&p.y>-.233&&wig_fabric==29)result=lerp(result,result.brg,.241);
    if(wig_fabric==14&&p.y< -1.316)result=al*float3(.221,.254,.193)*(.526+.667*g);
    if(wig_fabric==5&&p.y<-.971)result+=float3(.041,.04,.029)*sq(max(0.,n.y))*sat(.5+.62*g);
    if(p.z<4.209&&p.x>41.861&&p.x<46.958&&p.y<.191)result*=lerp(1.114,1.438,max(n.y,0.));
    if(wig_fabric==5&&p.y<-.447){
        float edge=pow(1.-sat(dot(n,v)),2.);
        float sheen=glint(n,v,float3(1.,.619,-.549),14.);
        float ridge=smoothstep(.361,.75,n.y);
        result+=float3(.095,.092,.066)*(.75*edge+.616*sheen)*(.586+.414*g)*ridge;
        result*=float3(.869,.844,.843)*(.63+.836*b.g);
    }
    if(wig_fabric==29 && p.y<-.761){
        float dampstone=smoothstep(.327,.69,g*.429+.571*a.r);
        result+=float3(.028,.021,.011)*sat(n.y)*(.427+.581*dampstone)*upper(r,2.693,3.025);
    }
    if(wig_fabric==14&&p.y>1.76)result+=float3(.008,.019,.006)*(.396+.6*g);
    if(p.x>46.812&&p.x<56.63&&r>1.693&&p.y>-.264){
        float plume=exp2(-3.86*sq(p.y-1.146)-2.752*sq(r-2.976)-3.613*min(sq(p.x-48.589),sq(p.x-55.217)));
        result+=float3(.115,.061,.017)*plume;
    }
    if(p.x>66.125&&p.y<3.263){
        result+=float3(.021,.017,.014)*(.269+.626*sat(dot(n,float3(-.68,.613,.24))))*ao;
    }
    if(p.y<-.738&&p.x>35.66&&p.x<66.36){
        float dust=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.816).g;
        float mend=smoothstep(.368,.539,.66*dust+.34*g);
        if(wig_fabric==5||wig_fabric==29){
            result*=float3(.868,.943,.979)*(.39+.607*mend+.137*b.r);
            result+=float3(.071,.067,.053)*smoothstep(.68,.842,dust+.154*(g-.439))*sat(n.y)*sat(1.-r*.16);
        }
        if(wig_fabric==0)result*=float3(.844,.879,1.042)*(.759+.332*g);
    }
    if(rp_body&&wig_fabric!=31){
        float coated=rp_clamp(.729*wet+.311*water);
        if(wig_fabric==4||wig_fabric==5||wig_fabric==29){
            rp_m.coat+=.514*coated;
            rp_m.rough=lerp(rp_m.rough,.267,coated);
        }
        float sat0=rp_square(1.-sat(dot(n,v)));
        float glisten=smoothstep(.219,.764,g+.416*rp_m.fleck);
        float mirror0=pow(sat(dot(reflect(-v,n),normalize(float3(.07,1.,.191)))),14.);
        float3 diffuse0=rp_ibl(rp_m,32,wig_at,v,ao,.714,.769);
        float3 soft0=float3(.048,.133,.159)*(.391+.741*sat(n.y+.356));
        float border=exp2(-.191*sq(r-1.937)-.297*sq(p.y-.312));
        result=result*float3(.863,.894,.911)+diffuse0+ao*al*soft0*(.081+.107*border);
        result+=rp_focus(rp_m,32,wig_at,v,ao)*(.248+.069*border);
        result+=float3(.017,.036,.033)*ao*coated*glisten*(.18+sat0+.38*mirror0);
        result+=amber*t*al*.092*ao;
        float along=exp2(-.392*sq(p.x-48.589))+.872*exp2(-.411*sq(p.x-55.217));
        float fall=exp2(-.243*sq(p.y-1.11)-.65*sq(r-2.871));
        float facing=rp_clamp(.54-.43*n.z*sign(p.z-6.103)-.244*n.y);
        float slick=rp_clamp(.43*coated+.618*glisten);
        float track=upper(abs(r-2.52),.23,1.026)*upper(p.y,.037,.293);
        
        result+=amber*along*fall*(al*(.089+facing*.179)+(.002+.031*sat0)*slick)*ao;
        result+=float3(.027,.021,.009)*track*along*(.143+.617*slick+.189*sat0)*ao;
        result+=float3(.006,.027,.031)*arch*ao*border*sat(.38-n.y)*(.251+.763*glisten);
        result+=float3(.003,.008,.006)*border*ao*(.136+.457*sat0);
    }
    float range=length(CAMERA_POSITION_WORLD-wig_at);
    ALBEDO=lerp(result,float3(.019,.026,.027),1.-exp2(-.000584*range*sqrt(range)));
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

float beam(float3 d,float3 n,float3 view,float f,float gloss){
    float v=lobe(n,d);
    return (.049+.671*v+.4*smoothstep(.026,.31,v)+.91*gloss*glint(n,view,d,38.))/(1.+f*power3(d));
}
float lantern(float3 p,float3 n,float3 v,float g,float x,float h,float dz){
    float3 r=float3(x,h,6.103+dz*sign(p.z-6.103))-p;
    return beam(r,n,v,1.76,g)*1.732+.026/(.021+power3(r));
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=wig_at+float3(0.,21.6,0.);
    float3 al=textile(COLOR.rgb,UV,p,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,p,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,wig_fabric==4?.728:1.);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    float ao=soot(p,n,float3(27.52,-1.97,-1.22),float3(45.08,6.958,12.544),.098);
    float3 a=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*.258+p.y*.047).rgb;
    float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*.454+p.y*.149).rgb;
    float near=upper(p.y+.238*a.g,-.797,.031);
    float water=upper(p.y,-1.379,-1.083);
    float wet=near*(.39+.61*smoothstep(.336,.6,.519*b.g+.383*a.r+.098*g));
    float canopy=1.-smoothstep(1.5,4.32,p.y);
    float3 blue=float3(.248,.368,.438);
    float3 amber=float3(.946,.647,.337);
    float r=abs(p.z-6.103);
    float3 glow=float3(.083,.104,.107)*(.668+.39*n.y);
    glow+=blue*(.172+.239*lobe(n,float3(-.643,.814,.049)))*(.52+.48*canopy);
    float cold=sin(1.276*p.x+p.z*.932+.409*sin(2.*p.z+TIME));
    glow+=float3(.072,.163,.104)*exp2(-.69*power2(float2(.361*r,p.y+1.391)))*(.81-.56*n.y)*(.611+.132*cold);
    float t=0.;
    if(p.x<50.){
        t+=lantern(p,n,v,gloss,34.386,1.763,4.521);
        t+=lantern(p,n,v,gloss,38.594,1.763,4.521)*.468;
        t+=lantern(p,n,v,gloss,28.239,.282,2.443);
    }
    if(p.x>43.){
        t+=lantern(p,n,v,gloss,48.589,1.138,2.793);
        t+=lantern(p,n,v,gloss,55.217,1.138,2.793);
        t+=lantern(p,n,v,gloss,71.635,1.435,2.443)*.281;
    }
    glow+=amber*t*.857;
    float arch=exp2(-.221*sq(p.x-52.213))+.582*exp2(-.151*sq(p.x-59.521));
    glow+=float3(.352,.351,.313)*arch*(.314+.817*max(0.,-n.x))*smoothstep(1.251,3.151,p.y);
    if(p.z<4.61&&p.x>40.){
        float tread=exp2(-.209*sq(p.x-45.995)-.62*sq(p.z-3.226))*upper(p.y,.813,1.421);
        glow+=float3(.279,.23,.189)*tread*(.567+.39*n.y+.163*sat(n.z));
    }
    float fair=smoothstep(46.233,47.231,p.x)*upper(p.x,61.251,67.014);
    float panel=smoothstep(2.696,2.894,r)*upper(r,3.161,3.517)*fair;
    float spots=exp2(-.135*sq(p.x-49.55))+.556*exp2(-.114*sq(p.x-55.806));
    glow+=float3(.209,.23,.201)*panel*(.53+.367*spots)*(.39+.675*smoothstep(-1.497,1.145,p.y))*max(.39,abs(n.z));
    glow+=float3(.195,.184,.147)*upper(abs(r-2.96),.09,.48)*upper(abs(p.x-47.046),.04,.43)*(.48+.51*abs(n.x));
    glow+=float3(.096,.102,.077)*fair*upper(p.y,1.127,3.375)*(.67+.36*n.y);
    if(p.z<3.6){
        glow+=float3(.914,.675,.392)*beam(float3(41.94,2.737,-.496)-p,n,v,.56,gloss)*1.492;
        glow+=float3(.381,.621,.671)*beam(float3(41.94,2.677,1.33)-p,n,v,.766,gloss)*1.28;
    }
    float high=smoothstep(3.267,3.938,r);
    float bay=smoothstep(39.005,42.138,p.x)*upper(p.x,46.735,47.133);
    glow*=1.-.538*bay*high*upper(p.y,1.721,3.428);
    glow*=1.-.487*smoothstep(2.648,4.94,p.y)*(.596+.404*bay);
    glow*=1.-.531*smoothstep(66.89,71.158,p.x)*upper(r,1.942,2.573);
    if(wig_fabric==5||wig_fabric==29||wig_fabric==4||wig_fabric==6){
        al=lerp(al,al*float3(.42,.87,.47),(.071+.62*near)*smoothstep(.448,.584,.6*g+.4*a.r));
        al*=.952+.496*(g-.47);
        float damp=smoothstep(.2,.69,.44*a.g+.56*g);
        float height=smoothstep(-.854,-.148,p.y+1.26*g)*upper(p.y+g*.972,2.321,3.089);
        al=lerp(al,al*float3(.726,.896,.866),panel*height*damp);
        al=lerp(al,al*float3(.529,.922,.472),smoothstep(2.326,2.796,p.y+.543*g)*smoothstep(.49,.638,.62*g+.38*a.g)*.923);
        if(p.x<47.38&&p.x>39.11&&p.y<.582&&r>2.801&&abs(n.z)>.646){
            float2 wetuv=p.xy*float2(1.891,.507);
            float run=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wetuv*float2(1.392,1.)).g;
            float washout=_WI_wash.Sample(WI_trilinear_repeat_sampler,wetuv).g;
            al*=lerp(.621,1.131,smoothstep(.24,.636,run*.613+.387*washout));
        }
        if(p.y<-.821&&n.y>.218){
            float pond=smoothstep(.398,.666,g*.447+.553*b.g);
            al*=lerp(((float3)(1.)),float3(1.29,1.218,.819),.281+damp*.531);
            al*=lerp(((float3)(1.)),float3(.598,.921,.413),.86*pond);
        }
    }
    if(wig_fabric==29||wig_fabric==23){
        gloss+=wet*.417;
        al*=1.-.41*wet;
    }
    if(p.y<.12&&p.x>28.&&p.z>2.78){
        float curb=upper(abs(r-3.096),.138,.626);
        float gap=upper(abs(p.x-31.118),.598,.807)+upper(abs(p.x-(p.z<6.1?43.956:45.579)),1.429,1.918);
        ao*=1.-.624*curb*near*smoothstep(.12,.667,n.y);
        ao*=1.-.491*gap*upper(r,1.54,1.987)*near*upper(p.y,-1.139,-1.116);
    }
    if(wig_fabric==31)al*=.15;
    float3 spec=gleam(n,v,al,metal,gloss,g,glow);
    spec+=wet*float3(.056,.112,.086)*pow(1.-sat(dot(n,v)),4.);
    if(wig_fabric==29&&r>2.866&&p.x>46.986&&abs(n.y)<.978){
        float v=smoothstep(.137,.868,abs(n.z));
        al=lerp(al,float3(.169,.158,.119)*(.429+.839*g+.28*a.g),.37*(.578+.422*v));
        ao=lerp(ao,max(.61,ao),.658);
    }
    float3 result=(al*glow+spec)*ao*shadow(wig_at);
    result=lerp(result,float3(.009,.017,.013)*(.353+.662*g),water*.672);
    if(wig_fabric==18||wig_fabric==19)result=al*float3(3.11,2.219,3.296)*lerp(1.,.37,smoothstep(56.,71.,p.x));
    if(wig_fabric==21){
        float spangle=smoothstep(.191,.659,sin(2.431*p.x+9.71*p.z+TIME*1.37)*.28+.49);
        result=al*(.149+.432*spangle);
    }
    if(p.x>41.911&&p.z>2.13&&p.z<10.11){
        float side_mix=upper(r,1.908,2.674);
        float3 near_color=lerp(float3(.842,.85,.893),float3(.618,.631,.713),1.-canopy);
        if(p.y<-.542)near_color*=lerp(((float3)(1.)),float3(.861,.739,.673),upper(p.x,46.277,48.514));
        result*=near_color*(1.-.167*side_mix*water);
        if(wig_fabric==31)result*=.217;
        if(p.x>46.33&&p.y>-.863){
            float poolx=exp2(-2.243*min(sq(p.x-48.589),sq(p.x-55.217))-2.179*sq(p.y-1.14)-.713*sq(r-2.873));
            result+=float3(.127,.083,.034)*poolx*ao;
        }
    }
    result+=float3(.017,.018,.016)*smoothstep(.16,.866,g)*upper(abs(r-2.827),.117,.86)*fair*upper(p.y,1.58,2.73)*ao;
    float ringwall=smoothstep(2.589,2.965,r)*upper(r,3.107,3.435)*smoothstep(40.66,42.108,p.x)*upper(p.x,46.671,47.217);
    result*=1.+.428*ringwall;
    if(wig_fabric==5||wig_fabric==29||wig_fabric==6||wig_fabric==4){
        float stone0=smoothstep(.31,.671,.64*a.g+.36*b.g);
        float lean=upper(abs(r-2.99),.14,.31)*fair*upper(p.y,1.991,2.698);
        float2 cut=float2(p.x,p.y);
        float3 calc=_WI_wash.Sample(WI_trilinear_repeat_sampler,cut*float2(.343,.431)).rgb;
        float split=smoothstep(.362,.628,.522*calc.g+.253*g+.225*calc.r);
        if(wig_fabric==29&&lean>.001&&p.y>-.913){
            float irregular=smoothstep(.29,.714,.362*g+.369*calc.r+.269*b.b);
            float mortar=1.-sat(abs(n.z)*.998);
            result=lerp(result,result*(.412+.578*irregular+.327*split)+float3(.068,.062,.043)*irregular*ao*abs(n.z),lean);
            result*=1.-.26*lean*mortar;
            result*=lerp(((float3)(1.)),float3(1.091,1.007,.892),lean);
        }
        if(wig_fabric==5&&lean>.001)result*=1.-.447*lean;
        float beam0=exp2(-.371*sq(p.x-43.44)-.262*sq(p.y-1.226));
        float dim=lerp(.27,.081,stone0)*smoothstep(3.121,3.789,r);
        result*=1.-.49*beam0*dim-.39*dim;
        float sidelobe=upper(p.y,1.36,2.916)*smoothstep(3.51,4.645,r);
        result*=1.-.46*sidelobe*upper(p.x,45.9,48.19);
        result*=lerp(((float3)(1.)),float3(1.147,1.016,.952)*(.676+.726*split),ringwall);
        result*=1.-.639*smoothstep(67.46,71.1,p.x)*upper(r,1.972,2.372);
        result*=1.-.47*ringwall*upper(p.y,.152,.29)*upper(1.-n.y,.29,.7);
    }
    if(wig_fabric==2){
        float edge0=upper(r,2.389,3.189)*smoothstep(67.,70.95,p.x);
        result*=.742-.653*edge0;
    }
    if(p.x>47.&&p.x<66.9&&p.y>-.233&&wig_fabric==29)result=lerp(result,result.brg,.241);
    if(wig_fabric==14&&p.y< -1.316)result=al*float3(.221,.254,.193)*(.526+.667*g);
    if(wig_fabric==5&&p.y<-.971)result+=float3(.041,.04,.029)*sq(max(0.,n.y))*sat(.5+.62*g);
    if(p.z<4.209&&p.x>41.861&&p.x<46.958&&p.y<.191)result*=lerp(1.114,1.438,max(n.y,0.));
    if(wig_fabric==5&&p.y<-.447){
        float edge=pow(1.-sat(dot(n,v)),2.);
        float sheen=glint(n,v,float3(1.,.619,-.549),14.);
        float ridge=smoothstep(.361,.75,n.y);
        result+=float3(.095,.092,.066)*(.75*edge+.616*sheen)*(.586+.414*g)*ridge;
        result*=float3(.869,.844,.843)*(.63+.836*b.g);
    }
    if(wig_fabric==29 && p.y<-.761){
        float dampstone=smoothstep(.327,.69,g*.429+.571*a.r);
        result+=float3(.028,.021,.011)*sat(n.y)*(.427+.581*dampstone)*upper(r,2.693,3.025);
    }
    if(wig_fabric==14&&p.y>1.76)result+=float3(.008,.019,.006)*(.396+.6*g);
    if(p.x>46.812&&p.x<56.63&&r>1.693&&p.y>-.264){
        float plume=exp2(-3.86*sq(p.y-1.146)-2.752*sq(r-2.976)-3.613*min(sq(p.x-48.589),sq(p.x-55.217)));
        result+=float3(.115,.061,.017)*plume;
    }
    if(p.x>66.125&&p.y<3.263){
        result+=float3(.021,.017,.014)*(.269+.626*sat(dot(n,float3(-.68,.613,.24))))*ao;
    }
    if(p.y<-.738&&p.x>35.66&&p.x<66.36){
        float dust=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.816).g;
        float mend=smoothstep(.368,.539,.66*dust+.34*g);
        if(wig_fabric==5||wig_fabric==29){
            result*=float3(.868,.943,.979)*(.39+.607*mend+.137*b.r);
            result+=float3(.071,.067,.053)*smoothstep(.68,.842,dust+.154*(g-.439))*sat(n.y)*sat(1.-r*.16);
        }
        if(wig_fabric==0)result*=float3(.844,.879,1.042)*(.759+.332*g);
    }
    if(rp_body&&wig_fabric!=31){
        float coated=rp_clamp(.729*wet+.311*water);
        if(wig_fabric==4||wig_fabric==5||wig_fabric==29){
            rp_m.coat+=.514*coated;
            rp_m.rough=lerp(rp_m.rough,.267,coated);
        }
        float sat0=rp_square(1.-sat(dot(n,v)));
        float glisten=smoothstep(.219,.764,g+.416*rp_m.fleck);
        float mirror0=pow(sat(dot(reflect(-v,n),normalize(float3(.07,1.,.191)))),14.);
        float3 diffuse0=rp_ibl(rp_m,32,wig_at,v,ao,.714,.769);
        float3 soft0=float3(.048,.133,.159)*(.391+.741*sat(n.y+.356));
        float border=exp2(-.191*sq(r-1.937)-.297*sq(p.y-.312));
        result=result*float3(.863,.894,.911)+diffuse0+ao*al*soft0*(.081+.107*border);
        result+=rp_focus(rp_m,32,wig_at,v,ao)*(.248+.069*border);
        result+=float3(.017,.036,.033)*ao*coated*glisten*(.18+sat0+.38*mirror0);
        result+=amber*t*al*.092*ao;
        float along=exp2(-.392*sq(p.x-48.589))+.872*exp2(-.411*sq(p.x-55.217));
        float fall=exp2(-.243*sq(p.y-1.11)-.65*sq(r-2.871));
        float facing=rp_clamp(.54-.43*n.z*sign(p.z-6.103)-.244*n.y);
        float slick=rp_clamp(.43*coated+.618*glisten);
        float track=upper(abs(r-2.52),.23,1.026)*upper(p.y,.037,.293);
        
        result+=amber*along*fall*(al*(.089+facing*.179)+(.002+.031*sat0)*slick)*ao;
        result+=float3(.027,.021,.009)*track*along*(.143+.617*slick+.189*sat0)*ao;
        result+=float3(.006,.027,.031)*arch*ao*border*sat(.38-n.y)*(.251+.763*glisten);
        result+=float3(.003,.008,.006)*border*ao*(.136+.457*sat0);
    }
    float range=length(CAMERA_POSITION_WORLD-wig_at);
    ALBEDO=lerp(result,float3(.019,.026,.027),1.-exp2(-.000584*range*sqrt(range)));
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
