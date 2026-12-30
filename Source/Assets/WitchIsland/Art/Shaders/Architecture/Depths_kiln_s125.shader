// Built from House/Depths/kiln.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Depths_kiln_s125"
{
    Properties
    {
        [NoScaleOffset] _WI_paper ("paper", 2D) = "white" {}
        _WI_exposure ("exposure", Float) = 0.0
        _WI_visitor ("visitor", Vector) = (0,0,0,0)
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
Texture2D _WI_paper;
float _WI_exposure;
float3 _WI_visitor;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_loc;
static int wig_inlay;
static float2 wig_ink;


void WI_GVertex(){
    wig_inlay=int(round(COLOR.a*255.));
    wig_ink=UV;
    if(wig_inlay==26){
        float f=frac(TIME*(.171+.313*COLOR.r)+COLOR.r*6.283);
        float amp=smoothstep(.00,.64,f)*(1.-smoothstep(.77,1.,f));
        VERTEX.y=(VERTEX.y+.049)*(.123+amp)-.049;
        VERTEX.xz+=UV*COLOR.g*(amp*.23-.203);
    }else if(wig_inlay==18){
        float phase=COLOR.r*44.027+TIME*1.332;
        float H=UV.y;
        VERTEX.xz+=float2(.071,.044)*sin(phase*1.941+H*7.45)*H;
        VERTEX.y+=H*(.054*sin(phase)+.061*sin(phase*2.43));
    }else if(wig_inlay==21){
        float a=frac(TIME*.452+dot(VERTEX.xz,float2(.1591,.3792)));
        VERTEX.y+=a*(.711+.156*cos(17.71*a));
        VERTEX.xz+=float2(.041,.072)*sin(a*2.56);
    }
    wig_loc=VERTEX;
}
float stroke(float d,float w){
    float aa=.89*max(fwidth(d),.0005);
    return 1.-smoothstep(w-aa,w+aa,abs(d));
}
void WI_GFragment(){
    float r=length(wig_loc.xz);
    float spin=.36*sin(r*2.782-TIME*.451)+.126*TIME+.23*r;
    float2 a=float2(cos(spin),sin(spin));
    float2 u=float2(dot(wig_loc.xz,a),dot(wig_loc.xz,float2(-a.y,a.x)));
    float3 d=_WI_paper.Sample(WI_trilinear_repeat_sampler,u*.192+float2(TIME*.012,.0)).rgb;
    float w=_WI_paper.Sample(WI_trilinear_repeat_sampler,u*.68+d.gr*.097+float2(.012,-.014)*TIME).g;
    float v=.451+.322*sin(6.73*r+d.g*2.3+w*1.916-TIME*.73)+.235*d.g;
    float amber=smoothstep(.057,1.118,v*.729+w*.427);
    float deep=smoothstep(2.21,2.45,r);
    float stripes=stroke(.01-r+(.6+floor(r))*1.07+.041*sin(TIME*1.04+u.y*4.)+.023*w,.019);
    float3 red=float3(1.07,.098,.039);
    float3 gold=float3(2.146,.386,.103);
    float3 col=lerp(red,gold,amber)*(1.-.225*deep);
    float beat=.213*sin(4.*u.x+.381*TIME)+.306*cos(5.02*u.y+TIME*.749)+.29*w;
    float film=stroke(v-.894+beat*.234,.061)*smoothstep(.482,.762,w);
    col+=float3(.891,.602,.231)*(.639*film+.277*stripes+.74*max(beat-.47,.0));
    if(wig_inlay==26){
        
        float t=length(wig_ink);
        float arc=stroke(t-.954,.028);
        float spot=length(wig_ink+float2(.36,.478));
        float accent=1.-smoothstep(.151,.227,spot);
        float block=1.-smoothstep(.194,.412,length(wig_ink-float2(.296,.263)));
        float edge=smoothstep(.076,.644,abs(wig_ink.x+.65*wig_ink.y));
        col=lerp(col,float3(.927,.055,.018),.663*block);
        col+=float3(1.34,.74,.195)*(.207-.142*wig_ink.y);
        col=lerp(col,float3(.351,.019,.016),arc*(.113+.624*edge));
        col+=float3(3.31,2.415,.746)*(accent+.936*stroke(t-.844,.044)*smoothstep(.49,.856,-wig_ink.y));
    }else if(wig_inlay==19){
        col=lerp(float3(1.679,.196,.06),float3(.127,.021,.02),smoothstep(-.039,.47,wig_loc.y))*(.764+.29*w);
        col+=float3(.238,.073,.026)*film*(1.-smoothstep(.002,.244,wig_loc.y));
    }else if(wig_inlay==18){
        float seam=abs(wig_ink.x);
        float section=(1.-smoothstep(.56,.98,wig_ink.y))*(1.-smoothstep(.1,1.,seam));
        col=lerp(float3(1.949,.251,.045),float3(3.521,1.763,.281),section+.157*beat);
    }else if(wig_inlay==21){
        col=float3(2.311,1.33,.263)*(.63+.37*sin(TIME*4.26+wig_loc.z*6.51));
    }
    ALBEDO=col*lerp(.261,.869,_WI_exposure);
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    
    WI_FootValue=actor.w>.5?p:_WI_visitor;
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
    nointerpolation int f1:TEXCOORD6;
    float2 f2:TEXCOORD7;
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
    WI_ReceiveContact();
    WI_GVertex();
    float4 localPos=float4(VERTEX,1);
    o.src=WI_Mul(MODEL_MATRIX,localPos).xyz;
    o.viewPos=WI_Mul(MODELVIEW_MATRIX,localPos).xyz;
    o.viewN=WI_Mul((float3x3)VIEW_MATRIX,WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    o.clipPos=WI_Mul(PROJECTION_MATRIX,float4(o.viewPos,1));
    o.fields=float4(UV,UV2); o.tint=COLOR;
    o.f0=wig_loc;
    o.f1=wig_inlay;
    o.f2=wig_ink;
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
    WI_ReceiveContact();
    wig_loc=i.f0;
    wig_inlay=i.f1;
    wig_ink=i.f2;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
