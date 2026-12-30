// Built from House/Arcade/depot.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Arcade_depot_s66"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0.0
        _WI_tone ("tone", Float) = 0
        _WI_night ("night", Float) = 0.0
        _WI_aperture ("aperture", Float) = 0.0
        _WI_feet ("feet", Vector) = (0.0,60.0,0.0,0)
        [NoScaleOffset] _WI_oak ("oak", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_marble ("marble", 2D) = "white" {}
        [NoScaleOffset] _WI_smudge ("smudge", 2D) = "white" {}
        [NoScaleOffset] _WI_brass ("brass", 2D) = "white" {}
        [NoScaleOffset] _WI_skywash ("skywash", 2D) = "white" {}
        [NoScaleOffset] _WI_branches ("branches", 2D) = "white" {}
        _WI_limits ("limits", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_0 ("fixtures 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_1 ("fixtures 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_2 ("fixtures 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_3 ("fixtures 3", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_4 ("fixtures 4", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_5 ("fixtures 5", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_6 ("fixtures 6", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_7 ("fixtures 7", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_8 ("fixtures 8", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_9 ("fixtures 9", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_10 ("fixtures 10", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_11 ("fixtures 11", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_12 ("fixtures 12", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_13 ("fixtures 13", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_14 ("fixtures 14", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_15 ("fixtures 15", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_16 ("fixtures 16", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_17 ("fixtures 17", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_18 ("fixtures 18", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_19 ("fixtures 19", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_20 ("fixtures 20", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_21 ("fixtures 21", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_22 ("fixtures 22", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_23 ("fixtures 23", Vector) = (0,0,0,0)
        _WI_source_count ("source_count", Float) = 0.0
        [NoScaleOffset] _WI_baked ("baked", 2D) = "white" {}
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
float _WI_stock;
float _WI_tone;
float _WI_night;
float _WI_aperture;
float3 _WI_feet;
Texture2D _WI_oak;
Texture2D _WI_nap;
Texture2D _WI_marble;
Texture2D _WI_smudge;
Texture2D _WI_brass;
Texture2D _WI_skywash;
Texture2D _WI_branches;
float4 _WI_limits;
float4 _WI_fixtures_0,_WI_fixtures_1,_WI_fixtures_2,_WI_fixtures_3,_WI_fixtures_4,_WI_fixtures_5,_WI_fixtures_6,_WI_fixtures_7,_WI_fixtures_8,_WI_fixtures_9,_WI_fixtures_10,_WI_fixtures_11,_WI_fixtures_12,_WI_fixtures_13,_WI_fixtures_14,_WI_fixtures_15,_WI_fixtures_16,_WI_fixtures_17,_WI_fixtures_18,_WI_fixtures_19,_WI_fixtures_20,_WI_fixtures_21,_WI_fixtures_22,_WI_fixtures_23;
static const float4 wiArray_fixtures[24]={(float4)_WI_fixtures_0,(float4)_WI_fixtures_1,(float4)_WI_fixtures_2,(float4)_WI_fixtures_3,(float4)_WI_fixtures_4,(float4)_WI_fixtures_5,(float4)_WI_fixtures_6,(float4)_WI_fixtures_7,(float4)_WI_fixtures_8,(float4)_WI_fixtures_9,(float4)_WI_fixtures_10,(float4)_WI_fixtures_11,(float4)_WI_fixtures_12,(float4)_WI_fixtures_13,(float4)_WI_fixtures_14,(float4)_WI_fixtures_15,(float4)_WI_fixtures_16,(float4)_WI_fixtures_17,(float4)_WI_fixtures_18,(float4)_WI_fixtures_19,(float4)_WI_fixtures_20,(float4)_WI_fixtures_21,(float4)_WI_fixtures_22,(float4)_WI_fixtures_23};
float _WI_source_count;
Texture2D _WI_baked;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;


void WI_GVertex(){
    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_wn=WI_Mul(MODEL_NORMAL_MATRIX,NORMAL);
}
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float dot2(float2 p){return dot(p,p);}
float stripe(float x,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(x));}
float seal(float2 q, float id, float w){
    
    float2 a=float2(abs(q.x),q.y);
    float m=0.;
    if(id<.5){
        float2 g=float2(a.x-.118,frac((a.y-.885*a.x)*6.4)*.15625-.078);
        m=stripe(length(g*float2(1.,2.331)),.125,w)*stripe(a.y,.563,w);
        m=max(m,stripe(a.x,.014,w)*stripe(a.y+.07,.665,w));
    }else if(id<1.5){
        m=stripe(length(float2((a.x-.112)*1.086,a.y+.193)),.296,w);
        float d=length(float2((a.x-.105)*1.406,a.y-.197-.59*a.x));
        m=max(m,stripe(d,.128,w));
        m*=1.-stripe(length(q-float2(-.179,-.124)),.066,w)*.847;
    }else if(id<2.5){
        float leaf=length(q*float2(2.,1.)+float2(-q.y*.531,q.x*.43));
        m=stripe(leaf,.553,w)*(1.-.83*stripe(q.x-q.y*.301,.029,w));
        m=max(m,stripe(length(q*float2(1.34,.721))-.525,.025,w));
    }else if(id<3.5){
        m=max(stripe(a.x,.077,w)*stripe(a.y,.474,w),stripe(a.y,.171,w)*stripe(a.x,.296,w));
        m=max(m,stripe(max(a.x,abs(a.y)*.561)-.386,.019,w));
    }else if(id<4.5){
        m=stripe(abs(a.y*.53)+a.x-.344,.023,w);
        m=max(m,stripe(a.x+abs(a.y*.46),.188,w));
    }else{
        float d=length(q*float2(1.57,1.));
        float l=atan2(q.y,q.x*1.57);
        m=stripe(d-.45-.106*sin(l*7.),.053,w);
        m=max(m,stripe(d,.166,w));
    }
    return m;
}
float3 litho(float3 paper,float2 uv){
    float id=floor((uv.x+.115)*.5);
    float2 q=float2((uv.x-id*2.)*2.-1.,1.-uv.y*2.);
    float2 a=abs(q);
    float aa=clamp(.396*length(fwidth(q)),.007,.21);
    float3 ink=float3(.094,.043,.026);
    float3 gilt=float3(.708,.513,.255);
    float3 col=lerp(paper,float3(.589,.472,.331),.176);
    float rim=max(a.x*.966,a.y);
    col*=1.-stripe(rim-.906,.028,aa)*.548;
    float stripes=(stripe(a.y-.719,.018,aa)+stripe(a.y-.812,.018,aa))*stripe(a.x,.714,aa);
    col=lerp(col,ink,sat(stripes)*.656);
    float side=stripe(a.x-.771,.059,aa)*stripe(a.y,.378,aa);
    col=lerp(col,gilt,side);
    float glyph=seal(q,id,aa);
    col=lerp(col,dot(col,float3(.24,.59,.17))>.215?ink:gilt,.847*glyph);
    float type=stripe(WI_Mod(q.y+.01,.147)-.073,.022,aa)*stripe(a.x-.568,.112,aa)*stripe(a.y,.351,aa);
    return lerp(col,ink,type*.697);
}

int rp_gallery_profile(int rpv_stock_id,int rpv_tone_id){
    int rpv_m=RP_PAINT;
    if(rpv_stock_id==0){
        rpv_m=RP_WOOD;
        if(rpv_tone_id==1||rpv_tone_id==9)rpv_m=RP_STAVE;
        if(rpv_tone_id==6||rpv_tone_id==4)rpv_m=RP_VARNISH;
    }else if(rpv_stock_id==1){
        rpv_m=RP_CLOTH;
        if(rpv_tone_id==1||rpv_tone_id==5)rpv_m=RP_PAPER;
        if(rpv_tone_id==2)rpv_m=RP_VELVET;
        if(rpv_tone_id==3||rpv_tone_id==6)rpv_m=RP_HIDE;
    }else if(rpv_stock_id==2){
        rpv_m=rpv_tone_id==2?RP_CLOTH:RP_VELVET;
    }else if(rpv_stock_id==3){
        rpv_m=rpv_tone_id==0?RP_BRASS:(rpv_tone_id==1?RP_IRON:(rpv_tone_id==4?RP_BRONZE:RP_STEEL));
    }else if(rpv_stock_id==4){
        rpv_m=RP_STONE;
        if(rpv_tone_id==0||rpv_tone_id==4||rpv_tone_id==5)rpv_m=RP_MARBLE;
        if(rpv_tone_id==6)rpv_m=RP_TILE;
        if(rpv_tone_id==3||rpv_tone_id==2)rpv_m=RP_CHINA;
        if(rpv_tone_id==10)rpv_m=RP_LIME;
        if(rpv_tone_id==9)rpv_m=RP_LEAF;
    }else if(rpv_stock_id==5){
        rpv_m=RP_PAPER;
    }else if(rpv_stock_id==7){
        rpv_m=rpv_tone_id==5?RP_BARK:(rpv_tone_id==2?RP_SOIL:RP_LEAF);
    }else if(rpv_stock_id==8){
        rpv_m=rpv_tone_id==2?RP_CLOTH:(rpv_tone_id==1?RP_WATER:RP_GLASS);
    }else if(rpv_stock_id==9){
        rpv_m=rpv_tone_id==3?RP_GILT:(rpv_tone_id==1||rpv_tone_id==4?RP_CLOTH:RP_PAPER);
    }
    return rpv_m;
}
int rp_wing(int rpv_wing_id,float3 rpv_p){
    if(rpv_wing_id==0)return 12;
    if(rpv_wing_id==1)return 18;
    if(rpv_wing_id==2)return 16;
    if(rpv_wing_id==3)return 15;
    if(rpv_wing_id==5)return 17;
    return rpv_p.x< -46.&&rpv_p.z<14.?14:(rpv_p.z>9.?13:18);
}
int rp_upstairs(float3 rpv_p){
    if(rpv_p.x>4.)return 21;
    if(rpv_p.z>11.)return 36;
    if(rpv_p.x< -46.&&rpv_p.z> -11.)return 35;
    if(rpv_p.z< -5.)return 20;
    return 19;
}
float3 rp_corridor_light(RPSurface rpv_r,int rpv_zone,float3 rpv_p,float3 rpv_eye,float3 rpv_key,float rpv_vis){
    
    
    float rpv_floor_mask=smoothstep(.562,.938,rpv_r.normal.y);
    float rpv_illuminance=rp_luma(rpv_key);
    float rpv_indirect=1.-.58*smoothstep(.324,1.64,rpv_illuminance);
    float rpv_shine=.827+.389*rpv_floor_mask+.142*rpv_r.metal;
    if(rpv_zone==16)rpv_shine*=.717;
    float3 rpv_rebound=rp_ibl(rpv_r,rpv_zone,rpv_p,rpv_eye,rpv_vis,rpv_indirect*(rpv_zone==17?1.433:.839),rpv_shine);
    float rpv_azimuth=rp_clamp(.37+.63*dot(rpv_r.normal,normalize(float3(-.38,.817,.416))));
    float rpv_scatter=rp_clamp(.22+rpv_illuminance*.523)*(1.-.721*WI_GetNight())*rpv_azimuth;
    float3 rpv_loft=float3(.114,.186,.316)*rpv_scatter;
    float3 rpv_low=float3(.136,.084,.069)*(1.-rpv_azimuth)*rp_clamp(.71*rpv_illuminance);
    
    
    bool rpv_bay=rpv_zone==12||rpv_zone==13||rpv_zone==14;
    bool rpv_stair=rpv_zone==19;
    float rpv_overhead=smoothstep(.24,.94,-rpv_r.normal.y);
    float rpv_sill=smoothstep(.067,.846,rpv_illuminance);
    float rpv_near=rpv_zone==16?.798:(rpv_zone==17?.444:(rpv_bay?.284:.312));
    float rpv_gain=rpv_near*(.37+.63*rpv_sill)*(1.-.57*rpv_overhead);
    rpv_rebound+=rpv_r.colour*(rpv_loft+rpv_low)*rpv_vis*(1.-rpv_r.metal)*rpv_gain;
    float3 rpv_direct=rp_focus(rpv_r,rpv_zone,rpv_p,rpv_eye,rpv_vis);
    float rpv_window=1.-.51*smoothstep(.957,3.18,rpv_illuminance);
    float rpv_lobe=lerp(.602,1.,rpv_sill);
    if(rpv_zone==16)rpv_lobe=.938;
    if(rpv_zone==17)rpv_lobe=lerp(.689,.374,rpv_floor_mask);
    if(rpv_bay||rpv_stair){
        float rpv_fibre=rp_clamp(rpv_r.nap*1.73);
        rpv_lobe*=lerp(.839,.561,rpv_floor_mask*max(.47,rpv_fibre));
        rpv_rebound*=lerp(.529,.829,rpv_sill)*(1.-rpv_overhead*.61);
    }
    return rpv_rebound*.832+rpv_direct*(rpv_window*rpv_lobe);
}

void WI_GFragment(){
    float3 p=wig_wp;
    float3 n=normalize(wig_wn);
    float3 v=normalize(CAMERA_POSITION_WORLD-p);
    if(dot(n,v)<0.)n=-n;
    float3 refl=reflect(-v,n);
    float3 base=COLOR.rgb;
    float3 q=float3(-41.05-p.x,p.z+27.35,p.y);
    float2 frame=(p.xz-_WI_limits.xy)/_WI_limits.zw;
    float3 masks=_WI_baked.Sample(WI_trilinear_clamp_sampler,frame).rgb;
    float day=1.-(max(_WI_night,WI_GetNight()));
    float depth=length(CAMERA_POSITION_WORLD-p);
    float fres=pow(1.-sat(dot(n,v)),3.);
    float3 marks=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.631).rgb;
    float3 lacquer=float3(.871,.764,.621);
    float polish=.008;
    float gloss=29.;
    float edge=.0;
    float band=smoothstep(.15,.237,abs(refl.y))*(1.-smoothstep(.31,.612,abs(refl.y)));
    float glint=pow(sat(dot(refl,normalize(float3(.334,.91,-.427)))),16.);
    if(((int)_WI_stock)==0){
        float3 cut=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.754,1.436)).rgb;
        float3 grain=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.771,2.853)+cut.rr*.003).rgb;
        float axes=cut.x*.753+grain.x*.257+marks.g*.136-.564;
        base*=clamp(.972+axes*1.172+(.511-cut.g)*.343,.435,1.412);
        base+=float3(.003,.0016,.001)*smoothstep(.667,.857,cut.z);
        polish=(((int)_WI_tone)==2||((int)_WI_tone)==3||((int)_WI_tone)==5)? .004:.028*(.372+grain.g);
        edge=.068*fres+.022*glint;
    }else if(((int)_WI_stock)==1){
        float3 cloth=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.719).rgb;
        float twill=cloth.g*.45+cloth.r*.43+.241*marks.g;
        if(((int)_WI_tone)==1||((int)_WI_tone)==5){
            base*=.74+.422*twill+.146*marks.b;
        }else{
            base*=.576+.725*twill+.139*marks.r;
            base+=float3(.0074,.0057,.0043)*smoothstep(.574,.872,cloth.r);
            edge=.15*fres;
        }
        polish=.013;gloss=14.;
    }else if(((int)_WI_stock)==3){
        float3 metal=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*1.491).rgb;
        base*=.691+metal.r*.418+.198*marks.g;
        polish=((int)_WI_tone)==1?.084:(((int)_WI_tone)==2?.368:.258);
        gloss=49.;
        lacquer=(((int)_WI_tone)==0||((int)_WI_tone)==4)?float3(1.178,.816,.457):float3(.739,.813,.942);
        base*=.584+.646*band;
        edge=(.29*band+.631*glint+.861*fres)*(.365+metal.b);
        if(((int)_WI_tone)==3){
            float rib=smoothstep(.303,.596,refl.y+.039*metal.g);
            edge+=.35*rib+.114*metal.r;
            base*=float3(.844,.909,1.007)*(.862+.342*metal.g);
        }
    }else if(((int)_WI_stock)==4){
        float3 pore=_WI_marble.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.842).rgb;
        float dent=pore.g-.49;
        base*=.68+.537*pore.g+.193*marks.g;
        if(((int)_WI_tone)==4||((int)_WI_tone)==7){
            float3 dust=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*float2(1.173,1.281)).rgb;
            base*=clamp(.818+.221*dust.g+.14*marks.b+dent*.178,.651,1.239);
            base=lerp(base,base*float3(1.152,1.178,1.192),smoothstep(.641,.886,dust.b));
            n=normalize(n+float3(dust.r-.5,0.,pore.g-.5)*.156);
            polish=.036;gloss=16.;
        }else{
            edge=.19*fres+.391*glint;
            polish=.146;gloss=46.;
        }
    }else if(((int)_WI_stock)==8){
        base*=.729+.454*marks.b;
        edge=.326*band+.638*glint+.44*fres;
        lacquer=float3(.753,.911,1.10);
        polish=.284;gloss=74.;
    }else if(((int)_WI_stock)==9){
        if(((int)_WI_tone)==0){base=litho(base,UV)*(.807+.311*marks.r);polish=.016;}
        if(((int)_WI_tone)==1){base*=.651+.612*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.77).r+.111*marks.b;edge=fres*.057;}
        if(((int)_WI_tone)==2){base*=.808+.298*marks.g+.12*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.536).r;polish=.025;gloss=21.;}
        if(((int)_WI_tone)==5){
            float2 stu=float2(UV.x,1.-UV.y)*2.-1.;
            float2 mid=(stu-float2(.03,0.))*float2(2.2727,2.586);
            float tag=1.-smoothstep(.917,1.003,max(abs(mid.x),abs(mid.y)));
            float3 craft=float3(.316,.241,.106)*(.829+.362*marks.r);
            float mark=.74*seal(mid,2.,.044);
            base=lerp(base,craft*(1.-mark),tag);
            base*=.841+.351*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.733).g;
            edge=.074*fres;
        }
        if(((int)_WI_tone)==3){
            float2 badge=(UV-float2(.5,.5))*float2(5.04,3.74);
            float mask=1.-smoothstep(.892,1.,length(badge));
            float brand=stripe(badge.x-.28*badge.y,.105,.081)*stripe(badge.y,.65,.014);
            base=lerp(base,float3(.218,.036,.018)+float3(.147,.091,.035)*brand,mask);
            float3 foil=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*1.335).rgb;
            base*=.578+.554*foil.r;
            polish=.721;gloss=103.;
            lacquer=float3(.812,.829,.945);
            edge=(.241*band+2.436*pow(sat(refl.y+.065),7.)+.793*fres)*(1.-.721*mask);
            edge+=.847*smoothstep(.87,1.,abs(refl.z+.023))*(.62+.567*foil.b);
        }
    }
    RPSurface finish=WI_LeafSubstrate(base,p,n,rp_gallery_profile(((int)_WI_stock),((int)_WI_tone)),((int)_WI_stock)==0);
    if(((int)_WI_stock)==0)finish=rp_boards(finish,base,wig_wp,n,UV);
    if(((int)_WI_stock)!=6&&!(((int)_WI_stock)==9&&((int)_WI_tone)==4)){
        base=finish.colour;
        n=finish.normal;
        refl=reflect(-v,n);
        gloss*=1.22-.447*finish.rough;
    }
    
    float floor_mix=1.-smoothstep(.018,.419,p.y);
    float oc=lerp(1.,.149+.851*masks.r,floor_mix);
    float visibility=COLOR.a;
    float key_occ=lerp(.191+.809*visibility,masks.b,floor_mix);
    
    float3 WI_GLight=float3(.118,.125,.151)*(.839+.161*day)*(.80+.20*n.y)*(.793+.207*visibility);
    float3 reflected=((float3)(0.));
    float darkside=smoothstep(2.719,3.829,p.y);
    float scatter=0.;
    for(int j=0;j<((int)_WI_source_count);j++){
        float4 src=wiArray_fixtures[j];
        float3 delta=src.xyz-p;
        float r2=dot(delta,delta);
        float focus=src.w;
        bool oil=focus<.5;
        
        
        if(j==2)focus*=.662+.326*smoothstep(.76,2.217,p.y)*(1.-smoothstep(-.65,.48,q.y));
        float reach=1.-smoothstep(oil?2.485:13.5,oil?7.53:32.17,r2);
        float3 D=delta*rsqrt(r2+.0001);
        float hood=oil?1.:.126+.874*smoothstep(-.097,.752,D.y);
        float area=hood*focus*reach/(.841+(oil?.917:.221)*r2);
        float ndl=sat(dot(n,D));
        float lit=.153+.632*ndl+.206*smoothstep(.091,.56,ndl);
        float spec=pow(sat(dot(n,normalize(v+D))),gloss);
        float3 gold=oil?float3(1.316,.743,.331):float3(1.06,.891,.738);
        float near_lamp=oil?(.11+.89*visibility):key_occ;
        float direct=oil?1.508:1.146;
        WI_GLight+=gold*lit*area*near_lamp*direct;
        reflected+=gold*spec*area*near_lamp*4.96;
        scatter+=max(area,0.);
    }
    
    float3 high=float3(-40.417,2.983,-23.556)-p;
    float corridor=exp(-.119*sq(q.x-.43)-.271*sq(q.y-3.27));
    WI_GLight+=float3(.186,.154,.133)*corridor*(.23+.87*sat(dot(n,normalize(high))))*key_occ;
    float3 spill=float3(-41.05,1.929,-28.416)-p;
    float threshold=(.091+day*.947)*_WI_aperture;
    float opening=threshold*(.084+.917*sat(dot(n,normalize(spill))))/(1.+dot(spill,spill)*.371);
    WI_GLight+=float3(.678,.874,1.139)*opening*1.751*lerp(1.,masks.g,floor_mix);
    
    WI_GLight+=float3(.029,.033,.041)*day*(.368+.632*sat(dot(n,float3(.57,.53,-.63))));
    WI_GLight*=lerp(1.,.713,darkside);
    WI_GLight*=.933+.067*smoothstep(.03,.54,p.y);
    float contact=(1.-smoothstep(.076,.278,length((p.xz-WI_FootValue.xz)*float2(1.,.813))))*.31
        +.58*exp(-dot2((p.xz-WI_FootValue.xz)*float2(1.,.937))*5.01);
    oc*=1.-sat(contact)*.78*floor_mix*(1.-smoothstep(.19,1.,abs(WI_FootValue.y-p.y)));
    
    float horizon=1.-smoothstep(1.89,3.526,abs(q.y-3.615));
    WI_GLight+=float3(.183,.154,.133)*corridor*sat(dot(n,normalize(float3(.89,.45,-.067))))*key_occ;
    float under=lerp(.684,1.,smoothstep(.02,.643,q.z));
    float upright=1.-abs(n.y);
    float elm=exp(-.081*sq(q.x-.89)-.121*sq(q.y-4.61));
    WI_GLight+=upright*float3(.154,.122,.096)*(.263+.752*visibility)*(.514+.682*elm);
    WI_GLight+=upright*float3(.188,.173,.147)*elm*max(n.x,0.);
    if(((int)_WI_stock)==0){
        
        WI_GLight+=float3(.118,.126,.142)*upright*(.791+.17*marks.r);
        if(((int)_WI_tone)==2||((int)_WI_tone)==3)WI_GLight*=.83;
        if(q.z>3.2)WI_GLight+=float3(.139,.132,.131)*smoothstep(3.2,3.85,q.z);
    }
    if(((int)_WI_stock)==1||((int)_WI_stock)==9)WI_GLight*=.746;
    if(((int)_WI_stock)==8)WI_GLight+=float3(.116,.133,.161)*upright;
    if(((int)_WI_stock)==4 && ((int)_WI_tone)==4){
        WI_GLight*=.812+.31*exp(-.36*sq(q.x-.62)-.483*sq(q.y-3.512));
        WI_GLight*=1.-.362*exp(-.134*sq(q.x+.29)-.785*sq(q.y-.628));
    }
    WI_GLight*=under*(.844+.183*horizon);
    float3 pigment=lerp(base,((float3)(dot(base,float3(.279,.583,.138)))),.257);
    float3 result=WI_GLight*pigment*oc;
    
    float lane=exp(-.24*sq(q.x+.23)-.504*sq(q.y-4.785));
    float near_drop=exp(-.215*sq(q.y-.186));
    float front_wall=smoothstep(-.83,.24,q.y);
    float roomshade=1.-.309*near_drop*front_wall;
    roomshade*=1.-.153*exp(-.212*sq(q.y-3.179))*smoothstep(1.383,2.984,abs(q.x));
    roomshade+=lane*(.317+.613*key_occ*max(n.x,.44));
    if(((int)_WI_stock)==9 && ((int)_WI_tone)==0)roomshade*=.632;
    if(((int)_WI_stock)==4 && ((int)_WI_tone)==4){
        roomshade*=1.-.231*near_drop;
        result*=.831+.214*_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*float2(.417,.472)).r;
    }
    
    
    float receiving=1.-smoothstep(4.881,7.562,q.y);
    float pool=exp(-.505*sq(q.x-.158+.19*(q.y-4.039))-.399*sq(q.y-4.263));
    float crosslight=pool*lerp(.22,1.,key_occ);
    float sidefill=1.-smoothstep(.08,2.044,abs(q.x-.052));
    float inner=1.-smoothstep(.628,2.857,abs(q.x-.5));
    float bays=1.-smoothstep(1.611,4.705,q.y);
    float sill=1.-smoothstep(-.88,.288,q.y);
    float core=.632+.084*visibility+.07*n.y;
    float shape=core+lerp(.021,.121,sidefill)-.166*bays+.205*sill;
    shape+=crosslight*(.548+.138*max(0.,n.x-.391));
    shape+=.184*inner*elm*upright;
    if(((int)_WI_stock)==4 && ((int)_WI_tone)==4)shape+=.142*pool*key_occ;
    if(((int)_WI_stock)==0 && (((int)_WI_tone)==7 || ((int)_WI_tone)==1))shape+=.154*darkside;
    shape-=.206*(1.-inner)*smoothstep(2.413,4.13,q.y)*(1.-smoothstep(4.13,5.496,q.y));
    
    float lip=smoothstep(.174,1.325,-q.x)*smoothstep(1.62,3.484,q.y)*(1.-smoothstep(4.739,5.59,q.y));
    shape*=1.-.512*lip;
    if(((int)_WI_stock)==0)shape+=.075*max(0.,n.y)*smoothstep(1.821,2.788,q.x);
    
    roomshade*=lerp(1.,max(.314,shape),receiving*(1.-.842*sat(opening)));
    roomshade*=lerp(1.,.816+.184*visibility,receiving);
    result*=lerp(((float3)(1.)),float3(.901,.982,1.103),bays*receiving);
    result*=lerp(((float3)(1.)),float3(1.084,1.039,.954),pool);
    
    
    float shaded=exp2(-.361*sq(q.x+.948)-.485*sq(q.y-3.981));
    float on_rack=smoothstep(1.927,3.162,q.x)*(1.-smoothstep(2.735,4.637,q.y));
    float lamp=exp2(-.378*sq(q.x-.12)-.731*sq(q.y-4.13));
    roomshade*=1.-.436*shaded*(.59+.41*upright);
    roomshade*=1.-.174*on_rack;
    roomshade*=1.-.218*lamp*upright;
    if(((int)_WI_stock)==4 && ((int)_WI_tone)==4){
        roomshade*=.803+.593*exp2(-.34*sq(q.y-3.22)-.224*sq(q.x-.194))*(1.-.68*shaded);
    }
    if(((int)_WI_stock)==9 && ((int)_WI_tone)==3)roomshade*=1.+.171*on_rack;
    result*=roomshade*finish.cavity;
    if(((int)_WI_stock)!=6&&!(((int)_WI_stock)==9&&((int)_WI_tone)==4)){
        result+=rp_corridor_light(finish,17,p,v,WI_GLight,roomshade*oc*(.24+.76*visibility));
    }
    result+=lacquer*oc*(polish*reflected*.632+edge*(.022+.121*scatter)*(.422+.578*visibility));
    if(((int)_WI_stock)==6)result=base*float3(3.1,2.739,2.119);
    if(((int)_WI_stock)==9&&((int)_WI_tone)==4){
        
        float2 pos=float2(q.x*.371 + .49,p.y*.346);
        float3 damp=_WI_skywash.Sample(WI_trilinear_repeat_sampler,pos*.436+.17).rgb;
        float3 canopy=_WI_skywash.Sample(WI_trilinear_repeat_sampler,pos*1.238+.067*marks.g).rgb;
        float bough=smoothstep(.41,.621,damp.g*.766+canopy.r*.293+.079*marks.b);
        float3 fog=lerp(float3(.073,.102,.134),float3(.739,.842,.736),bough);
        fog*=.188+.811*smoothstep(.013,2.121,p.y);
        result=lerp(float3(.006,.015,.038)+fog*.078,fog,day);
    }
    result+=float3(.00172,.00128,.0021)+float3(.0029,.0034,.0048)*smoothstep(2.517,13.38,depth);
    ALBEDO=result;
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
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
