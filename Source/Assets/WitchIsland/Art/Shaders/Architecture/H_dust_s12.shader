// Built from House/H/Materials/dust.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/H_dust_s12"
{
    Properties
    {
        _WI_night ("night", Float) = 0.0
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
#include "../Coordinates.cginc"
float _WI_night;
float _WI_AfterDark,_WI_HasAfterDark;

static float wig_lightness;
static float wig_definition;


void WI_GVertex(){
    float seed=INSTANCE_CUSTOM.x;
    float age=INSTANCE_CUSTOM.y;
    float s=seed*137.84;
    float t=TIME*(.264+seed*.285)+s;
    float3 q=MODEL_MATRIX[3].xyz+float3(.169*sin(t*1.396),.131*cos(t*.554),.095*cos(t*1.088));
    float dist=distance(q,CAMERA_POSITION_WORLD);
    wig_definition=smoothstep(.421,1.63,dist)*(1.-smoothstep(7.164,11.433,dist));
    
    float throw_x=max(0.,6.555-q.x);
    float3 a=float3(q.x-2.786,q.y+.47962*throw_x-2.34,q.z+.56019*throw_x-4.948);
    float near_spill=exp(-dot(a*a,float3(.041,.472,.36)));
    float near_lamp=exp(-dot((q-float3(-2.635,3.108,-1.573))*(q-float3(-2.635,3.108,-1.573)),float3(.334,.542,.333)));
    float soft=.628+.372*sin(t*3.43+s);
    wig_lightness=((.018+.165*near_spill)*(1.-.974*(max(_WI_night,WI_GetNight())))+.065*near_lamp)*soft*(.236+.764*seed)*smoothstep(.217,.718,dist)*(1.-smoothstep(8.2,14.1,dist));
    float defocus=(1.-wig_definition)*.052+.009+age*age*.031;
    float3 camera=(WI_Mul(VIEW_MATRIX,float4(q,1.))).xyz;
    POSITION=WI_Mul(PROJECTION_MATRIX,float4(camera+float3(VERTEX.xy*defocus,0.),1.));
}
void WI_GFragment(){
    float2 p=(UV-.5)*2.;
    float fall=exp(-dot(p,p)*(3.6+2.2*wig_definition));
    ALBEDO=float3(.999,.866,.722);
    ALPHA=wig_lightness*fall*(1.-smoothstep(.7,1.,dot(p,p)));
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
    float f0:TEXCOORD5;
    float f1:TEXCOORD6;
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
    MODEL_MATRIX[3]=WI_Mul(MODEL_MATRIX,float4(i.customA.xyz,1)); MODELVIEW_MATRIX=mul(MODEL_MATRIX,VIEW_MATRIX);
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
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_lightness;
    o.f1=wig_definition;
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
    
    wig_lightness=i.f0;
    wig_definition=i.f1;
    WI_GFragment();
    
    float3 finalColour=max(0.0,(ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
