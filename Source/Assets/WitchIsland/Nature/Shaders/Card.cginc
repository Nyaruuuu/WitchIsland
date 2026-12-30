// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#define WI_TREES 1
#if defined(WI_FAMILY_0)
#define WI_FIXED_FAMILY 0.
#endif
#if defined(WI_FAMILY_1)
#define WI_FIXED_FAMILY 1.
#endif
#if defined(WI_FAMILY_2)
#define WI_FIXED_FAMILY 2.
#endif
#if defined(WI_FIXED_FAMILY)
#define WI_STEM_BATCH 1
#endif
#if defined(WI_STEM_BATCH)
#define WI_COMPARE_FAMILIES 1
#endif
#include "Instances.cginc"
#if defined(WI_FIXED_FAMILY)
static const float _WI_giant=0.;
#else
float _WI_giant;
#endif
float _WI_radius;
Texture2DArray _WI_crowns;
Texture2DArray _WI_frames;
float3 _WI_pivot;
float3 _WI_folio_half_size;
float _WI_steps;
float _WI_layers;
#if defined(WI_FIXED_FAMILY)
static const float _WI_family=WI_FIXED_FAMILY;
#else
float _WI_family;
#endif
float2 _WI_spans;
static float4 wig_q0;
static float4 wig_q1;
static float4 wig_q2;
static float3 wig_hue;
static float3 wig_east;
static float3 wig_north;
static float3 wig_at;
static float3 wig_optic;
static float3 wig_chord;
static float3 wig_slope;
static float3 wig_crown_centre;
static float wig_vitality;
static float wig_blend_weight;















 















float4 capture(float a,float h,float3 p,float w,float3 axis,out float along,out float incline){
    float yaw=WI_Mod(a,_WI_steps), id=(h+1.)*_WI_steps+yaw;
    float tilt=h*.63;
    if(abs(h)>1.5){
        yaw=0.;
        id=_WI_steps*3.+(h>0.?1.:0.);
        tilt=sign(h)*1.570796327;
    }
    yaw*=6.283185307/_WI_steps;
    float2 right=float2(cos(yaw),-sin(yaw));
    float3 across=float3(right.x,0.,right.y);
    float3 away=float3(-right.y*cos(tilt),sin(tilt),right.x*cos(tilt));
    along=dot(p,away);
    incline=1./max(.432,dot(away,axis));
    float2 planar=float2(dot(p,across),dot(p,cross(across,away)));
    return float4(.5+planar,_WI_layers+id,w);
}
void WI_GVertex(){
    float3 foot=MODEL_MATRIX[3].xyz;
    float3 scale=float3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
    wig_east=MODEL_MATRIX[0].xyz/scale.x;
    wig_north=MODEL_MATRIX[2].xyz/scale.z;
    float3x3 basis=float3x3(wig_east,MODEL_MATRIX[1].xyz/scale.y,wig_north);
    float3 size=_WI_folio_half_size*scale;
    wig_hue=(_WI_giant>.5)?((float3)(1.)):INSTANCE_CUSTOM.rgb;

    float original_distance=length(((_WI_giant>.5)?WI_PlantAnchor():foot)-_WI_island_view);
    float life=_WI_radius>.0?1.-smoothstep(.697*_WI_radius,.979*_WI_radius,original_distance):1.;
    bool is_bed=false&&_WI_family<6.;
    float power=1.;
    if(is_bed){
        float2 q=foot.xz;
        foot.y=y_at(q)-.034;
        float r=_WI_family==3.?96.:(_WI_family==4.?44.:38.4);
        float3 mask=path_at(q);
        power=smoothstep(.02,.44,mask.r)*smoothstep(-.45,.39,mask.g);
        power*=smoothstep(.18,.77,mask.b)*smoothstep(-42.,-34.,foot.y);
        if(q.y< -75.&&abs(q.x)<38.||foot.y< -23.||length(q-LAKE)<88.){
            float grade=length(float2(y_at(q+float2(.63,.0))-y_at(q-float2(.63,.0)),y_at(q+float2(.0,.63))-y_at(q-float2(.0,.63))));
            power*=1.-smoothstep(.87,1.66,grade);
        }
        if(q.y<9.75&&q.y> -30.48&&q.x>-54.7&&q.x<59.||(q.y<27.01&&q.y> -30.48&&q.x< -13.7&&q.x> -44.1))power=.0;
        if(abs(q.x-209.)<23.1&&abs(q.y-68.)<23.1)power*=.19;
        if(_WI_family==5.){
            float3 wiGL_group=_WI_grove.SampleLevel(WI_trilinear_clamp_sampler,((q/1024.5+.5)*(2049./2052.)),0.).rgb;
            wig_hue*=lerp(float3(1.11,1.096,.931),float3(.581,.79,.88),wiGL_group.g)*(.747+.406*wiGL_group.b);
            foot.y-=smoothstep(.0,.13,wiGL_group.g)*.009;
        }
        power*=life;
        size.y*=max(.08,power);
        scale.y*=power;
    }
    if(_WI_family<2.&&UV.x< -1.){
        
        
        float3 stem=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
        if(_WI_family==1.&&UV.x< -2.15)stem.y+=max(.0,2.027-1.811*scale.y)*.87;
        if(!(_WI_giant>.5)&&VERTEX.y<1.271&&dot(foot.xz,foot.xz)>1.){
            stem.y+=(1.-smoothstep(-.024,1.16,VERTEX.y))*clamp(y_at(stem.xz)-foot.y,-2.36,1.53);
        }
        float h=stem.y-y_at(stem.xz);
        float r=length(stem-_WI_island_view);
        float3 axis=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
        wig_q0=float4(bloom_light(stem,axis,COLOR.rgb,wig_hue,.0,clamp(UV.y,.0,1.),_WI_family,h,r),1.);
        wig_q1=((float4)(.0));
        wig_q2=((float4)(.0));
        wig_at=stem;
        wig_vitality=-1.;
        wig_blend_weight=life*1.;
        wig_optic=((float3)(.0));
        wig_chord=((float3)(.0));
        wig_slope=((float3)(1.));
        wig_crown_centre=foot;
        POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(stem,1.));
        if(wig_blend_weight<.00001)POSITION=float4(.0,.0,-2.,1.);
    }else{
    if(_WI_family==1.)foot.y+=max(0.,2.027-1.811*scale.y)*.87;
    float3 centre=foot+WI_Mul(basis,(_WI_pivot*scale));
    float3 camera_local=(WI_Mul(transpose(basis),(CAMERA_POSITION_WORLD-centre)))/size;
    float3 direction=normalize(camera_local);
    float3 xaxis=normalize(float3(direction.z+.00001,0.,-direction.x));
    float3 yaxis=cross(direction,xaxis);
    float2 corner=UV*2.-1.;
    float3 arm=(corner.x*xaxis+corner.y*yaxis)*.5;
    float yaw=frac(atan2(direction.x,direction.z)*.1591549431+1.)*_WI_steps;
    float pitch=asin(clamp(direction.y,-1.,1.));
    float level=clamp(pitch/.63,-1.,1.)+sign(pitch)*max(.0,abs(pitch)-.63)/.940796327;
    float2 coarse=floor(float2(yaw,level));
    float2 fine=float2(yaw,level)-coarse;
    
    
    float high=max(fine.x,fine.y);
    float low=min(fine.x,fine.y);
    float2 mid=coarse+((fine.x>fine.y)?float2(1.,0.):float2(0.,1.));
    
    
    float perspective=true?clamp(.301/max(.01,length(camera_local)),.0,.147):.0;
    float3 wiGL_point=arm*(1.-perspective)+direction*(true?.177:.068);
    float x0,x1,x2,r0,r1,r2;
    wig_q0=capture(coarse.x,coarse.y,wiGL_point,1.-high,direction,x0,r0);
    wig_q1=capture(mid.x,mid.y,wiGL_point,high-low,direction,x1,r1);
    wig_q2=capture(coarse.x+1.,coarse.y+1.,wiGL_point,low,direction,x2,r2);
    wig_chord=float3(x0,x1,x2);
    wig_slope=float3(r0,r1,r2);
    wig_crown_centre=centre;
    wig_optic=WI_Mul(basis,(direction*size))*2.;
    wig_vitality=power;
    wig_at=centre+WI_Mul(basis,(arm*size))*2.;
    if(is_bed)wig_at.y+=y_at(wig_at.xz)-y_at(foot.xz);
    float distance0=length(centre-_WI_island_view);
    float wind=.0;
    if(true)wind=.061*max(.0,wig_at.y-foot.y-1.)*min(.171,2.41/max(.1,distance0))*sin(TIME*1.27+centre.x*.426+centre.z*.286);
    else if(is_bed)wind=power*smoothstep(.0,.41,wig_at.y-foot.y)*(.041+.035*sin(foot.z*.429+TIME*1.5))*sin(TIME*1.641+foot.x*.726+foot.z*.372)*(_WI_family==5.?.52:1.);
    wig_at.x+=wind;
    float dist=original_distance;
    wig_blend_weight=1.;
    if(!is_bed)wig_blend_weight*=life;
    POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_at,1.));
    
    
    float3 relief0=float3(_WI_frames.SampleLevel(WI_trilinear_clamp_sampler,wig_q0.xyz,4.).z,_WI_frames.SampleLevel(WI_trilinear_clamp_sampler,wig_q1.xyz,4.).z,_WI_frames.SampleLevel(WI_trilinear_clamp_sampler,wig_q2.xyz,4.).z);
    float3 weight0=float3(wig_q0.w,wig_q1.w,wig_q2.w);
    float3 local=.177+(relief0-.5-wig_chord)*wig_slope;
    float depth_offset=clamp(dot(local,weight0),-.3,.437);
    float cap=smoothstep(.035,.661,1.-dot(corner,corner));
    depth_offset*=cap;
    float4 repair=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_at+wig_optic*depth_offset,1.));
    POSITION.z=repair.z*(POSITION.w/max(.03,repair.w));
    if(power<.009||wig_blend_weight<.00001)POSITION=float4(0.,0.,-2.,1.);
    }
}
float3 decode(float2 o){
    float2 q=o*2.-1.;
    float3 n=float3(q.x,1.-abs(q.x)-abs(q.y),q.y);
    n.xz+=float2(n.x>=.0?-1.:1.,n.z>=.0?-1.:1.)*max(.0,-n.y);
    return normalize(n);
}

float _WI_PaperAddress;
void WI_GFragment(float2 paperOffset){
    float2 place_sample=FRAGCOORD.xy+paperOffset;
    
    if(_WI_family<2.&&wig_vitality<.0){
        if(inside_walk(wig_at))discard;
        if(wig_blend_weight<1.&&paper_screen(place_sample)>=wig_blend_weight)discard;
        float2 grain=float2(wig_at.x*.947+wig_at.z*.762,wig_at.y*.135);
        float4 hand=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,grain*.491);
        float strip=smoothstep(.27,.76,hand.a*.771+hand.r*.229);
        float gouge=smoothstep(.293,.567,_WI_brush_map.Sample(WI_trilinear_repeat_sampler,grain*float2(1.146,.443)+.037*hand.aa).a);
        float3 bark=wig_q0.rgb*lerp(float3(.631,.722,.762),float3(1.237,1.267,1.208),strip);
        bark*=.858+.263*gouge;
        float rind=smoothstep(.048,.281,hand.r+.31*hand.g-.191);
        bark*=lerp(float3(.949,1.061,1.044),float3(1.039,1.,.949),rind);
        ALBEDO=gate_tone(scenic_air(bark,wig_at,length(wig_at-_WI_island_view)),wig_at);
    }else{
    float4 a=_WI_crowns.Sample(WI_trilinear_clamp_sampler,wig_q0.xyz);
    float4 b=_WI_crowns.Sample(WI_trilinear_clamp_sampler,wig_q1.xyz);
    float4 c=_WI_crowns.Sample(WI_trilinear_clamp_sampler,wig_q2.xyz);
    float3 weight=float3(a.a*wig_q0.w,b.a*wig_q1.w,c.a*wig_q2.w);
    float cover=weight.x+weight.y+weight.z;
    float ramp=false?.224:.359;
    if(wig_blend_weight<1.&&paper_screen(place_sample)>=wig_blend_weight)discard;
    if(cover<ramp)discard;
    weight/=max(.0001,cover);
    float4 f0=_WI_frames.Sample(WI_trilinear_clamp_sampler,wig_q0.xyz);
    float4 f1=_WI_frames.Sample(WI_trilinear_clamp_sampler,wig_q1.xyz);
    float4 f2=_WI_frames.Sample(WI_trilinear_clamp_sampler,wig_q2.xyz);
    
    
    float3 heights=.177+(float3(f0.z,f1.z,f2.z)-.5-wig_chord)*wig_slope;
    float3 firm=weight*weight;
    firm/=max(.0001,firm.x+firm.y+firm.z);
    weight=lerp(weight,firm,.47);
    float z=clamp(dot(heights,weight),-.42,.48);
    float3 axis=lerp(decode(f0.xy)*weight.x+decode(f1.xy)*weight.y+decode(f2.xy)*weight.z,float3(.0,1.,.0),.071);
    float3 v=normalize(axis);
    float3 n=normalize(wig_east*v.x+wig_north*v.z+float3(0.,v.y,0.));
    float3 raw=(a.rgb*weight.x+b.rgb*weight.y+c.rgb*weight.z)*1.190476;
    float3 p=wig_at+wig_optic*z;
    if(_WI_family<2.&&inside_walk(p))discard;
    if(false&&floor_opening(p.xz))discard;
    float plant=dot(float3(f0.a,f1.a,f2.a),weight);
    float h=p.y-y_at(p.xz);
    float leaf=smoothstep(.096,.338,plant);
    float tip=sat((plant-.31)*1.449);
    float dist=length(_WI_island_view-p);
    float3 value=bloom_light(p,n,raw,wig_hue,leaf,tip,_WI_family,h,dist);
    
    float3 offset=wig_at-wig_crown_centre;
    float2 plane=float2(offset.x+.73*offset.z,offset.y+.34*offset.z);
    float4 groves=_WI_brush_map.Sample(WI_trilinear_repeat_sampler,plane*float2(.295,.379));
    float dab=smoothstep(.32,.674,.483*groves.r+.373*groves.a+.144*groves.b);
    float mantle=smoothstep(.25,.796,.42*tip+.368*dab+.201*max(.0,n.y));
    float3 bristle=lerp(float3(.849,.911,.959),float3(1.201,1.154,1.079),mantle);
    float3 wood=lerp(float3(.638,.749,.802),float3(.874,.893,.973),dab);
    value*=lerp(wood,bristle,leaf);
    float3 along=wig_at-_WI_island_view;
    float3 aim=_WI_island_view+along*(dist/max(.01,length(along)));
    value=scenic_air(value,aim,dist);
    ALBEDO=gate_tone(value,p);
    }
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float4 wig_q0:TEXCOORD2;
    float4 wig_q1:TEXCOORD3;
    float4 wig_q2:TEXCOORD4;
    nointerpolation float3 wig_hue:TEXCOORD5;
    nointerpolation float3 wig_east:TEXCOORD6;
    nointerpolation float3 wig_north:TEXCOORD7;
    float3 wig_at:TEXCOORD8;
    nointerpolation float3 wig_optic:TEXCOORD9;
    float3 wig_chord:TEXCOORD10;
    nointerpolation float3 wig_slope:TEXCOORD11;
    nointerpolation float3 wig_crown_centre:TEXCOORD12;
    nointerpolation float wig_vitality:TEXCOORD13;
    float wig_blend_weight:TEXCOORD14;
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
    WI_GVertex();
    o.wig_q0=wig_q0;
    o.wig_q1=wig_q1;
    o.wig_q2=wig_q2;
    o.wig_hue=wig_hue;
    o.wig_east=wig_east;
    o.wig_north=wig_north;
    o.wig_at=wig_at;
    o.wig_optic=wig_optic;
    o.wig_chord=wig_chord;
    o.wig_slope=wig_slope;
    o.wig_crown_centre=wig_crown_centre;
    o.wig_vitality=wig_vitality;
    o.wig_blend_weight=wig_blend_weight;
    WI_ReflectionWave(wig_at);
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
    wig_q0=incoming.wig_q0;
    wig_q1=incoming.wig_q1;
    wig_q2=incoming.wig_q2;
    wig_hue=incoming.wig_hue;
    wig_east=incoming.wig_east;
    wig_north=incoming.wig_north;
    wig_at=incoming.wig_at;
    wig_optic=incoming.wig_optic;
    wig_chord=incoming.wig_chord;
    wig_slope=incoming.wig_slope;
    wig_crown_centre=incoming.wig_crown_centre;
    wig_vitality=incoming.wig_vitality;
    wig_blend_weight=incoming.wig_blend_weight;
    #if defined(WI_WATER_RETURN)
    clip(wig_at.y-POOL+.024);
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
    ALBEDO=WI_LakeReturn(ALBEDO,wig_at);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
