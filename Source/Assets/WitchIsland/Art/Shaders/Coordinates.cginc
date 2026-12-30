// Godot's level space is right-handed (+Z south). Mesh positions, normals and
// triangle orientation were mirrored once by the importer. UV and colour data
// are untouched. Matrix subscripts retain their authored column convention.
#ifndef WITCH_ISLAND_COORDINATES
#define WITCH_ISLAND_COORDINATES
#include "ArtCore.cginc"
static float4x4 MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX;
static float4x4 PROJECTION_MATRIX, INV_PROJECTION_MATRIX, MODELVIEW_MATRIX;
static float3x3 MODEL_NORMAL_MATRIX;
static float3 VERTEX, NORMAL, VIEW, CAMERA_POSITION_WORLD;
static float4 COLOR, CUSTOM0, CUSTOM1, CUSTOM2, INSTANCE_CUSTOM, POSITION, FRAGCOORD;
static float2 UV, UV2, SCREEN_UV;
static bool FRONT_FACING, LIGHT_IS_DIRECTIONAL;
static float3 ALBEDO, EMISSION, LIGHT, LIGHT_COLOR, DIFFUSE_LIGHT, SPECULAR_LIGHT;
static float SPECULAR_AMOUNT, ATTENUATION, ALPHA, ALPHA_SCISSOR_THRESHOLD, AO, AO_LIGHT_AFFECT;
static float ROUGHNESS, METALLIC, SPECULAR;
static float4 FOG, IRRADIANCE;
static float TIME;
float4 _WI_Feet, _Udon_WI_Feet;
// Windows supplies the service and balcony openings and the raw furnace
// hinge phase. A separate readiness bit keeps uninitialized cameras valid.
float4 _WI_RoomPose;
bool WI_HasRoomPose(){return _WI_ExternalTonemap>.5 && _WI_RoomPose.w>.5;}
float4 WI_Mul(float4x4 a,float4 v){return mul(v,a);}
float3 WI_Mul(float3x3 a,float3 v){return mul(v,a);}
float4x4 WI_Mul(float4x4 a,float4x4 b){return mul(b,a);}
float3x3 WI_Mul(float3x3 a,float3x3 b){return mul(b,a);}
float3 WI_G(float3 p){return p*float3(1,1,-1);}
float4 WI_Contact()
{
    float4 c=_Udon_WI_Feet.w>.5?_Udon_WI_Feet:_WI_Feet;
    return float4(WI_G(c.xyz),c.w);
}
void WI_Matrices()
{
    const float4x4 convertZ=float4x4(1,0,0,0, 0,1,0,0, 0,0,-1,0, 0,0,0,1);
    MODEL_MATRIX=transpose(mul(convertZ,mul(unity_ObjectToWorld,convertZ)));
    MODEL_NORMAL_MATRIX=(float3x3)mul(convertZ,mul(unity_WorldToObject,convertZ));
    VIEW_MATRIX=transpose(mul(UNITY_MATRIX_V,convertZ));
    INV_VIEW_MATRIX=transpose(mul(convertZ,UNITY_MATRIX_I_V));
    MODELVIEW_MATRIX=mul(MODEL_MATRIX,VIEW_MATRIX);
    PROJECTION_MATRIX=transpose(UNITY_MATRIX_P);
    INV_PROJECTION_MATRIX=transpose(unity_CameraInvProjection);
    CAMERA_POSITION_WORLD=WI_G(_WorldSpaceCameraPos.xyz);
    TIME=_Time.y;
}
#ifdef WI_ART_DEPTH
UNITY_DECLARE_DEPTH_TEXTURE(_CameraDepthTexture);
Texture2D<float> _WI_ArtDepth;
float _WI_ArtDepthMode;
float4 WI_ArtPoint(float2 q)
{
    // The standalone camera captures the depth of the actual opaque surfaces
    // before drawing these shafts. It does not render a ShadowCaster prepass.
    float4 positionVS=float4(0.,0.,0.,1.);
    if(_WI_ExternalTonemap>.5)
    {
        clip(_WI_ArtDepthMode-.5);
        uint width,height;
        _WI_ArtDepth.GetDimensions(width,height);
        int2 pixel=int2(FRAGCOORD.xy);
        if(_WI_ArtDepthMode>1.5)pixel.y=(int)height-1-pixel.y;
        float eye=_WI_ArtDepth.Load(int3(pixel,0));
        // Never project an additive light through walls on a missing capture.
        clip(eye>0. && eye<1.e6?1.:-1.);
        positionVS.xyz=-VIEW*(eye/max(.00001,abs(VIEW.z)));
    }
    else
    {
        float depth=SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture,UnityStereoTransformScreenSpaceTex(q));
        positionVS=WI_Mul(INV_PROJECTION_MATRIX,float4(q*2.-1.,depth,1.));
    }
    return positionVS;
}
#endif
#endif
