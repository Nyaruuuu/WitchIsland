// Built from House/M/Materials/room.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/M_room_s49"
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


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(-43.3820000000,0.,-12.9230000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(-12.9230000000,0.,43.3820000000,1.));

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
float lamp(float3 p,float3 WI_GLight,float3 view){
    float3 u=WI_GLight-p;
    float f=max(.01,view.y);
    float2 d=u.xz-view.xz*max(.01,u.y/f);
    return pool(d,float2(.137,.387)+abs(view.xz)*.264);
}

float3 windows(float3 p,float3 ref,float2 drift){
    float f=clamp(-ref.z,0.,1.);
    float3 door=p+ref*((p.z+6.855)/max(.021,f));
    float outside=(1.-smoothstep(.52,1.54,abs(door.x-2.625+drift.x*.42)))*
        smoothstep(-.07,.77,door.y+drift.y*.362)*(1.-smoothstep(2.33,3.16,door.y+drift.x*.394))*f;
    float reach=ref.y-ref.x;
    float3 through=p+ref*(5.886+p.x-p.y)/max(.211,reach);
    float2 d=through.xz-float2(-2.428,-4.986);
    d+=drift*.347;
    float roof=pool(d,float2(1.075,1.839))*smoothstep(.077,.77,reach);
    return lerp(float3(.127,.255,.419),float3(.021,.052,.126),(max(_WI_night,WI_GetNight())))*outside*lerp(.077,1.,_WI_opened)
        +lerp(float3(.094,.145,.276),float3(.021,.046,.091),(max(_WI_night,WI_GetNight())))*roof;
}

void WI_GFragment(){
    
    IRRADIANCE=float4(lerp(float3(0.08102,0.07812,0.10084),float3(0.04679,0.04474,0.07391),(max(_WI_night,WI_GetNight()))),1.);
    float3 base=COLOR.rgb;
    float3 v=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,0.))).xyz;
    float3 n=normalize(wig_wn);
    float3 refl=reflect(-v,n);
    float facing=clamp(dot(NORMAL,VIEW),0.,1.);
    float rim=pow(1.-facing,3.28);
    float h=wig_wp.y;
    float x=wig_wp.x;
    float z=wig_wp.z;
    float2 local=float2(x-z*.866,h+.646*z);
    float2 uvfloor=(float2(x,-z)+float2(3.5,2.))/float2(8.,10.);
    float3 add=((float3)(0.));
    float ao=1.;
    if(UV2.x>.00012 && UV2.y>.00012){
        ao=_WI_recess.Sample(WI_trilinear_clamp_sampler,UV2).r;
    }
    float rough=.731;
    float shine=.226;
    float metal=0.;
    float tone=lerp(1.,.68,(max(_WI_night,WI_GetNight())));
    float2 broad=float2(x+.733*z,.811*h-.661*z);
    float3 noise=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,broad*.683).rgb;
    float speck=smoothstep(.661,.789,noise.r*.72+noise.g*.379);
    if(((int)_WI_stock)==0){
        float3 f=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.672,1.136)).rgb;
        float3 s=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.218,3.092)+f.xy*.0053).rgb;
        float grain0=(f.x-.515)* .918+(s.x-.516)*.579+(f.z-.492)*.211;
        float glaze=smoothstep(.542,.844,f.g*.891+s.b*.266+rim*.081);
        float worn=smoothstep(.636,.769,s.g*.533+f.b*.376+s.r*.27);
        float chips=smoothstep(.581,.686,noise.g*.556+noise.b*.326+s.g*.223);
        base*=clamp(1.+grain0,.482,1.69)*lerp(((float3)(1.)),float3(.462,.464,.434),glaze*.732);
        base*=1.-.079*speck-.187*chips;
        base+=float3(.017,.009,.006)*worn;
        base*=float3(.798,.792,.823);
        rough=.577+(f.y-.526)*.279+glaze*.117;
        shine=.284;
        if(((int)_WI_variant)==2 || ((int)_WI_variant)==4){
            rough-=.127;shine=.369;
            if(n.y>.35){
                add+=windows(wig_wp,refl,noise.xy-.5)*(.141+rim*.197)*(1.378-glaze*.283)*n.y;
            }
        }
        if(((int)_WI_variant)==3)base*=.791;
        if(((int)_WI_variant)<3 && z< -5.22 && x>1.84 && x<3.989){
            float seam=pool(wig_wp.xz-float2(3.235,-6.635),float2(.265,.864))*spot(h-1.683,.941);
            float edge_light=lerp(.177,1.,_WI_opened)*(.175+.617*rim+spot(refl.y-.287,.761)*.328);
            add+=float3(.177,.234,.415)*tone*seam*edge_light*(1.-(max(_WI_night,WI_GetNight()))*.732)*(1.-smoothstep(2.043,2.481,h));
        }
        if(((int)_WI_variant)==2 && n.y>.62){
            float glint=pool(wig_wp.xz-float2(-1.621,-1.415),float2(.397,.61))*spot(h-.771,.031);
            add+=float3(.073,.057,.036)*glint*tone*(1.-(max(_WI_night,WI_GetNight()))*.53);
        }
        if(((int)_WI_variant)==1 && h>2.72){
            float panel=smoothstep(2.71,3.085,h)*(1.-smoothstep(3.53,4.24,h));
            float wall=1.-smoothstep(.24,.426,min(abs(z+6.78),abs(x-4.239)));
            add+=float3(.0059,.0052,.0057)*panel*tone*wall;
        }
        if(((int)_WI_variant)==6)rough=.32;
        float facing_light=pool(wig_wp.xz-float2(-1.669,-5.023),float2(2.61,2.281))
            +_WI_opened*.71*pool(wig_wp.xz-float2(2.63,-6.93),float2(1.974,1.884));
        float pearl=spot(refl.y-.696,.242);
        float3 varnish=lerp(float3(.0085,.0026,.0011),float3(.038,.021,.012),rim);
        add+=varnish*(.173+pearl*.681)*(.738+.343*s.r)*tone;
        add+=float3(.038,.057,.097)*facing_light*pearl*rim*tone*(1.-(max(_WI_night,WI_GetNight()))*.417);
        float along=smoothstep(.0,.175,h);
        base*=.714+.286*along;
        if(h<.093)add*=.626;
    }else if(((int)_WI_stock)==1){
        float2 a=wig_wp.xz*.712;
        float3 peb=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,a).rgb;
        float3 peb2=_WI_breccia.Sample(WI_trilinear_repeat_sampler,a*.592+peb.xy*.0083).rgb;
        float3 fine=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,a*3.82+peb.bg*.035).rgb;
        float blot=smoothstep(.618,.713,.659*peb.b+.36*peb.g+.103*fine.b);
        float gouge=smoothstep(.639,.75,fine.r*.847+peb.g*.327);
        float pits=smoothstep(.548,.677,.377*peb2.r+.344*peb.r+.419*fine.b);
        float stain=clamp(.232*blot+.186*gouge+pits*.114,0.,.617);
        base*=.719+.126*peb.x+.113*(fine.y-.53)+.139*(peb2.g-.469);
        base*=lerp(((float3)(1.)),float3(.38,.376,.38),stain);
        float border=min(min(1.-abs(UV.x-.3)*3.09,1.-abs((1.-UV.y)-.30)*3.09),1.);
        float mineral=smoothstep(.637,.802,peb2.r*.286+fine.g*.517+peb.r*.351);
        float darken=1.-.497*(1.-smoothstep(.796,4.298,-z))*(1.-(max(_WI_night,WI_GetNight()))*.369);
        float slate=pool(wig_wp.xz-float2(.104,-5.314),float2(2.41,3.78))*.145;
        base=lerp(base,base.bgr,.197)*darken*(1.-slate)*(1.-.483*mineral);
        if(((int)_WI_variant)==0 && n.y>.99){
            base*=.818+.182*smoothstep(.0,.047,border);
        }
        if(((int)_WI_variant)==2){base*=.617;}
        ao=_WI_floor_map.Sample(WI_trilinear_clamp_sampler,uvfloor).r;
        rough=.397+.21*stain+peb.y*.086;
        shine=.224;
        if(((int)_WI_variant)==1){rough=.756;shine=.06;}
        if(((int)_WI_variant)==2)base*=.77;
        float lacquer=(.524+.252*rim)*(1.037-.721*stain)*(.694+.613*peb2.g);
        if(n.y>.6 && ((int)_WI_variant)!=1) {
            add+=windows(wig_wp,refl,peb.rb+fine.bg*.191-.601)*lacquer;
            float spread=pool(wig_wp.xz-float2(.107,-4.059),float2(.789,1.86));
            float coldstone=pool(wig_wp.xz-float2(2.484,-5.767),float2(.581,.815));
            float streaks=spot(refl.y-.329,.274)*(.385+.782*peb2.g);
            add+=float3(.16,.203,.323)*(spread*.824+coldstone*_WI_opened*1.287)*lacquer*streaks*(1.-(max(_WI_night,WI_GetNight()))*.785);
            float flame=pool(wig_wp.xz-float2(2.867,-4.496),float2(.567,.201));
            add+=float3(.183,.074,.011)*flame*lacquer*(.957+.043*sin(TIME*7.1));
            if((max(_WI_night,WI_GetNight()))>.0){
                float w=lamp(wig_wp,float3(.14,1.838,-6.597),refl)+lamp(wig_wp,float3(-1.52,1.832,-6.59),refl);
                w+=lamp(wig_wp,float3(-3.065,1.841,-4.072),refl)+lamp(wig_wp,float3(-3.067,1.847,-5.717),refl);
                w+=lamp(wig_wp,float3(-1.5,1.874,1.618),refl)+lamp(wig_wp,float3(.919,1.817,1.63),refl);
                add+=float3(.387,.158,.039)*w*lacquer*(max(_WI_night,WI_GetNight()));
            }
        }
    }else if(((int)_WI_stock)==2){
        float3 f=_WI_nap.Sample(WI_trilinear_repeat_sampler,UV*.726).rgb;
        float2 d=wig_wp.x<0.?float2(1.364,1.839)-abs(wig_wp.xz-float2(-1.79,-4.838)):float2(.942,.5125)-abs(wig_wp.xz-float2(2.626,-6.233));
        float border=min(d.x,d.y);
        float stripe=(1.-smoothstep(.004,.011,abs(border-.081)))+(1.-smoothstep(.004,.014,abs(border-.148)));
        float knot=smoothstep(.516,.632,noise.z*.847+f.x*.216);
        float nick=smoothstep(.619,.72,noise.g*.596+noise.r*.334+f.g*.197);
        base=lerp(base,float3(.448,.307,.211),.791*stripe);
        base*=lerp(.659,.908,smoothstep(.518,1.786,border));
        float threshold=pool(wig_wp.xz-float2(2.339,-6.375),float2(.842,.476));
        add+=float3(.067,.127,.211)*threshold*_WI_opened*tone*(1.-.617*(max(_WI_night,WI_GetNight())))*(.738+f.x*.368);
        base*=clamp(1.+(f.r-.54)*.852+(noise.b-.51)*.381-knot*.084-nick*.367,.356,1.29);
        add+=float3(.047,.011,.004)*rim*tone;
        rough=.933;shine=.12;ao=_WI_floor_map.Sample(WI_trilinear_clamp_sampler,uvfloor).r;
    }else if(((int)_WI_stock)==3 || ((int)_WI_stock)==6){
        float3 twill=_WI_nap.Sample(WI_trilinear_repeat_sampler,UV*1.067).rgb;
        float3 chalk=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,local*.967+UV*.088).rgb;
        float fleck=smoothstep(.617,.77,chalk.r*.638+chalk.b*.271+twill.b*.271);
        float value=.948+(twill.r-.475)*.853+(chalk.y-.462)*.256+(twill.g-.447)*.164;
        base*=max(.533,value-.189*fleck);
        base+=float3(.0021,.0011,.00093);
        if(((int)_WI_stock)==6){
            float duvet=1.-smoothstep(.259,.391,abs(h-.534));
            if(z< -3.774 && x<-.603){
                float cloud=pool(wig_wp.xz-float2(-1.854,-4.859),float2(.753,1.81));
                base*=lerp(((float3)(1.)),float3(.651,.60,.559),duvet*(1.-cloud*.576));
                if(h>.463 && h<.524 && x< -2.421){
                    ao*=1.-.65*max(pool(wig_wp.xz-float2(-2.757,-4.446),float2(.136,.397)),pool(wig_wp.xz-float2(-2.757,-6.092),float2(.136,.376)));
                }
            }
            add+=base*float3(.04,.034,.032)*rim*tone;
            rough=.879;shine=.172;
        }else{
            add+=float3(.012,.019,.038)*rim*tone;
            rough=.846;shine=.224;
        }
    }else if(((int)_WI_stock)==4){
        float3 n0=_WI_oxide.Sample(WI_trilinear_repeat_sampler,local*.619).rgb;
        float brush=smoothstep(.581,.72,n0.g*.313+noise.g*.573+noise.b*.181);
        float print0=_WI_damask.Sample(WI_trilinear_repeat_aniso4_sampler,UV).r;
        float3 motif=float3(.041,.062,.094)*print0;
        base=(base*.893+motif*.612)*(.728+.46*noise.r+.074*n0.x);
        base*=1.-.261*brush-.289*speck;
        float pool0=pool(wig_wp.xz-float2(-1.73,-5.964),float2(2.58,1.62))*spot(h-2.06,1.25);
        add+=float3(.013,.024,.043)*pool0*(.517+.352*print0+.294*noise.r)*(1.-(max(_WI_night,WI_GetNight()))*.917);
        float end=min(abs(h-.967),abs(h-2.53));
        base*=lerp(.565,1.,smoothstep(.0,.164,end));
        rough=.923;shine=.097;
    }else if(((int)_WI_stock)==5){
        float3 g=_WI_grain.Sample(WI_trilinear_repeat_sampler,local*1.08).rgb;
        float3 pat=_WI_oxide.Sample(WI_trilinear_repeat_sampler,broad*.849).rgb;
        float metal_age=smoothstep(.621,.799,g.g*.517+pat.y*.352+noise.b*.267);
        float brushed=.91+.278*(g.r-.318)+.169*(pat.r-.528);
        base*=brushed*(1.-.459*metal_age-.176*speck);
        rough=.349+.249*metal_age+.074*g.y;
        shine=.442;
        metal=.48;
        float seam=spot(refl.x+.47,.214)*(.44+.69*spot(refl.z-.26,.649));
        float cut=spot(refl.x+.79,.024);
        float flash=spot(refl.y-.392,.077);
        float3 reflection=lerp(float3(.027,.039,.064),float3(.072,.039,.019),(max(_WI_night,WI_GetNight())));
        float amount=.087+seam*.787+cut*.657+flash*.398+rim*.616;
        base*=.915;
        if(((int)_WI_variant)==2){
            reflection=lerp(float3(.072,.041,.021),float3(.099,.048,.019),(max(_WI_night,WI_GetNight())));
            metal=.524;
            rough-=.075;
        }
        if(((int)_WI_variant)==1 || ((int)_WI_variant)==3){
            rough+=.122;
            amount*=.573;
        }
        add+=reflection*amount*(1.-metal_age*.661);
        if(((int)_WI_variant)==0 && z< -3.92 && z> -5.27 && h>.767){
            float window=spot(refl.x+.422,.291);
            add+=float3(.057,.054,.053)*tone*(.175+.755*window);
        }
        float near_fire=pool(wig_wp.xz-float2(3.49,-4.614),float2(.136,.526))*spot(h-.482,.159);
        add+=float3(.253,.086,.006)*near_fire*(.272+flash+.592*rim);
    }else if(((int)_WI_stock)==7 || ((int)_WI_stock)==8){
        float3 stain=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,local*2.227).rgb;
        rough=((int)_WI_stock)==7?.276:.203;
        shine=.454;
        float WI_GLight=spot(refl.x+.624,.096)*spot(refl.y-.414,.375);
        float rim0=spot(refl.z+.89,.086)*spot(refl.y-.329,.33);
        float streak=smoothstep(.608,.684,refl.y)*.091;
        float mask=1.077-(noise.r-.215)*.181-stain.g*.073;
        rough+=.107*noise.r;
        base*=mask*(.93+.16*stain.g);
        if(((int)_WI_stock)==7 && ((int)_WI_variant)>0){
            rough=.688;
            shine=.229;
            WI_GLight*=.281;rim0*=.313;
            if(((int)_WI_variant)==1)add+=base*(max(_WI_night,WI_GetNight()))*.249;
        }
        if(((int)_WI_stock)==8) {
            metal=.126;
            base*=1.262+rim*.542;
            add+=base*.023+float3(.031,.018,.009)*spot(refl.x+.97,.069);
        }
        add+=float3(.28,.342,.397)*(WI_GLight*.269+rim0*.16+streak*.153+rim*.072)*tone*mask;
    }else if(((int)_WI_stock)==9){
        rough=.839;shine=.227;
        base*=.84+.344*noise.g;
        add+=base*.084;
    }else if(((int)_WI_stock)==10){
        float3 t=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,broad*.822).rgb;
        float3 f=_WI_breccia.Sample(WI_trilinear_repeat_sampler,local*2.776).rgb;
        float pits=smoothstep(.556,.746,t.g*.611+f.r*.197+t.b*.277);
        base*=.917+.267*(t.r-.38)+.256*(f.g-.489)-.257*pits-.116*speck;
        rough=.637;
        shine=.249;
        float cove=smoothstep(.0,.237,abs(h));
        if(((int)_WI_variant)==0){
            base*=lerp(.884,1.,cove);
            add+=float3(.107,.166,.241)*lerp(1.,.091,(max(_WI_night,WI_GetNight())))*(.867+.337*n.y)*(.966-.252*pits);
        }else{
            add+=float3(.135,.226,.391)*lerp(1.,.184,(max(_WI_night,WI_GetNight())));
        }
    }else{
        float3 ink=_WI_paper.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
        base*=ink*(.817+.347*noise.x);
        rough=.929;shine=.102;
    }
    
    if(x< -2.426 && x> -3.074 && z< -1.941 && z> -3.127 && h>.374 && h<1.138){
        float deep=smoothstep(2.442,2.864,-x);
        float shelf=min(abs(h-.788),abs(h-.439));
        ao*=lerp(.892,.416,deep)*(.491+.509*smoothstep(.0,.051,shelf));
    }
    if(((int)_WI_stock)==8 || ((int)_WI_stock)==7 || ((int)_WI_stock)==6 || ((int)_WI_stock)==9 || ((int)_WI_stock)==11 || ((int)_WI_stock)==5){
        float foot=5.;
        if(x>3.544 && z<.79 && z> -4.151){
            foot=min(abs(h-.924),abs(h-1.428));
        }
        if(z>1.019 && x>1.427)foot=min(min(abs(h-.863),abs(h-1.405)),abs(h-1.942));
        if(x>-.01 && x<1.17 && z< -6.089)foot=abs(h-.975);
        if(x< -1.21 && x> -2.929 && z<-.912 && z> -1.724)foot=min(foot,abs(h-.77));
        ao*=.464+.536*smoothstep(.0,.041,foot);
    }
    if((((int)_WI_stock)==1 || ((int)_WI_stock)==2) && x>1.57 && z< -4.965){
        float swing=_WI_opened*1.867502;
        float2 arm=float2(-cos(swing),sin(swing));
        float2 offset=wig_wp.xz-float2(3.2885,-6.699);
        float gap=length(offset-arm*clamp(dot(offset,arm),0.,1.322));
        ao*=1.-.597*spot(max(0.,gap-.041),.067);
    }
    if(((int)_WI_stock)==1 || ((int)_WI_stock)==2 || ((int)_WI_stock)==10){
        float shadow=pool(wig_wp.xz-WI_FootValue.xz,float2(.223,.159));
        float d=max(0.,WI_FootValue.y-h);
        ao*=1.-.677*shadow*spot(d,.236);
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
    if(((int)_WI_stock)==0&&((int)_WI_variant)==6)grain_class=RP_VARNISH;
    if(((int)_WI_stock)==1)grain_class=((int)_WI_variant)==1?RP_STONE:RP_MARBLE;
    if(((int)_WI_stock)==5&&((int)_WI_variant)==3)grain_class=RP_PAINT;
    if(((int)_WI_stock)==6)grain_class=RP_CLOTH;
    if(((int)_WI_stock)==7)grain_class=((int)_WI_variant)==0?RP_CHINA:(((int)_WI_variant)==2?RP_STONE:RP_PAINT);
    if(((int)_WI_stock)==8)grain_class=((int)_WI_variant)==0?RP_GLASS:RP_WATER;
    if(((int)_WI_stock)==9)grain_class=RP_LEAF;
    if(((int)_WI_stock)==10)grain_class=((int)_WI_variant)==1?RP_LIME:RP_STONE;
    if(((int)_WI_stock)==11)grain_class=RP_PAPER;
    RPSurface rp_m=rp_substrate(base,rp_p,rp_n,grain_class,((int)_WI_stock)==0);
    if(((int)_WI_stock)==0)rp_m=rp_boards(rp_m,base,rp_p,rp_n,UV);
    base=rp_m.colour;
    NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
    rough=lerp(rough,rp_m.rough,((int)_WI_stock)==5?.294:.576);
    metal=lerp(metal,rp_m.metal,((int)_WI_stock)==5?.265:.513);
    shine=lerp(shine,.31+.241*rp_m.coat+.146*rp_m.metal,.286);
    ao*=rp_m.cavity;
    ao=clamp(ao,.097,1.);
    float contact=pow(ao,.964);
    ALBEDO=base*(.263+.737*contact);
    float skylight_return=exp2(-.198*rp_square(x+1.824)-.189*rp_square(z+4.853));
    float glow_return=exp2(-.562*rp_square(x-3.19)-.62*rp_square(z+3.569)-.581*rp_square(h-.946));
    float3 canopy=float3(.148,.204,.323)*skylight_return*(1.-(max(_WI_night,WI_GetNight()))*.872)*(.237+.763*rp_clamp(.43-n.y));
    canopy+=float3(.249,.113,.039)*glow_return*(.533+.467*(max(_WI_night,WI_GetNight())));
    float3 bounced=rp_ibl(rp_m,9,rp_p,rp_v,contact,.663,.958);
    float3 window_key=rp_keys(rp_m,9,rp_p,rp_v,contact,smoothstep(.0,.87,_WI_opened));
    float tile_pool=((int)_WI_stock)==1?rp_clamp(n.y):0.;
    EMISSION=(add*lerp(.734,.84,(max(_WI_night,WI_GetNight())))+base*canopy*.406)*contact+bounced+window_key*(.617-.183*tile_pool);
    METALLIC=metal;
    SPECULAR=shine;
    ROUGHNESS=clamp(rough,.118,.988);
    AO=.382+.618*ao;
    AO_LIGHT_AFFECT=.409;
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=WI_Mul(to_room,float4(p,1)).xyz;
    
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

#define WI_LIVE_LAMPS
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
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
