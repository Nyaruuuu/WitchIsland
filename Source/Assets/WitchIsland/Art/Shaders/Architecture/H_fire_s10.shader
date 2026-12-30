// Built from House/H/Materials/fire.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/H_fire_s10"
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

static float3 wig_point;


void WI_GVertex(){
    wig_point=float3(-VERTEX.z-11.271,VERTEX.y,VERTEX.x+6.213);
    if(((int)_WI_variant)==1){
        float d=clamp((VERTEX.y-.22)*1.39,0.,1.);
        float t=VERTEX.z*29.+VERTEX.x*8.9;
        VERTEX.z+=d*(.036*sin(TIME*6.453+t)+.015*sin(TIME*12.13+VERTEX.y*7.));
        VERTEX.y+=d*(.069*sin(TIME*5.12+t)+.022*cos(TIME*12.371-t*.536));
    }
    if(((int)_WI_variant)==3){
        VERTEX.x+=.003*sin(TIME*9.1+VERTEX.z*5.+VERTEX.y*28.);
        VERTEX.z+=.002*cos(TIME*7.7+VERTEX.x);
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
        b*=.613+.286*n2.b;
    }else if(((int)_WI_variant)==1){
        float rise=wig_point.y-.227;
        float2 q=float2(wig_point.x*.561+wig_point.z*.424,wig_point.y*.403);
        float3 color=_WI_ash.SampleLevel(WI_trilinear_repeat_sampler,q*.622-float2(0.,TIME*.197),3.1).rgb;
        float3 split=_WI_ash.SampleLevel(WI_trilinear_repeat_sampler,q*float2(.371,.459)-float2(.5,TIME*.181),4.1).rgb;
        float depth=abs(wig_point.x+.061*sin(TIME*5.13+wig_point.y*11.22));
        float span=.469*depth;
        float turb=color.r*.542+split.b*.727+.056*sin(wig_point.x*29.+wig_point.z*11.+TIME*6.);
        float v=clamp(turb+.153-rise*.778-span,.0,1.);
        if(v<.132 && wig_point.y>.517)discard;
        b=lerp(float3(.463,.017,.001),float3(1.303,.153,.004),smoothstep(.098,.432,v));
        b+=float3(1.881,.912,.042)*smoothstep(.493,.803,v);
        b*=(.664+.317*color.g)*(1.-.364*smoothstep(.199,.479,depth));
    }else if(((int)_WI_variant)==2){
        float3 c=_WI_ash.Sample(WI_trilinear_repeat_sampler,wig_point.xz*.773).rgb;
        float patchy=smoothstep(.339,.7,c.r*.548+c.g*.427+.087*sin(TIME*2.1+wig_point.x*13.21));
        b*=1.177+.244*sin(TIME*4.31+wig_point.x*8.687);
        b*=.116+.722*patchy;
        if(wig_point.y>.2176)b+=float3(.811,.171,.012)*patchy;
    }else if(((int)_WI_variant)==3){
        b*=float3(6.14,5.652,3.232);
    }else{
        b*=float3(2.89,2.266,1.826)*(.923+.063*dot(VIEW,NORMAL));
    }
    if(((int)_WI_variant)<=2)b*=float3(.594,.497,.432);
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
    float3 f0:TEXCOORD5;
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
    o.f0=wig_point;
    return o;
}
float4 WI_Frag(WI_Interpolators i,bool facing:SV_IsFrontFace) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    WI_Matrices();
    VERTEX=i.viewPos;
    NORMAL=normalize(i.viewN)*(!facing && _WI_ExternalTonemap>.5?-1.:1.);
    VIEW=normalize(-i.viewPos);
    UV=i.fields.xy; UV2=i.fields.zw; COLOR=i.tint;
    FRONT_FACING=facing;
    FRAGCOORD=i.clipPos;
    SCREEN_UV=i.clipPos.xy/_ScreenParams.xy;
    ALBEDO=1; ALPHA=1; EMISSION=0; SPECULAR=.5; ROUGHNESS=1; METALLIC=0;
    AO=1; AO_LIGHT_AFFECT=0; DIFFUSE_LIGHT=0; SPECULAR_LIGHT=0;
    FOG=0; IRRADIANCE=0;
    
    wig_point=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
