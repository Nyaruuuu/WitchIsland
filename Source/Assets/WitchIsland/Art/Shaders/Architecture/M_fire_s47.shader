// Built from House/M/Materials/fire.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/M_fire_s47"
{
    Properties
    {
        [NoScaleOffset] _WI_ash ("ash", 2D) = "white" {}
        _WI_variant ("variant", Float) = 0
        _WI_night ("night", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="Geometry" "RenderType"="Opaque" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Off
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_ash;
float _WI_variant;
float _WI_night;
float _WI_AfterDark,_WI_HasAfterDark;




void WI_GVertex(){
    if(((int)_WI_variant)==1){
        if((max(_WI_night,WI_GetNight()))<=.0001){VERTEX=float3(0.,-6.,0.);}
        else{VERTEX.x+=.003*sin(TIME*9.1+VERTEX.z*5.+VERTEX.y*28.);VERTEX.z+=.002*cos(TIME*7.7+VERTEX.x);}
    }
}
void WI_GFragment(){
    float3 b=COLOR.rgb;
    if(((int)_WI_variant)==0){
        float2 p=float2(UV.x,1.-UV.y);
        float str=clamp(1.-abs(p.x-.5)*1.129,0.,1.);
        float h=p.y;
        p.x+=.009*sin(TIME*4.796+h*12.5);
        float3 n=_WI_ash.Sample(WI_trilinear_repeat_sampler,p*float2(.57,.129)-float2(0.,TIME*.081)).rgb;
        float3 n2=_WI_ash.Sample(WI_trilinear_repeat_sampler,p*float2(.931,.268)+float2(n.r*.054,-TIME*.136)).rgb;
        float curl=sin(26.*p.x+.96*n2.r+.962*h+TIME*.733);
        float heat=(.984-h*.811)*.763+.372*n2.r+.148*n.g+.112*curl-.389;
        heat=clamp(heat*str,0.,1.);
        b=lerp(float3(.274,.032,.002),float3(1.13,.147,.012),smoothstep(.07,.26,heat));
        b+=float3(1.343,.436,.016)*smoothstep(.232,.368,heat);
        b+=float3(1.41,.891,.112)*smoothstep(.476,.558,heat);
        b*=.409+.224*n2.b;
    }else if(((int)_WI_variant)==1){
        b*=float3(5.14,2.991,1.381)*(max(_WI_night,WI_GetNight()));
    }else{
        b*=1.092+.147*sin(TIME*3.11);
    }
    ALBEDO=b;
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
    o.clipPos=WI_Mul(PROJECTION_MATRIX,float4(o.viewPos,1));
    o.fields=float4(UV,UV2); o.tint=COLOR;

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
    

    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
