// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
// These source sheets are world-space geometry, never a root-table instance.
#define WI_STATIC_SHEET 1
#include "Instances.cginc"
#if defined(WI_OPEN_SEA)
static const float _WI_basin=0.;
#elif defined(WI_SPRING)
static const float _WI_basin=2.;
#else
float _WI_basin;
#endif
static const float _WI_unveiled=0.;
Texture2D _WI_shards;
static float3 wig_pos;
static float wig_riverbed;
static float2 wig_st;
static float2 wig_shelf;













float _WI_AerialSea;
float3 WI_SkyRim()
{
    return _WI_AerialSea>.5?float3(.654,.865,1.062):float3(.653,.864,1.063);
}
float WI_Crest(float2 cell)
{
    float2 t=cell*(16./3.);
    float wave=sin(dot(t,float2(.27,.71))+TIME*1.92)*.196+cos(dot(t,float2(.22,-.304))+TIME*.91)*.138;
    return wave*smoothstep(-1.,3.,SEA-y_at(t));
}
float WI_SeaClearance(float rise,float eye)
{
    // Smooth positive part, exact outside the 6 cm shoulder. Keep the
    // entire 23 mm near rectangle clear, including its steepest corner.
    float side=eye<0.?-1.:1.;
    float excess=max(0.,side*(rise-eye)+.075+.03);
    float band=min(excess,.06);
    return side*(excess-band*(1.-band/.12));
}
float WI_SeaWave(float2 vertex,float wave)
{
    float3 eye=_WI_island_view;
    float altitude=eye.y-SEA;
    [branch] if(_WI_StandaloneLake>.5&&abs(altitude)<.44){
        float span=max(abs(eye.x),abs(eye.z));
        float outside=smoothstep(502.,511.,span);
        float range=length(vertex-eye.xz);
        float radius=lerp(7.7,96.5,outside);
        [branch] if(range<radius+10.){
            float shift=WI_SeaClearance(wave,altitude);
            [branch] if(outside<1.){
                // The inner 192 x 192 grid uses the NE-SW diagonal of each
                // 16/3 m square. Interpolate the *actual* wave under the
                // eye. Translating this triangle preserves the wave slope.
                // Evaluating a continuous sine at the eye would not.
                float2 cell=eye.xz*(3./16.);
                float2 origin=floor(cell);
                float2 f=cell-origin;
                float stepCell=f.x+f.y>1.?-1.:1.;
                if(stepCell<0.){origin+=1.;f=1.-f;}
                float h0=WI_Crest(origin);
                float h1=WI_Crest(origin+float2(stepCell,0.));
                float h2=WI_Crest(origin+float2(0.,stepCell));
                float level=h0+f.x*(h1-h0)+f.y*(h2-h0);
                // Outside the island grid the open-ocean triangles have
                // longer edges and no common lattice. Bound each endpoint.
                shift=lerp(WI_SeaClearance(level,altitude),shift,outside);
            }
            wave-=shift*(1.-smoothstep(radius,radius+10.,range));
        }
    }
    return wave;
}
void WI_GVertex(){
    float3 p=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    float h=y_at(p.xz);
    if(((int)_WI_basin)==0){
        float2 t=p.xz;
        float a=sin(dot(t,float2(.27,.71))+TIME*1.92)*.196+cos(dot(t,float2(.22,-.304))+TIME*.91)*.138;
        VERTEX.y+=WI_SeaWave(t,a*smoothstep(-1.,3.,p.y-h));
        p.y=VERTEX.y;
    }else if(((int)_WI_basin)==2){
        float bury=.081*(1.-smoothstep(POOL+.06,POOL+.51,p.y));
        VERTEX.y-=bury;
        p.y-=bury;
    }
    wig_shelf=p.xz;
    // The outer three rings span the full view-distance haze from
    // every legal eye, including along the diagonals. Leave every
    // point of the playable ocean and the first safety ring alone.
    float side=max(abs(p.x),abs(p.z));
    [branch] if(_WI_AerialSea>.5&&_WI_basin<.5&&side>1396.){
        float ring=saturate((side-1396.)/204.);
        p.xz*=1.+ring*ring*(5540.*rsqrt(dot(p.xz,p.xz))-1.);
    }
    else if(_WI_AerialSea<.5&&_WI_StandaloneLake>.5&&_WI_basin<.5&&side>1328.&&_WI_island_view.y>265.){
        float flight=smoothstep(265.,855.,_WI_island_view.y);
        float towards=max(0.,1.41421356237*side*rsqrt(dot(p.xz,p.xz))-1.);
        p.xz*=1.+flight*smoothstep(1328.,1416.,side)*towards;
    }
    wig_pos=p;
    wig_riverbed=h;
    wig_st=UV;
}

float split_sheet(float2 f,float2 p1,float2 p2) {
    float2 axis=p2-p1;
    return length(f-p1-axis*clamp(dot(f-p1,axis)/dot(axis,axis),0.,1.));
}
void WI_GFragment(){
    float3 p=wig_pos;
    float3 v=normalize(_WI_island_view-p);
    float d=length(p-_WI_island_view);
    #if defined(WI_OPEN_SEA)
    // Well past the final smoothstep endpoints at 1464 m and .061
    // elevation, the authored water colour is exactly the sky colour.
    [branch] if(_WI_island_view.y>=SEA-.02&&d>1480.&&v.y<.055){
        ALBEDO=lerp(WI_SkyRim(),float3(.026,.064,.162),WI_GetNight());
        return;
    }
    #endif
    float sea=float(((int)_WI_basin)==0);
    const float lake=0.;
    float brook=float(((int)_WI_basin)==2);
    float frozen=(_WI_StandaloneLake>.5?1.:WI_GetIce())*brook*rime(p.xz);
    // Never scale elapsed time by a changing ice fraction. Even a
    // fraction of a second of transition used to rewind hours of ripples.
    #if defined(WI_LAKE_SOLID)
    const float time=0.;
    #else
    float time=_WI_StandaloneLake>.5?TIME:TIME*(1.-frozen);
    #endif
    float2 q=p.xz;
    float2 u=q;
    if(((int)_WI_basin)==2)u=float2(wig_st.x,wig_st.y-time*.79);
    float2 uv=u*lerp(.17,.057,sea);
    float4 big=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*.414+time*float2(.019,.024));
    if(((int)_WI_basin)==0){
        float4 surge=_WI_paper.Sample(WI_trilinear_repeat_sampler,float2(q.x*.0031-q.y*.00227,q.y*.0031+q.x*.00227)+time*float2(.00086,.00177));
        float4 swell=_WI_paper.Sample(WI_trilinear_repeat_sampler,float2(.00114*q.x+.00157*q.y,.00133*q.y-.00122*q.x)+surge.rg*.024);
        float outer=smoothstep(51.,246.,d);
        surge=lerp(surge,swell,.382);
        uv+=outer*(surge.gr-.5)*.746;
        big=lerp(big,surge,outer*.591);
    }
    float4 rip=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*float2(.93,1.933)-time*float2(.047,.017)+big.rg*.159);
    float4 r2=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*float2(2.41,3.12)+time*float2(.013,.086)-rip.gr*.091);

    
    float2 reach=lerp(u*.127,u*.034,sea);
    float4 wind=rp_field(RP_WATER,reach+time*float2(.009,-.029));
    float4 crosswind=rp_field(RP_WATER,float2(.807*reach.x+.591*reach.y,-.591*reach.x+.807*reach.y)*2.46+time*float2(-.027,.061));
    #if !defined(WI_LAKE_SOLID) && !defined(WI_LAKE_LIQUID)
    // Blend samples, never coordinates. Keep both endpoints identical to
    // the authored animation and the time-zero ice plate respectively.
    if(_WI_StandaloneLake>.5&&sea<.5&&WI_GetIce()>0.){
        float2 still=brook>.5?wig_st:q;
        float2 sp=still*.17;
        float4 a=_WI_paper.Sample(WI_trilinear_repeat_sampler,sp*.414);
        float4 b=_WI_paper.Sample(WI_trilinear_repeat_sampler,sp*float2(.93,1.933)+a.rg*.159);
        float4 c=_WI_paper.Sample(WI_trilinear_repeat_sampler,sp*float2(2.41,3.12)-b.gr*.091);
        float2 sr=still*.127;
        float4 w=rp_field(RP_WATER,sr);
        float4 h=rp_field(RP_WATER,float2(.807*sr.x+.591*sr.y,-.591*sr.x+.807*sr.y)*2.46);
        big=lerp(big,a,frozen);
        rip=lerp(rip,b,frozen);
        r2=lerp(r2,c,frozen);
        wind=lerp(wind,w,frozen);
        crosswind=lerp(crosswind,h,frozen);
    }
    #endif
    float2 tn=(big.gr-.5)*.243+(rip.rg-.5)*.187+(r2.aa-.5)*.061;
    float2 swash=wind.rg+.482*float2(.807*crosswind.r-.591*crosswind.g,.591*crosswind.r+.807*crosswind.g);
    tn=tn*(.709+.217*frozen)+swash*(.088+.075*sea+.056*brook)*(1.-frozen)*(.497+.503*(1.-smoothstep(71.,237.,d)));
    float3 n=normalize(float3(tn.x,1.,tn.y)*float3(.45+sea+.44*brook,1.,.47+sea+.39*brook));
    float diff=dot(v,n);
    float view=sat(diff);
    float layer=p.y-y_at(q);
    float3 refl=reflect(-v,n);
    float4 shoals=_WI_shade.Sample(WI_trilinear_clamp_sampler,((q/1024.333+.5)*(3073./3076.)));
    if(((int)_WI_basin)==0)shoals.a*=1.-smoothstep(10.,23.,layer);
    float3 density=shoals.rgb;
    float sun=1.-smoothstep(.21,.93,density.r)*.866;
    #if defined(WI_OPEN_SEA)
    // The canopy map is fully faded at 511 m projected. At sea
    // level the maximum horizontal shift including normals is <35 m.
    float2 shade0=0.;
    [branch] if(max(abs(p.x),abs(p.z))<548.)shade0=rp_sky_shadow(p,n);
    #else
    float2 shade0=rp_sky_shadow(p,n);
    #endif
    float character_shadow=moving_shade(p);
    sun=rp_dapple(p,shade0,sun)*rp_cloud(p)*character_shadow;
    float gloss=pow(sat(dot(refl,SUN)),128.)*2.41;
    float curl=(.38*big.g+.29*rip.r+.33*r2.r);
    float pattern=smoothstep(.661,.714,curl);
    float bank=smoothstep(-.066,lerp(.86,7.,sea),layer+.14*(curl-.5));
    float deep=smoothstep(1.,lerp(6.,23.,sea),layer);
    float skim=1.-smoothstep(.1,1.,view);
    float evening=WI_GetNight();
    float3 surface=lerp(float3(.31,.769,.665),float3(.023,.268,.324),bank);
    surface=lerp(surface,float3(.011,.072,.164),deep);
    surface*=.837+.24*big.r+.086*rip.r;
    float3 clouds=lerp(float3(.508,.757,.966),float3(.073,.36,.641),sat(refl.y+.032));
    float3 shine=clouds;
    if(((int)_WI_basin)>0){
        float3 bed=lerp(float3(.214,.186,.103),float3(.296,.393,.182),smoothstep(.43,.62,big.g));
        float3 clear=lerp(float3(.049,.179,.119),float3(.013,.083,.109),deep);
        surface=lerp(bed,clear,bank)*(.805+.274*rip.r+.134*r2.g);
        surface*=.386+.638*sun;
        shine=lerp(float3(.035,.099,.057),clouds,sat(.237+refl.y*1.147));
    }
    surface*=lerp(((float3)(1.)),float3(.101,.196,.401),evening);
    shine*=lerp(((float3)(1.)),float3(.061,.114,.218),evening);
    
    float glimmer=smoothstep(.42,.486,pattern+smoothstep(.48,.755,curl)*.484)*.284;
    if(((int)_WI_basin)==0){
        // Two nested smoothsteps squeeze the 10%-90% glint into .0022
        // of curl. At a swimmer's eye, one passing grain could flash across
        // most of the foreground. Integrate the finer paper layers over
        // their measured pigment distribution, retaining the original mean,
        // large strokes, water normals, shore foam and the far response.
        if(_WI_StandaloneLake>.5&&d<.60){
            float broad=.38*big.g;
            float low=smoothstep(.201,.483,broad);
            float middle=smoothstep(.391,.599,broad+.29*rip.r);
            float filtered=lerp(low,middle,smoothstep(.075,.31,d));
            glimmer=lerp(.284*filtered,glimmer,smoothstep(.19,.60,d));
        }
        float distant=smoothstep(86.,477.,d);
        glimmer*=1.-.752*distant;
        gloss*=1.-.34*distant;
        surface*=.873+.242*big.g;
    }
    float optical_path=max(.0,layer)/sqrt(.417+.583*view*view);
    float3 through=exp(-optical_path*lerp(float3(.71,.283,.313),float3(.323,.127,.071),sea));
    float2 bed_uv=(q+tn*min(1.419,optical_path)*.617);
    float4 grains=rp_field(RP_SOIL,bed_uv*.537);
    float3 fine_silt=lerp(float3(.196,.192,.09),float3(.377,.397,.239),sea);
    fine_silt*=1.+.37*grains.a-.21*grains.b;
    float net=smoothstep(.41,.867,abs(wind.a+.461*crosswind.b));
    float rays=rp_caustic(bed_uv+wind.rg*.014,time*float2(.051,.037),1.-frozen);
    net=lerp(net,rays,.776);
    fine_silt+=float3(.196,.314,.276)*rays*sun;
    fine_silt+=float3(.213,.318,.203)*net*(1.-frozen);
    fine_silt*=lerp(float3(.919,1.071,.976),float3(.098,.169,.394),evening)*(.326+.664*sun);
    float3 ink=lerp(float3(.008,.079,.091),float3(.008,.077,.232),sea);
    ink*=lerp(((float3)(1.)),float3(.071,.163,.331),evening);
    surface=lerp(surface,lerp(ink,fine_silt,through),(.37+.118*lake)*(1.-frozen));
    float3 sky_real=rp_radiance(((int)_WI_basin)==0?3:1,refl,1.21+.475*sea);
    float it=sea*.461+brook*.448+lake*(1.-_WI_unveiled)*.537;
    if(((int)_WI_basin)==0){
        
        
        float wig_shelf=smoothstep(.34,10.2,layer);
        surface*=lerp(float3(.788,1.028,.914),float3(.524,.783,.953),wig_shelf);
        float upwelling=(1.-deep)*(.281+.719*sun)*smoothstep(.083,.632,view);
        surface+=float3(.011,.186,.148)*upwelling*(.811+.326*wind.a+.477*rays)*(1.-evening);
        float3 open_sky=lerp(float3(.375,.695,1.175),float3(.073,.272,.779),smoothstep(.052,.62,refl.y));
        shine=lerp(shine,open_sky,.66*(1.-evening));
    }
    if(!false)shine=lerp(shine,sky_real/(1.+sky_real*.25),it);
    float fresnel=.022+.977*pow(1.-view,4.87);
    float reflection=clamp(.042+.525*fresnel+.307*skim*skim+.174*lake+.083*brook,.03,.936);
    float3 base=lerp(surface,shine,reflection*(.719+.281*bank));
    if(((int)_WI_basin)==2){
        float fresh=pow(sat(dot(n,float3(.0,1.,.0))),4.);
        float3 rockbed=_WI_paper.Sample(WI_trilinear_repeat_sampler,q*.352+tn*.194).rgb;
        float3 silt=lerp(float3(.047,.182,.161),float3(.176,.276,.153),rockbed.g);
        float3 face=lerp(float3(.019,.143,.151),silt,1.-smoothstep(.27,.803,layer+.273*rockbed.r));
        base=lerp(base,face*(.369+.776*sun)*lerp(((float3)(1.)),float3(.09,.197,.337),evening),.611*fresh);
        base*=1.-.387*shoals.g;
        base+=float3(.087,.172,.143)*rays*sun*(1.-evening)*(1.-deep);
        base=lerp(base,shine*float3(.668,.892,.952),.169*skim*(1.-frozen));
    }
    if(false){
        float2 d0=shore_local(q);
        float pool=exp2(-sq((d0.x-14.4)*.124)-sq((d0.y+2.)*.177));
        float3 moss=float3(.039,.061,.012)*pool;
        float inlet=exp2(-sq((d0.x-12.4)*.077)-sq((d0.y-1.23)*.124));
        base*=1.-inlet*(.749-.603*pool);
        float3 shore=float3(.008,.016,.022)*(1.-.57*pool);
        base=base*lerp(float3(.768,.946,1.046),float3(1.067,1.077,.96),pool)
            +lerp(moss+shore,.079*shore+float3(.006,.014,.031)*pool,evening);
        
        float ray=_WI_paper.Sample(WI_trilinear_repeat_sampler,d0*float2(.471,.117)+float2(.024*time,0.)+big.gr*.21).g;
        float ring=smoothstep(.643,.801,ray+.162*glimmer)*smoothstep(.134,.731,view+.18);
        float3 hue=lerp(float3(.598,.756,.351),float3(.487,.605,.793),big.g);
        base+=hue*ring*(.493+.374*pool)*(1.-.884*evening);
        base+=float3(.089,.172,.114)*glimmer*sun*(1.-.927*evening);
    }
    if(false&&frozen>.0){
        float4 field=_WI_shards.Sample(WI_trilinear_repeat_sampler,q*.054+big.rg*.035);
        float cracks=1.-smoothstep(.18,.31,field.b);
        float3 frost=lerp(float3(.137,.28,.463),float3(.378,.653,.812),big.r+cracks*.6);
        frost+=float3(.329,.464,.531)*cracks*smoothstep(.38,.57,rip.r)*.841;
        frost*=lerp(float3(.86,.95,1.),float3(.096,.183,.457),evening);
        float2 d0=shore_local(q);
        float wedge=smoothstep(.385,.75,big.g+.316*rip.a-.167);
        float sweep=exp2(-sq(.071*(d0.x-14.5))-.043*sq(d0.y+3.3));
        float edge=smoothstep(.287,.723,big.b+(.194*curl-.073))*(1.-bank);
        float3 silver=float3(.022,.079,.354)*sweep;
        frost+=silver*evening*(.413+.756*wedge);
        frost=lerp(frost,frost*float3(1.73,1.513,1.28),edge);
        float inlet_shade=exp2(-sq((d0.x-12.4)*.057)-sq((d0.y-1.23)*.086));
        float3 wiGL_line=lerp(((float3)(0.)),float3(.032,.051,.146),cracks)*inlet_shade*evening;
        float3 thin=lerp(frost,shine,.158+.417*skim)*(1.-.535*evening*inlet_shade)+wiGL_line;
        float taper=exp2(-sq((d0.x-14.3)*.106)-sq((d0.y+4.992)*.182));
        float shaft=exp2(-sq((d0.x-20.1)*.147)-sq((d0.y+6.68)*.137));
        float snow=smoothstep(.42,.644,big.g*.416+rip.r*.283+field.r*.23+.128*pattern);
        thin*=1.-.414*inlet_shade*evening;
        thin+=evening*(float3(.034,.099,.719)*taper*(.318+.754*snow)
                      +float3(.098,.217,.745)*shaft*(.46+.462*wedge)
                      +float3(.082,.036,.126)*sweep*(.12+snow));
        
        if(inlet_shade>.16){
            float2 plate=d0+float2(.047*(rip.r-.51),.031*(rip.b-.47))+.24*(big.rg-.53);
            float2 hinge=float2(10.25,1.942);
            float2 fork=float2(14.412,3.43);
            float2 far_tip=float2(17.592,.311);
            float crack=min(split_sheet(plate,float2(1.6,-1.879),hinge),split_sheet(plate,hinge,fork));
            crack=min(crack,split_sheet(plate,fork,far_tip));
            crack=min(crack,split_sheet(plate,fork,float2(12.16,6.94)));
            crack=min(crack,split_sheet(plate,far_tip,float2(17.171,-6.59)));
            crack=min(crack,split_sheet(plate,float2(6.92,.483),float2(9.591,-3.789)));
            float exposed=exp2(-sq((d0.x-10.24)*.104)-sq(d0.y*.211))*smoothstep(.189,.564,inlet_shade);
            float hair=1.-smoothstep(.003,.034,crack);
            float air=exp2(-sq(crack*7.991));
            thin*=1.-exposed*(.327+.279*smoothstep(.418,.636,big.r));
            thin+=lerp(float3(.47,.535,.635),float3(.163,.17,.486),evening)*exposed*(.424+.662*big.b)*(.736*hair+.337*air);
        }
        base=lerp(base,thin,frozen);
    }
    float ridge=layer+1.32*big.g+.85*rip.g;
    float foam=(1.-smoothstep(.57,2.1,ridge))*(.34+.55*pattern)+
        (1.-smoothstep(.034,.26,abs(ridge-1.53+.26*lerp(sin(curl*5.+time*1.46),sin(curl*5.),_WI_StandaloneLake>.5?frozen:0.))))*.6;
    if(((int)_WI_basin)==0){
        float chop=sin(q.x*.543+q.y*.887+5.*big.g+time*1.822);
        float edge=shoals.a+.257*(curl-.49)+.069*chop;
        float lace=(1.-smoothstep(.026,.243,abs(edge-.281)))*smoothstep(.018,.129,shoals.a);
        float nearrock=smoothstep(.018,.79,shoals.a);
        base*=((float3)(1.))-float3(.347,.454,.478)*nearrock;
        foam=max(foam,lace*(.189+.793*smoothstep(.358,.641,rip.r)) + nearrock*.442*pattern);
        foam+=.238*(1.-smoothstep(.037,.187,abs(edge-.098)))*smoothstep(.371,.671,r2.g)*smoothstep(.018,.164,shoals.a);
    }
    float3 white=lerp(float3(1.18,1.25,1.416),float3(.116,.247,.39),evening);
    base=lerp(base,white,clamp((foam*(sea+.129*brook)+glimmer*(.121+sea*.62+brook*.314))*sun,.0,.942));
    base+=float3(1.06,1.,.886)*gloss*sun*(1.-.87*evening);
    float edge_film=(1.-smoothstep(.027,.246,max(0.,layer+.086*wind.a)))*smoothstep(-.01,.045,layer);
    float facet=smoothstep(.59,.847,wind.b+.386*crosswind.a);
    float3 gleam=lerp(float3(1.14,1.122,.898),float3(.13,.23,.515),evening);
    float spark=pow(sat(dot(refl,SUN)),326.)*(1.-.893*evening);
    float bright_wind=smoothstep(.16,.616,wind.b-.428*crosswind.a);
    float crest=smoothstep(.17,.557,swash.x+.529*swash.y)*bright_wind;
    float narrow=smoothstep(.174,.517,swash.x+.513*swash.y-.23*wind.a)*smoothstep(.441,.721,rip.g);
    float vein0=crest*sat(.65-.46*sea)+narrow*(.177+.578*sea);
    float ridge_light=vein0*(.062+.471*skim)*(.61+.39*bank);
    base+=gleam*sun*(spark*.849+facet*(.031+.089*skim)+edge_film*(.098+.112*net)+ridge_light)*(1.-frozen);
    if(false){
        base+=float3(.081,.174,.129)*rays*through*sun*(1.-.966*evening);
        base*=lerp(((float3)(1.)),float3(.663,.839,.931),deep*(1.-frozen)*(.71+.29*sun));
    }
    if(false){
        
        
        
        float hollow=smoothstep(.411,3.74,optical_path);
        float3 body=base*lerp(float3(.968,1.053,.943),float3(.621,.956,1.11),hollow);
        float channel=smoothstep(.0,.564,wind.a*.771+crosswind.b*.389);
        float line0=smoothstep(.379,.712,swash.y)*smoothstep(-.02,.63,wind.a+swash.x);
        float reflection0=smoothstep(.016,.291,rp_luma(shine));
        body=lerp(body,shine*float3(.946,1.033,1.061),.167*reflection0*_WI_unveiled);
        body+=float3(.092,.197,.21)*(.17+.32*channel)*hollow*(.19+.81*sun)*(1.-.937*evening);
        body+=gleam*(.071+.224*skim)*line0*(.22+.717*sun);
        base=lerp(base,body,1.-frozen);
        float4 ice_lines=rp_field(20,p.xz*.287);
        base+=frozen*(.014+.021*ice_lines.a+.081*max(.0,ice_lines.b))*float3(.378,.666,1.132)*(1.-deep*.633);
    }
    
    
    if(frozen<.999){
        float2 bank_stroke=float2(u.x-.397*u.y,u.y+.124*u.x);
        float2 pen=bank_stroke*float2(.037,.189)*(.937-.617*sea);
        float4 scroll=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,pen+time*float2(.032,.023)+.061*big.rg);
        float ribbon=.661*scroll.r+.339*scroll.b;
        float fillet=smoothstep(.586,.763,ribbon)*smoothstep(.313,.639,big.r);
        float shoulder=smoothstep(.475,.635,.76*scroll.a+.24*rip.r);
        float3 line_colour=lerp(float3(.659,.963,.937),float3(.139,.281,.647),evening);
        float3 depth_colour=lerp(float3(.049,.376,.446),float3(.032,.153,.337),sea);
        float wind_light=fillet*(.229+.412*skim)*(.286+.714*sun);
        float3 value=lerp(base,depth_colour*(.436+.493*shoulder)*(.287+.713*sun)*(1.-.885*evening),(.049+.063*sea)*bank);
        value*=.958+.074*shoulder;
        base=lerp(base,value+line_colour*wind_light,1.-frozen);
    }
    [branch] if(evening>0.){
        float3 lamp_pool=rp_wick(p,n,v,.728);
        base+=float3(.971,.538,.213)*evening*(.684*lamp_pool.y+.041*lamp_pool.x);
    }
    if(!FRONT_FACING){
        float up=smoothstep(.614,.861,-diff);
        float spot=pow(sat(dot(-v,SUN)+tn.x*.081),38.);
        float3 veil=lerp(float3(.014,.166,.174),float3(.124,.594,.651),up);
        veil*=.68+.473*curl;
        veil+=float3(.651,.736,.607)*(spot+.31*glimmer)*sun;
        base=lerp(veil,veil*float3(.051,.121,.267),evening);
    }
    
    
    if(frozen>.001){
        float feet=footshadow(p);
        float body=character_shadow;
        base*=lerp(1.,feet*lerp(1.,body,.429-.248*evening),frozen);
    }
    float3 final=distance_wash(base,p);
    float far_limit=max(abs(wig_shelf.x),abs(wig_shelf.y));
    float marine=1.-smoothstep(1270.,1594.,far_limit);
    if(_WI_AerialSea>.5)marine=1.-smoothstep(1480.,3950.,length(p.xz-_WI_island_view.xz));
    marine*=1.-smoothstep(868.,1464.,d)*(1.-smoothstep(.061,.41,v.y));
    if(_WI_island_view.y>=SEA-.02)final=lerp(final,lerp(WI_SkyRim(),float3(.026,.064,.162),evening),sea*(1.-marine));
    ALBEDO=final;
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_pos:TEXCOORD2;
    float wig_riverbed:TEXCOORD3;
    float2 wig_st:TEXCOORD4;
    float2 wig_shelf:TEXCOORD5;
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
    WI_GVertex();
    o.wig_pos=wig_pos;
    o.wig_riverbed=wig_riverbed;
    o.wig_st=wig_st;
    o.wig_shelf=wig_shelf;
    POSITION=WI_Mul(PROJECTION_MATRIX,WI_Mul(VIEW_MATRIX,float4(wig_pos,1.)));
    #if defined(UNITY_REVERSED_Z)
    // The far end of the ocean can meet the sky depth before reaching
    // the painted horizon fade. Compress only that tail, beyond every
    // island solid (~1990 m and out on the .023 to 2170 m camera).
    // Keep x/y, perspective and world positions unchanged. A positive
    // intercept preserves increasing range, even past the far clip.
    if(_WI_StandaloneLake>.5&&_WI_basin<.5&&_ProjectionParams.z>=2169.&&_WI_island_view.y>=SEA-.02)
        POSITION.z=max(POSITION.z,_ProjectionParams.y*.04+POSITION.w*.0000005);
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
    wig_pos=incoming.wig_pos;
    wig_riverbed=incoming.wig_riverbed;
    wig_st=incoming.wig_st;
    wig_shelf=incoming.wig_shelf;
    // The sea has consistent upward winding. Keep SV_IsFrontFace
    // on that moving sheet: at swimming height the eye can look above
    // the horizon at the front of a wave or down at its underside.
    // The stream has mixed winding, so keep its elevation test.
    if(_WI_StandaloneLake<.5||_WI_basin>.5)FRONT_FACING=CAMERA_POSITION_WORLD.y>=wig_pos.y;
    WI_GFragment();
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
