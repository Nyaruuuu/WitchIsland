// Built offline for the standalone Unity D3D11 player.
// t0 is always a private copy. No loads from a writable depth attachment.
#ifdef MULTISAMPLE
Texture2DMS<float> depth : register(t0);
#else
Texture2D<float> depth : register(t0);
#endif
RWTexture2D<float> metres : register(u0);
cbuffer Projection : register(b0) { float scale; float offset; float2 padding; }

[numthreads(8,8,1)]
void Linearize(uint3 id : SV_DispatchThreadID)
{
    uint width, height;
    #ifdef MULTISAMPLE
    uint samples;
    depth.GetDimensions(width,height,samples);
    #else
    depth.GetDimensions(width,height);
    #endif
    if (id.x >= width || id.y >= height) return;
    #ifdef MULTISAMPLE
    float z = depth.Load(id.xy,0);
    [loop] for (uint i=1;i<samples;++i)
    {
        float other = depth.Load(id.xy,i);
        z = scale>0 ? max(z,other) : min(z,other);
    }
    #else
    float z = depth.Load(int3(id.xy,0));
    #endif
    metres[id.xy] = rcp(max(.00002,z*scale+offset));
}

