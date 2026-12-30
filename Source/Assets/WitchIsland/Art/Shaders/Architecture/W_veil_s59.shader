// Built from House/W/Materials/veil.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/W_veil_s59"
{
    Properties
    {
        [NoScaleOffset] _WI_grains ("grains", 2D) = "white" {}
        [NoScaleOffset] _WI_mineral ("mineral", 2D) = "white" {}
        [NoScaleOffset] _WI_specks ("specks", 2D) = "white" {}
        _WI_pull ("pull", Vector) = (0.0,0.0,0.0,0)
        _WI_direction ("direction", Vector) = (0.0,0.0,0.0,0)
        _WI_stretch ("stretch", Float) = 0.0
        _WI_gust ("gust", Float) = 0.0
        _WI_folds ("folds", Float) = 8.0
        _WI_late ("late", Float) = 0.0
        _WI_length0 ("length0", Vector) = (0.441,1.491,0,0)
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
            ZWrite On
            ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#define WI_BATH
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_grains;
Texture2D _WI_mineral;
Texture2D _WI_specks;
float3 _WI_pull;
float3 _WI_direction;
float _WI_stretch;
float _WI_gust;
float _WI_folds;
float _WI_late;
float2 _WI_length0;
float _WI_AfterDark,_WI_HasAfterDark;




static const float4x4 to_level=float4x4(float4(-1.0000000000,0.,-0.0000000000,0.),float4(0.,1.,0.,0.),float4(0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));
static const float4x4 to_room=float4x4(float4(-1.0000000000,0.,0.0000000000,0.),float4(0.,1.,0.,0.),float4(-0.0000000000,0.,-1.0000000000,0.),float4(-43.8170000000,0.,-2.9450000000,1.));

void WI_GVertex(){
    VERTEX+=UV.x*_WI_pull;
    float y=UV.y;
    VERTEX+=_WI_direction*y*y*(.0039*sin(TIME*1.24+UV.x*7.21)+.0026*sin(TIME*.737+y*3.)+.029*_WI_gust*cos(8.*UV.x+y*2.-TIME*9.781));
}
void WI_GFragment(){
    
    IRRADIANCE=float4(lerp(float3(0.08666,0.08560,0.09094),float3(0.05787,0.06709,0.08888),(max(_WI_late,WI_GetNight()))),1.);
    float3 view_dir=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(VIEW,.0))).xyz;
    float x=UV.x;
    float y=UV.y;
    
    
    float3 a=cross(_WI_direction,float3(0.,1.,0.));
    float width=lerp(_WI_length0.x,_WI_length0.y,_WI_stretch);
    float phase=6.283185*x*_WI_folds+.268*sin(y*3.85+x*_WI_folds*1.652)*y-.559;
    float wave=.981*cos(phase)+.614*cos(2.*phase-.65)-.249*sin(3.*phase+x*_WI_folds*.264);
    float lean=clamp(.12*_WI_folds/width,.41,1.862)*(.33+.67*smoothstep(0.,.134,y));
    float3 facing=normalize(_WI_direction-lean*wave*a+float3(0.,.073*sin(phase*.953+y*3.),.0));
    float3 view_normal=dot(_WI_direction,view_dir)<.0?-facing:facing;
    NORMAL=WI_Mul(((float3x3)((WI_Mul(VIEW_MATRIX,to_level)))),view_normal);
    float d=clamp(abs(dot(view_dir,view_normal)),.0,1.);
    float edge=pow(1.-d,2.);
    float3 ripple=_WI_specks.Sample(WI_trilinear_repeat_sampler,UV*float2(2.398,2.04)).rgb;
    float3 salts=_WI_mineral.Sample(WI_trilinear_repeat_sampler,UV*float2(1.67,1.593)).rgb;
    float3 limes=_WI_grains.Sample(WI_trilinear_repeat_sampler,UV*float2(2.03,1.76)).rgb;
    float v=sin(phase+.258);
    float painterly=sin(9.783*x+4.19*y+.242*limes.r)+.23*sin(41.36*y+4.09*x);
    float streak=smoothstep(.9915,.9993,sin(phase-.548+.157*painterly-.083*salts.r));
    streak*=1.-smoothstep(.153,.618,abs(y-.137)+.298*limes.g);
    float seam=abs(y-.067-.024*painterly-.056*(1.-v));
    streak+=.802*(1.-smoothstep(.001,.0038,seam))*smoothstep(.26,.568,salts.r+.108*ripple.g);
    float trace=smoothstep(.666,.866,limes.g*.371+salts.r*.621+ripple.r*.29);
    float strand=sin(phase-.772+.529*sin(x*16.+y*3.27)+.076*ripple.g);
    float high=smoothstep(.946,.997,strand)*smoothstep(.43,.78,.58+v*.207+.16*ripple.r-.49*y);
    high*=smoothstep(.11,.96,limes.g+salts.r*.452);
    float crease=smoothstep(.79,.984,sin(phase-.148));
    float tide=smoothstep(.526,.986,y)*(.136+.776*trace);
    float3 paint=COLOR.rgb*(1.+.083*v-.156*tide-.074*ripple.g+.091*salts.r-.089*trace);
    paint=lerp(paint,paint*float3(.694,.423,.23),tide*.411);
    float band=1.-smoothstep(.0,.016,abs(y-.018));
    float hem=1.-smoothstep(.0,.022,min(x,1.-x));
    ALBEDO=paint*float3(.713,.741,.812)*(.792+.251*v);
    ROUGHNESS=.512+.152*trace;
    SPECULAR=.133;
    
    float transmission=smoothstep(.071,.751,_WI_stretch)*(1.-.91*pow(1.-abs(dot(_WI_direction,view_dir)),2.));
    ALPHA=lerp(.996,clamp(.656+.162*edge+.142*hem+.157*band+.047*trace+.048*tide,.652,.971),transmission);
    float3 WI_GLight=float3(1.,.866,.631)*lerp(1.,.338,(max(_WI_late,WI_GetNight())));
    EMISSION=WI_GLight*(.027+.069*paint+.032*edge+.312*high+.167*crease+.041*ripple.b)*(.154+.93*(1.-y))+
        .063*WI_GLight*(hem+band)+.542*WI_GLight*streak;
}

#include "../LampField.cginc"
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
