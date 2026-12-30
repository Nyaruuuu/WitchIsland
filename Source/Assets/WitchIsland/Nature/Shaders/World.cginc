// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#ifndef WI_NATURE_WORLD
#define WI_NATURE_WORLD
#include "Assets/WitchIsland/Art/Shaders/Chroma.cginc"
#include "Assets/WitchIsland/Art/Shaders/Coordinates.cginc"
#include "Pinhole.cginc"
#if defined(WI_LAKE_SURFACE)
    // The regular variant still reads both time-varying global values.
    #if defined(WI_LAKE_LIQUID)
        float WI_ReadFixedIce(){return 0.;}
        #define WI_GetIce WI_ReadFixedIce
    #elif defined(WI_LAKE_SOLID)
        float WI_ReadFixedIce(){return 1.;}
        #define WI_GetIce WI_ReadFixedIce
    #endif
#endif
float _WI_SubmergedSky;
float3 WI_SeaMist(float depth,float elevation)
{
    float3 haze=lerp(float3(.006,.091,.124),float3(.002,.013,.041),WI_GetNight());
    haze*=.25+.75*exp2(-.12*depth);
    haze*=.58+.42*smoothstep(-.72,.6,elevation);
    return haze;
}
#define _WI_island_view WI_G(_WorldSpaceCameraPos.xyz)
#define _WI_island_feet WI_Contact().xyz
float3 WI_Mod(float3 x,float p){return x-p*floor(x/p);}
float2 WI_Mod(float2 x,float p){return x-p*floor(x/p);}
Texture2D _WI_rose_roots;
Texture2D _WI_relief;
Texture2D _WI_ways;
Texture2D _WI_grove;
Texture2D _WI_shade;
Texture2D _WI_paper;
Texture2D _WI_brush_map;
Texture2D _WI_wash_rank;





float3 rp_sward(float2 ground,float dist){
    
    
    float2 rooted=_WI_rose_roots.Sample(WI_trilinear_repeat_aniso4_sampler,ground/78.4).rg;
    float2 all_beds=ground/896.+.5;
    float2 dense=(ground+float2(352.,112.))/384.;
    float mixed=_WI_rose_roots.Sample(WI_trilinear_repeat_aniso4_sampler,all_beds).b;
    float scatter=_WI_rose_roots.Sample(WI_trilinear_repeat_aniso4_sampler,dense).a;
    float2 limits=min(dense,((float2)(1.))-dense);
    float mix0=smoothstep(.009,.038,min(limits.x,limits.y));
    float flower=lerp(mixed,scatter,mix0)*(1.-smoothstep(407.,448.,max(abs(ground.x),abs(ground.y))));
    return float3(rooted*(1.-smoothstep(24.576,38.4,dist)),flower*(1.-smoothstep(42.81,91.72,dist)));
}







static const float3 SUN=float3(-.46331174,.78269024,.41561788);
static const float2 LAKE=float2(-220.,-10.);
static const float POOL=-18.60;
static const float SEA=-56.;
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float y_at(float2 q){return _WI_relief.SampleLevel(WI_linear_clamp_sampler,q/1025.+.5,0.).r;}
float3 path_at(float2 q){return (_WI_ways.SampleLevel(WI_trilinear_clamp_sampler,q/1024.5+.5,0.).rgb-.5)*12.;}
float rime(float2 p){
    float dr=length((p-LAKE)*float2(1.,1.32));
    return WI_GetIce()*(1.-smoothstep(77.,107.,dr));
}
float3 pigment(float3 a){return a*a*(.865+a*.135);}


float3 stain(float3 paint,float3 norm,float WI_GLight,float ao,float lamp){
    float d=dot(norm,SUN);
    float layer=.572*max(.0,d)+.199*smoothstep(-.027,.241,d)+.229*smoothstep(.387,.779,d);
    float3 key=lerp(float3(1.877,1.483,.938),float3(.084,.171,.391),WI_GetNight());
    float3 dome=lerp(float3(.206,.31,.557),float3(.037,.068,.158),WI_GetNight());
    float3 ground=lerp(float3(.204,.184,.149),float3(.031,.036,.065),WI_GetNight());
    float3 fill=lerp(ground,dome,smoothstep(-.83,.74,norm.y));
    float3 fire=lerp(float3(1.,.553,.242),float3(1.,.41,.104),sat(lamp))*
        lerp(.409,3.54,WI_GetNight())*lamp;
    float wrap=1.-.236*smoothstep(.167,.834,WI_GLight);
    return paint*(key*layer*WI_GLight+((fill*(.976+.178*norm.y))*wrap+fire)*ao);
}
int rp_land_zone(float3 p){
    if(p.y< -44.)return 3;
    if(length(p.xz-LAKE)<86.)return 1;
    if(abs(p.x)<70.&&abs(p.z)<63.)return 0;
    if(p.z< -77.&&p.x<80.)return 37;
    if(p.x>81.&&p.z<20.)return 38;
    return 2;
}


float3 rp_scatter(float3 paint,float3 n,float3 v,float WI_GLight,float thin,float coverage){
    float back=pow(sat(dot(-v,SUN)*.71+.29),3.6);
    float low=smoothstep(-.02,.81,-dot(n,SUN));
    float rim=sq(1.-abs(dot(n,v)));
    float forward=(.116+.896*back+.244*rim)*(.52+1.03*low);
    float3 pigment0=paint*float3(1.452,1.137,.519);
    float3 wax=float3(.061,.079,.037)*rim*smoothstep(-.2,.593,dot(n,SUN));
    return (pigment0*forward+wax)*WI_GLight*coverage*(.27+.91*thin)*(1.-.917*WI_GetNight());
}

float3 gate_tone(float3 v,float3 p){
    float2 off=abs(p.xz-float2(-.3,23.));
    float apron=(1.-smoothstep(13.,36.,off.x))*(1.-smoothstep(11.,27.,off.y));
    float3 dark=v*float3(.836,.776,.92)+float3(.001,.003,.009);
    return lerp(v,dark,apron*WI_GetNight());
}

// An invisible controller casts no contact or directional shadow.
float moving_shade(float3 p){return 1.;}
float footshadow(float3 p){return 1.;}

float2 shore_local(float2 q){
    float2 d=q-float2(-193.,32.3);
    return float2(.742*d.x-.671*d.y,.671*d.x+.742*d.y);
}


float3 bank_light(float3 color,float3 p,float pattern){
    float2 q=shore_local(p.xz);
    float2 d=q-float2(21.,.6);
    float inside=1.-smoothstep(14.,33.,length(d*float2(.819,1.)));
    inside*=1.-smoothstep(-9.,3.,p.y);
    if(inside<.0001)return color;
    float leaf=smoothstep(.35,.668,pattern);
    float evening=WI_GetNight();
    float winter=WI_GetIce();
    float WI_GLight=exp2(-dot((q-float2(24.,-.64))*float2(.163,.16),(q-float2(24.,-.64))*float2(.163,.16)));
    float drift=exp2(-sq((q.x-31.)*.112)-sq((q.y+4.)*.224));
    float rim=exp2(-sq((q.x-21.8)*.174)-sq((q.y-2.493)*.277));
    float3 day=lerp(float3(.333,.504,.82),float3(.217,.347,.558),smoothstep(-2.,6.,q.y));
    float low=1.-smoothstep(-17.63,-14.69,p.y);
    float3 warmth=float3(3.004,2.579,1.009)*WI_GLight*(.424+1.17*leaf);
    warmth+=float3(.694,.632,.359)*drift;
    float3 pool=float3(.119,.14,.047)*WI_GLight*(.365+leaf*.548);
    float3 gold=float3(.031,.032,.017)*rim*(.02+.415*leaf);
    float close=1.-smoothstep(4.,12.,abs(q.x));
    float3 sun=color*(day+warmth*(.136+.864*low))+(pool+gold)*low;
    float shaft=exp2(-sq((q.x-28.)*.089)-sq((q.y+8.8)*.135));
    sun+=float3(.048,.081,.097)*drift;
    sun+=float3(.143,.163,.147)*shaft*(.164+.602*leaf)*(.293+.707*smoothstep(-19.,-12.776,p.y))*(1.-smoothstep(-14.3,-8.11,p.y));
    sun*=1.-.326*smoothstep(2.152,9.317,q.y);
    float3 blue=color*float3(.644,.629,.91);
    blue+=float3(.005,.015,.041)*rim*leaf*low;
    if(winter>.0){
        float gleam=exp2(-sq((q.x-26.6)*.128)-sq((q.y+2.)*.142));
        blue+=winter*gleam*(float3(.076,.168,.513)*(.236+.861*leaf)+color*float3(.516,.966,2.067))*(.143+.857*low);
        blue+=winter*float3(.019,.031,.106)*rim*low;
        
        
        float break0=exp2(-sq((q.x-27.85)*.099)-sq((q.y+9.686)*.203));
        float strip=exp2(-sq((q.x-23.07)*.17)-sq((q.y+4.783)*.223));
        float moon=exp2(-sq((p.y+15.043)*.237));
        float3 edge=lerp(float3(.086,.127,.644),float3(.241,.696,1.449),leaf*.771);
        blue*=float3(.749,.638,.827)+float3(.098,.122,.19)*break0;
        blue+=winter*edge*(strip*.51+break0*.71)*(.066+moon*.854);
        blue+=winter*float3(.121,.051,.173)*rim*low*(.196+.664*leaf);
    }
    
    
    float water_edge=close*(1.-smoothstep(2.7,8.7,p.y-POOL));
    float3 reflected=float3(.136,.284,.289)*sqrt(max(((float3)(.0)),color))*(.22+.65*leaf);
    sun+=reflected*water_edge;
    blue+=water_edge*reflected*float3(.116,.128,.236);
    return lerp(color,lerp(sun,blue,evening)*(1.-close*.312),inside);
}
float3 distance_wash(float3 WI_GLight,float3 p){
    float3 d=p-_WI_island_view;
    float v=length(d);
    float air=1.-smoothstep(4.,116.,.5*(_WI_island_view.y+p.y));
    float cloud=1.-exp2(-max(0.,v-21.)*(.000675+.00046*air));
    float height=sat((_WI_island_view.y-65.)*.0045);
    float3 sky=lerp(float3(.448,.676,1.052),float3(.018,.046,.104),WI_GetNight());
    float scatter=pow(sat(dot(d/max(.01,v),SUN)),5.)*(1.-WI_GetNight());
    sky=lerp(sky,float3(.993,.914,.765),scatter*.423);
    float3 base=lerp(WI_GLight,sky,cloud*(.704-.603*height));
    
    
    float crown_air=_WI_rose_canopy.SampleLevel(WI_linear_clamp_sampler,p.xz/1024.+.5,0.).a;
    float band=crown_air*smoothstep(-31.,-16.,p.y)*(1.-smoothstep(17.,43.,p.y));
    float depth_grove=smoothstep(9.,63.,v)*(1.-smoothstep(83.,176.,v));
    base=lerp(base,float3(.133,.287,.469),band*depth_grove*(1.-WI_GetNight())*.236);
    float cold=rime(_WI_island_view.xz);
    float humid=(1.-smoothstep(49.,96.,length(_WI_island_view.xz-LAKE)))*smoothstep(9.,67.,v);
    if(humid>.0){
        float3 mist=lerp(float3(.112,.258,.356),float3(.017,.031,.114),WI_GetNight());
        base=lerp(base,mist,humid*(.26-.15*cold));
    }
    if(cold>.01){base=lerp(base,lerp(float3(.513,.705,1.),float3(.083,.109,.348),WI_GetNight()),cold*.439*smoothstep(6.,89.,v));}
    
    
    
    if(humid>.0 && v>10.){
        float2 t=shore_local(_WI_island_view.xz);
        float cove=1.-smoothstep(19.,39.,length(t-float2(6.,-1.)));
        if(cove>.0){
            float3 o=float3(t.x-32.6,t.y+16.626,_WI_island_view.y+10.252);
            float2 e=shore_local(p.xz)-t;
            float3 ray=float3(e,d.y)/max(.001,v);
            float l=clamp(-dot(ray,o),0.,v);
            float3 r=o+l*ray;
            float gate=smoothstep(2.6,10.,l)*smoothstep(0.,6.,v-l)*cove;
            float spread=exp2(-.021*dot(r.xy,r.xy)-.038*sq(r.z));
            float halo=exp2(-.109*dot(r.xy,r.xy)-.077*sq(r.z));
            float3 beam=lerp(float3(.632,.639,.351),float3(.029,.094,.578)*(.094+.906*cold),WI_GetNight());
            base+=gate*beam*(.681*spread+1.246*halo);
            
            if(WI_GetNight()*cold>.001){
                float3 glade=float3(t.x-20.745,t.y+10.523,_WI_island_view.y+11.348);
                float hit=clamp(-dot(ray,glade),0.,v);
                float3 gl=glade+ray*hit;
                float veil=smoothstep(3.,9.,hit)*smoothstep(.0,3.6,v-hit)*cove;
                float glow=dot(gl,gl);
                float shaft=exp2(-.453*glow)*.878+exp2(-3.02*glow)*1.529;
                float fringe=exp2(-.143*dot(gl.xy,gl.xy)-.061*gl.z*gl.z);
                base+=veil*cold*WI_GetNight()*(float3(.092,.143,1.216)*shaft+float3(.041,.082,.537)*fringe+float3(1.727,2.31,1.817)*exp2(-27.5*glow));
            }
        }
    }
    
    
    if(_WI_island_view.y<POOL-.003){
        float2 inside=abs(_WI_island_view.xz-LAKE);
        float level=(inside.x<85.&&inside.y<65.)?POOL:SEA;
        float depth=level-_WI_island_view.y;
        if(depth>.0){
            float run=min(v,depth*v/max(.001,d.y));
            float lim=smoothstep(.0,.314,depth);
            #if !defined(WI_WATER_RETURN)
            // When the eye has just crossed the surface, retain the
            // original short path through the water. The missing sky
            // behind a far cliff must not reveal its bottom silhouette.
            float remote=0.;
            [branch] if(_WI_SubmergedSky>.5&&level==SEA){
                if(d.y<=depth)run=v;
                remote=smoothstep(18.,92.,run);
                lim=max(lim,remote);
            }
            #endif
            float3 t=exp2(-run*float3(.298,.098,.068))*exp2(-.058*depth);
            #if !defined(WI_WATER_RETURN)
            t*=1.-remote;
            #endif
            float3 haze=WI_SeaMist(depth,d.y/(v+.001));
            base=lerp(base,lerp(haze,base*float3(.719,.941,1.018),t),lim);
        }
    }
    return base;
}

float rp_caustic(float2 rpv_bed,float2 rpv_flow,float rpv_wave){
    float4 rpv_k0=_WI_rose_sheet.Sample(WI_trilinear_repeat_aniso4_sampler,float3(rpv_bed*.179+rpv_flow*.439,19.));
    float2 rpv_turn=float2(rpv_bed.x*.788+.616*rpv_bed.y,rpv_bed.y*.788-.616*rpv_bed.x);
    float4 rpv_k1=_WI_rose_sheet.Sample(WI_trilinear_repeat_aniso4_sampler,float3(rpv_turn*.207-rpv_flow.yx*.717,19.));
    float rpv_mix=.5+.465*sin(rpv_flow.x*13.731);
    float rpv_line=lerp(rpv_k0.r,rpv_k0.b,rpv_mix)+lerp(rpv_k1.g,rpv_k1.a,1.-rpv_mix);
    return smoothstep(.414,1.284,rpv_line)*rpv_wave;
}
float3 frost_coat(float3 paint,float c){
    return lerp(paint,float3(.71,.823,1.04)*(.788+paint.g*.457),c);
}
float3 field_color(float blush,float seed){
    return lerp(lerp(float3(.211,.084,.41),float3(.476,.224,.878),blush),
               lerp(float3(.912,.453,.125),float3(.826,.73,.94),smoothstep(.36,.73,blush)),smoothstep(.61,.86,seed));
}








float paper_screen(float2 wiGL_pixel){
    int2 cell=((int2)(floor(wiGL_pixel)))&((int2)(63));
    return (_WI_wash_rank.Load(int3(cell,0)).r*255.+.5)*(1./256.);
}
float2 paper_origin(float2 centre){
    float2 tile=round(centre*16.);
    return floor(frac(float2(dot(tile,float2(.07786,.01291)),dot(tile,float2(.0953,.13459))))*64.);
}
float stroke_sun(float3 p,float alt,float3 baked,float wiGL_group){
    float below=1.-smoothstep(.65,8.2,alt);
    float tree=smoothstep(.188,.921,baked.x)*below;
    float2 ray=p.xz+p.y*float2(.59195,-.531);
    float3 cell=_WI_rose_canopy.SampleLevel(WI_linear_clamp_sampler,ray/1024.+.5,.0).rgb;
    float height=dot(cell.rg,float2(204.,.796875))-96.;
    float crown=cell.b*127.5-54.;
    float foliage=step(.001,cell.b)*smoothstep(.51,2.17,crown-p.y);
    float wall=smoothstep(.16,.41,height-p.y);
    float clump=max(tree,foliage);
    float open=1.-clump*(.587+.398*smoothstep(.21,.708,wiGL_group));
    return open*(1.-wall*.951);
}
float3 bank_green(float3 biome,float broad){
    float3 grass0=lerp(float3(.047,.144,.042),float3(.25,.39,.059),
        smoothstep(.207,.772,.571*biome.z+.429*broad));
    grass0=lerp(grass0,float3(.032,.128,.064),smoothstep(.073,.887,biome.g)*.726);
    return lerp(grass0,float3(.064,.186,.065),.39*biome.r);
}


float belvedere(float2 at){
    float apron=1.-smoothstep(22.,65.,abs(at.x-1.));
    return apron*smoothstep(-17.,8.,at.y)*(1.-smoothstep(41.,104.,at.y));
}
float wind_grain(float3 p){
    float a=p.x*.734+p.z*.471;
    float b=sin(.338*a-TIME*1.043+.321*p.z);
    return (.49+.38*b)*sin(TIME*1.846+a+.814*b)+.216*sin(p.z*.619-TIME*1.155);
}
float3 shade_watercolour(float3 base,float3 n,float sun,float ao,float lamp,float height,float band){
    float up=sat(.55+.45*n.y);
    float facing=dot(n,SUN);
    float lambert=smoothstep(-.21,.34,facing);
    float upper=smoothstep(.49,.829,facing+.11*(band-.5));
    float curve=.046+.362*lambert+.301*upper+.291*sat(facing);
    float3 sky=lerp(float3(.173,.183,.197),float3(.23,.322,.533),up);
    float3 warm=float3(1.526,1.263,.802)*(.884+.22*band);
    float3 cool=float3(.066,.117,.224);
    float hs=sun*(.93+.071*band);
    float3 bounced=sky*ao*(1.-.317*hs);
    float3 return_light=lerp(bounced+warm*(curve*hs),bounced*float3(.119,.177,.216)+cool*(curve*hs),WI_GetNight());
    float3 lamp_tint=lerp(float3(.406,.229,.115),float3(3.113,1.539,.446),WI_GetNight())*lamp;
    float3 value=base*(return_light+lamp_tint);
    float3 bleed=lerp(float3(.0036,.009,.017),float3(.00034,.00071,.0023),WI_GetNight());
    return value+bleed*(.42+.58*up)*(.79+.21*height)*(1.-hs*curve)*ao;
}


float3 bloom_light(float3 p,float3 n,float3 ink0,float3 hue,float leaf,float uv0,float family,float h,float dist){
    float3 t=_WI_shade.SampleLevel(WI_trilinear_clamp_sampler,((p.xz/1024.333+.5)*(3073./3076.)),0.).rgb;
    float3 biome=_WI_grove.SampleLevel(WI_trilinear_clamp_sampler,((p.xz/1024.5+.5)*(2049./2052.)),0.).rgb;
    float4 press=_WI_brush_map.SampleLevel(WI_trilinear_repeat_sampler,p.xz*.045+float2(.011,-.021)*p.y,1.81);
    float tip=sat(uv0);
    float lead=press.r*.61+press.a*.39;
    float morning=stroke_sun(p,h,t,press.g);
    float ao=1.-t.g*.754*(1.-smoothstep(.0,3.76,h));
    float enclosure=smoothstep(.093,.841,t.r)*(.85-.73*smoothstep(.723,9.51,h));
    morning*=.73+.27*smoothstep(.173,.62,lead+.26*tip);
    ao*=1.-.31*enclosure;
    float tint=smoothstep(.195,.837,lead);
    float thin=leaf;
    float3 colour;
    // Card only binds family 0..2, Herbs only 3..6. Preserve all
    // paths when Grove uses this shared lighting function.
    #if defined(WI_TREES)
    const bool woody=true;
    #elif defined(WI_HERBS)
    const bool woody=false;
    #else
    bool woody=family<3.;
    #endif
    if(!woody&&family==5.){
        float3 soil=bank_green(biome,lead);
        colour=lerp(soil*float3(.341,.428,.559),soil*float3(1.157,1.112,1.014)+float3(.109,.086,.021),smoothstep(.136,1.,tip));
        colour*=lerp(float3(.776,.873,.919),float3(1.138,1.126,.941),smoothstep(.293,.668,lead));
        colour*=lerp(((float3)(1.)),hue,.59)*(.911+.141*tip)*(.908+.227*tint);
        colour*=lerp(((float3)(1.)),float3(.754,.881,1.233),belvedere(p.xz));
        n=normalize(float3(n.x*.61,.94,n.z*.61));
        thin=1.;
    }else if(!woody&&family==4.){
        
        
        
        
        float vane=dot(n.xz,float2(-.769,.638));
        float side=smoothstep(-.19,.234,vane);
        float bend=smoothstep(.019,.486,h);
        float arch=smoothstep(.118,.862,.34*bend+.28*side+.38*tip);
        float shine=smoothstep(.46,.857,dot(n,SUN)+.316*(tip-.63));
        float3 under=lerp(float3(.391,.53,.504),float3(.839,.927,.976),arch);
        colour=pigment(ink0*lerp(((float3)(1.)),hue,.61))*under;
        colour*=lerp(float3(.81,.953,1.124),float3(1.002,1.039,.989),shine);
        morning*=.486+.371*arch+.14*tip;
        ao*=.664+.334*arch;
        thin=.72;
    }else if(!woody&&family==3.){
        float3 flower=lerp(hue,float3(.94,.93,1.),.037+.116*smoothstep(.21,.98,tip));
        flower*=float3(.969,.945,1.);
        colour=pigment(ink0*lerp(((float3)(1.)),flower,leaf));
        colour*=lerp(float3(.663,.713,.783),float3(1.041,1.045,.967),tint);
        colour*=lerp(float3(.746,.851,.658),((float3)(1.)),leaf);
        morning*=lerp(.456+.429*tip,.639+.373*tip,leaf);
        ao*=lerp(.636+.279*tip,.717+.276*tip,leaf);
        n=normalize(n+float3(0.,.47,0.));
        thin=1.;
    }else{
        colour=pigment(ink0*lerp(((float3)(1.)),hue,.674));
        colour*=lerp(float3(.891,.927,.983),float3(1.117,1.098,.976),tint);
        if(woody){
            float facing=smoothstep(.0,.94,dot(n,SUN));
            float frond=smoothstep(.133,.656,.433*tip+.366*lead+.201*facing);
            float crown=morning*leaf*tip;
            float bloom=smoothstep(.456,.923,tip);
            colour*=lerp(float3(.753,.839,.729),float3(1.043,1.096,.988),frond);
            ao*=lerp(.811,.991,frond);
            morning*=lerp(.634,1.,bloom);
            if(leaf<.1){
                colour*=float3(.826,.847,.746);
                ao*=.832;
            }
            colour+=float3(.022,.031,.005)*crown*facing;
            colour*=lerp(((float3)(1.)),float3(.671,.861,1.131),leaf*belvedere(p.xz));
            ao*=lerp(1.,.71+.29*tip,leaf);
        }else{
            n=normalize(n+float3(.0,.31,.0));
            thin=1.;
        }
    }
    float lower=smoothstep(-.16,.426,h);
    if(!woody)ao*=.67+.33*lower;
    float frost=rime(p.xz);
    if(frost>.001)colour=frost_coat(colour,frost*smoothstep(.0,.88,n.y+.06)*.843);
    float3 v=normalize(_WI_island_view-p+float3(0.,.0001,0.));
    float glow=.0;
    if(t.b>.001||WI_GetNight()>.001){
        float3 reflected=rp_wick(p,n,v,.12);
        glow=1.089*reflected.x+.132*t.b;
    }
    float3 result=shade_watercolour(colour,n,morning,ao,glow,lower,lead);
    float inner=.128+.518*tip+.354*tip*tip;
    float transmit=sat(dot(-v,SUN)*.71+.29);
    float3 soft=lerp(float3(.027,.061,.079),float3(.484,.361,.136),morning);
    float lift=thin*inner*(.126+.374*transmit*transmit)*(.83+.17*lead);
    result+=colour*soft*(lift*(1.-.84*WI_GetNight()));
    result+=float3(.027,.028,.003)*smoothstep(.663,.954,tip)*thin*morning*(1.-WI_GetNight());
    if(!woody&&(family==3.||family==6.))result+=colour*(.056+.271*tip)*leaf*(.839-.818*WI_GetNight());
    if(abs(p.x+180.)<78.&&abs(p.z-18.)<78.)result=bank_light(result,p,lead);
    float night=WI_GetNight();
    result*=1.-night*.264*(1.-smoothstep(.026,.41,glow));
    
    if(woody)result+=float3(.0024,.0042,.0096)*(night*(1.-.837*leaf))*(.53+.47*lead);
    return result;
}
float3 open_air(float3 v,float3 p,float depth){
    float shape=smoothstep(17.,152.,depth);
    float upland=smoothstep(49.,241.,_WI_island_view.y);
    float high=sat(.5+.013*p.y);
    float warm=dot(normalize(p-_WI_island_view+float3(.0,.001,.0)),SUN);
    float3 farfield=lerp(float3(.169,.352,.637),float3(.392,.547,.796),high)+float3(.158,.099,.03)*smoothstep(.21,.82,warm);
    float3 mist=lerp(farfield,float3(.024,.058,.128),WI_GetNight());
    float air=1.-exp2(-.00114*max(.0,depth-19.));
    float amount=(.617*air+.041*shape)*(1.-.738*upland);
    return lerp(v,mist,clamp(amount,.0,.792));
}
float3 scenic_air(float3 v,float3 p,float depth){
    
    float damp=max(1.-smoothstep(54.,104.,length(_WI_island_view.xz-LAKE)),1.-smoothstep(POOL+.12,POOL+3.218,_WI_island_view.y));
    
    float3 air=open_air(v,p,depth);
    [branch] if(damp>.0)air=lerp(air,distance_wash(v,p),damp);
    return air;
}




bool inside_walk(float3 p){
    
    bool footprint_east=p.x< -13.683&&p.x> -17.358&&p.z>7.19&&p.z<18.966&&p.y>-.11&&p.y<10.844;
    bool footprint_west=p.x> -42.632&&p.x< -39.163&&p.z>6.278&&p.z<18.694&&p.y>-.11&&p.y<10.523;
    return footprint_east||footprint_west;
}


bool floor_opening(float2 q){
    bool footprint_shaft=(abs(q.x-44.08)<1.288&&abs(q.y+56.)<2.255)||(q.x>38.647&&q.x<43.318&&q.y< -52.492&&q.y> -54.922);
    bool footprint_foyer=q.y> -5.61&&q.y<.0&&q.x> -16.61&&q.x< -5.24;
    bool footprint_wet=abs(q.x+41.215)<.66&&abs(q.y-2.304)<1.23;
    bool footprint_loft=abs(q.x+30.99)<.94&&abs(q.y-21.209)<1.344;
    bool footprint_lift=abs(q.x-41.94)<4.23&&abs(q.y+8.99)<4.23;
    return footprint_shaft||footprint_foyer||footprint_wet||footprint_loft||footprint_lift;
}
#endif
