// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#ifndef WI_NATURE_INSTANCES
#define WI_NATURE_INSTANCES
#include "World.cginc"
#if defined(WI_COMPARE_FAMILIES)
float _WI_FamilyPass;
#endif
#if defined(WI_MINERAL)
float _WI_MineralCull, _WI_MineralPass;
#endif
Texture2D _WI_Roots;
#if defined(WI_TUFT_BENT) || defined(WI_TUFT_STRAIGHT)
static const float _WI_Seeded=1., _WI_Periodic=1.;
#elif defined(WI_FIXED_FAMILY)
static const float _WI_Seeded=1., _WI_Periodic=0.;
#else
#if defined(WI_STATIC_SHEET) || defined(WI_FROND) || defined(WI_FROND_FAR) || defined(WI_ESCARPMENT)
static const float _WI_Seeded=0.;
#else
float _WI_Seeded;
#endif
float _WI_Periodic;
#endif
float _VRChatMirrorMode;
float _WI_StandaloneLake;
float _WI_AuthoredAxes;
float WI_LakeCoverage(float3 eye)
{
    float span=distance(eye,float3(LAKE.x,POOL,LAKE.y));
    return (1.-smoothstep(96.,151.,span))*smoothstep(POOL+.02,POOL+.17,eye.y);
}
float3 WI_PlantAnchor()
{
    float3 xyz=WI_G(unity_ObjectToWorld._m03_m13_m23);
    #if defined(WI_WATER_RETURN)
    xyz.y=2.*POOL-xyz.y;
    #endif
    return xyz;
}
struct NatureInput
{
    float4 vertex:POSITION;
    float4 color:COLOR;
    float2 coords:TEXCOORD0;
    #if defined(WI_FROND) || defined(WI_ESCARPMENT)
    float3 endpoint:TEXCOORD1;
    float4 axis:TEXCOORD3;
    #else
    float4 axis:TEXCOORD1;
    #endif
    float2 slot:TEXCOORD2;
    #if defined(WI_TUFT_BENT)
    float4 goal:TEXCOORD3;
    #elif defined(WI_MINERAL) || defined(WI_ESCARPMENT)
    #if defined(WI_MINERAL)
    float3 endpoint:TEXCOORD3;
    #endif
    float4 pigment:TEXCOORD4;
    float4 axisEnd:TEXCOORD5;
    #elif defined(WI_FROND)
    float4 pigment:TEXCOORD4;
    float2 uvEnd:TEXCOORD5;
    float4 axisEnd:TEXCOORD6;
    #endif
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
bool WI_SetupRoot(NatureInput v,bool singleTree)
{
    WI_Matrices();
    VERTEX=WI_G(v.vertex.xyz);
    NORMAL=v.axis.xyz;
    COLOR=v.color*float4(1.25,1.25,1.25,1.);
    #if defined(WI_ESCARPMENT)
    UV=0.; // World-mapped stone.
    #else
    UV=v.coords;
    #endif
    INSTANCE_CUSTOM=float4(1.,1.,1.,1.);
    float3 anchor=WI_PlantAnchor();
    #if defined(WI_WATER_RETURN)
    #if defined(WI_FROND) || defined(WI_FROND_FAR)
    // These two layouts only occur in Windows scenes.
    bool enabled=WI_LakeCoverage(CAMERA_POSITION_WORLD)>0.;
    #else
    bool enabled=_VRChatMirrorMode<.5 && WI_GetIce()<.998 && CAMERA_POSITION_WORLD.y>=POOL-.08;
    if(_WI_StandaloneLake>.5)enabled=WI_LakeCoverage(CAMERA_POSITION_WORLD)>0.;
    #endif
    #else
    bool enabled=true;
    #endif
    // A manual camera can render twice in one frame. Only the two
    // compared variants must reject a submission left by the other pass.
    #if defined(WI_COMPARE_FAMILIES)
        #if defined(WI_FIXED_FAMILY)
        enabled=enabled && _WI_FamilyPass>=-.5;
        #else
        enabled=enabled && _WI_FamilyPass<=.5;
        #endif
    #endif
    #if defined(WI_MINERAL)
    // Cull Off is reserved for the original reflected/diagnostic view.
    // Prevent an earlier draw queued by the same camera from contributing.
    enabled=enabled && (_WI_MineralCull>1.5 ? _WI_MineralPass>=-.5 : _WI_MineralPass<=.5);
    #endif
    [branch] if(enabled && _WI_Seeded>.5)
    {
        // Each placement encodes two ten-bit integers in its scale mantissas.
        // This carries a persistent address through native GPU instancing and
        // ordinary renderers. No runtime property blocks or scripts are used.
        uint2 bits=(uint2)round((abs(float2(unity_ObjectToWorld._m00,unity_ObjectToWorld._m22))-1.)*65536.);
        uint head=bits.x+(bits.y<<10);
        uint slot=(uint)round(v.slot.x);
        int2 at=int2((head&1023u)*3u,head>>10);
        float4 tint=_WI_Roots.Load(int3(at+int2(2,0),0));
        // Mesh variants containing exactly one authored tree omit TEXCOORD2.
        // Some Unity backends substitute TEXCOORD0 for an absent UV stream.
        // Every vertex of a single-root tree must use the same slot.
        if(singleTree && tint.w<1.5)slot=0u;
        enabled=slot<uint(tint.w+.5);
        [branch] if(enabled)
        {
            uint id=head+slot;
            at=int2((id&1023u)*3u,id>>10);
            float4 root=_WI_Roots.Load(int3(at,0));
            float4 m=_WI_Roots.Load(int3(at+int2(1,0),0));
            if(slot>0)tint=_WI_Roots.Load(int3(at+int2(2,0),0));
            float3 foot=root.xyz;
            if(_WI_Periodic>.5)foot.xz+=anchor.xz;
            float3 u=float3(m.x,0.,m.z),h=float3(0.,root.w,0.),w=float3(m.y,0.,m.w);
            MODEL_MATRIX=float4x4(float4(u,0.),float4(h,0.),float4(w,0.),float4(foot,1.));
            // Godot 4.8 Forward+ composes each MultiMesh basis *after*
            // the parent normal transform. These parents have unit scale.
            // Replacing the authored axes by inverse-transpose axes loses
            // especially the sunlit rims of vertically stretched reefs.
            [branch] if(_WI_AuthoredAxes>.5)
                MODEL_NORMAL_MATRIX=float3x3(u,h,w);
            else
                MODEL_NORMAL_MATRIX=float3x3(u/max(1e-6,dot(u,u)),h/max(1e-6,dot(h,h)),w/max(1e-6,dot(w,w)));
            INSTANCE_CUSTOM=float4(tint.rgb,1.);
        }
    }
    else
    {
        VERTEX+=anchor;
        MODEL_MATRIX=float4x4(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1);
        MODEL_NORMAL_MATRIX=float3x3(1,0,0,0,1,0,0,0,1);
    }
    #if defined(WI_WATER_RETURN)
    float4x4 mirrorY=float4x4(1,0,0,0,0,-1,0,0,0,0,1,0,0,2.*POOL,0,1);
    VIEW_MATRIX=mul(mirrorY,VIEW_MATRIX);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    return enabled;
}

#if defined(WI_WATER_RETURN)
#include "LakeTint.cginc"
// With a stencil reflection the water contribution is blended by the GPU.
// Apply the original lake's per-channel depth response to returned light
// here, before that blend. CAMERA_POSITION_WORLD is already reflected.
float3 WI_LakeReturn(float3 light,float3 p)
{
    float3 result=max(0.,light);
    [branch] if(_WI_PoolRelay<=.5){
        float3 ray=p-CAMERA_POSITION_WORLD;
        float hit=saturate((POOL-CAMERA_POSITION_WORLD.y)/max(.001,ray.y));
        float2 q=CAMERA_POSITION_WORLD.xz+hit*ray.xz;
        float layer=max(.0,POOL-y_at(q));
        float view2=ray.y*ray.y/max(.001,dot(ray,ray));
        result=WI_LakeTint(light,layer,view2,_WI_StandaloneLake>.5?WI_GetIce():0.);
    }
    return result;
}
#endif
void WI_ReflectionWave(float3 p)
{
    #if defined(WI_WATER_RETURN) && !defined(WI_FROND) && !defined(WI_FROND_FAR)
    float3 eye=WI_G(_WorldSpaceCameraPos);
    float rise=max(.02,p.y-POOL);
    float2 hit=lerp(eye.xz,p.xz,saturate((eye.y-POOL)/max(.01,eye.y-POOL+rise)));
    float wave=.61*sin(hit.y*7.31+hit.x*1.76+_Time.y*1.84)+.39*sin(hit.y*4.67-hit.x*8.4-_Time.y*1.72);
    // The Windows composite already advects the reflected pixels. Keep
    // geometry coherent across patch edges, especially on the solid ice.
    if(_WI_StandaloneLake<.5)POSITION.y+=.18*wave*smoothstep(.05,.7,rise)*_ProjectionParams.x;
    #endif
}
#endif
