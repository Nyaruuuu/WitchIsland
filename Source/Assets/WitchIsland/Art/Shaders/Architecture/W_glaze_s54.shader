// Built from House/W/Materials/glaze.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/W_glaze_s54"
{
    Properties
    {
        _WI_group_id ("group_id", Float) = 0.0
        _WI_finish ("finish", Float) = 0.0
        _WI_late ("late", Float) = 0.0
        _WI_drawing ("drawing", Float) = 0.0
        _WI_foot ("foot", Vector) = (0.0,17.0,0.0,0)
        _WI_wet ("wet", Vector) = (0.0,0.0,0.0,0)
        _WI_stride ("stride", Vector) = (1.0,0.0,0,0)
        _WI_pull ("pull", Vector) = (0.0,0.0,0.0,0)
        _WI_lid ("lid", Float) = 0.0
        [NoScaleOffset] _WI_mineral ("mineral", 2D) = "white" {}
        [NoScaleOffset] _WI_bloom_map ("bloom_map", 2D) = "white" {}
        [NoScaleOffset] _WI_scale_map ("scale_map", 2D) = "white" {}
        [NoScaleOffset] _WI_dross ("dross", 2D) = "white" {}
        [NoScaleOffset] _WI_oxide ("oxide", 2D) = "white" {}
        [NoScaleOffset] _WI_hammer ("hammer", 2D) = "white" {}
        [NoScaleOffset] _WI_cloth ("cloth", 2D) = "white" {}
        [NoScaleOffset] _WI_boards ("boards", 2D) = "white" {}
        [NoScaleOffset] _WI_contact ("contact", 2D) = "white" {}
        [NoScaleOffset] _WI_reveal ("reveal", 2D) = "white" {}
        [NoScaleOffset] _WI_numbers ("numbers", 2D) = "white" {}
        [NoScaleOffset] _WI_ink ("ink", 2D) = "white" {}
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
#define WI_BATH
#include "../Chroma.cginc"
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
float4 _WI_StanceRight;
static float2 WI_Stride;
float _WI_group_id;
float _WI_finish;
float _WI_late;
float _WI_drawing;
float3 _WI_foot;
float3 _WI_wet;
float2 _WI_stride;
float3 _WI_pull;
float _WI_lid;
Texture2D _WI_mineral;
Texture2D _WI_bloom_map;
Texture2D _WI_scale_map;
Texture2D _WI_dross;
Texture2D _WI_oxide;
Texture2D _WI_hammer;
Texture2D _WI_cloth;
Texture2D _WI_boards;
Texture2D _WI_contact;
Texture2D _WI_reveal;
Texture2D _WI_numbers;
Texture2D _WI_ink;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_p;
static float3 wig_normal0;


static const float4x4 to_level=float4x4(float4(-1.0000000000,0.,-0.0000000000,0.),float4(0.,1.,0.,0.),float4(0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));
static const float4x4 to_room=float4x4(float4(-1.0000000000,0.,0.0000000000,0.),float4(0.,1.,0.,0.),float4(-0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));

void WI_GVertex(){
    if(((int)_WI_group_id)==10){VERTEX+=_WI_pull*UV.x;}
    wig_p=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_normal0=WI_Mul((WI_Mul(((float3x3)(to_room)),MODEL_NORMAL_MATRIX)),NORMAL);
}
float sq(float x){return x*x;}
float bell(float k,float w){return 1./(1.+sq(k/w));}
float pool(float2 u,float2 e){
    float2 q=u/e;
    return 1./(1.+dot(q,q));
}
float bar(float2 v, float2 extent,float length0){
    return pool(float2(max(0.,abs(v.x)-length0),v.y),extent);
}
float light_tube(float3 incident,float3 pt,float3 source,float softness){
    float3 diff=source-pt;
    float3 closest=normalize(diff+float3(clamp(incident.x*length(diff)-diff.x,-.431,.431),0.,0.));
    float r=dot(closest,incident);
    float a=clamp((r-.83)/.17,0.,1.);
    return a*a*bell(1.-r,softness);
}
float3 ground_data(float3 pt){
    return _WI_contact.Sample(WI_trilinear_clamp_sampler,(float2(pt.x,-pt.z)+float2(4.125,2.64))/float2(8.58,7.26)).rgb;
}
float3 wall_data(float3 pt){
    float a=4.62+pt.z;
    float c=2.64-pt.z;
    float e=pt.x+4.125;
    float w=4.455-pt.x;
    float2 s=float2(.0,0.);
    float gap=min(min(a,c),min(w,e));
    if(gap>.209){return ((float3)(1.));}
    if(gap==a){s=float2(e/8.58,0.);}
    else if(gap==c){s=float2(w/8.58,1.);}
    else if(gap==w){s=float2(a/7.26,2.);}
    else{s=float2(c/7.26,3.);}
    s.y=(s.y+clamp(pt.y/3.172,.004,.996))*.25;
    return lerp(_WI_reveal.Sample(WI_trilinear_clamp_sampler,s).rgb,((float3)(1.)),smoothstep(.008,.168,gap));
}

void WI_GFragment(){
    
    IRRADIANCE=float4(lerp(float3(0.08666,0.08560,0.09094),float3(0.05787,0.06709,0.08888),(max(_WI_late,WI_GetNight()))),1.);
    float3 n=normalize(wig_normal0);
    float3 view=normalize(((WI_Mul(to_room,float4(CAMERA_POSITION_WORLD,1.))).xyz)-wig_p);
    float3 spec_ray=reflect(-view,n);
    float3 base=COLOR.rgb;
    float rough=.647;
    float metal=0.;
    float shine=.181;
    float fres=pow(1.-clamp(dot(view,n),.0,1.),3.);
    float3 add=((float3)(0.));
    float x=wig_p.x;
    float y=wig_p.y;
    float z=wig_p.z;
    float tone=lerp(1.,.483,(max(_WI_late,WI_GetNight())));
    float3 wiTimber=wig_p+(WI_Mul(to_room,float4(WI_LeafDelta,0.))).xyz; float2 local=float2(wiTimber.x-wiTimber.z*.726,wiTimber.y+wiTimber.z*.677);
    float3 smudges=_WI_scale_map.Sample(WI_trilinear_repeat_sampler,local*.784).rgb;
    float3 earth=_WI_mineral.Sample(WI_trilinear_repeat_aniso4_sampler,local*.547).rgb;
    float vertex_ao=UV2.x>.001?UV2.x:1.;
    float ao=.16+.84*vertex_ao;
    float low=1.-smoothstep(.021,1.334,y);
    float lamp=0.;
    float floor_wet=.0;
    float old_floor=0.;
    float dry_loss=0.;
    float tilt=.0;
    const float3 l1=float3(-1.588,1.988,-3.054);
    const float3 l2=float3(.866,1.988,-3.054);
    const float3 warm=float3(1.,.849,.616);
    const float3 cool=float3(.566,.693,.803);
    if(false){
        bool deck=((int)_WI_finish)==3 || y<.019;
        float3 cast=deck?ground_data(wig_p):wall_data(wig_p);
        ao*=cast.r;
        
        
        float2 face=abs(n.x)>.69?float2(z,y):float2(x,y);
        if(deck || abs(n.y)>.77)face=wig_p.xz;
        float3 grain=_WI_mineral.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.937).rgb;
        float3 salt=_WI_bloom_map.Sample(WI_trilinear_repeat_sampler,face*.708).rgb;
        float3 fleck=_WI_mineral.Sample(WI_trilinear_repeat_aniso4_sampler,(face+float2(.441,1.124))*1.848).rgb;
        float3 large=_WI_mineral.Sample(WI_trilinear_repeat_aniso4_sampler,face*.219).rgb;
        float drip=smoothstep(.513,.859,salt.r+.047*fleck.g);
        float chip=smoothstep(.696,.916,grain.b*.632+fleck.g*.277+salt.b*.28);
        float gold=earth.g*.496+grain.g*.214+.183*salt.g+.226*large.r;
        float oxide0=smoothstep(.677,.776,gold+.086*drip);
        float scale0=smoothstep(.541,.719,.482*earth.b+.27*salt.g+.332*large.b+.128*fleck.b);
        float cloud=smoothstep(.413,.791,.611*large.r+.314*earth.r+.175*grain.r);
        float worn=smoothstep(.562,.636,gold-.046*fleck.g);
        float pool0=smoothstep(.418,.764,earth.r*.736+large.g*.335+.112*fleck.r);
        float patina=clamp(salt.r*.23+.183*pool0+oxide0*.91+scale0*.361+.44*chip,.0,1.);
        float grain0=.44*(earth.r-.54)+.38*(grain.r-.497)+.21*(fleck.r-.5)+.207*(large.r-.5);
        base*=clamp(1.16+grain0-.14*worn-.235*pool0-.068*drip-.113*cloud-.17*scale0,.235,1.654);
        base=lerp(base,base*float3(.52,.382,.246),.883*oxide0);
        base=lerp(base,float3(.116,.066,.033),chip*.788);
        base*=1.-.064*smoothstep(.659,.774,smudges.r+.18*grain.b);
        base+=float3(.084,.079,.061)*scale0;
        rough=.417+.199*patina+.086*salt.b+.063*low;
        shine=.252-.082*patina;
        if(((int)_WI_finish)==4 || ((int)_WI_finish)==6 || ((int)_WI_finish)==8){
            base*=((int)_WI_finish)==4?.616:.73;rough=.93;shine=.066;
            if(((int)_WI_finish)==8){base*=1.321;add+=.024*base;}
        }else if(((int)_WI_finish)==5){
            base*=float3(.921,.936,.964)*(.539+.493*salt.g+.21*fleck.r);
            base*=1.+.173*smudges.r-.154*oxide0;
            base*=lerp(.961,.662,smoothstep(4.206,4.611,-z));
            rough=.946;shine=.086;
            base+=float3(.084,.077,.059)*smoothstep(.702,.737,earth.r*.64+.411*fleck.g+.172*salt.g);
        }else if(((int)_WI_finish)==7){
            base*=1.-.478*oxide0-.271*chip;
            base*=float3(.86,.79,.644);rough=.644;
        }else if(deck){
            
            float3 q=float3(z-1.4055,z+.0795,z+1.5645);
            float3 d=sqrt(q*q+((float3)(sq(x-3.916))));
            float flood=max(max(_WI_wet.x-d.x*.839,_WI_wet.y-d.y*.872),_WI_wet.z-d.z*.866);
            floor_wet=smoothstep(.021,.492,flood+.346*(grain.g-.583));
            floor_wet*=smoothstep(2.69,3.12,x);
            float gloss=smoothstep(.372,.641,.363*large.r+.258*earth.g+.417*earth.r+.1*salt.g);
            
            
            if(x>2.684 && z> -2.407 && z<2.215){
                float distance0=min(d.x,min(d.y,d.z));
                float scale_edge=1.-smoothstep(.443,.863,distance0+grain0*.163);
                float damp=smoothstep(.38,.823,.541*earth.g+.37*fleck.r+.272*salt.b+grain0*.17);
                float track=smoothstep(.09,.862,floor_wet+.21*scale_edge-.172*damp);
                float2 perturbed=(_WI_scale_map.Sample(WI_trilinear_repeat_sampler,wig_p.xz*2.64).rg-.5)*.158;
                float3 impact=spec_ray*max(0.,2.801/max(.061,spec_ray.y));
                float2 stripe=float2(impact.z+z+.227,impact.x+x-3.261)+perturbed;
                float tube0=bar(stripe,float2(.321,.159),.704)*(.536+.883*gloss);
                float silver=bell(spec_ray.y-.72,.097)*bell(abs(spec_ray.z)-.36,.148);
                float g=smoothstep(.43,.776,grain.r*.589+.417*earth.g+.12*smudges.g);
                base*=float3(1.-.327*track,1.-.237*track,1.-.179*track)*(.982-.18*damp*scale_edge);
                add+=tone*cool*(.061+track*.821)*(.217*tube0+(.057+.143*silver)*(.186+g))*(1.-.18*damp);
            }
            float seal=max(floor_wet,.17+.594*gloss);
            old_floor=1.;
            
            
            dry_loss=clamp(.23+.46*patina+.32*chip+.24*oxide0-.21*gloss,.0,1.)*(1.-.869*floor_wet);
            float shadowpool=smoothstep(.367,.682,.572*large.g+.276*grain.g+.292*earth.g);
            base*=float3(1.03,.986,.871)*(.805-.116*patina-.134*seal-.146*shadowpool);
            float2 shift=(_WI_scale_map.Sample(WI_trilinear_repeat_sampler,face*1.814).rg-.5)*.046+(grain.xy-.5)*.031;
            float hit=light_tube(spec_ray+float3(shift.x,0.,shift.y)*.043,wig_p,l1,.017);
            hit+=light_tube(spec_ray,wig_p,l2,.016);
            float water=bar(wig_p.xz-float2(-1.588,-3.054),float2(.448,.936),.414)*cast.g+
                bar(wig_p.xz-float2(.866,-3.054),float2(.441,.846),.414)*cast.b;
            
            float bathzone=smoothstep(1.841,2.776,-z)*(1.-smoothstep(2.297,3.89,x));
            float core=bell(z+3.048,.039)*.863+.137*bell(z+3.052,.119);
            float shade=(1.-.413*bathzone)*(1.-.75*core)*(.921+.071*large.r);
            base*=shade;
            float pool1=bar(wig_p.xz-float2(-1.587,-3.674),float2(.598,.512),.363);
            float pool2=bar(wig_p.xz-float2(.895,-3.577),float2(.733,.675),.33);
            float split=max(cast.g,cast.b);
            float edgeglint=bar(float2(x+1.741,z+3.893),float2(.287,.328),.328)
                +bar(float2(x-.87,z+3.942),float2(.392,.424),.319);
            add+=warm*tone*.067*split*edgeglint*gloss;
            base*=1.-.061*patina;
            add+=tone*warm*((.009+.083*base)*water+(.038+.113*base)*(pool1*cast.g+pool2*cast.b)
                +hit*(.007+.173*seal*seal)*(.27+fres)*(.17+.83*split));
            ao*=1.-.126*core;
            add+=tone*cool*(.008+.033*fres)*seal*(.218+fres);
            rough=.655-.317*seal+.107*patina;
            shine=.139+.225*seal;
            float border=bell(x+1.598,.042)+bell(x-.803,.041);
            base*=float3(.799,.708,.602)*(.773+.453*gloss)*(1.-.182*border);
            add*=.622+.372*gloss;
        }else{
            float rise=clamp(y/1.788,0.,1.);
            if(((int)_WI_finish)==2){
                base*=float3(.147,.129,.121);rough=.243+.127*patina;shine=.183;
                add+=tone*float3(.049,.039,.031)*smoothstep(.697,.769,spec_ray.y+spec_ray.x*.119+grain.r*.047);
            }else{
                float mainwall=smoothstep(4.3,4.574,-z);
                float lower=1.-smoothstep(.211,1.234,y+.113*(grain.r-.429)+.247*(earth.g-.511));
                float seep=mainwall*(1.-smoothstep(.47,1.331,y+.269*(large.g-.5)+.133*(earth.g-.51)));
                base*=lerp(((float3)(1.)),float3(.671,.622,.563),seep*(.61+.51*cloud));
                base*=(.674+.361*rise)*lerp(1.,.826-.405*lower,mainwall);
                base*=float3(.981,.994,1.)*(1.-.289*lower*patina);
                float scum=smoothstep(.58,.698,.55*earth.g+.238*fleck.r+.337*large.g+.078*grain.r);
                base*=1.-.143*scum*(1.+.46*lower);
                base=lerp(base,float3(.172,.143,.11),.21*scale0);
                if(mainwall>.5)base+=.022*float3(.994,.973,.862)*cloud*rise;
            }
            float lx=bell(x-1.074,.887)*cast.b+bell(x+1.825,.968)*cast.g;
            float direct=bell(y-1.682,.551)*lx*smoothstep(4.303,4.54,-z);
            add+=float3(.821,.728,.487)*(.184+base*.367)*direct*.299*tone;
            if(z< -4.47){
                float cap=(1.-smoothstep(1.754,1.839,y))*smoothstep(1.67,1.726,y);
                add+=warm*.024*lx*cap*tone;
                float xfall=max(bell(x-1.018,.49),bell(x+2.274,.528));
                float lightline=2.077+.073*spec_ray.y+.021*(grain.r-.5);
                float edge=bar(float2(x-1.143,y-lightline),float2(.392,.012),.47)
                    +bar(float2(x+2.124,y-lightline),float2(.367,.012),.491);
                float stain=1.-.84*patina;
                if(((int)_WI_finish)==2){
                    add+=tone*float3(.891,.907,.869)*stain*(xfall*.023+.487*edge);
                }
                float bounce=bell(y-1.778-.091*spec_ray.y,.0057)*xfall;
                add+=warm*tone*stain*(.239*bounce);
                lamp=(light_tube(spec_ray,wig_p,l1,.00063)+light_tube(spec_ray,wig_p,l2,.00063));
                add+=warm*lamp*tone*(.181+.211*(1.-patina));
            }
            
            float stripe=bell(spec_ray.y-.247,.073)*bell(spec_ray.x+.48,.318);
            add+=warm*tone*stripe*.021*(1.-patina);
            if(((int)_WI_finish)==2){
                float lead=bell(spec_ray.x-.23,.034)+bell(spec_ray.x+.293,.014);
                add=lerp(add*.47,add*.88,min(1.,lead));
            }
        }
        if(_WI_drawing>.5 && z< -4.546 && x>-1.984 && x< -.866 && y<1.448 && y>.000){
            float2 uv=float2((x+1.984)/1.118,(1.448-y)/1.477);
            float4 art=_WI_ink.Sample(WI_trilinear_clamp_aniso4_sampler,uv);
            float weight=art.a*(.967-.198*chip-.124*scale0-.043*oxide0);
            float3 ink0=art.rgb*(.127+.159*base+.112*earth.r);
            base=lerp(base,ink0,weight);
            add*=1.-weight*.986;
            shine*=1.-.81*weight;rough+=.19*weight;
        }
        if(y<.058 && !deck)ao*=.52;
    }
    else if(false || ((int)_WI_group_id)==10){
        
        float3 hmr=_WI_hammer.Sample(WI_trilinear_repeat_sampler,local*1.749).rgb;
        float3 speck=_WI_oxide.Sample(WI_trilinear_repeat_sampler,(local+smudges.xy*.014)*float2(.425,1.891)).rgb;
        float3 track=_WI_bloom_map.Sample(WI_trilinear_repeat_sampler,local*.87).rgb;
        float stain=smoothstep(.54,.78,.497*earth.g+.262*hmr.g+.315*smudges.r+.095*track.g);
        float bare=smoothstep(.687,.88,.51*hmr.b+.25*speck.r+.31*earth.b+.19*smudges.b);
        float pits=smoothstep(.686,.759,.476*earth.b+.371*hmr.g+.343*smudges.b);
        float crust=smoothstep(.698,.893,.541*earth.g+.581*smudges.r+.18*speck.b);
        bool bright=(((int)_WI_finish)==3 || ((int)_WI_finish)==6);
        bool brass=(((int)_WI_finish)==1 || ((int)_WI_finish)==4 || ((int)_WI_group_id)==10);
        bool plate=(((int)_WI_finish)==0);
        rough=bright?.239:(brass?.318:(plate?.606:.423));
        rough+=stain*.127+crust*.092+pits*.139+track.r*.056;
        metal=bright?.41:(brass?.478:plate?.29:.416);
        shine=.371;
        float dark=.98-.223*stain-.282*pits+(hmr.r-.5)*.244+(earth.r-.49)*.427;
        base*=dark;
        base=lerp(base,base*float3(.647,.353,.128),crust*(bright?.133:.504));
        base+=float3(.059,.056,.049)*bare;
        float hero=smoothstep(2.896,3.294,-z);
        base*=1.-hero*(bright?.492:(brass?.36:.53));
        if(bright)base*=.918;
        if(((int)_WI_finish)==5)base*=.851;
        if(x>3.868 && (bright || ((int)_WI_finish)==7)){
            base*=float3(.723,.798,.851);
            shine=.419;
        }
        if(((int)_WI_finish)==4)base*=float3(.536,.622,.78);
        
        float band=bell(spec_ray.y-.482,.094)+bell(spec_ray.y-.757,.029);
        float rim=bell(spec_ray.y+.41,.041)*.304+bell(abs(spec_ray.x)-.842,.069)*.46;
        float glint=light_tube(spec_ray,wig_p,l1,.012)+light_tube(spec_ray,wig_p,l2,.012);
        float mask=(1.03-.333*stain-.228*pits-.103*track.r)*(.756+.367*smudges.g);
        float studio=band*.272+rim*.179+glint*.463+fres*.156+smoothstep(.288,.362,spec_ray.y)*.082;
        add+=lerp(float3(.904,.841,.717),float3(.969,.745,.392),brass?1.:0.)*tone*mask*studio*(bright?.939:plate?.152:.411);
        add+=base*(bright?.174:.092)*tone;
        if(bright || ((int)_WI_finish)==5 || ((int)_WI_finish)==7){
            float edge=bell(spec_ray.y-.681,.025)*.381+bell(spec_ray.y-.082,.014)*.167;
            edge*=.413+bell(spec_ray.x+.582,.325);
            add+=tone*float3(.672,.681,.683)*edge*mask;
            base*=.852+.145*smoothstep(.124,.6,spec_ray.y);
        }
        if(plate){
            if(x>.31 && x<.752 && y>1.521 && y<1.849 && z< -4.423){
                base*=float3(.408,.422,.454);
                add*=.57;
            }
            float fall=smoothstep(.525,1.984,y);
            base*=.677+.368*fall+.112*smudges.r;
            if(z< -4.091 && x< -2.05){
                float chalk=smoothstep(.428,.718,earth.g*.51+smudges.r*.458+hmr.r*.218);
                float rubbed=smoothstep(.782,1.504,y);
                base=base*float3(.772,.858,.952)*(.883-.331*chalk+.129*hmr.g);
                base+=float3(.041,.039,.035)*chalk*rubbed;
                add+=float3(.011,.011,.01)*bell(y-.735,.168)*tone;
                add=add*(.81-.466*chalk);
            }
            add+=warm*(.006+fall*.014)*tone;
        }
        if(_WI_drawing>.5 && plate && z< -4.525 && y<.109 && x>-1.862 && x< -1.361){
            float4 art=_WI_ink.Sample(WI_trilinear_clamp_aniso4_sampler,float2((x+1.984)/1.118,(1.448-y)/1.477));
            base=lerp(base,art.rgb*.26,art.a*.948);
            add*=1.-art.a*.93;
        }
    }else if(false){
        float3 salts=_WI_bloom_map.Sample(WI_trilinear_repeat_sampler,local*.911).rgb;
        float scale0=smoothstep(.481,.745,.398*earth.g+.253*smudges.r+.406*salts.g);
        float stain=smoothstep(.737,.883,smudges.r*.47+.522*earth.g+.211*salts.r);
        bool porcelain=((int)_WI_finish)==0;
        
        float roll=smoothstep(.03,.796,n.y);
        float pale=clamp(.178+.427*roll+.677*smoothstep(.29,.724,y),.0,1.);
        base*=.889+.267*(earth.r-.5)+.163*(smudges.r-.54)-.096*scale0;
        base=lerp(base,base*float3(.696,.531,.41),stain*.448);
        if(porcelain && x<2.061 && z< -3.22){base*=float3(.809,.832,.871)*(.772+.446*(1.-pale));}
        rough=(porcelain?.416:.628)+.118*scale0-.109*roll;
        shine=porcelain?.333:.217;
        float tube=light_tube(spec_ray,wig_p,l1,.014)+light_tube(spec_ray,wig_p,l2,.022);
        float wiGL_line=bell(spec_ray.y-.786,.181)*(.354+.647*bell(spec_ray.x+.193,.364));
        float edge=bell(spec_ray.y-.288,.043)+.128*bell(spec_ray.y+.272,.128);
        add+=warm*(.301*tube+.132*wiGL_line+.123*fres+.073*edge)*pale*(1.-.327*scale0)*tone;
        add+=cool*(.064+.031*roll)*base*tone;
        if(porcelain && x<2.01 && z< -3.21 && y<.811){
            float outside=clamp(1.-(n.y+.144)*1.498,.0,1.);
            float lip=smoothstep(.519,.633,y);
            float width=abs(x-1.022);
            float depth=abs(z+3.698);
            float apron=outside*(1.-smoothstep(.429,.636,y));
            float glimmer=.46+.66*earth.r+.318*smudges.g;
            add+=float3(.043,.035,.021)*tone*apron*glimmer;
            add+=float3(.017,.016,.013)*tone*outside*bell(y-.251,.146);
            base*=lerp(1.,.808,smoothstep(.16,.686,n.y)*lip);
            if(depth<.375 && width<.811)base*=1.-.075*lip;
        }
        if(!porcelain){add*=.717;add+=base*.086*tone;}
    }else if(false){
        float3 fibre=_WI_cloth.Sample(WI_trilinear_repeat_sampler,UV*float2(3.2,4.241)).rgb;
        float3 mark=_WI_bloom_map.Sample(WI_trilinear_repeat_sampler,local*.887).rgb;
        base*=.861+.278*fibre.g+.221*(fibre.r-.513)+.147*(earth.r-.53);
        float orange=smoothstep(.32,.754,earth.g*.509+.31*mark.g+.412*fibre.b);
        if(((int)_WI_finish)==0){
            float rim=smoothstep(.202,.461,abs(n.x));
            float dirt=clamp(.29+.87*(1.-smoothstep(.398,1.061,y))+.31*smoothstep(.538,.676,mark.r),0.,1.);
            base=lerp(base,base*float3(.511,.291,.152),dirt*orange);
            base*=.934-.196*mark.g;
            add+=base*(.182+.253*rim)*tone*bell(y-1.61,.898);
            add+=warm*tone*.031*fres;
            rough=.643;
        }else{
            rough=.926;shine=.091;
            add+=tone*base*(.038+.121*fres);
        }
    }else if(((int)_WI_group_id)==4){
        float3 grain=_WI_boards.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.726,1.732)).rgb;
        float dark=smoothstep(.611,.861,grain.r+.381*earth.g);
        float swelling=smoothstep(.491,.717,grain.g*.622+earth.g*.567);
        float marks=smoothstep(.438,.614,grain.r*.493+earth.b*.332+smudges.g*.212);
        float darken=.136*swelling+.184*marks;
        base*=clamp(1.136+1.04*(grain.r-.5)+.527*(earth.r-.474)-.246*dark-darken,.271,1.484);
        base+=float3(.024,.018,.013)*smoothstep(.674,.834,grain.r+.19*smudges.r);
        add+=warm*tone*(.008+.032*fres+.029*bell(spec_ray.y-.597,.136));
        rough=.589+.161*grain.g;
    }else if(((int)_WI_group_id)==5){
        float3 drip=_WI_bloom_map.Sample(WI_trilinear_repeat_sampler,local*.41).rgb;
        float3 nick=_WI_hammer.Sample(WI_trilinear_repeat_sampler,local*1.616).rgb;
        float scar=smoothstep(.656,.816,earth.g*.715+nick.g*.397+drip.b*.104);
        float chip=smoothstep(.72,.819,earth.b*.526+smudges.b*.212+drip.r*.382+low*.161);
        base*=.955+.292*earth.r-.109*drip.r-.107*drip.g;
        base=lerp(base,float3(.147,.08,.041),.322*scar);
        base=lerp(base,float3(.071,.041,.027),chip*.739);
        rough=.466+scar*.126;
        metal=.233;shine=.388;
        float glaze=bell(spec_ray.y-.667,.214)+bell(spec_ray.y-.14,.074)*.146;
        add+=tone*float3(.757,.762,.791)*(.046*glaze+.112*fres)*(1.-.471*scar);
        add+=tone*base*.061;
    }else if(((int)_WI_group_id)==6){
        base=_WI_numbers.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb*(.786+.267*smudges.r);
        add+=base*.168*tone;
        rough=.461;shine=.297;
    }else if(((int)_WI_group_id)==7){
        base*=.713+earth.r*.56;
        if(((int)_WI_finish)==0){
            rough=.877;metal=.102;
            base*=.296*(.732+.421*smudges.g-.175*earth.g);shine=.033;
        }else{
            float f=light_tube(spec_ray,wig_p,l1,.045)+light_tube(spec_ray,wig_p,l2,.044);
            add+=tone*warm*(.238*f+.137*fres+.132*bell(spec_ray.y-.614,.169));
            if(((int)_WI_finish)==2)add+=tone*base*.519;
            rough=.256;shine=.281;
            if(y<.044)ao*=.365+.635*ground_data(wig_p).r;
        }
    }else if(((int)_WI_group_id)==8){
        float bright=pow(clamp(dot(view,n),0.,1.),1.633);
        base=float3(.146,.138,.103);
        float3 hue=y<2.37?float3(1.,.853,.606):float3(.911,.944,1.);
        add+=tone*hue*(2.413+bright*4.713);
        if(y>2.37 && z< -1.)add*=lerp(1.,.073,(max(_WI_late,WI_GetNight())));
        ao=1.;shine=0.;
    }else{
        base*=.571-.276*clamp(-z-4.62,.0,1.);
        add+=base*.415*tone*_WI_lid;rough=.829;metal=.23;
    }
    if(x<-3.585 && x>-4.09 && y<1.999 && z>-3.191 && z<2.395){
        float k=smoothstep(3.531,4.01,-x);
        ao*=.887-.617*k;
        base+=base*.132;
        if(false || ((int)_WI_group_id)==4)add+=base*.142*tone;
    }
    if(WI_FootValue.y<5. && abs(WI_FootValue.y-y)<.563 && n.y>.39){
        float2 dx=wig_p.xz-WI_FootValue.xz;
        float2 step_dir=float2(dot(dx,WI_Stride),dot(dx,float2(-WI_Stride.y,WI_Stride.x)));
        float ankles=pool(float2(abs(step_dir.x)-.08,step_dir.y+.044),float2(.048,.109));
        float shade=pool(step_dir,float2(.238,.218))*.516+.667*ankles;
        ao*=1.-min(.879,shade)*bell(WI_FootValue.y-y,.139);
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int grain_class=RP_PAINT;
    if(false){
        grain_class=RP_TILE;
        if(((int)_WI_finish)==3)grain_class=RP_WET;
        if(((int)_WI_finish)==4||((int)_WI_finish)==6||((int)_WI_finish)==8)grain_class=RP_STONE;
        if(((int)_WI_finish)==5)grain_class=RP_LIME;
    }
    if(false)grain_class=((int)_WI_finish)==1?RP_BRASS:(((int)_WI_finish)==4?RP_BRONZE:(((int)_WI_finish)==0||((int)_WI_finish)==5?RP_IRON:RP_STEEL));
    if(false)grain_class=((int)_WI_finish)==0?RP_CHINA:RP_PAINT;
    if(false)grain_class=RP_CLOTH;
    if(((int)_WI_group_id)==4||((int)_WI_group_id)==5)grain_class=RP_VARNISH;
    if(((int)_WI_group_id)==6)grain_class=RP_PAPER;
    if(((int)_WI_group_id)==7)grain_class=((int)_WI_finish)==0?RP_LIME:RP_GLASS;
    if(((int)_WI_group_id)==10)grain_class=RP_BRASS;
    if(dot(rp_n,rp_v)<0.)rp_n=-rp_n;
    RPSurface rp_m=WI_LeafSurface(base,rp_p,rp_n,grain_class);
    rp_m.colour=lerp(rp_m.colour,base,.414*old_floor*dry_loss);
    base=rp_m.colour;
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
    rough=lerp(rough,rp_m.rough,old_floor>.5?.203:(false?.257:.411));
    metal=lerp(metal,rp_m.metal,false||((int)_WI_group_id)==10?.207:.382);
    shine=lerp(shine,.31+.241*rp_m.coat+.146*rp_m.metal,lerp(.212,.083,old_floor));
    ao*=rp_m.cavity;
    float contact0=clamp(ao,.061,1.);
    float lower_tile=(1.-smoothstep(.03,.68,y))*rp_clamp(n.y);
    if(grain_class==RP_TILE||grain_class==RP_WET){
        float film0=lower_tile*smoothstep(-.619,.653,rp_field(RP_CHINA,wig_p.xz*.273).a);
        film0*=lerp(1.,.15+.85*floor_wet,old_floor)*(1.-dry_loss);
        rp_m.rough=lerp(rp_m.rough,rough,old_floor*.879);
        rp_m.rough*=1.-.341*film0;
        rp_m.coat=rp_m.coat*(1.-dry_loss*.88)+.383*film0;
        rough=lerp(rough,rp_m.rough,film0);
    }
    ALBEDO=base*(.178+.822*contact0);
    float3 bounced=rp_ibl(rp_m,10,rp_p,rp_v,contact0,.636,.876);
    if(((int)_WI_group_id)==8||false)bounced=((float3)(.0));
    if(grain_class==RP_WET||grain_class==RP_CHINA||false){
        float height_diff=2.86-y;
        float3 beam0=reflect(-view,n);
        float travel0=max(.0,height_diff/max(.011,beam0.y));
        float2 intercept=wig_p.xz+travel0*beam0.xz;
        float reflected_tube=exp2(-.237*rp_square(intercept.x-4.229)-1.771*rp_square(intercept.y+.24))
            +exp2(-.337*rp_square(intercept.x+3.468)-1.853*rp_square(intercept.y-.112));
        float highlight0=rp_square(1.-rp_clamp(dot(view,n)));
        float softness=rp_clamp(.293+rp_m.coat+rp_m.metal);
        float transmission=smoothstep(.012,.23,beam0.y);
        bounced+=float3(.179,.196,.198)*reflected_tube*contact0*softness*transmission*(1.-.611*(max(_WI_late,WI_GetNight())));
        bounced+=float3(.012,.017,.021)*highlight0*contact0*softness;
    }
    float floor_return=exp2(-.594*y*y)*(.723-.42*rp_clamp(n.y));
    
    
    if(grain_class==RP_CHINA||grain_class==RP_WET||grain_class==RP_TILE||false){
        float mirror_width=rp_m.rough*rp_m.rough;
        float seal=1.-smoothstep(.273,.847,rp_m.rough);
        float3 reflected=reflect(-rp_v,rp_m.normal);
        float tube=0.;
        for(int i=0;i<2;i++){
            float3 delta=float3(i==0?-42.229:-44.683,1.988,.109)-rp_p;
            float travel=dot(delta.yz,reflected.yz)/max(.02,dot(reflected.yz,reflected.yz));
            float3 err=delta-reflected*travel;
            err.x-=clamp(err.x,-.463,.463);
            float soften=.032+mirror_width*.144*max(.228,travel);
            float wiGL_line=dot(err,err)/(soften*soften);
            tube+=smoothstep(.017,.19,travel)*(.69*exp2(-wiGL_line)+.31*exp2(-wiGL_line*.17));
        }
        float sidelight=rp_square(1.-rp_clamp(dot(rp_m.normal,rp_v)));
        bounced+=(float3(.963,.839,.623)*tube*(.077+seal*.791)+float3(.017,.022,.027)*sidelight*seal)*contact0*(1.-.689*(max(_WI_late,WI_GetNight())));
    }
    float3 overhead_key=rp_focus(rp_m,10,rp_p,rp_v,contact0);
    float wet_sheen=clamp(.062+.077*(1.-dry_loss)+.575*floor_wet,0.,1.);
    float3 tube_gain=lerp(float3(.778,.747,.683),float3(1.,.781,.487)*wet_sheen,old_floor);
    float3 low_return=base*float3(.054,.043,.034)*floor_return*(1.-.74*(max(_WI_late,WI_GetNight())));
    float direct_tube=old_floor>.5?.108+.356*floor_wet:(false?.347:.474);
    EMISSION=(add*lerp(.867,.984,old_floor)+low_return*(1.-old_floor))*contact0+bounced*tube_gain+overhead_key*direct_tube;
    METALLIC=metal;
    SPECULAR=shine;
    ROUGHNESS=clamp(rough,.135,.987);
    AO=.467+.533*contact0;
    AO_LIGHT_AFFECT=.395;
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=WI_Mul(to_room,float4(p,1)).xyz;
    WI_Stride=WI_HasRoomPose() && dot(_WI_StanceRight.xz,_WI_StanceRight.xz)>.5
        ? WI_Mul(to_room,float4(WI_G(_WI_StanceRight.xyz),0.)).xz : _WI_stride;
    WI_FootValue=actor.w>.5?p:_WI_foot;
}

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
    o.f0=wig_p;
    o.f1=wig_normal0;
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
    wig_p=i.f0;
    wig_normal0=i.f1;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
