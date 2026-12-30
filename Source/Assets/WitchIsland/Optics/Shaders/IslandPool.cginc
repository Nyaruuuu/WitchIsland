// Standalone lake pigment. At this point the colour attachment still holds
// only the reflected scene. The water depth is already in _WI_PoolMetres.
// Keep the bed, ice cracks, wind strokes and swimming visitor outside the warp.
#ifndef WI_OPTICS_POOL_INCLUDED
#define WI_OPTICS_POOL_INCLUDED
Texture2D<float4> _WI_PoolMirror;
Texture2D<float> _WI_PoolMetres;
float4 _WI_PoolSize;  // dimensions and reciprocal dimensions
float4 _WI_PoolPlane; // world ray.y per pixel, bias and eye height above the lake

float WI_PoolSupport(float2 uv)
{
    int2 p=clamp(int2(floor(uv*_WI_PoolSize.xy-.5)),0,int2(_WI_PoolSize.xy)-2);
    float4 z=float4(_WI_PoolMetres.Load(int3(p,0)),_WI_PoolMetres.Load(int3(p+int2(1,0),0)),
                    _WI_PoolMetres.Load(int3(p+int2(0,1),0)),_WI_PoolMetres.Load(int3(p+1,0)));
    float y=dot(float2(p)+.5,_WI_PoolPlane.xy)+_WI_PoolPlane.z;
    float4 ray=y+float4(0.,_WI_PoolPlane.x,_WI_PoolPlane.y,_WI_PoolPlane.x+_WI_PoolPlane.y);
    float4 gap=abs(_WI_PoolPlane.w+z*ray)/(.0016+.000075*z);
    float worst=max(max(gap.x,gap.y),max(gap.z,gap.w));
    return 1.-smoothstep(1.,2.,worst);
}

float3 WI_PoolSample(float2 pixel,float2 tn,float bank,float frozen)
{
    // Godot flips the mirror camera's X. In this existing stencil reflection
    // X is already mirrored and the linear HDR camera stores the bottom row
    // at v=0, so both source offsets need the opposite sign.
    float2 uv=pixel*_WI_PoolSize.zw;
    float2 ripple=tn*float2(.034,.068)*(1.-.941*frozen)*(.43+.57*bank);
    float2 target=clamp(uv-ripple,.002,.998);
    float edge=min(min(target.x,target.y),min(1.-target.x,1.-target.y));
    float valid=WI_PoolSupport(target)*smoothstep(.002,.008,edge);
    float3 stable=_WI_PoolMirror.Load(int3(int2(pixel),0)).rgb;
    float3 shifted=_WI_PoolMirror.SampleLevel(WI_linear_clamp_sampler,target,0.).rgb;
    // The reference lake SubViewport disables glow. water.gdshader squares
    // its non-sRGB-sampler display values before applying the lake tint.
    float3 x=clamp(lerp(stable,shifted,valid)*1.008,0.,65000.);
    const float w=5.08;
    const float white=(w*(.88*w+.06)+.002)/(w*(.88*w+.6)+.06)-1./30.;
    float3 film=max(0.,((x*(.88*x+.06)+.002)/(x*(.88*x+.6)+.06)-1./30.)/white);
    float3 c=lerp(film*12.92,1.055*pow(film,1./2.4)-.055,step(.0031308,film));
    c=lerp(.5,c,1.008);
    c=saturate(lerp(dot(c,1./3.),c,1.002));
    return c*c*float3(.931,1.077,.984);
}
#endif
