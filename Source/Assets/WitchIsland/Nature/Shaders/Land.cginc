// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
// These source sheets are world-space geometry, never a root-table instance.
#define WI_STATIC_SHEET 1
#include "Instances.cginc"
Texture2D _WI_setts;
Texture2D _WI_bedprint;
Texture2D _WI_datum;
Texture2D _WI_plate;
Texture2D _WI_eaves;
float _WI_CommonRelief;
float _WI_HatchEast;
static float3 wig_position;
static float3 wig_normal_land;
static float wig_uphill;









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
    [unroll] for(int i=-1;i<=1;i++){
        [unroll] for(int j=-1;j<=1;j++){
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




void WI_GVertex(float2 sheetXZ){
    float3 p=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    
    [branch] if(_WI_CommonRelief>.5 && max(abs(sheetXZ.x),abs(sheetXZ.y))==32.){
        float2 metre=round(p.xz);
        int2 sampleAt=int2(metre)+512;
        float ground=_WI_relief.Load(int3(clamp(sampleAt,0,1024),0)).r;
        if(abs(ground-p.y)<.00002)p.y=ground;
    }
    float2 u=float2(1.,0.);
    wig_normal_land=normalize(float3(y_at(p.xz-u.xy)-y_at(p.xz+u.xy),2.,y_at(p.xz-u.yx)-y_at(p.xz+u.yx)));
    VERTEX.y=p.y;
    wig_position=p;
    wig_uphill=wig_normal_land.y;
}

void WI_GFragment(){
    float3 p=wig_position;
    float2 q=p.xz;
    float3 n=normalize(wig_normal_land);
    float depth=length(p-_WI_island_view);
    float3 m=_WI_ways.Sample(WI_trilinear_clamp_sampler,q/1024.5+.5).rgb*12.-6.;
    float3 b=_WI_grove.Sample(WI_trilinear_clamp_sampler,((q/1024.5+.5)*(2049./2052.))).rgb;
    float3 dark=_WI_shade.Sample(WI_trilinear_clamp_sampler,((q/1024.333+.5)*(3073./3076.))).rgb;
    float4 big=tex2D(_WI_Scumble,q*.0211);
    float4 ledge=tex2D(_WI_Scumble,q*.144+big.ba*.093);
    float4 speck=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,q*.177);
    float4 stroke=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,q*.045+float2(.011,-.021)*p.y);
    float4 stipple=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,q*.067+float2(.041,-.015));
    float4 details=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,q*.379);
    float w=ledge.r*.42+big.g*.37+speck.g*.21;
    #if defined(WI_WATER_RETURN)
    const bool nearHouse=false;
    #else
    const bool nearHouse=true;
    #endif
    float hard_key=1.;
    float sun=stroke_sun(p,.0,dark,stroke.g);
    float gobo=smoothstep(.387,.628,ledge.g*.24+speck.g*.441+big.a*.233+.086*speck.r);
    sun=rayed(p,n,sun,gobo);
    if(nearHouse && q.x>43. && q.x<_WI_HatchEast && q.y> -58. && q.y< -54.)discard;
    
    float lodge=nearHouse?1.-smoothstep(.71,1.,length((q-float2(39.,-47.))/float2(26.,6.45))):0.;
    float branch=smoothstep(.396,.571,.328*big.a+.419*ledge.r+.253*speck.g);
    if(lodge>.001){
        
        float4 twig=tex2Dlod(_WI_Scumble,float4(q*.129+float2(.27,-.14),0.,3.07));
        float limb=.48*sin(1.477*q.x-1.05*q.y+twig.g*7.414)+.38*cos(q.y*2.573+q.x*.679+twig.r*6.32)+.111*sin(q.x*4.28+q.y*3.41);
        float leaf=smoothstep(.256,.761,.528*twig.g+.231*twig.b+.241*twig.a);
        branch=smoothstep(-.353,.516,limb+.48*(leaf-.51));
        sun*=1.-.673*branch*lodge;
    }
    if(nearHouse && q.y>-52. && q.y< -47. && q.x>25. && q.x<59.5){
        float steps=abs(WI_Mod(q.x-32.97+5.175,10.35)-5.175);
        m.r=max(m.r,-(q.y+49.42)+.189*(ledge.g-.5));
        m.r=min(m.r,max(steps-.765,-51.12-q.y));
    }
    float occlusion=1.-.701*dark.g;
    if(nearHouse && q.x>25. && q.y> -64. && q.x<61. && q.y< -50.){
        float shadow=0.;
        for(int i=0;i<3;i++){
            float2 px=q-float2(31.59+float(i)*10.35,-56.);
            float2 uv=(px+float2(5.52644,8.4248))/14.;
            float h=_WI_eaves.SampleLevel(WI_linear_clamp_sampler,uv,0.).r*7.-1.;
            shadow=max(shadow,smoothstep(-.763,-.712,h));
            float2 r=abs(px+float2(.584,-.442))-float2(3.693,3.447);
            occlusion*=.37+.63*smoothstep(-.51,.751,max(r.x,r.y));
        }
        hard_key*=1.-.921*shadow;
    }
    float2 bound=abs(q-float2(2.,-1.))-float2(56.,29.);
    float apron=1.-smoothstep(1.,9.,length(max(bound,((float2)(.0)))));
    if(nearHouse&&apron>.001){
        float3 contacts=_WI_datum.Sample(WI_trilinear_clamp_sampler,(q+float2(62.,33.))/float2(128.,64.)).rgb;
        float local=lerp(1.,dot(contacts,float3(.63,.26,.11)),apron);
        hard_key*=quarry(p,n);
        occlusion*=.108+.892*pow(local,1.537);
    }
    
    
    float lead=.61*stroke.r+.39*stroke.a;
    float shoulder=m.r+.12*(speck.r-.5)+.08*(details.b-.39);
    float stone=1.-smoothstep(-.043,.056,shoulder);
    float track=1.-smoothstep(-.419,.584,m.g+.35*(speck.b-.47)+.59*(stroke.r-.5));
    float drift=lead-.5;
    float3 meadow=bank_green(b,lead)*lerp(((float3)(1.)),float3(.704,.888,1.254),belvedere(q));
    float patch=smoothstep(.36,.708,.47*stroke.a+.291*speck.r+.239*stipple.a);
    meadow*=lerp(float3(.77,.827,.961),float3(1.25,1.196,.955),patch);
    float fray=smoothstep(.59,.812,.707*details.b+.293*speck.a);
    float bladelet=smoothstep(.511,.786,.69*details.g+.31*stipple.b);
    float mass=smoothstep(.336,.621,.489*speck.g+.511*stipple.r);
    meadow*=lerp(float3(.883,.934,1.011),float3(1.117,1.046,.906),mass);
    meadow+=float3(.061,.072,.014)*fray+float3(.045,.062,.009)*bladelet;
    float stroke0=smoothstep(.43,.691,.664*speck.g+.336*stipple.a);
    float dabs=smoothstep(.361,.625,.43*details.g+.34*speck.b+.23*details.b);
    meadow*=.826+.153*stroke0+.223*dabs;
    float loam=1.-smoothstep(.198,.483,.414*speck.a+.419*stroke.r+.167*details.a);
    meadow=lerp(meadow,float3(.044,.122,.038),loam*.22);
    meadow*=.911+.123*smoothstep(.311,.626,.49*speck.b+.51*details.a);
    float bloom=b.r*smoothstep(.336,.611,b.b+.628*drift+.047*sin(.37*q.y+stroke.r*6.142));
    if(q.x>=-336.&&q.x<=-16.&&q.y>=28.&&q.y<=268.){
        float2 lookup=(q-float2(-336.,28.))/float2(320.,240.);
        float3 marks=_WI_bedprint.SampleBias(WI_trilinear_clamp_aniso4_sampler,lookup,.45).rgb;
        float stamp=max(marks.r,marks.g);
        float head=smoothstep(.038,.659,stamp);
        float straw=smoothstep(.043,.237,marks.g-.739*marks.r);
        float downslope=smoothstep(.56,.85,n.y);
        float far=smoothstep(27.,95.,depth);
        float3 stems=lerp(float3(.296,.103,.491),float3(.671,.321,.847),sat(.71*stroke.r+.29*speck.a));
        float3 ink=lerp(stems,float3(.908,.736,.389),straw);
        meadow=lerp(meadow,float3(.039,.109,.052),marks.b*downslope*.817);
        float cluster=downslope*smoothstep(.005,.473,stamp+.29*marks.b)*(1.-smoothstep(23.,61.,depth));
        occlusion*=1.-.36*cluster;
        sun*=1.-.313*cluster;
        meadow=lerp(meadow,ink,(.037+.619*far)*downslope*head*(1.-.347*smoothstep(153.,424.,depth)));
        meadow=lerp(meadow,stems,bloom*downslope*(.025+.417*smoothstep(21.,91.,depth)));
    }else{
        meadow=lerp(meadow,float3(.392,.232,.564),bloom*(.041+.382*smoothstep(9.,76.,depth)));
    }
    float3 ochre=lerp(float3(.222,.151,.086),float3(.545,.391,.193),sat(.12+.74*lead+.189*speck.r));
    float track_light=1.-smoothstep(.64,1.,length((q-float2(-169.,149.))/float2(146.,95.)));
    ochre+=float3(.097,.081,.054)*track_light;
    float cut=smoothstep(.599,.765,stipple.r*.713+speck.r*.287);
    track*=1.-.326*cut*smoothstep(-1.21,-.13,m.g);
    float pebbles=smoothstep(.69,.855,.74*details.a+.26*details.r);
    ochre*=.912+.144*stipple.a+.173*pebbles;
    float3 verge=lerp(meadow,ochre,track);
    float wet=1.-smoothstep(-.22,1.39,m.b+.419*(speck.r-.5));
    verge=lerp(verge,float3(.152,.194,.114)*(.73+.55*lead),wet*.746);
    float beach=1.-smoothstep(1.4,7.61,p.y-SEA);
    float crag=max(1.-smoothstep(.631,.862,n.y),beach);
    if(crag>.002){
        float2 cliff=float2(q.x-.59*q.y,q.y*.27+p.y);
        float4 mass=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,cliff*.029);
        float4 slice=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,cliff*float2(.042,.109)+mass.ra*.013);
        float polarity=smoothstep(.247,.714,.64*mass.a+.36*slice.r);
        float3 rock=lerp(float3(.158,.142,.164),float3(.336,.292,.243),polarity);
        float marks=smoothstep(.53,.688,.43*slice.a+.57*mass.r);
        rock*=.877+.187*marks+.066*slice.b;
        float moss=smoothstep(.387,.763,.68*n.y+.52*mass.r+.17*stroke.r-.31)*smoothstep(-44.,-26.,p.y);
        rock=lerp(rock,meadow*.863,moss*.847);
        rock=lerp(rock,float3(.512,.451,.318),smoothstep(.44,.954,n.y)*beach*.724);
        verge=lerp(verge,rock,crag);
        n=normalize(n+float3(mass.r-.5,slice.a-.5,mass.a-.5)*.128*crag);
    }
    if(stone>.001){
        float4 cobble=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*.201+big.rg*.133);
        if(lodge>.0)cobble=lerp(cobble,_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.082,.089)+(big.rg-.5)*.005+(ledge.rg-.5)*.002),lodge);
        float3 sand=lerp(float3(.123,.119,.124),float3(.378,.383,.406),cobble.a);
        sand=lerp(sand,float3(.073,.079,.072),(1.-smoothstep(.21,.66,cobble.b)));
        
        
        
        float2 st_uv=q*.201+big.rg*.133;
        float2 sun_step=float2(-.0047,.00422);
        float notch_lo=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,st_uv-sun_step).b;
        float notch_hi=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,st_uv+sun_step).b;
        float lip=clamp((notch_lo-notch_hi)*1.77,-1.,1.)*(1.-lodge);
        float scoop=1.-smoothstep(.17,.454,cobble.b);
        float3 gild=lerp(float3(.846,.884,1.023),float3(1.064,1.006,.911),smoothstep(.16,.76,cobble.a));
        sand*=gild*(.678+.418*w+.087*speck.g);
        sand*=1.-.317*scoop+.318*lip;
        sand+=float3(.032,.031,.021)*max(.0,lip);
        float4 cut_stone=details-.5;
        sand*=((float3)(1.))+float3(.236,.221,.184)*cut_stone.a;
        sand=lerp(sand,sand*float3(.367,.65,.389),.641*scoop*smoothstep(.46,.753,ledge.g+.111*cut_stone.a));
        if(depth<49.){
            float4 patina=tex2D(_WI_Scumble,q*1.161+ledge.gr*.196);
            float near=1.-smoothstep(8.,49.,depth);
            float moss=smoothstep(.597,.838,.413*patina.g+.286*speck.g+.301*ledge.r);
            float damp=moss*(1.-smoothstep(.044,.54,cobble.b))+moss*.219;
            float rim=smoothstep(.172,.338,cobble.b)*(1.-smoothstep(.338,.429,cobble.b));
            sand=lerp(sand,sand*float3(.564,.733,.297),damp*near);
            sand*=1.+near*(.348*(patina.g-.493)+.124*(cobble.a-.5)+rim*.098);
        }
        float3 edge=lerp(float3(.69,.764,.724),float3(.81,.871,.655),speck.r);
        sand*=lerp(edge,((float3)(1.)),.68+.32*smoothstep(.0,.98,-m.r));
        float verge_grass=smoothstep(-.523,-.066,m.r)*(1.-smoothstep(.363,.687,speck.r+.477*(ledge.g-.54)));
        sand=lerp(sand,meadow,verge_grass*.547);
        n=normalize(n+float3(.5-cobble.x,0.,.5-cobble.y)*(.604-.317*lodge)*stone);
        sand*=lerp(((float3)(1.)),float3(1.37,1.254,1.213),lodge);
        if(lodge>.001){
            
            
            float iron=smoothstep(.136,.363,cobble.b);
            float edge0=smoothstep(.182,.321,cobble.b)*(1.-smoothstep(.521,.837,cobble.b));
            float lip0=smoothstep(-.128,.087,cobble.r-.623*cobble.g-.187);
            float3 sett=lerp(float3(.128,.107,.107),float3(.363,.38,.416),smoothstep(.195,.929,cobble.a));
            sett*=float3(.971,.984,1.048)*(.864+.247*ledge.r+.111*speck.g);
            sett=lerp(float3(.071,.064,.072),sett,iron)+float3(.529,.497,.493)*edge0*(.211+.789*lip0);
            sett*=1.-.35*edge0*(1.-lip0);
            sand=lerp(sand,sett,lodge*.972);
        }
        verge=lerp(verge,sand,stone);
    }
    float snow=rime(q);
    float thatch=(1.-stone)*(1.-track)*(1.-crag)*(1.-wet*.9);
    verge=frost_coat(verge,snow*smoothstep(.527,1.089,n.y+.36*drift));
    float2 apron_edge=abs(q-float2(40.432,-50.659));
    float porch_pool=(1.-smoothstep(15.58,18.88,apron_edge.x))*(1.-smoothstep(2.68,4.31,apron_edge.y));
    sun*=hard_key*moving_shade(p);
    if(thatch>.01){
        float2 footprints=_WI_rose_roots.SampleBias(WI_trilinear_repeat_aniso4_sampler,q/78.4,.313).rg;
        float actual=thatch*(1.-smoothstep(14.,38.4,depth));
        occlusion*=1.-.487*actual*footprints.x;
        sun*=1.-.493*actual*footprints.y;
        float grove0=smoothstep(.114,.783,dark.r);
        float brush=.568*speck.r+.432*stipple.g;
        sun*=1.-.21*thatch*(1.-smoothstep(.177,.59,lead));
        occlusion*=1.-thatch*grove0*(.09+.327*smoothstep(.28,.642,brush));
    }
    float3 lamp=rp_wick(p,n,normalize(_WI_island_view-p),.31);
    float practical=dark.b*(1.-porch_pool*.746)*.207+1.064*lamp.x;
    float3 WI_GLight=shade_watercolour(verge,n,sun,occlusion,practical,.36,lead)*footshadow(p);
    WI_GLight*=1.-.142*thatch*WI_GetNight();
    WI_GLight+=float3(1.18,.651,.27)*lamp.y*lerp(.173,1.724,WI_GetNight());
    
    
    if(nearHouse&&WI_GetNight()>.001&&abs(p.x+.3)<8.12&&p.z>9.51&&p.z<18.21){
        float3 delta=float3(p.x<-.3?-3.13:2.53,2.84,10.077)-p;
        float ground_pool=smoothstep(.1,.841,dot(n,normalize(delta)))*exp2(-.117*dot(delta.xz,delta.xz));
        ground_pool*=smoothstep(9.51,10.141,p.z)*smoothstep(-1.147,-.267,p.y);
        float sheen=pow(rp_clamp(dot(n,normalize(normalize(delta)+normalize(_WI_island_view-p)))),19.);
        WI_GLight+=float3(1.,.577,.272)*ground_pool*WI_GetNight()*(.511*verge+.092*sheen)*occlusion;
    }
    
    float ash=smoothstep(.211,.75,stipple.a);
    WI_GLight*=1.+(ash-.527)*.136*stone-.085*track;
    WI_GLight*=1.-porch_pool*(1.-stone)*.216;
    if(lodge>.001){
        float pale=lodge*stone*sun*(1.-WI_GetNight());
        float vein=smoothstep(.285,.71,_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.082,.089)+(big.rg-.5)*.005+(ledge.rg-.5)*.002).b);
        float splash=1.-smoothstep(.7,2.524,abs(q.y+46.56-.37*sin(q.x*1.093)));
        float cover=smoothstep(.143,.728,.56+.44*sin(q.x*.62+q.y*.177+2.86*big.r)+.54*(branch-.5)+.26*(ledge.r-.48));
        float dappling=lodge*stone*splash*cover;
        float spot=smoothstep(.212,.743, .817*branch+.183*big.r);
        WI_GLight+=pale*float3(.331,.321,.327)*(.433+.382*ledge.r)*(.567+.433*vein);
        WI_GLight=lerp(WI_GLight,WI_GLight*float3(.311,.351,.389)+float3(.012,.018,.024)*(1.-WI_GetNight()),.927*dappling);
        WI_GLight+=lodge*stone*WI_GetNight()*float3(.067,.062,.129)*(.072+.711*sun)*(.687+.313*vein)*(1.-cover*splash*.763);
        WI_GLight+=porch_pool*float3(.128,.184,.019)*sun*(1.-stone)*(1.-.87*WI_GetNight());
        WI_GLight*=1.-lodge*porch_pool*(1.-stone)*(.39*spot+.063*(1.-sun));
    }
    if(abs(q.x+180.)<78.&&abs(q.y-18.)<78.){
        WI_GLight=bank_light(WI_GLight,p,.57*ledge.g+.28*big.g+.15*speck.g);
    }
    if(p.y<POOL+.21){
        float2 delta=abs(q-LAKE);
        float surface=(delta.x<85.&&delta.y<65.)?POOL:SEA;
        float wet=surface-p.y;
        if(wet> -.173){
            float moving=1.-rime(q);
            float2 flow=float2(.051,.037)*TIME*(_WI_StandaloneLake>.5?1.:moving);
            float4 net=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*.126+(ledge.rg-.5)*.181+flow+big.rg*.216);
            float4 crossnet=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*.173-flow.yx+ledge.ba*.244+net.rg*.071);
            float rays=1.-smoothstep(.094,.312,min(net.b,crossnet.b+.037));
            if(_WI_StandaloneLake>.5&&moving<1.){
                float4 fixedA=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*.126+(ledge.rg-.5)*.181+big.rg*.216);
                float4 fixedB=_WI_setts.Sample(WI_trilinear_repeat_aniso4_sampler,q*.173+ledge.ba*.244+fixedA.rg*.071);
                rays=lerp(1.-smoothstep(.094,.312,min(fixedA.b,fixedB.b+.037)),rays,moving);
            }
            float sunlit=exp2(-max(.0,wet)*.094);
            float3 silt=lerp(float3(.055,.089,.071),float3(.184,.141,.084),.411*speck.g+.589*ledge.r);
            float3 bed=silt*float3(.412,.827,1.06)*(.38+.93*sunlit);
            float focused=rp_caustic(q,flow,moving);
            bed+=float3(.179,.421,.325)*(.227*rays+.84*focused)*sunlit*sun*(.29+.63*moving);
            bed*=.611+.418*sun;
            bed*=lerp(((float3)(1.)),float3(.126,.188,.416),WI_GetNight());
            WI_GLight=lerp(WI_GLight,bed,smoothstep(-.16,.33,wet));
        }
    }
    WI_GLight=gate_tone(WI_GLight,p);
    WI_GLight=scenic_air(WI_GLight,p,depth);
    #if !defined(WI_WATER_RETURN)
    // The original one-metre contact height field ends at +/-512 m.
    // Match its very last ring to water beyond the playable floor.
    [branch] if(_WI_SubmergedSky>1.5&&_WI_island_view.y< -56.){
        float rim=smoothstep(498.,512.,max(abs(p.x),abs(p.z)));
        WI_GLight=lerp(WI_GLight,WI_SeaMist(-56.-_WI_island_view.y,
            (p.y-_WI_island_view.y)/max(.001,depth)),rim);
    }
    #endif
    ALBEDO=WI_GLight;
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_position:TEXCOORD2;
    float3 wig_normal_land:TEXCOORD3;
    float wig_uphill:TEXCOORD4;
    #if defined(WI_STEM_BATCH) || defined(LOD_FADE_CROSSFADE)
    nointerpolation float3 wiRank:TEXCOORD15;
    #endif
    UNITY_VERTEX_OUTPUT_STEREO
};
NatureOutput NatureVert(NatureInput source)
{
    NatureOutput o;
    UNITY_SETUP_INSTANCE_ID(source);
    UNITY_INITIALIZE_OUTPUT(NatureOutput,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    if(!WI_SetupRoot(source,false))
    {
        o.svpos=float4(2.,2.,2.,1.);
        return o;
    }
    WI_GVertex(source.vertex.xz);
    o.wig_position=wig_position;
    o.wig_normal_land=wig_normal_land;
    o.wig_uphill=wig_uphill;
    POSITION=WI_Mul(PROJECTION_MATRIX,WI_Mul(VIEW_MATRIX,float4(wig_position,1.)));
    WI_ReflectionWave(wig_position);
    #if defined(WI_STEM_BATCH)
    o.wiRank=float3(paper_origin(MODEL_MATRIX[3].xz),unity_ObjectToWorld._m11);
    #elif defined(LOD_FADE_CROSSFADE)
    o.wiRank=float3(0.,0.,unity_LODFade.x);
    #endif
    o.svpos=POSITION;
    o.coords=UV;
    o.tint=COLOR;
    return o;
}
float4 NatureFrag(NatureOutput incoming, bool front:SV_IsFrontFace):SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(incoming);
    CAMERA_POSITION_WORLD=WI_G(_WorldSpaceCameraPos);
    TIME=_Time.y;
    COLOR=incoming.tint;
    FRONT_FACING=front;
    FRAGCOORD=incoming.svpos;
    UV=incoming.coords;
    ALPHA=1.;
    #if defined(WI_STEM_BATCH)
    // Both sides address the same root and the same rank tile. Incoming
    // keeps ranks below the cut. Outgoing keeps their exact complement.
    [branch] if(incoming.wiRank.z>1.){
        float rank=paper_screen(FRAGCOORD.xy+incoming.wiRank.xy);
        bool leaving=incoming.wiRank.z>=2.;
        float cut=2.*(incoming.wiRank.z-(leaving?2.:1.));
        clip(leaving?rank-cut:cut-rank);
    }
    #elif defined(LOD_FADE_CROSSFADE)
    float amount=incoming.wiRank.z;
    float rank=paper_screen(FRAGCOORD.xy);
    clip(amount-(amount>0.?rank:-rank));
    #endif
    wig_position=incoming.wig_position;
    wig_normal_land=incoming.wig_normal_land;
    wig_uphill=incoming.wig_uphill;
    #if defined(WI_WATER_RETURN)
    clip(wig_position.y-POOL+.024);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    WI_GFragment();
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_position);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
