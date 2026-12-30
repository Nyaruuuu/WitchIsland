// Built from House/U/velatura.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_velatura_s68"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0.0
        _WI_accent ("accent", Float) = 0.0
        _WI_passage ("passage", Float) = 0.0
        _WI_terrace_light ("terrace_light", Float) = 1.0
        _WI_atelier ("atelier", Float) = 1
        _WI_picture ("picture", Float) = 0.0
        _WI_origin ("origin", Vector) = (0,0,0,0)
        _WI_wearer ("wearer", Vector) = (1000.0,1000.0,1000.0,0)
        _WI_limits ("limits", Vector) = (0,0,0,0)
        [NoScaleOffset] _WI_wood ("wood", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_age ("age", 2D) = "white" {}
        [NoScaleOffset] _WI_patina ("patina", 2D) = "white" {}
        [NoScaleOffset] _WI_knocks ("knocks", 2D) = "white" {}
        [NoScaleOffset] _WI_flower ("flower", 2D) = "white" {}
        [NoScaleOffset] _WI_stamp ("stamp", 2D) = "white" {}
        [NoScaleOffset] _WI_local_shade ("local_shade", 2D) = "white" {}
        [NoScaleOffset] _WI_shades ("shades", 2D) = "white" {}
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
float4 _WI_UpperOpenings;
float _WI_stock;
float _WI_accent;
float _WI_passage;
float _WI_terrace_light;
float _WI_atelier;
float _WI_picture;
float3 _WI_origin;
float3 _WI_wearer;
float4 _WI_limits;
Texture2D _WI_wood;
Texture2D _WI_nap;
Texture2D _WI_age;
Texture2D _WI_patina;
Texture2D _WI_knocks;
Texture2D _WI_flower;
Texture2D _WI_stamp;
Texture2D _WI_local_shade;
Texture2D _WI_shades;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_place;
static float3 wig_vn;


void WI_GVertex(){
    wig_place=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz-_WI_origin;
    wig_vn=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
}
float sq(float x){return x*x;}
float sat(float x){return clamp(x,0.,1.);}
float spot(float3 d){return dot(d,d);}
float lobe(float3 l,float3 n,float3 v,float power){return pow(max(0.,dot(normalize(l+v),n)),power);}
float gauss(float2 v){return exp(-dot(v,v));}
float3 lit(float3 n,float3 p,float3 q,float3 col,float r,float fall){
    float3 l=q-p;
    float D=dot(l,l);
    return col*max(.064,.434+.566*dot(n,l*rsqrt(.01+D)))*exp(-fall*D)/(1.+r*D);
}
float3 local_visibility(float2 q,float row){
    return _WI_local_shade.Sample(WI_trilinear_clamp_sampler,float2(clamp(q.x,.009,.991),(row+clamp(q.y,.012,.988))/6.)).rgb;
}

int rp_studio(int token,int flag){
    if(token==0)return flag==1?RP_VARNISH:RP_WOOD;
    if(token==3)return RP_MARBLE;
    if(token==4)return RP_VARNISH;
    if(token==7)return RP_BRASS;
    if(token==8)return RP_STEEL;
    if(token==9)return RP_IRON;
    if(token==5||token==6||token==12||token==24)return RP_VELVET;
    if(token==13||token==16)return RP_LIME;
    if(token==14||token==11)return RP_PAPER;
    if(token==15||token==22)return RP_CHINA;
    if(token==19)return RP_SLATE;
    if(token==20||token==26)return RP_GLASS;
    if(token==23)return RP_HIDE;
    if(token==17||token==18)return RP_PAINT;
    return RP_CLOTH;
}
void WI_GFragment(){
    float3 p=wig_place; float3 wiTimber=p+WI_LeafDelta;
    float3 v=normalize(CAMERA_POSITION_WORLD-p-_WI_origin);
    float3 n=normalize(wig_vn);
    if(dot(v,n)<0.)n=-n;
    float3 ref=reflect(-v,n);
    float3 base=COLOR.rgb;
    float3 mark=_WI_age.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.696).rgb;
    float3 g=_WI_patina.Sample(WI_trilinear_repeat_sampler,UV*.556).rgb;
    float3 ao=float3(1.,COLOR.a,1.);
    float3 tints=((float3)(1.));
    float polished=.016;
    float rough=23.;
    float metal=0.;
    float day=1.-WI_GetNight();
    float weave=0.;
    float gloss=0.;
    float silhouette=1.-max(0.,dot(n,v));
    bool low=p.y<.151;
    float rubbed=.5;
    if((((int)_WI_stock)>=3 && ((int)_WI_stock)<=6)||low){
        float3 gnd=_WI_shades.Sample(WI_trilinear_clamp_sampler,(p.xz-_WI_limits.xy)/(_WI_limits.zw-_WI_limits.xy)).rgb;
        ao=lerp(ao,gnd,1.-smoothstep(.014,.144,p.y));
    }
    if(((int)_WI_stock)==0||((int)_WI_stock)==4){
        float3 a=_WI_wood.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.808,1.69)).rgb;
        float3 b=_WI_wood.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.48,2.978)+a.gg*.007).rgb;
        float m=(a.x-.5)*.74+(b.x-.5)*.362+(g.r-.378)*.195;
        base*=clamp(.979+1.18*m+.254*(.5-a.g),.423,1.545);
        base+=float3(.024,.013,.006)*smoothstep(.64,.923,a.z)*(.46+.54*mark.b);
        polished=(((int)_WI_accent)==1?.081:.042)*(.383+.837*a.y+.273*m);
        gloss=polished;
        rough=((int)_WI_accent)==1?53.:24.;
        rubbed=clamp(.55+m+g.g*.145,.17,1.);
        if(((int)_WI_stock)==4){polished=.043*rubbed;gloss=.069*rubbed;rough=27.;}
    }else if(((int)_WI_stock)==1||((int)_WI_stock)==2){
        float2 u=abs(WI_LeafInverse(n).z)>.44?wiTimber.xy:wiTimber.zy;
        float3 jacquard=_WI_flower.Sample(WI_trilinear_repeat_aniso4_sampler,u*(((int)_WI_stock)==1?float2(1.44,-1.107):float2(1.99,1.74))).rgb;
        float3 micro=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,u*2.713).rgb;
        float3 limed=_WI_age.Sample(WI_trilinear_repeat_aniso4_sampler,u*.282).rgb;
        float moisture=limed.r*.74+limed.g*.26;
        float stain=_WI_patina.Sample(WI_trilinear_repeat_sampler,u*.72).r;
        if(((int)_WI_stock)==1){
            base=lerp(float3(.027,.039,.077),float3(.106,.126,.19),jacquard.r*(.63+.28*stain));
            float loss=moisture+.093*(.533-micro.r)+.273*smoothstep(2.22,3.41,p.y)+.139*(1.-smoothstep(.61,1.539,p.y));
            float damage=loss+.045*(mark.g-.5)+.065*(stain-.5);
            base*=.79+.29*jacquard.b+.249*(limed.b-.218);
            base*=1.-.55*smoothstep(.653,.721,damage);
            float3 plaster=lerp(float3(.139,.104,.088),float3(.343,.317,.291),limed.g)*(.25+.873*stain+.156*mark.b);
            base=lerp(base,plaster,smoothstep(.71,.729,damage));
            base*=1.-.343*smoothstep(3.211,3.494,p.y);
            base*=.79+.21*smoothstep(.771,1.05,p.y);
        }else{
            base=lerp(float3(.361,.024,.034),float3(.097,.0065,.023),jacquard.g*(.879+.119*micro.g));
            base*=.689+.414*moisture+.204*jacquard.b;
            if(((int)_WI_accent)==1)base*=.681;
            base*=1.-.38*smoothstep(3.814,4.308,p.y);
        }
        base*=.743+.402*micro.b+.135*mark.b;
        polished=.0036;
    }else if(((int)_WI_stock)==3){
        float3 grain=_WI_age.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.394).rgb;
        base*=.302+.45*grain.r+.383*grain.g+.211*g.g+.249*mark.b;
        base*=.997-.269*smoothstep(.634,.811,g.r);
        polished=.074*(.36+grain.g+.371*g.b);
        gloss=.048;
        rough=19.;
        rubbed=.3+g.b*.559+.191*grain.g;
    }else if(((int)_WI_stock)==5||((int)_WI_stock)==6||((int)_WI_stock)==12||((int)_WI_stock)==24){
        
        float3 w0=pow(abs(WI_LeafInverse(n)),((float3)(4.)));
        w0/=max(.001,w0.x+w0.y+w0.z);
        float3 nap0=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,wiTimber.xz*1.134).rgb*w0.y+_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,wiTimber.xy*1.134).rgb*w0.z+_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,wiTimber.zy*1.134).rgb*w0.x;
        if(((int)_WI_stock)==6)base*=_WI_stamp.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
        if(((int)_WI_stock)==24)base*=lerp(((float3)(1.)),float3(.43,.382,.46),.696*_WI_flower.Sample(WI_trilinear_repeat_aniso4_sampler,UV*3.766).g);
        base*=.46+.649*nap0.r+.233*mark.b+.166*nap0.b+.174*g.b;
        weave=((int)_WI_stock)>=12?.21:.027;
        polished=((int)_WI_stock)==12?.01:.005;
    }else if(((int)_WI_stock)>=7&&((int)_WI_stock)<=9){
        float3 stamp0=_WI_knocks.Sample(WI_trilinear_repeat_sampler,UV*.867).rgb;
        base*=.536+.277*stamp0.g+.363*mark.g+.381*stamp0.b;
        float wear=smoothstep(.35,.721,mark.r*.58+stamp0.r*.42);
        if(((int)_WI_stock)==9)base*=.781+.248*g.g+.322*wear;
        polished=(((int)_WI_stock)==7?.796:((int)_WI_stock)==8?.425:.181)*(.675+.41*stamp0.r);
        metal=((int)_WI_stock)==9?.677:.891;
        rough=((int)_WI_stock)==7?59.:43.;
        tints=((int)_WI_stock)==7?float3(1.,.672,.296):float3(.892,.861,.851);
        gloss=.37;
    }else if(((int)_WI_stock)==10||((int)_WI_stock)==11){
        float3 texel=_WI_stamp.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
        float3 paper=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*2.441).rgb;
        base*=texel*(.76+.147*g.g+.228*paper.x+.083*mark.b);
        polished=((int)_WI_stock)==10?.014:.006;
    }else if(((int)_WI_stock)==13||((int)_WI_stock)==14){
        base*=.583+.611*mark.b+.292*g.r;
        if(((int)_WI_stock)==13)base*=float3(.793,.826,.878)*(1.15-.234*mark.g);
        polished=.009;
    }else if(((int)_WI_stock)==15){
        base*=.667+.322*g.b+.291*mark.g;
        polished=.368;rough=83.;gloss=.43;
    }else if(((int)_WI_stock)==16){
        base*=.293+.47*mark.r+.411*mark.g+.323*mark.b+.182*g.g;
        base*=1.-.434*smoothstep(.611,.827,mark.r+.099*g.b);
        polished=.005;
    }else if(((int)_WI_stock)==17){
        base*=.814+.381*g.r;
        polished=.163;rough=53.;gloss=.127;
    }else if(((int)_WI_stock)==18){
        float4 dab=_WI_stamp.Sample(WI_trilinear_clamp_aniso4_sampler,UV);
        if(dab.a<.27)discard;
        base*=.542+dab.r;
        polished=.049;rough=29.;
    }else if(((int)_WI_stock)==19){
        base*=.49+.745*mark.r+.27*mark.b;
        polished=.008;
    }else if(((int)_WI_stock)==22){
        polished=.397;
        rough=46.;gloss=.167;
    }else if(((int)_WI_stock)==23){
        float3 artwork=_WI_stamp.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
        base*=lerp(((float3)(1.)),float3(.2,.15,.09),artwork.g);
        base+=float3(.341,.19,.036)*artwork.r;
        polished=.031;
    }else{
        base*=.684+.35*mark.g+.295*g.b;
        polished=.018;
    }
    float y=p.y;
    float3 receiver=((float3)(1.));
    float receive=0.;
    if((_WI_atelier>.5)){
        if(((int)_WI_stock)==1 && p.x< -2.14){
            receiver=local_visibility(float2(p.z-7.554,p.y+.018)/float2(-7.271,3.612),.0);
            receive=1.;
        }else if(((int)_WI_stock)==1 && p.z>7.474){
            receiver=local_visibility(float2(p.x+2.231,p.y+.015)/float2(7.881,3.64),4.);
            receive=1.;
        }else if(((int)_WI_stock)==1 && p.x>5.49){
            receiver=local_visibility(float2(7.589-p.z,p.y+.031)/float2(7.325,3.616),5.);
            receive=1.;
        }else if(((int)_WI_stock)==16){
            receiver=local_visibility(float2(p.x+2.218,7.567-p.z)/float2(7.811,7.262),3.);
            receive=1.;
        }else if(y>.888&&y<1.075&&p.x<-.739&&p.z>2.01&&p.z<6.101){
            receiver=local_visibility(float2(p.x+2.091,6.21-p.z)/float2(1.381,4.25),1.);
            receive=1.-smoothstep(.922,1.074,y);
        }else if(abs(y-.788)<.19&&p.x>1.095&&p.x<3.74&&p.z>2.666&&p.z<4.01){
            receiver=local_visibility(float2(p.x-1.069,4.048-p.z)/float2(2.721,1.439),2.);
            receive=(1.-smoothstep(.789,.958,y))*smoothstep(.716,.78,y);
        }
    }else{
        if(((int)_WI_stock)==2&&p.x< -19.958){
            receiver=local_visibility(float2(7.565-p.z,p.y)/float2(11.315,4.391),.0);
            receive=1.;
        }else if(((int)_WI_stock)==2&&abs(p.x+10.98)<.126){
            receiver=local_visibility(float2(7.565-p.z,p.y)/float2(11.315,4.391),1.);
            receive=1.;
        }else if(((int)_WI_stock)==2&&abs(p.z+3.7)<.149&&p.x< -10.98){
            receiver=local_visibility(float2(p.x+20.201,p.y)/float2(9.329,4.39),2.);
            receive=1.;
        }else if(((int)_WI_stock)==16&&p.x< -10.98){
            receiver=local_visibility(float2(p.x+20.208,7.556-p.z)/float2(9.376,11.39),3.);
            receive=1.;
        }else if(((int)_WI_stock)==2&&p.z>7.345){
            receiver=local_visibility(float2(p.x+20.201,p.y)/float2(9.329,4.39),4.);
            receive=1.;
        }
    }
    ao.g*=lerp(1.,.233+.767*receiver.g,receive);
    base*=lerp(1.,.185+.815*receiver.r,receive);
    float3 rp_p=p+_WI_origin;
    RPSurface finish=WI_LeafSubstrate(base,rp_p,n,rp_studio(((int)_WI_stock),((int)_WI_accent)),((int)_WI_stock)==0||((int)_WI_stock)==4);
    if(((int)_WI_stock)==0||((int)_WI_stock)==4)finish=rp_boards(finish,base,rp_p,n,UV);
    if(((int)_WI_stock)!=25&&((int)_WI_stock)!=27){
        n=finish.normal;
        ref=reflect(-v,n);
        base=finish.colour;
        ao.g*=finish.cavity;
        rough*=1.251-.478*finish.rough;
    }
    float3 I=((float3)(0.));
    float3 shine=((float3)(0.));
    float3 rim=((float3)(0.));
    float3 warm=float3(1.,.533,.227);
    float sunlight=0.;
    float horizon=.441+.414*n.y;
    float C=0.;
    if((_WI_atelier>.5)){
        float3 q=float3(.023,1.931,-.181);
        float3 l=normalize(q-p);
        float distance=length(p-q);
        float mainLight=.289+.711*max(0.,dot(n,l));
        float pool=1./(1.+.211*sq(distance));
        float fill=smoothstep(-.64,1.,n.y)*.55+.45;
        float wash=ao.g*(.22+.78*day);
        float reach=gauss(float2(p.x*.238,(p.z-.44)*.161));
        float angle=smoothstep(-.06,.61,abs(n.z));
        
        I=float3(.073,.063,.059)*(.44+.411*fill+.036*day);
        I+=float3(.039,.051,.085)*(.504+.496*day)*(.758+.267*horizon);
        I+=float3(.079,.054,.032)*(.45+.55*day)*gauss(float2((p.x+1.62)*.529,(p.z-4.783)*.34))*(.73+.33*fill);
        I+=float3(.092,.061,.042)*gauss(float2((p.x-3.61)*.483,(p.z-6.9)*.581))*(.46+.54*day);
        float window=pow(pool,1.349)*(.082+.951*mainLight)*(.114+.886*ao.g)+reach*.021;
        I+=lerp(float3(.093,.209,.496),float3(1.336,1.521,1.94),day)*window;
        
        float reveal=gauss(float2((p.x+.25)*.674,(p.z-.71)*.69));
        I+=day*float3(.417,.53,.678)*reveal*sat(.523-.489*n.z+.286*n.y);
        I+=float3(.087,.084,.079)*day*gauss(float2((p.x+1.954)*.518,(p.z-3.454)*.396))*(.254+.746*mainLight);
        float bevel=.64+.254*mark.r+.23*mark.b;
        float h=y+max(.0,p.z)*.756;
        float dx=abs(p.x-.343*p.z);
        float profile=h-2.076;
        float radius=length(float2(dx,max(profile,0.)));
        float penumbra=.118+.089*max(.0,p.z);
        float aperture=smoothstep(-penumbra,penumbra,.917-radius)*smoothstep(.0,.45,p.z);
        sunlight=aperture*bevel*(.235+.765*ao.b)*(.114+.886*day);
        I+=sunlight*float3(1.378,1.654,2.1)*(.21+sat(dot(n,normalize(float3(-.343,.756,-1.)))));
        float key=pool*lobe(l,n,v,rough)*1.89+.083*lobe(l,n,v,rough*.316);
        shine+=float3(1.,1.074,1.261)*key*wash;
        float3 rr=p+ref*clamp(-p.z/min(-.016,ref.z),0.,32.);
        float viewport=smoothstep(.1,.362,-ref.z)*(1.-smoothstep(.617,1.928,abs(rr.x)))*smoothstep(-.582,.353,rr.y)*(1.-smoothstep(1.894,3.722,rr.y));
        shine+=float3(.851,.989,1.12)*viewport*wash*(.316+1.18*sq(silhouette));
        float shutters=.624+.376*sat(dot(n,l));
        float ceiling=1.-smoothstep(2.37,3.536,y)*.57;
        float roughen=.88+.17*mark.r+.05*g.b;
        I*=ceiling*shutters*roughen;
        if(((int)_WI_stock)==1)I*=.794;
        if(((int)_WI_stock)==0)base*=float3(.866,.965,1.036);
        if(((int)_WI_stock)==13)I*=.589+.427*sat(dot(n,normalize(float3(.25,.71,-.81))));
        if(((int)_WI_stock)==12||((int)_WI_stock)==5)base*=float3(.81,.895,.924);
        C=reach*day;
        rim=float3(.68,.767,1.)*(.18+window)*(.411+.589*day);
        if(((int)_WI_stock)==3){
            float lowglow=viewport*rubbed*(.381+.619*sq(silhouette))*sqrt(wash);
            I+=float3(.504,.626,.849)*lowglow;
        }
    }else{
        
        float cine=1.-smoothstep(-11.83,-9.85,p.x);
        float viewing=1.-.663*_WI_picture*cine;
        float3 centre=float3(-15.56,3.183,2.406);
        float3 axis=normalize(centre-p);
        float3 amber=float3(1.,.669,.419);
        float shadow=lerp(.322,1.,ao.g);
        float pool=1./(1.+.157*spot(p-centre));
        float key=(.098+.914*sat(dot(n,axis)))*pool*shadow;
        I=float3(.062,.044,.054)*(.44+.376*horizon)+float3(.029,.031,.061)*(.713+.287*day);
        I+=(amber*.938*key+float3(.059,.029,.015)*pool)*viewing;
        shine=amber*lobe(axis,n,v,rough)*pool*shadow*3.671*viewing;
        float3 nearestLamp=centre;
        if(cine>.001){
            float3 candles[7]={float3(-11.475,2.304,5.544),float3(-11.475,2.304,1.593),float3(-13.27,2.221,-3.206),float3(-19.652,2.294,-1.454),float3(-19.65,2.319,6.922),float3(-13.27,2.251,7.043),float3(-17.85,2.294,7.043)};
            for(int j=0;j<7;j++){
                I+=lit(n,p,candles[j],warm*(2.193-.804*_WI_picture),3.375,.304);
                float spot_wall=spot(candles[j]-p);
                I+=warm*exp(-2.947*spot_wall)*(.211+.832*viewing);
                if(spot(candles[j]-p)<spot(nearestLamp-p))nearestLamp=candles[j];
            }
            
            
            float archive=(1.-smoothstep(1.761,1.95,abs(p.x+17.834)))*(1.-smoothstep(.32,.413,abs(p.z+3.282)));
            archive*=smoothstep(.958,1.079,p.y)*(1.-smoothstep(2.954,3.19,p.y));
            float returned=archive*(.28+.72*sat(n.z))*(.362+.638*viewing);
            I+=float3(.287,.206,.146)*returned*(.681+.481*ao.g);
            float screenwash=exp(-.333*sq(p.z-2.966)-.612*sq(p.y-2.264))*smoothstep(18.644,19.649,-p.x);
            I+=float3(.355,.127,.063)*screenwash*viewing*sat(n.x);
            I+=float3(.136,.065,.029)*viewing*exp(-.061*spot(p-float3(-15.75,2.712,2.689)))*(.5+.5*shadow);
            if(((int)_WI_stock)==7)I*=.78+.222*sat(n.y);
            float3 candleDir=nearestLamp-p;
            shine+=warm*lobe(normalize(candleDir),n,v,rough)*1.78/(.81+spot(candleDir));
            float film=_WI_picture*(.738+.262*sin(floor(TIME*16.)*3.463));
            I+=float3(.408,.413,.511)*lit(n,p,float3(-19.521,1.884,2.766),((float3)(1.)),.11,.022)*film;
            if(((int)_WI_stock)==4)I+=float3(.051,.068,.104)*film*gauss((p.xz-float2(-18.443,2.82))*float2(.68,.389));
        }
        if(cine<1.){
            float sx=clamp(round(p.x/6.1),-1.,1.)*6.1;
            float3 sky=float3(sx,2.012,-.076);
            float3 l=normalize(sky-p);
            float dayglass=1./(1.+.38*spot(p-sky));
            float d=dayglass*(.345+.655*ao.g)*(.123+.877*day);
            I+=float3(.545,.684,.913)*d*(.338+.662*sat(dot(n,l)));
            shine+=float3(.881,1.086,1.278)*lobe(l,n,v,rough)*d*2.987;
            float3 candle=float3(sx,3.064,-2.572);
            I+=lit(n,p,candle,amber*.743,.368,.046)*shadow;
            shine+=amber*lobe(normalize(candle-p),n,v,rough)*1.853/(1.+.326*spot(candle-p));
            I+=lit(n,p,float3(sx,2.236,-4.45),warm*.886,2.313,.186);
            C=dayglass*day;
        }
        if(((int)_WI_stock)==4)I+=float3(.042,.014,.004)*(.523+rubbed)*viewing;
        rim=float3(.927,.549,.284)*(.175+key)*viewing+float3(.102,.154,.236)*C;
    }
    if(!(_WI_atelier>.5)){
        float ceiling=1.-smoothstep(3.518,4.375,p.y)*.532;
        float prosc=1.-smoothstep(-11.19,-10.44,p.x);
        float shade=.737+.286*sat(n.y+.103);
        I*=ceiling*(shade+.112*(1.-prosc))*(.869+.197*mark.r+.053*mark.g);
        if(((int)_WI_stock)==2){
            base*=float3(.818,.852,.949)*(.681+.381*prosc);
            I+=float3(.163,.038,.024)*prosc*exp(-.163*sq(y-2.));
        }
        if(((int)_WI_stock)==0)base*=float3(.737,.898,1.104);
        if(((int)_WI_stock)==7)base*=.637;
        if(((int)_WI_stock)==4||((int)_WI_stock)==6)base*=float3(.765,.742,.845);
        if(((int)_WI_stock)==12||((int)_WI_stock)==24){base*=.898;I+=float3(.084,.065,.048);}
        if(((int)_WI_stock)==16)base*=.672;
    }
    
    
    
    float2 gate=(_WI_atelier>.5)?float2(5.519,6.090):float2(9.436,-2.616);
    float2 delta=p.xz-gate;
    if(delta.x> -2.52 && abs(delta.y)<2.34 && y<3.47){
        float aperture=1.-smoothstep(.465,1.235,abs(delta.y));
        float face=smoothstep(-.165,.655,n.x)*smoothstep(-.087,.158,delta.x+.087);
        float depth=smoothstep(-2.51,.0,delta.x)*(WI_HasRoomPose()?(_WI_atelier>.5?_WI_UpperOpenings.x:_WI_UpperOpenings.z):_WI_passage)*aperture;
        float fall=exp(-.673*sq(delta.y)-.271*sq(y-1.735));
        float fringe=smoothstep(.0,.265,delta.x+.044);
        float3 from_hall=float3(.949,.609,.391)*(.89-.147*WI_GetNight());
        float3 through=float3(.817,.747,.937)*((_WI_atelier>.5)?1.-.764*WI_GetNight():.518-.145*WI_GetNight());
        float3 ll=normalize(float3(1.476-delta.x,2.372-y,((_WI_atelier>.5)?-1.209:1.235)-delta.y));
        float flash=lobe(ll,n,v,rough);
        float high=sat(dot(n,ll));
        I+=from_hall*fall*(.522*face+.205*fringe+.271*depth)*(.643+.653*high);
        I+=through*fall*(.263*face+.489*depth)*(.325+.741*sat(n.y+.219));
        shine+=from_hall*flash*fall*(.915*face+.347*depth);
    }
    float3 paint=base*I;
    float edge=smoothstep(.51,.99,silhouette);
    shine=shine*polished*tints;
    if(metal>.2){
        float sky=ref.y*.5+.5;
        float stripe=smoothstep(.184,.25,sky)*(1.-smoothstep(.252,.32,sky))+.36*smoothstep(.69,.74,sky);
        paint+=base*(.078+.968*stripe)*(.18+C+I)*metal;
        paint+=tints*.012*metal*edge;
        if(!(_WI_atelier>.5)&&((int)_WI_stock)==7)paint+=tints*(.017+.138*pow(sat(.22+ref.y),6.))*(.41+.59*sat((y-1.2)*.6));
    }
    paint+=shine;
    if(((int)_WI_stock)!=25&&((int)_WI_stock)!=27){
        float openness=(.17+.83*ao.g)*lerp(1.,rp_clamp(ao.r),.513);
        float retention=1.-.647*smoothstep(.473,1.64,rp_luma(I));
        float3 tint_area=rp_ibl(finish,(_WI_atelier>.5)?23:22,rp_p,v,openness,(_WI_atelier>.5)?.639:.948,.86);
        float wall_bounce=smoothstep(-.54,.839,-n.y);
        if((_WI_atelier>.5)){
            float spill=exp2(-.048*sq(p.x)-.073*sq(p.z-4.033));
            tint_area+=base*float3(.064,.067,.087)*(.121+.879*day)*spill*wall_bounce*openness;
        }else{
            float fireside=exp2(-.064*sq(p.z+2.572)-.073*sq(y-1.321));
            tint_area+=base*float3(.081,.044,.024)*fireside*(.42+.58*wall_bounce)*openness;
        }
        float3 aperture_key=rp_keys(finish,(_WI_atelier>.5)?23:22,rp_p,v,openness,lerp(.534,1.,(WI_HasRoomPose()?(_WI_atelier>.5?_WI_UpperOpenings.y:_WI_UpperOpenings.w):_WI_terrace_light)));
        paint*=(_WI_atelier>.5)?lerp(float3(.959,.954,.966),float3(.912,.918,.932),day):float3(.911,.891,.953);
        paint+=aperture_key*((_WI_atelier>.5)?.585:.689-.458*_WI_picture)+tint_area*retention;
        if((_WI_atelier>.5)){
            float crest=rp_square(1.-sat(dot(n,v)));
            float3 cool=normalize(float3(-28.22,9.22,15.031)-rp_p);
            float turn=smoothstep(-.137,.839,dot(cool,n));
            float fall=exp2(-.092*sq(p.x)-.039*sq(p.z-2.281));
            paint+=(.018*crest+base*(.12+.53*turn))*float3(.049,.088,.171)*fall*openness*WI_GetNight();
        }else if(((int)_WI_stock)==7||((int)_WI_stock)==8||((int)_WI_stock)==9){
            float3 brass_lamp=normalize(float3(-43.78,9.494,-3.025)-rp_p);
            float gold=pow(sat(dot(reflect(-v,n),brass_lamp)),19.);
            float rim0=rp_square(1.-sat(dot(n,v)));
            float fillet=smoothstep(.036,.373,dot(n,brass_lamp));
            paint+=float3(.912,.522,.179)*(gold*.186+.046*rim0+.051*base)*(.17+.83*fillet)*openness*(1.-.739*_WI_picture);
        }
    }
    paint+=rim*sq(silhouette)*(.012+weave*.34+.331*gloss);
    paint*=lerp(1.,.893+.107*sat(n.y+.73),.61);
    if(low){
        float3 rel=p-WI_FootValue;
        float shadow=gauss(rel.xz*float2(3.381,2.827))*exp(-sq(rel.y*3.738));
        paint*=lerp(max(.081,ao.r)*(1.-.69*shadow),1.,smoothstep(.019,.149,y));
    }
    if(((int)_WI_stock)==25){
        paint=float3(12.371,5.316,1.112)*(.951+.037*sin(11.4*TIME+wig_place.z*21.39))*(1.-.68*_WI_picture);
    }
    if(((int)_WI_stock)==26){
        paint+=float3(.397,.314,.215)*(.34+.667*sq(silhouette))*(1.-.67*_WI_picture);
    }
    paint+=float3(.00241,.00189,.0033)+float3(.002,.0025,.0059)*smoothstep(2.,14.,length(VERTEX));
    if((_WI_atelier>.5)){
        
        
        float3 ray=CAMERA_POSITION_WORLD-_WI_origin-p;
        float raylen=length(ray);
        float vz=ray.z<0.?min(-.0001,ray.z):max(.0001,ray.z);
        float2 ends=(float2(0.,4.41)-p.z)/vz;
        float lo=clamp(min(ends.x,ends.y),.0,1.);
        float hi=clamp(max(ends.x,ends.y),.0,1.);
        float beam=.0;
        for(int a=0;a<11;a++){
            float3 sample0=p+ray*lerp(lo,hi,(float(a)+.5)/11.);
            float top=max(.0,sample0.y+.756*sample0.z-2.076);
            float d0=length(float2(sample0.x-.343*sample0.z,top));
            float fall=(1.-smoothstep(.65,1.197+sample0.z*.048,d0));
            beam+=fall*(1.-smoothstep(.1,4.26,sample0.z));
        }
        beam*=min(5.6,(hi-lo)*raylen)/11.;
        paint+=float3(.0086,.0124,.0184)*beam*(.037+.963*day);
        float blue_bounce=gauss(float2(p.x*.346,(p.z-1.083)*.362));
        float3 facing=normalize(float3(.0,1.936,-.09)-p);
        float rim_light=rp_square(silhouette)*smoothstep(-.62,.61,dot(n,facing));
        paint+=(base*float3(.069,.086,.137)*(.49+.51*n.y)+float3(.043,.059,.113)*rim_light)*blue_bounce*ao.g*day;
        
        
        float skylight=sat(1.-smoothstep(.484,4.631,p.z))*gauss(float2(p.x*.519,0.));
        float cast=gauss(float2((p.x+1.619)*1.367,(p.z-4.293)*.432));
        float floor0=1.-smoothstep(.119,.616,y);
        float colour=dot(float3(.292,.592,.116),paint);
        if(((int)_WI_stock)==18||((int)_WI_stock)==17||((int)_WI_stock)==5||((int)_WI_stock)==12){
            paint=lerp(paint,((float3)(colour)),((int)_WI_stock)==18?.425:.233);
            paint*=((int)_WI_stock)==5?.702:.794;
        }
        if(((int)_WI_stock)==10||((int)_WI_stock)==11||((int)_WI_stock)==14)paint*=lerp(float3(.72,.73,.822),float3(.898,.916,.982),skylight);
        paint*=1.-.41*cast*floor0;
        paint*=lerp(float3(.777,.778,.845),float3(.974,.997,1.025),day);
        paint+=float3(.032,.037,.044)*skylight*day*sat(.245+.712*n.y-.481*n.z);
        paint+=float3(.007,.0079,.0092)*gauss((p-float3(-1.711,1.401,3.718)).yz*float2(.784,.37))*(.241+.71*day);
    }else if(((int)_WI_stock)==6){
        paint=lerp(paint,((float3)(dot(paint,float3(.33,.527,.143)))),.139)*.807;
    }
    ALBEDO=max(paint,((float3)(0.)));
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p-_WI_origin;
    if(!WI_HasRoomPose() || !((_WI_stock>=3 && _WI_stock<=6) || _WI_stock==19)) actor.w=0.;
    WI_FootValue=actor.w>.5?p:_WI_wearer;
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
    o.f0=wig_place;
    o.f1=wig_vn;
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
    wig_place=i.f0;
    wig_vn=i.f1;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
