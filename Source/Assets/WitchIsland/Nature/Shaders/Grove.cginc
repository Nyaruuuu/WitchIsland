// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#if defined(WI_FAMILY_0)
#define WI_FIXED_FAMILY 0.
#endif
#if defined(WI_FAMILY_1)
#define WI_FIXED_FAMILY 1.
#endif
#if defined(WI_FAMILY_2)
#define WI_FIXED_FAMILY 2.
#endif
#if defined(WI_FAMILY_3)
#define WI_FIXED_FAMILY 3.
#endif
#if defined(WI_FAMILY_4)
#define WI_FIXED_FAMILY 4.
#endif
#if defined(WI_FAMILY_6)
#define WI_FIXED_FAMILY 6.
#endif
#if defined(WI_FIXED_FAMILY)
#define WI_STEM_BATCH 1
#endif
#if defined(WI_STEM_BATCH)
#define WI_COMPARE_FAMILIES 1
#endif
#include "Instances.cginc"
#if defined(WI_TUFT_BENT) || defined(WI_TUFT_STRAIGHT)
// Grass has no trunks or leaf atlas and never uses a screen dissolve.
static const float _WI_family=5., _WI_giant=0.;
#else
#if defined(WI_FIXED_FAMILY)
static const float _WI_family=WI_FIXED_FAMILY;
#else
float _WI_family;
#endif
#if defined(WI_FIXED_FAMILY)
static const float _WI_giant=0.;
#else
float _WI_giant;
#endif
#endif
Texture2D _WI_sprays;
float2 _WI_spans;
float _WI_radius;
float _WI_lens_scale;
static float3 wig_plan;
static float3 wig_hue;
static float wig_overlap;
static float wig_green;
static float wig_bark;
static float wig_span;


















void WI_GVertex(){
    float3 foot=(_WI_giant>.5)?WI_PlantAnchor():MODEL_MATRIX[3].xyz;

    
    float3 stem=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    float3 tint=(_WI_giant>.5)?((float3)(1.)):INSTANCE_CUSTOM.rgb;
    float3 n=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    float rise=length(MODEL_MATRIX[1].xyz);
    bool meadow=_WI_family>=3.&&_WI_family<6.;
    bool grass=_WI_family==5.;
    float crown_y=foot.y;
    if(grass)foot.y=y_at(foot.xz);
    float eye=length(_WI_island_view-foot);
    float energy=1.;
    float scale=1.;
    if(_WI_radius>.0)energy=1.-smoothstep(.697*_WI_radius,.979*_WI_radius,eye);
    wig_overlap=.0;
    float height=VERTEX.y*rise;
    float h=height;
    float tip=clamp(UV.y,.0,1.);
    wig_green=UV.x>.15?1.:.0;
    wig_bark=_WI_family<3.?1.-wig_green:.0;
    if(meadow){
        float2 q=stem.xz;
        float alt=y_at(q);
        float3 gate=path_at(q);
        scale=smoothstep(.02,.44,gate.r)*smoothstep(-.45,.39,gate.g);
        scale*=smoothstep(.18,.77,gate.b)*smoothstep(-42.,-34.,alt);
        if(q.y< -75.&&abs(q.x)<38.||alt< -23.||length(q-LAKE)<88.){
            float2 grade=float2(y_at(q+float2(.63,.0))-y_at(q-float2(.63,.0)),y_at(q+float2(.0,.63))-y_at(q-float2(.0,.63)));
            scale*=1.-smoothstep(.87,1.66,length(grade));
        }
        if((q.y<9.75&&q.y> -30.48&&q.x>-54.7&&q.x<59.)||(q.y<27.01&&q.y> -30.48&&q.x< -13.7&&q.x> -44.1))scale=.0;
        if(abs(q.x-209.)<23.1&&abs(q.y-68.)<23.1)scale*=.19;
        if(abs(q.x-44.08)<1.288&&abs(q.y+56.)<2.255)scale=.0;
        float power=energy*scale;
        stem.y=alt+height*power-.034;
        h=height*power;
        float reach=clamp(height/.48,.0,1.);
        stem.x+=(grass?.044:.059)*wind_grain(foot)*power*reach*reach;
        stem.z+=.024*reach*power*sin(.467*foot.z+1.328*TIME);
    }else if(_WI_family<3.){
        if(_WI_family==1.&&(wig_green>.0||UV.x< -.15))stem.y+=max(.0,2.027-1.811*rise)*.87;
        if(!(_WI_giant>.5)&&wig_green<.1&&VERTEX.y<1.271&&dot(foot.xz,foot.xz)>1.){
            stem.y+=(1.-smoothstep(-.024,1.16,VERTEX.y))*clamp(y_at(stem.xz)-foot.y,-2.36,1.53);
        }
        h=stem.y-y_at(stem.xz);
        if(wig_green>.0)stem.x+=.078*wind_grain(stem)*smoothstep(.06,5.6,h)*(.39+.61*tip);
    }
    wig_plan=stem;
    wig_span=length(wig_plan-_WI_island_view);
    POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(stem,1.));
    bool clipped=wig_overlap>=1.||energy<=.00004;

    if(clipped){
        POSITION=float4(0.,0.,-2.,1.);
        wig_hue=((float3)(.0));
    }else{
        wig_hue=bloom_light(wig_plan,n,COLOR.rgb,tint,wig_green,tip,_WI_family,h,wig_span);
    }
}

float _WI_PaperAddress;
void WI_GFragment(float2 paperOffset){
    if(_WI_family<2.&&inside_walk(wig_plan))discard;
    if(_WI_family>=3.&&floor_opening(wig_plan.xz))discard;
    float2 place_sample=FRAGCOORD.xy+paperOffset;
    if(_WI_family!=5.&&wig_overlap>0.&&paper_screen(place_sample)<wig_overlap)discard;
    
    
    
    
    
    if(_WI_family!=5.&&wig_span<8.4&&dot(CAMERA_POSITION_WORLD-_WI_island_view,CAMERA_POSITION_WORLD-_WI_island_view)<.01){
        float3 ray=wig_plan-_WI_island_view;
        float here=length(ray);
        float keep=smoothstep(.175,.828,here);
        float3 view_axis=_WI_island_feet+float3(0.,.92,0.)-_WI_island_view;
        float arm2=dot(view_axis,view_axis);
        bool wood=_WI_family<3.&&wig_bark>=.5;
        if(wood){
            
            float boom=1.-step(72.,arm2);
            float near_limit=lerp(.087,.517,smoothstep(.33,1.47,arm2));
            if(boom<.5)near_limit=.334;
            keep=smoothstep(.245*near_limit,near_limit,here);
        }
        if(arm2>.33&&arm2<72.){
            float t=dot(ray,view_axis)/arm2;
            float3 side=ray-t*view_axis;
            side.y*=.684;
            float lobe=1.-smoothstep(.197,.621,length(side));
            float weight=(1.-smoothstep(.65,.966,t))*smoothstep(.33,1.47,arm2);
            if(wood){
                lobe=1.-smoothstep(.122,.516,length(side));
                weight=(1.-smoothstep(.526,.895,t))*smoothstep(.42,1.79,arm2);
            }
            keep*=1.-lobe*weight;
        }
        if(keep<1.&&paper_screen(place_sample)>=keep)discard;
    }
    float3 v=wig_hue;
    if(_WI_family<3.&&UV.x>=2.){
        float b=floor(UV.x)-2.;
        float2 st=clamp(float2(frac(UV.x),UV.y),((float2)(.008)),((float2)(.992)));
        float2 uv=(float2(WI_Mod(b,4.),floor(b*.25))+st)*.25;
        float3 leaf=_WI_sprays.Sample(WI_trilinear_clamp_sampler,uv).rgb;
        if(leaf.r<.4375)discard;
        float plane=leaf.g/max(.39,leaf.r);
        v*=.635+.731*plane;
        v*=lerp(float3(.94,.974,1.049),float3(1.06,1.016,.946),smoothstep(.29,.791,plane));
        if(b==15.)v=lerp(v,float3(1.,.677,.097)*(.12+dot(v,float3(.44,.75,.18))),leaf.b);
    }else if(_WI_family<3.&&wig_bark<.5){
        float2 st=float2(wig_plan.x+wig_plan.z*.71,wig_plan.y+wig_plan.z*.558);
        float4 spot=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,st*.296);
        float patch=smoothstep(.38,.636,.47*spot.r+.53*spot.g);
        v*=lerp(float3(.788,.84,.905),float3(1.179,1.156,1.08),patch);
    }
    if(_WI_family<3.&&wig_bark>.0){
        float2 grain=float2(wig_plan.x*.947+wig_plan.z*.762,wig_plan.y*.135);
        float4 hand=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,grain*.491);
        float strip=smoothstep(.27,.76,hand.a*.771+hand.r*.229);
        float gouge=smoothstep(.293,.567,_WI_brush_map.Sample(WI_trilinear_repeat_sampler,grain*float2(1.146,.443)+.037*hand.aa).a);
        v*=lerp(float3(.631,.722,.762),float3(1.237,1.267,1.208),strip);
        v*=.858+.263*gouge;
        float rind=smoothstep(.048,.281,hand.r+.31*hand.g-.191);
        v*=lerp(float3(.949,1.061,1.044),float3(1.039,1.,.949),rind);
    }
    if(wig_span<11.)v*=.244+.756*moving_shade(wig_plan);
    v=scenic_air(v,wig_plan,wig_span);
    ALBEDO=gate_tone(v,wig_plan);
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_plan:TEXCOORD2;
    float3 wig_hue:TEXCOORD3;
    nointerpolation float wig_overlap:TEXCOORD4;
    nointerpolation float wig_green:TEXCOORD5;
    float wig_bark:TEXCOORD6;
    float wig_span:TEXCOORD7;
    #if defined(WI_STEM_BATCH) || defined(LOD_FADE_CROSSFADE) || defined(WI_WATER_RETURN)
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
    if(!WI_SetupRoot(source,_WI_family<2.))
    {
        o.svpos=float4(2.,2.,2.,1.);
        return o;
    }
    #if defined(WI_TUFT_BENT)
    {
        float lens=clamp(.6128*abs(UNITY_MATRIX_P._m11),1.,1.83);
        float morph=smoothstep(7.61,16.12,distance(_WI_island_view.xz,MODEL_MATRIX[3].xz)/lens);
        VERTEX=lerp(VERTEX,WI_G(source.goal.xyz),morph);
        UV.y=lerp(UV.y,step(0.,source.goal.w),morph);
        uint rgb=(uint)(abs(source.goal.w)*16777216.)-1u;
        float3 pigmentGoal=float3(rgb&255u,(rgb>>8)&255u,(rgb>>16)&255u)*(1.25/255.);
        COLOR.rgb=lerp(COLOR.rgb,pigmentGoal,morph);
    }
    #endif
    WI_GVertex();
    o.wig_plan=wig_plan;
    o.wig_hue=wig_hue;
    o.wig_overlap=wig_overlap;
    o.wig_green=wig_green;
    o.wig_bark=wig_bark;
    o.wig_span=wig_span;
    WI_ReflectionWave(wig_plan);
    #if defined(WI_STEM_BATCH)
    o.wiRank=float3(paper_origin(MODEL_MATRIX[3].xz),unity_ObjectToWorld._m11);
    #elif defined(LOD_FADE_CROSSFADE)
    o.wiRank=float3(0.,0.,unity_LODFade.x);
    #endif
    #if defined(WI_WATER_RETURN) && !defined(WI_STEM_BATCH)
    float2 foot=(_WI_giant>.5?WI_PlantAnchor().xz:MODEL_MATRIX[3].xz);
    o.wiRank.xy=paper_origin(foot);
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
    wig_plan=incoming.wig_plan;
    wig_hue=incoming.wig_hue;
    wig_overlap=incoming.wig_overlap;
    wig_green=incoming.wig_green;
    wig_bark=incoming.wig_bark;
    wig_span=incoming.wig_span;
    #if defined(WI_WATER_RETURN)
    clip(wig_plan.y-POOL+.024);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    // Keep the existing complementary LOD cut independent of the
    // study control. Only the material's own dissolve uses this offset.
    #if defined(WI_STEM_BATCH) || defined(WI_WATER_RETURN)
    WI_GFragment(incoming.wiRank.xy*_WI_PaperAddress);
    #else
    WI_GFragment(float2(0.,0.));
    #endif
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_plan);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
