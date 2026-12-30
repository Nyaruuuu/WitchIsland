// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
Texture2D _WI_leaf;
#if defined(WI_FROND) || defined(WI_FROND_FAR)
static const float _WI_bed=0., _WI_rewoven=0., _WI_vertex_lock=0.;
// The willow fringe uses the far vertex layout and reversed tip weighting.
float _WI_falling;
#else
float _WI_bed;
float _WI_rewoven;
float _WI_falling;
float _WI_vertex_lock;
#endif
float _WI_radius;
static float3 wig_wp;
static float3 wig_norm;
static float3 wig_tint;
static float wig_i;
static float wig_day;
static float wig_fade;
static float wig_ao;
static float wig_lamp;
#if defined(WI_FROND) || defined(WI_FROND_FAR)
float _WI_FrondReach;
float _WI_FrondFold;
#endif


















void WI_GVertex(){

    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    
    
    bool alive=true;
    if((_WI_rewoven>.5)){
        float2 u=MODEL_MATRIX[3].xz;
        float3 origin=float3(u.x,y_at(u),u.y);
        float4 clip=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(origin,1.));
        alive=abs(clip.x)<clip.w+4.7 && abs(clip.y)<clip.w+7.8 && length(origin-_WI_island_view)<_WI_radius+1.67;
    }
    if(!alive){
        POSITION=float4(0.,0.,-2.,1.);
        wig_tint=((float3)(0.));
        wig_i=0.;wig_day=0.;wig_fade=0.;wig_ao=0.;wig_lamp=0.;
        wig_norm=float3(0.,1.,0.);
    }else{
    float dist=length(wig_wp-_WI_island_view);
    wig_i=floor(UV.x);
    float factor=1.;
    if((_WI_bed>.5)){
        float2 q=wig_wp.xz;
        float alt=y_at(q);
        if((_WI_rewoven>.5))dist=length(float3(q.x,alt,q.y)-_WI_island_view);
        float life=1.-smoothstep(.64*_WI_radius,_WI_radius,dist);
        float3 mask=path_at(q);
        float scale=smoothstep(.02,.44,mask.r)*smoothstep(-.45,.39,mask.g);
        scale*=smoothstep(.18,.77,mask.b)*smoothstep(-42.,-34.,alt);
        if(q.y< -75.&&abs(q.x)<38.||alt< -23.||length(q-LAKE)<88.) {
            float grade=length(float2(y_at(q+float2(.63,.0))-y_at(q-float2(.63,.0)),y_at(q+float2(.0,.63))-y_at(q-float2(.0,.63))));
            scale*=1.-smoothstep(.87,1.66,grade);
        }
        float cut=length(max(((float2)(0.)),abs(q-float2(2.,-1.))-float2(57.,30.)));
        if(cut<.12){
            if((q.y<9.75&&q.y> -30.48&&q.x>-54.7&&q.x<59.)||(q.y<27.01&&q.x< -13.7&&q.x> -44.1))scale=0.;
        }
        if(abs(q.x-209.)<23.1&&abs(q.y-68.)<23.1)scale*=.19;
        factor=scale*life;
        wig_wp.y=alt+VERTEX.y*length(MODEL_MATRIX[1].xyz)*factor-.034;
        if((_WI_rewoven>.5)){
            wig_tint=_WI_grove.SampleLevel(WI_trilinear_clamp_sampler,((q/1024.5+.5)*(2049./2052.)),0.).rgb;
            wig_wp.y-=smoothstep(.0,.13,wig_tint.g)*.009;
        }
        if(factor<.042)wig_wp.y-=1.62;
    }
    if(!(_WI_bed>.5)&&(wig_i==4.||wig_i==5.))wig_wp.y+=max(0.,2.027-1.811*length(MODEL_MATRIX[1].xyz));
    float motion=(.041+.035*sin(wig_wp.z*.429+TIME*1.5))*sin(TIME*1.641+wig_wp.x*.726+wig_wp.z*.372);
    float cause=(1.-UV.y)*smoothstep(.0,.74,1.-UV.y);
    if((_WI_falling>.5))cause=1.-cause;
    if(!(_WI_vertex_lock>.5))wig_wp.x+=cause*motion*((_WI_bed>.5)?.52:1.)*factor;
    POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_wp,1.));
    wig_norm=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_tint=COLOR.rgb;
    if((_WI_rewoven>.5)){
        float3 cluster=_WI_grove.SampleLevel(WI_trilinear_clamp_sampler,((wig_wp.xz/1024.5+.5)*(2049./2052.)),0.).rgb;
        wig_tint*=lerp(float3(1.11,1.096,.931),float3(.581,.79,.88),cluster.g)*(.747+.406*cluster.b);
    }
    float h=wig_wp.y-y_at(wig_wp.xz);
    float3 shadow=_WI_shade.SampleLevel(WI_trilinear_clamp_sampler,((wig_wp.xz/1024.333+.5)*(3073./3076.)),0.).rgb;
    wig_day=1.-smoothstep(.17,.95,shadow.r)*.927*(1.-smoothstep(.611,8.61,h));
    wig_lamp=shadow.b;
    
    float2 verge=abs(wig_wp.xz-float2(40.432,-50.659));
    float apron=(1.-smoothstep(15.58,18.88,verge.x))*(1.-smoothstep(2.68,4.31,verge.y));
    wig_lamp*=1.-apron*(.696+.197*WI_GetNight());
    wig_day*=1.-.174*apron;
    wig_ao=(1.-shadow.g*.692*(1.-smoothstep(.0,2.961,h)))*COLOR.a*(1.-.271*apron);
    wig_fade=(_WI_bed>.5)?1.-smoothstep(_WI_radius*.754,_WI_radius,dist):.931;
    }
}

void WI_GFragment(){
    
    if((_WI_bed>.5)&&floor_opening(wig_wp.xz))discard;
    float2 u=UV-float2(wig_i,0.);
    float2 sheet=(float2(WI_Mod(wig_i,4.),floor(wig_i*.25))+clamp(u,.008,.992))*.25;
    float3 cut=_WI_leaf.Sample(WI_trilinear_clamp_sampler,sheet).rgb;
    if(cut.r<.597-.253*wig_fade)discard;
    float ink=cut.g/max(cut.r,.39);
    float3 pt=pigment(wig_tint);
    float3 n=normalize(wig_norm);
    float fill=.64+.606*ink;
    if(wig_i==4.||wig_i==5.)fill*=.926+.211*smoothstep(.192,.716,ink);
    float3 c=pt;
    if(abs(wig_i-8.5)<1.)c=lerp(float3(.073,.198,.036),pt,smoothstep(.18,.62,cut.b));
    if(wig_i==13.)c=lerp(pt,float3(1.,.572,.053),cut.b);
    if(wig_i==7.)c=lerp(pt,float3(.668,.533,.159),cut.b);
    if(wig_i==10.)n=normalize(n+float3(.0,.41,.0));
    float4 veins=rp_field(RP_LEAF,u*float2(.62,.87)+float2(wig_i*.171,.167));
    float3 view_dir=normalize(_WI_island_view-wig_wp);
    float tip=1.-clamp(u.y,.0,1.);
    float3 bend=float3(veins.r,.38*veins.g,veins.g);
    n=normalize(n+(bend-n*dot(n,bend))*.167);
    float blade=smoothstep(.26,.739,ink+.163*veins.a);
    float cluster=_WI_paper.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*.081+wig_wp.y*.039).r;
    c*=lerp(float3(.773,.867,.959),float3(1.152,1.132,.986),smoothstep(.194,.792,cluster));
    c*=fill*(.932+.131*blade+.104*veins.a);
    c=frost_coat(c,.837*rime(wig_wp.xz)*smoothstep(.216,.947,n.y+.37*ink));
    float facing=smoothstep(-.6,.2,n.y);
    float under=((_WI_bed>.5) ? (.66+.29*ink) : .94);
    c*=under;
    float cover=rp_dapple(wig_wp,rp_sky_shadow(wig_wp,n),wig_day)*moving_shade(wig_wp);
    float key_light=cover*rp_cloud(wig_wp);
    float ambient=wig_ao*rp_canopy_ao(wig_wp,wig_wp.y-y_at(wig_wp.xz));
    float3 lit=rp_wick(wig_wp,n,view_dir,.11);
    if((_WI_bed>.5)){
        float3 roots=rp_sward(wig_wp.xz,length(wig_wp-_WI_island_view));
        float below=1.-smoothstep(.012,.219,wig_wp.y-y_at(wig_wp.xz));
        ambient*=1.-below*min(.491,.361*roots.x+.368*roots.z);
        key_light*=1.-below*min(.562,.476*roots.y+.392*roots.z);
    }
    float3 result=stain(c,n,key_light,ambient,.207*wig_lamp+1.19*lit.x);
    result+=sqrt(max(((float3)(.0)),c))*float3(.968,.514,.127)*lit.z*(.552+.448*tip)*WI_GetNight()*1.837;
    if((_WI_bed>.5))result*=lerp(float3(.824,.947,.844),float3(.697,.863,.97),1.-key_light);
    float root_fade=smoothstep(.057,.882,tip);
    result*=lerp(.366,1.077,root_fade);
    float top_edge=pow(sat(tip),3.)*smoothstep(.35,.82,ink);
    float across=smoothstep(.06,.766,dot(n,SUN)+.271*veins.a);
    result+=sqrt(max(((float3)(.0)),c))*float3(.347,.264,.106)*key_light*(.156+.844*across)*top_edge*(1.-WI_GetNight());
    if((_WI_bed>.5))result*=lerp(float3(.701,.848,1.052),float3(1.032,1.,.913),smoothstep(.191,.711,key_light+.086*blade));
    result+=rp_scatter(c,n,view_dir,key_light,.52*blade+.48*tip,ambient);
    float dew=pow(sat(dot(n,normalize(view_dir+SUN))),32.);
    result+=float3(.078,.083,.046)*dew*key_light*tip*(.74+.22*blade)*(1.-WI_GetNight());
    result+=c*float3(.056,.116,.148)*ambient*(1.-key_light)*(.36+.64*facing)*(1.-.829*WI_GetNight());
    result+=float3(.021,.038,.009)*key_light*ink*ink*(1.-.91*WI_GetNight());
    if(abs(wig_wp.x+180.)<56.&&abs(wig_wp.z-18.)<52.)result=bank_light(result,wig_wp,ink);
    float shade_leaf=(1.-key_light)*(.119+.881*tip)*(.23+.77*facing);
    float glow_water=1.-smoothstep(44.,79.,length(wig_wp.xz-LAKE));
    float toward=rp_clamp(.419+.64*dot(n,normalize(float3(LAKE.x-wig_wp.x,-3.,LAKE.y-wig_wp.z))));
    float3 sky_colour=float3(.021,.041,.083)+glow_water*float3(.059,.163,.181)*(.54+.46*toward);
    result+=sqrt(max(c,((float3)(0.))))*sky_colour*shade_leaf*(.56+.44*blade)*(.443+.557*wig_ao)*(1.-WI_GetNight()*.91);
    ALBEDO=distance_wash(gate_tone(result,wig_wp),wig_wp);
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_wp:TEXCOORD2;
    float3 wig_norm:TEXCOORD3;
    float3 wig_tint:TEXCOORD4;
    nointerpolation float wig_i:TEXCOORD5;
    float wig_day:TEXCOORD6;
    float wig_fade:TEXCOORD7;
    float wig_ao:TEXCOORD8;
    float wig_lamp:TEXCOORD9;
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
    #if defined(WI_FROND)
    // Unfold the full chart in world space, before the source wind
    // and lighting. Every surviving corner lands on a far mesh vertex.
    float t=saturate(_WI_FrondFold);
    if(t>0.){
        float3 goal=WI_G(source.endpoint)+WI_PlantAnchor();
        float4 pigmentGoal=source.pigment*float4(1.25,1.25,1.25,1.);
        VERTEX=t<1.?lerp(VERTEX,goal,t):goal;
        COLOR=t<1.?lerp(COLOR,pigmentGoal,t):pigmentGoal;
        UV=t<1.?lerp(UV,source.uvEnd,t):source.uvEnd;
        float3 arc=t<1.?lerp(NORMAL,source.axisEnd.xyz,t):source.axisEnd.xyz;
        if(dot(arc,arc)>.00001)NORMAL=arc;
    }
    #endif
    WI_GVertex();
    o.wig_wp=wig_wp;
    o.wig_norm=wig_norm;
    o.wig_tint=wig_tint;
    o.wig_i=wig_i;
    o.wig_day=wig_day;
    o.wig_fade=wig_fade;
    o.wig_ao=wig_ao;
    o.wig_lamp=wig_lamp;
    WI_ReflectionWave(wig_wp);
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
    wig_wp=incoming.wig_wp;
    wig_norm=incoming.wig_norm;
    wig_tint=incoming.wig_tint;
    wig_i=incoming.wig_i;
    wig_day=incoming.wig_day;
    wig_fade=incoming.wig_fade;
    wig_ao=incoming.wig_ao;
    wig_lamp=incoming.wig_lamp;
    #if defined(WI_WATER_RETURN)
    clip(wig_wp.y-POOL+.024);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    #if defined(WI_FROND) || defined(WI_FROND_FAR)
    float span=distance(_WI_island_view,wig_wp);
    float loss=smoothstep(.868*_WI_FrondReach,1.13*_WI_FrondReach,span);
    float rank0=frac(52.982*frac(dot(floor(FRAGCOORD.xy),float2(.06711056,.00583715))));
    clip(rank0-loss);
    #endif
    WI_GFragment();
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_wp);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
