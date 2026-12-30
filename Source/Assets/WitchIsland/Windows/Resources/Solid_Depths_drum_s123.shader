// Built from House/Depths/drum.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "Hidden/WitchIsland/Solid_Depths_drum_s123"
{
    Properties
    {
        [HideInInspector][NoScaleOffset] _WI_WindowDepth ("Gallery footprint", 2D) = "black" {}
        [HideInInspector] _WI_WindowReady ("Gallery validity", Float) = 0
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
        _WI_plates ("plates", Vector) = (0,0,0,0)
        _WI_near_z ("near_z", Vector) = (0,0,0,0)
        _WI_hoist_y ("hoist_y", Float) = 0
        _WI_running ("running", Float) = 0
        [NoScaleOffset] _WI_drive_wall ("drive_wall", 2D) = "black" {}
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
            #pragma multi_compile_local __ WI_GALLERY39 WI_GALLERY39_PARALLEL
#if defined(WI_GALLERY39_PARALLEL)
#define WI_GALLERY39 1
#endif
#if defined(WI_GALLERY39)
#include "Assets/WitchIsland/Art/Shaders/Gallery39.cginc"
#else
#include "Assets/WitchIsland/Art/Shaders/Chroma.cginc"
#endif
#include "Assets/WitchIsland/Art/Shaders/Coordinates.cginc"
Texture2D _WI_grain;
Texture2D _WI_wash;
Texture2D _WI_plate;
Texture3D _WI_cells;
float3 _WI_visitor;
float4 _WI_plates;
float2 _WI_near_z;
float _WI_hoist_y;
float _WI_running;
Texture2D _WI_drive_wall;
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
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    if(m==2||m==3||m==25||m==27){
        metal=m==3?.923:m==25?.882:.624;
        gloss=m==3?.86:m==25?.634:.413;
        float3 oxide=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.337+brush.br*.018).rgb;
        float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.611,1.58)+((float2)(.39))).rgb;
        al*=.604+.422*hue.g+.283*oxide.b+.26*(brush.g-.36)+.264*(scratch.r-.53);
        float rust=upper(.4*oxide.g+.36*scratch.g+.24*hue.g,.186,.349);
        al=lerp(al,al*float3(.51,.797,.822)+float3(.031,.027,.016),rust*.657);
        rough=.44*oxide.g+.36*scratch.g+.2*brush.g;
        gloss*=max(.31,1.+(rough-.5)*1.479);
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
    }else if(m==0||m==1||m==15){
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
    }else if(m==11){
        gloss=.523;
    }else if(m==14){
        al*=.711+.588*brush.g;
    }
#else // Gallery baseline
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
#endif // Gallery variant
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

float dv_lamp(float3 dir,float3 n,float3 eye,float falloff,float gloss){
    float3 h=normalize(dir);
    float df=max(0.,dot(n,h));
    return (.13+.75*df+.29*smoothstep(.19,.83,df)+.42*gloss*glint(n,eye,dir,29.))/(1.+falloff*dot(dir,dir));
}
float3 dv_illumination(float3 q,float3 n,float3 eye,float gloss,float running_energy){
    float3 bronze=float3(.976,.612,.33);
    float3 mist=float3(.589,.68,.89);
    float X0=clamp(floor(q.x/11.)*11.,-33.,22.);
    float z0=(q.z<0.)?-6.563:6.563;
    float e=X0+5.5;
    float p=q.x-e;
    float along=q.z<0.?-17.96:20.77;
    float3 let=float3(.12,.133,.176)*(.886+.266*n.y);
    
    
    float rear=smoothstep(7.,13.,abs(q.z));
    float sector=1.-smoothstep(4.25,5.5,abs(p));
    float centre=exp2(-.021*q.z*q.z);
    float beam=.933+.067*running_energy;
    for(int i=0;i<2;i++){
        float east=i==0?-1.:1.;
        float x=e+5.5*east;
        float ramp=1.-smoothstep(7.413,11.,abs(q.x-x));
        float skip=abs(x+11.)<.01 && q.z>0.?0.:1.;
        float3 ray=float3(x,4.16,z0-sign(z0)*.667)-q;
        float sided=1.-smoothstep(.0,1.36,abs(q.z))*.09;
        float warm=dv_lamp(ray,n,eye,.184,gloss);
        float other=dv_lamp(ray-float3(0.,0.,1.794*z0),n,eye,.184,gloss);
        let+=bronze*1.751*ramp*lerp((warm+other)*.5,warm*skip,smoothstep(0.,3.,abs(q.z)))*sided;
        float3 slot=float3(e+3.4*east,16.749,sign(z0)*clamp(abs(q.z),6.7,13.6))-q;
        let+=float3(.949,.789,.647)*dv_lamp(slot,n,eye,.052,gloss)*(.38+.62*sector)*.926;
        float3 rail=float3(e+2.362*east,5.26,along-sign(z0)*.517)-q;
        let+=bronze*rear*(.43+.57*sector)*dv_lamp(rail,n,eye,.181,gloss)*1.508;
    }
    
    
    float wing=1.-smoothstep(1.56,5.5,abs(p));
    float3 down=float3(.78,7.36-q.y,z0-q.z);
    let+=mist*dv_lamp(down,n,eye,.053,gloss)*(.314+.65*wing)*beam;
    let+=mist*(.046+.089*centre+.041*rear)*(.63+.652*lobe(n,float3(-.66,.73,.37)));
    float3 first=float3(1.43,9.475,-3.719)-q;
    let+=float3(.99,.798,.636)*dv_lamp(first,n,eye,.048,gloss)*.922;
    let+=float3(.822,.625,.456)*(.061+.079*wing)*(.21+.78*smoothstep(.02,2.2,q.y))*(.53+.55*max(n.y,0.));
    let+=float3(.91,.652,.41)*dv_lamp(float3(-11.,7.474,17.27)-q,n,eye,.154,gloss)*1.32;
    return let;
}

float spot(float3 ray,float3 n,float3 v,float f,float gloss){
    float df=lobe(n,ray);
    return (.086+.58*df+.43*smoothstep(.133,.606,df)+.86*gloss*glint(n,v,ray,33.))/(1.+f*power3(ray));
}
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
float4 WI_Lobe4(float3 n,float3 v,float gloss,float3 a,float3 b,float3 c,float3 d,float4 f){
    float4 r2=float4(dot(a,a),dot(b,b),dot(c,c),dot(d,d));
    float3 l0=normalize(a),l1=normalize(b),l2=normalize(c),l3=normalize(d);
    float4 df=saturate(float4(dot(n,l0),dot(n,l1),dot(n,l2),dot(n,l3)));
    float4 gl=saturate(float4(dot(n,normalize(v+l0)),dot(n,normalize(v+l1)),dot(n,normalize(v+l2)),dot(n,normalize(v+l3))));
    return (.086+.58*df+.43*smoothstep(.133,.606,df)+.86*gloss*pow(gl,33.))/(1.+f*r2);
}
#else // Gallery baseline
#endif // Gallery variant
#if defined(WI_GALLERY39) // Gallery light order
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x-41.94,wig_at.y+21.60,wig_at.z+8.99);
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    
    
    
    bool insert=wig_fabric==19;
    bool mark=insert && wig_local.y>6.51;
    bool register_bar=insert && wig_local.y>6.0 && wig_local.y<6.51;
    bool keyway=insert && wig_local.y<.24 && wig_local.y>-.38;
    bool trim=mark || register_bar || keyway;
    bool copper=wig_fabric==3 || trim;
    float works=upper(p.y,17.54,20.63);
    float luma=rp_luma(al);
    if(trim){
        
        
        al=lerp(float3(.093,.067,.049),float3(.294,.195,.113),luma);
        if(register_bar)al=float3(.137,.103,.076)*(.74+.61*luma);
        if(keyway)al*=float3(.83,.896,.967);
        metal=.739;
        gloss=.51;
        g=.533;
    }else if(wig_fabric==3){
        
        
        float hoop=1.-smoothstep(.32,.72,abs(wig_local.y));
        float collar=1.-smoothstep(.27,.83,abs(wig_local.y-6.714));
        float3 aged=lerp(al,((float3)(luma))*float3(1.219,.935,.717),.51);
        aged*=lerp(float3(.77,.73,.717),float3(.512,.554,.608),max(hoop,collar));
        al=lerp(al,aged,works);
        gloss*=1.-.289*works;
        metal*=1.-.088*works;
    }else if(wig_fabric==2 || wig_fabric==25){
        float3 steel=lerp(al,luma*float3(.986,.993,1.018),wig_fabric==2?.172:.353);
        al=lerp(al,steel,works);
    }
    bool rp_body=rp_is_body(wig_fabric)||trim;
    RPSurface rp_m=rp_surface(al,wig_local,n,trim?RP_BRASS:rp_joinery[clamp(wig_fabric,0,31)]);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,trim?3:wig_fabric,metal,wig_fabric==4||wig_fabric==6||wig_fabric==23?.511:.943);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        if(copper)rp_m.rough=clamp(rp_m.rough+works*.112,.0,.91);
        gloss*=1.169-.409*rp_m.rough;
    }
    float d=min(power2(wig_at.xz-float2(_WI_plates.x,_WI_near_z.x))+sq(wig_at.y-_WI_plates.y),power2(wig_at.xz-float2(_WI_plates.z,_WI_near_z.y))+sq(wig_at.y-_WI_plates.w));
    float ao=shadow(wig_at);
    if(p.y<7.216 && p.y> -2.153){
        ao*=soot(p,n,float3(-14.4,-2.11,-7.92),float3(28.8,9.72,16.56),.09);
        ao*=1.-.655*upper(d,14.19,23.022)*upper(p.y,-1.458,-.94);
    }
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        float seat_foot=upper(node.y,.011,.183);
        ao*=.548+.452*smoothstep(.0,.213,node.y+.037)*(1.-.192*seat_foot);
    }
    float deeper=1.-smoothstep(-5.13,-1.66,p.y);
    if(deeper>.00001){
        float cast=1.-smoothstep(.0,.233,abs(wig_local.y));
        ao*=1.-.112*cast*deeper;
    }
    float altar=exp2(-.09*sq(p.x)-.079*sq(p.z)-.165*sq(p.y-1.51));
    float3 lightContribution=0.;
    [branch] if(rp_body)lightContribution=rp_ibl(rp_m,39,wig_at,v,ao,.671,.773)+rp_focus(rp_m,39,wig_at,v,ao)*(.378-.081*altar);
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    float3 basement=0.;
    [branch] if(deeper>.00001)basement=dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running);
#else // Gallery baseline
#endif // Gallery variant
    float3 warm=float3(1.,.591,.321);
    float3 silk=float3(.752,.688,.577);
    float rail=smoothstep(3.8,4.932,abs(p.z));
    
    
    float along=sign(p.x)*(abs(p.x)<5.455?2.941:(abs(p.x)<10.66?8.097:13.245));
    float running_lamp=(.814+.186*sin(TIME*3.25))*_WI_running;
    float ash=upper(p.y,.306,2.416);
    float aisle=smoothstep(.22,6.2,abs(p.z));
    float rear=smoothstep(3.8,6.95,p.z);
    float workbench=exp2(-.32*sq(p.z+7.17)-.134*sq(p.y-2.201));
    float shaft=smoothstep(6.241,8.073,p.y);
    float radius=length(p.xz);
    float centre=upper(radius,1.087,4.721);
    float3 let=float3(.104,.125,.157)*(.793+.296*n.y);
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    float4 glossA=WI_Lobe4(n,v,gloss,
        source-p,
        float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,
        float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,
        float3(p.x,-.386,4.34*sign(p.z))-p,float4(.535,.731,.314,1.104));
    let+=warm*glossA.x*1.432;
    let+=warm*glossA.y*1.165;
    let+=silk*glossA.z*.921;
    let+=warm*glossA.w*(.398+.123*running_lamp);
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    float4 glossB=WI_Lobe4(n,v,gloss,
        float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,
        head,
        float3(.498,2.527,-6.062)-p,
        float3(.071,2.649,7.033)-p,float4(1.26,.138,.263,.591));
    let+=warm*glossB.x*.878;
    let+=float3(.861,.823,.78)*glossB.y*(.316+1.352*crown);
    let+=cold*glossB.z*1.352;
    let+=cold*glossB.w*.53;
#else // Gallery baseline
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    let+=warm*spot(source-p,n,v,.535,gloss)*1.432;
    let+=warm*spot(float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,n,v,.731,gloss)*1.165;
    
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    let+=silk*spot(float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,n,v,.314,gloss)*.921;
    let+=warm*spot(float3(p.x,-.386,4.34*sign(p.z))-p,n,v,1.104,gloss)*(.398+.123*running_lamp);
    let+=warm*spot(float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,n,v,1.26,gloss)*.878;
    
    
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    let+=float3(.861,.823,.78)*spot(head,n,v,.138,gloss)*(.316+1.352*crown);
    let+=cold*spot(float3(.498,2.527,-6.062)-p,n,v,.263,gloss)*1.352;
    let+=cold*spot(float3(.071,2.649,7.033)-p,n,v,.591,gloss)*.53;
#endif // Gallery variant
    let+=float3(.988,.725,.477)*workbench*(.058+.146*sat(n.z));
    
    float wheel=exp2(-.619*sq(min(abs(abs(p.x)-5.319),abs(abs(p.x)-10.985)))-.361*sq(p.y-2.893));
    float backplate=rear*wheel;
    float brass_face=backplate*(copper?1.:0.);
    float piston=backplate*(wig_fabric==25?1.:0.);
    
    float3 bevel=normalize(float3(.487*sign(p.x),.67,-.75));
    float angle=sat(dot(n,bevel));
    float2 mounting=float2((p.x+14.)/28.,p.y/7.);
    float2 du=ddx(mounting),dv=ddy(mounting);
    float casting=0.;
    if(wig_fabric==5 && p.z>7.876 && abs(n.z)>.84){
        casting=_WI_drive_wall.SampleGrad(WI_trilinear_clamp_aniso4_sampler,mounting,du,dv).r;
        casting*=upper(p.y,6.71,6.998)*smoothstep(.01,.196,p.y);
    }
    let+=float3(.816,.61,.397)*backplate*(.074+.29*sat(-.431*n.x-.793*n.z+.416*n.y));
    let+=float3(.913,.636,.329)*brass_face*(.142+.54*angle);
    let+=float3(.741,.735,.664)*piston*(.051+.319*angle);
    let+=float3(.487,.588,.761)*rear*(.069+.045*sat(n.x))*(.21+wheel);
    let*=1.-.301*rear*smoothstep(3.73,6.08,p.y);
    float well=smoothstep(5.92,7.328,p.y);
    float turn=(p.x+.39*p.z)/max(.061,radius);
    let+=float3(.557,.466,.379)*well*(.123+.183*turn*turn)*upper(p.y,8.04,16.55);
    let+=float3(.158,.179,.235)*shaft*(.56+.227*n.y);
    let+=float3(.116,.033,.012)*running_lamp*ash;
    
    let+=cold*(.029+.052*sat(n.y))*ash*(.31+.69*upper(abs(p.z),2.931,4.885));
    float high=smoothstep(18.62,21.753,p.y);
    float3 sky=lerp(float3(.736,.552,.567),float3(.178,.174,.387),WI_GetNight());
    let=lerp(let,sky*(.83+.296*n.y+.345*lobe(n,float3(-.429,.532,.647))),high);
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        let+=float3(.28,.263,.347)*spot(float3(.746,2.059,-.791)-node,n,v,.93,gloss);
    }
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    if(deeper>.00001)let=lerp(let,basement,deeper);
#else // Gallery baseline
    if(deeper>.00001){
        let=lerp(let,dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running),deeper);
    }
#endif // Gallery variant
    silk=lerp(silk,float3(.456,.746,.873),high);
    warm=lerp(warm,float3(1.,.561,.247),high);
    float3 result=(al*let+gleam(n,v,al,metal,gloss,g,let))*ao;
    bool signal=insert && wig_local.z< -6.5 && wig_local.y>1.23 && wig_local.y<1.37;
    bool lamp=insert && !trim && !signal;
    bool glass=wig_fabric==21;
    if(glass){
        
        
        float axial=abs(wig_local.z-clamp(round(wig_local.z/2.818),-1.,1.)*2.818);
        float aperture=upper(axial,.434,.49);
        float bridge=smoothstep(.018,.031,abs(axial-.243));
        float arc=1.-.67*smoothstep(.0,.494,axial);
        float face=.374+.626*sat(-n.y);
        float3 opal=float3(.662,.496,.317)*face*arc*(abs(wig_local.z)<1.464?1.:.63);
        result=lerp(float3(.082,.06,.046)*let*ao,opal,aperture*bridge);
    }else if(lamp){
        
        float tube=wig_local.z>6.70?abs(wig_local.y-2.451):abs(wig_local.y-2.534);
        float upright=float((wig_local.z>6.7&&wig_local.y>1.8&&wig_local.y<3.134)||(wig_local.z< -6.5&&wig_local.y>1.91&&wig_local.y<3.121));
        float insert0=upper(tube,.391,.477)*smoothstep(.018,.029,abs(tube-.261));
        
        
        float ruler=abs(abs(wig_local.x)-5.117);
        ruler=min(ruler,abs(abs(wig_local.x)-10.903));
        float length0=.921;
        if(abs(wig_local.x)>13.71){
            ruler=abs(wig_local.z-clamp(round(wig_local.z/5.921),-1.,1.)*5.921);
            length0=.54;
        }else if(wig_local.y<.0){
            float slot=min(abs(wig_local.x),min(abs(abs(wig_local.x)-5.14),abs(abs(wig_local.x)-10.63)));
            ruler=abs(wig_local.z)>5.?min(abs(wig_local.x-5.484),abs(wig_local.x-7.793)):slot;
            length0=.464;
        }
        float beam=ruler/length0;
        float clamps=upper(beam,.706,.793)*smoothstep(.032,.067,abs(beam-.442));
        insert0=lerp(clamps,insert0,upright);
        float fall=lerp(.549-.328*smoothstep(.04,.84,beam),1.04*upper(tube,.0,.653),upright);
        float3 glass0=float3(1.28,.749,.346)*(.561+.439*abs(dot(n,v)))*fall;
        result=lerp(float3(.132,.088,.054)*let*ao,glass0,insert0);
    }else if(signal){
        result=al*(1.121+running_lamp*.393);
    }
    if(wig_fabric==22)result+=.172*al;
    if(wig_fabric==8)result+=float3(.054,.008,.012)*pow(1.-sat(dot(n,v)),2.);
    if(rp_body){
        float brass=metal*(.23+.77*gloss);
        float shoulder=exp2(-.667*sq(abs(p.x)-5.21)-.611*sq(abs(p.z)-6.984)-.647*sq(p.y-2.961));
        float mantle=exp2(-.682*sq(abs(p.z)-6.78)-.231*sq(p.y-3.974));
        
        float body=copper?.44:(metal>.52?.717:.872);
        float soft=lerp(1.,body,works);
        result=result*float3(.887,.911,.953)+(lightContribution)*soft;
        
        
        float side=pow(sat(dot(n,normalize(v+normalize(head)))),10.);
        float cool=pow(sat(dot(n,normalize(v+normalize(source-p)))),14.);
        result+=ao*metal*works*(float3(.073,.062,.048)*side*(.35+.65*crown)+cold*.069*cool*(.581+.419*aisle));
        result+=ao*al*(cold*.081)*centre*(.36+.64*sat(n.z+.47));
        float3 rail_key=float3(bed,5.864,0.);
        float line_key=rp_linear_lamp(v,n,rail_key-p,float3(0.,0.,1.),1.025,rp_m.rough);
        float satin=rp_linear_lamp(v,n,float3(along,2.368,6.739*sign(p.z))-p,float3(.0,1.,.0),.642,rp_m.rough);
        float rim0=pow(1.-sat(dot(n,v)),2.4);
        float pool=rp_clamp(.43+.47*n.y-.29*n.z);
        result+=ao*(silk*(.042+.176*brass)*line_key+warm*(.062+.213*brass)*satin);
        result+=ao*warm*(.143*al+.031*brass)*(.084*rail+.217*shoulder+.168*mantle)*(.466+pool+.416*rim0);
        result+=ao*float3(.643,.769,1.)*altar*(.017*rim0+.028*al)*pool;
        float edge0=rp_square(1.-sat(dot(n,v)));
        result+=al*ao*(silk*.023*(.356+.644*sat(n.y+.36))+warm*.017*(.27+.73*rail));
        result+=float3(.009,.012,.013)*edge0*ao*metal;
    }
    
    
    result*=1.-casting*float3(.624,.58,.494);
    float skim=pow(sat(dot(n,normalize(v+bevel))),19.);
    result+=ao*(.31+.69*angle)*(float3(.113,.062,.029)*brass_face+float3(.081,.087,.103)*piston)*(.18+.82*skim);
    if(deeper>0.){
        float dark=1.-smoothstep(.13,1.6,p.y+20.23);
        result*=1.-deeper*(.067+.189*dark);
    }
    float depth=length(CAMERA_POSITION_WORLD-wig_at);
    float3 fog=lerp(float3(.048,.05,.064),float3(.099,.109,.144),high);
    ALBEDO=lerp(result,fog,1.-exp2(-.001347*depth*sqrt(depth)));
}
#else // General light order
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x-41.94,wig_at.y+21.60,wig_at.z+8.99);
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    
    
    
    bool insert=wig_fabric==19;
    bool mark=insert && wig_local.y>6.51;
    bool register_bar=insert && wig_local.y>6.0 && wig_local.y<6.51;
    bool keyway=insert && wig_local.y<.24 && wig_local.y>-.38;
    bool trim=mark || register_bar || keyway;
    bool signal=insert && wig_local.z< -6.5 && wig_local.y>1.23 && wig_local.y<1.37;
    bool lamp=insert && !trim && !signal;
    bool glass=wig_fabric==21;
    bool copper=wig_fabric==3 || trim;
    float works=upper(p.y,17.54,20.63);
    float luma=rp_luma(al);
    if(trim){
        
        
        al=lerp(float3(.093,.067,.049),float3(.294,.195,.113),luma);
        if(register_bar)al=float3(.137,.103,.076)*(.74+.61*luma);
        if(keyway)al*=float3(.83,.896,.967);
        metal=.739;
        gloss=.51;
        g=.533;
    }else if(wig_fabric==3){
        
        
        float hoop=1.-smoothstep(.32,.72,abs(wig_local.y));
        float collar=1.-smoothstep(.27,.83,abs(wig_local.y-6.714));
        float3 aged=lerp(al,((float3)(luma))*float3(1.219,.935,.717),.51);
        aged*=lerp(float3(.77,.73,.717),float3(.512,.554,.608),max(hoop,collar));
        al=lerp(al,aged,works);
        gloss*=1.-.289*works;
        metal*=1.-.088*works;
    }else if(wig_fabric==2 || wig_fabric==25){
        float3 steel=lerp(al,luma*float3(.986,.993,1.018),wig_fabric==2?.172:.353);
        al=lerp(al,steel,works);
    }
    bool rp_body=rp_is_body(wig_fabric)||trim;
    RPSurface rp_m=rp_surface(al,wig_local,n,trim?RP_BRASS:rp_joinery[clamp(wig_fabric,0,31)]);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,trim?3:wig_fabric,metal,wig_fabric==4||wig_fabric==6||wig_fabric==23?.511:.943);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        if(copper)rp_m.rough=clamp(rp_m.rough+works*.112,.0,.91);
        gloss*=1.169-.409*rp_m.rough;
    }
    float3 warm=float3(1.,.591,.321);
    float3 silk=float3(.752,.688,.577);
    float rail=smoothstep(3.8,4.932,abs(p.z));
    
    
    float along=sign(p.x)*(abs(p.x)<5.455?2.941:(abs(p.x)<10.66?8.097:13.245));
    float running_lamp=(.814+.186*sin(TIME*3.25))*_WI_running;
    float ash=upper(p.y,.306,2.416);
    float aisle=smoothstep(.22,6.2,abs(p.z));
    float rear=smoothstep(3.8,6.95,p.z);
    float workbench=exp2(-.32*sq(p.z+7.17)-.134*sq(p.y-2.201));
    float shaft=smoothstep(6.241,8.073,p.y);
    float radius=length(p.xz);
    float centre=upper(radius,1.087,4.721);
    float3 let=float3(.104,.125,.157)*(.793+.296*n.y);
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    let+=warm*spot(source-p,n,v,.535,gloss)*1.432;
    let+=warm*spot(float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,n,v,.731,gloss)*1.165;
    
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    let+=silk*spot(float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,n,v,.314,gloss)*.921;
    let+=warm*spot(float3(p.x,-.386,4.34*sign(p.z))-p,n,v,1.104,gloss)*(.398+.123*running_lamp);
    let+=warm*spot(float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,n,v,1.26,gloss)*.878;
    
    
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    let+=float3(.861,.823,.78)*spot(head,n,v,.138,gloss)*(.316+1.352*crown);
    let+=cold*spot(float3(.498,2.527,-6.062)-p,n,v,.263,gloss)*1.352;
    let+=cold*spot(float3(.071,2.649,7.033)-p,n,v,.591,gloss)*.53;
    let+=float3(.988,.725,.477)*workbench*(.058+.146*sat(n.z));
    
    float wheel=exp2(-.619*sq(min(abs(abs(p.x)-5.319),abs(abs(p.x)-10.985)))-.361*sq(p.y-2.893));
    float backplate=rear*wheel;
    float brass_face=backplate*(copper?1.:0.);
    float piston=backplate*(wig_fabric==25?1.:0.);
    
    float3 bevel=normalize(float3(.487*sign(p.x),.67,-.75));
    float angle=sat(dot(n,bevel));
    float2 mounting=float2((p.x+14.)/28.,p.y/7.);
    float2 du=ddx(mounting),dv=ddy(mounting);
    float casting=0.;
    if(wig_fabric==5 && p.z>7.876 && abs(n.z)>.84){
        casting=_WI_drive_wall.SampleGrad(WI_trilinear_clamp_aniso4_sampler,mounting,du,dv).r;
        casting*=upper(p.y,6.71,6.998)*smoothstep(.01,.196,p.y);
    }
    let+=float3(.816,.61,.397)*backplate*(.074+.29*sat(-.431*n.x-.793*n.z+.416*n.y));
    let+=float3(.913,.636,.329)*brass_face*(.142+.54*angle);
    let+=float3(.741,.735,.664)*piston*(.051+.319*angle);
    let+=float3(.487,.588,.761)*rear*(.069+.045*sat(n.x))*(.21+wheel);
    let*=1.-.301*rear*smoothstep(3.73,6.08,p.y);
    float d=min(power2(wig_at.xz-float2(_WI_plates.x,_WI_near_z.x))+sq(wig_at.y-_WI_plates.y),power2(wig_at.xz-float2(_WI_plates.z,_WI_near_z.y))+sq(wig_at.y-_WI_plates.w));
    float ao=shadow(wig_at);
    if(p.y<7.216 && p.y> -2.153){
        ao*=soot(p,n,float3(-14.4,-2.11,-7.92),float3(28.8,9.72,16.56),.09);
        ao*=1.-.655*upper(d,14.19,23.022)*upper(p.y,-1.458,-.94);
    }
    
    
    float well=smoothstep(5.92,7.328,p.y);
    float turn=(p.x+.39*p.z)/max(.061,radius);
    let+=float3(.557,.466,.379)*well*(.123+.183*turn*turn)*upper(p.y,8.04,16.55);
    let+=float3(.158,.179,.235)*shaft*(.56+.227*n.y);
    let+=float3(.116,.033,.012)*running_lamp*ash;
    
    let+=cold*(.029+.052*sat(n.y))*ash*(.31+.69*upper(abs(p.z),2.931,4.885));
    float high=smoothstep(18.62,21.753,p.y);
    float3 sky=lerp(float3(.736,.552,.567),float3(.178,.174,.387),WI_GetNight());
    let=lerp(let,sky*(.83+.296*n.y+.345*lobe(n,float3(-.429,.532,.647))),high);
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        float seat_foot=upper(node.y,.011,.183);
        ao*=.548+.452*smoothstep(.0,.213,node.y+.037)*(1.-.192*seat_foot);
        let+=float3(.28,.263,.347)*spot(float3(.746,2.059,-.791)-node,n,v,.93,gloss);
    }
    float deeper=1.-smoothstep(-5.13,-1.66,p.y);
    if(deeper>.00001){
        let=lerp(let,dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running),deeper);
        float cast=1.-smoothstep(.0,.233,abs(wig_local.y));
        ao*=1.-.112*cast*deeper;
    }
    silk=lerp(silk,float3(.456,.746,.873),high);
    warm=lerp(warm,float3(1.,.561,.247),high);
    float3 result=(al*let+gleam(n,v,al,metal,gloss,g,let))*ao;
    if(glass){
        
        
        float axial=abs(wig_local.z-clamp(round(wig_local.z/2.818),-1.,1.)*2.818);
        float aperture=upper(axial,.434,.49);
        float bridge=smoothstep(.018,.031,abs(axial-.243));
        float arc=1.-.67*smoothstep(.0,.494,axial);
        float face=.374+.626*sat(-n.y);
        float3 opal=float3(.662,.496,.317)*face*arc*(abs(wig_local.z)<1.464?1.:.63);
        result=lerp(float3(.082,.06,.046)*let*ao,opal,aperture*bridge);
    }else if(lamp){
        
        float tube=wig_local.z>6.70?abs(wig_local.y-2.451):abs(wig_local.y-2.534);
        float upright=float((wig_local.z>6.7&&wig_local.y>1.8&&wig_local.y<3.134)||(wig_local.z< -6.5&&wig_local.y>1.91&&wig_local.y<3.121));
        float insert0=upper(tube,.391,.477)*smoothstep(.018,.029,abs(tube-.261));
        
        
        float ruler=abs(abs(wig_local.x)-5.117);
        ruler=min(ruler,abs(abs(wig_local.x)-10.903));
        float length0=.921;
        if(abs(wig_local.x)>13.71){
            ruler=abs(wig_local.z-clamp(round(wig_local.z/5.921),-1.,1.)*5.921);
            length0=.54;
        }else if(wig_local.y<.0){
            float slot=min(abs(wig_local.x),min(abs(abs(wig_local.x)-5.14),abs(abs(wig_local.x)-10.63)));
            ruler=abs(wig_local.z)>5.?min(abs(wig_local.x-5.484),abs(wig_local.x-7.793)):slot;
            length0=.464;
        }
        float beam=ruler/length0;
        float clamps=upper(beam,.706,.793)*smoothstep(.032,.067,abs(beam-.442));
        insert0=lerp(clamps,insert0,upright);
        float fall=lerp(.549-.328*smoothstep(.04,.84,beam),1.04*upper(tube,.0,.653),upright);
        float3 glass0=float3(1.28,.749,.346)*(.561+.439*abs(dot(n,v)))*fall;
        result=lerp(float3(.132,.088,.054)*let*ao,glass0,insert0);
    }else if(signal){
        result=al*(1.121+running_lamp*.393);
    }
    if(wig_fabric==22)result+=.172*al;
    if(wig_fabric==8)result+=float3(.054,.008,.012)*pow(1.-sat(dot(n,v)),2.);
    if(rp_body){
        float altar=exp2(-.09*sq(p.x)-.079*sq(p.z)-.165*sq(p.y-1.51));
        float brass=metal*(.23+.77*gloss);
        float shoulder=exp2(-.667*sq(abs(p.x)-5.21)-.611*sq(abs(p.z)-6.984)-.647*sq(p.y-2.961));
        float mantle=exp2(-.682*sq(abs(p.z)-6.78)-.231*sq(p.y-3.974));
        
        float body=copper?.44:(metal>.52?.717:.872);
        float soft=lerp(1.,body,works);
        result=result*float3(.887,.911,.953)+(rp_ibl(rp_m,39,wig_at,v,ao,.671,.773)+rp_focus(rp_m,39,wig_at,v,ao)*(.378-.081*altar))*soft;
        
        
        float side=pow(sat(dot(n,normalize(v+normalize(head)))),10.);
        float cool=pow(sat(dot(n,normalize(v+normalize(source-p)))),14.);
        result+=ao*metal*works*(float3(.073,.062,.048)*side*(.35+.65*crown)+cold*.069*cool*(.581+.419*aisle));
        result+=ao*al*(cold*.081)*centre*(.36+.64*sat(n.z+.47));
        float3 rail_key=float3(bed,5.864,0.);
        float line_key=rp_linear_lamp(v,n,rail_key-p,float3(0.,0.,1.),1.025,rp_m.rough);
        float satin=rp_linear_lamp(v,n,float3(along,2.368,6.739*sign(p.z))-p,float3(.0,1.,.0),.642,rp_m.rough);
        float rim0=pow(1.-sat(dot(n,v)),2.4);
        float pool=rp_clamp(.43+.47*n.y-.29*n.z);
        result+=ao*(silk*(.042+.176*brass)*line_key+warm*(.062+.213*brass)*satin);
        result+=ao*warm*(.143*al+.031*brass)*(.084*rail+.217*shoulder+.168*mantle)*(.466+pool+.416*rim0);
        result+=ao*float3(.643,.769,1.)*altar*(.017*rim0+.028*al)*pool;
        float edge0=rp_square(1.-sat(dot(n,v)));
        result+=al*ao*(silk*.023*(.356+.644*sat(n.y+.36))+warm*.017*(.27+.73*rail));
        result+=float3(.009,.012,.013)*edge0*ao*metal;
    }
    
    
    result*=1.-casting*float3(.624,.58,.494);
    float skim=pow(sat(dot(n,normalize(v+bevel))),19.);
    result+=ao*(.31+.69*angle)*(float3(.113,.062,.029)*brass_face+float3(.081,.087,.103)*piston)*(.18+.82*skim);
    if(deeper>0.){
        float dark=1.-smoothstep(.13,1.6,p.y+20.23);
        result*=1.-deeper*(.067+.189*dark);
    }
    float depth=length(CAMERA_POSITION_WORLD-wig_at);
    float3 fog=lerp(float3(.048,.05,.064),float3(.099,.109,.144),high);
    ALBEDO=lerp(result,fog,1.-exp2(-.001347*depth*sqrt(depth)));
}
#endif // Gallery light order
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
            #pragma multi_compile_local __ WI_GALLERY39 WI_GALLERY39_PARALLEL
#if defined(WI_GALLERY39_PARALLEL)
#define WI_GALLERY39 1
#endif
#if defined(WI_GALLERY39)
#include "Assets/WitchIsland/Art/Shaders/Gallery39.cginc"
#else
#include "Assets/WitchIsland/Art/Shaders/Chroma.cginc"
#endif
#include "Assets/WitchIsland/Art/Shaders/Coordinates.cginc"
Texture2D _WI_grain;
Texture2D _WI_wash;
Texture2D _WI_plate;
Texture3D _WI_cells;
float3 _WI_visitor;
float4 _WI_plates;
float2 _WI_near_z;
float _WI_hoist_y;
float _WI_running;
Texture2D _WI_drive_wall;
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
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    if(m==2||m==3||m==25||m==27){
        metal=m==3?.923:m==25?.882:.624;
        gloss=m==3?.86:m==25?.634:.413;
        float3 oxide=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.337+brush.br*.018).rgb;
        float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.611,1.58)+((float2)(.39))).rgb;
        al*=.604+.422*hue.g+.283*oxide.b+.26*(brush.g-.36)+.264*(scratch.r-.53);
        float rust=upper(.4*oxide.g+.36*scratch.g+.24*hue.g,.186,.349);
        al=lerp(al,al*float3(.51,.797,.822)+float3(.031,.027,.016),rust*.657);
        rough=.44*oxide.g+.36*scratch.g+.2*brush.g;
        gloss*=max(.31,1.+(rough-.5)*1.479);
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
    }else if(m==0||m==1||m==15){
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
    }else if(m==11){
        gloss=.523;
    }else if(m==14){
        al*=.711+.588*brush.g;
    }
#else // Gallery baseline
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
#endif // Gallery variant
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

float dv_lamp(float3 dir,float3 n,float3 eye,float falloff,float gloss){
    float3 h=normalize(dir);
    float df=max(0.,dot(n,h));
    return (.13+.75*df+.29*smoothstep(.19,.83,df)+.42*gloss*glint(n,eye,dir,29.))/(1.+falloff*dot(dir,dir));
}
float3 dv_illumination(float3 q,float3 n,float3 eye,float gloss,float running_energy){
    float3 bronze=float3(.976,.612,.33);
    float3 mist=float3(.589,.68,.89);
    float X0=clamp(floor(q.x/11.)*11.,-33.,22.);
    float z0=(q.z<0.)?-6.563:6.563;
    float e=X0+5.5;
    float p=q.x-e;
    float along=q.z<0.?-17.96:20.77;
    float3 let=float3(.12,.133,.176)*(.886+.266*n.y);
    
    
    float rear=smoothstep(7.,13.,abs(q.z));
    float sector=1.-smoothstep(4.25,5.5,abs(p));
    float centre=exp2(-.021*q.z*q.z);
    float beam=.933+.067*running_energy;
    for(int i=0;i<2;i++){
        float east=i==0?-1.:1.;
        float x=e+5.5*east;
        float ramp=1.-smoothstep(7.413,11.,abs(q.x-x));
        float skip=abs(x+11.)<.01 && q.z>0.?0.:1.;
        float3 ray=float3(x,4.16,z0-sign(z0)*.667)-q;
        float sided=1.-smoothstep(.0,1.36,abs(q.z))*.09;
        float warm=dv_lamp(ray,n,eye,.184,gloss);
        float other=dv_lamp(ray-float3(0.,0.,1.794*z0),n,eye,.184,gloss);
        let+=bronze*1.751*ramp*lerp((warm+other)*.5,warm*skip,smoothstep(0.,3.,abs(q.z)))*sided;
        float3 slot=float3(e+3.4*east,16.749,sign(z0)*clamp(abs(q.z),6.7,13.6))-q;
        let+=float3(.949,.789,.647)*dv_lamp(slot,n,eye,.052,gloss)*(.38+.62*sector)*.926;
        float3 rail=float3(e+2.362*east,5.26,along-sign(z0)*.517)-q;
        let+=bronze*rear*(.43+.57*sector)*dv_lamp(rail,n,eye,.181,gloss)*1.508;
    }
    
    
    float wing=1.-smoothstep(1.56,5.5,abs(p));
    float3 down=float3(.78,7.36-q.y,z0-q.z);
    let+=mist*dv_lamp(down,n,eye,.053,gloss)*(.314+.65*wing)*beam;
    let+=mist*(.046+.089*centre+.041*rear)*(.63+.652*lobe(n,float3(-.66,.73,.37)));
    float3 first=float3(1.43,9.475,-3.719)-q;
    let+=float3(.99,.798,.636)*dv_lamp(first,n,eye,.048,gloss)*.922;
    let+=float3(.822,.625,.456)*(.061+.079*wing)*(.21+.78*smoothstep(.02,2.2,q.y))*(.53+.55*max(n.y,0.));
    let+=float3(.91,.652,.41)*dv_lamp(float3(-11.,7.474,17.27)-q,n,eye,.154,gloss)*1.32;
    return let;
}

float spot(float3 ray,float3 n,float3 v,float f,float gloss){
    float df=lobe(n,ray);
    return (.086+.58*df+.43*smoothstep(.133,.606,df)+.86*gloss*glint(n,v,ray,33.))/(1.+f*power3(ray));
}
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
float4 WI_Lobe4(float3 n,float3 v,float gloss,float3 a,float3 b,float3 c,float3 d,float4 f){
    float4 r2=float4(dot(a,a),dot(b,b),dot(c,c),dot(d,d));
    float3 l0=normalize(a),l1=normalize(b),l2=normalize(c),l3=normalize(d);
    float4 df=saturate(float4(dot(n,l0),dot(n,l1),dot(n,l2),dot(n,l3)));
    float4 gl=saturate(float4(dot(n,normalize(v+l0)),dot(n,normalize(v+l1)),dot(n,normalize(v+l2)),dot(n,normalize(v+l3))));
    return (.086+.58*df+.43*smoothstep(.133,.606,df)+.86*gloss*pow(gl,33.))/(1.+f*r2);
}
#else // Gallery baseline
#endif // Gallery variant
#if defined(WI_GALLERY39) // Gallery light order
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x-41.94,wig_at.y+21.60,wig_at.z+8.99);
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    
    
    
    bool insert=wig_fabric==19;
    bool mark=insert && wig_local.y>6.51;
    bool register_bar=insert && wig_local.y>6.0 && wig_local.y<6.51;
    bool keyway=insert && wig_local.y<.24 && wig_local.y>-.38;
    bool trim=mark || register_bar || keyway;
    bool copper=wig_fabric==3 || trim;
    float works=upper(p.y,17.54,20.63);
    float luma=rp_luma(al);
    if(trim){
        
        
        al=lerp(float3(.093,.067,.049),float3(.294,.195,.113),luma);
        if(register_bar)al=float3(.137,.103,.076)*(.74+.61*luma);
        if(keyway)al*=float3(.83,.896,.967);
        metal=.739;
        gloss=.51;
        g=.533;
    }else if(wig_fabric==3){
        
        
        float hoop=1.-smoothstep(.32,.72,abs(wig_local.y));
        float collar=1.-smoothstep(.27,.83,abs(wig_local.y-6.714));
        float3 aged=lerp(al,((float3)(luma))*float3(1.219,.935,.717),.51);
        aged*=lerp(float3(.77,.73,.717),float3(.512,.554,.608),max(hoop,collar));
        al=lerp(al,aged,works);
        gloss*=1.-.289*works;
        metal*=1.-.088*works;
    }else if(wig_fabric==2 || wig_fabric==25){
        float3 steel=lerp(al,luma*float3(.986,.993,1.018),wig_fabric==2?.172:.353);
        al=lerp(al,steel,works);
    }
    bool rp_body=rp_is_body(wig_fabric)||trim;
    RPSurface rp_m=rp_surface(al,wig_local,n,trim?RP_BRASS:rp_joinery[clamp(wig_fabric,0,31)]);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,trim?3:wig_fabric,metal,wig_fabric==4||wig_fabric==6||wig_fabric==23?.511:.943);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        if(copper)rp_m.rough=clamp(rp_m.rough+works*.112,.0,.91);
        gloss*=1.169-.409*rp_m.rough;
    }
    float d=min(power2(wig_at.xz-float2(_WI_plates.x,_WI_near_z.x))+sq(wig_at.y-_WI_plates.y),power2(wig_at.xz-float2(_WI_plates.z,_WI_near_z.y))+sq(wig_at.y-_WI_plates.w));
    float ao=shadow(wig_at);
    if(p.y<7.216 && p.y> -2.153){
        ao*=soot(p,n,float3(-14.4,-2.11,-7.92),float3(28.8,9.72,16.56),.09);
        ao*=1.-.655*upper(d,14.19,23.022)*upper(p.y,-1.458,-.94);
    }
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        float seat_foot=upper(node.y,.011,.183);
        ao*=.548+.452*smoothstep(.0,.213,node.y+.037)*(1.-.192*seat_foot);
    }
    float deeper=1.-smoothstep(-5.13,-1.66,p.y);
    if(deeper>.00001){
        float cast=1.-smoothstep(.0,.233,abs(wig_local.y));
        ao*=1.-.112*cast*deeper;
    }
    float altar=exp2(-.09*sq(p.x)-.079*sq(p.z)-.165*sq(p.y-1.51));
    float3 lightContribution=0.;
    [branch] if(rp_body)lightContribution=rp_ibl(rp_m,39,wig_at,v,ao,.671,.773)+rp_focus(rp_m,39,wig_at,v,ao)*(.378-.081*altar);
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    float3 basement=0.;
    [branch] if(deeper>.00001)basement=dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running);
#else // Gallery baseline
#endif // Gallery variant
    float3 warm=float3(1.,.591,.321);
    float3 silk=float3(.752,.688,.577);
    float rail=smoothstep(3.8,4.932,abs(p.z));
    
    
    float along=sign(p.x)*(abs(p.x)<5.455?2.941:(abs(p.x)<10.66?8.097:13.245));
    float running_lamp=(.814+.186*sin(TIME*3.25))*_WI_running;
    float ash=upper(p.y,.306,2.416);
    float aisle=smoothstep(.22,6.2,abs(p.z));
    float rear=smoothstep(3.8,6.95,p.z);
    float workbench=exp2(-.32*sq(p.z+7.17)-.134*sq(p.y-2.201));
    float shaft=smoothstep(6.241,8.073,p.y);
    float radius=length(p.xz);
    float centre=upper(radius,1.087,4.721);
    float3 let=float3(.104,.125,.157)*(.793+.296*n.y);
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    float4 glossA=WI_Lobe4(n,v,gloss,
        source-p,
        float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,
        float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,
        float3(p.x,-.386,4.34*sign(p.z))-p,float4(.535,.731,.314,1.104));
    let+=warm*glossA.x*1.432;
    let+=warm*glossA.y*1.165;
    let+=silk*glossA.z*.921;
    let+=warm*glossA.w*(.398+.123*running_lamp);
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    float4 glossB=WI_Lobe4(n,v,gloss,
        float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,
        head,
        float3(.498,2.527,-6.062)-p,
        float3(.071,2.649,7.033)-p,float4(1.26,.138,.263,.591));
    let+=warm*glossB.x*.878;
    let+=float3(.861,.823,.78)*glossB.y*(.316+1.352*crown);
    let+=cold*glossB.z*1.352;
    let+=cold*glossB.w*.53;
#else // Gallery baseline
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    let+=warm*spot(source-p,n,v,.535,gloss)*1.432;
    let+=warm*spot(float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,n,v,.731,gloss)*1.165;
    
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    let+=silk*spot(float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,n,v,.314,gloss)*.921;
    let+=warm*spot(float3(p.x,-.386,4.34*sign(p.z))-p,n,v,1.104,gloss)*(.398+.123*running_lamp);
    let+=warm*spot(float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,n,v,1.26,gloss)*.878;
    
    
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    let+=float3(.861,.823,.78)*spot(head,n,v,.138,gloss)*(.316+1.352*crown);
    let+=cold*spot(float3(.498,2.527,-6.062)-p,n,v,.263,gloss)*1.352;
    let+=cold*spot(float3(.071,2.649,7.033)-p,n,v,.591,gloss)*.53;
#endif // Gallery variant
    let+=float3(.988,.725,.477)*workbench*(.058+.146*sat(n.z));
    
    float wheel=exp2(-.619*sq(min(abs(abs(p.x)-5.319),abs(abs(p.x)-10.985)))-.361*sq(p.y-2.893));
    float backplate=rear*wheel;
    float brass_face=backplate*(copper?1.:0.);
    float piston=backplate*(wig_fabric==25?1.:0.);
    
    float3 bevel=normalize(float3(.487*sign(p.x),.67,-.75));
    float angle=sat(dot(n,bevel));
    float2 mounting=float2((p.x+14.)/28.,p.y/7.);
    float2 du=ddx(mounting),dv=ddy(mounting);
    float casting=0.;
    if(wig_fabric==5 && p.z>7.876 && abs(n.z)>.84){
        casting=_WI_drive_wall.SampleGrad(WI_trilinear_clamp_aniso4_sampler,mounting,du,dv).r;
        casting*=upper(p.y,6.71,6.998)*smoothstep(.01,.196,p.y);
    }
    let+=float3(.816,.61,.397)*backplate*(.074+.29*sat(-.431*n.x-.793*n.z+.416*n.y));
    let+=float3(.913,.636,.329)*brass_face*(.142+.54*angle);
    let+=float3(.741,.735,.664)*piston*(.051+.319*angle);
    let+=float3(.487,.588,.761)*rear*(.069+.045*sat(n.x))*(.21+wheel);
    let*=1.-.301*rear*smoothstep(3.73,6.08,p.y);
    float well=smoothstep(5.92,7.328,p.y);
    float turn=(p.x+.39*p.z)/max(.061,radius);
    let+=float3(.557,.466,.379)*well*(.123+.183*turn*turn)*upper(p.y,8.04,16.55);
    let+=float3(.158,.179,.235)*shaft*(.56+.227*n.y);
    let+=float3(.116,.033,.012)*running_lamp*ash;
    
    let+=cold*(.029+.052*sat(n.y))*ash*(.31+.69*upper(abs(p.z),2.931,4.885));
    float high=smoothstep(18.62,21.753,p.y);
    float3 sky=lerp(float3(.736,.552,.567),float3(.178,.174,.387),WI_GetNight());
    let=lerp(let,sky*(.83+.296*n.y+.345*lobe(n,float3(-.429,.532,.647))),high);
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        let+=float3(.28,.263,.347)*spot(float3(.746,2.059,-.791)-node,n,v,.93,gloss);
    }
#if defined(WI_GALLERY39_PARALLEL) // Gallery variant
    if(deeper>.00001)let=lerp(let,basement,deeper);
#else // Gallery baseline
    if(deeper>.00001){
        let=lerp(let,dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running),deeper);
    }
#endif // Gallery variant
    silk=lerp(silk,float3(.456,.746,.873),high);
    warm=lerp(warm,float3(1.,.561,.247),high);
    float3 result=(al*let+gleam(n,v,al,metal,gloss,g,let))*ao;
    bool signal=insert && wig_local.z< -6.5 && wig_local.y>1.23 && wig_local.y<1.37;
    bool lamp=insert && !trim && !signal;
    bool glass=wig_fabric==21;
    if(glass){
        
        
        float axial=abs(wig_local.z-clamp(round(wig_local.z/2.818),-1.,1.)*2.818);
        float aperture=upper(axial,.434,.49);
        float bridge=smoothstep(.018,.031,abs(axial-.243));
        float arc=1.-.67*smoothstep(.0,.494,axial);
        float face=.374+.626*sat(-n.y);
        float3 opal=float3(.662,.496,.317)*face*arc*(abs(wig_local.z)<1.464?1.:.63);
        result=lerp(float3(.082,.06,.046)*let*ao,opal,aperture*bridge);
    }else if(lamp){
        
        float tube=wig_local.z>6.70?abs(wig_local.y-2.451):abs(wig_local.y-2.534);
        float upright=float((wig_local.z>6.7&&wig_local.y>1.8&&wig_local.y<3.134)||(wig_local.z< -6.5&&wig_local.y>1.91&&wig_local.y<3.121));
        float insert0=upper(tube,.391,.477)*smoothstep(.018,.029,abs(tube-.261));
        
        
        float ruler=abs(abs(wig_local.x)-5.117);
        ruler=min(ruler,abs(abs(wig_local.x)-10.903));
        float length0=.921;
        if(abs(wig_local.x)>13.71){
            ruler=abs(wig_local.z-clamp(round(wig_local.z/5.921),-1.,1.)*5.921);
            length0=.54;
        }else if(wig_local.y<.0){
            float slot=min(abs(wig_local.x),min(abs(abs(wig_local.x)-5.14),abs(abs(wig_local.x)-10.63)));
            ruler=abs(wig_local.z)>5.?min(abs(wig_local.x-5.484),abs(wig_local.x-7.793)):slot;
            length0=.464;
        }
        float beam=ruler/length0;
        float clamps=upper(beam,.706,.793)*smoothstep(.032,.067,abs(beam-.442));
        insert0=lerp(clamps,insert0,upright);
        float fall=lerp(.549-.328*smoothstep(.04,.84,beam),1.04*upper(tube,.0,.653),upright);
        float3 glass0=float3(1.28,.749,.346)*(.561+.439*abs(dot(n,v)))*fall;
        result=lerp(float3(.132,.088,.054)*let*ao,glass0,insert0);
    }else if(signal){
        result=al*(1.121+running_lamp*.393);
    }
    if(wig_fabric==22)result+=.172*al;
    if(wig_fabric==8)result+=float3(.054,.008,.012)*pow(1.-sat(dot(n,v)),2.);
    if(rp_body){
        float brass=metal*(.23+.77*gloss);
        float shoulder=exp2(-.667*sq(abs(p.x)-5.21)-.611*sq(abs(p.z)-6.984)-.647*sq(p.y-2.961));
        float mantle=exp2(-.682*sq(abs(p.z)-6.78)-.231*sq(p.y-3.974));
        
        float body=copper?.44:(metal>.52?.717:.872);
        float soft=lerp(1.,body,works);
        result=result*float3(.887,.911,.953)+(lightContribution)*soft;
        
        
        float side=pow(sat(dot(n,normalize(v+normalize(head)))),10.);
        float cool=pow(sat(dot(n,normalize(v+normalize(source-p)))),14.);
        result+=ao*metal*works*(float3(.073,.062,.048)*side*(.35+.65*crown)+cold*.069*cool*(.581+.419*aisle));
        result+=ao*al*(cold*.081)*centre*(.36+.64*sat(n.z+.47));
        float3 rail_key=float3(bed,5.864,0.);
        float line_key=rp_linear_lamp(v,n,rail_key-p,float3(0.,0.,1.),1.025,rp_m.rough);
        float satin=rp_linear_lamp(v,n,float3(along,2.368,6.739*sign(p.z))-p,float3(.0,1.,.0),.642,rp_m.rough);
        float rim0=pow(1.-sat(dot(n,v)),2.4);
        float pool=rp_clamp(.43+.47*n.y-.29*n.z);
        result+=ao*(silk*(.042+.176*brass)*line_key+warm*(.062+.213*brass)*satin);
        result+=ao*warm*(.143*al+.031*brass)*(.084*rail+.217*shoulder+.168*mantle)*(.466+pool+.416*rim0);
        result+=ao*float3(.643,.769,1.)*altar*(.017*rim0+.028*al)*pool;
        float edge0=rp_square(1.-sat(dot(n,v)));
        result+=al*ao*(silk*.023*(.356+.644*sat(n.y+.36))+warm*.017*(.27+.73*rail));
        result+=float3(.009,.012,.013)*edge0*ao*metal;
    }
    
    
    result*=1.-casting*float3(.624,.58,.494);
    float skim=pow(sat(dot(n,normalize(v+bevel))),19.);
    result+=ao*(.31+.69*angle)*(float3(.113,.062,.029)*brass_face+float3(.081,.087,.103)*piston)*(.18+.82*skim);
    if(deeper>0.){
        float dark=1.-smoothstep(.13,1.6,p.y+20.23);
        result*=1.-deeper*(.067+.189*dark);
    }
    float depth=length(CAMERA_POSITION_WORLD-wig_at);
    float3 fog=lerp(float3(.048,.05,.064),float3(.099,.109,.144),high);
    ALBEDO=lerp(result,fog,1.-exp2(-.001347*depth*sqrt(depth)));
}
#else // General light order
void WI_GFragment(){
    float3 n=normalize(wig_nrm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_at);
    if(dot(n,v)<0.)n=-n;
    float metal,gloss,g;
    float3 p=float3(wig_at.x-41.94,wig_at.y+21.60,wig_at.z+8.99);
    float3 al=textile(COLOR.rgb,UV,wig_local,n,metal,gloss,g);
    
    
    
    bool insert=wig_fabric==19;
    bool mark=insert && wig_local.y>6.51;
    bool register_bar=insert && wig_local.y>6.0 && wig_local.y<6.51;
    bool keyway=insert && wig_local.y<.24 && wig_local.y>-.38;
    bool trim=mark || register_bar || keyway;
    bool signal=insert && wig_local.z< -6.5 && wig_local.y>1.23 && wig_local.y<1.37;
    bool lamp=insert && !trim && !signal;
    bool glass=wig_fabric==21;
    bool copper=wig_fabric==3 || trim;
    float works=upper(p.y,17.54,20.63);
    float luma=rp_luma(al);
    if(trim){
        
        
        al=lerp(float3(.093,.067,.049),float3(.294,.195,.113),luma);
        if(register_bar)al=float3(.137,.103,.076)*(.74+.61*luma);
        if(keyway)al*=float3(.83,.896,.967);
        metal=.739;
        gloss=.51;
        g=.533;
    }else if(wig_fabric==3){
        
        
        float hoop=1.-smoothstep(.32,.72,abs(wig_local.y));
        float collar=1.-smoothstep(.27,.83,abs(wig_local.y-6.714));
        float3 aged=lerp(al,((float3)(luma))*float3(1.219,.935,.717),.51);
        aged*=lerp(float3(.77,.73,.717),float3(.512,.554,.608),max(hoop,collar));
        al=lerp(al,aged,works);
        gloss*=1.-.289*works;
        metal*=1.-.088*works;
    }else if(wig_fabric==2 || wig_fabric==25){
        float3 steel=lerp(al,luma*float3(.986,.993,1.018),wig_fabric==2?.172:.353);
        al=lerp(al,steel,works);
    }
    bool rp_body=rp_is_body(wig_fabric)||trim;
    RPSurface rp_m=rp_surface(al,wig_local,n,trim?RP_BRASS:rp_joinery[clamp(wig_fabric,0,31)]);
    if(rp_body){
        rp_m=rp_under_finish(rp_m,al,n,trim?3:wig_fabric,metal,wig_fabric==4||wig_fabric==6||wig_fabric==23?.511:.943);
        al=rp_m.colour;
        n=rp_m.normal;
        metal=lerp(metal,rp_m.metal,.327);
        if(copper)rp_m.rough=clamp(rp_m.rough+works*.112,.0,.91);
        gloss*=1.169-.409*rp_m.rough;
    }
    float3 warm=float3(1.,.591,.321);
    float3 silk=float3(.752,.688,.577);
    float rail=smoothstep(3.8,4.932,abs(p.z));
    
    
    float along=sign(p.x)*(abs(p.x)<5.455?2.941:(abs(p.x)<10.66?8.097:13.245));
    float running_lamp=(.814+.186*sin(TIME*3.25))*_WI_running;
    float ash=upper(p.y,.306,2.416);
    float aisle=smoothstep(.22,6.2,abs(p.z));
    float rear=smoothstep(3.8,6.95,p.z);
    float workbench=exp2(-.32*sq(p.z+7.17)-.134*sq(p.y-2.201));
    float shaft=smoothstep(6.241,8.073,p.y);
    float radius=length(p.xz);
    float centre=upper(radius,1.087,4.721);
    float3 let=float3(.104,.125,.157)*(.793+.296*n.y);
    float3 source=float3(along,2.487,sign(p.z)*6.59);
    let+=warm*spot(source-p,n,v,.535,gloss)*1.432;
    let+=warm*spot(float3(8.083*sign(p.x),2.41,6.812*sign(p.z))-p,n,v,.731,gloss)*1.165;
    
    float bed=sign(p.x)*(abs(p.x)>10.406?12.039:(abs(p.x)>7.146?8.78:5.521));
    let+=silk*spot(float3(bed,5.857,clamp(p.z,-2.83,2.83))-p,n,v,.314,gloss)*.921;
    let+=warm*spot(float3(p.x,-.386,4.34*sign(p.z))-p,n,v,1.104,gloss)*(.398+.123*running_lamp);
    let+=warm*spot(float3(sign(p.x)*13.281,2.636,clamp(p.z,-5.873,5.97))-p,n,v,1.26,gloss)*.878;
    
    
    float3 head=float3(1.12,5.83,-2.047)-p;
    float crown=exp2(-.091*sq(p.x+.28*p.y-.36)-.161*sq(p.z-.182*p.y+.15));
    float3 cold=float3(.527,.682,.832);
    let+=float3(.861,.823,.78)*spot(head,n,v,.138,gloss)*(.316+1.352*crown);
    let+=cold*spot(float3(.498,2.527,-6.062)-p,n,v,.263,gloss)*1.352;
    let+=cold*spot(float3(.071,2.649,7.033)-p,n,v,.591,gloss)*.53;
    let+=float3(.988,.725,.477)*workbench*(.058+.146*sat(n.z));
    
    float wheel=exp2(-.619*sq(min(abs(abs(p.x)-5.319),abs(abs(p.x)-10.985)))-.361*sq(p.y-2.893));
    float backplate=rear*wheel;
    float brass_face=backplate*(copper?1.:0.);
    float piston=backplate*(wig_fabric==25?1.:0.);
    
    float3 bevel=normalize(float3(.487*sign(p.x),.67,-.75));
    float angle=sat(dot(n,bevel));
    float2 mounting=float2((p.x+14.)/28.,p.y/7.);
    float2 du=ddx(mounting),dv=ddy(mounting);
    float casting=0.;
    if(wig_fabric==5 && p.z>7.876 && abs(n.z)>.84){
        casting=_WI_drive_wall.SampleGrad(WI_trilinear_clamp_aniso4_sampler,mounting,du,dv).r;
        casting*=upper(p.y,6.71,6.998)*smoothstep(.01,.196,p.y);
    }
    let+=float3(.816,.61,.397)*backplate*(.074+.29*sat(-.431*n.x-.793*n.z+.416*n.y));
    let+=float3(.913,.636,.329)*brass_face*(.142+.54*angle);
    let+=float3(.741,.735,.664)*piston*(.051+.319*angle);
    let+=float3(.487,.588,.761)*rear*(.069+.045*sat(n.x))*(.21+wheel);
    let*=1.-.301*rear*smoothstep(3.73,6.08,p.y);
    float d=min(power2(wig_at.xz-float2(_WI_plates.x,_WI_near_z.x))+sq(wig_at.y-_WI_plates.y),power2(wig_at.xz-float2(_WI_plates.z,_WI_near_z.y))+sq(wig_at.y-_WI_plates.w));
    float ao=shadow(wig_at);
    if(p.y<7.216 && p.y> -2.153){
        ao*=soot(p,n,float3(-14.4,-2.11,-7.92),float3(28.8,9.72,16.56),.09);
        ao*=1.-.655*upper(d,14.19,23.022)*upper(p.y,-1.458,-.94);
    }
    
    
    float well=smoothstep(5.92,7.328,p.y);
    float turn=(p.x+.39*p.z)/max(.061,radius);
    let+=float3(.557,.466,.379)*well*(.123+.183*turn*turn)*upper(p.y,8.04,16.55);
    let+=float3(.158,.179,.235)*shaft*(.56+.227*n.y);
    let+=float3(.116,.033,.012)*running_lamp*ash;
    
    let+=cold*(.029+.052*sat(n.y))*ash*(.31+.69*upper(abs(p.z),2.931,4.885));
    float high=smoothstep(18.62,21.753,p.y);
    float3 sky=lerp(float3(.736,.552,.567),float3(.178,.174,.387),WI_GetNight());
    let=lerp(let,sky*(.83+.296*n.y+.345*lobe(n,float3(-.429,.532,.647))),high);
    if(abs(wig_at.x-_WI_plates.z)<.739&&abs(wig_at.z-_WI_near_z.y)<.799&&wig_at.y-_WI_plates.w>1.519){
        float3 node=float3(wig_at.x-_WI_plates.z,wig_at.y-_WI_plates.w-1.558,wig_at.z-_WI_near_z.y);
        float seat_foot=upper(node.y,.011,.183);
        ao*=.548+.452*smoothstep(.0,.213,node.y+.037)*(1.-.192*seat_foot);
        let+=float3(.28,.263,.347)*spot(float3(.746,2.059,-.791)-node,n,v,.93,gloss);
    }
    float deeper=1.-smoothstep(-5.13,-1.66,p.y);
    if(deeper>.00001){
        let=lerp(let,dv_illumination(p+float3(0.,20.23,0.),n,v,gloss,_WI_running),deeper);
        float cast=1.-smoothstep(.0,.233,abs(wig_local.y));
        ao*=1.-.112*cast*deeper;
    }
    silk=lerp(silk,float3(.456,.746,.873),high);
    warm=lerp(warm,float3(1.,.561,.247),high);
    float3 result=(al*let+gleam(n,v,al,metal,gloss,g,let))*ao;
    if(glass){
        
        
        float axial=abs(wig_local.z-clamp(round(wig_local.z/2.818),-1.,1.)*2.818);
        float aperture=upper(axial,.434,.49);
        float bridge=smoothstep(.018,.031,abs(axial-.243));
        float arc=1.-.67*smoothstep(.0,.494,axial);
        float face=.374+.626*sat(-n.y);
        float3 opal=float3(.662,.496,.317)*face*arc*(abs(wig_local.z)<1.464?1.:.63);
        result=lerp(float3(.082,.06,.046)*let*ao,opal,aperture*bridge);
    }else if(lamp){
        
        float tube=wig_local.z>6.70?abs(wig_local.y-2.451):abs(wig_local.y-2.534);
        float upright=float((wig_local.z>6.7&&wig_local.y>1.8&&wig_local.y<3.134)||(wig_local.z< -6.5&&wig_local.y>1.91&&wig_local.y<3.121));
        float insert0=upper(tube,.391,.477)*smoothstep(.018,.029,abs(tube-.261));
        
        
        float ruler=abs(abs(wig_local.x)-5.117);
        ruler=min(ruler,abs(abs(wig_local.x)-10.903));
        float length0=.921;
        if(abs(wig_local.x)>13.71){
            ruler=abs(wig_local.z-clamp(round(wig_local.z/5.921),-1.,1.)*5.921);
            length0=.54;
        }else if(wig_local.y<.0){
            float slot=min(abs(wig_local.x),min(abs(abs(wig_local.x)-5.14),abs(abs(wig_local.x)-10.63)));
            ruler=abs(wig_local.z)>5.?min(abs(wig_local.x-5.484),abs(wig_local.x-7.793)):slot;
            length0=.464;
        }
        float beam=ruler/length0;
        float clamps=upper(beam,.706,.793)*smoothstep(.032,.067,abs(beam-.442));
        insert0=lerp(clamps,insert0,upright);
        float fall=lerp(.549-.328*smoothstep(.04,.84,beam),1.04*upper(tube,.0,.653),upright);
        float3 glass0=float3(1.28,.749,.346)*(.561+.439*abs(dot(n,v)))*fall;
        result=lerp(float3(.132,.088,.054)*let*ao,glass0,insert0);
    }else if(signal){
        result=al*(1.121+running_lamp*.393);
    }
    if(wig_fabric==22)result+=.172*al;
    if(wig_fabric==8)result+=float3(.054,.008,.012)*pow(1.-sat(dot(n,v)),2.);
    if(rp_body){
        float altar=exp2(-.09*sq(p.x)-.079*sq(p.z)-.165*sq(p.y-1.51));
        float brass=metal*(.23+.77*gloss);
        float shoulder=exp2(-.667*sq(abs(p.x)-5.21)-.611*sq(abs(p.z)-6.984)-.647*sq(p.y-2.961));
        float mantle=exp2(-.682*sq(abs(p.z)-6.78)-.231*sq(p.y-3.974));
        
        float body=copper?.44:(metal>.52?.717:.872);
        float soft=lerp(1.,body,works);
        result=result*float3(.887,.911,.953)+(rp_ibl(rp_m,39,wig_at,v,ao,.671,.773)+rp_focus(rp_m,39,wig_at,v,ao)*(.378-.081*altar))*soft;
        
        
        float side=pow(sat(dot(n,normalize(v+normalize(head)))),10.);
        float cool=pow(sat(dot(n,normalize(v+normalize(source-p)))),14.);
        result+=ao*metal*works*(float3(.073,.062,.048)*side*(.35+.65*crown)+cold*.069*cool*(.581+.419*aisle));
        result+=ao*al*(cold*.081)*centre*(.36+.64*sat(n.z+.47));
        float3 rail_key=float3(bed,5.864,0.);
        float line_key=rp_linear_lamp(v,n,rail_key-p,float3(0.,0.,1.),1.025,rp_m.rough);
        float satin=rp_linear_lamp(v,n,float3(along,2.368,6.739*sign(p.z))-p,float3(.0,1.,.0),.642,rp_m.rough);
        float rim0=pow(1.-sat(dot(n,v)),2.4);
        float pool=rp_clamp(.43+.47*n.y-.29*n.z);
        result+=ao*(silk*(.042+.176*brass)*line_key+warm*(.062+.213*brass)*satin);
        result+=ao*warm*(.143*al+.031*brass)*(.084*rail+.217*shoulder+.168*mantle)*(.466+pool+.416*rim0);
        result+=ao*float3(.643,.769,1.)*altar*(.017*rim0+.028*al)*pool;
        float edge0=rp_square(1.-sat(dot(n,v)));
        result+=al*ao*(silk*.023*(.356+.644*sat(n.y+.36))+warm*.017*(.27+.73*rail));
        result+=float3(.009,.012,.013)*edge0*ao*metal;
    }
    
    
    result*=1.-casting*float3(.624,.58,.494);
    float skim=pow(sat(dot(n,normalize(v+bevel))),19.);
    result+=ao*(.31+.69*angle)*(float3(.113,.062,.029)*brass_face+float3(.081,.087,.103)*piston)*(.18+.82*skim);
    if(deeper>0.){
        float dark=1.-smoothstep(.13,1.6,p.y+20.23);
        result*=1.-deeper*(.067+.189*dark);
    }
    float depth=length(CAMERA_POSITION_WORLD-wig_at);
    float3 fog=lerp(float3(.048,.05,.064),float3(.099,.109,.144),high);
    ALBEDO=lerp(result,fog,1.-exp2(-.001347*depth*sqrt(depth)));
}
#endif // Gallery light order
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
