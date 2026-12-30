// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Assets/WitchIsland/Art/Shaders/ArtCore.cginc"

float _WI_PoolClip;
// With depth clamping, the crossing point at exactly zero eye height
// would still project both triangles into one line. Keep a millimetre
// of separation on that side, identical for stencil and liquid passes.
float WI_PoolLevel(float y)
{
    float level=y;
    float h=_WorldSpaceCameraPos.y-y;
    if(_WI_PoolClip<.5&&abs(h)<.001)
        level=_WorldSpaceCameraPos.y+(h<0.?.001:-.001);
    return level;
}

struct NatureInput
{
    float4 vertex:POSITION;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float3 p:TEXCOORD0;
    UNITY_VERTEX_OUTPUT_STEREO
};
NatureOutput NatureVert(NatureInput source)
{
    NatureOutput o;
    UNITY_SETUP_INSTANCE_ID(source);
    UNITY_INITIALIZE_OUTPUT(NatureOutput,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    o.p=mul(unity_ObjectToWorld,source.vertex).xyz;
    o.p.y=WI_PoolLevel(o.p.y);
    o.svpos=UnityWorldToClipPos(o.p);
    return o;
}
float4 NatureFrag(NatureOutput i):SV_Target
{
    return 0.;
}
float4 NatureClear(NatureOutput i,out float depth:SV_Depth):SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    #if defined(UNITY_REVERSED_Z)
    depth=0.;
    #else
    depth=1.;
    #endif
    float3 ray=normalize(i.p-_WorldSpaceCameraPos);
    ray.y=-ray.y;
    float3 sky=lerp(float3(.663,.879,1.062),float3(.086,.359,1.08),saturate(ray.y*2.16));
    sky+=float3(.96,.928,.778)*pow(saturate(dot(ray,normalize(float3(-.544,.919,-.488)))),28.);
    sky=lerp(sky,float3(.019,.06,.154),WI_GetNight());
    return float4(WI_Film(sky),1.);
}
