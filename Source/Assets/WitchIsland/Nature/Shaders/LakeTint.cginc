// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#ifndef WI_LAKE_TINT
#define WI_LAKE_TINT
// 0 is the self-contained stencil blend. 1 retains raw scene light and
// writes the water plane's depth. 2 resolves that light on the same mesh.
float _WI_PoolRelay;
float3 WI_LakeTint(float3 light,float layer,float view2,float ice)
{
    float path=layer*rsqrt(.417+.583*view2);
    float hollow=smoothstep(.411,3.74,path);
    float deep=smoothstep(1.,6.,layer);
    float3 tint=float3(.931,1.077,.984);
    tint*=lerp(float3(.968,1.053,.943),float3(.621,.956,1.11),hollow);
    tint*=lerp(1.,float3(.663,.839,.931),.82*deep);
    // The source mirror captured a film-compressed viewport. Limit only
    // its bright shafts of light while keeping dark foliage legible.
    tint=lerp(tint,float3(.931,1.077,.984),ice);
    return max(0.,light)*tint/(1.+.53*max(.0,light-.34));
}
#endif
