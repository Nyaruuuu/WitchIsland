// Built from House/A/rose.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/A_rose_s24"
{
    Properties
    {
        [NoScaleOffset] _WI_mosaic ("mosaic", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "Queue"="Geometry" "RenderType"="Opaque" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Back
            ZWrite On
            ZTest LEqual
            Blend Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_mosaic;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_pos;


static const float4x4 to_level=float4x4(float4(0.7071067812,0.,0.7071067812,0.),float4(0.,1.,0.,0.),float4(-0.7071067812,0.,0.7071067812,0.),float4(41.9400000000,0.,-8.9900000000,1.));
static const float4x4 to_room=float4x4(float4(0.7071067812,0.,-0.7071067812,0.),float4(0.,1.,0.,0.),float4(0.7071067812,0.,0.7071067812,0.),float4(-23.2991684401,0.,36.0129483658,1.));

void WI_GVertex(){wig_pos=(WI_Mul((WI_Mul(to_room,MODEL_MATRIX)),float4(VERTEX,1.))).xyz;}

void WI_GFragment(){
    float3 a=_WI_mosaic.Sample(WI_trilinear_clamp_aniso4_sampler,UV).rgb;
    float t=UV.y;
    float bias=smoothstep(.0,.10,min(UV.x,1.-UV.x))*(1.-smoothstep(.95,1.0,t));
    float local=dot(normalize(wig_pos.xz),float2(-.3826834,.9238795))*.5+.5;
    
    float warm=lerp(.978,1.14,local);
    float grazing=1.-clamp(dot(NORMAL,VIEW),0.,1.);
    float reflection=.017*grazing;
    
    float3 ray=(WI_Mul((WI_Mul(to_room,INV_VIEW_MATRIX)),float4(reflect(-VIEW,NORMAL),0.))).xyz;
    float travel=max(.0,-2.*dot(wig_pos.xz,ray.xz)/max(.019,dot(ray.xz,ray.xz)));
    float3 opposite=wig_pos+travel*ray;
    float across=frac(atan2(opposite.x+.00001,opposite.z)*1.9098593)-.5;
    float sy=(opposite.y-4.13)/6.9046;
    float sx=across*1.377;
    float cap=sqrt(max(0.,1.-abs(sx*2.)));
    float ymax=.614+.386*cap*(1.35-.35*cap);
    float mask=(1.-smoothstep(.457,.493,abs(sx)))*smoothstep(.0,.07,sy)*(1.-smoothstep(ymax-.07,ymax,sy));
    float3 opposite_glass=_WI_mosaic.SampleLevel(WI_trilinear_clamp_aniso4_sampler,float2(.5+sx,1.-sy),4.85).rgb;
    float3 sheen=opposite_glass*(.012+.097*grazing*grazing)*mask*smoothstep(1.,3.,travel);
    
    float amber=smoothstep(.48,.74,t)*smoothstep(.08,.40,a.r-a.b*.47);
    float3 glass=pow(max(a,((float3)(0.))),((float3)(1.13+amber*.097)));
    float3 WI_GLight=(glass*(1.768-.109*amber)+.025)*warm*(.835+.165*bias);
    float sun=smoothstep(.36,.7,UV.y)*(1.-smoothstep(.68,.915,UV.y));
    ALBEDO=WI_GLight*float3(1.107,1.128,1.179)+float3(.007,.028,.082)*sun*(1.-.30*amber)+reflection+sheen;
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    float4 ripple=rp_field(RP_CHINA,UV*float2(2.21,3.79));
    float lead=smoothstep(.018,.141,rp_luma(a));
    float3 ray0=reflect(-rp_v,normalize(rp_n+float3(ripple.r,ripple.g,ripple.a)*.026));
    float3 reflected_bay=rp_radiance(11,ray0,1.77);
    float glass0=smoothstep(.059,.281,rp_luma(a));
    float chamfer=smoothstep(.027,.314,length(float2(ddx(rp_luma(a)),ddy(rp_luma(a)))));
    ALBEDO*=lerp(.723,1.019,lead)*(.989+.094*ripple.a);
    ALBEDO+=glass0*chamfer*float3(.068,.091,.147)*(.529+.471*grazing);
    ALBEDO+=reflected_bay*lead*(.023+.078*grazing);
    
    float3 eye_ray=WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VERTEX);
    float eye_depth=(WI_Mul(to_room,float4(INV_VIEW_MATRIX[3].xyz,1.))).z;
    float covered=clamp((eye_depth-18.867)/max(.0001,-eye_ray.z),0.,1.);
    float depth_inside=length(VERTEX)*(1.-covered);
    FOG=float4(float3(0.11505,0.11505,0.16219),1.-exp(-depth_inside*.00053));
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
    o.f0=wig_pos;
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
    
    wig_pos=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film(lerp((ALBEDO+EMISSION),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
