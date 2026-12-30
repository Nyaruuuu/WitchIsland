// Built from House/Depths/pine.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "Hidden/WitchIsland/Solid_Depths_pine_s118"
{
    Properties
    {
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
        [NoScaleOffset] _WI_sundial ("sundial", 2D) = "white" {}
        _WI_area ("area", Float) = 0.0
        _WI_door ("door", Vector) = (0.0,0.0,0.0,0)
        _WI_hatch ("hatch", Float) = 0.0
        _WI_slide ("slide", Float) = 0.0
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
Texture2D _WI_sundial;
float _WI_area;
float3 _WI_door;
float _WI_hatch;
float _WI_slide;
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

float3 candle(float3 p,float3 n,float3 source,float3 v,float gloss,float3 al,float k,float heat){
    float3 d=source-p;
    float h=dot(d,d);
    float key=sat(dot(n,d*rsqrt(h+.0001)));
    float warm=.5+.5*key;
    return float3(1.,.538,.226)*(al*warm*heat+glint(n,v,d,36.)*.163*gloss)*k/(.127+1.519*h);
}
float3 reflection(float3 p,float3 v,float3 n,float g){
    float3 ray=reflect(-v,n);
    float3 q=p+ray*max(.0,(p.z+2.62)/max(.0001,-ray.z));
    float range=1.-smoothstep(-.512,-.098,ray.z);
    float plane=upper(abs(q.x+.31),.484,1.01)*upper(abs(q.y-1.67),.542,1.023)*range;
    float thin=smoothstep(.037,.166,abs(q.x+.31))*smoothstep(.021,.122,abs(abs(q.y-1.67)-.243));
    float sharp=1.+.8*(g-.531);
    return plane*sharp*lerp(float3(.63,.654,.791),float3(.036,.067,.146),WI_GetNight())*(.5+.5*thin);
}
float bed_shadow(float2 p,float2 size,float spread){
    float2 q=max(abs(p)-size,((float2)(0.)));
    return exp2(-dot(q,q)/(spread*spread));
}
float contact(float3 p,float3 n,float shelf){
    float2 f=p.xz;
    float effect=1.;
    if(p.y<.145){
        float2 u=f-float2(-.076,-.908);
        float t=bed_shadow(u-float2(-.097,.131),float2(.575,.266),.157);
        float t2=bed_shadow(u-float2(.126,.184),float2(.566,.251),.157);
        float foot=exp2(-435.*power2(abs(u)-float2(.53,.227)));
        effect*=1.-.915*upper(p.y,.012,.073)*min(1.,.343*t+.42*t2+.753*foot);
        effect*=1.-.857*bed_shadow(f-float2(-.743,-2.078),float2(.912,.429),.317);
        effect*=1.-.837*bed_shadow(f-float2(2.066,-1.483),float2(.653,1.022),.218);
        effect*=1.-.827*bed_shadow(f-float2(-.615,1.073),float2(.554,.263),.224);
        effect*=1.-.695*bed_shadow(f-float2(2.547,.473+shelf*1.656),float2(.195,.481),.217);
        effect*=1.-.727*bed_shadow(f-float2(-2.41,-1.887),float2(.242,.198),.233);
        effect*=.52+.48*smoothstep(.0,.484,min(2.801-abs(f.x),2.623-abs(f.y)));
    }
    if(abs(p.y-.526)<.017){
        effect*=1.-.846*bed_shadow(f-float2(-.05,-.907),float2(.104,.083),.081);
        effect*=1.-.87*bed_shadow(f-float2(-.487,-.762),float2(.073,.061),.071);
    }
    if(abs(p.y-.516)<.018 && f.y>.56){
        effect*=1.-.86*bed_shadow(f-float2(-.336,1.084),float2(.211,.153),.052);
        effect*=1.-.87*bed_shadow(f-float2(-.926,1.144),float2(.093,.086),.077);
    }
    if(f.y< -2.574){
        effect*=1.-.56*bed_shadow(p.xy-float2(-.683,.43),float2(.946,.491),.176);
        effect*=1.-.524*bed_shadow(p.xy-float2(2.11,.441),float2(.582,.516),.141);
    }
    if(f.x>2.746)effect*=1.-.721*bed_shadow(p.zy-float2(.473+shelf*1.656,.982),float2(.498,1.072),.192);
    if(abs(f.x)>2.765||abs(f.y)>2.587)effect*=.35+.65*smoothstep(.0,.48,min(max(.0,2.739-p.y),p.y));
    return effect;
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<.0)n=-n;
    float index=clamp(round((wig_at.x-31.59)/10.35),0.,2.);
    float3 p=wig_at-float3(31.59+10.35*index,.456,-56.);
    float angle=_WI_door[int(index)];
    float shelf=index==1.?_WI_slide:0.;
    float lid=index==1.?_WI_hatch:0.;
    float metal,gloss,g;
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,wig_local,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,1.);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    if(((int)_WI_area)==0 && wig_fabric<=1){
        float upright=1.-smoothstep(.176,.718,abs(wig_nrm.y));
        float near_face=1.-smoothstep(4.1,21.7,length(wig_at-CAMERA_POSITION_WORLD));
        float outer_boards=smoothstep(2.56,2.81,p.z)*upper(p.z,3.16,3.44);
        float3 stain=baseink(COLOR.rgb);
        float relief=lerp(.697,.366,outer_boards*upright)+.167*near_face;
        al=lerp(stain*float3(.98,.953,.96),al,relief);
        n=normalize(lerp(normalize(wig_nrm)*sign(dot(wig_nrm,v)),n,.638+.217*near_face));
        gloss*=lerp(.621,.815,near_face);
        rp_m.colour=al;
        rp_m.normal=n;
    }
    float3 result;
    float evening=WI_GetNight();
    float ao=shadow(wig_at);
    float3 sun=float3(-.463312,.78269,.415618);
    float front=((int)_WI_area)==2?smoothstep(2.634,2.81,p.z+.11*n.z):float(((int)_WI_area)==0);
    if(((int)_WI_area)==3)front=1.;
    float3 warm=float3(1.,.569,.234);
    float3 tint=((float3)(1.));
    if(front>.01){
        float3 a=p+n*.036;
        float2 map=(a.xz+a.y*float2(.59195,-.531)+float2(6.,8.))/14.;
        float depth=_WI_sundial.SampleLevel(WI_linear_clamp_sampler,map,0.).r*7.-1.;
        float pen=upper(depth-a.y,.01,.118);
        
        
        if(abs(p.z-2.795)<.344||abs(p.z-3.773)<.199||p.y<.023){
            float shadeSum=0.;
            for(int ij=0;ij<8;ij++){
                float q=float(ij)*2.399963;
                float2 shift=(.00036+.000258*float(ij))*float2(sin(q),cos(q));
                float sc=_WI_sundial.SampleLevel(WI_linear_clamp_sampler,map+shift,0.).r*7.-1.;
                shadeSum+=upper(sc-a.y,.021,.131);
            }
            pen=.093*pen+.907*shadeSum/8.;
        }
        float plane=upper(p.y,2.333,2.881);
        float contact=upper(abs(p.x),2.951,3.718)*upper(abs(p.z),2.81,3.876);
        float hood=.873-.431*plane*contact;
        float diff=sat(dot(n,sun));
        float key=.73*diff+.27*smoothstep(.07,.49,diff);
        float hem=exp2(-1.82*hot(p,float3(2.424,1.934,3.31)));
        float lamp=exp2(-1.24*hot(p,float3(-3.421,1.998,5.341)));
        tint=lerp(float3(.334,.402,.569),float3(.075,.107,.213),evening)*hood*(.929+.224*n.y);
        tint+=lerp(float3(1.562,1.36,1.13),float3(.16,.218,.341),evening)*key*pen;
        tint+=warm*(hem*.817+lamp*.736)*(.24+evening*1.93);
        float highlight=glint(n,v,sun,23.)*gloss*pen;
        if(((int)_WI_area)==0){
            tint*=.787+.214*smoothstep(.0,.477,p.y);
            if(wig_fabric==0||wig_fabric==1){
                al=lerp(al,((float3)(dot(al,float3(.27,.56,.17)))),.419)*float3(1.081,1.05,1.039);
                if(p.y>.98&&p.z>2.77&&p.z<3.1){
                    float lines=smoothstep(.638,.896,_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.y*.138,p.x*2.67)).r);
                    al*=.953+.14*smoothstep(.242,.747,g)-.276*lines;
                }
                if(p.y<.916&&p.z>3.582&&p.z<3.89)tint*=.519+.738*smoothstep(-.29,.419,n.y);
                if(p.y<.122&&p.z>3.601)tint*=.676+.391*smoothstep(-.63,-.12,p.y);
                float rake=smoothstep(2.87,3.27,p.y);
                float dip=upper(p.y,.15,.41);
                tint+=float3(.107,.095,.087)*(1.-dip)*(.863+.285*rake)*(1.-evening);
            }
        }
        
        
        float head=upper(abs(p.x),2.803,2.998)*smoothstep(2.719,2.792,p.z)*upper(p.z,2.998,3.154);
        if(((int)_WI_area)==0){
            float silver=upper(abs(n.y),.16,.72)*head;
            float shoulder=upper(abs(p.y-2.513),.229,.433);
            float warm_board=upper(abs(p.x-.093),2.293,2.86);
            float broad=upper(abs(p.y-1.606),.565,1.341);
            tint*=1.-.727*shoulder*silver;
            tint+=float3(.733,.672,.603)*(.202*broad+.141)*silver*warm_board*(1.-evening);
            if(wig_fabric==0||wig_fabric==1){
                float lining=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.yx*float2(.306,2.92)).r;
                float score=smoothstep(.526,.699,lining);
                float stroke=smoothstep(.457,.739,g+lining*.282);
                float wash0=upper(abs(p.y-1.369),.84,1.324)*upper(p.z,2.832,2.847);
                float upper_shadow=smoothstep(2.041,2.109,p.y)*upper(p.y,2.638,2.777);
                al*=lerp(1.,.928+.186*stroke-.264*score,silver);
                
                
                if(wig_fabric==0&&p.y>.13&&abs(n.y)<.74){
                    bool is_front=abs(p.z-2.805)<.014&&p.y<2.685;
                    bool is_gable=abs(p.z-2.885)<.017&&p.y>2.93;
                    bool is_side=abs(abs(p.x)-2.985)<.01&&p.y<2.681;
                    if(is_front||is_side||is_gable){
                        float span= is_side?(p.z+2.72)*(29./5.44):(is_gable?(p.x+.1)*5.:(p.x<.88?(p.x+2.98)*(21./3.86):(p.x>1.88?(p.x-1.88)*(6./1.1):(p.x-.88)*6.)));
                        float wide=min(.205,.61*fwidth(span));
                        float fall=frac(span);
                        float joint1=upper(min(fall,1.-fall),.011,.047+wide);
                        float ridge=upper(abs(fall-.101),.019,.044+wide);
                        float stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.y*.098,span*.343)).r;
                        float wash1=smoothstep(.418,.644,stain);
                        float cycle=sin(floor(span)*13.742);
                        float dark=smoothstep(.727,.846,stain);
                        
                        
                        float inkline=.048/(.048+.63*wide);
                        float lap=(.138+.366*inkline)*joint1-.221*inkline*ridge;
                        al*=max(.193,(1.+.073*cycle)*(.948-.221*wash1-.137*dark)-lap);
                        tint*=is_side?.651:1.;
                        if(is_gable){
                            tint+=float3(.229,.213,.202)*(1.-.87*evening)*upper(abs(p.x),2.11,2.9);
                        }else if(is_front){
                            tint+=float3(.417,.381,.339)*(1.-.94*evening)*upper(p.y,1.995,2.56)*(.865+.14*cycle);
                            tint*=1.-.366*smoothstep(1.936,2.138,p.y);
                        }
                    }
                    if(p.z>2.932&&p.z<3.061&&p.y>2.97)tint*=.73;
                    if(p.z>2.906&&p.z<3.032&&p.y>2.702&&p.y<2.945)tint*=1.61;
                }
                al+=float3(.046,.042,.038)*upper(lining,.251,.348)*silver*wash0;
                tint*=1.-.279*upper_shadow*silver;
                float edge=upper(p.x,-3.021,-2.978)*upper(p.y,2.628,2.745)*smoothstep(-.773,-.041,p.y);
                tint*=1.-.527*edge;
                tint*=1.-.401*smoothstep(-.02,.621,-p.y)*upper(p.z,4.013,4.207);
                if(wig_fabric==1&&p.z>3.476&&p.z<3.936){
                    float curl=frac((p.y-.005)/.214);
                    float tally=smoothstep(.468,.745,n.y+.078*(g-.31));
                    tint*=.722+.698*tally-.251*upper(curl,.146,.32);
                    al*=.79+.391*smoothstep(.25,.748,g);
                    tint+=float3(.314,.279,.247)*upper(abs(curl-.681),.052,.145)*(1.-.86*evening);
                }
            }
            if(wig_fabric==10&&p.y>1.853){
                tint+=float3(.579,.693,.617)*(1.-.934*evening)*sat(n.y)*smoothstep(2.823,4.991,p.y);
                tint*=.423+.674*smoothstep(-.017,.457,n.y);
                tint*=lerp(((float3)(1.)),float3(.762,.854,.951),evening);
            }
            tint+=float3(.112,.134,.198)*evening*(.614*silver+.166+.187*sat(n.y));
            tint*=lerp(((float3)(1.)),float3(.986,.957,1.173),evening);
        }
        result=al*tint+gleam(n,v,al,metal,gloss,g,tint)*.756;
        if(rp_body){
            float3 bounce=rp_ibl(rp_m,0,wig_at,v,ao,.338,.521);
            result+=bounce*lerp(.624,.983,sat(n.y+.52));
        }
        result+=float3(.421,.394,.273)*highlight*(1.-evening*.851);
        if(((int)_WI_area)==0&&wig_fabric==0){
            
            
            if(p.z>2.782&&p.z<3.005&&abs(p.x)<3.035){
                float upright=upper(abs(p.x-.86*round(p.x/.86)),.052,.058)*upper(abs(p.x),1.76,1.81);
                float stud=smoothstep(2.917,2.946,p.z)*smoothstep(2.942,2.978,p.y)*upright;
                float jamb=(1.-step(2.54,p.y))*smoothstep(2.877,2.885,p.z);
                float shoulder=smoothstep(2.225,2.273,p.y)*upper(p.y,2.555,2.59);
                result*=1.-.569*stud-.475*jamb;
                result*=1.-.351*shoulder;
                if(p.y<2.537&&p.z<2.822){
                    float end=upper(abs(p.x+.109),2.643,2.762);
                    result*=1.-.449*end*upper(p.y,.239,.94);
                    float cut=frac((p.x+2.98)*(21./3.86));
                    if(p.x<.879)result*=1.-.221*upper(min(cut,1.-cut),.008,.064);
                }
            }
            if(p.y<-.497&&p.z>3.48)result*=.224;
        }
        if(((int)_WI_area)==0&&wig_fabric==10&&n.y>.56){
            float3 rv=reflect(-v,n);
            result+=float3(.214,.265,.297)*(1.-evening)*sat(.891-.853*rv.y)*smoothstep(.42,.898,n.y);
        }
        if(((int)_WI_area)==0&&p.y<-.5&&wig_fabric!=0){
            float return_lamp=upper(abs(p.y+.653),.124,.193);
            result+=float3(.073,.069,.054)*return_lamp*(1.-.943*evening);
        }
        if(((int)_WI_area)==0&&p.z>3.614&&p.y>1.17&&p.y<2.462&&abs(p.x-1.38)<.489)result+=al*float3(.348,.279,.159)*(.72-.39*evening);
        if(wig_fabric==18)result=lerp(al*float3(.371,.477,.708),al*float3(3.91,2.86,1.895),evening);
        if(((int)_WI_area)==3)result=al*(float3(.989,1.036,1.054)*lerp(1.124,.307,evening)+hem*warm*evening*.862);
        result*=ao;
        float dis=distance(CAMERA_POSITION_WORLD,wig_at);
        float fog=1.-exp2(-.001146*dis*sqrt(max(0.,dis*.17)));
        result=lerp(result,lerp(float3(.456,.682,.798),float3(.074,.081,.172),evening),sat(fog));
    }else result=((float3)(0.));
    if(front<.999){
        float occ=soot(p,n,float3(-3.,-.24,-2.82),float3(6.,3.36,5.64),.03);
        float up=sat(n.y);
        float floorish=up*upper(p.y,.038,.083);
        float3 diff=float3(.279,.302,.373)*(.716+.217*n.y);
        float3 sky=float3(-.31,1.744,-2.73)-p;
        float lamp=1.+.019*sin(TIME*3.45)+.018*sin(TIME*6.05);
        float lit=.183+.445*lid+evening*.524;
        float distance_sq=power3(sky);
        float fade=1.-.986*evening;
        float3 skylight=float3(.619,.784,1.)*(.371+.841*lobe(n,sky))*fade*exp2(-distance_sq*.227);
        
        
        float2 q=float2(p.x-.68*(p.z+2.64),p.y+.516*(p.z+2.64));
        float beam=upper(abs(q.x+.29),.514,.886)*upper(abs(q.y-1.714),.573,.855);
        float grille=smoothstep(.018,.127,abs(q.x+.32))*smoothstep(.018,.108,abs(abs(q.y-1.711)-.238));
        float veil=.414+.586*grille;
        float window=exp2(-.433*sq(p.x-.71*(p.z+2.63)+.25)-.29*sq(q.y-1.564));
        float haze=exp2(-.213*abs(p.z+2.61));
        float patch=(.218+.845*lobe(n,float3(-.658,.49,-.931)))*(.22*window+beam*veil*haze);
        diff*=1.-evening*.683;
        diff+=float3(1.,.895,.684)*3.06*patch*fade;
        
        
        
        
        float reach=max(0.,p.z+2.722);
        float2 light_grid=float2(p.x-.32084*reach+.31,p.y+.62909*reach-1.675);
        float soft=.014+.018*reach;
        float aperture=upper(abs(light_grid.x),.523-soft,.527+soft)*upper(abs(light_grid.y),.63-soft,.638+soft);
        float stops=1.-.852*upper(abs(light_grid.x),.023,.041+soft);
        stops*=1.-.76*upper(abs(abs(light_grid.y)-.234),.014,.027+soft);
        float rim=(.047+.669*up+.163*sat(-n.z)-.052*sat(n.z));
        float3 clear=lerp(float3(1.27,1.12,.886),float3(.686,.769,.82),smoothstep(.172,.861,reach));
        diff+=clear*aperture*stops*rim*(1.-evening*.989)*1.567;
        
        float edge=max(abs(p.x)-2.542,abs(p.z)-2.396);
        float logs=smoothstep(.079,.143,edge)*upper(p.y,2.62,2.682)*smoothstep(.107,.123,p.y);
        float seam=abs(frac(p.y/.262)-.5);
        if(wig_fabric==0&&logs>.0){
            diff*=1.-logs*.778*smoothstep(.319,.479,seam);
            diff+=float3(.136,.126,.106)*logs*upper(abs(frac(p.y/.262)-.773),.064,.249)*fade;
        }
        
        float lit_log=sat(-n.x)*smoothstep(2.534,2.72,p.x)*fade;
        float sweep=exp2(-.585*sq(p.z+1.138)-.771*sq(p.y-1.142));
        diff+=lit_log*sweep*float3(1.26,1.027,.847)*(.163+1.387*upper(seam,.137,.494));
        diff+=skylight;
        float edge_shade=exp2(-7.84*sq(p.y-2.74));
        diff*=1.-.602*edge_shade;
        
        float spill=upper(abs(p.x-.27*reach+.473),.587,.872)*upper(abs(p.y+.672*reach-1.715),.508,.711);
        float2 ray_patch=float2(p.x-.685*reach,p.y+.675*reach);
        float dapple=_WI_wash.Sample(WI_trilinear_repeat_sampler,ray_patch*float2(.327,.494)).r;
        float cut=smoothstep(.327,.577,dapple-.055*sin(12.41*ray_patch.y-6.64*ray_patch.x));
        float sofa=smoothstep(-2.628,-2.589,p.z)*upper(p.z,-1.66,-1.493)*upper(abs(p.x+.742),.865,1.084);
        float wet=exp2(-.743*sq(p.x+.016)-.378*sq(p.z+.397))*upper(p.y,.54,.63);
        float streak=upper(abs(p.z+p.x*.743-.144),.561,.786)*upper(abs(p.x+.153),.848,1.15);
        float eyelet=upper(abs(p.x+.646),.048,.08)*upper(abs(p.y+reach*1.12-1.543),.64,.789);
        float3 beam_ink=float3(1.367,1.093,.783)*fade*(.112+1.025*up);
        diff+=beam_ink*(spill*(.132+.883*cut)+sofa*1.688*(.381+.761*cut)*(.782-.672*eyelet)+wet*(.454+1.731*streak+cut*.42));
        if(wig_fabric==7||wig_fabric==8){
            float cotton=exp2(-.782*sq(p.x-2.02)-.729*sq(p.z+1.34));
            diff+=float3(.642,.546,.491)*(.082+.832*up)*cotton*fade;
        }
        float curtain=upper(abs(p.x+.34),.81,1.743)*upper(p.z,-2.331,-1.193);
        float bounce=exp2(-.386*sq(p.z+1.432)-.713*sq(p.y-1.326));
        
        diff+=bounce*float3(.523,.473,.413)*(.476+.771*up+1.143*max(.0,-n.x))*fade;
        diff+=curtain*float3(.577,.582,.614)*(.714+.324*n.z)*fade;
        diff+=float3(.483,.371,.286)*fade*exp2(-.73*sq(p.x-.124)-.942*sq(p.z+.824))*up;
        if(wig_fabric==0||wig_fabric==1||wig_fabric==15){
            
            float hue=dot(al,float3(.326,.537,.137));
            al=lerp(al,((float3)(hue)),wig_fabric==15?.394:.404);
            if(wig_fabric==0){
                al*=.909+.71*smoothstep(.327,.754,g);
                al=lerp(al,baseink(COLOR.rgb)*float3(1.173,1.48,1.936),.211*logs);
                al*=float3(.924,.978,1.093);
            }
        }
        float3 open_light=float3(1.38,1.19,2.652)-p;
        diff+=angle*float3(.94,.771,.504)*exp2(-.347*power3(open_light))*(.341+.719*lobe(n,open_light))*fade;
        diff+=float3(1.,.581,.312)*exp2(-.78*sq(p.x-1.972)-.74*sq(p.z+.747)-.41*sq(p.y-.745))*(.291+up*.196);
        diff+=float3(.069,.084,.129)*up;
        float3 lamp_light=((float3)(0.));
        lamp_light+=candle(p,n,float3(1.174,2.134,.224),v,gloss,al,lamp*lit*1.641,.817);
        lamp_light+=candle(p,n,float3(2.434,1.168,-2.482),v,gloss,al,lamp*(.074+evening*.412),.688);
        lamp_light+=candle(p,n,float3(-.487,.719,-.761),v,gloss,al,lamp*(.055+evening*.434),.828);
        lamp_light+=candle(p,n,float3(-.926,.701,1.033),v,gloss,al,lamp*(.055+evening*.434),.839);
        float3 sconces=((float3)(0.));
        sconces+=candle(p,n,float3(-1.765,1.998,-2.388),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(1.565,2.11,-2.388),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(2.562,2.116,-1.814),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(-2.569,2.056,.934),v,gloss,al,1.,.785);
        
        
        float linen=exp2(-2.716*sq(p.x-2.061)-1.591*sq(p.z+1.247));
        float pool=exp2(-5.6*sq(p.x-2.063)-4.13*sq(p.z+1.384));
        float light_spot=exp2(-6.061*sq(p.x-1.909)-12.06*sq(p.z+2.191)-7.746*sq(p.y-.842));
        float room_wall=upper(p.z,-2.483,-2.091);
        float moon_pane=curtain*exp2(-1.711*sq(p.y-1.517)-1.397*sq(p.x+.33));
        float3 clear_night=float3(.135,.209,.437);
        float3 room_glow=clear_night*(.112+.224*up+.228*curtain+.428*room_wall*window);
        room_glow+=float3(.229,.379,.761)*moon_pane*(.413+.337*up);
        room_glow+=float3(.437,.543,.956)*sofa*(.066+.773*up)*(.167+stops*.198+.284*cut);
        room_glow+=float3(.716,.888,1.514)*linen*(.154+.674*up);
        room_glow+=float3(.425,.575,.958)*sat(-n.x)*sweep*(.18+upper(seam,.24,.47)*.769);
        diff+=evening*room_glow;
        
        float fabric_edge=upper(abs(p.y-.644),.066,.116)+.34*upper(abs(p.y-.819),.09,.118);
        float rest=exp2(-3.893*sq(p.x+.624)-28.41*sq(p.z+1.811)-10.*sq(p.y-.459));
        float finial=exp2(-2.386*sq(p.x+.31)-112.*sq(p.z+2.461)-96.*sq(p.y-.899));
        diff+=lerp(float3(1.056,.876,.77),float3(1.386,.936,.722),evening)*
              ((pool*2.341+linen*.486)*up*fabric_edge+light_spot*(.61+.56*up)+.983*rest*up*(.52+.713*cut)+.724*finial*up);
        diff+=float3(.281,.186,.159)*wet*up*(.46+.74*lid);
        float3 night_lights=float3(.636,.794,.981);
        float3 lamp_return=(lamp_light+sconces*(.043+evening*.55))*lerp(float3(.89,.933,1.037),night_lights,evening);
        lamp_return*=lerp(1.,.56+.394*up,evening);
        float3 inside=al*diff*occ+lamp_return*(.145+.855*occ);
        if(wig_fabric==0&&abs(n.y)<.079)inside*=lerp(.859,.738+.211*smoothstep(.0,.143,WI_Mod(p.y,.262)),logs);
        if(p.y>.054&&wig_fabric==7)inside*=1.049+.173*up;
        if(wig_fabric==9){
            inside*=lerp(.387,.649,up);
            float angle_light=smoothstep(.441,.71,n.y);
            inside*=lerp(.813,1.035,angle_light);
            inside+=float3(.529,.45,.338)*angle_light*sofa*upper(abs(abs(p.x+.743)-.839),.066,.102)*exp2(-8.379*sq(p.z+2.169)-11.753*sq(p.y-.65));
        }
        if(wig_fabric==0){
            float joint=smoothstep(.369,.486,seam);
            inside*=1.-logs*.511*joint;
            inside*=.837+.163*up;
            inside+=logs*float3(.143,.118,.099)*upper(abs(.302-frac(p.y/.262)),.036,.183)*sweep*occ*sat(-n.x)*lerp(1.,.332,evening);
        }
        if(wig_fabric==14)inside+=al*float3(.127,.161,.189)*(.58+.743*up)*(1.-.62*evening);
        if(wig_fabric==22&&p.y<.024){
            float thread=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*3.539).r;
            float knotted=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*4.413).r;
            float oxide=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.593).g;
            float fibre=smoothstep(.289,.68,knotted+.322*(thread-.522));
            inside*=float3(.751,.638,.748)*(.52+oxide*.473+fibre*.545);
            inside+=float3(.277,.148,.132)*smoothstep(.66,.857,knotted)*occ;
            float luma=dot(inside,float3(.299,.572,.129));
            inside=lerp(inside,((float3)(luma)),.186+.091*evening)*(.619+.527*thread);
        }
        if(p.y>2.342)inside*=lerp(.829,.335,evening);
        if(p.y>2.323&&n.y<-.673){
            float ceiling=exp2(-.783*sq(p.x-.617)-1.944*sq(p.z+.394));
            inside+=float3(.369,.216,.096)*ceiling*lerp(.493,1.612,cut)*evening*upper(p.y,2.557,2.713)*occ;
        }
        if(wig_fabric==25&&p.y>1.742&&abs(p.z)<.523){
            inside*=float3(.339,.406,.443);
            inside+=float3(.193,.214,.243)*upper(abs(n.y-.129),.092,.27)*(.943-.517*evening)*smoothstep(.053,.23,abs(n.z));
            inside+=float3(.08,.095,.114)*smoothstep(.35,.69,n.y)*fade;
        }
        inside+=gleam(n,v,al,metal,gloss,g,diff+.416)*occ;
        inside+=reflection(p,v,n,g)*gloss*(.436+.781*metal)*occ;
        if(wig_fabric==15){
            float seam=abs(frac(p.z/.179)-.5);
            float grout=.368*smoothstep(.469,.495,seam);
            inside*=1.-.591*grout;
            float st=glint(n,v,float3(1.,2.34,-.264)-p,32.);
            float reflection_weight=pow(1.-sat(dot(n,v)),2.);
            inside+=float3(.154,.106,.063)*occ*st*(.537+.496*g);
            inside+=float3(.147,.123,.117)*reflection_weight*occ*(.616+g*.277)*floorish;
            float reflected=exp2(-sq((p.x+.83)*1.112)-sq((p.z+.793)*1.314));
            float varnish=.73+.426*g-.331*grout;
            inside+=float3(.174,.154,.119)*fade*occ*reflected*floorish*varnish*reflection_weight;
        }
        if(evening>.001){
            float a=exp2(-28.4*power3(p-float3(-.487,.606,-.761)));
            float b=exp2(-24.7*power3(p-float3(-.926,.571,1.144)));
            float c=exp2(-4.68*sq(p.x-1.464)-8.649*sq(p.z+.522)-7.54*sq(p.y-.118));
            float sheen=exp2(-1.148*sq(p.x-.014)-3.313*sq(p.z-.007))*floorish;
            float glint_wall=exp2(-6.481*sq(p.x+1.783)-14.*sq(p.y-1.985))+exp2(-9.381*sq(p.x-1.634)-8.947*sq(p.y-2.079));
            glint_wall*=upper(p.z,-2.353,-2.241);
            glint_wall+=exp2(-5.417*sq(p.z+1.821)-11.628*sq(p.y-2.146))*smoothstep(2.439,2.532,p.x);
            inside+=float3(1.233,.826,.499)*evening*occ*((a+b)*(.112+2.361*up)+.592*sheen+.478*c+.688*glint_wall);
        }
        if(wig_fabric==15)inside+=floorish*float3(.069,.084,.133)*evening*occ*wet;
        inside*=contact(p,n,shelf)*lerp(.848,.731,evening)*float3(.973,.964,1.057);
        
        inside+=evening*float3(.094,.126,.222)*moon_pane*occ;
        float stain_window=upper(abs(p.x+.31),.514,.637)*upper(abs(p.y-1.664),.58,.736)*upper(abs(p.z+2.606),.069,.132);
        inside+=lerp(float3(.296,.216,.144),float3(.186,.219,.472),evening)*stain_window;
        
        
        float trough=upper(abs(p.z+2.412),.063,.127)*upper(abs(p.y-.892),.014,.078)*upper(abs(p.x+.716),.824,.969);
        float twist=upper(abs(p.z+.81+p.x*.475),.225,.409)*upper(abs(p.y-.527),.016,.037)*upper(abs(p.x+.064),.429,.599);
        float strip=upper(abs(p.y-.451),.023,.062)*upper(abs(p.x-.513*(p.z+2.323)+.715),.217,.398);
        float band=exp2(-2.631*sq(p.x-2.02)-13.317*sq(p.z+1.412))*upper(abs(p.y-.664),.071,.143);
        float book=upper(abs(p.z-.472-shelf*1.656),.412,.47)*smoothstep(2.364,2.409,p.x)*upper(p.y,2.017,2.174)*sat(-n.x);
        inside*=1.-.513*book;
        if(p.z<-.492&&p.z>-2.589&&p.x>1.363&&p.x<2.739&&p.y<1.006){
            float plank0=smoothstep(.326,.385,p.y);
            if(wig_fabric==0){
                
                float frame_ao=upper(p.y,.021,.097);
                float board=upper(abs(p.y-.216),.087,.227);
                float pitch=upper(abs(frac((p.y-.04)/.106)-.013),.009,.087);
                inside=inside*lerp(.821,1.19,sat(-n.x))*(1.-.49*pitch*board);
                inside+=float3(.224,.171,.15)*board*(.291+.582*sat(-n.x))*(.789-.449*evening)*occ;
                inside+=float3(.312,.247,.198)*plank0*upper(p.z,-2.311,-2.251)*(.548+.913*up)*occ;
                inside*=1.-.576*frame_ao;
            }
            if(wig_fabric==7||wig_fabric==8){
                float edge_x=upper(abs(abs(p.x-2.066)-.658),.009,.061);
                float edge_z=upper(abs(p.z+.515),.019,.089);
                float mark=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.683+p.y).r;
                float pull=upper(abs((p.y-.442)*.721-abs(p.x-2.066)+.62+.029*(mark-.484)),.009,.038);
                float gather=upper(abs((p.y-.397)*.717+abs(p.x-2.066)-.652+.043*(mark-.48)),.004,.022);
                float wrinkle=upper(abs((p.y-.413)*.734+p.z+.727+.06*(mark-.44)),.004,.034);
                float pinch=upper(abs(p.x-2.001),.294,.443)*smoothstep(.658,.695,p.y);
                float crease=upper(abs(p.y-.699+.195*(p.x-2.005)+.074*(mark-.486)),.003,.027);
                inside*=1.-.365*edge_z*(.38*pull+gather+.13)-.318*edge_x*(wrinkle+.15)-.308*pinch*crease;
                inside*=float3(1.033,.985,1.01);
                inside+=float3(.438,.297,.253)*up*band*occ;
            }
        }
        if(wig_fabric==9&&sofa>.094){
            
            float turn=upper(abs(p.z+1.692),.027,.049)+upper(abs(p.z+2.279),.016,.047);
            float split=upper(abs(abs(p.x+.743)-.742),.006,.04);
            float nap=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.831).r;
            float pleat=upper(abs(p.x+.27-(p.y-.82)*1.628+.104*(nap-.38)),.016,.061)*smoothstep(.572,.71,p.y);
            float break0=upper(abs(p.z+1.977+(p.y-.361)*.947),.008,.061);
            float pane_edge=upper(abs(p.y-.705-(p.x+.667)*.211),.063,.101)*upper(abs(p.x+.528),.611,.988);
            inside+=float3(.235,.206,.176)*pane_edge*fade*occ*(.42+.624*sat(n.z));
            inside*=1.-.29*turn-.412*split-.217*pleat-.15*break0;
            inside+=float3(.316,.231,.188)*occ*(.61*split*up+.646*break0*up+.066*pleat*fade);
        }
        if(wig_fabric==0&&logs>.02){
            inside*=1.-logs*.544*smoothstep(.405,.489,seam);
            inside+=float3(.052,.047,.036)*sweep*occ*logs*(.61+.504*sat(-n.x))*(.212+.897*fade);
        }
        inside+=occ*float3(1.,.913,.777)*(.93*trough*(.132+up)+.52*twist*up+.631*strip*sofa*up+.791*band*up);
        if(evening>.001){
            float violet=exp2(-3.91*sq(p.x-.982)-.591*sq(p.z+.348)-2.356*sq(p.y-2.378));
            float auburn=exp2(-7.4*power3(p-float3(2.351,1.123,-2.404)));
            float tea=exp2(-5.702*power3(p-float3(-.49,.612,-.762)));
            float coffee=exp2(-6.384*power3(p-float3(-.932,.629,1.158)));
            float plane_light=(.079+.353*up)*occ;
            inside+=evening*float3(1.893,1.332,.569)*plane_light*(.771*tea+coffee+1.206*auburn+.511*violet);
        }
        
        
        inside+=float3(.061,.083,.109)*exp2(-2.34*sq(p.y-1.612)-1.346*sq(p.x+.31)-1.614*sq(p.z+2.605))*fade*occ;
        if(wig_fabric==18&&p.y>2.086&&p.z<1.)inside*=.498;
        if(wig_fabric==22&&p.y<.024)inside*=lerp(((float3)(1.)),float3(1.093,.546,.694),evening);
        if(wig_fabric==17)inside+=float3(1.,.793,.413)*2.38*evening;
        if(wig_fabric==18){
            float flame=max(evening,lid);
            
            inside+=float3(1.,.712,.463)*lerp(3.61,5.884,evening)*lamp*flame;
        }
        if(p.x>1.506&&p.x<2.759&&p.z>-.459&&p.z<1.555&&wig_fabric==15&&p.y>.023)inside*=.183;
        if(p.y<.128&&p.z>-.426&&p.z<1.554&&p.x>1.598&&p.x<2.733)inside*=lerp(1.,.526,lid);
        if(wig_fabric==19){inside+=float3(1.,.664,.293)*evening*5.626*lamp;}
        if(p.x>2.359 && p.x<2.773 && p.z>-.334 && p.z<2.618 && p.y<2.266 && p.y>.021){
            float distance_shelf=abs(p.z-.473-shelf*1.656);
            float inner=smoothstep(2.349,2.658,p.x)*upper(distance_shelf,.387,.437);
            inside*=1.-.753*inner;
            inside*=lerp(float3(.961,.883,.821),float3(.952,.921,.937),evening);
        }
        if(wig_at.y<.451 && p.z<1.554 && p.z>-.456 && p.x>1.592)inside*=.44+.41*lid;
        if(rp_body){
            float3 spot_point=p+float3(41.94,.456,-56.);
            float day0=(1.-evening)*upper(abs(p.y-1.296),.557,2.911);
            float tint0=exp2(-.574*sq(p.x+.082)-.42*sq(p.z+1.078));
            float3 light_wood=lerp(float3(.079,.061,.056),float3(.067,.057,.048),evening);
            float3 indirect=al*(light_wood*(1.-sat(n.y))+.19*day0*float3(.481,.734,.985)*tint0);
            inside*=lerp(float3(.953,.961,.977),float3(.931,.972,.996),evening);
            inside+=rp_ibl(rp_m,29,spot_point,v,occ,.79,.772)+indirect*occ*.41;
            float3 rays=rp_focus(rp_m,29,wig_at,v,occ);
            float lit_pane=fade*aperture*smoothstep(.229,.657,reach);
            
            
            float key_facing=sat(dot(n,float3(-.262,.514,-.816)));
            float stripe=lit_pane*(1.-stops)*smoothstep(.02,.419,key_facing);
            inside*=1.-.269*stripe;
            inside*=lerp(((float3)(1.)),float3(1.073,1.024,.974),fade*sat(-n.x)*sweep);
            inside+=rays*lerp(1.976,.564,evening)*lerp(.736,1.,stops);
            inside+=occ*al*float3(1.,.826,.549)*lit_pane*stops*key_facing*.688;
            
            
            float3 wick0=float3(-.487,.719,-.761)-p;
            float3 wick1=float3(-.926,.701,1.033)-p;
            float candle0=(.167+.833*lobe(n,wick0))/(.176+6.817*dot(wick0,wick0));
            candle0+=(.136+.864*lobe(n,wick1))/(.161+7.672*dot(wick1,wick1));
            float shadow0=sat(dot(n,normalize(float3(.169,.153,-.967)))+.189);
            float roll=rp_square(1.-sat(dot(n,v)));
            float window0=exp2(-.477*sq(p.x+.31)-.291*sq(p.z+2.605));
            inside+=occ*evening*lamp*al*float3(1.,.634,.369)*candle0*.292;
            inside+=occ*(al+.056*roll)*float3(.057,.148,.272)*window0*shadow0*(.147+.853*evening);
            inside*=lerp(1.,rp_m.cavity,.31);
        }
        result=lerp(inside*ao,result,front);
    }
    ALBEDO=result;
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
    if((tag==18||tag==19||tag==22))o.clipPos=float4(2.,2.,2.,1.);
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
Texture2D _WI_sundial;
float _WI_area;
float3 _WI_door;
float _WI_hatch;
float _WI_slide;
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

float3 candle(float3 p,float3 n,float3 source,float3 v,float gloss,float3 al,float k,float heat){
    float3 d=source-p;
    float h=dot(d,d);
    float key=sat(dot(n,d*rsqrt(h+.0001)));
    float warm=.5+.5*key;
    return float3(1.,.538,.226)*(al*warm*heat+glint(n,v,d,36.)*.163*gloss)*k/(.127+1.519*h);
}
float3 reflection(float3 p,float3 v,float3 n,float g){
    float3 ray=reflect(-v,n);
    float3 q=p+ray*max(.0,(p.z+2.62)/max(.0001,-ray.z));
    float range=1.-smoothstep(-.512,-.098,ray.z);
    float plane=upper(abs(q.x+.31),.484,1.01)*upper(abs(q.y-1.67),.542,1.023)*range;
    float thin=smoothstep(.037,.166,abs(q.x+.31))*smoothstep(.021,.122,abs(abs(q.y-1.67)-.243));
    float sharp=1.+.8*(g-.531);
    return plane*sharp*lerp(float3(.63,.654,.791),float3(.036,.067,.146),WI_GetNight())*(.5+.5*thin);
}
float bed_shadow(float2 p,float2 size,float spread){
    float2 q=max(abs(p)-size,((float2)(0.)));
    return exp2(-dot(q,q)/(spread*spread));
}
float contact(float3 p,float3 n,float shelf){
    float2 f=p.xz;
    float effect=1.;
    if(p.y<.145){
        float2 u=f-float2(-.076,-.908);
        float t=bed_shadow(u-float2(-.097,.131),float2(.575,.266),.157);
        float t2=bed_shadow(u-float2(.126,.184),float2(.566,.251),.157);
        float foot=exp2(-435.*power2(abs(u)-float2(.53,.227)));
        effect*=1.-.915*upper(p.y,.012,.073)*min(1.,.343*t+.42*t2+.753*foot);
        effect*=1.-.857*bed_shadow(f-float2(-.743,-2.078),float2(.912,.429),.317);
        effect*=1.-.837*bed_shadow(f-float2(2.066,-1.483),float2(.653,1.022),.218);
        effect*=1.-.827*bed_shadow(f-float2(-.615,1.073),float2(.554,.263),.224);
        effect*=1.-.695*bed_shadow(f-float2(2.547,.473+shelf*1.656),float2(.195,.481),.217);
        effect*=1.-.727*bed_shadow(f-float2(-2.41,-1.887),float2(.242,.198),.233);
        effect*=.52+.48*smoothstep(.0,.484,min(2.801-abs(f.x),2.623-abs(f.y)));
    }
    if(abs(p.y-.526)<.017){
        effect*=1.-.846*bed_shadow(f-float2(-.05,-.907),float2(.104,.083),.081);
        effect*=1.-.87*bed_shadow(f-float2(-.487,-.762),float2(.073,.061),.071);
    }
    if(abs(p.y-.516)<.018 && f.y>.56){
        effect*=1.-.86*bed_shadow(f-float2(-.336,1.084),float2(.211,.153),.052);
        effect*=1.-.87*bed_shadow(f-float2(-.926,1.144),float2(.093,.086),.077);
    }
    if(f.y< -2.574){
        effect*=1.-.56*bed_shadow(p.xy-float2(-.683,.43),float2(.946,.491),.176);
        effect*=1.-.524*bed_shadow(p.xy-float2(2.11,.441),float2(.582,.516),.141);
    }
    if(f.x>2.746)effect*=1.-.721*bed_shadow(p.zy-float2(.473+shelf*1.656,.982),float2(.498,1.072),.192);
    if(abs(f.x)>2.765||abs(f.y)>2.587)effect*=.35+.65*smoothstep(.0,.48,min(max(.0,2.739-p.y),p.y));
    return effect;
}
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<.0)n=-n;
    float index=clamp(round((wig_at.x-31.59)/10.35),0.,2.);
    float3 p=wig_at-float3(31.59+10.35*index,.456,-56.);
    float angle=_WI_door[int(index)];
    float shelf=index==1.?_WI_slide:0.;
    float lid=index==1.?_WI_hatch:0.;
    float metal,gloss,g;
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    bool rp_body=rp_is_body(wig_fabric);
    RPSurface rp_m=rp_substrate(al,wig_local,n,rp_joinery[clamp(wig_fabric,0,31)],wig_fabric<=1);
    if(wig_fabric<=1)rp_m=rp_boards(rp_m,al,wig_at,n,wig_fabric==1?UV.yx:UV);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,wig_fabric,metal,1.);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        gloss*=1.169-.409*rp_m.rough;
    }
    if(((int)_WI_area)==0 && wig_fabric<=1){
        float upright=1.-smoothstep(.176,.718,abs(wig_nrm.y));
        float near_face=1.-smoothstep(4.1,21.7,length(wig_at-CAMERA_POSITION_WORLD));
        float outer_boards=smoothstep(2.56,2.81,p.z)*upper(p.z,3.16,3.44);
        float3 stain=baseink(COLOR.rgb);
        float relief=lerp(.697,.366,outer_boards*upright)+.167*near_face;
        al=lerp(stain*float3(.98,.953,.96),al,relief);
        n=normalize(lerp(normalize(wig_nrm)*sign(dot(wig_nrm,v)),n,.638+.217*near_face));
        gloss*=lerp(.621,.815,near_face);
        rp_m.colour=al;
        rp_m.normal=n;
    }
    float3 result;
    float evening=WI_GetNight();
    float ao=shadow(wig_at);
    float3 sun=float3(-.463312,.78269,.415618);
    float front=((int)_WI_area)==2?smoothstep(2.634,2.81,p.z+.11*n.z):float(((int)_WI_area)==0);
    if(((int)_WI_area)==3)front=1.;
    float3 warm=float3(1.,.569,.234);
    float3 tint=((float3)(1.));
    if(front>.01){
        float3 a=p+n*.036;
        float2 map=(a.xz+a.y*float2(.59195,-.531)+float2(6.,8.))/14.;
        float depth=_WI_sundial.SampleLevel(WI_linear_clamp_sampler,map,0.).r*7.-1.;
        float pen=upper(depth-a.y,.01,.118);
        
        
        if(abs(p.z-2.795)<.344||abs(p.z-3.773)<.199||p.y<.023){
            float shadeSum=0.;
            for(int ij=0;ij<8;ij++){
                float q=float(ij)*2.399963;
                float2 shift=(.00036+.000258*float(ij))*float2(sin(q),cos(q));
                float sc=_WI_sundial.SampleLevel(WI_linear_clamp_sampler,map+shift,0.).r*7.-1.;
                shadeSum+=upper(sc-a.y,.021,.131);
            }
            pen=.093*pen+.907*shadeSum/8.;
        }
        float plane=upper(p.y,2.333,2.881);
        float contact=upper(abs(p.x),2.951,3.718)*upper(abs(p.z),2.81,3.876);
        float hood=.873-.431*plane*contact;
        float diff=sat(dot(n,sun));
        float key=.73*diff+.27*smoothstep(.07,.49,diff);
        float hem=exp2(-1.82*hot(p,float3(2.424,1.934,3.31)));
        float lamp=exp2(-1.24*hot(p,float3(-3.421,1.998,5.341)));
        tint=lerp(float3(.334,.402,.569),float3(.075,.107,.213),evening)*hood*(.929+.224*n.y);
        tint+=lerp(float3(1.562,1.36,1.13),float3(.16,.218,.341),evening)*key*pen;
        tint+=warm*(hem*.817+lamp*.736)*(.24+evening*1.93);
        float highlight=glint(n,v,sun,23.)*gloss*pen;
        if(((int)_WI_area)==0){
            tint*=.787+.214*smoothstep(.0,.477,p.y);
            if(wig_fabric==0||wig_fabric==1){
                al=lerp(al,((float3)(dot(al,float3(.27,.56,.17)))),.419)*float3(1.081,1.05,1.039);
                if(p.y>.98&&p.z>2.77&&p.z<3.1){
                    float lines=smoothstep(.638,.896,_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.y*.138,p.x*2.67)).r);
                    al*=.953+.14*smoothstep(.242,.747,g)-.276*lines;
                }
                if(p.y<.916&&p.z>3.582&&p.z<3.89)tint*=.519+.738*smoothstep(-.29,.419,n.y);
                if(p.y<.122&&p.z>3.601)tint*=.676+.391*smoothstep(-.63,-.12,p.y);
                float rake=smoothstep(2.87,3.27,p.y);
                float dip=upper(p.y,.15,.41);
                tint+=float3(.107,.095,.087)*(1.-dip)*(.863+.285*rake)*(1.-evening);
            }
        }
        
        
        float head=upper(abs(p.x),2.803,2.998)*smoothstep(2.719,2.792,p.z)*upper(p.z,2.998,3.154);
        if(((int)_WI_area)==0){
            float silver=upper(abs(n.y),.16,.72)*head;
            float shoulder=upper(abs(p.y-2.513),.229,.433);
            float warm_board=upper(abs(p.x-.093),2.293,2.86);
            float broad=upper(abs(p.y-1.606),.565,1.341);
            tint*=1.-.727*shoulder*silver;
            tint+=float3(.733,.672,.603)*(.202*broad+.141)*silver*warm_board*(1.-evening);
            if(wig_fabric==0||wig_fabric==1){
                float lining=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.yx*float2(.306,2.92)).r;
                float score=smoothstep(.526,.699,lining);
                float stroke=smoothstep(.457,.739,g+lining*.282);
                float wash0=upper(abs(p.y-1.369),.84,1.324)*upper(p.z,2.832,2.847);
                float upper_shadow=smoothstep(2.041,2.109,p.y)*upper(p.y,2.638,2.777);
                al*=lerp(1.,.928+.186*stroke-.264*score,silver);
                
                
                if(wig_fabric==0&&p.y>.13&&abs(n.y)<.74){
                    bool is_front=abs(p.z-2.805)<.014&&p.y<2.685;
                    bool is_gable=abs(p.z-2.885)<.017&&p.y>2.93;
                    bool is_side=abs(abs(p.x)-2.985)<.01&&p.y<2.681;
                    if(is_front||is_side||is_gable){
                        float span= is_side?(p.z+2.72)*(29./5.44):(is_gable?(p.x+.1)*5.:(p.x<.88?(p.x+2.98)*(21./3.86):(p.x>1.88?(p.x-1.88)*(6./1.1):(p.x-.88)*6.)));
                        float wide=min(.205,.61*fwidth(span));
                        float fall=frac(span);
                        float joint1=upper(min(fall,1.-fall),.011,.047+wide);
                        float ridge=upper(abs(fall-.101),.019,.044+wide);
                        float stain=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.y*.098,span*.343)).r;
                        float wash1=smoothstep(.418,.644,stain);
                        float cycle=sin(floor(span)*13.742);
                        float dark=smoothstep(.727,.846,stain);
                        
                        
                        float inkline=.048/(.048+.63*wide);
                        float lap=(.138+.366*inkline)*joint1-.221*inkline*ridge;
                        al*=max(.193,(1.+.073*cycle)*(.948-.221*wash1-.137*dark)-lap);
                        tint*=is_side?.651:1.;
                        if(is_gable){
                            tint+=float3(.229,.213,.202)*(1.-.87*evening)*upper(abs(p.x),2.11,2.9);
                        }else if(is_front){
                            tint+=float3(.417,.381,.339)*(1.-.94*evening)*upper(p.y,1.995,2.56)*(.865+.14*cycle);
                            tint*=1.-.366*smoothstep(1.936,2.138,p.y);
                        }
                    }
                    if(p.z>2.932&&p.z<3.061&&p.y>2.97)tint*=.73;
                    if(p.z>2.906&&p.z<3.032&&p.y>2.702&&p.y<2.945)tint*=1.61;
                }
                al+=float3(.046,.042,.038)*upper(lining,.251,.348)*silver*wash0;
                tint*=1.-.279*upper_shadow*silver;
                float edge=upper(p.x,-3.021,-2.978)*upper(p.y,2.628,2.745)*smoothstep(-.773,-.041,p.y);
                tint*=1.-.527*edge;
                tint*=1.-.401*smoothstep(-.02,.621,-p.y)*upper(p.z,4.013,4.207);
                if(wig_fabric==1&&p.z>3.476&&p.z<3.936){
                    float curl=frac((p.y-.005)/.214);
                    float tally=smoothstep(.468,.745,n.y+.078*(g-.31));
                    tint*=.722+.698*tally-.251*upper(curl,.146,.32);
                    al*=.79+.391*smoothstep(.25,.748,g);
                    tint+=float3(.314,.279,.247)*upper(abs(curl-.681),.052,.145)*(1.-.86*evening);
                }
            }
            if(wig_fabric==10&&p.y>1.853){
                tint+=float3(.579,.693,.617)*(1.-.934*evening)*sat(n.y)*smoothstep(2.823,4.991,p.y);
                tint*=.423+.674*smoothstep(-.017,.457,n.y);
                tint*=lerp(((float3)(1.)),float3(.762,.854,.951),evening);
            }
            tint+=float3(.112,.134,.198)*evening*(.614*silver+.166+.187*sat(n.y));
            tint*=lerp(((float3)(1.)),float3(.986,.957,1.173),evening);
        }
        result=al*tint+gleam(n,v,al,metal,gloss,g,tint)*.756;
        if(rp_body){
            float3 bounce=rp_ibl(rp_m,0,wig_at,v,ao,.338,.521);
            result+=bounce*lerp(.624,.983,sat(n.y+.52));
        }
        result+=float3(.421,.394,.273)*highlight*(1.-evening*.851);
        if(((int)_WI_area)==0&&wig_fabric==0){
            
            
            if(p.z>2.782&&p.z<3.005&&abs(p.x)<3.035){
                float upright=upper(abs(p.x-.86*round(p.x/.86)),.052,.058)*upper(abs(p.x),1.76,1.81);
                float stud=smoothstep(2.917,2.946,p.z)*smoothstep(2.942,2.978,p.y)*upright;
                float jamb=(1.-step(2.54,p.y))*smoothstep(2.877,2.885,p.z);
                float shoulder=smoothstep(2.225,2.273,p.y)*upper(p.y,2.555,2.59);
                result*=1.-.569*stud-.475*jamb;
                result*=1.-.351*shoulder;
                if(p.y<2.537&&p.z<2.822){
                    float end=upper(abs(p.x+.109),2.643,2.762);
                    result*=1.-.449*end*upper(p.y,.239,.94);
                    float cut=frac((p.x+2.98)*(21./3.86));
                    if(p.x<.879)result*=1.-.221*upper(min(cut,1.-cut),.008,.064);
                }
            }
            if(p.y<-.497&&p.z>3.48)result*=.224;
        }
        if(((int)_WI_area)==0&&wig_fabric==10&&n.y>.56){
            float3 rv=reflect(-v,n);
            result+=float3(.214,.265,.297)*(1.-evening)*sat(.891-.853*rv.y)*smoothstep(.42,.898,n.y);
        }
        if(((int)_WI_area)==0&&p.y<-.5&&wig_fabric!=0){
            float return_lamp=upper(abs(p.y+.653),.124,.193);
            result+=float3(.073,.069,.054)*return_lamp*(1.-.943*evening);
        }
        if(((int)_WI_area)==0&&p.z>3.614&&p.y>1.17&&p.y<2.462&&abs(p.x-1.38)<.489)result+=al*float3(.348,.279,.159)*(.72-.39*evening);
        if(wig_fabric==18)result=lerp(al*float3(.371,.477,.708),al*float3(3.91,2.86,1.895),evening);
        if(((int)_WI_area)==3)result=al*(float3(.989,1.036,1.054)*lerp(1.124,.307,evening)+hem*warm*evening*.862);
        result*=ao;
        float dis=distance(CAMERA_POSITION_WORLD,wig_at);
        float fog=1.-exp2(-.001146*dis*sqrt(max(0.,dis*.17)));
        result=lerp(result,lerp(float3(.456,.682,.798),float3(.074,.081,.172),evening),sat(fog));
    }else result=((float3)(0.));
    if(front<.999){
        float occ=soot(p,n,float3(-3.,-.24,-2.82),float3(6.,3.36,5.64),.03);
        float up=sat(n.y);
        float floorish=up*upper(p.y,.038,.083);
        float3 diff=float3(.279,.302,.373)*(.716+.217*n.y);
        float3 sky=float3(-.31,1.744,-2.73)-p;
        float lamp=1.+.019*sin(TIME*3.45)+.018*sin(TIME*6.05);
        float lit=.183+.445*lid+evening*.524;
        float distance_sq=power3(sky);
        float fade=1.-.986*evening;
        float3 skylight=float3(.619,.784,1.)*(.371+.841*lobe(n,sky))*fade*exp2(-distance_sq*.227);
        
        
        float2 q=float2(p.x-.68*(p.z+2.64),p.y+.516*(p.z+2.64));
        float beam=upper(abs(q.x+.29),.514,.886)*upper(abs(q.y-1.714),.573,.855);
        float grille=smoothstep(.018,.127,abs(q.x+.32))*smoothstep(.018,.108,abs(abs(q.y-1.711)-.238));
        float veil=.414+.586*grille;
        float window=exp2(-.433*sq(p.x-.71*(p.z+2.63)+.25)-.29*sq(q.y-1.564));
        float haze=exp2(-.213*abs(p.z+2.61));
        float patch=(.218+.845*lobe(n,float3(-.658,.49,-.931)))*(.22*window+beam*veil*haze);
        diff*=1.-evening*.683;
        diff+=float3(1.,.895,.684)*3.06*patch*fade;
        
        
        
        
        float reach=max(0.,p.z+2.722);
        float2 light_grid=float2(p.x-.32084*reach+.31,p.y+.62909*reach-1.675);
        float soft=.014+.018*reach;
        float aperture=upper(abs(light_grid.x),.523-soft,.527+soft)*upper(abs(light_grid.y),.63-soft,.638+soft);
        float stops=1.-.852*upper(abs(light_grid.x),.023,.041+soft);
        stops*=1.-.76*upper(abs(abs(light_grid.y)-.234),.014,.027+soft);
        float rim=(.047+.669*up+.163*sat(-n.z)-.052*sat(n.z));
        float3 clear=lerp(float3(1.27,1.12,.886),float3(.686,.769,.82),smoothstep(.172,.861,reach));
        diff+=clear*aperture*stops*rim*(1.-evening*.989)*1.567;
        
        float edge=max(abs(p.x)-2.542,abs(p.z)-2.396);
        float logs=smoothstep(.079,.143,edge)*upper(p.y,2.62,2.682)*smoothstep(.107,.123,p.y);
        float seam=abs(frac(p.y/.262)-.5);
        if(wig_fabric==0&&logs>.0){
            diff*=1.-logs*.778*smoothstep(.319,.479,seam);
            diff+=float3(.136,.126,.106)*logs*upper(abs(frac(p.y/.262)-.773),.064,.249)*fade;
        }
        
        float lit_log=sat(-n.x)*smoothstep(2.534,2.72,p.x)*fade;
        float sweep=exp2(-.585*sq(p.z+1.138)-.771*sq(p.y-1.142));
        diff+=lit_log*sweep*float3(1.26,1.027,.847)*(.163+1.387*upper(seam,.137,.494));
        diff+=skylight;
        float edge_shade=exp2(-7.84*sq(p.y-2.74));
        diff*=1.-.602*edge_shade;
        
        float spill=upper(abs(p.x-.27*reach+.473),.587,.872)*upper(abs(p.y+.672*reach-1.715),.508,.711);
        float2 ray_patch=float2(p.x-.685*reach,p.y+.675*reach);
        float dapple=_WI_wash.Sample(WI_trilinear_repeat_sampler,ray_patch*float2(.327,.494)).r;
        float cut=smoothstep(.327,.577,dapple-.055*sin(12.41*ray_patch.y-6.64*ray_patch.x));
        float sofa=smoothstep(-2.628,-2.589,p.z)*upper(p.z,-1.66,-1.493)*upper(abs(p.x+.742),.865,1.084);
        float wet=exp2(-.743*sq(p.x+.016)-.378*sq(p.z+.397))*upper(p.y,.54,.63);
        float streak=upper(abs(p.z+p.x*.743-.144),.561,.786)*upper(abs(p.x+.153),.848,1.15);
        float eyelet=upper(abs(p.x+.646),.048,.08)*upper(abs(p.y+reach*1.12-1.543),.64,.789);
        float3 beam_ink=float3(1.367,1.093,.783)*fade*(.112+1.025*up);
        diff+=beam_ink*(spill*(.132+.883*cut)+sofa*1.688*(.381+.761*cut)*(.782-.672*eyelet)+wet*(.454+1.731*streak+cut*.42));
        if(wig_fabric==7||wig_fabric==8){
            float cotton=exp2(-.782*sq(p.x-2.02)-.729*sq(p.z+1.34));
            diff+=float3(.642,.546,.491)*(.082+.832*up)*cotton*fade;
        }
        float curtain=upper(abs(p.x+.34),.81,1.743)*upper(p.z,-2.331,-1.193);
        float bounce=exp2(-.386*sq(p.z+1.432)-.713*sq(p.y-1.326));
        
        diff+=bounce*float3(.523,.473,.413)*(.476+.771*up+1.143*max(.0,-n.x))*fade;
        diff+=curtain*float3(.577,.582,.614)*(.714+.324*n.z)*fade;
        diff+=float3(.483,.371,.286)*fade*exp2(-.73*sq(p.x-.124)-.942*sq(p.z+.824))*up;
        if(wig_fabric==0||wig_fabric==1||wig_fabric==15){
            
            float hue=dot(al,float3(.326,.537,.137));
            al=lerp(al,((float3)(hue)),wig_fabric==15?.394:.404);
            if(wig_fabric==0){
                al*=.909+.71*smoothstep(.327,.754,g);
                al=lerp(al,baseink(COLOR.rgb)*float3(1.173,1.48,1.936),.211*logs);
                al*=float3(.924,.978,1.093);
            }
        }
        float3 open_light=float3(1.38,1.19,2.652)-p;
        diff+=angle*float3(.94,.771,.504)*exp2(-.347*power3(open_light))*(.341+.719*lobe(n,open_light))*fade;
        diff+=float3(1.,.581,.312)*exp2(-.78*sq(p.x-1.972)-.74*sq(p.z+.747)-.41*sq(p.y-.745))*(.291+up*.196);
        diff+=float3(.069,.084,.129)*up;
        float3 lamp_light=((float3)(0.));
        lamp_light+=candle(p,n,float3(1.174,2.134,.224),v,gloss,al,lamp*lit*1.641,.817);
        lamp_light+=candle(p,n,float3(2.434,1.168,-2.482),v,gloss,al,lamp*(.074+evening*.412),.688);
        lamp_light+=candle(p,n,float3(-.487,.719,-.761),v,gloss,al,lamp*(.055+evening*.434),.828);
        lamp_light+=candle(p,n,float3(-.926,.701,1.033),v,gloss,al,lamp*(.055+evening*.434),.839);
        float3 sconces=((float3)(0.));
        sconces+=candle(p,n,float3(-1.765,1.998,-2.388),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(1.565,2.11,-2.388),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(2.562,2.116,-1.814),v,gloss,al,1.,.785);
        sconces+=candle(p,n,float3(-2.569,2.056,.934),v,gloss,al,1.,.785);
        
        
        float linen=exp2(-2.716*sq(p.x-2.061)-1.591*sq(p.z+1.247));
        float pool=exp2(-5.6*sq(p.x-2.063)-4.13*sq(p.z+1.384));
        float light_spot=exp2(-6.061*sq(p.x-1.909)-12.06*sq(p.z+2.191)-7.746*sq(p.y-.842));
        float room_wall=upper(p.z,-2.483,-2.091);
        float moon_pane=curtain*exp2(-1.711*sq(p.y-1.517)-1.397*sq(p.x+.33));
        float3 clear_night=float3(.135,.209,.437);
        float3 room_glow=clear_night*(.112+.224*up+.228*curtain+.428*room_wall*window);
        room_glow+=float3(.229,.379,.761)*moon_pane*(.413+.337*up);
        room_glow+=float3(.437,.543,.956)*sofa*(.066+.773*up)*(.167+stops*.198+.284*cut);
        room_glow+=float3(.716,.888,1.514)*linen*(.154+.674*up);
        room_glow+=float3(.425,.575,.958)*sat(-n.x)*sweep*(.18+upper(seam,.24,.47)*.769);
        diff+=evening*room_glow;
        
        float fabric_edge=upper(abs(p.y-.644),.066,.116)+.34*upper(abs(p.y-.819),.09,.118);
        float rest=exp2(-3.893*sq(p.x+.624)-28.41*sq(p.z+1.811)-10.*sq(p.y-.459));
        float finial=exp2(-2.386*sq(p.x+.31)-112.*sq(p.z+2.461)-96.*sq(p.y-.899));
        diff+=lerp(float3(1.056,.876,.77),float3(1.386,.936,.722),evening)*
              ((pool*2.341+linen*.486)*up*fabric_edge+light_spot*(.61+.56*up)+.983*rest*up*(.52+.713*cut)+.724*finial*up);
        diff+=float3(.281,.186,.159)*wet*up*(.46+.74*lid);
        float3 night_lights=float3(.636,.794,.981);
        float3 lamp_return=(lamp_light+sconces*(.043+evening*.55))*lerp(float3(.89,.933,1.037),night_lights,evening);
        lamp_return*=lerp(1.,.56+.394*up,evening);
        float3 inside=al*diff*occ+lamp_return*(.145+.855*occ);
        if(wig_fabric==0&&abs(n.y)<.079)inside*=lerp(.859,.738+.211*smoothstep(.0,.143,WI_Mod(p.y,.262)),logs);
        if(p.y>.054&&wig_fabric==7)inside*=1.049+.173*up;
        if(wig_fabric==9){
            inside*=lerp(.387,.649,up);
            float angle_light=smoothstep(.441,.71,n.y);
            inside*=lerp(.813,1.035,angle_light);
            inside+=float3(.529,.45,.338)*angle_light*sofa*upper(abs(abs(p.x+.743)-.839),.066,.102)*exp2(-8.379*sq(p.z+2.169)-11.753*sq(p.y-.65));
        }
        if(wig_fabric==0){
            float joint=smoothstep(.369,.486,seam);
            inside*=1.-logs*.511*joint;
            inside*=.837+.163*up;
            inside+=logs*float3(.143,.118,.099)*upper(abs(.302-frac(p.y/.262)),.036,.183)*sweep*occ*sat(-n.x)*lerp(1.,.332,evening);
        }
        if(wig_fabric==14)inside+=al*float3(.127,.161,.189)*(.58+.743*up)*(1.-.62*evening);
        if(wig_fabric==22&&p.y<.024){
            float thread=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*3.539).r;
            float knotted=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*4.413).r;
            float oxide=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.593).g;
            float fibre=smoothstep(.289,.68,knotted+.322*(thread-.522));
            inside*=float3(.751,.638,.748)*(.52+oxide*.473+fibre*.545);
            inside+=float3(.277,.148,.132)*smoothstep(.66,.857,knotted)*occ;
            float luma=dot(inside,float3(.299,.572,.129));
            inside=lerp(inside,((float3)(luma)),.186+.091*evening)*(.619+.527*thread);
        }
        if(p.y>2.342)inside*=lerp(.829,.335,evening);
        if(p.y>2.323&&n.y<-.673){
            float ceiling=exp2(-.783*sq(p.x-.617)-1.944*sq(p.z+.394));
            inside+=float3(.369,.216,.096)*ceiling*lerp(.493,1.612,cut)*evening*upper(p.y,2.557,2.713)*occ;
        }
        if(wig_fabric==25&&p.y>1.742&&abs(p.z)<.523){
            inside*=float3(.339,.406,.443);
            inside+=float3(.193,.214,.243)*upper(abs(n.y-.129),.092,.27)*(.943-.517*evening)*smoothstep(.053,.23,abs(n.z));
            inside+=float3(.08,.095,.114)*smoothstep(.35,.69,n.y)*fade;
        }
        inside+=gleam(n,v,al,metal,gloss,g,diff+.416)*occ;
        inside+=reflection(p,v,n,g)*gloss*(.436+.781*metal)*occ;
        if(wig_fabric==15){
            float seam=abs(frac(p.z/.179)-.5);
            float grout=.368*smoothstep(.469,.495,seam);
            inside*=1.-.591*grout;
            float st=glint(n,v,float3(1.,2.34,-.264)-p,32.);
            float reflection_weight=pow(1.-sat(dot(n,v)),2.);
            inside+=float3(.154,.106,.063)*occ*st*(.537+.496*g);
            inside+=float3(.147,.123,.117)*reflection_weight*occ*(.616+g*.277)*floorish;
            float reflected=exp2(-sq((p.x+.83)*1.112)-sq((p.z+.793)*1.314));
            float varnish=.73+.426*g-.331*grout;
            inside+=float3(.174,.154,.119)*fade*occ*reflected*floorish*varnish*reflection_weight;
        }
        if(evening>.001){
            float a=exp2(-28.4*power3(p-float3(-.487,.606,-.761)));
            float b=exp2(-24.7*power3(p-float3(-.926,.571,1.144)));
            float c=exp2(-4.68*sq(p.x-1.464)-8.649*sq(p.z+.522)-7.54*sq(p.y-.118));
            float sheen=exp2(-1.148*sq(p.x-.014)-3.313*sq(p.z-.007))*floorish;
            float glint_wall=exp2(-6.481*sq(p.x+1.783)-14.*sq(p.y-1.985))+exp2(-9.381*sq(p.x-1.634)-8.947*sq(p.y-2.079));
            glint_wall*=upper(p.z,-2.353,-2.241);
            glint_wall+=exp2(-5.417*sq(p.z+1.821)-11.628*sq(p.y-2.146))*smoothstep(2.439,2.532,p.x);
            inside+=float3(1.233,.826,.499)*evening*occ*((a+b)*(.112+2.361*up)+.592*sheen+.478*c+.688*glint_wall);
        }
        if(wig_fabric==15)inside+=floorish*float3(.069,.084,.133)*evening*occ*wet;
        inside*=contact(p,n,shelf)*lerp(.848,.731,evening)*float3(.973,.964,1.057);
        
        inside+=evening*float3(.094,.126,.222)*moon_pane*occ;
        float stain_window=upper(abs(p.x+.31),.514,.637)*upper(abs(p.y-1.664),.58,.736)*upper(abs(p.z+2.606),.069,.132);
        inside+=lerp(float3(.296,.216,.144),float3(.186,.219,.472),evening)*stain_window;
        
        
        float trough=upper(abs(p.z+2.412),.063,.127)*upper(abs(p.y-.892),.014,.078)*upper(abs(p.x+.716),.824,.969);
        float twist=upper(abs(p.z+.81+p.x*.475),.225,.409)*upper(abs(p.y-.527),.016,.037)*upper(abs(p.x+.064),.429,.599);
        float strip=upper(abs(p.y-.451),.023,.062)*upper(abs(p.x-.513*(p.z+2.323)+.715),.217,.398);
        float band=exp2(-2.631*sq(p.x-2.02)-13.317*sq(p.z+1.412))*upper(abs(p.y-.664),.071,.143);
        float book=upper(abs(p.z-.472-shelf*1.656),.412,.47)*smoothstep(2.364,2.409,p.x)*upper(p.y,2.017,2.174)*sat(-n.x);
        inside*=1.-.513*book;
        if(p.z<-.492&&p.z>-2.589&&p.x>1.363&&p.x<2.739&&p.y<1.006){
            float plank0=smoothstep(.326,.385,p.y);
            if(wig_fabric==0){
                
                float frame_ao=upper(p.y,.021,.097);
                float board=upper(abs(p.y-.216),.087,.227);
                float pitch=upper(abs(frac((p.y-.04)/.106)-.013),.009,.087);
                inside=inside*lerp(.821,1.19,sat(-n.x))*(1.-.49*pitch*board);
                inside+=float3(.224,.171,.15)*board*(.291+.582*sat(-n.x))*(.789-.449*evening)*occ;
                inside+=float3(.312,.247,.198)*plank0*upper(p.z,-2.311,-2.251)*(.548+.913*up)*occ;
                inside*=1.-.576*frame_ao;
            }
            if(wig_fabric==7||wig_fabric==8){
                float edge_x=upper(abs(abs(p.x-2.066)-.658),.009,.061);
                float edge_z=upper(abs(p.z+.515),.019,.089);
                float mark=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.683+p.y).r;
                float pull=upper(abs((p.y-.442)*.721-abs(p.x-2.066)+.62+.029*(mark-.484)),.009,.038);
                float gather=upper(abs((p.y-.397)*.717+abs(p.x-2.066)-.652+.043*(mark-.48)),.004,.022);
                float wrinkle=upper(abs((p.y-.413)*.734+p.z+.727+.06*(mark-.44)),.004,.034);
                float pinch=upper(abs(p.x-2.001),.294,.443)*smoothstep(.658,.695,p.y);
                float crease=upper(abs(p.y-.699+.195*(p.x-2.005)+.074*(mark-.486)),.003,.027);
                inside*=1.-.365*edge_z*(.38*pull+gather+.13)-.318*edge_x*(wrinkle+.15)-.308*pinch*crease;
                inside*=float3(1.033,.985,1.01);
                inside+=float3(.438,.297,.253)*up*band*occ;
            }
        }
        if(wig_fabric==9&&sofa>.094){
            
            float turn=upper(abs(p.z+1.692),.027,.049)+upper(abs(p.z+2.279),.016,.047);
            float split=upper(abs(abs(p.x+.743)-.742),.006,.04);
            float nap=_WI_wash.Sample(WI_trilinear_repeat_sampler,p.xz*1.831).r;
            float pleat=upper(abs(p.x+.27-(p.y-.82)*1.628+.104*(nap-.38)),.016,.061)*smoothstep(.572,.71,p.y);
            float break0=upper(abs(p.z+1.977+(p.y-.361)*.947),.008,.061);
            float pane_edge=upper(abs(p.y-.705-(p.x+.667)*.211),.063,.101)*upper(abs(p.x+.528),.611,.988);
            inside+=float3(.235,.206,.176)*pane_edge*fade*occ*(.42+.624*sat(n.z));
            inside*=1.-.29*turn-.412*split-.217*pleat-.15*break0;
            inside+=float3(.316,.231,.188)*occ*(.61*split*up+.646*break0*up+.066*pleat*fade);
        }
        if(wig_fabric==0&&logs>.02){
            inside*=1.-logs*.544*smoothstep(.405,.489,seam);
            inside+=float3(.052,.047,.036)*sweep*occ*logs*(.61+.504*sat(-n.x))*(.212+.897*fade);
        }
        inside+=occ*float3(1.,.913,.777)*(.93*trough*(.132+up)+.52*twist*up+.631*strip*sofa*up+.791*band*up);
        if(evening>.001){
            float violet=exp2(-3.91*sq(p.x-.982)-.591*sq(p.z+.348)-2.356*sq(p.y-2.378));
            float auburn=exp2(-7.4*power3(p-float3(2.351,1.123,-2.404)));
            float tea=exp2(-5.702*power3(p-float3(-.49,.612,-.762)));
            float coffee=exp2(-6.384*power3(p-float3(-.932,.629,1.158)));
            float plane_light=(.079+.353*up)*occ;
            inside+=evening*float3(1.893,1.332,.569)*plane_light*(.771*tea+coffee+1.206*auburn+.511*violet);
        }
        
        
        inside+=float3(.061,.083,.109)*exp2(-2.34*sq(p.y-1.612)-1.346*sq(p.x+.31)-1.614*sq(p.z+2.605))*fade*occ;
        if(wig_fabric==18&&p.y>2.086&&p.z<1.)inside*=.498;
        if(wig_fabric==22&&p.y<.024)inside*=lerp(((float3)(1.)),float3(1.093,.546,.694),evening);
        if(wig_fabric==17)inside+=float3(1.,.793,.413)*2.38*evening;
        if(wig_fabric==18){
            float flame=max(evening,lid);
            if(flame<.01)discard;
            inside+=float3(1.,.712,.463)*lerp(3.61,5.884,evening)*lamp*flame;
        }
        if(p.x>1.506&&p.x<2.759&&p.z>-.459&&p.z<1.555&&wig_fabric==15&&p.y>.023)inside*=.183;
        if(p.y<.128&&p.z>-.426&&p.z<1.554&&p.x>1.598&&p.x<2.733)inside*=lerp(1.,.526,lid);
        if(wig_fabric==19){if(evening<.1)discard;inside+=float3(1.,.664,.293)*evening*5.626*lamp;}
        if(p.x>2.359 && p.x<2.773 && p.z>-.334 && p.z<2.618 && p.y<2.266 && p.y>.021){
            float distance_shelf=abs(p.z-.473-shelf*1.656);
            float inner=smoothstep(2.349,2.658,p.x)*upper(distance_shelf,.387,.437);
            inside*=1.-.753*inner;
            inside*=lerp(float3(.961,.883,.821),float3(.952,.921,.937),evening);
        }
        if(wig_at.y<.451 && p.z<1.554 && p.z>-.456 && p.x>1.592)inside*=.44+.41*lid;
        if(rp_body){
            float3 spot_point=p+float3(41.94,.456,-56.);
            float day0=(1.-evening)*upper(abs(p.y-1.296),.557,2.911);
            float tint0=exp2(-.574*sq(p.x+.082)-.42*sq(p.z+1.078));
            float3 light_wood=lerp(float3(.079,.061,.056),float3(.067,.057,.048),evening);
            float3 indirect=al*(light_wood*(1.-sat(n.y))+.19*day0*float3(.481,.734,.985)*tint0);
            inside*=lerp(float3(.953,.961,.977),float3(.931,.972,.996),evening);
            inside+=rp_ibl(rp_m,29,spot_point,v,occ,.79,.772)+indirect*occ*.41;
            float3 rays=rp_focus(rp_m,29,wig_at,v,occ);
            float lit_pane=fade*aperture*smoothstep(.229,.657,reach);
            
            
            float key_facing=sat(dot(n,float3(-.262,.514,-.816)));
            float stripe=lit_pane*(1.-stops)*smoothstep(.02,.419,key_facing);
            inside*=1.-.269*stripe;
            inside*=lerp(((float3)(1.)),float3(1.073,1.024,.974),fade*sat(-n.x)*sweep);
            inside+=rays*lerp(1.976,.564,evening)*lerp(.736,1.,stops);
            inside+=occ*al*float3(1.,.826,.549)*lit_pane*stops*key_facing*.688;
            
            
            float3 wick0=float3(-.487,.719,-.761)-p;
            float3 wick1=float3(-.926,.701,1.033)-p;
            float candle0=(.167+.833*lobe(n,wick0))/(.176+6.817*dot(wick0,wick0));
            candle0+=(.136+.864*lobe(n,wick1))/(.161+7.672*dot(wick1,wick1));
            float shadow0=sat(dot(n,normalize(float3(.169,.153,-.967)))+.189);
            float roll=rp_square(1.-sat(dot(n,v)));
            float window0=exp2(-.477*sq(p.x+.31)-.291*sq(p.z+2.605));
            inside+=occ*evening*lamp*al*float3(1.,.634,.369)*candle0*.292;
            inside+=occ*(al+.056*roll)*float3(.057,.148,.272)*window0*shadow0*(.147+.853*evening);
            inside*=lerp(1.,rp_m.cavity,.31);
        }
        result=lerp(inside*ao,result,front);
    }
    ALBEDO=result;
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
    if(!(tag==18||tag==19||tag==22))o.clipPos=float4(2.,2.,2.,1.);
    return o;
}
            ENDCG
        }
    }
    Fallback Off
}
