// Built from House/U/Bays/ground.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_Bays_ground_stock3_s79"
{
    Properties
    {
        _WI_tone ("tone", Float) = 0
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
        [HideInInspector] _WI_fixtures_24 ("fixtures 24", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_25 ("fixtures 25", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_26 ("fixtures 26", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_27 ("fixtures 27", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_28 ("fixtures 28", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_29 ("fixtures 29", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_30 ("fixtures 30", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_31 ("fixtures 31", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_32 ("fixtures 32", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_33 ("fixtures 33", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_34 ("fixtures 34", Vector) = (0,0,0,0)
        [HideInInspector] _WI_fixtures_35 ("fixtures 35", Vector) = (0,0,0,0)
        _WI_source_count ("source_count", Float) = 0
        [HideInInspector] _WI_openings_0 ("openings 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_1 ("openings 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_2 ("openings 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_3 ("openings 3", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_4 ("openings 4", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_5 ("openings 5", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_6 ("openings 6", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_7 ("openings 7", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_8 ("openings 8", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_9 ("openings 9", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_10 ("openings 10", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_11 ("openings 11", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_12 ("openings 12", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_13 ("openings 13", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_14 ("openings 14", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_15 ("openings 15", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_16 ("openings 16", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_17 ("openings 17", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_18 ("openings 18", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_19 ("openings 19", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_20 ("openings 20", Vector) = (0,0,0,0)
        [HideInInspector] _WI_openings_21 ("openings 21", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_0 ("reveal 0", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_1 ("reveal 1", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_2 ("reveal 2", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_3 ("reveal 3", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_4 ("reveal 4", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_5 ("reveal 5", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_6 ("reveal 6", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_7 ("reveal 7", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_8 ("reveal 8", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_9 ("reveal 9", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_10 ("reveal 10", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_11 ("reveal 11", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_12 ("reveal 12", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_13 ("reveal 13", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_14 ("reveal 14", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_15 ("reveal 15", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_16 ("reveal 16", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_17 ("reveal 17", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_18 ("reveal 18", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_19 ("reveal 19", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_20 ("reveal 20", Vector) = (0,0,0,0)
        [HideInInspector] _WI_reveal_21 ("reveal 21", Vector) = (0,0,0,0)
        _WI_window_count ("window_count", Float) = 0
        [NoScaleOffset] _WI_tile_map ("tile_map", 2D) = "white" {}
        _WI_tile_frame ("tile_frame", Vector) = (0,0,0,0)
        _WI_portal ("portal", Float) = 0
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
float _WI_tone;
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
float4 _WI_limits;
float4 _WI_fixtures_0,_WI_fixtures_1,_WI_fixtures_2,_WI_fixtures_3,_WI_fixtures_4,_WI_fixtures_5,_WI_fixtures_6,_WI_fixtures_7,_WI_fixtures_8,_WI_fixtures_9,_WI_fixtures_10,_WI_fixtures_11,_WI_fixtures_12,_WI_fixtures_13,_WI_fixtures_14,_WI_fixtures_15,_WI_fixtures_16,_WI_fixtures_17,_WI_fixtures_18,_WI_fixtures_19,_WI_fixtures_20,_WI_fixtures_21,_WI_fixtures_22,_WI_fixtures_23,_WI_fixtures_24,_WI_fixtures_25,_WI_fixtures_26,_WI_fixtures_27,_WI_fixtures_28,_WI_fixtures_29,_WI_fixtures_30,_WI_fixtures_31,_WI_fixtures_32,_WI_fixtures_33,_WI_fixtures_34,_WI_fixtures_35;
static const float4 wiArray_fixtures[36]={(float4)_WI_fixtures_0,(float4)_WI_fixtures_1,(float4)_WI_fixtures_2,(float4)_WI_fixtures_3,(float4)_WI_fixtures_4,(float4)_WI_fixtures_5,(float4)_WI_fixtures_6,(float4)_WI_fixtures_7,(float4)_WI_fixtures_8,(float4)_WI_fixtures_9,(float4)_WI_fixtures_10,(float4)_WI_fixtures_11,(float4)_WI_fixtures_12,(float4)_WI_fixtures_13,(float4)_WI_fixtures_14,(float4)_WI_fixtures_15,(float4)_WI_fixtures_16,(float4)_WI_fixtures_17,(float4)_WI_fixtures_18,(float4)_WI_fixtures_19,(float4)_WI_fixtures_20,(float4)_WI_fixtures_21,(float4)_WI_fixtures_22,(float4)_WI_fixtures_23,(float4)_WI_fixtures_24,(float4)_WI_fixtures_25,(float4)_WI_fixtures_26,(float4)_WI_fixtures_27,(float4)_WI_fixtures_28,(float4)_WI_fixtures_29,(float4)_WI_fixtures_30,(float4)_WI_fixtures_31,(float4)_WI_fixtures_32,(float4)_WI_fixtures_33,(float4)_WI_fixtures_34,(float4)_WI_fixtures_35};
float _WI_source_count;
float4 _WI_openings_0,_WI_openings_1,_WI_openings_2,_WI_openings_3,_WI_openings_4,_WI_openings_5,_WI_openings_6,_WI_openings_7,_WI_openings_8,_WI_openings_9,_WI_openings_10,_WI_openings_11,_WI_openings_12,_WI_openings_13,_WI_openings_14,_WI_openings_15,_WI_openings_16,_WI_openings_17,_WI_openings_18,_WI_openings_19,_WI_openings_20,_WI_openings_21;
static const float4 wiArray_openings[22]={(float4)_WI_openings_0,(float4)_WI_openings_1,(float4)_WI_openings_2,(float4)_WI_openings_3,(float4)_WI_openings_4,(float4)_WI_openings_5,(float4)_WI_openings_6,(float4)_WI_openings_7,(float4)_WI_openings_8,(float4)_WI_openings_9,(float4)_WI_openings_10,(float4)_WI_openings_11,(float4)_WI_openings_12,(float4)_WI_openings_13,(float4)_WI_openings_14,(float4)_WI_openings_15,(float4)_WI_openings_16,(float4)_WI_openings_17,(float4)_WI_openings_18,(float4)_WI_openings_19,(float4)_WI_openings_20,(float4)_WI_openings_21};
float4 _WI_reveal_0,_WI_reveal_1,_WI_reveal_2,_WI_reveal_3,_WI_reveal_4,_WI_reveal_5,_WI_reveal_6,_WI_reveal_7,_WI_reveal_8,_WI_reveal_9,_WI_reveal_10,_WI_reveal_11,_WI_reveal_12,_WI_reveal_13,_WI_reveal_14,_WI_reveal_15,_WI_reveal_16,_WI_reveal_17,_WI_reveal_18,_WI_reveal_19,_WI_reveal_20,_WI_reveal_21;
static const float4 wiArray_reveal[22]={(float4)_WI_reveal_0,(float4)_WI_reveal_1,(float4)_WI_reveal_2,(float4)_WI_reveal_3,(float4)_WI_reveal_4,(float4)_WI_reveal_5,(float4)_WI_reveal_6,(float4)_WI_reveal_7,(float4)_WI_reveal_8,(float4)_WI_reveal_9,(float4)_WI_reveal_10,(float4)_WI_reveal_11,(float4)_WI_reveal_12,(float4)_WI_reveal_13,(float4)_WI_reveal_14,(float4)_WI_reveal_15,(float4)_WI_reveal_16,(float4)_WI_reveal_17,(float4)_WI_reveal_18,(float4)_WI_reveal_19,(float4)_WI_reveal_20,(float4)_WI_reveal_21};
float _WI_window_count;
Texture2D _WI_tile_map;
float4 _WI_tile_frame;
float _WI_portal;
Texture2D _WI_baked;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;


static const int stock=3;

 
 

int3 covered_lights(float2 pos){
    int2 k=((int2)(floor((pos-_WI_tile_frame.xy)*_WI_tile_frame.z)));
    int2 n=WI_Size2(_WI_tile_map);
    int3 wiMask=int3((1<<min(18,((int)_WI_source_count)))-1,(1<<max(0,((int)_WI_source_count)-18))-1,(1<<((int)_WI_window_count))-1);
    if(k.x>=0&&k.y>=0&&k.x<n.x&&k.y<n.y)wiMask=((int3)(_WI_tile_map.Load(int3(k,0)).rgb));
    return wiMask;
}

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

float2 fixture_light(float3 p,float3 n,float3 v,float gloss,int2 marks0){
    float2 radiance=((float2)(0.));
    
    while(marks0.x!=0 || marks0.y!=0){
        int j;
        if(marks0.x!=0){
            j=firstbitlow(marks0.x);
            marks0.x&=marks0.x-1;
        }else{
            j=18+firstbitlow(marks0.y);
            marks0.y&=marks0.y-1;
        }
        float3 q=wiArray_fixtures[j].xyz-p;
        float r2=dot(q,q);
        float pendant=wiArray_fixtures[j].w;
        float radius2=lerp(13.9,39.,pendant);
        if(r2>=radius2)continue;
        float fade=1.-smoothstep(.292*radius2,radius2,r2);
        float weight=fade/(1.+lerp(1.134,.427,pendant)*r2);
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

void WI_GFragment(){
    float3 p=wig_wp-float3(0.,6.610,0.);
    float3 n=normalize(wig_wn);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_wp);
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
    if(stock==0){
        float3 timber=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.771,1.564)).rgb;
        float3 thin=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.893,2.771)+timber.rr*.002).rgb;
        brush=timber.x*.687+thin.x*.237+marks.g*.136-.514;
        base*=clamp(.938+brush*.986+(.514-timber.g)*.303,.406,1.417);
        base+=float3(.004,.0016,.0025)*smoothstep(.62,.87,timber.z);
        if(((int)_WI_tone)==2 || ((int)_WI_tone)==3 || ((int)_WI_tone)==5){polish=.009;}
        else{polish=(((int)_WI_tone)==6?.106:.037)*(.673+thin.g);gloss=((int)_WI_tone)==6?48.:29.;}
    }else if(stock==1){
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
    }else if(stock==2){
        float3 wool=_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*float2(.876,.93)).rgb;
        float pat=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*1.472).r;
        float crest=_WI_thistle.Sample(WI_trilinear_repeat_aniso4_sampler,p.xz*float2(2.02,1.287)).x;
        float across=abs(UV.y-.149)*1.075;
        if(((int)_WI_tone)==3 || ((int)_WI_tone)==1){
            float sel=smoothstep(.64,.67,across)*(1.-smoothstep(.812,.856,across));
            float lace=_WI_jacquard.Sample(WI_trilinear_repeat_aniso4_sampler,float2(UV.x*2.28,across*1.91)).r;
            base*=.619+.539*crest+.315*pat;
            base=lerp(base,float3(.631,.311,.074)*(.351+.658*lace),sel*(.53*crest+.396));
            if(((int)_WI_tone)==1){
                float2 stem=(UV-float2(.5,.149))*float2(.81,.569);
                float trunk=length(stem);
                float flower=cos(8.*atan2(stem.y,stem.x));
                float ix=1.-smoothstep(.028,.047,abs(trunk-.282-.062*flower));
                base=lerp(base,float3(.577,.274,.036)*(.154+pat),ix*(.134+.65*crest));
            }
            base*=1.-.394*smoothstep(.831,.912,across);
        }
        base*=.545+.453*wool.y+.306*marks.b+.18*marks.g;
        polish=.014;
        gloss=9.;
    }else if(stock==3){
        float3 glint=_WI_brass.Sample(WI_trilinear_repeat_sampler,UV*1.884).rgb;
        base*=.741+.417*glint.r+.119*marks.b;
        polish=((int)_WI_tone)==1?.139:(((int)_WI_tone)==2?.51:.395);
        gloss=53.;
        metal=((int)_WI_tone)==0 ||((int)_WI_tone)==4?float3(1.12,.753,.368):float3(.768,.798,.949);
        float3 r=reflect(-v,n);
        float band=smoothstep(.078,.148,abs(r.y))*(1.-smoothstep(.246,.747,abs(r.y)));
        base*=.373+.674*band;
        halo=(.06*band+.188*pow(sat(r.y+.007),9.)+.296*pow(sat(r.z),17.))*(.55+glint.b);
    }else if(stock==4){
        float3 vein=_WI_marble.Sample(WI_trilinear_repeat_aniso4_sampler,UV*.783).rgb;
        base*=.677+.443*vein.g+.181*marks.b;
        polish=((int)_WI_tone)==3?.129:.039;
        if(((int)_WI_tone)==6||((int)_WI_tone)==3){polish=.16;gloss=64.;base*=.879+.234*marks.g;}
        if(((int)_WI_tone)==10){base=COLOR.rgb*(.81+.17*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,UV*1.818).r+.14*_WI_smudge.Sample(WI_trilinear_repeat_sampler,UV*.746).b);polish=.007;}
        if(((int)_WI_tone)==5){polish=.069;gloss=39.;}
    }else if(stock==5){
        float3 paint=_WI_plates.SampleBias(WI_trilinear_clamp_aniso4_sampler,UV,-.384).rgb;
        base=paint*(.853+.283*_WI_nap.Sample(WI_trilinear_repeat_aniso4_sampler,p.xy).r);
        polish=.024;
        gloss=12.;
    }else if(stock==6){
        base*=float3(3.017,2.548,2.232);
    }else{
        base*=.756+.427*marks.g;
    }
    int skin=rp_gallery_profile(stock,((int)_WI_tone));
    RPSurface finish=WI_LeafSubstrate(base,wig_wp,n,skin,stock==0);
    if(stock==0)finish=rp_boards(finish,base,wig_wp,n,UV);
    if(stock!=6 && !(stock==7&&((int)_WI_tone)==4)){
        base=finish.colour;
        n=finish.normal;
        occ*=finish.cavity;
        polish*=1.138-.319*finish.rough;
        gloss*=1.281-.522*finish.rough;
    }
    
    float hemi=sat(.5+.5*n.y);
    float3 WI_GLight=lerp(float3(.067,.052,.083),float3(.113,.129,.208),hemi)*(.95-.263*WI_GetNight());
    int3 nearby=covered_lights(p.xz);
    float2 lamps=fixture_light(p,n,v,gloss,nearby.xy);
    float3 highlights=((float3)(0.));
    float day=1.-WI_GetNight()*.974;
    float3 warm=float3(.927,.553,.287)*(1.-.142*WI_GetNight());
    float contact=lerp(.338,1.,floor_shadow.b);
    WI_GLight+=warm*lamps.x*contact;
    highlights+=warm*lamps.y*contact;
    float gap=0.;
    float3 scatter=((float3)(0.));
    float height=1.-.53*smoothstep(3.36,4.932,p.y);
    int pass_mask=nearby.z;
    while(pass_mask!=0){
        int j=firstbitlow(pass_mask);
        pass_mask&=pass_mask-1;
        float4 aperture=wiArray_openings[j];
        float2 disp=p.xz-aperture.xy;
        float r2=dot(disp,disp);
        if(r2>38.)continue;
        float2 toward=aperture.zw;
        float dep=dot(disp,toward);
        if(dep<-.131)continue;
        float2 along=float2(toward.y,-toward.x);
        float4 z=wiArray_reveal[j];
        float d=max(.0,dep);
        float typ=z.w;
        float energy=typ>1.1?.63:(.487+.513*max(0.,-toward.y));
        float3 beam_col=lerp(float3(.694,.869,1.458),float3(1.007,.951,1.103),energy);
        float edge=smoothstep(-.131,.074,dep)*(1.-smoothstep(19.,38.,r2));
        float3 src=float3(-disp.x,(z.y+z.z)*.5-p.y,-disp.y);
        float sky=flare(src,n,.251);
        float diff=edge*(sky+.126/(1.+r2*.447))*(z.x+.183);
        float3 cool=float3(.723,.882,1.413);
        WI_GLight+=cool*diff*(.648+.557*energy)*(.153+.847*day);
        highlights+=diff*cool*day*angle_spec(n,v,src,gloss)*.923;
        if(r2>20.7)continue;
        float horizontal=dot(disp,along)+.211*d;
        float vertical=p.y+1.153*d;
        float top=typ>1.5?0.:z.x*.788;
        float rad=z.x+top;
        float arc=z.z-sqrt(max(0.,rad*rad-top*top));
        float beam=min(rad-length(float2(abs(horizontal)+top,max(vertical-arc,0.))),vertical-z.y);
        float width=.032+.043*d;
        float cover=smoothstep(-width,width,beam);
        float3 dir=normalize(float3(-toward.x+.211*along.x,1.153,-toward.y+.211*along.y));
        float stake=cover*edge*sat(dot(n,dir))*floor_shadow.g*height;
        if(stake>.0001){
            float2 uv=float2(.5+horizontal/(2.*z.x),1.-(vertical-z.y)*.75/z.x);
            float3 gem=_WI_vitrail.SampleLevel(WI_trilinear_repeat_sampler,uv,2.49+.707*d).rgb;
            float3 dye=clamp(.26+gem*4.231,((float3)(.293)),((float3)(1.596)));
            if(typ>.5)dye=lerp(dye,float3(.893,.978,1.212),.814);
            if(typ>1.5){
                float m=smoothstep(.014,.079+d*.013,min(abs(horizontal),abs(abs(horizontal)-z.x*.51)));
                float g=smoothstep(.012,.091,abs(vertical-1.804));
                stake*=.3+.7*m*g;
            }
            float sunny=typ>1.5?.681:typ>.5?.889:1.;
            WI_GLight+=beam_col*lerp(((float3)(1.)),dye,.765)*stake*energy*energy*day*3.263*sunny;
            highlights+=cool*angle_spec(n,v,dir,gloss)*(.237+stake*2.113)*day;
        }
        
        float pool=exp(-.72*sq(horizontal)-.389*sq(vertical-2.381)-.34*d);
        bool aisleColour = toward.y < -.9999 && abs(toward.x) < .0001 && typ < .5 &&
            ((abs(aperture.y-7.2)<.01 && p.z > 2.6)
            || (aperture.y > 18.5 && p.z > 15.43));
        gap+=edge*pool*(aisleColour ? WI_GetNight() : 1.);
    }
    if(stock==5)WI_GLight=WI_GLight*1.195+float3(.074,.066,.079);
    if(stock==4 && ((int)_WI_tone)==9)WI_GLight*=1.41;
    if(stock==3)WI_GLight+=float3(.066,.042,.023);
    if(stock==2)WI_GLight+=float3(.042,.042,.063);
    float h_edge=1.-smoothstep(.022,.441,p.y);
    WI_GLight*=1.-.395*h_edge*(1.-abs(n.y));
    float fresnel=pow(sat(1.-dot(n,v)),3.);
    float footfall=exp(-10.*dot(WI_FootValue.xz-p.xz,WI_FootValue.xz-p.xz)-3.*abs(WI_FootValue.y-p.y));
    float3 paint=base*WI_GLight;
    paint+=polish*metal*(halo+highlights+(.026+.396*fresnel)*WI_GLight*(.545+marks.g));
    if(stock!=6){
        int probe=rp_upstairs(wig_wp);
        float3 soft=rp_corridor_light(finish,probe,wig_wp,v,WI_GLight,1.);
        float landing=smoothstep(-6.9,-3.2,p.z)*(1.-smoothstep(2.561,7.357,abs(p.x)));
        if(landing>.0)soft=lerp(soft,rp_corridor_light(finish,19,wig_wp,v,WI_GLight,1.),landing);
        paint+=soft;
    }
    paint*=occ*(1.-.627*footfall);
    if(stock==6)paint=base*float3(1.074,.998,.853);
    float distance_eye=length(CAMERA_POSITION_WORLD-float3(0.,6.610,0.)-p);
    paint+=float3(.012,.025,.058)*day*min(1.34,gap)*smoothstep(.328,3.514,distance_eye);
    paint+=float3(.0014,.00089,.00254)+float3(.0034,.0045,.0124)*day*smoothstep(3.,23.,distance_eye);
    ALBEDO=paint;
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    if(WI_HasRoomPose()){
        p.y-=6.610;
        if(!((stock==0 && _WI_tone==4) || stock==2 || (stock==4 && _WI_tone<=1))) actor.w=0.;
    }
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
