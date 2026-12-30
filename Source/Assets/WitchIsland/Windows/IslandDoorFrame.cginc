#ifndef WI_HINGED_SURFACE
#define WI_HINGED_SURFACE
// Position and normal used to sample oxidation, strokes, cracks and
// triplanar detail. The real position still drives lighting, shadows,
// reflection lookup, scene depth, parallax and eye direction.
float4 _WI_LeafRotation,_WI_LeafPivot;
static float3 WI_LeafDelta;
float3 WI_LeafInverse(float3 v){
    float3 q=_WI_LeafRotation.xyz,t=2.*cross(q,v);
    return v+cross(q,t)-_WI_LeafRotation.w*t;
}
float3 WI_LeafForward(float3 v){
    float3 q=_WI_LeafRotation.xyz,t=2.*cross(q,v);
    return v+cross(q,t)+_WI_LeafRotation.w*t;
}
void WI_SkinAt(float3 p){
    float3 d=p-_WI_LeafPivot.xyz;
    WI_LeafDelta=WI_LeafInverse(d)-d;
}
RPSurface WI_LeafSurface(float3 base,float3 p,float3 n,int materialId){
    RPSurface layer=rp_surface(base,p+WI_LeafDelta,WI_LeafInverse(n),materialId);
    layer.normal=WI_LeafForward(layer.normal);
    return layer;
}
RPSurface WI_LeafSubstrate(float3 base,float3 p,float3 n,int materialId,bool grain){
    RPSurface layer=rp_substrate(base,p+WI_LeafDelta,WI_LeafInverse(n),materialId,grain);
    layer.normal=WI_LeafForward(layer.normal);
    return layer;
}
#endif
