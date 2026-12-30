// Built from House/G/Materials/foliage.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/G_foliage_s31"
{
    Properties
    {
        [NoScaleOffset] _WI_atlas ("atlas", 2D) = "white" {}
        _WI_type_id ("type_id", Float) = 0
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
        [NoScaleOffset] _WI_Lamps ("Architectural lamps", 2D) = "black" {}
        [NoScaleOffset] _WI_CastAtlas ("Baked static shadows", 2D) = "white" {}
        [HideInInspector] _WI_LayerMask ("Source layers", Float) = 1
        [HideInInspector] _WI_LightPage ("Lamp lookup offset", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="AlphaTest" "RenderType"="TransparentCutout" "DisableBatching"="True" }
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
            #pragma multi_compile_local _ WI_EARLY_LEAVES
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
Texture2D _WI_atlas;
float _WI_type_id;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;
static float wig_leaf_light;
static float wig_breadth;


static const float4x4 to_level=float4x4(float4(-1.0000000000,0.,-0.0000000000,0.),float4(0.,1.,0.,0.),float4(0.0000000000,0.,-1.0000000000,0.),float4(-28.2200000000,0.,7.0550000000,1.));
static const float4x4 to_room=float4x4(float4(-1.0000000000,0.,0.0000000000,0.),float4(0.,1.,0.,0.),float4(-0.0000000000,0.,-1.0000000000,0.),float4(-28.2200000000,0.,7.0550000000,1.));

void WI_GVertex(){
    if(((int)_WI_type_id)==2 && VERTEX.z>12.04 && abs(VERTEX.x)<1.22)VERTEX.y-=.155;
    wig_wp=VERTEX;
    float3 lens=(WI_Mul(to_room,INV_VIEW_MATRIX))[3].xyz;
    wig_breadth=abs(dot(NORMAL,normalize(lens-wig_wp)));
    float lift=((int)_WI_type_id)==1 ? .024 : (((int)_WI_type_id)==3 ? .005:.009);
    float f=frac(UV.y*4.-.0001);
    float wave=sin(TIME*1.19+wig_wp.x*1.44+wig_wp.z*1.7+wig_wp.y*.98)*.57+sin(TIME*1.87-wig_wp.x*1.03+wig_wp.y*.913)*.376;
    VERTEX.x+=lift*wave*(((int)_WI_type_id)==1?.853:f);
    VERTEX.z+=lift*.64*wave*f;
    wig_leaf_light=clamp(.532+.264*NORMAL.y+.172*NORMAL.x,.24,.97);
    float3 up=normalize(float3(-.269,1.,.206)+NORMAL*.665);
    NORMAL=up;
}

void WI_GFragment(){
    float4 leaf=_WI_atlas.SampleBias(WI_trilinear_clamp_sampler,UV,-.283);
    float near_loss=1.-smoothstep(.112,.392,dot(VERTEX,VERTEX));
    float facing=((int)_WI_type_id)==1?smoothstep(.026,.338,wig_breadth):smoothstep(.002,.115,wig_breadth);
    ALPHA=leaf.a*(1.-near_loss)*facing;
    ALPHA_SCISSOR_THRESHOLD=.435;
#ifdef WI_EARLY_LEAVES
    clip(ALPHA-ALPHA_SCISSOR_THRESHOLD);
#endif
    float h=wig_wp.y;
    if(!FRONT_FACING)NORMAL=-NORMAL;
    float3 local=COLOR.rgb;
    float t=clamp(wig_leaf_light+.074,0.,1.);
    float roof=smoothstep(1.44,5.32,h);
    if(((int)_WI_type_id)==1){
        local*=lerp(float3(.874,.943,1.023),float3(1.095,1.096,1.),roof);
        local*=.69+.402*t;
        local=lerp(local,((float3)(dot(local,float3(.245,.58,.175)))),.093);
        local*=float3(.972,.936,.957);
    }else if(((int)_WI_type_id)==2){
        local*=.736+.21*clamp(h+.15,.0,1.);
        local*=lerp(float3(.744,.881,1.118),float3(.906,.969,1.023),smoothstep(.2,4.6,length(wig_wp.xz)));
        float path=smoothstep(4.77,7.17,wig_wp.z)*(1.-smoothstep(2.143,3.851,abs(wig_wp.x)));
        local*=lerp(((float3)(1.)),float3(.57,.631,.534),path);
        local*=.843+.168*smoothstep(.267,1.396,h);
        local=lerp(local,((float3)(dot(local,float3(.245,.58,.175)))),.041);
    }else if(((int)_WI_type_id)==3){
        local*=float3(.791,.91,.797);
    }
    float contact=.807+.193*smoothstep(.015,.235,h);
    float4 vein=rp_field(RP_LEAF,UV*4.29);
    float3 col=local*leaf.rgb*1.193*(1.+.161*vein.a);
    float3 sunlight=normalize(float3(5.7,14.83,3.47));
    float3 sight=normalize(WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VIEW));
    float sunlight_v=pow(rp_clamp(.36-.64*dot(sunlight,sight)),3.);
    float silk=rp_square(1.-rp_clamp(wig_breadth));
    float spread=smoothstep(.139,.928,wig_leaf_light+.313*vein.a);
    col*=lerp(float3(.939,.981,.997),float3(1.104,1.053,.986),spread);
    ALBEDO=col*lerp(float3(.843,.949,.977),float3(1.16,1.05,.939),t)*contact;
    EMISSION=col*(((int)_WI_type_id)==1?.216:.132)*float3(.729,.889,1.048);
    if(((int)_WI_type_id)==1){
        float f=smoothstep(.016,.076,col.g);
        float rim=1.-smoothstep(.3,5.,abs(wig_wp.x)-3.);
        EMISSION+=float3(.003,.009,.008)*(1.-f)*(.506+.468*t)*(.858+.214*rim);
    }
    EMISSION+=col*float3(1.153,1.04,.521)*(.031+.326*sunlight_v+.128*silk)*spread*contact;
    EMISSION+=float3(.005,.009,.014)*silk*wig_leaf_light*(.447+.573*t);
    ROUGHNESS=.822;
    SPECULAR=0.;
    AO=lerp(.672,1.,t);
    
    
    IRRADIANCE=float4(lerp(float3(.301,.383,.464),float3(.114,.237,.478),WI_GetNight()),1.);
    float3 eye_ray=WI_Mul(WI_Mul(((float3x3)(to_room)),((float3x3)(INV_VIEW_MATRIX))),VERTEX);
    float eye_depth=(WI_Mul(to_room,float4(INV_VIEW_MATRIX[3].xyz,1.))).z;
    float covered=clamp((eye_depth-12.27)/max(.0001,-eye_ray.z),0.,1.);
    float depth_inside=length(VERTEX)*(1.-covered);
    FOG=float4(lerp(float3(.14129,.22494,.21121),float3(.011,.048,.112),WI_GetNight()),1.-exp(-depth_inside*.00229));
    EMISSION*=lerp(((float3)(1.)),float3(.061,.137,.458),WI_GetNight());
    ALBEDO*=lerp(((float3)(1.)),float3(.303,.481,.9),WI_GetNight());
    EMISSION+=WI_GetNight()*float3(.018,.041,.102)*silk*spread*contact*.058;
    float open=1.-smoothstep(3.84,11.5,length(wig_wp.xz));
    float under=smoothstep(.075,.813,spread+.33*vein.b)*(.61+.39*silk);
    float3 leaf_fill=lerp(float3(.042,.068,.046),float3(.003,.008,.014),WI_GetNight());
    float2 light_uv=wig_wp.xz-wig_wp.y*float2(.384,.234);
    float sky_leaves=_WI_rose_sheet.SampleBias(WI_trilinear_repeat_aniso4_sampler,float3(light_uv*.242,18.),1.31).a;
    float edge_leaf=smoothstep(.376,.817,spread+.18*sky_leaves);
    EMISSION+=sqrt(max(((float3)(.0)),col))*float3(.107,.141,.064)*edge_leaf*contact*(.27+.73*silk)*sky_leaves*(1.-WI_GetNight());
    EMISSION+=sqrt(max(((float3)(.0)),col))*leaf_fill*contact*(.183+.817*open)*(.13+.87*under);
}

#define WI_NO_GLOSS
#define WI_LAMBERT_WRAP
#define WI_SUN_SLOT 0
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
    float3 f0:TEXCOORD5;
    float f1:TEXCOORD6;
    float f2:TEXCOORD7;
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
    o.f0=wig_wp;
    o.f1=wig_leaf_light;
    o.f2=wig_breadth;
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
    
    wig_wp=i.f0;
    wig_leaf_light=i.f1;
    wig_breadth=i.f2;
    WI_GFragment();
#ifndef WI_EARLY_LEAVES
    clip(ALPHA-ALPHA_SCISSOR_THRESHOLD);
#endif
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
