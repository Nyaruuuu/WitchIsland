// Built from House/U/L/Materials/sakura.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_L_sakura_s75"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0
        [NoScaleOffset] _WI_petals ("petals", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_floor_map ("floor_map", 2D) = "white" {}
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
#include "../Chroma.cginc"
#include "../Coordinates.cginc"
float _WI_stock;
Texture2D _WI_petals;
Texture2D _WI_nap;
Texture2D _WI_floor_map;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_wp;
static float wig_face;


float3 paper_tone(float3 c){
    return lerp(c,((float3)(dot(c,float3(.24,.63,.13)))),.147);
}
float3 cool_fill(float3 body,float3 radiance) {
    float3 t=lerp(float3(.069,.076,.107),float3(.029,.037,.067),WI_GetNight());
    return paper_tone(radiance)*.82+body*t;
}

void WI_GVertex(){
    wig_wp=VERTEX;
    float3 lens=INV_VIEW_MATRIX[3].xyz-MODEL_MATRIX[3].xyz;
    wig_face=abs(dot(NORMAL,normalize(lens-wig_wp)));
    if(((int)_WI_stock)<3){
        float3 oriented=normalize(NORMAL*.54+float3(.113,.682,.183));
        NORMAL=oriented;
    }
    if(((int)_WI_stock)==4){
        float k=dot(UV,float2(26.813,37.621));
        float t=frac(sin(k)*1333.67+TIME*(.057+.023*sin(k)));
        float fall=min(1.,t/.918);
        float angle=fall*22.23+k;
        float2 origin=float2(UV.x,UV.y-1.);
        float2 loc=VERTEX.xz-origin;
        float2 q=origin+float2(.134*cos(angle*.678),.129*sin(angle*.497));
        float surface=.009;
        float2 foot=origin+float2(.134*cos((22.23+k)*.678),.129*sin((22.23+k)*.497));
        if(abs(foot.x)>1.83 && abs(foot.y-1.027)<.546){surface=.82;}
        float fade=smoothstep(.0,.037,t)*(1.-smoothstep(.922,.998,t));
        float roll=sin(angle)*2.221*(1.-smoothstep(.85,.999,fall));
        VERTEX.xz=q+float2(loc.x*cos(roll),loc.y)*fade;
        VERTEX.y=lerp(4.286+.621*sin(k),surface,fall)+sin(roll)*loc.x*fade;
        wig_wp=VERTEX;
    }
}

void WI_GFragment(){
    float3 col=COLOR.rgb;
    float near=1.-smoothstep(.021,.088,dot(VERTEX,VERTEX));
    if(((int)_WI_stock)==0){
        float4 ink=_WI_petals.SampleBias(WI_trilinear_clamp_sampler,UV,-.217);
        ALPHA=ink.a*(1.-near)*smoothstep(.126,.496,wig_face);
        col*=ink.rgb;
    }else{ALPHA=1.;}
    ALPHA_SCISSOR_THRESHOLD=.587;
    if(!FRONT_FACING)NORMAL=-NORMAL;
    float h=wig_wp.y;
    float3 emit=((float3)(0.));
    if(((int)_WI_stock)<3){
        float t=smoothstep(4.033,6.934,h);
        float3 shadow=lerp(float3(1.11,.952,.931),float3(.553,.492,.736),t);
        float WI_GLight=.812+.236*sin(wig_wp.x*3.761+wig_wp.z*3.83+sin(wig_wp.y*3.));
        col=lerp(col,((float3)(dot(col,float3(.34,.44,.22)))),.293);
        col*=shadow*(.647+.169*WI_GLight);
        emit=col*float3(.142,.122,.121)*WI_GLight;
        emit+=float3(.073,.029,.023)*WI_GLight*(1.-t)*max(0.,1.-.165*abs(wig_wp.x)-abs(h-4.331)*.516);
        if(((int)_WI_stock)==1)emit+=float3(.177,.073,.009);
    }else{
        float3 floor0=_WI_floor_map.Sample(WI_trilinear_clamp_sampler,wig_wp.xz/float2(14.,28.)+.5).rgb;
        if(((int)_WI_stock)==3 && wig_wp.y<.3){col*=float3(1.,.927,.94)*(.789+.377*floor0.y)*floor0.x;}
        emit=col*.079;
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    float4 skin=rp_field(RP_LEAF,wig_wp.xy*.576+wig_wp.z*float2(.281,.501));
    float translucent=rp_clamp(dot(-rp_n,normalize(float3(.32,.94,-.16))));
    float leaf_edge=rp_square(1.-abs(dot(rp_v,rp_n)));
    float sky=smoothstep(.318,4.483,wig_wp.y);
    float3 wash=col*(1.+.142*skin.a);
    emit+=col*float3(.197,.106,.116)*(.327+.51*translucent+.32*leaf_edge)*sky*(1.-.67*WI_GetNight());
    emit+=col*rp_ambient(24,rp_n)*.431;
    if(((int)_WI_stock)<3){
        
        
        float low=exp2(-.47*rp_square(h-3.71)-.102*rp_square(wig_wp.z+1.));
        float patch=rp_field(RP_LEAF,wig_wp.xz*.173+wig_wp.y*.064).a;
        float turn=smoothstep(-.57,.967,dot(rp_n,normalize(float3(.269,.721,-.811)))+.53*patch);
        float open=smoothstep(2.47,5.64,h)*(.161+.839*turn);
        float3 sap=sqrt(max(((float3)(.0)),col));
        float side=.57+.37*translucent+.293*leaf_edge;
        emit+=sap*float3(.127,.056,.038)*side*low*(1.+.227*patch);
        emit+=sap*float3(.104,.076,.127)*open*(1.-.783*WI_GetNight());
    }
    
    float3 north=normalize(float3(.076,.192,-1.));
    float3 light_side=((int)_WI_stock)<3?normalize(north*.673+rp_n*sign(dot(north,rp_n))*.572):rp_n;
    RPSurface blossom=rp_surface(wash,rp_p,light_side,((int)_WI_stock)<3?RP_LEAF:RP_BARK);
    float3 pool=rp_focus(blossom,24,rp_p,rp_v,.934);
    if(((int)_WI_stock)<3){
        float cell=rp_field(RP_LEAF,rp_p.xy*.412+rp_p.z*.219).a;
        float cloud=smoothstep(-.568,.659,cell);
        emit+=pool*float3(1.092,.915,1.073)*(.119+.283*cloud)*(.47+.53*sky);
    }else{
        emit+=pool*.511;
        if(((int)_WI_stock)==3)wash=lerp(wash,blossom.colour,.783);
    }
    ALBEDO=paper_tone(wash);
    ROUGHNESS=.93;
    SPECULAR=0.;
    EMISSION=cool_fill(wash,emit);
}

#define WI_NO_GLOSS
#define WI_LAMBERT_WRAP
#define WI_SUN_SLOT 1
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
    o.f1=wig_face;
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
    wig_face=i.f1;
    WI_GFragment();
    clip(ALPHA-ALPHA_SCISSOR_THRESHOLD);
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
