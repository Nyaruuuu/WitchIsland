// Built from House/M/Materials/diffusion.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/M_diffusion_s50"
{
    Properties
    {
        _WI_source ("source", Float) = 0
        _WI_night ("night", Float) = 0.0
        _WI_opening ("opening", Float) = 1.0
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Off
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha One
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#define WI_ART_DEPTH
#include "../Coordinates.cginc"
// Integrate this existing soft source over the visible part of its depth.
// Keep perspective, UV, tint, facing, night and distance response intact.
static const float WI_ClinicHalfDepth = .72;
float _WI_source;
float _WI_night;
float _WI_opening;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_strength;


static const float4x4 to_level=float4x4(float4(0.0000000000,0.,-1.0000000000,0.),float4(0.,1.,0.,0.),float4(1.0000000000,0.,0.0000000000,0.),float4(-43.3820000000,0.,-12.9230000000,1.));
static const float4x4 to_room=float4x4(float4(0.0000000000,0.,1.0000000000,0.),float4(0.,1.,0.,0.),float4(-1.0000000000,0.,0.0000000000,0.),float4(-12.9230000000,0.,43.3820000000,1.));

void WI_GVertex(){
    float3 p=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
    float d=length(p);
    wig_strength=smoothstep(.267,((int)_WI_source)==0?2.368:1.056,d);
    float3 delta=((WI_Mul(to_room,float4(CAMERA_POSITION_WORLD,1.))).xyz)-(WI_Mul(to_room,MODEL_MATRIX))[3].xyz;
    float3 facing=normalize(delta);
    if(((int)_WI_source)==0){
        wig_strength*=smoothstep(.09,.737,dot(facing,float3(.7071,-.7071,0.)));
    }else if(((int)_WI_source)==1){
        wig_strength*=smoothstep(.1,.699,-facing.x);
    }else{
        wig_strength*=smoothstep(.17,.753,facing.z);
    }
    p+=normalize(-p)*.028;
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(p+float3(VERTEX.xy,0.),1.));
}
void WI_GFragment(){
    float2 q=(UV-.5)*2.;
    float e=dot(q,q);
    float3 glow;
    float opacity;
    if(((int)_WI_source)==0){
        glow=float3(.207,.482,1.);
        opacity=(.181*exp(-e*6.941)+.068*exp(-e*3.54))*(1.-.801*(max(_WI_night,WI_GetNight())));
    }else if(((int)_WI_source)==1){
        glow=float3(1.,.322,.031);
        opacity=(.203*exp(-e*11.291)+.044*exp(-e*5.907))*(.948+.074*sin(TIME*6.846));
    }else{
        glow=float3(.327,.584,1.);
        opacity=(.013*exp(-e*3.74)+.036*exp(-e*6.596))*(1.-.861*(max(_WI_night,WI_GetNight())))*(WI_HasRoomPose()?_WI_RoomPose.y:_WI_opening);
    }
    ALBEDO=glow;
    ALPHA=wig_strength*opacity*(1.-smoothstep(.742,.985,e));
}


struct WI_VIn
{
    float4 p : POSITION;
    float3 n : NORMAL;
    float4 tint : COLOR;
    float2 uv : TEXCOORD0;
    float2 baked : TEXCOORD1;
    float4 customA : TEXCOORD2;
    float4 customB : TEXCOORD3;
    float4 customC : TEXCOORD4;
    float4 instanced : TEXCOORD5;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct WI_Interpolators
{
    float3 src : TEXCOORD0;
    float3 viewPos : TEXCOORD1;
    float3 viewN : TEXCOORD2;
    float4 fields : TEXCOORD3;
    float4 tint : TEXCOORD4;
    float f0:TEXCOORD5; float sourceEye:TEXCOORD6;
    float4 clipPos : SV_POSITION;
    UNITY_VERTEX_OUTPUT_STEREO
};
WI_Interpolators WI_Vert(WI_VIn i)
{
    WI_Interpolators o;
    UNITY_SETUP_INSTANCE_ID(i);
    UNITY_INITIALIZE_OUTPUT(WI_Interpolators,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    WI_Matrices();
    
    VERTEX=WI_G(i.p.xyz);
    NORMAL=WI_G(i.n);
    COLOR=i.tint; UV=i.uv; UV2=i.baked;
    CUSTOM0=i.customA; CUSTOM1=i.customB; CUSTOM2=i.customC;
    INSTANCE_CUSTOM=i.instanced;
    
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=POSITION;
    // The original camera-facing quad is projected at its true centre.
    // Test the front boundary against hardware depth, without moving XY/W.
    // A missing depth capture or another light source uses the old test.
    o.sourceEye=0.;
    if(((int)_WI_source)==0 && _WI_ArtDepthMode>.5 && POSITION.w>_ProjectionParams.y) {
        o.sourceEye=POSITION.w;
        float front=max(_ProjectionParams.y,POSITION.w-WI_ClinicHalfDepth);
        float4 edge=WI_Mul(PROJECTION_MATRIX,float4(0.,0.,-front,1.));
        o.clipPos.z=edge.z*(POSITION.w/edge.w);
    }
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_strength;
    return o;
}
float4 WI_Frag(WI_Interpolators i,bool facing:SV_IsFrontFace) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    WI_Matrices();
    VERTEX=i.viewPos;
    NORMAL=normalize(i.viewN);
    VIEW=normalize(-i.viewPos);
    UV=i.fields.xy; UV2=i.fields.zw; COLOR=i.tint;
    FRONT_FACING=facing;
    FRAGCOORD=i.clipPos;
    SCREEN_UV=i.clipPos.xy/_ScreenParams.xy;
    ALBEDO=1; ALPHA=1; EMISSION=0; SPECULAR=.5; ROUGHNESS=1; METALLIC=0;
    AO=1; AO_LIGHT_AFFECT=0; DIFFUSE_LIGHT=0; SPECULAR_LIGHT=0;
    FOG=0; IRRADIANCE=0;
    
    wig_strength=i.f0;
    if(i.sourceEye>0.) {
        uint w,h;
        _WI_ArtDepth.GetDimensions(w,h);
        int2 pixel=int2(FRAGCOORD.xy);
        if(_WI_ArtDepthMode>1.5)pixel.y=(int)h-1-pixel.y;
        float surfaceEye=_WI_ArtDepth.Load(int3(pixel,0));
        float available=surfaceEye-i.sourceEye;
        // A smooth density integral reaches zero before the hardware cut.
        wig_strength*=surfaceEye>0. ? smoothstep(-WI_ClinicHalfDepth,WI_ClinicHalfDepth,available) : 0.;
    }
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
