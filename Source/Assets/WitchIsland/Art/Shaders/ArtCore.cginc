// Shared helpers. All field values are in the original right-handed metre space.
#ifndef WITCH_ISLAND_ART_CORE
#define WITCH_ISLAND_ART_CORE
#include "UnityCG.cginc"
float _WI_Night, _Udon_WI_Night;
float _WI_Ice, _Udon_WI_Ice;
float _WI_BathNight, _Udon_WI_BathNight, _WI_BathOverride, _Udon_WI_BathOverride;
float WI_GlobalNight(){ return saturate(max(_WI_Night, _Udon_WI_Night)); }
float WI_BathNight()
{
    float k=saturate(max(_WI_BathOverride,_Udon_WI_BathOverride));
    return saturate(lerp(WI_GlobalNight(),max(_WI_BathNight,_Udon_WI_BathNight),k));
}
float WI_GetNight(){
    #ifdef WI_BATH
        return WI_BathNight();
    #else
        return WI_GlobalNight();
    #endif
}
float WI_GetIce(){ return saturate(max(_WI_Ice, _Udon_WI_Ice)); }
#define rose_dusk WI_GetNight()
#define rose_evening WI_GetNight()
float _WI_ExternalTonemap;
float3 WI_Film(float3 original)
{
    float3 c=max(0.0,original);
    if(_WI_ExternalTonemap>.5)return c;
    // Linear film response used by House/floor.gd and Godot's tonemap.glsl.
    float3 x=c*1.008;
    const float w=5.08;
    const float white=(w*(.88*w+.06)+.002)/(w*(.88*w+.6)+.06)-1./30.;
    return max(0.0,((x*(.88*x+.06)+.002)/(x*(.88*x+.6)+.06)-1./30.)/white);
}
float WI_Mod(float x,float period){return x - period*floor(x/period);}
bool2 WI_Less(float2 x,float2 y){return x<y;}
bool2 WI_Greater(float2 x,float2 y){return x>y;}
int3 WI_Size3(Texture2DArray field){uint x,y,z;field.GetDimensions(x,y,z);return int3(x,y,z);}
int2 WI_Size2(Texture2D field){uint x,y;field.GetDimensions(x,y);return int2(x,y);}
SamplerState WI_trilinear_repeat_aniso4_sampler;
SamplerState WI_trilinear_clamp_aniso4_sampler;
SamplerState WI_trilinear_repeat_sampler;
SamplerState WI_trilinear_clamp_sampler;
SamplerState WI_linear_clamp_sampler;
SamplerState WI_linear_repeat_sampler;
SamplerState WI_point_clamp_sampler;
SamplerState WI_point_repeat_sampler;
#endif
