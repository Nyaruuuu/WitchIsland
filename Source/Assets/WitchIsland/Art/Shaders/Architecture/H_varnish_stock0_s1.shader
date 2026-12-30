// Built from House/H/Materials/varnish.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/H_varnish_stock0_s1"
{
    Properties
    {
        _WI_tone ("tone", Float) = 0
        _WI_gallery_open ("gallery_open", Float) = 0.0
        _WI_night ("night", Float) = 0.0
        _WI_table ("table", Float) = 0.0
        _WI_monitor ("monitor", Float) = 1.0
        _WI_feet ("feet", Vector) = (0.0,60.0,0.0,0)
        [NoScaleOffset] _WI_vitrail ("vitrail", 2D) = "white" {}
        [NoScaleOffset] _WI_oak ("oak", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_marble ("marble", 2D) = "white" {}
        [NoScaleOffset] _WI_smudge ("smudge", 2D) = "white" {}
        [NoScaleOffset] _WI_brass ("brass", 2D) = "white" {}
        [NoScaleOffset] _WI_thistle ("thistle", 2D) = "white" {}
        [NoScaleOffset] _WI_jacquard ("jacquard", 2D) = "white" {}
        [NoScaleOffset] _WI_deck ("deck", 2D) = "white" {}
        [NoScaleOffset] _WI_chips ("chips", 2D) = "white" {}
        [NoScaleOffset] _WI_wall ("wall", 2D) = "white" {}
        [NoScaleOffset] _WI_plates ("plates", 2D) = "white" {}
        [NoScaleOffset] _WI_stamps ("stamps", 2D) = "white" {}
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
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../Chroma.cginc"
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
float _WI_tone;
float _WI_gallery_open;
float _WI_night;
float _WI_table;
float _WI_monitor;
float3 _WI_feet;
Texture2D _WI_vitrail;
Texture2D _WI_oak;
Texture2D _WI_nap;
Texture2D _WI_marble;
Texture2D _WI_smudge;
Texture2D _WI_brass;
Texture2D _WI_thistle;
Texture2D _WI_jacquard;
Texture2D _WI_deck;
Texture2D _WI_chips;
Texture2D _WI_wall;
Texture2D _WI_plates;
Texture2D _WI_stamps;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_room;
static float3 wig_slope;
static float2 wig_local_field;


static const int stock=0;

float sat(float x){return clamp(x,0.,1.);}
float squared(float x){return x*x;}
float distSq(float3 v){return dot(v,v);}
float tolamp(float3 s,float3 n,float size,float offset){
    return (offset+(1.-offset)*sat(dot(normalize(s),n)))/(size+dot(s,s));
}
float3 ff(float3 a){return float3(a.x,-a.z,a.y);}
float gleam(float3 l,float3 n,float3 v,float rough){
    float d=sat(dot(n,normalize(normalize(l)+v)));
    float e=max(.001,1.-d*d);
    return squared(rough/(e+rough));
}
float pointglow(float3 p,float3 n,float3 s){
    float3 l=s-p;
    float d=dot(l,l);
    float gain=.57+.43*sat(abs(l.z)*1.452);
    return gain*(.063+.937*max(0.,dot(normalize(l),n)))*squared(max(.0,1.-d*.104))/(d+.091);
}
void WI_GVertex(){
    wig_room=ff((WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz);
    wig_slope=ff(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_local_field=UV2;
}

float pointed(float2 a, float r, float sp, float foot) {
    float rise=3.85-sp;
    float rho=.5*(rise*rise/r+r);
    return min(rho-length(float2(abs(a.x)+rho-r,max(0.,a.y-sp))),a.y-foot);
}

int rp_lobby_profile(int index,int tone_id){
    if(index==0)return tone_id==2||tone_id==4?RP_VARNISH:(tone_id==0?RP_STAVE:RP_WOOD);
    if(index==1)return RP_VARNISH;
    if(index==2)return tone_id==1?RP_STONE:RP_MARBLE;
    if(index==3)return tone_id==2?RP_LIME:RP_CLOTH;
    if(index==4)return tone_id==0?RP_VELVET:(tone_id==3?RP_CLOTH:RP_HIDE);
    if(index==5)return RP_VELVET;
    if(index==6)return tone_id==0?RP_BRASS:(tone_id==1?RP_IRON:(tone_id==2?RP_STEEL:RP_BRONZE));
    if(index==7)return RP_PAPER;
    if(index==8)return tone_id==0?RP_HIDE:(tone_id==1?RP_GILT:RP_PAPER);
    if(index==9){
        if(tone_id==0)return RP_MARBLE;
        if(tone_id==2||tone_id==8)return RP_STONE;
        if(tone_id==7)return RP_BARK;
        if(tone_id==3)return RP_LIME;
        if(tone_id==4)return RP_CHINA;
        return RP_PAINT;
    }
    if(index==10)return RP_GLASS;
    return tone_id==0?RP_CHINA:RP_CLOTH;
}

float3 hall_paper(float2 sheet,float2 period){
    float2 pt=sheet/period;
    float motif=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,pt).r;
    float edge=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,pt*float2(.999,1.)+float2(.005,.003)).r;
    float filigree=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,pt*2.+float2(.5,.0)).r;
    float child=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,pt*2.+.038).r;
    float bands=pow(abs(cos(pt.x*6.283)),36.);
    float ridges=smoothstep(.989,1.,cos(pt.x*6.283));
    float cuts=1.-smoothstep(.003,.009,abs(frac(sheet.x/.781)-.50));
    float navy=1.-.594*motif-.156*child-.121*bands-.078*cuts-.041*ridges-.182*edge-.058*filigree;
    return float3(max(.115,navy),child,.97-.481*child-.182*motif-.076*bands-.064*filigree);
}
void WI_GFragment(){
    float3 n=normalize(wig_slope);
    float3 p=wig_room;
    float3 v=normalize(ff(CAMERA_POSITION_WORLD)-p);
    float d=length(ff(CAMERA_POSITION_WORLD)-p);
    if(dot(n,v)<0.)n=-n;
    float fres=clamp(1.-dot(n,v),0.,1.);
    float dusk=1.-(max(_WI_night,WI_GetNight()));
    float parlour=smoothstep(4.88,5.237,p.y);
    float awake=smoothstep(3.144,7.004,p.z);
    float hearth=0.;
    float screen=0.;
    float f1=1.;
    float vis=1.;
    float sunvis=1.;
    float sidevis=1.;
    float3 tint=COLOR.rgb;
    float shine=.116;
    float rough=.085;
    float rim=.01;
    float velvet=0.;
    float3 shine_tint=((float3)(1.));
    float3 wash=((float3)(0.));
    float3 wiTimber=p+ff(WI_LeafDelta); float2 grainuv=float2(wiTimber.x+.639*wiTimber.y+.322*wiTimber.z,wiTimber.z+.833*wiTimber.y+.102*wiTimber.x);
    float2 grounduv=(p.xy+((float2)(7.5)))/float2(15.,24.);
    bool floor0=(stock==1||stock==2||stock==5)&&p.z<.031;
    if(floor0){
        float4 t=_WI_deck.Sample(WI_trilinear_clamp_aniso4_sampler,grounduv);
        f1=t.r;vis=t.g;sunvis=t.b;sidevis=t.a;
    }else if(stock==3){
        float3 cc=_WI_wall.Sample(WI_trilinear_clamp_sampler,UV2).rgb;
        f1=cc.x;vis=cc.y;sidevis=cc.z;
    }else if(wig_local_field.x>.01){
        f1=wig_local_field.x;
        vis=wig_local_field.y;
        sidevis=lerp(.48,1.,vis);
    }
    
    if(stock==0||stock==1){
        if((int)_WI_tone==4){
            float lower=1.-step(2.59,p.z), upper=step(4.115,p.z);
            float mid=1.-lower-upper;
            float run=lower*(p.x-.115)+mid*(2.592-p.y)+upper*(4.287-p.x);
            float across=lower*(p.y-3.726)+mid*(p.x-5.421)+upper*(p.y+1.0452);
            float wall=lower*across+mid*across-upper*across;
            // Front bevel to riser, in metres. Use the actual elevation
            // instead of frac: the projecting nose spans two grid cells.
            float stepN=round(p.z/.16948718)-1.-15.*mid-24.*upper;
            float deep=run-.27813333*stepN;
            float side=1.-smoothstep(.82,1.128,wall);
            float rail=1.-smoothstep(.92,1.128,-wall);
            float back=1.-smoothstep(.145,.263,deep);
            float upperSide=smoothstep(-.24,.84,n.z);
            float open=.368+.323*upperSide;
            open*=.57+.43*side;
            open*=.745+.255*rail;
            open*=.789+.211*back;
            f1=max(f1,open);
            tint*=float3(.967,1.107,1.267);
        }
        float3 g=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.73,1.522)).rgb;
        float3 fine=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.35,3.178)+g.rg*.009).rgb;
        float3 w=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*.51).rgb;
        float m=(g.r-.435)*.71+(g.g-.476)*.256+(fine.r-.482)*.437;
        float bare=smoothstep(.596,.802,g.b*.589+w.x*.494);
        tint=tint*(.925+m+.094*fine.g)*(1.-.183*w.z*.51);
        tint=lerp(tint,tint*float3(1.36,1.32,1.18)+float3(.022,.009,.002),bare*.74);
        if(stock==0){
            rough=((int)_WI_tone)==2?.052:.135;
            shine=((int)_WI_tone)==2?.32:(((int)_WI_tone)==3?.118:.136);
            if(((int)_WI_tone)==4){
                shine=.188;
                tint*=1.061+smoothstep(.617,.793,w.x)*.146;
            }
            if(((int)_WI_tone)==5)tint*=.81;
        }else{shine=.145;rough=.083;}
        shine*=.434+.458*g.r+.541*bare;
        rim=.015;
    }else if(stock==2){
        float3 a=_WI_marble.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.838).rgb;
        float3 sm=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*.638).rgb;
        float3 z=_WI_chips.Sample(WI_trilinear_clamp_aniso4_sampler,(p.xy+float2(6.,7.5))/13.).rgb;
        float variation=(a.x-.472)*.287+(sm.r-.441)*.218+(a.z-.5)*.07;
        tint*=.975+variation-.187*sm.g*sm.z;
        if(((int)_WI_tone)==0){
            tint*=1.-.157*z.b;
            tint+=float3(.159,.111,.082)*z.g;
            tint=lerp(tint,float3(.014,.009,.018),smoothstep(.021,.869,z.x));
        }
        shine=.191*(.832+.404*a.r-.292*sm.z)*(1.-z.x);
        rough=.126;
        rim=.022;
    }else if(stock==3){
        float3 stain=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.461).rgb;
        float3 fleck=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*.728).rgb;
        float3 gr=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.633).rgb;
        float grit=(fleck.r-.465)*.291+(stain.r-.50)*.117+(gr.x-.52)*.189;
        float dirt=smoothstep(.68,.911,stain.x*.602+.531*_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*float2(.915,.61)).b);
        if(((int)_WI_tone)==0||((int)_WI_tone)==1){
            if(((int)_WI_tone)==0){
                float at_landing=smoothstep(-.615,.845,p.x)*smoothstep(-2.961,-1.4374,p.y);
                float inStairs=sat(at_landing*smoothstep(1.84,2.863,p.z)+smoothstep(6.112,6.628,p.z));
                float3 low_paper=hall_paper(UV,float2(.804,1.202));
                float3 high_paper=hall_paper(UV,float2(.704,.847));
                float3 film=lerp(low_paper,high_paper,inStairs);
                tint*=film.x;
                tint*=lerp(float3(.453,.423,.405),float3(1.263,1.012,.707),inStairs*.958);
                tint*=1.-.161*smoothstep(1.88,4.206,p.z)*(1.-inStairs);
                tint+=float3(.009,.006,.003)*smoothstep(.511,.803,stain.x)*(.471+film.y);
            }else{
                tint*=hall_paper(UV,float2(.43,.558)).z;
            }
            float lower=smoothstep(.855,1.67,p.z);
            tint*=.913+grit+.081*lower-.316*dirt;
            shine=.037;
        }else{
            tint*=.83+grit-.346*dirt;
            shine=.022;
        }
        rough=.167;rim=.005;
    }else if(stock==4){
        float3 fib=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.69+grainuv*.121).rgb;
        float pile=(fib.r-.498)*.32+(fib.g-.477)*.221;
        if(((int)_WI_tone)==0){
            float pat=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(2.928,2.444)).r;
            tint*=1.023+pile-.378*pat;
            velvet=.362;
        }else if(((int)_WI_tone)==1){
            float3 pat=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*.659).rgb;
            tint*=1.+pile*.676+(pat.g-.585)*.237;
            velvet=.126;
            shine=.174;
        }else{
            tint*=.982+pile;
            shine=.04;
        }
        rough=.196;
        rim=.031;
    }else if(stock==5){
        float3 fabric=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,p.xy*.819).rgb;
        float2 at=float2(2.492,2.856)-abs(p.xy-float2(-2.71,10.85));
        float edge=min(at.x,at.y);
        float pat=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,p.xy*1.375).r;
        float curl=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,p.xy*2.13).r;
        tint*=float3(.983,.603,.862)*(.957+(fabric.g-.49)*.372-.231*pat-.118*curl);
        float band=1.-smoothstep(.024,.029,abs(edge-.22));
        band+=.86*(1.-smoothstep(.009,.014,abs(edge-.326)))+.82*(1.-smoothstep(.007,.013,abs(edge-.106)));
        tint=lerp(tint,float3(.092,.005,.008),sat(band+.49*curl*step(edge,.345)));
        velvet=.07;shine=.025;rough=.164;
    }else if(stock==6){
        float3 m=_WI_brass.Sample(WI_trilinear_repeat_sampler,grainuv*.953).rgb;
        float3 s=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*.727).rgb;
        float rubbed=smoothstep(.443,.762,m.y*.751+s.z*.421);
        tint*=.974+(m.r-.489)*.43-.309*rubbed;
        shine=((int)_WI_tone)==0?.648:.497;
        rough=((int)_WI_tone)==0?.033:.059;
        rim=.045;
        shine_tint=((int)_WI_tone)==0?float3(1.,.729,.415):float3(.861,.878,.92);
        float3 l=reflect(-v,n);
        float band=smoothstep(.276,.301,abs(l.z))*(1.-smoothstep(.38,.568,abs(l.z)));
        wash+=shine_tint*(.014+.041*band)*(.35+.65*dusk)*(.091+fres*.41);
    }else if(stock==7){
        float3 stroke=_WI_plates.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.34).rgb;
        float matt=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,grainuv*1.079).r;
        tint*=stroke*(.964+.063*matt);
        shine=((int)_WI_tone)==0?.067:.023;
        rough=.23;
        rim=.004;
    }else if(stock==8){
        float3 wear=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*1.13).rgb;
        float3 hide=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,grainuv*1.182).rgb;
        if(((int)_WI_tone)<2){
            float3 gold=_WI_stamps.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.19).rgb;
            tint*=.997+(hide.r-.51)*.312-.277*gold.g;
            tint=lerp(tint,float3(.713,.397,.136),gold.r*.801);
            tint+=float3(.038,.023,.004)*gold.b;
        }else{
            tint*=.916+(wear.x-.5)*.211+(hide.g-.47)*.263;
        }
        shine=.092;rough=.164;
    }else if(stock==9){
        float3 veined=_WI_marble.Sample(WI_trilinear_repeat_aniso4_sampler,grainuv*.761).rgb;
        float3 chip=_WI_smudge.Sample(WI_trilinear_repeat_sampler,grainuv*.67).rgb;
        tint*=.973+(veined.x-.5)*.294-.131*smoothstep(.673,.852,chip.b);
        shine=((int)_WI_tone)==0?.351:.079;
        rough=((int)_WI_tone)==0?.044:.183;
    }else if(stock==10){
        float2 q=UV-.5;
        
        
        float s=q.x+v.y*.328-q.y*.669;
        float path=smoothstep(-.082,-.052,s)*(1.-smoothstep(-.033,.004,s));
        float faint=1.-smoothstep(.013,.019,abs(s-.044));
        float3 tarnish=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.738).rgb;
        float3 streak=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*2.53).rgb;
        float3 r=reflect(-v,n);
        float2 uv=float2(-r.y,-r.z)*(.16245985/max(.074,r.x));
        float coverage=1.-smoothstep(.39,.505,max(abs(uv.x),abs(uv.y)));
        float3 memory=_WI_plates.SampleLevel(WI_trilinear_clamp_aniso4_sampler,.5+uv+(streak.rg-.5)*.0026,1.327+1.043*tarnish.x).rgb;
        memory=memory/(1.+memory*.93);
        memory=lerp(memory,((float3)(dot(memory,float3(.231,.636,.133)))),.38);
        float darkening=.692*smoothstep(.642,.86,tarnish.y)*smoothstep(.216,.625,length(q));
        tint=lerp(float3(.201,.157,.131),float3(.523,.414,.323),sat(.514+q.x*.679+.26*tarnish.r));
        tint*=1.-darkening;
        wash+=float3(.061,.057,.053)*(path+.29*faint)*(.56+.44*dusk);
        wash+=(1.-darkening)*float3(.84,.717,.567)*(.389+.611*dusk)*(.022+.588*coverage*memory);
        shine=.166;
    }else if(stock==11){
        float3 metal=_WI_brass.Sample(WI_trilinear_repeat_sampler,grainuv*.824).rgb;
        float3 scuff=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*float2(1.635,1.133)).rgb;
        float worn=smoothstep(.528,.876,metal.z*.641+scuff.r*.345);
        tint*=.932+.288*(metal.y-.417)+.088*scuff.z;
        if(((int)_WI_tone)==0){
            tint=lerp(tint,tint*float3(.73,.417,.213),worn*.426);
            tint*=.831+.169*smoothstep(.012,.551,p.z);
            shine=.274;
            rough=.068;
            rim=.026;
        }else{
            tint*=.746+.419*scuff.x;
            shine=.039;rim=.009;
        }
    }

    float3 rp_p=float3(p.x,p.z,-p.y);
    float3 rp_v=float3(v.x,v.z,-v.y);
    RPSurface finish=WI_LeafSubstrate(tint,rp_p,float3(n.x,n.z,-n.y),rp_lobby_profile(stock,((int)_WI_tone)),stock==0||stock==1);
    if(stock==0||stock==1)finish=rp_boards(finish,tint,rp_p,float3(n.x,n.z,-n.y),UV);
    tint=finish.colour;
    n=ff(finish.normal);
    f1*=finish.cavity;
    fres=sat(1.-dot(n,v));
    rough*=.737+.619*finish.rough;
    
    float3 shoes=ff(WI_FootValue);
    if((floor0||stock==0||stock==1)&&n.z>.402){
        float3 dx=p-shoes;
        float contact=sat(1.-abs(dx.z)*2.51);
        f1*=1.-contact*(.282*exp(-dot(dx.xy,dx.xy)*5.42)+.543*exp(-dot(dx.xy,dx.xy)*29.44));
    }
    f1=clamp(f1,.042,1.);
    float3 glow=((float3)(0.));
    float3 incidence=((float3)(0.));
    float hemi=.644+.356*n.z;
    if(parlour<.999){
        float3 lamp=float3(-2.635,1.573,2.392)-p;
        float3 desk=float3(-2.635,1.573,1.149)-p;
        float loft=sat(smoothstep(.103,1.632,p.x)*smoothstep(-2.6592,-1.9262,p.y)*.661+awake);
        float3 sky=normalize(float3(.805,-.45,.387));
        float3 central=normalize(float3(-.73,-.342,.47));
        float fill=.61+.394*sat(dot(n,sky))+.16*sat(dot(n,central))+.094*n.z;
        float3 blue=lerp(float3(.19,.213,.253),float3(.322,.337,.381),loft);
        float3 amb=lerp(float3(.073,.081,.154),blue,dusk)*fill;
        float key=tolamp(lamp,n,1.982,.115)*1.117*lerp(.225,1.,vis);
        float shade=_WI_table*tolamp(desk,n,.179,.126)*.737*lerp(.136,1.,sidevis)*sat(1.26-dot(desk,desk)*.093);
        float sconces=0.;
        if(p.y> -2.957 && p.z>1.06){
            sconces+=pointglow(p,n,float3(1.46,4.469,3.752));
            sconces+=pointglow(p,n,float3(3.968,4.469,6.441));
            sconces+=pointglow(p,n,float3(6.164,3.404,5.411));
            sconces+=pointglow(p,n,float3(6.164,-.553,6.287));
            sconces+=pointglow(p,n,float3(5.187,-1.7882,7.735));
            sconces+=pointglow(p,n,float3(3.243,-1.7882,7.656));
            sconces+=pointglow(p,n,float3(-1.939,2.404,8.713));
            sconces+=pointglow(p,n,float3(-1.939,-.891,9.973))*.824;
        }
        sconces*=smoothstep(-2.957,-1.5814,p.y);
        float other_sconces=0.;
        if(p.y< -.626){
            other_sconces+=pointglow(p,n,float3(-2.369,-6.809,2.531))*.783;
            other_sconces+=pointglow(p,n,float3(1.837,-6.809,2.531))*.783;
            other_sconces+=pointglow(p,n,float3(-4.949,-4.006,2.512))*.591;
        }
        sconces+=other_sconces*(1.-smoothstep(-1.794,-.626,p.y));
        sconces*=1.648*lerp(.084,1.,sidevis);
        
        
        float travel=max(.0,(6.555-p.x)/2.085);
        float2 aperture=float2(-p.y+1.168*travel-4.948,p.z+travel);
        float2 outer=float2(abs(aperture.x)-1.368,aperture.y);
        float feather=.042+travel*.147;
        float core=pointed(aperture,.609,2.965,.094);
        float other=pointed(outer,.407,3.194,1.174);
        float beam=smoothstep(-feather,feather,core)+smoothstep(-feather,feather,other);
        float band=smoothstep(.031,.081+travel*.086,abs(aperture.y-2.538));
        beam*=lerp(.38+.62*band,1.,smoothstep(.515,.839,abs(aperture.x)));
        float penlight=.28+.72*smoothstep(-2.908,1.628,p.x);
        float sun=min(beam,1.)*penlight*sunvis*dusk;
        float3 daylight=normalize(float3(2.085,-1.168,1.));
        float direct=sun*sat(dot(n,daylight));
        float3 transfer=((float3)(1.));
        if(direct>.0001){
            float side=smoothstep(-.045,.045,other-core);
            float dia=lerp(1.218,.814,side);
            float2 uv=float2(aperture.x-sign(aperture.x)*side*1.368,aperture.y-lerp(.094,1.174,side));
            uv=uv*float2(1.,-1.5)/dia+float2(.5,1.);
            float3 dye=_WI_vitrail.SampleLevel(WI_trilinear_repeat_sampler,uv,3.24+min(5.86,travel*1.583)).rgb;
            float clear=_WI_gallery_open*(1.-side)*(1.-smoothstep(2.48,2.55,aperture.y));
            transfer=lerp(((float3)(1.)),clamp(4.37*dye,((float3)(.35)),((float3)(1.39))),.534-.221*smoothstep(.68,2.86,travel));
            transfer=lerp(transfer,float3(1.32,1.155,1.04),clear);
        }
        float soft=lerp(.027,.39,dusk)*exp(-distSq((p-float3(5.18,-4.856,1.652))*float3(.241,.405,.352)));
        float3 window=float3(1.,.742,.666)*(transfer*direct*10.878+soft)
                   +float3(.593,.328,.278)*dusk*exp(-squared(aperture.x*.594)-squared((aperture.y-2.086)*.611))*smoothstep(.042,.376,n.z);
        
        
        if(p.y> -4.5 && p.x>-.7 && p.z<3.93){
            float lateral=travel*2.085;
            float2 rakeuv=float2(p.y+3.58-lateral*1.064,p.z+lateral*.563);
            float spread=.045+.093*lateral+.084*lateral*sat(n.z);
            float lobe=smoothstep(-spread,spread,pointed(rakeuv,.407,3.194,1.174));
            float crosslight=smoothstep(.012,1.13,lateral)*sat(dot(n,float3(.639,-.68,.36)));
            float bank=exp(-squared((rakeuv.x+.657)*.934)-squared((rakeuv.y-3.138)*1.516));
            window+=float3(1.,.647,.53)*(1.957*bank*dusk*crosslight)*lerp(.282,1.,sunvis);
            window+=float3(1.,.793,.673)*(6.615*lobe*dusk*crosslight)*lerp(.102,1.,sunvis)*(1.-.276*sat(n.z));
        }
        float3 orange=float3(1.,.512,.217);
        float3 WI_GLight=amb*float3(.748,.824,.918)+float3(.957,.829,.799)*key*.871+orange*(shade+sconces*1.154)+window*1.028;
        float3 spec=float3(1.,.768,.478)*(gleam(lamp,n,v,rough)*key+.263*gleam(desk,n,v,rough)*shade);
        spec+=orange*(.044+.146*gleam(float3(0.,0.,1.),n,v,rough))*sconces;
        spec+=float3(1.,.873,.813)*(.026*dusk*gleam(sky,n,v,rough)+sun*gleam(daylight,n,v,rough)*2.418);
        if(stock==4 && ((int)_WI_tone)==3)wash+=_WI_table*float3(1.431,.831,.331)*(1.-smoothstep(.053,.14,distSq(desk)));
        if(stock==7){
            WI_GLight=WI_GLight*float3(.782,.711,.646)+float3(.043,.031,.029)*(.5+.5*dusk);
            WI_GLight+=float3(.043,.029,.019);
        }
        
        if(stock==0){
            if(((int)_WI_tone)==1 && p.z<1.182 && p.x<.162 && (p.x< -5.13||p.y>4.615||p.y< -7.01))WI_GLight+=float3(.332,.309,.281)*(.42+.58*dusk);
            float s1=smoothstep(.097,.941,loft);
            WI_GLight*=lerp(float3(.918,.967,1.017),float3(.719,.872,1.019),s1);
            WI_GLight+=s1*float3(.087,.077,.063)*sat(n.x*-.46+n.y*-.27+n.z);
            float3 rake=float3(5.381,2.211,7.247)-p;
            float3 local=float3(1.291,2.96,4.717)-p;
            float flux=1.568*tolamp(rake,n,4.619,.029)+.971*tolamp(local,n,4.515,.031);
            WI_GLight+=float3(1.,.789,.601)*flux*loft;
            spec+=float3(1.,.911,.724)*gleam(rake,n,v,.087)*loft*.52*flux;
            if(((int)_WI_tone)==4){
                
                
                float w=.62;
                WI_GLight+=float3(.138,.144,.137)*smoothstep(.28,.516,n.z)*(.687+.313*w);
            }
        }
        if (stock==3 && ((int)_WI_tone)==0){
            WI_GLight+=dusk*float3(.334,.131,.047)*sconces;
        }
        if(stock==6 || stock==4)WI_GLight*=float3(.832,.877,.862);
        incidence+=WI_GLight*(1.-parlour);
        glow+=spec*(1.-parlour);
    }
    if(parlour>.001){
        float3 key=float3(-2.71,10.83,2.949)-p;
        float3 grate=float3(-6.078,11.271,.581)-p;
        float3 tube=float3(-2.71,13.018,1.549)-p;
        float3 taper=float3(1.297,13.075,1.507)-p;
        float3 entry=float3(-2.71,5.017,1.745)-p;
        float gleam1=.954+.032*sin(TIME*7.1)+.025*sin(TIME*11.518+.571)+.03*sin(TIME*3.636);
        float firemask=1.-smoothstep(3.06,5.684,length(grate));
        firemask*=1.-.941*smoothstep(.161,.682,grate.x);
        firemask*=lerp(.451,1.,1.-smoothstep(1.243,2.333,p.z));
        float flick=gleam1*firemask*lerp(.138,1.,floor0?sunvis:sidevis);
        hearth=tolamp(grate,n,.451,.127)*1.842*flick;
        if (stock==0 || stock==9 || stock==6)hearth*=.618;
        float emission=_WI_monitor*lerp(.246,1.,floor0?sidevis:1.)*smoothstep(-.21,.273,tube.y);
        screen=tolamp(tube,n,.872,.114)*.596*emission;
        float glowkey=tolamp(key,n,2.378,.091)*1.284*lerp(.125,1.,vis);
        float f2=tolamp(taper,n,.157,.124)*.579*lerp(.199,1.,sidevis)*(1.-smoothstep(1.31,3.962,length(taper)));
        float door=tolamp(entry,n,2.162,.152)*dusk*.354;
        float high=smoothstep(2.64,4.66,p.z);
        float3 base=float3(.068,.077,.137)*lerp(.631,1.,dusk)*(.831+.162*hemi-.296*high);
        float3 candle=float3(.878,.743,.734);
        float3 red=float3(1.,.342,.058);
        float3 cold=float3(.383,.969,1.);
        float3 WI_GLight=base*.915+glowkey*candle*.91+red*hearth*1.081+cold*screen*1.198+f2*float3(1.,.505,.211)+float3(.682,.735,.991)*door;
        float3 spec=candle*gleam(key,n,v,rough)*glowkey*.68+red*gleam(grate,n,v,rough*.77)*hearth*1.451;
        spec+=float3(1.,.511,.144)*gleam(taper,n,v,rough)*f2*.718+cold*gleam(tube,n,v,rough*.67)*screen*3.459;
        
        
        if(p.x< -3.96 && p.y<10.36 && p.z<4.19){
            float3 gallery=float3(-9.339,7.448,3.446)-p;
            float edge=2.239/max(2.239,-gallery.x);
            float reach=abs(gallery.y)*edge;
            float width=1.-smoothstep(1.069,1.646,reach);
            float falloff=1.-smoothstep(0.,2.61,p.x+7.1);
            float spill=width*falloff*(.452-.163*(max(_WI_night,WI_GetNight())));
            float incoming=sat(dot(n,normalize(gallery)));
            float3 gold=float3(1.,.722,.501)*spill;
            WI_GLight+=gold*(.057+.243*incoming)*lerp(.45,1.,sat(n.z+incoming));
            spec+=gold*(.039+.182*incoming)*gleam(gallery,n,v,rough+.102);
        }
        
        
        if(stock==0 || stock==6){
            float turn=smoothstep(5.40,6.91,-p.x)*exp(-squared((p.y-7.448)*.805)-squared((p.z-1.45)*.65));
            float3 bounce=float3(-4.709,8.19,1.91)-p;
            WI_GLight+=float3(.363,.233,.197)*turn*(.213+.787*sat(dot(n,normalize(bounce))))*(.719+.281*dusk);
            spec+=float3(.181,.118,.067)*gleam(bounce,n,v,rough)*turn;
            WI_GLight+=float3(.046,.045,.074)*high*(.496+.504*hemi);
        }
        if(stock==7)WI_GLight+=float3(.101,.077,.056);
        if(stock==0 && ((int)_WI_tone)==2 && n.z>.52){
            
            float3 r=reflect(-v,n);
            float3 pos=p+r*clamp(tube.y/max(.01,r.y),.01,8.183);
            float2 delta=pos.xz-float2(-2.71,1.549);
            float sm=smoothstep(.594,.892,r.y)*emission;
            float2 uv=delta*float2(1.15,.967);
            spec+=cold*sm*(.126*exp(-dot(uv,uv)*1.064)+.363*exp(-dot(uv,uv)*1.76));
        }
        if(stock==0){
            WI_GLight*=float3(.615,.727,.874);
            if(((int)_WI_tone)==2 && abs(p.z-.62)<.032 && n.z>.64 && abs(p.x+2.71)<.59){
                float tapering=exp(-squared((p.x+2.71)*4.247)-squared((p.y-11.48)*2.44));
                spec+=float3(.574,.836,.736)*(3.36*tapering)*emission*smoothstep(.15,.836,-v.y);
            }
        }
        if(stock==3&&((int)_WI_tone)==1)WI_GLight+=float3(.055,.021,.019);
        if(stock==4){
            WI_GLight*=float3(.742,.471,.621);
            if(((int)_WI_tone)==0)WI_GLight+=float3(.071,.012,.014)*(.51+.49*hemi);
        }
        if(stock==6)WI_GLight*=.679;
        if(stock==5)WI_GLight*=float3(1.07,.728,.959);
        if(stock==0||stock==4||stock==7||stock==9){
            
            float ember=exp(-.327*squared(p.x+5.296)-.316*squared(p.y-11.19)-.892*squared(p.z-.501));
            WI_GLight+=float3(.223,.053,.012)*ember*(.18+.82*sat(n.z-n.x));
        }
        incidence+=WI_GLight*parlour;
        glow+=spec*parlour;
    }
    
    if(p.x>2.554 && p.x<4.192 && p.y>.699 && p.y<2.25 && p.z<2.052){
        float3 reflectedWall=float3(1.062,-.984,2.58)-p;
        float tinting=(.316+.684*dusk)*sat(1.-abs(p.y-1.454));
        incidence+=float3(.301,.248,.204)*tinting*(.437+.563*sat(dot(n,normalize(reflectedWall))));
    }
    
    
    float landing=smoothstep(3.316,6.191,p.z);
    float warm_pool=exp(-.386*squared(p.x+5.34)-.398*squared(p.y-11.173)-.883*squared(p.z-.516));
    float3 rebound=float3(.094,.034,.012)*warm_pool*(.393+.67*sat(.428-.572*n.z));
    float bounce_floor=exp(-.089*squared(p.x-.213)-.059*squared(p.y+.381)-.124*squared(p.z));
    rebound+=float3(.096,.072,.062)*dusk*bounce_floor*(.243+.757*(1.-sat(n.z)))*sunvis;
    rebound+=float3(.023,.047,.091)*(.256+.744*dusk)*(1.-parlour)*(.31+.69*sat(n.z+.41));
    incidence+=rebound*(.296+.704*f1);
    float3 reflected=shine_tint*(glow*shine+rim*fres*fres*(incidence+.018));
    float3 pileHue=float3(1.0,.306,.273);
    float3 fabric=velvet*pow(fres,3.)*pileHue*(incidence+.019)*(.253+min(.5,tint.r));
    if(stock==6){
        
        float3 refl=reflect(-v,n);
        float heightBand=abs(refl.z-.473);
        float gold=.132+.192*smoothstep(.213,.731,refl.x)+.16*sat(.358+.943*refl.z);
        gold+=.94*exp(-heightBand*22.)+.432*exp(-abs(refl.z+.351)*13.);
        float fine=exp(-abs(refl.z-.743)*97.);
        tint*=float3(.988,.923,.783)*gold;
        reflected+=shine_tint*(.029*gold*gold+.087*fine)*min(((float3)(1.)),incidence+.226);
        if(p.z>2.516 && (distSq(p-float3(-2.635,1.573,3.108))<1.245||distSq(p-float3(-2.71,10.83,3.622))<1.645)){
            incidence*=.41;
            reflected*=.658;
        }
    }
    float3 shadeColor=(tint*incidence+reflected+fabric)*lerp(.014,1.,f1*f1*.532+f1*.468)+wash;
    int probe=parlour>.5?6:5;
    float3 bounced=rp_ibl(finish,probe,rp_p,rp_v,f1,parlour>.5?.721:.673,stock==10?.318:(parlour>.5?.552:.883));
    if(landing>.001) bounced=lerp(bounced,rp_ibl(finish,19,rp_p,rp_v,f1,1.044,.853),landing);
    if(stock==2&&((int)_WI_tone)==0){
        
        float3 falloff=rp_spec(finish,probe,rp_p,rp_v)*smoothstep(.76,.994,n.z);
        bounced+=falloff*.561*f1;
    }
    float3 keyed=rp_focus(finish,probe,rp_p,rp_v,f1);
    if(landing>.001)keyed=lerp(keyed,rp_focus(finish,19,rp_p,rp_v,f1),landing);
    
    float table_zone=parlour*exp(-.529*squared(p.x+2.71)-.412*squared(p.y-11.79)-.828*squared(p.z-.729));
    float keyed_scale=stock==10?.19:(stock==7?.41:(stock==6?.383:.884));
    shadeColor+=keyed*keyed_scale*(1.-.837*table_zone);
    shadeColor+=bounced*(1.-.539*smoothstep(.667,2.71,rp_luma(incidence)));
    if(stock==4||stock==5){
        float tuft_sheen=rp_square(1.-rp_clamp(dot(finish.normal,rp_v)));
        float cut=smoothstep(-.337,.411,finish.normal.x-finish.normal.z*.626);
        float broad=rp_field(RP_CLOTH,float2(rp_p.x-rp_p.z*.63,rp_p.y-.237*rp_p.z)*.627).a;
        float3 lint=sqrt(max(finish.colour,((float3)(.001))));
        shadeColor+=lint*(.009+.041*cut)*tuft_sheen*(.83+.371*broad)*f1;
        if(parlour>.5){
            float red=smoothstep(.043,.23,shadeColor.r-shadeColor.g);
            float fold=rp_clamp(dot(finish.normal,normalize(float3(-.87,.33,.281))));
            shadeColor*=lerp(((float3)(1.)),float3(.867+.107*fold,1.014,1.029),red);
        }
    }
    if(stock==3||stock==0||stock==6){
        float3 bulb=parlour>.5?float3(-2.71,3.066,-10.83):float3(-2.635,2.813,-1.573);
        float3 to_lamp=bulb-rp_p;
        float d2=dot(to_lamp,to_lamp);
        float pool_l=rp_clamp(.13+dot(finish.normal,normalize(to_lamp)));
        float copper_lobe=parlour>.5?.072:.262;
        shadeColor+=finish.colour*float3(1.,.659,.413)*(copper_lobe*pool_l/(1.+.731*d2))*f1;
    }
    if(parlour>.999&&stock==0&&p.z>.58&&p.z<.67&&abs(p.x+2.71)<.541&&abs(p.y-10.784)<.919&&n.z>.771){
        
        
        float3 refl=reflect(-v,n);
        float flight=(13.019-p.y)/max(.056,refl.y);
        float2 hit=p.xz+refl.xz*flight-float2(-2.71,1.55);
        float trace=exp(-1.842*squared(hit.x)-1.183*squared(hit.y));
        float pool=exp(-3.447*squared(p.x+2.71)-2.184*squared(p.y-11.252));
        float crest=smoothstep(.086,.764,refl.y)*smoothstep(10.09,11.529,p.y);
        shadeColor+=float3(.061,.169,.164)*_WI_monitor*crest*(.11+.89*trace)*(.23+.77*pool)*(.874+.126*f1);
    }
    if(parlour<1. && d>.125){
        
        float3 pos=float3(3.294,-3.115,1.33)-p;
        float u=clamp(dot(pos,v),.0,d);
        float3 radial=pos-v*u;
        float shaft=dusk*(1.-parlour)*(1.-exp(-.43*d))*exp(-dot(radial*float3(.311,.497,.855),radial*float3(.311,.497,.855)));
        float towardLight=sat(dot(-v,float3(.805,-.45,.387)));
        shaft*=lerp(.322,1.,towardLight*towardLight*towardLight)*smoothstep(.17,2.936,d);
        shadeColor=shadeColor*(1.-.091*shaft)+float3(.036,.025,.026)*shaft;
        float reflectedLight=exp(-squared((p.x-.769)*.397)-squared((p.y+1.148)*.501)-squared(p.z*.841));
        if(stock==2 && ((int)_WI_tone)==0){
            shadeColor+=float3(.286,.17,.145)*reflectedLight*dusk*f1*sunvis;
        }
    }
    ALBEDO=max(((float3)(.0)),shadeColor);
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    
    WI_FootValue=actor.w>.5?p:_WI_feet;
}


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
    float2 f2:TEXCOORD7;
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
    o.f0=wig_room;
    o.f1=wig_slope;
    o.f2=wig_local_field;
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
    wig_room=i.f0;
    wig_slope=i.f1;
    wig_local_field=i.f2;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
