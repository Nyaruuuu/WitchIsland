// Built from House/Arcade/glass.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Arcade_glass_s63"
{
    Properties
    {
        _WI_night ("night", Float) = 0.0
        _WI_desk ("desk", Float) = 0.0
        _WI_power ("power", Float) = 1.0
        _WI_style ("style", Float) = 1.0
        _WI_opal ("opal", Float) = 0
        [NoScaleOffset] _WI_vitrail ("vitrail", 2D) = "white" {}
        [NoScaleOffset] _WI_marble ("marble", 2D) = "white" {}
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
float _WI_night;
float _WI_desk;
float _WI_power;
float _WI_style;
float _WI_opal;
Texture2D _WI_vitrail;
Texture2D _WI_marble;
float _WI_AfterDark,_WI_HasAfterDark;

static float3 wig_local;


void WI_GVertex(){wig_local=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;}

float3 rp_pane(float3 rpv_source,float3 rpv_p,float3 rpv_n,float3 rpv_v,int rpv_cell,float rpv_glass,float rpv_fog){
    float2 rpv_uv=float2(rpv_p.x-rpv_p.z*.751,rpv_p.y+.247*rpv_p.z);
    float4 rpv_texture=rp_field(RP_CHINA,rpv_uv*.544);
    float3 rpv_perturb=float3(rpv_texture.r,rpv_texture.g,rpv_texture.a)*(.019+.038*rpv_fog);
    float3 rpv_ray=reflect(-rpv_v,normalize(rpv_n+rpv_perturb));
    float rpv_edge=rp_square(1.-abs(dot(rpv_n,rpv_v)));
    float3 rpv_high=rp_radiance(rpv_cell,rp_box(rpv_cell,rpv_p,rpv_ray,.179+.24*rpv_fog),1.28+1.883*rpv_fog);
    float rpv_f=.086+.337*rpv_edge;
    float3 rpv_clear=rpv_source*(.993-.076*rpv_edge+.082*rpv_texture.a);
    rpv_clear+=rpv_high*rpv_f*(1.-.328*rpv_fog);
    float rpv_shoulder=smoothstep(.243,.86,abs(rpv_ray.y));
    float rpv_border=rpv_edge*(.217+.783*rpv_shoulder);
    float3 rpv_low=lerp(float3(.035,.071,.126),float3(.12,.071,.044),WI_GetNight());
    rpv_clear+=rpv_low*rpv_border*(1.-.52*rpv_fog);
    return lerp(rpv_source,rpv_clear,rpv_glass);
}

void WI_GFragment(){
    float3 b=COLOR.rgb;
    if(((int)_WI_style)==0){
        float2 at=(UV-.5)*2.;
        float wide=pow(abs(at.x),6.)+pow(abs(at.y),5.);
        float lin=.976+.009*sin(UV.y*369.)+.017*sin(TIME*5.32);
        float3 aqua=lerp(float3(.468,1.755,1.997),float3(.002,.231,.304),smoothstep(.006,1.141,wide));
        float3 glass=float3(.009,.017,.028)+.011*_WI_marble.Sample(WI_trilinear_repeat_sampler,UV).rgb;
        glass+=float3(.044,.039,.03)*(1.-smoothstep(.0,.211,abs(at.y-at.x*1.141+.503)));
        b=lerp(glass,aqua*lin,_WI_power);
    }else if(((int)_WI_style)==1){
        float2 pos=float2((UV.x-.5)*1.188,wig_local.y);
        float3 fleck=_WI_marble.Sample(WI_trilinear_repeat_sampler,pos*.46).rgb;
        float3 ripple=_WI_marble.Sample(WI_trilinear_repeat_sampler,pos*2.711).rgb;
        float4 cell=_WI_vitrail.Sample(WI_trilinear_repeat_aniso4_sampler,UV+(.00095*fleck.rg+.00066*ripple.gb-.00075));
        float glaze=smoothstep(.22,.921,cell.a);
        float edge=smoothstep(.176,.516,cell.a)*(1.-smoothstep(.562,.96,cell.a));
        float view=clamp(abs(dot(VIEW,NORMAL)),0.,1.);
        float rim=pow(1.-view,3.);
        float mottling=.785+.266*fleck.r+.204*ripple.z;
        float2 p=pos-float2(.105,1.885);
        float bloom=exp(-dot(p,p)*.223);
        float warm=smoothstep(.162,2.038,-pos.y+2.702);
        float face=.935+.115*view;
        float3 sun=float3(3.637,3.856,4.159)*lerp(.567,1.077,bloom)*face;
        sun*=lerp(float3(.829,.935,1.102),float3(1.078,1.,.889),warm);
        float3 back=float3(.089,.099,.169)*(.563+.513*bloom);
        
        float peak=max(max(cell.r,cell.g),cell.b);
        float3 chroma=max(((float3)(0.)),cell.rgb-((float3)(.152*peak)))*1.183;
        float flank=smoothstep(.42,1.761,pos.x)*smoothstep(.478,2.981,pos.y);
        float scatter=exp(-pow(abs((pos.x-1.32)*.826+(pos.y-1.29)*.45),2.));
        float bounce=(.011+.039*bloom+.054*flank+.073*scatter)*(.72+.623*fleck.g)*(1.-.963*(max(_WI_night,WI_GetNight())));
        float3 transmitted=(chroma+float3(.923,.805,.609)*glaze*bounce)*lerp(sun,back,(max(_WI_night,WI_GetNight())))*mottling;
        float3 came=(float3(.009,.006,.011)+float3(.042,.031,.025)*ripple.y)*(1.-.84*(max(_WI_night,WI_GetNight())));
        float z=UV.x+VIEW.x*.075+ripple.x*.029;
        float glint=smoothstep(.4,.82,glaze)*pow(max(.0,1.-abs(frac(z+UV.y*.034)-.192)*26.),3.);
        b=lerp(came,transmitted,.132+.868*glaze);
        b+=float3(.068,.052,.034)*edge*(1.-.81*(max(_WI_night,WI_GetNight())))+float3(.237,.287,.318)*(glint*.26+rim*.653)*(.64+.36*bloom);
        b+=float3(.057,.032,.018)*smoothstep(.616,1.,fleck.g)*(max(_WI_night,WI_GetNight()))*glaze;
        if(wig_local.z>2.77&&wig_local.x>6.41&&wig_local.x<30.875){
            b*=lerp(1.267,.422,(max(_WI_night,WI_GetNight())));
            b+=float3(.037,.066,.099)*glaze*bloom*(1.-(max(_WI_night,WI_GetNight())));
        }
    }
    if((_WI_opal>.5)){
        float avg=dot(b,float3(.25,.564,.186));
        b=lerp(float3(.051,.063,.072),float3(.947,1.238,1.432),smoothstep(.052,1.248,avg))+.137*b;
    }
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int probe=wig_local.x>5.?12:(wig_local.z>10.?13:(wig_local.x< -45.?14:(wig_local.z< -15.?16:18)));
    float window_mask=((int)_WI_style)==0?.37:smoothstep(.018,.178,rp_luma(b));
    ALBEDO=rp_pane(b,rp_p,rp_n,rp_v,probe,window_mask,(_WI_opal>.5)?.736:.21);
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
    o.f0=wig_local;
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
    
    wig_local=i.f0;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
