// Built from House/U/picture.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_picture_s70"
{
    Properties
    {
        [NoScaleOffset] _WI_age ("age", 2D) = "white" {}
        _WI_picture ("picture", Float) = 0.0
        _WI_film_time ("film_time", Float) = 0.0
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
Texture2D _WI_age;
float _WI_picture;
float _WI_film_time;
float _WI_AfterDark,_WI_HasAfterDark;




float noise(float2 v){return frac(sin(dot(v,float2(354.13,53.218)))*3811.91);}
float birds(float2 p,float t){
    float k=0.;
    for(int j=0;j<6;j++){
        float i=float(j);
        float a=sin(4.1*t+2.41*i)*.634+.23;
        float2 d=p-float2(1.87-WI_Mod(.163*t+.073*i,2.32),.343+.089*sin(1.25*i-.28*t)+.019*sin(t*.7+1.41*i));
        float span=abs(d.x)*32.;
        float curve=d.y+.018*(a*span-.55*span*span*span);
        k+=1.-smoothstep(.0011,.0038,abs(curve)+max(0.,span-.93));
    }
    return 1.-.994*clamp(k,0.,1.);
}
float plate(float2 p,float t){
    float2 upper=float2(p.x,min(p.y,1.214-p.y));
    float ripple=sin(351.*p.y+sin(p.x*18.)+t*1.719)*.012;
    if(p.y>.607)upper+=float2(ripple,.007*cos(t*2.1+p.y*179.3+p.x*41.));
    float x=upper.x+.04*sin(.113*t);
    float y=upper.y;
    float2 luna=upper-float2(1.129+.077*cos(.32*t),.301-.019*sin(.268*t));
    float r=length(luna);
    float mist=_WI_age.Sample(WI_trilinear_repeat_sampler,float2(x*.67+.007*t,y*1.227)).r;
    float sky=.119+.449*y+pow(max(0.,1.-r),4.)*.537;
    sky+=.013*step(.984,noise(floor(upper*225.)));
    sky+=1.-smoothstep(.139,.143,r);
    sky*=.619+.41*mist;
    float hill=.542-.237*exp(-12.*(x-.24)*(x-.24))-.116*exp(-38.*(x-1.651)*(x-1.651))+.016*cos(23.*x)+.0037*cos(214.*x);
    float trees=_WI_age.Sample(WI_trilinear_repeat_sampler,float2(x*3.6,y*.289)).g;
    sky=lerp(sky,.036+.128*mist,smoothstep(hill-.041*trees,hill-.041*trees+.002,y));
    float shore=.591-.074*exp(-35.*(x-.494)*(x-.494))+.008*sin(x*32.)-.004*cos(x*62.);
    sky=lerp(sky,.025+.024*mist,smoothstep(shore-.002,shore,y));
    for(int j=0;j<3;j++){
        float h=float(j);
        float dx=abs(x-.45-h*.064);
        float rad=.022+.005*h;
        float top=.392-.059*sin(1.935*h);
        float cap=top+max(0.,dx/rad)*.094;
        if(dx<rad && y>top+.088)sky=.009+.004*mist;
        if(dx<rad*1.159 && y>cap)sky=.008;
        if(dx<.0041 && y>top+.106 && y<top+.127)sky=.79;
    }
    float bridge=abs(x-.941);
    float arch=length(float2(WI_Mod(x*8.,1.)-.5,(y-.613)*8.));
    if(bridge<.42 && y>.546 && (arch>.397||y<.559))sky=.03;
    if(y>.44 && y<.539 && abs(x-.266)<.117 && abs(x-.266)*.49<y-.449)sky=.086;
    if(p.y>.607)sky=(.146+.746*sky)*(1.+13.*ripple);
    return sky*birds(float2(p.x,p.y),t);
}
void WI_GFragment(){
    float3 texture0=_WI_age.Sample(WI_trilinear_repeat_sampler,UV*float2(1.7,1.)).rgb;
    float2 xy=UV-.5;
    float ss=dot(xy,xy);
    float WI_GLight=.046+.208*exp(-19.*dot(xy+float2(.23,-.023),xy+float2(.23,-.023)))+.069*exp(-4.*ss);
    float3 warm=float3(1.,.526,.361)*WI_GLight;
    float3 still=(float3(.055,.036,.044)+warm)*(.562+.397*texture0.r+.332*texture0.b)*(1.-.721*ss);
    still*=1.-.32*smoothstep(.628,.835,texture0.g);
    float3 paint=still;
    if(_WI_picture>.002){
        float t=floor(_WI_film_time*16.)/16.;
        float2 jitter=(float2(noise(float2(t,4.)),noise(float2(t,2.)))-.5)*.004;
        float2 unroll=UV+jitter;
        float field=1.-smoothstep(.467,.474,max(abs(xy.x),abs(xy.y)));
        field*=1.-smoothstep(.0,.019,length(xy)-_WI_picture*.767);
        float film=plate(unroll*float2(1.769,1.),t);
        float dust=noise(floor(UV*float2(1024.,620.))+t);
        film*=.857+.119*noise(float2(13.,t))+.087*dust;
        film+=.06*smoothstep(.993,.999,noise(float2(floor(UV.x*480.),floor(t*4.))));
        film*=1.-smoothstep(.212,.71,ss);
        paint=lerp(still,still*.116+float3(1.147,1.119,1.031)*film*field,_WI_picture);
    }
    ALBEDO=paint;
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
