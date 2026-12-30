// Built from House/Exterior/alabaster.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Exterior_alabaster_fabric0_s115"
{
    Properties
    {
        [NoScaleOffset] _WI_calcite ("calcite", 2D) = "white" {}
        [NoScaleOffset] _WI_datum ("datum", 2D) = "white" {}
        [NoScaleOffset] _WI_caen ("caen", 2D) = "white" {}
        [NoScaleOffset] _WI_scales ("scales", 2D) = "white" {}
        [NoScaleOffset] _WI_cobalt ("cobalt", 2D) = "white" {}
        [NoScaleOffset] _WI_motif ("motif", 2D) = "white" {}
        [NoScaleOffset] _WI_fire ("fire", 2D) = "white" {}
        [NoScaleOffset] _WI_rain ("rain", 2D) = "white" {}
        [NoScaleOffset] _WI_carve ("carve", 2D) = "white" {}
        [NoScaleOffset] _WI_lattice ("lattice", 2D) = "white" {}
        [NoScaleOffset] _WI_stone_wash ("stone_wash", 2D) = "white" {}
        [HideInInspector] _WI_local_lamps_0 ("local_lamps 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_1 ("local_lamps 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_2 ("local_lamps 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_3 ("local_lamps 3", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_4 ("local_lamps 4", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_5 ("local_lamps 5", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_6 ("local_lamps 6", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_7 ("local_lamps 7", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_8 ("local_lamps 8", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_9 ("local_lamps 9", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_10 ("local_lamps 10", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_11 ("local_lamps 11", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_12 ("local_lamps 12", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_13 ("local_lamps 13", Vector) = (0,0,0,0)
        [HideInInspector] _WI_local_lamps_14 ("local_lamps 14", Vector) = (0,0,0,0)
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        _WI_span_mix ("span_mix", Float) = 0.0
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
        [HideInInspector] _WI_span_stage ("Windows facade page", Float) = 0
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
#include "../Coordinates.cginc"
Texture2D _WI_calcite;
Texture2D _WI_datum;
Texture2D _WI_caen;
Texture2D _WI_scales;
Texture2D _WI_cobalt;
Texture2D _WI_motif;
Texture2D _WI_fire;
Texture2D _WI_rain;
Texture2D _WI_carve;
Texture2D _WI_lattice;
Texture2D _WI_stone_wash;
float4 _WI_local_lamps_0,_WI_local_lamps_1,_WI_local_lamps_2,_WI_local_lamps_3,_WI_local_lamps_4,_WI_local_lamps_5,_WI_local_lamps_6,_WI_local_lamps_7,_WI_local_lamps_8,_WI_local_lamps_9,_WI_local_lamps_10,_WI_local_lamps_11,_WI_local_lamps_12,_WI_local_lamps_13,_WI_local_lamps_14;
static const float3 wiArray_local_lamps[15]={(float3)_WI_local_lamps_0,(float3)_WI_local_lamps_1,(float3)_WI_local_lamps_2,(float3)_WI_local_lamps_3,(float3)_WI_local_lamps_4,(float3)_WI_local_lamps_5,(float3)_WI_local_lamps_6,(float3)_WI_local_lamps_7,(float3)_WI_local_lamps_8,(float3)_WI_local_lamps_9,(float3)_WI_local_lamps_10,(float3)_WI_local_lamps_11,(float3)_WI_local_lamps_12,(float3)_WI_local_lamps_13,(float3)_WI_local_lamps_14};
Texture2D _WI_plate;
float _WI_span_mix;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_model;
static float3 wig_d;
static float wig_wet;
static float wig_masonry_sky;
static float wig_umbra;
#include "../Masonry.cginc"


static const int fabric=0;

static const float3 keyx=float3(.88619537,.40919823,.21728916);
static const float3 keyy=float3(0.,-.46899126,.88320281);
static const float3 keyz=float3(-.46331174,.78269024,.41561788);

float quarry(float3 wiGL_point,float3 normal){
    float angle=dot(normal,keyz);
    float3 q=wiGL_point+normal*.010;
    float2 px=(float2(dot(q,keyx),dot(q,keyy))+float2(55.,33.))*68.-.5;
    if(px.x<2.||px.x>8061.||px.y<2.||px.y>4093.)return 1.;
    
    
    float2 centre=floor(px+.5);
    float2 sub=centre-px;
    float z=dot(q,keyz)+.0066;
    float2 grad=-float2(dot(normal,keyx),dot(normal,keyy))/(max(.21,angle)*68.);
    float lightness=0.;
    float sumw=0.;
    for(int i=-1;i<=1;i++){
        for(int j=-1;j<=1;j++){
            int2 k=int2(i,j);
            float2 d0=((float2)(k))+sub;
            float2 bits=_WI_plate.Load(int3(((int2)(centre))+k,0)).rg;
            float depth=dot(bits,float2(102.,.3984375))-51.2;
            float2 g=((float2)(1.51))-abs(d0);
            float w=g.x*g.y;
            
            
            float pen=depth < -51.199 ? 1. : smoothstep(-.0029,.0029,z+dot(grad,d0)-depth);
            lightness+=w*pen;
            sumw+=w;
        }
    }
    return lightness/sumw;
}

void WI_GVertex(){
    if(WI_SpanBlend>.0){
        float2 chart=CUSTOM1.xy;
        float3 direction=float3(chart,1.-abs(chart.x)-abs(chart.y));
        direction.xy+=float2(chart.x<0.?1.:-1.,chart.y<0.?1.:-1.)*max(.0,-direction.z);
        VERTEX=lerp(VERTEX,CUSTOM0.xyz,WI_SpanBlend);
        float3 arc=lerp(NORMAL,normalize(direction),WI_SpanBlend);
        NORMAL=dot(arc,arc)>.0001?normalize(arc):NORMAL;
        COLOR=lerp(COLOR,CUSTOM2,WI_SpanBlend);
        UV=lerp(UV,CUSTOM1.zw,WI_SpanBlend);
    }
    wig_model=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_d=WI_Mul(MODEL_NORMAL_MATRIX,NORMAL);
}
float sat(float a){return clamp(a,0.,1.);}
float fres(float q){return q*q*(.34+.66*q*q);}

float lamp_light(int i,float3 p,float3 n){
    float3 u=wiArray_local_lamps[i]-p;
    float q=dot(u,u);
    float NL=sat(.217+dot(n,u)*rsqrt(max(.002,q)));
    float fall=sat(1.-q/19.63);
    if(i>=10){
        fall=sat(1.-q/48.2);
        float radial=dot(u.xz,u.xz);
        float spread=sat(1.-radial/12.6);
        float lobe=(1.-smoothstep(5.884,6.26,p.y))*lerp(.376,1.,spread);
        return NL*fall*fall*lobe*(1.93/(q+1.287)+.082*spread);
    }
    
    
    if(i<2){
        float3 ledge=normalize(u+float3(.0,.0009,.0));
        float side=rp_square(ledge.y);
        float hood=smoothstep(-.782,-.19,ledge.y);
        float twice=rp_square(1.-smoothstep(.13,26.933,q));
        float cone=.281+.47*hood+.818*side;
        return (.071+.929*NL)*twice*cone*(1.095/(q+.542)+.079/(1.+.166*q));
    }
    if(i==2)fall*=1.-smoothstep(9.323,9.75,p.z);
    return NL*fall*fall*(.797/(q+.362));
}
void WI_GFragment(){
    float3 p=wig_model;
    float3 n=normalize(wig_d);
    float3 view_world=normalize(CAMERA_POSITION_WORLD-p);
    float edge=1.-sat(dot(n,view_world));
    float3 refl=reflect(-view_world,n);
    float3 value=pow(max(COLOR.rgb,((float3)(.0001))),((float3)(2.2)));
    float km=length(VERTEX);
    float h=WI_GetNight();
    
    
    float porch=smoothstep(3.69,5.42,p.z)*(1.-smoothstep(28.14,42.1,abs(p.x+.3)));
    float3 ambient=lerp(float3(.161,.222,.371),float3(.033,.056,.14),h);
    ambient+=h*porch*float3(.004,.013,.029);
    float moon_face=smoothstep(-.23,.713,dot(n,normalize(float3(-.88,.512,.312))));
    ambient+=h*float3(.041,.084,.164)*moon_face*(.38+.62*smoothstep(.41,10.7,p.y));
    float upper=.793+.391*n.y;
    float pale=1.-smoothstep(.02,.58,dot(n,keyz));
    float open_sky=smoothstep(-.336,.911,n.y);
    ambient+=float3(.067,.106,.204)*open_sky*(1.-.76*h);
    ambient*=lerp(((float3)(1.)),float3(.863,.964,1.11),pale);
    
    
    
    bool dressed=fabric<=3||fabric==11;
    bool roof=fabric==2||fabric==3;
    float loft=smoothstep(9.,21.,p.y);
    float focus=1.-smoothstep(4.8,28.,km);
    float slope=smoothstep(.13,.91,n.y);
    float frontage=porch*(1.-.419*loft)*(1.-.275*slope);
    float ao=COLOR.a;
    
    
    
    float stone=rp_luma(COLOR.rgb);
    float joint=smoothstep(.124,.389,stone);
    float course=1.-smoothstep(.034,.124,p.y);
    float age=clamp((stone-.537)*.846,-.193,.136);
    float3 finish_tone=lerp(float3(.659,.627,.577),float3(.641,.607,.562),course);
    finish_tone*=1.+age;
    finish_tone+=clamp((COLOR.rgb-((float3)(stone)))*float3(.201,.193,.213),((float3)(-.03)),((float3)(.033)));
    value=pow(lerp(float3(.304,.291,.279),finish_tone,joint),((float3)(2.2)));
    
    
    float2 ward=float2(-12.923-p.z,p.x+43.382);
    float2 cloud=float2(ward.x+.733*ward.y,.811*p.y-.661*ward.y);
    float2 vein=float2(ward.x-.866*ward.y,p.y+.646*ward.y);
    float3 powder=_WI_lattice.Sample(WI_trilinear_repeat_aniso4_sampler,cloud*.822).rgb;
    float3 fauve=_WI_stone_wash.Sample(WI_trilinear_repeat_sampler,vein*2.776).rgb;
    float grain_pits=smoothstep(.556,.746,powder.g*.611+fauve.r*.197+powder.b*.277);
    float inclusion=.313*(powder.r-.38)+.276*(fauve.g-.489)-.221*grain_pits;
    value*=float3(1.071,1.049,1.028)*(1.+inclusion*lerp(.531,.884,focus));
    float carved=_WI_carve.Sample(WI_trilinear_clamp_sampler,UV2).r;
    ao=lerp(1.,carved,step(.00012,min(UV2.x,UV2.y)));
    ao=clamp(.091+.841*ao,.13,.985);
    float exposure=ao;
    ao=lerp(.326,.451,float(dressed))+(dressed?.549:.674)*ao;
    if(fabric==6||fabric==7||fabric==12||fabric==14||fabric>=18)ao=.853;
    float rough=.826;
    float sheen=.046;
    float3 radiance=((float3)(0.));
    float2 uv=UV*float2(1.,-1.);
    float4 r=_WI_calcite.Sample(WI_trilinear_repeat_aniso4_sampler,uv*.178)-.50;
    float4 grain=_WI_calcite.Sample(WI_trilinear_repeat_aniso4_sampler,uv*float2(.458,.473)+float2(.033,.211))-.50;
    float4 broader=_WI_calcite.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.x+p.z*.217,p.z*.89-p.x*.451-p.y*.83)*.051)-.5;
    float lichen=smoothstep(.115,.444,broader.a+.42*broader.r+.7*r.a+.46*grain.g);
    float fall=1.-smoothstep(.0,1.28,p.y+.63*r.g+.24*grain.b);
    float height=.5;
    if(fabric<=1||fabric==11||fabric==16){
        
        value*=1.+r.r*.146+r.g*.181+r.b*.072+grain.g*(.033+.075*focus)+.212*broader.a;
        value*=lerp(float3(.933,.962,.981),float3(1.037,1.002,.968),sat(.52+broader.r+r.a*.44));
        if(fabric==1||fabric==11){
            float4 t=_WI_caen.Sample(WI_trilinear_repeat_aniso4_sampler,uv/(fabric==11?8.48:5.76));
            
            
            float mortar=1.-smoothstep(.158,.508,t.r);
            float coat=lerp(.816,1.148,focus);
            float limestone=max(.156,lerp(1.,t.r*1.68,coat));
            value*=limestone*(1.-.132*mortar);
            value*=lerp(float3(.906,.949,1.058),float3(1.085,1.021,.944),t.g);
            float ridge=smoothstep(.48,.735,t.a)-.36;
            value*=1.+ridge*(.032+.047*focus);
            height=t.a-.5;
            lichen+=t.b*.617;
        }
        if(fabric==16){
            float2 k=frac(uv*float2(1.47,.391));
            float2 fd=fwidth(uv);
            float2 a=1.-smoothstep(((float2)(.004)),float2(.024,.013)+fd*.32,abs(k-.5));
            value*=1.-.316*max(a.x,a.y)*sat(1.-dot(fd,((float2)(2.01))));
            rough=.495;
            sheen=.21;
        }
        value=lerp(value,value*float3(.471,.633,.382),sat(lichen*.493+fall*.39));
        value*=1.-.121*fall;
        
        
        float2 wall_uv=float2((p.x+p.z)*.321,p.y*.092);
        float4 wash=_WI_calcite.Sample(WI_trilinear_repeat_aniso4_sampler,wall_uv)-.5;
        float zone=1.-abs(n.y);
        float run=smoothstep(-.051,.356,wash.a+.43*wash.r+.424*r.a+.57*grain.g+.173*fall);
        float pocket=sat(.913-.958*exposure+.26*run);
        float level=1.-smoothstep(.0,1.12,min(abs(p.y-6.01),abs(p.y-11.648)));
        float stain=sat((pocket+.251*level+.145)*(.123+.871*run))*.734*zone;
        value*=lerp(float3(.967,.979,.982),float3(.441,.572,.421),stain);
        value*=lerp(float3(.963,.988,.982),float3(.811,.857,.84),zone*(.366+.359*run));
    }else if(fabric==2||fabric==3){
        float4 tiles=_WI_scales.Sample(WI_trilinear_repeat_aniso4_sampler,uv/float2(3.38,3.59));
        value*=max(.117,lerp(1.,tiles.r*1.695,.763+.187*focus));
        value=lerp(value,((float3)(dot(value,float3(.29,.46,.25)))),.205);
        if(fabric==2)value=lerp(value,((float3)(dot(value,float3(.34,.45,.21)))),.457)*.836;
        value*=float3(.926+tiles.g*.18,.966+tiles.b*.087,1.126-.21*tiles.g);
        value*=1.+broader.r*.266+grain.r*.065+r.g*.149;
        value=lerp(value,float3(.121,.154,.091),lichen*.233);
        value*=float3(.938,.975,1.02)*(.96+.204*broader.g);
        height=tiles.a;
        value*=.907+.148*smoothstep(.253,.711,tiles.a)+.061*smoothstep(.392,.584,tiles.g);
        rough=.703;
        sheen=.115;
    }else if(fabric==4||fabric==5||fabric==13){
        value*=1.+r.g*.218+grain.g*.351+grain.r*.127+broader.r*.153;
        rough=fabric==5?.316:.462;
        sheen=fabric==5?.911:.427;
        float gloss=pow(sat(refl.y*.73+.277),4.);
        radiance+=lerp(float3(.053,.073,.122),float3(.011,.023,.048),h)*gloss;
        value=lerp(value,value*float3(.462,.915,.754),sat((grain.a+r.a)*1.371)*(fabric==5?.48:.145));
    }else if(fabric==6||fabric==7||fabric==12||fabric==14||fabric>=18){
        float2 gc=float2(UV.x,1.-UV.y);
        float3 glass=_WI_cobalt.Sample(WI_trilinear_clamp_aniso4_sampler,gc).rgb;
        if(fabric==18){
            glass=_WI_fire.Sample(WI_trilinear_clamp_aniso4_sampler,UV+.002*r.rg).rgb;
            glass*=float3(.73,.64,.741);
        }
        if(fabric==19){
            glass=_WI_motif.Sample(WI_trilinear_repeat_aniso4_sampler,UV+.0031*r.gb).rgb;
            glass*=float3(.873,.641,.845);
            gc.y=.557+.149*grain.r;
        }
        if(fabric==7){glass=lerp(glass,glass.bgr,.515)*float3(.705,1.163,1.231);}
        if(fabric==12)glass=_WI_cobalt.Sample(WI_trilinear_clamp_aniso4_sampler,float2(gc.x,.219+gc.y*.372)).rgb;
        if(fabric==14||fabric==20){
            float2 piece=float2(gc.x*2.,gc.y*3.);
            float2 patch=abs(frac(piece)-.5);
            float led=.37+.63*smoothstep(.011,.039,.5-max(patch.x,patch.y));
            glass*=.0;
            glass=value*led*(.424+.372*gc.y+.173*grain.r);
        }
        float sky=smoothstep(-.234,.379,refl.y+grain.g*.093);
        float window= .44+.56*step(.22,frac(dot(floor(float2(p.x+p.z,p.y*.25)),float2(.273,.787))));
        float3 bounce=lerp(float3(.132,.187,.361),float3(.033,.047,.088),h)*sky;
        float3 warm=float3(1.,.614,.214);
        float ly=sat(.123+gc.y*.647+.317*r.r);
        radiance=glass*lerp(.314+ly*.248,1.045+ly*.62,h)*lerp(((float3)(1.)),warm*1.61,h*.319*window);
        if(fabric==14||fabric==20){
            radiance+=h*glass.r*warm*window*2.88*(1.21-ly);
            radiance*=.925;
        }
        radiance+=bounce*(.181+.693*fres(edge))*(.983+.149*grain.g);
        float2 sheet=refl.xz/(.781+abs(refl.y)*.807);
        float3 wisps=_WI_rain.Sample(WI_trilinear_repeat_sampler,sheet*1.043+.013*r.gb).rgb;
        float white=smoothstep(.54,.784,dot(wisps,float3(.381,.282,.337))+.051*grain.g);
        float blot=smoothstep(-.34,.48,refl.y+grain.r*.16);
        float3 cl=lerp(float3(.152,.314,.529),float3(.847,.943,1.086),white)*lerp(1.,.119,h);
        radiance+=cl*blot*(.015+.066*fres(edge));
        if(fabric==14||fabric==20){
            float coach=float(fabric==20);
            float2 profile=float2(p.x+p.z*.79,p.y);
            float2 bent=profile*.314+view_world.xz*.064;
            float ferns=dot(_WI_rain.Sample(WI_trilinear_repeat_sampler,bent).rgb,float3(.5,.25,.25))+.126*grain.g;
            float bush=smoothstep(.397,.615,ferns+.38-.398*gc.y);
            float lantern=1.-smoothstep(.0,.419,abs(.5-gc.x));
            float wall=lerp(.61,1.,coach);
            float3 veil=lerp(float3(.186,.292,.357),float3(.357,.485,.451),coach)*sat(gc.y+.24);
            radiance+=veil*lerp(.411,1.476,blot)*wall*(1.-h);
            radiance+=cl*(.082+.213*blot+.283*fres(edge))*wall;
            radiance*=1.-bush*(.472-.174*gc.y);
            if(fabric==14)radiance*=lerp(.437,.839,h);
            radiance+=lerp(float3(.053,.055,.023),float3(.537,.303,.116),h)*coach*lantern*(.44+gc.y)*.407;
        }
        if(fabric!=14&&fabric!=20){
            float hot=1.-h;
            float weather=1.+.24*broader.a+.097*grain.b;
            radiance*=lerp(1.,(fabric==18?.704:.476)*weather,hot);
        }
        radiance=lerp(radiance,radiance*lerp(float3(.701,.747,.739),float3(.012,.018,.036),h)+float3(.003,.006,.013)*h,porch);
        value=glass*lerp(.076,.103,h)*(1.-.51*h*porch);
        rough=.268;
        sheen=.438;
        ao=max(.65,ao);
    }else if(fabric==8){
        float lamp_panel=smoothstep(.082,.612,rp_luma(value));
        float3 core=float3(1.,.697,.328)*sqrt(max(value,((float3)(.0))));
        radiance=lerp(value*1.621*(1.-porch*.638),lerp(core*2.974,value*4.089,1.-porch),h)*(.55+.45*lamp_panel);
    }else if(fabric==9){
        float4 fiber=_WI_calcite.Sample(WI_trilinear_repeat_aniso4_sampler,uv*float2(1.68,.335))-.5;
        float4 heart=rp_field(13,float2(p.y*.461,(p.x*.896+p.z*.652)*1.324));
        float grain_luster=smoothstep(.061,.648,heart.a-.36*heart.b);
        value*=1.+float3(.243,.161,.121)*heart.a;
        value+=value*float3(.135,.061,.032)*grain_luster*(1.-.533*h);
        value*=1.+r.r*.206+grain.b*.389+fiber.b*(.149+.149*focus);
        value*=.851+.132*smoothstep(.0,1.065,p.y);
        value*=lerp(((float3)(1.)),float3(.649,.992,1.276),porch);
        float daybreak=.73+.43*smoothstep(-1.2,1.7,p.y)+.31*grain.b+.42*fiber.b;
        radiance+=porch*h*daybreak*float3(.006,.009,.021);
        rough=.614;sheen=.099;
    }else if(fabric==10){
        float nerve=1.-smoothstep(.015,.088,abs(uv.x-.49));
        float rim=1.-smoothstep(.02,.27,uv.x);
        value*=.985+r.a*.288+.288*grain.b+.133*nerve+.096*rim;
        value*=lerp(float3(.791,.826,.772),float3(1.151,1.087,.932),sat(-uv.y));
        if(!FRONT_FACING)NORMAL=-NORMAL;
        rough=.791;sheen=.077;
        value*=float3(.613,.754,.736);
        radiance+=value*float3(.102,.126,.096)*(1.-.867*h);
    }else if(fabric==15){
        value*=1.187+.57*r.r+.57*broader.g;
    }else if(fabric==17){
        float2 map=(p.xz+float2(62.,33.))/float2(128.,64.);
        float3 contacts=_WI_datum.Sample(WI_trilinear_clamp_sampler,map).rgb;
        float site=clamp(dot(contacts,float3(.63,.26,.11)),0.,1.);
        float distal=smoothstep(1.,12.,length(max(((float2)(0.)),abs(p.xz-float2(2.,-1.))-float2(56.,29.))));
        site=lerp(site,1.,distal);
        float deck_distance=length((p.xz-float2(1.27,-1.9))*float2(.658,1.));
        float paper=smoothstep(20.,83.,deck_distance);
        value=lerp(float3(.293,.333,.368),float3(.223,.265,.301),1.-site);
        value+=float3(.116,.143,.172)*paper;
        radiance+=float3(.037,.048,.054)*paper*(1.-h);
        ao=.106+.894*pow(site,1.673);
        upper=.961;
        float faraway=smoothstep(69.,204.,length(p.xz));
        value*=1.-faraway;
        sheen*=1.-faraway;
        radiance+=lerp(float3(.654,.865,1.062),float3(.026,.064,.162),h)*faraway*site;
    }
    if(fabric==1||fabric==2||fabric==3||fabric==11){
        
        float3 sigmaX=ddx(VERTEX),sigmaY=ddy(VERTEX);
        float3 r1=cross(sigmaY,NORMAL),r2=cross(NORMAL,sigmaX);
        float det=dot(sigmaX,r1);
        float3 g=sign(det)*(ddx(height)*r1+ddy(height)*r2);
        float gain=(roof?.0068:.0077)*(1.-smoothstep(6.,44.,km));
        NORMAL=normalize(NORMAL-g*gain/max(abs(det),.000001));
    }
    int profile=RP_STONE;
    bool pane=fabric==6||fabric==12||fabric==14||fabric>=18;
    if(fabric==1)profile=RP_STONE;
    if(fabric==2||fabric==3)profile=RP_SLATE;
    if(fabric==4||fabric==13||fabric==16)profile=RP_IRON;
    if(fabric==5)profile=RP_BRASS;
    if(pane)profile=RP_GLASS;
    if(fabric==7)profile=RP_LIME;
    if(fabric==9)profile=RP_STAVE;
    if(fabric==10)profile=RP_LEAF;
    float3 surface_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    
    
    
    RPSurface finish;
    if(dressed){
        float4 f=rp_finish[profile];
        float pit=max(.0,-.29*height+.317*grain.a-.21*r.g-.05);
        float3 wash_n=float3(r.x*.081+grain.z*.054,grain.r*.061,r.y*.073-grain.x*.058);
        finish.normal=normalize(surface_n+(wash_n-surface_n*dot(wash_n,surface_n))*(.42+.58*focus));
        finish.rough=clamp(f.x+pit*.24-.117*r.a-.066*grain.g,.39,.96);
        finish.cavity=1.-pit*.237;
        finish.fleck=.732*r.a+.268*grain.y;
        finish.colour=value*(1.+finish.fleck*float3(.181,.151,.125));
        finish.coat=.0;
        finish.nap=.0;
        finish.metal=.0;
    }else{
        finish=rp_surface(value,p,surface_n,profile);
    }
    if(fabric!=8&&fabric!=15&&fabric!=17){
        bool fittings=fabric==4||fabric==5||fabric==13;
        if(fittings){
            finish.colour=lerp(value,finish.colour,fabric==5?.601:.481);
            finish.rough=lerp(rough,finish.rough,.518)+.047*(1.-sat(finish.fleck));
        }
        if(dressed||fabric==9||fabric==10){
            
            
            float coat=dressed?.312+.268*focus:.511+.241*focus;
            finish.colour=lerp(value,finish.colour,coat);
            finish.normal=normalize(lerp(surface_n,finish.normal,coat));
            finish.cavity=lerp(1.,finish.cavity,.473+.332*focus);
            finish.rough=lerp(rough,finish.rough,.719);
        }
        value=finish.colour;
        ao*=finish.cavity;
        rough=lerp(rough,finish.rough,.689);
        NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),finish.normal));
        float collector=pane?.426:.773;
        if(fittings){
            float rim=pow(1.-sat(dot(finish.normal,view_world)),3.);
            collector=(fabric==5?.321:.267)+.352*rim;
        }else if(fabric==9)collector=.438;
        if(dressed)collector*=.58;
        float3 return_light=rp_ibl(finish,0,p,view_world,ao,.536,collector);
        if(pane){
            
            float glass=smoothstep(.009,.079,rp_luma(value)+rp_luma(radiance)*.69);
            return_light*=.132+.868*glass;
            radiance+=value*glass*float3(.138,.177,.243)*(.83+.17*h);
            
            
            float vitreous=smoothstep(.00076,.015,rp_luma(value));
            radiance+=value*float3(.912,.684,.667)*vitreous*porch*h*(1.02+.359*edge);
        }
        if(fabric==9||fabric==5){
            float facing=sat(dot(finish.normal,view_world));
            return_light+=float3(1.,.571,.269)*pow(1.-facing,3.)*(fabric==5?.117:.018)*(.44+.56*ao);
        }
        if(dressed)return_light*=lerp(.872,.778,h);
        radiance+=return_light;
    }
    
    
    float key_gain=dressed?lerp(.674,.307,frontage):lerp(.832,.549,frontage);
    if(roof)key_gain=lerp(.741,.511,frontage);
    if(fabric==9)key_gain=lerp(.853,.545,frontage);
    if(fabric==10)key_gain=.578;
    if(fabric==17)key_gain=1.;
    wig_masonry_sky=lerp(key_gain,dressed?.673:1.,h);
    wig_wet=sheen*(dressed?.53:1.);
    wig_umbra=quarry(p,n);
    if(fabric!=17){
        float2 skyshade=rp_sky_shadow(p,n);
        wig_umbra*=rp_cloud(p)*lerp(1.,rp_boughs(p,skyshade),.798);
        ambient*=lerp(1.,rp_canopy_ao(p,p.y),.72);
        float inside=lerp(.463,1.,smoothstep(.031,.77,exposure));
        if(!pane&&fabric!=8&&fabric!=15)ambient*=inside;
        float cool_edge=(1.-wig_umbra)*smoothstep(-.22,.376,n.y);
        ambient+=float3(.011,.021,.038)*cool_edge*(1.-.68*h);
        if(dressed){
            float3 sky_coat=float3(.254,.285,.326)*(.639+.319*open_sky+.166*exposure);
            ambient=lerp(ambient,sky_coat,(.379+.247*frontage)*(1.-h));
            ambient+=float3(.014,.034,.031)*sat(.966-.144*p.y)*(1.-h);
        }
    }
    ROUGHNESS=rough;
    value*=lerp(((float3)(1.)),lerp(float3(.829,.86,.906),float3(.816,.905,.972),h),porch);
    ALBEDO=value*lerp(.48,1.,ao);
    
    
    float3 bounce=float3(.074,.069,.055)*(1.-h*.916)*sat(.592-n.y);
    bounce*=.263+.737*(1.-smoothstep(.04,7.717,p.y));
    float3 fill=value*ao*(ambient*upper+bounce);
    
    
    fill+=value*float3(.029,.021,.011)*(1.-h)*ao*(.37+.63*course);
    float rim0=rp_square(1.-sat(dot(finish.normal,view_world)));
    if(fabric==0||fabric==1||fabric==2||fabric==3||fabric==7||fabric==11){
        float crown=smoothstep(.162,.651,dot(finish.normal,keyz));
        float ledge=rp_clamp(.43+.53*n.y);
        float edge0=rp_square(1.-sat(dot(view_world,n)));
        float chalk=rp_clamp(.61*edge0+.29*rim0+.135*max(.0,finish.fleck));
        fill+=sqrt(max(((float3)(.0)),value))*lerp(float3(.207,.193,.157),float3(.074,.139,.323),h)*crown*chalk*ao*(.223+.777*wig_umbra);
        fill+=float3(.007,.013,.021)*ao*(1.-wig_umbra)*ledge*(1.-.714*h);
    }
    
    
    if(h>.001&&(fabric<=3||fabric==4||fabric==5||fabric==7||fabric==11)){
        float crest=smoothstep(.121,.761,dot(finish.normal,keyz));
        float clear=smoothstep(2.21,8.436,p.y);
        float bevel=rp_clamp(.11+.45*n.y+.681*rim0);
        float3 chalk=float3(.118,.171,.336)*sqrt(max(((float3)(.0)),value));
        fill+=h*(.339+.661*clear)*chalk*crest*(.112+.421*bevel)*(.219+.781*wig_umbra)*ao;
    }
    if(pane){
        float dye_luma=rp_luma(radiance);
        float lit_glass=smoothstep(.012,.104,dye_luma);
        float band0=smoothstep(-.09,.16,refl.y)*(1.-smoothstep(.292,.676,refl.y));
        float3 pane_sky=lerp(float3(.049,.123,.239),float3(.009,.027,.087),h);
        radiance+=pane_sky*(.861*edge+.133)*band0*lit_glass;
        radiance*=1.+lit_glass*(.081+.263*h);
    }
    if(p.y<8.4 && fabric!=8){
        float lum=0.;
        if(p.z>3.5){
            if(abs(p.x+.3)<7.9){
                lum=lamp_light(0,p,n)+lamp_light(1,p,n)+lamp_light(2,p,n);
            }else if(p.x< -9.193 && p.z>12.2){
                lum=lamp_light(3,p,n)+lamp_light(10,p,n)+lamp_light(11,p,n);
            }
        }else if(p.x>5.61 && p.z< -7.91){
            lum=lamp_light(12,p,n)+lamp_light(13,p,n)+lamp_light(14,p,n);
        }else if(p.x< -46.1 && p.z> -23.77){
            lum=lamp_light(4,p,n)+lamp_light(5,p,n);
        }else if(p.z< -20.45 && p.x< -21.54){
            if(p.x< -34.51)lum=lamp_light(6,p,n)+lamp_light(7,p,n);
            else lum=lamp_light(8,p,n)+lamp_light(9,p,n);
        }
        float strength=(.167-porch*.061)+h*(3.381-porch*1.391);
        float3 ochre=float3(1.,.526,.196)*strength*lum*lerp(.617,1.,ao);
        fill+=value*ochre;
        if(fabric==5||fabric==9||fabric==4){
            
            
            float3 toward_lamp=wiArray_local_lamps[p.x<-.3?0:1]-p;
            float pin=max(.0,dot(finish.normal,normalize(view_world+normalize(toward_lamp))));
            float halo=pow(pin,fabric==9?28.:92.)/(1.+dot(toward_lamp,toward_lamp));
            fill+=float3(1.,.617,.271)*halo*(fabric==9?.091:.74)*(.124+.876*h);
        }
    }
    float haze=fabric==17?0.:.057*smoothstep(51.,241.,km);
    if(dressed){
        float veil=smoothstep(13.,85.,km);
        fill+=lerp(float3(.0029,.0047,.0061),float3(.0006,.0011,.0023),h)*veil*(.67+.33*loft);
    }
    EMISSION=fill+radiance*max(.434,ao)+haze*lerp(float3(.473,.582,.744),float3(.068,.115,.236),h);
}
void WI_GLight(){
    float nl=dot(NORMAL,LIGHT);
    float band=smoothstep(-.042,.213,nl);
    float dl=(.148*band+.696*max(.0,nl)+.156*smoothstep(.214,.791,nl));
    float3 key=LIGHT_COLOR*ATTENUATION*wig_umbra*(.31830989*wig_masonry_sky);
    
    
    DIFFUSE_LIGHT+=lerp(((float3)(.834)),ALBEDO,.239)*dl*key;
    float3 halfv=normalize(VIEW+LIGHT);
    float s=pow(max(.0,dot(NORMAL,halfv)),lerp(97.,11.,ROUGHNESS));
    SPECULAR_LIGHT+=key*wig_wet*(.056+.423*s)*band*lerp(float3(.528,.488,.452),ALBEDO,.366);
}

#define WI_CUSTOM_DIRECT
#define WI_UNLIT_AMBIENT
#define WI_SUN_SLOT 2
#define WI_CASTLE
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
    float f2:TEXCOORD7;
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
    WI_PageTargets(i.customA.x);
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=WI_Mul(PROJECTION_MATRIX,float4(o.viewPos,1));
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_model;
    o.f1=wig_d;
    o.f2=wig_wet;
    o.f3=wig_masonry_sky;
    o.f4=wig_umbra;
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
    
    wig_model=i.f0;
    wig_d=i.f1;
    wig_wet=i.f2;
    wig_masonry_sky=i.f3;
    wig_umbra=i.f4;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
