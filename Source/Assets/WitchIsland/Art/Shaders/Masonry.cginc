#ifndef WITCH_ISLAND_MASONRY
#define WITCH_ISLAND_MASONRY
// Windows-only compact facade charts. The stage is one-based so renderers
// without a compact chart keep the source program's original vertex inputs.
Texture2D<float4> _WI_SpanArchive;
float _WI_span_stage;
static float WI_SpanBlend;
void WI_PageTargets(float key)
{
    WI_SpanBlend=_WI_span_mix;
    [branch] if(_WI_span_stage>.5 && _WI_span_mix>0.)
    {
        uint code=(uint)key;
        // Each removed vertex has exactly one endpoint. Earlier levels
        // reuse it without motion, and later levels never reference it.
        [branch] if((code>>22)==(uint)_WI_span_stage)
        {
            uint slot=code&0x3fffffu;
            int3 address=int3((slot&1023u)<<1,slot>>10,0);
            float4 p=_WI_SpanArchive.Load(address);
            float4 data=_WI_SpanArchive.Load(address+int3(1,0,0));
            uint r=(uint)p.w;
            uint2 n=(uint2)data.zw;
            CUSTOM0=float4(p.xyz,1);
            CUSTOM1=float4(float2(n&65535u)*(2./65535.)-1.,data.xy);
            CUSTOM2=float4(r&255u,r>>8,n>>16)*(1./255.);
        }
        else WI_SpanBlend=0.;
    }
}
#endif
