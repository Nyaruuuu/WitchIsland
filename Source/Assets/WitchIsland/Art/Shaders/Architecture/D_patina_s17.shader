// Built from House/D/Materials/patina.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/D_patina_s17"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0
        _WI_variant ("variant", Float) = 0
        _WI_night ("night", Float) = 0.0
        _WI_opened ("opened", Float) = 1.0
        [NoScaleOffset] _WI_oak ("oak", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_recess ("recess", 2D) = "white" {}
        [NoScaleOffset] _WI_floor_map ("floor_map", 2D) = "white" {}
        [NoScaleOffset] _WI_litho ("litho", 2D) = "white" {}
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_oxide ("oxide", 2D) = "white" {}
        [NoScaleOffset] _WI_breccia ("breccia", 2D) = "white" {}
        [NoScaleOffset] _WI_damask ("damask", 2D) = "white" {}
        [NoScaleOffset] _WI_paper ("paper", 2D) = "white" {}
        _WI_feet ("feet", Vector) = (0.0,30.0,0.0,0)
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
#include "../Chroma.cginc"
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
float _WI_stock;
float _WI_variant;
float _WI_night;
float _WI_opened;
Texture2D _WI_oak;
Texture2D _WI_nap;
Texture2D _WI_recess;
Texture2D _WI_floor_map;
Texture2D _WI_litho;
Texture2D _WI_grain;
Texture2D _WI_oxide;
Texture2D _WI_breccia;
Texture2D _WI_damask;
Texture2D _WI_paper;
float3 _WI_feet;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(13.8400000000,0.,-3.8600000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(3.8600000000,0.,13.8400000000,1.));

void WI_GVertex(){
    wig_wp=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul((WI_Mul(((float3x3)(to_room)),MODEL_NORMAL_MATRIX)),NORMAL);
}
float sq(float a){return a*a;}
float spot(float x,float y){return 1./(1.+sq(x/y));}
float pool(float2 v,float2 halfsize){
    float2 d=v/halfsize;
    return max(0.,1./(1.+dot(d,d))-.047);
}

float reflection(float3 p,float3 dir,float3 source,float2 rad){
    float3 d=source-p;
    float2 pt=d.xz-dir.xz*max(.01,d.y/max(dir.y,.01));
    return pool(pt,rad+abs(dir.xz)*.26)*smoothstep(.02,.22,dir.y);
}
float fenestra(float3 p,float3 dir,float2 drift){
    float d=clamp(-dir.x,.0,1.);
    float3 pt=p+dir*((p.x+12.262)/max(.04,d));
    float2 l=float2(pt.y-2.178,pt.z+6.272)+drift*.324;
    float q=abs(l.y-round(l.y/2.184)*2.184);
    float w=(1.-smoothstep(.31,1.163,q))*(1.-smoothstep(.596,1.324,abs(l.x)));
    return d*w*(1.-smoothstep(2.846,3.357,abs(l.y)));
}
float gap(float2 p,float2 origin,float2 arm){
    float2 v=p-origin;
    return length(v-arm*clamp(dot(v,arm)/dot(arm,arm),0.,1.));
}

float morning(float3 p,float3 n) {
    float dx=max(.0,p.x+12.262);
    float h=p.y+dx*.689;
    float w=p.z+6.272-dx*.266;
    float local=abs(w-round(w/2.184)*2.184);
    float soft=.061+.031*dx;
    float c=.539+local;
    float tip=3.191-1.098+sqrt(max(.0,1.496-c*c));
    float field=(1.-smoothstep(.691-soft,.691+soft,local))*(1.-smoothstep(2.943,3.047,abs(w)));
    field*=smoothstep(1.27-soft,1.29+soft,h)*(1.-smoothstep(tip-soft,tip+soft,h));
    float xbar=min(min(abs(h-1.443),abs(h-2.069)),abs(h-2.576));
    float ybar=abs(local-round(local/.344)*.344);
    float gate=1.-.323*exp(-sq(min(xbar,ybar)/(.032+.012*dx)));
    float v=clamp(dot(n,float3(-.797,.558,-.206)),.0,1.);
    
    float b=clamp((p.x+8.6)*.689+p.y,.0,3.6);
    float edge=smoothstep(.606,.96,b)+(1.-smoothstep(-10.104,-9.76,p.x));
    float under=1.-(1.-smoothstep(.0,.31,abs(p.z+5.984-.24*max(.0,p.x+8.6))-1.646))*(1.-min(1.,edge));
    return field*gate*v*under*smoothstep(.421,.831,dx)*(.606+.394*max(0.,n.y));
}

void WI_GFragment(){
    
    IRRADIANCE=float4(lerp(float3(0.06387,0.05989,0.07946),float3(0.04116,0.03589,0.06825),(max(_WI_night,WI_GetNight()))),1.);
    float3 v=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz;
    float3 n=normalize(wig_wn);
    float3 refl=reflect(-v,n);
    float facing=clamp(dot(NORMAL,VIEW),0.,1.);
    float rim=pow(1.-facing,3.18);
    float h=wig_wp.y;
    float x=wig_wp.x;
    float z=wig_wp.z;
    bool kitchen=x< -6.02;
    float3 wiTimber=wig_wp+(WI_Mul(to_room,float4(WI_LeafDelta,0.))).xyz; float2 local=float2(wiTimber.x-wiTimber.z*.866,wiTimber.y+.646*wiTimber.z);
    float2 uvfloor=(float2(x,-z)+float2(12.75,2.25))/float2(19.,14.);
    float tone=lerp(1.,.626,(max(_WI_night,WI_GetNight())));
    float3 base=COLOR.rgb;
    float3 add=((float3)(0.));
    float rough=.731;
    float shine=.226;
    float metal=0.;
    bool cached=UV2.x>.00012 && UV2.y>.00012;
    float3 rays=((float3)(1.));
    if(cached)rays=_WI_recess.Sample(WI_trilinear_clamp_sampler,UV2).rgb;
    float ao=rays.r;
    float2 broad=float2(wiTimber.x+.733*wiTimber.z,.811*wiTimber.y-.661*wiTimber.z);
    float3 noise=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,broad*.683).rgb;
    float speck=smoothstep(.661,.789,noise.r*.72+noise.g*.379);
    float heart=pool(wig_wp.xz-float2(0.,-10.329),float2(.79,1.423))*spot(h-.53,.827);
    float2 head=float2(x+.11,z+5.416);
    float warm=pool(head,float2(3.39,4.496));
    float3 near_glass=float3(.163,.296,.508)*(1.-.776*(max(_WI_night,WI_GetNight())));
    float3 candle=float3(.248,.108,.029);
    if(((int)_WI_stock)==0 || (((int)_WI_stock)==1 && ((int)_WI_variant)==0)){
        float3 f=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.672,1.136)).rgb;
        float3 s=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.154,3.092)+f.xy*.0053).rgb;
        float grain0=(f.x-.515)*.649+(s.x-.516)*.39+(f.z-.492)*.168;
        float glaze=smoothstep(.542,.844,f.g*.891+s.b*.266+rim*.081);
        float worn=smoothstep(.636,.769,s.g*.533+f.b*.376+s.r*.27);
        float chips=smoothstep(.581,.686,noise.g*.556+noise.b*.326+s.g*.223);
        float pit=smoothstep(.576,.722,noise.g*.488+f.g*.249+s.b*.338+speck*.089);
        base*=clamp(1.+grain0,.462,1.826)*(1.-.227*glaze);
        base*=1.-.143*speck-.142*chips-.156*pit;
        base+=float3(.021,.012,.007)*worn;
        base*=kitchen?float3(.785,.746,.737):float3(.586,.609,.683);
        rough=.617+(f.y-.526)*.263+glaze*.14+chips*.077;
        shine=.284;
        float stripe=spot(refl.y-.511,.23);
        float3 lacquer=lerp(float3(.0047,.0036,.0035),float3(.043,.023,.014),rim);
        add+=lacquer*(.178+stripe*.686)*(.738+.343*s.r)*tone;
        if(((int)_WI_stock)==0){
            if(((int)_WI_variant)==3){base*=.724;add*=.684;}
            if(((int)_WI_variant)==4 || ((int)_WI_variant)==2){
                rough-=.102;
                shine=.386;
                if(n.y>.5){
                    float varnish=(.296+.242*rim)*(1.117-.537*glaze-.298*pit)*n.y;
                    if(!kitchen){
                        float pool0=reflection(wig_wp,refl,float3(-1.982,2.89,-11.06),float2(.384,1.872));
                        float pool1=reflection(wig_wp,refl,float3(-4.266,2.84,-10.91),float2(.357,1.777));
                        float pool2=reflection(wig_wp,refl,float3(2.143,2.731,-10.898),float2(.497,1.759));
                        float glow=spot(refl.y-.283,.267)*.051;
                        
                        
                        float distance_light=spot(z+8.262,1.909);
                        float2 glint=float2(x-refl.x*(z+10.619)/max(.15,-refl.z),refl.y);
                        float gild=(spot(glint.x+1.913,.901)+.89*spot(glint.x+4.467,1.015));
                        glow+=.741*gild*distance_light*smoothstep(.279,.897,-refl.z)*(.25+.812*rim);
                        add+=float3(.424,.212,.058)*(pool0+pool1*.731+pool2*.784+glow)*(.795+f.r*.49)*varnish*tone;
                    }else{
                        float win=fenestra(wig_wp,refl,noise.rg-.5);
                        add+=near_glass*win*varnish;
                    }
                }
            }
            if(((int)_WI_variant)==5)rough+=.088;
            if(((int)_WI_variant)==6)shine=.146;
            base*=.741+.259*smoothstep(.0,.167,h);
            if(h<.11)add*=.56;
        }else{
            rough=.429+.154*glaze+.07*pit;shine=.268;
            float heat=pool(wig_wp.xz-float2(0.,-9.653),float2(.693,1.676));
            float flash=reflection(wig_wp,refl,float3(.0,.613,-10.456),float2(.558,.898));
            float w=(.637+.41*s.r)*(1.-.439*glaze-.461*pit);
            add+=float3(.354,.078,.013)*(heat*.42+flash*.806)*w;
            float spill=pool(wig_wp.xz-float2(-5.438,-9.338),float2(.96,.688));
            add+=near_glass*spill*_WI_opened*.274;
            add+=candle*.32*w*(reflection(wig_wp,refl,float3(1.974,2.829,-11.096),float2(.391,1.14))+
                    reflection(wig_wp,refl,float3(4.414,2.84,-11.096),float2(.347,1.072)))*tone;
        }
    }else if(((int)_WI_stock)==1){
        float3 f=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*.839).rgb;
        float3 marble=_WI_breccia.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*.437+f.rg*.006).rgb;
        float wear=smoothstep(.579,.72,.637*f.b+.226*f.r+.203*marble.r);
        float stain=smoothstep(.615,.777,marble.g*.421+noise.b*.611+noise.g*.132);
        base*=clamp(.815+.23*(f.r-.42)+.18*(marble.g-.5)-.249*wear-.166*stain,.339,1.293);
        rough=.493+.176*wear;shine=.273;
        float f0=(.41+.316*rim)*(1.-.433*wear-.219*stain);
        if(((int)_WI_variant)==1){rough=.852;shine=.084;f0=0.;}
        if(kitchen && h<.07 && n.y>.81){
            add+=near_glass*fenestra(wig_wp,refl,noise.xy-.49)*f0;
            add+=candle*(reflection(wig_wp,refl,float3(-9.322,2.4,-9.554),float2(.481,.832))+
                    reflection(wig_wp,refl,float3(-9.322,2.4,-2.969),float2(.481,.832)))*f0*.349;
        }
    }else if(((int)_WI_stock)==2){
        float3 f=_WI_nap.Sample(WI_trilinear_repeat_sampler,UV*.69).rgb;
        float2 d=float2(2.943,4.152)-abs(wig_wp.xz-float2(-2.412,-5.36));
        float border=min(d.x,d.y);
        float wiGL_line=(1.-smoothstep(.012,.019,abs(border-.129)))+
                   (1.-smoothstep(.003,.009,abs(border-.179)));
        float worn=smoothstep(.591,.725,noise.g*.519+noise.r*.377+f.g*.211);
        float tiny=smoothstep(.648,.771,noise.b*.691+f.b*.342+noise.g*.113);
        base*=clamp(.934+(f.r-.54)*.762+(noise.b-.47)*.331-worn*.447-.255*tiny,.336,1.35);
        base*=float3(.659,.69,.754)*(1.-.614*wiGL_line);
        float bloom=pool(wig_wp.xz-float2(.119,-9.634),float2(1.36,1.816));
        add+=float3(.023,.004,.003)*rim*tone+float3(.347,.027,.004)*bloom*.496;
        rough=.926;shine=.123;
    }else if(((int)_WI_stock)==3){
        float3 f=_WI_nap.Sample(WI_trilinear_repeat_sampler,UV*.862+local*.294).rgb;
        float twill=clamp(1.+(f.r-.465)*.86+(noise.b-.497)*.328,.658,1.39);
        base*=twill*(1.-.216*speck);
        if(((int)_WI_variant)<2){
            base*=float3(.799,.821,.766);
            add+=float3(.0047,.0068,.01)*(.277+rim*.682)*tone;
        }else add+=base*.022*rim;
        rough=.854;shine=.227;
    }else if(((int)_WI_stock)==4){
        float3 ox=_WI_oxide.Sample(WI_trilinear_repeat_sampler,local*.509).rgb;
        float scuff=smoothstep(.576,.727,ox.g*.289+noise.g*.571+noise.b*.213);
        float pattern=_WI_damask.Sample(WI_trilinear_repeat_aniso4_sampler,UV).r;
        float end=min(abs(h-1.018),abs(h-4.653));
        base*=float3(.669,.689,.762)*(.838+.237*noise.r+.16*ox.r-.268*scuff-.236*speck);
        base*=lerp(.757,1.184,pattern);
        base+=float3(.021,.0039,.0038)*pattern;
        base*=lerp(.413,1.,smoothstep(.0,.567,end));
        add+=float3(.00153,.00017,.00021)*(.578+.523*pattern+.23*noise.r)*tone;
        rough=.932;shine=.113;
    }else if(((int)_WI_stock)==5){
        float3 f=_WI_grain.Sample(WI_trilinear_repeat_sampler,local*.961).rgb;
        float3 pat=_WI_oxide.Sample(WI_trilinear_repeat_sampler,broad*.79).rgb;
        float age=smoothstep(.563,.762,f.g*.535+pat.y*.393+noise.b*.226);
        if(((int)_WI_variant)==0 || ((int)_WI_variant)==3)age*=.659;
        base*=clamp(.91+.24*(f.r-.318)+.175*(pat.r-.528)-.393*age-.122*speck,.442,1.164);
        rough=.319+.262*age+.077*f.y;
        shine=.422;metal=.488;
        float seam=spot(refl.x+.46,.158)*(.44+.626*spot(refl.z-.26,.671));
        float edge=spot(refl.x+.727,.036);
        float flash=spot(refl.y-.461,.072);
        float gold=spot(refl.z-.688,.057);
        float amount=.079+seam*.525+edge*.507+flash*.653+rim*.585+.233*gold;
        
        float lip=spot(refl.y-.212,.027)*(.47+.53*spot(refl.x-.451,.317));
        float trace=spot(refl.x-.417,.042)*spot(refl.y-.273,.463);
        if(((int)_WI_variant)==0 || ((int)_WI_variant)==3){
            amount+=.347*lip+.506*trace;
            base*=.646+.402*smoothstep(-.724,.409,refl.y);
        }
        float3 image=float3(.085,.058,.043);
        if(((int)_WI_variant)==1){rough+=.12;amount*=.56;metal=.329;}
        if(((int)_WI_variant)==2){image=float3(.167,.102,.059);rough-=.087;metal=.617;}
        if(((int)_WI_variant)==3){image=float3(.186,.075,.038);rough+=.052;metal=.634;}
        add+=image*amount*(1.-age*.663)*tone;
        if(kitchen){
            float window=fenestra(wig_wp,refl,noise.xy-.5);
            float brushed=.976+.113*(pat.x-.443)-.19*age;
            float3 reflectance=((int)_WI_variant)==3?float3(.796,.559,.478):((int)_WI_variant)==1?float3(.622,.651,.566):((float3)(1.));
            add+=near_glass*reflectance*(window*.607+seam*.096)*(.897-.33*age)*brushed;
            if(((int)_WI_variant)==3){
                float streak=spot(refl.y-.126,.047)*spot(refl.x+.548,.337);
                add+=float3(.204,.132,.077)*(.13*age+.467*streak+.217*rim)*tone;
            }
            add+=float3(.199,.076,.008)*pool(wig_wp.xz-float2(-9.22,-2.49),float2(.734,.279))*spot(h-.491,.184);
        }else{
            add+=float3(.374,.118,.011)*heart*(.33+flash+rim);
            add+=float3(.118,.058,.018)*spot(refl.z+.85,.154)*spot(refl.y-.186,.128)*tone;
        }
    }else if(((int)_WI_stock)==6){
        float3 f=_WI_breccia.Sample(WI_trilinear_repeat_sampler,local*.637).rgb;
        float3 m=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,broad*2.146+noise.rg*.036).rgb;
        float age=smoothstep(.6,.766,m.g*.277+f.g*.326+noise.b*.529);
        float pore=smoothstep(.628,.729,noise.g*.58+f.r*.254+m.b*.248);
        base*=max(.396,.948+.29*(noise.g-.56)+.231*(f.b-.49)-.166*pore-.326*age-.116*speck);
        shine=.209;rough=.719+.155*age;
        if(((int)_WI_variant)==5){
            float2 a=frac(UV);
            float to_edge=.5-max(abs(a.x-.5),abs(a.y-.5));
            float w=max(.002,fwidth(to_edge)*.57);
            float joint=1.-smoothstep(.008-w,.01+w,to_edge);
            float bevel=(1.-smoothstep(.011,.054,to_edge))*(1.-joint);
            float id=frac(sin(dot(floor(UV),float2(.83,2.176)))*191.01);
            float scuff=smoothstep(.597,.719,.627*noise.r+.43*m.g+.077*id);
            base*=float3(.731,.783,.824)*(.983-.396*joint+.171*bevel+.082*id-.18*scuff);
            rough=.399+.204*scuff;
            shine=.351;
            add+=near_glass*(.018+.296*bevel+.078*spot(refl.y-.439,.04))*fenestra(wig_wp,refl,noise.xy-.5);
        }
        if(!kitchen && z< -9.843 && abs(x)<1.36){
            float burn=(1.-smoothstep(.341,.877,abs(x)))*spot(h-.586,.537);
            float firepit=smoothstep(10.342,10.717,-z)*burn;
            float stone=pool(wig_wp.xy-float2(0.,.553),float2(.793,.577));
            float shade=smoothstep(1.591,4.191,h);
            float flank=spot(abs(x)-.954,.103)*spot(h-2.869,.665);
            float pocket=smoothstep(10.387,10.616,-z)*(1.-smoothstep(.98,1.11,h));
            base*=float3(.455,.482,.569)*(1.-.641*firepit)*(1.-shade*.307)*(1.-pocket*.619);
            add+=float3(.116,.049,.008)*flank*(.133+.867*max(.0,abs(n.x)));
            add+=float3(.191,.033,.003)*stone*(.079+.164*firepit)*(.869+.131*sin(TIME*5.41+x*6.3));
        }
        if(((int)_WI_variant)==3){
            base*=.221;
            add*=.263;
            float lit=smoothstep(.514,.724,m.b*.567+noise.r*.678);
            add+=float3(.191,.019,.002)*(.051+.965*lit)*(.825+.16*sin(TIME*5.988+x*8.2));
        }
    }else if(((int)_WI_stock)==7 || ((int)_WI_stock)==8){
        float3 stain=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,local*2.227).rgb;
        rough=((int)_WI_stock)==7?.312:.218;
        shine=.422;
        float streak=spot(refl.x+.624,.092)*spot(refl.y-.414,.375);
        float streak2=spot(refl.z+.89,.075)*spot(refl.y-.329,.33);
        float mask=1.064-(noise.r-.215)*.126-stain.g*.087;
        rough+=.073*noise.r;
        base*=mask*(.921+.166*stain.g);
        if(((int)_WI_stock)==7 && ((int)_WI_variant)==1){
            base*=1.34;
            rough=.677;shine=.187;
            streak*=.254;streak2*=.375;
            add+=base*.189;
        }
        if(((int)_WI_stock)==8){
            metal=.123;base*=1.114+rim*.613;
            add+=float3(.047,.024,.011)*spot(refl.x+.942,.091);
            if(((int)_WI_variant)==1){metal=.16;rough=.134;shine=.546;}
        }
        float3 glaze=lerp(float3(.506,.305,.153),float3(.339,.382,.428),kitchen?1.:0.);
        add+=glaze*(streak*.216+streak2*.152+smoothstep(.63,.702,refl.y)*.037+rim*.057)*tone*mask;
        if(kitchen)add+=near_glass*fenestra(wig_wp,refl,noise.xy-.5)*.171*mask;
    }else if(((int)_WI_stock)==9){
        float fleck=smoothstep(.607,.734,noise.r*.548+noise.g*.468+noise.b*.114);
        float3 crumb=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,broad*5.794).rgb;
        float pits=smoothstep(.694,.766,crumb.b*.494+crumb.g*.628);
        base*=clamp(1.+.23*(noise.r-.472)+.38*(crumb.g-.513)-.153*fleck-.204*pits,.493,1.233);
        rough=.427;shine=.345;
        if(((int)_WI_variant)==0){
            float glint=spot(refl.x-.641,.097)*spot(refl.y-.218,.255);
            add+=base*.061+float3(.397,.225,.083)*glint*.429*tone;
        }
        if(((int)_WI_variant)==1 || ((int)_WI_variant)==3){
            rough=.849;shine=.144;
            add+=base*.064;
            if(((int)_WI_variant)==1)base+=float3(.024,.012,.005)*smoothstep(.614,.789,crumb.r*.714+noise.r*.427);
        }
        if(((int)_WI_variant)==2){rough=.324;shine=.386;}
        if(!kitchen){base=lerp(base,((float3)(dot(base,float3(.377,.536,.087)))),.121);add*=.787;}
    }else{
        float3 ink=_WI_paper.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
        base*=ink*(.747+.427*noise.x);
        rough=.929;shine=.102;
    }
    if(((int)_WI_stock)==1 || ((int)_WI_stock)==2){
        if(h<.068){
            ao=_WI_floor_map.Sample(WI_trilinear_clamp_sampler,uvfloor).r;
            if(x< -4.2 && z< -7.73){
                float t=_WI_opened*1.788962;
                float2 arm=float2(-sin(t),cos(t))*1.344;
                float dist=gap(wig_wp.xz,float2(-6.103,-10.043),arm);
                ao*=1.-.645*spot(max(0.,dist-.054),.082);
            }
            float human=pool(wig_wp.xz-WI_FootValue.xz,float2(.205,.144));
            ao*=1.-.696*human*spot(max(0.,WI_FootValue.y-h),.186);
        }
    }
    if(x>4.91 && x<5.671 && z< -4.191 && z> -8.211 && h<3.01){
        float cavern=smoothstep(4.92,5.491,x);
        float d=abs(WI_Mod(h-.339+.2365,.473)-.2365);
        ao*=(1.-.442*cavern)*(.612+.388*smoothstep(.0,.046,d));
    }
    if(((int)_WI_stock)>=5 && ((int)_WI_stock)!=6){
        float support=8.;
        if(x>1.326 && x<2.814 && z< -2.116 && z> -6.783)support=abs(h-.897);
        if(x<-.414 && x> -4.586 && z< -2.307 && z> -8.957)support=abs(h-.758);
        if(x>4.89 && z< -.608 && z> -4.02)support=abs(h-.90);
        if(z>1.08 && x<0.)support=abs(h-.926);
        if(kitchen){
            if(x> -10.049 && x< -8.58 && z< -4.121 && z> -7.792)support=abs(h-.917);
            if(z< -10.32 || x< -11.5)support=abs(h-.903);
            if(z> -2.481)support=abs(h-.939);
            if(x> -6.901 && z< -4.292 && z> -7.501)support=abs(WI_Mod(h-.259+.266,.533)-.266);
        }
        ao*=.448+.552*smoothstep(.0,.034,support);
    }
    if(cached){
        ao*=.718+.282*rays.g;
        float reach=rays.b;
        add*=.767+.233*reach;
        if(kitchen){
            float d=pool(wig_wp.xz-float2(-11.36,-6.272),float2(3.061,3.489));
            add+=near_glass*(.021+.31*base)*(.24+.76*reach)*d;
        }else{
            add+=float3(.153,.044,.009)*(.021+.641*base)*heart*reach;
        }
    }
    if(!kitchen){
        if(((int)_WI_stock)==9 || ((int)_WI_stock)==7 || ((int)_WI_stock)==8){
            base*=float3(.709,.655,.606);
            add*=.804;
        }
        if(((int)_WI_stock)==5){add*=.852;}
        
        if(((int)_WI_stock)==0){
            float plinth=(1.-smoothstep(.0,.873,abs(h-.487)))*smoothstep(4.717,5.71,abs(x));
            float top=smoothstep(3.42,4.88,h);
            float path=smoothstep(4.39,5.436,abs(x))+smoothstep(9.81,11.33,-z)+smoothstep(.836,1.97,z);
            add+=float3(.0021,.0023,.0032)*(.494+.258*path+.166*plinth+.936*top)*(.668+.668*noise.r)*tone;
        }
        if(((int)_WI_stock)==6 && h>4.35)add+=float3(.0038,.0036,.0045)*smoothstep(4.35,4.986,h)*tone;
        float coving=1.-smoothstep(3.418,4.72,h);
        base*=.609+.391*coving;
        if(((int)_WI_stock)==4)base*=.621+.379*coving;
    }
    if(kitchen && x< -7.04 && (max(_WI_night,WI_GetNight()))<1. && h<2.64){
        float day=morning(wig_wp,n);
        float visibility=cached?.352+.648*rays.b:1.;
        add+=(float3(.03,.047,.073)+float3(.228,.313,.405)*base)*day*visibility*(1.-(max(_WI_night,WI_GetNight())));
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int grain_class=RP_PAINT;
    if(((int)_WI_stock)==0){
        grain_class=((int)_WI_variant)==4?RP_VARNISH:(((int)_WI_variant)==1||((int)_WI_variant)==5?RP_STAVE:RP_WOOD);
    }
    if(((int)_WI_stock)==2)grain_class=RP_VELVET;
    if(((int)_WI_stock)==3)grain_class=((int)_WI_variant)==0?RP_VELVET:(((int)_WI_variant)==1?RP_HIDE:RP_CLOTH);
    if(((int)_WI_stock)==4)grain_class=RP_PAPER;
    if(((int)_WI_stock)==5)grain_class=((int)_WI_variant)==0?RP_STEEL:(((int)_WI_variant)==1?RP_IRON:(((int)_WI_variant)==2?RP_BRASS:RP_BRONZE));
    if(((int)_WI_stock)==1)grain_class=((int)_WI_variant)==0?RP_VARNISH:(((int)_WI_variant)==1?RP_WOOD:(((int)_WI_variant)==2?RP_MARBLE:RP_TILE));
    if(((int)_WI_stock)==6)grain_class=((int)_WI_variant)==3?RP_BARK:(((int)_WI_variant)==4?RP_LIME:(((int)_WI_variant)==5?RP_TILE:RP_STONE));
    if(((int)_WI_stock)==7)grain_class=((int)_WI_variant)==0?RP_CHINA:RP_PAINT;
    if(((int)_WI_stock)==8)grain_class=((int)_WI_variant)==0?RP_GLASS:RP_WATER;
    if(((int)_WI_stock)==9)grain_class=((int)_WI_variant)==3?RP_LEAF:(((int)_WI_variant)==1?RP_LIME:RP_PAINT);
    if(((int)_WI_stock)==10)grain_class=RP_PAPER;
    RPSurface rp_m=WI_LeafSubstrate(base,rp_p,rp_n,grain_class,((int)_WI_stock)==0||(((int)_WI_stock)==1&&((int)_WI_variant)<2));
    if(((int)_WI_stock)==0||(((int)_WI_stock)==1&&((int)_WI_variant)<2))rp_m=rp_boards(rp_m,base,rp_p,rp_n,UV);
    base=rp_m.colour;
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
    rough=lerp(rough,rp_m.rough,((int)_WI_stock)==5?.243:(((int)_WI_stock)==7?.369:.538));
    metal=lerp(metal,rp_m.metal,((int)_WI_stock)==5?.219:.429);
    shine=lerp(shine,.31+.241*rp_m.coat+.146*rp_m.metal,((int)_WI_stock)==5?.173:.238);
    ao*=rp_m.cavity;
    float contact=clamp(ao,.067,1.);
    float footlight=1.-.84*smoothstep(.19,.993,n.y);
    float hearth_return=exp2(-.233*x*x-.133*(z+10.118)*(z+10.118)-.229*(h-.743)*(h-.743));
    float3 radiance=rp_ibl(rp_m,kitchen?8:7,rp_p,rp_v,contact,kitchen?.646:.589,kitchen?.764:.627);
    if(kitchen){
        float zenith=exp2(-.097*(x+10.72)*(x+10.72)-.087*(z+5.27)*(z+5.27));
        radiance+=base*float3(.074,.104,.148)*zenith*(.27+.73*footlight)*contact*(1.-.81*(max(_WI_night,WI_GetNight())));
    }else{
        
        float3 hot=float3(.194,.059,.016)*hearth_return*(.234+.766*footlight);
        float3 window_fill=float3(.012,.016,.029)*(.4+.6*rp_clamp(n.y+.137))*(1.-(max(_WI_night,WI_GetNight()))*.691);
        radiance+=base*(hot+window_fill)*contact;
    }
    if(!kitchen&&(((int)_WI_stock)==5||((int)_WI_stock)==7||((int)_WI_stock)==8||((int)_WI_stock)==9)){
        
        
        float3 key0=normalize(float3(3.518,4.099,-5.911)-wig_wp);
        float3 key1=normalize(float3(-2.461,4.614,-7.97)-wig_wp);
        float t0=rp_clamp(dot(refl,key0));
        float t1=rp_clamp(dot(refl,key1));
        float facing0=rp_clamp(.18+.55*dot(n,key0)+.27*dot(n,key1));
        float wide=pow(t0,18.)+.81*pow(t1,14.);
        float glint0=pow(t0,97.)+.81*pow(t1,83.);
        float film0=((int)_WI_stock)==9?.042:(((int)_WI_stock)==5?.738:(((int)_WI_stock)==8?.594:.442));
        float3 warm0=float3(1.,.812,.604);
        float rim0=rp_square(1.-rp_clamp(dot(n,v)));
        float scale0=contact*(1.-.38*(max(_WI_night,WI_GetNight())));
        radiance+=warm0*scale0*(base*(.007+.016*facing0)+film0*(.031*wide+.277*glint0+.026*rim0));
        radiance+=float3(.028,.047,.067)*film0*scale0*rim0*rp_clamp(.51+n.y);
    }
    if(grain_class==RP_CHINA||grain_class==RP_GLASS||((int)_WI_stock)==5||grain_class==RP_VARNISH){
        
        
        float3 r=reflect(-rp_v,rp_m.normal);
        float3 face_rt=kitchen?float3(20.11,2.25,-16.158):float3(15.116,2.828,-4.135);
        float3 source=normalize(face_rt-rp_p);
        float3 across=normalize(cross(source,float3(0.,1.,.01)));
        float3 rise=cross(across,source);
        float fuzz=lerp(.029,.169,rp_m.rough);
        float band=abs(dot(r,rise));
        float cap=abs(dot(r,across));
        float sheen=(1.-smoothstep(.049,.049+fuzz,band))*(1.-smoothstep(.194,.287+fuzz,cap));
        float wet=rp_square(1.-rp_clamp(dot(rp_v,rp_m.normal)));
        float3 strip=lerp(float3(1.,.82,.632),float3(.691,.853,1.),float(kitchen));
        float strength=(((int)_WI_stock)==5?.414:(grain_class==RP_VARNISH?.071:.186))*(kitchen?.823:.568);
        radiance+=strip*(strength*sheen*smoothstep(.8,.96,dot(source,r))+.033*wet*(.377+.623*rp_clamp(.34+r.y)))*contact*(1.-.512*(max(_WI_night,WI_GetNight())));
        if(grain_class==RP_CHINA)radiance+=sqrt(max(base,((float3)(.0))))*float3(.012,.007,.003)*contact*rp_clamp(.45+rp_n.y);
    }
    ALBEDO=base*(.201+.799*contact);
    float3 sidelight=rp_focus(rp_m,kitchen?8:7,rp_p,rp_v,contact);
    
    
    float pass0=kitchen?.683:(((int)_WI_stock)==1||((int)_WI_stock)==2?.317:(((int)_WI_stock)==9||((int)_WI_stock)==7?.349:.471));
    float served=kitchen?1.:lerp(.584,.862,smoothstep(.11,.65,rp_m.metal));
    EMISSION=add*(kitchen?.783:.746)*contact+radiance*served+sidelight*pass0;
    METALLIC=metal;
    SPECULAR=shine;
    ROUGHNESS=clamp(rough,.12,.982);
    AO=.44+.56*contact;
    AO_LIGHT_AFFECT=.472;
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=WI_Mul(to_room,float4(p,1)).xyz;
    
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

#define WI_LIVE_LAMPS
#define WI_DINING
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
    o.f0=wig_wp;
    o.f1=wig_wn;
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
    wig_wp=i.f0;
    wig_wn=i.f1;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
