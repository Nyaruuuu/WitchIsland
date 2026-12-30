// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
float _WI_stone_type;
static float3 wig_position_world;
static float3 wig_original;
static float wig_height;
#if defined(WI_ESCARPMENT)
float _WI_CliffRoll;
#endif











void WI_GVertex(){
    COLOR*=INSTANCE_CUSTOM;
    wig_position_world=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_original=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_height=wig_position_world.y-y_at(wig_position_world.xz);
}
void WI_GFragment(){
    float3 p=wig_position_world;
    float3 n=normalize(wig_original);
    float3 v=normalize(_WI_island_view-p);
    float d=length(_WI_island_view-p);
    float3 field=_WI_shade.Sample(WI_trilinear_clamp_sampler,((p.xz/1024.333+.5)*(3073./3076.))).rgb;
    float2 plane=float2(p.x-.6984*p.z,p.y+p.z*.133);
    float4 wash=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,plane*float2(.031,.073));
    float4 edge=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,p.xz*.087+p.y*float2(.021,.099)+wash.ra*.027);
    float4 cut=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,plane*float2(.146,.287)+wash.rr*.019);
    float broad=.39*wash.r+.61*wash.a;
    float key=stroke_sun(p,wig_height,field,edge.g);
    float ao=lerp(.137,1.,COLOR.a)*(1.-.481*field.g*(1.-smoothstep(.0,4.,wig_height)));
    float3 raw=pigment(COLOR.rgb);
    float3 base;
    if(((int)_WI_stone_type)==2){
        float mass=smoothstep(.29,.68,.49*wash.g+.34*edge.r+.17*edge.a);
        float plane0=smoothstep(.418,.692,.69*edge.g+.31*cut.r);
        float tips=smoothstep(.531,.69,cut.g+.131*cut.b);
        float high=smoothstep(.23,.88,n.y*.53+mass*.31+.37*plane0);
        float3 range=lerp(float3(.028,.089,.064),float3(.162,.305,.057),high);
        base=lerp(raw,range,.573)*(.838+.209*mass+.177*tips);
        base+=float3(.056,.072,.019)*tips*high;
        n=normalize(n+float3(.0,.26,.0));
        ao*=.677+.323*smoothstep(.0,1.7,wig_height);
    }else{
        float coolness=smoothstep(.211,.746,broad+.236*(edge.r-.5));
        float cap=smoothstep(.413,.791,n.y+.174*(edge.r-.5));
        float corner=smoothstep(.321,.713,.431*cut.r+.569*edge.a);
        float light_side=smoothstep(-.37,.671,n.y*.681+n.x*.117+n.z*.412);
        float3 range=lerp(float3(.125,.122,.169),float3(.353,.292,.244),.57*light_side+.43*coolness);
        range=lerp(range,float3(.293,.313,.352),cap*.373);
        base=lerp(raw,range,((int)_WI_stone_type)==0?.446:.575)*(.894+.217*corner);
        if(((int)_WI_stone_type)==0){
            float meadow=1.-smoothstep(.66,1.,length((p.xz-float2(-169.,149.))/float2(146.,95.)));
            base+=meadow*(.349+.67*cap)*float3(.229,.174,.101);
            float moss=smoothstep(.562,.767,.37*edge.g+.4*wash.r+.163*cut.g+.367*n.y);
            base=lerp(base,float3(.146,.221,.079)*(.72+.45*edge.r),.689*moss*smoothstep(-42.,-18.,p.y));
            ao*=.674+.326*smoothstep(-.15,.86,wig_height);
        }
        if(((int)_WI_stone_type)==1||p.y< -41.){
            float wet=1.-smoothstep(-55.226,-48.4,p.y+1.13*(edge.g-.5));
            base*=lerp(((float3)(1.)),float3(.252,.431,.628),wet);
            float band=1.-smoothstep(.271,1.94,abs(p.y+55.01+1.19*(wash.r-.5)));
            base=lerp(base,float3(.042,.103,.061)*(.648+.559*edge.r),band*.804);
        }
        float edge_light=smoothstep(.599,.716,.486*cut.a+.514*edge.r)*(.2+.8*cap);
        base+=float3(.059,.053,.038)*edge_light;
        n=normalize(n+.095*float3(wash.a-.5,edge.a-.5,edge.r-.5));
    }
    float frost=rime(p.xz);
    if(frost>.001)base=frost_coat(base,frost*smoothstep(.05,.84,n.y+.081)*.923);
    float lantern=.0;
    if(field.b>.001||WI_GetNight()>.001)lantern=rp_wick(p,n,v,.12).r+.17*field.b;
    float3 val=shade_watercolour(base,n,key,ao,lantern,sat(wig_height),broad);
    if(d<11.)val*=.244+.756*moving_shade(p);
    if(abs(p.x+180.)<78.&&abs(p.z-18.)<78.)val=bank_light(val,p,broad);
    ALBEDO=gate_tone(scenic_air(val,p,d),p);
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_position_world:TEXCOORD2;
    float3 wig_original:TEXCOORD3;
    float wig_height:TEXCOORD4;
    #if defined(WI_STEM_BATCH) || defined(LOD_FADE_CROSSFADE)
    nointerpolation float3 wiRank:TEXCOORD15;
    #endif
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
    #if defined(WI_MINERAL) || defined(WI_ESCARPMENT)
    // The transition travels along the original Lodes edge collapses.
    // Match the next page's quantised endpoint exactly, without an
    // overlapping draw, alpha discard, or a normalisation of a zero arc.
    #if defined(WI_ESCARPMENT)
    // Vertices survive across levels. Move only those that are retired
    // on this edge; the remaining corners retain their source attributes.
    float tier=floor(_WI_CliffRoll);
    float fold=round(source.axisEnd.w*127.)==tier?saturate(frac(_WI_CliffRoll)*2.):0.;
    #else
    float fold=saturate(unity_ObjectToWorld._m11-1.);
    #endif
    if(fold>0.){
        float3 end=WI_G(source.endpoint);
        float4 pigmentEnd=source.pigment*float4(1.25,1.25,1.25,1.);
        VERTEX=fold<1.?lerp(VERTEX,end,fold):end;
        COLOR=fold<1.?lerp(COLOR,pigmentEnd,fold):pigmentEnd;
        float3 arc=fold<1.?lerp(NORMAL,source.axisEnd.xyz,fold):source.axisEnd.xyz;
        if(dot(arc,arc)>.00001)NORMAL=arc;
    }
    #endif
    WI_GVertex();
    o.wig_position_world=wig_position_world;
    o.wig_original=wig_original;
    o.wig_height=wig_height;
    POSITION=WI_Mul(PROJECTION_MATRIX,WI_Mul(VIEW_MATRIX,float4(wig_position_world,1.)));
    WI_ReflectionWave(wig_position_world);
    #if defined(WI_STEM_BATCH)
    o.wiRank=float3(paper_origin(MODEL_MATRIX[3].xz),unity_ObjectToWorld._m11);
    #elif defined(LOD_FADE_CROSSFADE)
    o.wiRank=float3(0.,0.,unity_LODFade.x);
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
    #if defined(WI_STEM_BATCH)
    // Both sides address the same root and the same rank tile. Incoming
    // keeps ranks below the cut. Outgoing keeps their exact complement.
    [branch] if(incoming.wiRank.z>1.){
        float rank=paper_screen(FRAGCOORD.xy+incoming.wiRank.xy);
        bool leaving=incoming.wiRank.z>=2.;
        float cut=2.*(incoming.wiRank.z-(leaving?2.:1.));
        clip(leaving?rank-cut:cut-rank);
    }
    #elif defined(LOD_FADE_CROSSFADE)
    float amount=incoming.wiRank.z;
    float rank=paper_screen(FRAGCOORD.xy);
    clip(amount-(amount>0.?rank:-rank));
    #endif
    wig_position_world=incoming.wig_position_world;
    wig_original=incoming.wig_original;
    wig_height=incoming.wig_height;
    #if defined(WI_WATER_RETURN)
    
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    WI_GFragment();
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_position_world);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
