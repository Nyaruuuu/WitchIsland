// Built from House/Arcade/ground.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Arcade_ground_s64"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0.0
        _WI_tone ("tone", Float) = 0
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
        _WI_wing ("wing", Float) = 0.0
        _WI_limits ("limits", Vector) = (0,0,0,0)
        _WI_garden ("garden", Float) = 0.0
        _WI_house ("house", Float) = 0.0
        _WI_borrowed ("borrowed", Vector) = (0.0,0.0,0,0)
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
        [NoScaleOffset] _WI_skywash ("skywash", 2D) = "white" {}
        [NoScaleOffset] _WI_branches ("branches", 2D) = "white" {}
        [NoScaleOffset] _WI_baked ("baked", 2D) = "white" {}
        [NoScaleOffset] _WI_ranked ("ranked", 2D) = "white" {}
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
float _WI_wing;
float4 _WI_limits;
float _WI_garden;
float _WI_house;
float2 _WI_borrowed;
float4 _WI_fixtures_0,_WI_fixtures_1,_WI_fixtures_2,_WI_fixtures_3,_WI_fixtures_4,_WI_fixtures_5,_WI_fixtures_6,_WI_fixtures_7,_WI_fixtures_8,_WI_fixtures_9,_WI_fixtures_10,_WI_fixtures_11,_WI_fixtures_12,_WI_fixtures_13,_WI_fixtures_14,_WI_fixtures_15,_WI_fixtures_16,_WI_fixtures_17,_WI_fixtures_18,_WI_fixtures_19,_WI_fixtures_20,_WI_fixtures_21,_WI_fixtures_22,_WI_fixtures_23;
static const float4 wiArray_fixtures[24]={(float4)_WI_fixtures_0,(float4)_WI_fixtures_1,(float4)_WI_fixtures_2,(float4)_WI_fixtures_3,(float4)_WI_fixtures_4,(float4)_WI_fixtures_5,(float4)_WI_fixtures_6,(float4)_WI_fixtures_7,(float4)_WI_fixtures_8,(float4)_WI_fixtures_9,(float4)_WI_fixtures_10,(float4)_WI_fixtures_11,(float4)_WI_fixtures_12,(float4)_WI_fixtures_13,(float4)_WI_fixtures_14,(float4)_WI_fixtures_15,(float4)_WI_fixtures_16,(float4)_WI_fixtures_17,(float4)_WI_fixtures_18,(float4)_WI_fixtures_19,(float4)_WI_fixtures_20,(float4)_WI_fixtures_21,(float4)_WI_fixtures_22,(float4)_WI_fixtures_23};
float _WI_source_count;
Texture2D _WI_skywash;
Texture2D _WI_branches;
Texture2D _WI_baked;
Texture2D _WI_ranked;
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
float flare(float3 q,float3 n,float s){
    float l2=dot(q,q);
    return (.097+.92*sat(dot(q,n)*rsqrt(l2+.032)))/(1.+s*l2);
}
float angle_spec(float3 n,float3 v,float3 L,float p){
    return pow(sat(dot(n,normalize(v+normalize(L)))),p);
}

float2 fixture_light(float3 p,float3 n,float3 v,float gloss){
    float2 radiance=((float2)(0.));
    for(int j=0;j<((int)_WI_source_count);j++){
        float3 q=wiArray_fixtures[j].xyz-p;
        float r2=dot(q,q);
        float pendant=wiArray_fixtures[j].w;
        float radius2=lerp(13.9,39.,pendant);
        if(r2>=radius2)continue;
        float fade=1.-smoothstep(.292*radius2,radius2,r2);
        float weight=fade/(1.+lerp(1.134,.427,pendant)*r2);
        
        
        if(((int)_WI_wing)==0&&wiArray_fixtures[j].z>3.0&&wiArray_fixtures[j].x<26.44)weight*=(max(_WI_night,WI_GetNight()))*lerp(1.21,1.59,pendant);
        float facing=sat(dot(q,n)*rsqrt(r2+.05));
        radiance.x+=weight*(.069+.931*facing)*lerp(1.64,1.277,pendant);
        radiance.y+=weight*angle_spec(n,v,q,gloss)*lerp(1.92,1.266,pendant);
    }
    return radiance;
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

float east_square(float a){return a*a;}
float4 east_slide(float3 p){
        float window_dist=max(0.,7.128-p.z);
        float2 projection=float2(p.x+.185*window_dist,p.y+1.128*window_dist);
        float bay=clamp(floor((projection.x-7.174)/4.584),0.,4.);
        float delta=projection.x-(7.174+bay*4.584+2.292);
        delta=abs(delta)-1.089;
        if(projection.x>25.51)delta=min(abs(projection.x-26.721),abs(projection.x-28.754));
        float rise=max(0.,projection.y-3.04);
        float e=.581-(sqrt(east_square(abs(delta)+.452)+east_square(rise))-.452);
        float fall=min(e,projection.y-1.166);
        float blend=.065+.083*window_dist;
        float2 uv=float2(.5+delta/1.162,1.-(projection.y-1.166)*1.5/1.162);
        float3 gem=_WI_vitrail.SampleLevel(WI_trilinear_repeat_sampler,uv,2.64+.706*window_dist).rgb;
        float3 dye=clamp(.291+gem*4.135,((float3)(.288)),((float3)(1.681)));
        return float4(dye,smoothstep(-blend,blend,fall));
}

void WI_GFragment(){
    float3 p=wig_wp;
    
    
    if(abs(PROJECTION_MATRIX[3].z)<.045 && abs(PROJECTION_MATRIX[3].w)<.01){
        float3 eye=CAMERA_POSITION_WORLD;
        float3 ray=p-eye;
        float range=length(ray);
        float keep=smoothstep(.098,.544,range);
        float3 arm=WI_FootValue+float3(.0,.971,.0)-eye;
        float len2=dot(arm,arm);
        if(len2>.43&&len2<71.){
            float t=dot(arm,ray)/len2;
            float3 gap=ray-t*arm;
            gap.y*=.667;
            keep*=1.-(1.-smoothstep(.193,.537,length(gap)))*(1.-smoothstep(.655,.961,t))*smoothstep(.43,1.58,len2);
        }
        if(keep<1.){
            int2 address=((int2)(floor(FRAGCOORD.xy)))&((int2)(63));
            if((_WI_ranked.Load(int3(address,0)).r*255.+.5)>=keep*256.)discard;
        }
    }
    float3 n=normalize(wig_wn);
    float3 v=normalize(CAMERA_POSITION_WORLD-p);
    if(dot(n,v)<0.)n=-n;
    float3 base=COLOR.rgb;
    float3 marks=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.617).rgb;
    float2 surface=(p.xz-_WI_limits.xy)/_WI_limits.zw;
    float3 floor_shadow=((float3)(1.));
    if(p.y<.72)floor_shadow=lerp(_WI_baked.Sample(WI_trilinear_clamp_sampler,surface).rgb,((float3)(1.)),smoothstep(.04,.651,p.y));
    float occ=.079+.921*floor_shadow.r;
    float polish=.023;
    float gloss=26.;
    float halo=0.;
    float3 metal=float3(.949,.818,.749);
    float brush=0.;
    if(7==0){
        float3 timber=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.771,1.564)).rgb;
        float3 thin=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.893,2.771)+timber.rr*.002).rgb;
        brush=timber.x*.687+thin.x*.237+marks.g*.136-.514;
        base*=clamp(.938+brush*.986+(.514-timber.g)*.303,.406,1.417);
        base+=float3(.004,.0016,.0025)*smoothstep(.62,.87,timber.z);
        if(((int)_WI_tone)==2 || ((int)_WI_tone)==3 || ((int)_WI_tone)==5){polish=.009;}
        else{polish=(((int)_WI_tone)==6?.106:.037)*(.673+thin.g);gloss=((int)_WI_tone)==6?48.:29.;}
    }else if(7==1){
        float3 thread=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.329).rgb;
        float m=thread.r;
        if(((int)_WI_tone)==1){
            float2 fs=UV*float2(1.692,1.377);
            float floral=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,fs).r;
            float crest=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.877).r;
            float pulse=smoothstep(.27,.714,floral+.184*crest);
            base*=.561+.781*pulse+.246*marks.r;
            base+=float3(.019,.011,.002)*smoothstep(.567,.87,floral);
            base*=.706+.294*smoothstep(1.014,1.467,p.y);
            polish=.013;
        }else if(((int)_WI_tone)==0){
            float2 uv=UV*float2(2.14,1.488);
            float lace=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,uv).r;
            float raised=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,uv+float2(.008,.004)).r;
            float fine=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,uv*1.623).r;
            base*=float3(.492,.501,.533)+float3(.427,.476,.348)*lace+.298*(lace-raised)+.112*fine+.156*m;
            base*=.645+.553*marks.g+.247*marks.b;
            float damp=_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*float2(.446,.31)).r;
            base=lerp(base,base*float3(.295,.196,.36),.48*smoothstep(.624,.947,damp));
            base*=.708+.292*smoothstep(1.04,1.498,p.y);
            polish=.009+.017*lace;
        }else{
            base*=.759+.383*m+.134*(marks.r-.493);
            if(((int)_WI_tone)==2)base*=.748+.427*_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,UV*2.).r;
            if(((int)_WI_tone)==3||((int)_WI_tone)==6)polish=.052;
        }
    }else if(7==2){
        float3 wool=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*float2(.876,.93)).rgb;
        float pat=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*1.41).r;
        float crest=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*float2(2.02,1.287)).x;
        float od=abs(p.z-4.948);
        if(((int)_WI_tone)==0){
            float stripe=smoothstep(1.151,1.167,od)*(1.-smoothstep(1.491,1.506,od));
            base*=float3(.603,.743,.636)*(.692+.54*crest+.255*pat);
            base=lerp(base,base*float3(.379,.353,.611)+float3(.47,.212,.068)*pat*crest,stripe*.96);
            base*=1.-.61*smoothstep(1.51,2.15,od);
        }else if(((int)_WI_tone)==1){
            float border=1.-smoothstep(.108,.136,min(min(UV.x,3.206-UV.x),min(-UV.y+1.,UV.y+7.705)));
            if(((int)_WI_wing)==3)border=1.-smoothstep(.154,.284,min(1.932-abs(p.x+10.396),1.7055-abs(p.z-2.2215)));
            if(((int)_WI_wing)==1)border=1.-smoothstep(.165,.269,min(2.807-abs(p.x+28.22),1.832-abs(p.z+12.3595)));
            base*=.723+.467*pat+.321*crest;
            base=lerp(base,float3(.486,.184,.055)*(.221+pat),.724*border);
        }
        else if(((int)_WI_tone)==3){
            float ctr=((int)_WI_wing)==3 ? abs(p.z-5.947)*1.237 : abs(p.z+7.448);
            
            if(((int)_WI_wing)==4)ctr=abs(UV.y-.149)*1.075;
            float sel=smoothstep(.65,.691,ctr)*(1.-smoothstep(.817,.857,ctr));
            base*=.696+.536*crest+.318*pat;
            base=lerp(base,float3(.462,.29,.101)*(.489+.682*pat),sel*(.51*crest+.36));
            base*=1.-.39*smoothstep(.829,.908,ctr);
        }
        base*=.512+.489*wool.y+.388*marks.b+.115*marks.g;
        polish=.014;
        gloss=9.;
    }else if(7==3){
        float3 glint=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*1.884).rgb;
        base*=.741+.417*glint.r+.119*marks.b;
        polish=((int)_WI_tone)==1?.139:(((int)_WI_tone)==2?.51:.395);
        gloss=53.;
        metal=((int)_WI_tone)==0 ||((int)_WI_tone)==4?float3(1.12,.753,.368):float3(.768,.798,.949);
        float3 r=reflect(-v,n);
        float band=smoothstep(.078,.148,abs(r.y))*(1.-smoothstep(.246,.747,abs(r.y)));
        base*=.373+.674*band;
        halo=(.06*band+.188*pow(sat(r.y+.007),9.)+.296*pow(sat(r.z),17.))*(.55+glint.b);
    }else if(7==4){
        float3 vein=_WI_marble.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.783).rgb;
        base*=.677+.443*vein.g+.181*marks.b;
        polish=((int)_WI_tone)==3?.129:.039;
        if(((int)_WI_tone)==6||((int)_WI_tone)==3){polish=.16;gloss=64.;base*=.879+.234*marks.g;}
        if(((int)_WI_tone)==10){base=COLOR.rgb*(.81+.17*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.818).r+.14*_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.746).b);polish=.007;}
        if(((int)_WI_tone)==5){polish=.069;gloss=39.;}
    }else if(7==5){
        float3 paint=_WI_plates.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.384).rgb;
        base=paint*(.853+.283*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,p.xy).r);
        polish=.024;
        gloss=12.;
    }else if(7==6){
        base*=float3(3.017,2.548,2.232);
    }else{
        base*=.756+.427*marks.g;
    }
    int skin=rp_gallery_profile(7,((int)_WI_tone));
    RPSurface finish=WI_LeafSubstrate(base,wig_wp,n,skin,7==0);
    if(7==0)finish=rp_boards(finish,base,wig_wp,n,UV);
    if(7!=6 && !(7==7&&((int)_WI_tone)==4)){
        base=finish.colour;
        n=finish.normal;
        occ*=finish.cavity;
        polish*=1.138-.319*finish.rough;
        gloss*=1.281-.522*finish.rough;
    }
    
    float hemi=sat(.5+.5*n.y);
    float3 WI_GLight=lerp(float3(.067,.052,.083),float3(.113,.129,.208),hemi)*(.95-.263*(max(_WI_night,WI_GetNight())));
    float2 lamps=((float2)(0.));
    if(((int)_WI_wing)<2 || ((int)_WI_wing)==4)lamps=fixture_light(p,n,v,gloss);
    float3 highlights=((float3)(0.));
    float day=1.-(max(_WI_night,WI_GetNight()))*.933;
    float3 L=float3(.6,1.,.4);
    if(((int)_WI_wing)==0){
        day=1.-(max(_WI_night,WI_GetNight()));
        float post=clamp(round((p.x-7.174)/4.584),0.,4.)*4.584+7.174;
        float occ_l=1.-.475*(1.-floor_shadow.b);
        float soft=smoothstep(2.314,3.21,p.z);
        float3 arch=float3(p.x,2.41,7.095)-p;
        float gate=exp(-.093*sq(p.x-6.58));
        float3 after=float3(6.54,2.263,4.95)-p;
        float cool=gate*(.146+.67*flare(after,n,.32))+.204*flare(arch,n,.19);
        float nearcol=exp(-sq((p.x-post)*1.956));
        float gap=smoothstep(1.396,2.212,abs(p.z-4.948));
        float cornice=1.-.384*smoothstep(3.856,4.651,p.y);
        float bounce=(.53+max(n.z,.0)*.752)*(.837-.214*cos((p.x-7.174)*1.37068))*(1.-nearcol*.395);
        float dining=1.-smoothstep(2.327,3.874,p.z);
        float3 flame=lerp(float3(.886,.482,.284),float3(.985,.637,.372),dining)*(1.-.23*(max(_WI_night,WI_GetNight())));
        WI_GLight+=flame*lamps.x*occ_l;
        WI_GLight+=float3(.107,.054,.041)*soft*(.743+.36*(max(_WI_night,WI_GetNight())))*(.39+.61*sat(n.z+.016))*cornice;
        WI_GLight+=float3(.869,1.016,1.664)*soft*day*(bounce*.203+cool);
        WI_GLight*=1.-.327*nearcol*gap;
        float edge=exp(-sq((p.x-27.741)*.521));
        WI_GLight+=float3(.59,.315,.171)*edge*(.112+.41*flare(float3(27.535,2.531,5.056)-p,n,.674));
        L=float3(.185,1.128,1.);
        float4 glass_sample=east_slide(p);
        float beam=glass_sample.a*sat(dot(n,normalize(L)))*floor_shadow.g;
        float3 dye=glass_sample.rgb;
        float faraway=1.-.756*smoothstep(2.91,4.51,p.y);
        WI_GLight+=float3(6.613,5.116,5.73)*beam*day*lerp(((float3)(1.)),dye,.833)*faraway*soft;
        highlights+=float3(.768,.908,1.234)*day*(angle_spec(n,v,L,gloss)*(.262+3.36*beam)+cool*angle_spec(n,v,after,gloss));
        highlights+=flame*lamps.y*occ_l;
        WI_GLight+=dining*(float3(.089,.045,.029)+day*float3(.496,.51,.829)*flare(float3(9.319,1.77,4.13)-p,n,.147));
        WI_GLight*=cornice;
        if(7==2){
            base+=float3(.091,.058,.044)*(.783+.431*marks.g)*beam*day;
            base*=.772+.328*floor_shadow.z;
            highlights+=day*beam*8.1*lerp(float3(.821,1.16,1.632),dye,.48);
        }
        if(7==2)WI_GLight*=float3(.911,.87,.889)*(1.-.162*(max(_WI_night,WI_GetNight()))*soft);
        if(7==0)WI_GLight*=float3(.668,.721,.809);
        if(7==1 && ((int)_WI_tone)==0){
            float hand=1.-.33*sq(smoothstep(2.465,4.405,p.y));
            WI_GLight*=float3(.777,.683,.705)*hand*(.474+.526*smoothstep(.047,1.283,abs(p.x-post)));
        }
        if(7==1 && ((int)_WI_tone)==5 && p.y>3.)WI_GLight*=.379;
        if(7==3 && ((int)_WI_tone)==2)WI_GLight*=.562;
        if(7==1 && p.z<2.735)WI_GLight*=float3(.838,.826,.898);
    }else if(((int)_WI_wing)==1){
        float s0=abs(p.z+7.448);
        const float3 warm=float3(1.,.63,.327);
        float occl=.39+.61*floor_shadow.b;
        float dim=1.-.414*smoothstep(3.22,4.19,p.y);
        float later=1.-.25*(max(_WI_night,WI_GetNight()));
        WI_GLight+=warm*later*(.049+lamps.x*occl)*(.84+.16*dim);
        
        float dx=p.x+(p.x< -31.?46.599:13.787);
        float port=exp(-.43*sq(abs(dx)-(p.x< -31.?.757:1.004)));
        float3 beam=float3(-.42*dx,2.479-p.y,-5.81-p.z);
        float3 window=float3(.492,.681,1.035);
        float wash=flare(beam,n,.18);
        WI_GLight+=window*day*(.03+port*(.089+1.341*wash));
        
        float spot=exp(-sq((p.x+28.22)*.418));
        float3 sun0=float3(-28.22,1.876,-4.68)-p;
        
        
        float across=abs(p.x+28.22);
        float height=1.-smoothstep(.84,2.87,p.y);
        float patch=height*(1.-smoothstep(.719,1.825,across));
        float court=spot*(.063+.143*day+(.164+2.382*patch)*_WI_garden);
        WI_GLight+=float3(.41,.583,.735)*court*flare(sun0,n,.189);
        float shadow=smoothstep(-7.933,-6.97,p.z-p.y*.681)*(1.-smoothstep(.829,1.146,abs(p.x+28.22+.321*(p.z+5.16))));
        WI_GLight+=float3(.82,1.006,1.06)*_WI_garden*shadow*sat(n.y+.57*n.z)*occl;
        WI_GLight+=float3(.321,.448,.651)*spot*sat(-n.z+.131)*(.113*day+.17*_WI_garden*patch);
        
        float dx0=p.x+42.75;
        float lobe=exp(-sq(dx0*1.19)-sq(p.y*.52));
        float3 bath=float3(-dx0,1.295,-5.372)-float3(0.,p.y,p.z);
        float3 sickroom=float3(-dx0,1.485,-9.748)-float3(0.,p.y,p.z);
        WI_GLight+=lobe*(float3(.845,.931,1.169)*_WI_borrowed.x*flare(bath,n,.475)
                  +float3(.706,.646,.593)*_WI_borrowed.y*flare(sickroom,n,.396));
        float recess=1.-smoothstep(-9.43,-8.88,p.z);
        recess*=1.-smoothstep(4.347,4.816,across);
        WI_GLight+=recess*day*float3(.016,.029,.042)*(.407+.593*sat(n.z));
        WI_GLight*=1.-.298*smoothstep(1.064,1.637,s0)*(1.-smoothstep(.003,1.706,p.y))*(1.-.762*recess);
        WI_GLight*=dim;
        highlights=float3(1.069,.687,.409)*lamps.y*occl*later;
        highlights+=window*port*wash*day*angle_spec(n,v,beam,gloss);
        highlights+=float3(.526,.748,1.035)*angle_spec(n,v,sun0,gloss)*court*.583;
        if(7==0 && ((int)_WI_tone)==4){
            float reflectivity=sat(abs(p.z+7.446)-.77);
            highlights+=float3(.57,.37,.259)*reflectivity*occl*sat(lamps.x*1.37);
        }
        
        float junction=smoothstep(-8.46,-7.10,p.x)*(1.-smoothstep(.08,.85,p.y));
        WI_GLight*=1.+.073*junction;
        highlights*=1.-.32*junction;
        if(7==1 && ((int)_WI_tone)==1)WI_GLight*=.802;
        if(7==7)WI_GLight*=1.22;
    }else if(((int)_WI_wing)==2){
        float soft=.21+.79*floor_shadow.b;
        float top=smoothstep(2.59,4.19,p.y);
        float lamplight=1.-.262*(max(_WI_night,WI_GetNight()));
        float3 gold=float3(1.,.614,.334)*lamplight;
        if(p.x< -33.15){
            float3 spot=float3(-38.676,2.589,-12.423)-p;
            float3 other=float3(-35.584,2.637,-11.694)-p;
            float3 rim=float3(-37.67,2.52,-14.179)-p;
            float core=flare(spot,n,.751)+flare(other,n,.861);
            float curtain=1.-.438*top;
            WI_GLight+=gold*curtain*(.038+(1.578*core+1.258*flare(rim,n,1.411))*soft);
            WI_GLight+=float3(.174,.28,.424)*day*flare(float3(-36.886,1.754,-9.28)-p,n,.874);
            highlights+=gold*soft*(angle_spec(n,v,spot,gloss)+angle_spec(n,v,other,gloss))*(.232+2.19*core);
            if(7==0)WI_GLight*=float3(.93,.868,.95);
        }else if(p.x< -23.36){
            
            
            float3 q=p+float3(0.,0.,6.568);
            float dx=q.x+28.22;
            float3 pane=float3(-28.22+clamp(dx,-2.34,2.34),2.578,-17.319)-q;
            float3 roof=float3(-28.22,4.318,-13.63)-q;
            float3 ap=float3(-28.22+sign(dx)*2.809,2.468,-9.84)-q;
            float3 warm=float3(.887,.682,.328);
            float3 sky=float3(.729,.881,1.063);
            L=normalize(float3(-.406,1.04,-1.));
            float uplight=(.289+.821*sat(dot(n,float3(-.22,.748,-.604))));
            float klight=1.-.43*smoothstep(2.79,4.79,abs(dx));
            float basin=(.298+1.362*flare(roof,n,.151)+1.177*flare(pane,n,.187));
            WI_GLight+=sky*day*basin*uplight*klight;
            WI_GLight+=float3(.142,.148,.076)*day*(n.z*.42+.666);
            WI_GLight+=float3(.549,.327,.169)*(.069+2.183*flare(ap,n,1.071))*lamplight;
            float rz=max(0.,(4.38-q.y)/1.04);
            float rd=min(rz,max(0.,q.z+17.895));
            float xg=dx-.406*rd;
            float drop=q.z-rd;
            float grid;
            if(rd<rz-.01){
                float ax=abs(xg);
                float t=q.y+1.04*rd;
                if(ax<1.068){
                    float pane_x=min(ax-.108,.849-ax);
                    float pane_y=min(t-1.315,2.438-t);
                    float opened_zone=min(.931-ax,min(t-.085,2.714-t));
                    grid=lerp(min(pane_x,pane_y),opened_zone,_WI_house);
                    if(t>2.794)grid=min(.865-ax,min(t-3.003,4.222-t));
                }else{
                    float lead=min(abs(ax-1.808),min(ax-1.066,2.608-ax));
                    grid=min(lead,min(abs(t-1.544),abs(t-2.393)));
                    grid=min(grid,min(abs(t-4.037),t-.853));
                }
            }else{
                grid=min(abs(xg),abs(abs(xg)-1.276));
                grid=min(grid,min(abs(drop+12.751),abs(drop+15.043))-.043);
                grid=min(grid,min(2.542-abs(xg),min(drop+17.134,-10.687-drop)));
            }
            float direct=smoothstep(-.031,.136,grid)*(1.-smoothstep(2.589,2.86,abs(xg)));
            float fire=direct*day*floor_shadow.g*sat(dot(n,L));
            WI_GLight+=float3(2.627,2.264,1.318)*fire;
            if(7==4 && ((int)_WI_tone)==5)WI_GLight*=float3(.89,.882,.828);
            highlights=sky*(angle_spec(n,v,pane,gloss)*1.223+angle_spec(n,v,roof,gloss)*1.59)*day;
            highlights+=float3(1.,.847,.653)*(day+4.713*fire)*angle_spec(n,v,L,gloss);
            if(7==7 && ((int)_WI_tone)==0){
                float side=sat(dot(-v,L)+.153);
                float vein=1.-smoothstep(.373,.699,marks.b);
                base*=.767+.394*marks.g+.182*vein;
                WI_GLight+=day*float3(.889,.656,.093)*(.113+side*1.183);
                WI_GLight*=.779+.689*sat(n.y);
            }
        }else{
            float3 high=float3(-21.471,2.794,-11.549)-p;
            float3 right=float3(-18.146,2.794,-11.549)-p;
            float3 mirror=float3(-22.77,2.37,clamp(round((p.z+12.288)/1.264),-1.,1.)*1.264-12.288)-p;
            float3 uk=float3(p.x< -21.22?-22.324:(p.x< -19.04?-19.978:-18.011),2.84,-15.55)-p;
            float glass=flare(uk,n,.336);
            float wash=flare(mirror,n,1.289);
            float shaft=smoothstep(-14.,-12.854,p.z);
            float front=max(shaft,1.-smoothstep(-21.223,-20.918,p.x));
            float lamp=1.373*(flare(high,n,.685)+flare(right,n,.685))*(.284+.716*front)+1.678*wash;
            WI_GLight+=float3(.848,.614,.37)*(.043+lamp*soft)*(1.-.482*top)*lamplight;
            WI_GLight+=day*float3(.59,.761,1.098)*(.046+.871*glass+.095*sat(n.y));
            highlights=float3(.709,.842,1.05)*day*glass*angle_spec(n,v,uk,gloss)*2.16;
            highlights+=float3(1.,.795,.623)*(lamp+.136)*lamplight*(angle_spec(n,v,high,gloss)+angle_spec(n,v,right,gloss)+1.3*angle_spec(n,v,mirror,gloss));
            if(7==0)WI_GLight*=float3(.816,.757,.676);
        }
    }else if(((int)_WI_wing)==4){
        
        
        float pos=0.;
        float gap=0.;
        float first=0.;
        float pitch=0.;
        float count=0.;
        float width=.67;
        float sun_scale=.52;
        float3 tang=float3(0.,0.,1.);
        float3 outdir=float3(-1.,0.,0.);
        bool doubles=false;
        if(p.x< -48.861 && p.z<3.348){
            pos=p.z;gap=p.x+51.861;first=-5.818;pitch=9.166/3.;count=3.;width=.678;
        }else if(p.z<6.348 && p.x< -42.19){
            pos=p.x;gap=6.348-p.z;first=-48.861;pitch=6.671/2.;count=2.;width=.741;
            tang=float3(1.,0.,0.);outdir=float3(0.,0.,1.);sun_scale=.947;
        }else if(p.x< -39.19 && p.z<15.624){
            pos=p.z;gap=p.x+42.19;first=6.348;pitch=9.276/3.;count=3.;width=.682;
        }else if(p.z>=15.624){
            pos=p.x;gap=18.624-p.z;first=-39.19;pitch=22.366/6.;count=6.;width=.751;
            tang=float3(1.,0.,0.);outdir=float3(0.,0.,1.);sun_scale=1.05;doubles=true;
        }else{
            pos=p.z;gap=-13.824-p.x;first=7.5;pitch=8.124/3.;count=3.;width=.598;
            outdir=float3(1.,0.,0.);sun_scale=.219;
        }
        float f=max(gap,0.);
        float slant=outdir.z>.5?-.27:.22;
        float u=pos+slant*f;
        float id=clamp(floor((u-first)/pitch),0.,count-1.);
        float center=first+(id+.5)*pitch;
        float px=u-center;
        if(doubles && (id==1. || id==4.)){
            width=.542;
            center+=sign(px)*.817;
            px=u-center;
        }
        float y=p.y+1.096*f;
        float3 sky=float3(.526,.769,1.168)*day;
        float3 ray=outdir*f+tang*(center-pos)+float3(0.,2.29-p.y,0.);
        float slit=min(y-1.174,1.38*width-length(float2(abs(px)+.38*width,max(0.,y-3.184+1.29*width))));
        float halfshade=.019+.041*f;
        float stripe=smoothstep(-halfshade,halfshade,slit);
        float frame=min(abs(abs(px)-width*.53),min(abs(y-1.698),abs(y-2.221)));
        stripe*=.679+.321*smoothstep(-.009,.021+halfshade,frame);
        L=normalize(outdir+slant*tang+float3(0.,1.096,0.));
        float beam=stripe*day*floor_shadow.g*sat(dot(n,L))*sun_scale;
        float soft=(.269+.731*floor_shadow.b);
        float3 bulb=float3(1.,.624,.342)*(1.-.249*(max(_WI_night,WI_GetNight())));
        float wash=flare(ray,n,.427);
        
        float edge=1.-smoothstep(2.54,3.2,f);
        edge*=smoothstep(first-.37,first+.596,pos)*(1.-smoothstep(first+count*pitch-.596,first+count*pitch+.37,pos));
        WI_GLight+=bulb*(.052+1.047*lamps.x*soft);
        WI_GLight+=sky*(.038+(.44*wash+.018*sat(n.y))*edge);
        WI_GLight+=float3(1.217,1.713,2.35)*beam;
        float3 corner=p.x< -46.?float3(-50.361,2.133,6.217):(p.z<8.3?float3(-39.338,2.217,4.848):float3(-40.69,2.114,18.462));
        float3 bounce=corner-p;
        WI_GLight+=sky*.598*flare(bounce,n,.475);
        float3 over=(p.z<.0?float3(-51.883,1.791,-7.448):float3(-15.324,1.834,18.685))-p;
        WI_GLight+=sky*.421*flare(over,n,.623);
        WI_GLight*=1.-.363*smoothstep(2.829,3.877,p.y);
        highlights=bulb*soft*lamps.y*1.163;
        highlights+=sky*edge*(angle_spec(n,v,ray,gloss)*wash*.941+angle_spec(n,v,L,gloss)*(.293+beam*2.53));
        if(7==0 && ((int)_WI_tone)==4)highlights+=float3(.212,.143,.092)*sat(lamps.x*1.36)*soft;
        if(7==1 && ((int)_WI_tone)==1)WI_GLight*=.808;
        if(7==7)WI_GLight*=1.277;
    }else{
        float3 amber=float3(1.,.597,.316);
        float firelight=(.277+.723*floor_shadow.b)*(1.-.243*(max(_WI_night,WI_GetNight())));
        if(p.z>4.512){
            float win=clamp(round((p.x+12.507)/2.533),0.,2.)*2.533-12.507;
            float post=clamp(round((p.x+13.773)/2.533),0.,3.)*2.533-13.773;
            float3 pane=float3(win,2.026,7.2)-p;
            float3 spot=float3(post,2.39,5.019)-p;
            float3 lamp=float3(p.x< -12.7?-15.693:-9.914,2.86,5.947)-p;
            float glow=flare(spot,n,1.064)*1.61+.911*flare(lamp,n,.848);
            float rim=flare(pane,n,.419);
            float sideways=.47*flare(float3(-15.324,2.574,8.836)-p,n,.434);
            float3 sky=float3(.521,.816,1.389)*day;
            WI_GLight+=sky*(.072+.465*rim+.41*sideways);
            WI_GLight+=float3(1.,.631,.361)*(.035+.694*glow*firelight);
            float f=max(.0,7.2-p.z);
            float2 proj=float2(p.x-.27*f,p.y+1.079*f);
            float u=clamp(round((proj.x+12.507)/2.533),0.,2.)*2.533-12.507;
            float x=abs(u-proj.x);
            float span=.627-length(float2(x+.213,max(0.,proj.y-2.242)))+.213;
            float fall=min(span,proj.y-1.043);
            float beam=smoothstep(-.031-.033*f,.046+.046*f,fall);
            L=normalize(float3(-.27,1.079,1.));
            float sun=sat(dot(n,L))*beam*day*floor_shadow.g;
            WI_GLight+=float3(1.38,1.829,2.633)*sun;
            highlights=sky*(angle_spec(n,v,L,gloss)*(1.046+sun*3.211)+angle_spec(n,v,pane,gloss)*rim);
            highlights+=amber*firelight*glow*angle_spec(n,v,spot,gloss);
            if(7==0 || 7==1)WI_GLight*=float3(.761,.683,.727);
            if(7==2)base*=float3(.967,.94,1.17);
        }else if(p.x< -13.787){
            float3 lamp=float3(-15.384,2.578,2.291)-p;
            float focus=flare(lamp,n,.845);
            WI_GLight+=float3(1.,.653,.426)*(.057+1.518*focus*firelight);
            WI_GLight+=day*float3(.127,.204,.29)*flare(float3(-15.017,1.821,4.524)-p,n,.501);
            highlights=amber*firelight*angle_spec(n,v,lamp,gloss)*2.236*focus;
        }else{
            float across=abs(p.z-2.224);
            float3 b1=float3(-12.284,3.031,2.224)-p;
            float3 b2=float3(-6.921,3.031,2.224)-p;
            float3 booklight=float3(p.x< -10.454?-12.417:-8.521,2.547,p.z>2.224?4.101:.347)-p;
            float3 reading=float3(p.z>2.224?-6.57:-6.299,1.371,p.z>2.224?4.115:.333)-p;
            float spot=flare(booklight,n,1.132);
            float glow=flare(b1,n,.872)+flare(b2,n,.872);
            float desk=flare(reading,n,2.611);
            float beam=flare(float3(-5.412,1.593,2.154)-p,n,.386);
            float3 warm=float3(1.,.658,.411);
            WI_GLight+=warm*(.044+firelight*(1.342*glow+1.268*spot+2.272*desk));
            WI_GLight+=float3(.334,.439,.657)*day*(.057+.468*beam+.063*sat(n.x));
            WI_GLight*=1.-.284*smoothstep(3.122,3.933,p.y);
            WI_GLight*=1.-.237*smoothstep(1.544,2.23,across)*(1.-smoothstep(.36,1.6,p.y));
            if(7==0 || 7==1)WI_GLight*=float3(.903,.899,.919);
            if(7==1 && ((int)_WI_tone)==0)WI_GLight*=float3(.957,1.107,1.166);
            if(7==3)WI_GLight+=float3(.168,.117,.089);
            highlights=warm*firelight*((.338+glow)*(angle_spec(n,v,b1,gloss)+angle_spec(n,v,b2,gloss)) + 2.511*desk*angle_spec(n,v,reading,gloss));
            highlights+=float3(1.,.753,.573)*1.624*spot*angle_spec(n,v,booklight,gloss);
            if(7==8)polish=.237;
        }
    }
    if(7==5)WI_GLight=WI_GLight*1.13+float3(.078,.074,.081);
    WI_GLight=WI_GLight*lerp(.614,1.,smoothstep(.0,.51,p.y)+(.98-smoothstep(.0,.51,p.y))*abs(n.y));
    float fresnel=pow(sat(1.-dot(n,v)),3.);
    float footfall=exp(-9.*dot(WI_FootValue.xz-p.xz,WI_FootValue.xz-p.xz)-3.*abs(WI_FootValue.y-p.y));
    float3 paint=base*WI_GLight;
    paint+=polish*metal*(halo+highlights+(.039+.422*fresnel)*WI_GLight*(.55+marks.g));
    if(7!=6&&!(7==7&&((int)_WI_tone)==4)){
        int probe=rp_wing(((int)_WI_wing),p);
        float3 soft=rp_corridor_light(finish,probe,p,v,WI_GLight,1.);
        if(((int)_WI_wing)==4){
            float west=1.-smoothstep(-47.,-43.2,p.x);
            float bend=1.-smoothstep(12.47,15.98,p.z);
            soft=lerp(rp_corridor_light(finish,13,p,v,WI_GLight,1.),rp_corridor_light(finish,14,p,v,WI_GLight,1.),west*bend);
            float east=1.-smoothstep(-12.1,-7.8,p.z);
            soft=lerp(soft,rp_corridor_light(finish,18,p,v,WI_GLight,1.),east*(1.-west));
        }
        paint+=soft;
        if(((int)_WI_wing)==2&&7==7){
            float through=sat(dot(n,normalize(float3(.641,-.742,.516))));
            float side=sat(dot(-v,normalize(float3(.32,.941,.05))));
            paint+=base*float3(.312,.367,.174)*day*through*(.38+.62*side);
        }
    }
    paint*=occ*(1.-.59*footfall);
    if(7==6){
        paint=base*float3(1.084,.973,.853);
        if(((int)_WI_wing)==0&&p.z>3.0&&p.x<26.44){
            float3 opal=lerp(float3(.054,.071,.097),float3(.088,.106,.129),sat(n.z*.64+n.y*.38+.31));
            opal*=lerp(.22,1.,1.-smoothstep(3.28,3.48,p.y));
            paint=lerp(opal*(.69+.678*marks.g),paint,(max(_WI_night,WI_GetNight())));
        }
    }
    if(7==7 && ((int)_WI_tone)==4){
        
        float3 d=-v;
        float h=max(0.,d.y);
        float2 planar=float2(p.x+.31*p.z,p.y);
        float3 wash=_WI_skywash.Sample(WI_trilinear_repeat_sampler,d.xz/(.58+h)*.79+planar*.022).rgb;
        float cloud=smoothstep(.627,.914,.871*wash.r+.169*wash.g+.074*wash.b);
        float3 sky=lerp(float3(1.497,1.956,2.24),float3(.251,.941,1.792),pow(h,.733));
        sky=lerp(sky,float3(1.694,1.95,2.217),.848*cloud);
        float2 stem=float2(d.x+.219*d.z,d.y)+planar*.124+.021*(marks.bg-.5);
        float3 shrub=_WI_skywash.Sample(WI_trilinear_repeat_sampler,stem*.759).rgb;
        float treeline=stem.y+(.271*shrub.g+.184*wash.b-.341);
        float patch=smoothstep(-.277,.383,treeline);
        float3 trunk=lerp(float3(.087,.249,.183),float3(.729,1.129,.506),.729*shrub.r+.271*shrub.g);
        sky=lerp(trunk,sky,patch);
        for(int j=0;j<2;j++){
            float b=float(j);
            float2 wind=float2(stem.x*1.382+1.31*b,stem.y*1.81+b*.62-.314);
            float2 bits=frac(wind+float2(.231*sin(floor(wind.y)),0.));
            float2 tile=float2(WI_Mod(floor(wind.x),4.),b);
            float4 leaf=_WI_branches.SampleLevel(WI_trilinear_clamp_sampler,(tile+bits)*.25,3.3+.86*b);
            float cover=leaf.a*(1.-smoothstep(.052,.428,treeline-.071*b));
            sky=lerp(sky,lerp(trunk,leaf.g*float3(1.029,1.185,.633),.448),cover*.864);
        }
        float flare0=pow(sat(dot(d,normalize(float3(-.406,1.04,-1.)))),9.);
        paint=lerp(float3(.014,.039,.097)+.036*wash,sky+float3(2.3,2.17,1.55)*flare0,day);
        paint*=.774+.211*marks.g;
        paint*=float3(.789,.871,.945)+.065*cloud;
        paint+=float3(.134,.132,.101)*(.241+.651*fresnel)*(.693+.319*marks.r);
    }
    float distance_eye=length(CAMERA_POSITION_WORLD-p);
    if(((int)_WI_wing)==0){
        // Daylight in the air now belongs to IslandTransfer.
        paint+=float3(.013,.01,.023)*day*smoothstep(1.114,4.118,p.z)*exp(-.101*sq(p.x-6.571))*(.517+.383*marks.r);
    }
    paint+=float3(.0014,.00089,.00254)+float3(.0034,.0045,.0124)*day*smoothstep(3.,23.,distance_eye);
    ALBEDO=paint;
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
