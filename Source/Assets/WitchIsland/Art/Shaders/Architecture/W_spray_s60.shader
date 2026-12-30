// Built from House/W/Materials/spray.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/W_spray_s60"
{
    Properties
    {
        _WI_wetness ("wetness", Float) = 0.0
        _WI_pressure ("pressure", Float) = 0.0
        _WI_seed ("seed", Float) = 0.0
        _WI_style ("style", Float) = 0.0
        _WI_part ("part", Float) = 0.0
        _WI_fall_line ("fall_line", Vector) = (0,0,0,0)
        _WI_cone ("cone", Float) = 0.0
        _WI_late ("late", Float) = 0.0
        [NoScaleOffset] _WI_salt ("salt", 2D) = "white" {}
        [NoScaleOffset] _WI_Lamps ("Architectural lamps", 2D) = "black" {}
        [NoScaleOffset] _WI_CastAtlas ("Baked static shadows", 2D) = "white" {}
        [HideInInspector] _WI_LayerMask ("Source layers", Float) = 1
        [HideInInspector] _WI_LightPage ("Lamp lookup offset", Float) = 0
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
            Blend SrcAlpha OneMinusSrcAlpha
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#define WI_BATH
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
float _WI_wetness;
float _WI_pressure;
float _WI_seed;
float _WI_style;
float _WI_part;
float3 _WI_fall_line;
float _WI_cone;
float _WI_late;
Texture2D _WI_salt;
float _WI_AfterDark,_WI_HasAfterDark;




void WI_GVertex(){
    float time0=TIME+_WI_seed;
    if(((int)_WI_part)==0){
        float t=UV.y;
        float flit=sin(time0*11.7+34.6*t-16.*UV2.y);
        float width=((int)_WI_style)==0?.00045:(((int)_WI_style)==2?.0056:.0016);
        VERTEX.xz+=float2(flit,sin(time0*27.39+UV2.y*78.-12.2*t))*width*t;
    }
    if(((int)_WI_part)==2){
        float t=frac(UV2.x+time0*(2.87+3.17*UV2.y));
        float2 d=float2(sin(UV2.x*219.),cos(UV2.x*219.));
        float scale=((int)_WI_style)==0?.251:(((int)_WI_style)==2?1.:.395);
        VERTEX.xz+=d*(.14*t+.137*UV2.y+_WI_cone*.332)*scale;
        VERTEX.y+=4.*t*(1.-t)*(.047+.124*UV2.y)*scale;
    }
    if(((int)_WI_part)==3){
        float3 x=(WI_Mul(MODELVIEW_MATRIX,float4(0.,0.,0.,1.))).xyz;
        POSITION=WI_Mul(PROJECTION_MATRIX,float4(x+VERTEX,1.));
    }else{
        POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,MODELVIEW_MATRIX),float4(VERTEX,1.));
    }
}
void WI_GFragment(){
    float time_f=TIME+_WI_seed;
    float3 water=float3(.656,.768,.763);
    float shimmer=.0;
    float alpha=0.;
    if(((int)_WI_part)==0){
        float r=UV2.y;
        float a=sin(UV.x*6.283185);
        float s=UV.y;
        float per=(((int)_WI_style)==2?9.4:(((int)_WI_style)==1?4.17:2.3));
        float phase=(sqrt(s+.21)-sqrt(.21))*per-time_f*(6.17+1.61*r)+r*127.;
        float shine=.5+.5*sin(phase*6.283);
        float mask0=.45+.45*cos(phase*2.36+.42*sin(time_f*9.8+r*13.45))+.21*shine;
        float intact=((int)_WI_style)==0?.964:1.-smoothstep(.031,.231+r*.544,s);
        float rim=clamp(1.-abs(dot(NORMAL,VIEW)),.0,1.);
        shimmer=.067+.76*pow(shine,9.)+.57*rim+.21*max(0.,a);
        water*=.739+.173*rim+.176*shine+.242*r;
        float split=lerp(.024+.892*smoothstep(.35,.713,mask0),.906,intact);
        alpha=(.122+.238*rim+.421*shine*shine)*split*(.581+r*.594);
        if(((int)_WI_style)==0)alpha+=.247;
        alpha*=smoothstep(s-.132,s+.078,_WI_pressure*1.15);
        if(_WI_pressure<.001)alpha=.0;
    }else if(((int)_WI_part)==1){
        float2 v=(UV-.5)*2.;
        float r=length(v);
        if(r>1.)discard;
        float2 t1=v+.136*_WI_salt.Sample(WI_trilinear_repeat_sampler,v*.784+float2(.0,time_f*.296)).rg;
        float2 t2=v+.037*float2(cos(time_f*11.27),sin(time_f*8.365));
        float2 tex=_WI_salt.Sample(WI_trilinear_repeat_sampler,t1*1.703+float2(.166,-.282)*time_f).rg;
        float edge=smoothstep(.131,.368,r)*(1.-smoothstep(.478,.944,r));
        float foam=smoothstep(.496,.783,tex.r+.207*tex.g+.103*cos(dot(t1,float2(11.,.3))-time_f*18.6));
        float crest=.5+.5*cos(33.62*length(t1+float2(.242,.056))-time_f*13.8);
        float mix2=.5+.5*cos(47.38*length(t2-float2(.212,.153))-time_f*22.3);
        float cut=pow(crest,8.)*.576+pow(mix2,7.)*.366;
        float beacon=.086+cut+.305*foam;
        alpha=edge*beacon*(.058+.638*foam)*_WI_wetness;
        alpha*=((int)_WI_style)==2?.816:.879;
        shimmer=.178+.947*foam*cut;
        water=float3(.679,.733,.707);
    }else if(((int)_WI_part)==2){
        float q=length(UV-.5);
        alpha=.797*(1.-smoothstep(.103,.493,q))*_WI_wetness;
        shimmer=.839;
    }else{
        float2 uv=UV;
        float r=length(float2((uv.x-.5)*2.,(uv.y-.5)*1.9));
        float2 coord=uv*float2(1.,.665)+float2(.023*time_f,.134*time_f);
        float y=_WI_salt.Sample(WI_trilinear_repeat_sampler,coord).r*.683+.417*_WI_salt.Sample(WI_trilinear_repeat_sampler,uv+float2(-.024*time_f,.092*time_f)).r;
        alpha=.072*smoothstep(.29,.74,y)*(1.-smoothstep(.0,1.,r))*_WI_wetness;
        shimmer=.52;
    }
    ALBEDO=water;
    EMISSION=water*(.088+.533*shimmer)*(1.-.462*(max(_WI_late,WI_GetNight())));
    SPECULAR=.579;
    ROUGHNESS=.178;
    ALPHA=clamp(alpha,.0,.884);
}

#include "../LampField.cginc"
struct WI_VIn
{
    float4 p : POSITION;
    float4 n : NORMAL;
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
    NORMAL=WI_G(i.n.xyz);
    COLOR=i.tint; UV=i.uv; UV2=(_WI_ExternalTonemap>.5 && i.n.w<0.)?float2(0.,0.):i.baked;
    CUSTOM0=i.customA; CUSTOM1=i.customB; CUSTOM2=i.customC;
    INSTANCE_CUSTOM=i.instanced;
    
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=POSITION;
    o.fields=float4(UV,UV2); o.tint=COLOR;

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
    

    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
