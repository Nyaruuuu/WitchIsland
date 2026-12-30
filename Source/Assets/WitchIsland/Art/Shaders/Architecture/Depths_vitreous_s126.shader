// Built from House/Depths/vitreous.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Depths_vitreous_s126"
{
    Properties
    {
        _WI_visitor ("visitor", Vector) = (0,0,0,0)
        _WI_liquid ("liquid", Float) = 0.0
        [NoScaleOffset] _WI_paper ("paper", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "DisableBatching"="True" }
        Pass
        {
            Name "HOUSE"
            Cull Back
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex WI_Vert
            #pragma fragment WI_Frag
#include "../ArtCore.cginc"
#include "../Coordinates.cginc"
float3 _WI_visitor;
float _WI_liquid;
Texture2D _WI_paper;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_position;
static float3 wig_normal0;
static float3 wig_loc;
static int wig_stock;


void WI_GVertex(){
    wig_loc=VERTEX;
    wig_stock=int(round(COLOR.a*255.));
    
    
    if(_WI_liquid>.5 && wig_stock==6){
        float d=1.-smoothstep(1.27,1.56,length(wig_loc.xz));
        VERTEX.y+=.003*d*(sin(wig_loc.x*7.21+wig_loc.z*3.8+TIME*.89)+sin(wig_loc.z*6.52-wig_loc.x*1.021-TIME));
    }
    wig_position=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_normal0=WI_Mul(MODEL_NORMAL_MATRIX,NORMAL);
}
float fillet(float d,float w){
    float b=max(fwidth(d)*.58,.0016);
    return 1.-smoothstep(w*.37-b,w+b,abs(d));
}
void WI_GFragment(){
    float3 ray=normalize(CAMERA_POSITION_WORLD-wig_position);
    float3 n=normalize(wig_normal0);
    float3 R=reflect(-ray,n);
    float day=smoothstep(-7.5,.5,wig_position.y);
    float f=1.-clamp(dot(n,ray),.0,1.);
    float fres=f*f*(.31+.69*f);
    float u=_WI_paper.Sample(WI_trilinear_repeat_sampler,wig_loc.xy*.315+wig_loc.zz*.116).g;
    float haze=1.-exp2(-.0011*pow(length(wig_position-CAMERA_POSITION_WORLD),1.46));
    float brightness=lerp(.218,1.,day);
    float3 high=lerp(float3(.83,.64,.49),float3(.907,.888,1.043),day);
    float3 outCol;
    float cov;
    if(_WI_liquid>.5){
        bool top=wig_stock==6;
        float2 coord=top?wig_loc.xz:(wig_loc.xz*.41+float2(0.,wig_loc.y));
        float2 scroll=float2(.011,-.017)*TIME;
        float2 grain=_WI_paper.Sample(WI_trilinear_repeat_sampler,coord*.54+scroll).rg;
        float2 w=coord*3.1+grain*.41+u*.36;
        w+=.26*sin(w.yx*2.65+TIME*float2(-.74,.693));
        float a=sin(w.x*2.29+w.y*1.96+TIME*.559);
        float b=sin(w.y*3.371-.813*w.x-TIME*.629);
        float c=sin(w.y*1.27+3.856*w.x+TIME*.72);
        float bright=clamp(.256+.394*a+.398*b+.206*c,0.,1.);
        float lines=fillet((a+b+c),.23)*(1.-smoothstep(.27,.8,grain.x));
        float ring=length(coord-float2(.441,.102));
        float oscillation=sin((ring+.076*(grain.r-.55))*17.3-TIME*1.495);
        float glint=max(.5*a+.53*c,0.);
        float field=fillet(1.-oscillation,.081)*smoothstep(.58,.845,glint)*exp(-ring*1.747);
        float elevation=smoothstep(.166,2.48,wig_loc.y);
        float inner=top?0.:1.-smoothstep(.77,1.68,wig_loc.y);
        float radius=length(wig_loc.xz);
        float3 blue=lerp(float3(.001,.018,.065),float3(.017,.141,.249),elevation*.69+u*.209);
        blue+=float3(.02,.086,.182)*inner;
        float ig=1.-smoothstep(.045,.15,abs(a+b*.58+c*.63));
        float glimmer=(.514+.223*c+.149*b)*(.387+.51*grain.y);
        blue+=float3(.037,.218,.351)*ig*glimmer*(top?.76:1.);
        float d=(top?smoothstep(1.35,1.66,radius):1.-smoothstep(.0,.043,abs(wig_loc.y-2.504063)));
        float3 shine=high*(.239*pow(bright,5.)+.132*lines+field*.836);
        if(top){
            blue=lerp(float3(.009,.036,.062),float3(.032,.137,.256),smoothstep(-1.58,.53,wig_loc.x+.17*c));
            blue+=float3(.055,.131,.167)*bright;
            shine+=.157*high*(glint*glint);
        }
        
        
        float chord=2.*1.859*max(0.,dot(n,ray));
        float distance_weight=1.-exp2(-.664*chord);
        float shimmer=smoothstep(.671,.998,.517+.229*a-.128*b+.235*c);
        float facets=fillet(a-.8*b+.325*c,.158)*smoothstep(.279,.978,grain.r+.076);
        if(!top){
            float low=1.-smoothstep(.74,1.798,wig_loc.y);
            blue*=lerp(float3(.939,1.,1.),float3(.774,.822,.836),distance_weight);
            blue+=float3(.004,.092,.189)*low;
            blue+=float3(.115,.346,.572)*(.713*facets+.221*shimmer)*(.34+.66*low);
            blue+=float3(.011,.086,.143)*smoothstep(.683,.999,abs(n.y));
        }else{
            blue+=float3(.026,.105,.187)*facets;
        }
        outCol=blue+shine*(top?.875:.318);
        cov=(top?.465:.414+.19*distance_weight)+.166*fres+.116*bright+.103*d;
        outCol+=float3(.023,.049,.107)*d;
    }else{
        bool aqua=wig_stock==26 || wig_stock==27;
        bool rear=_WI_liquid<-.5;
        float altitude=R.y+.012*(u-.5);
        float ele=smoothstep(-.313,.224,altitude)*(1.-smoothstep(.59,.878,altitude));
        float az=atan2(R.z,R.x+.00001)*6.;
        float fac=cos(az+.032*(u-.49));
        
        
        float mullion=fillet(fac-.692,.054)+.53*fillet(fac-.925,.067);
        float glass=smoothstep(.157,.692,fac)*ele;
        float lancet=fillet(altitude-.755+.219*sqrt(max(0.,1.-abs(fac))),.025)*smoothstep(.1,.48,fac);
        float shaft=ele*mullion*(.574+.426*smoothstep(-.25,.31,R.x));
        float bow=fillet(altitude-.741,.061)*smoothstep(-.58,.91,R.z);
        float glint=pow(max(0.,dot(R,normalize(float3(-.517,.779,.371)))),51.);
        float level=lerp(.3,.75,clamp(R.y+.4,.0,1.));
        float3 cool=aqua?float3(.105,.411,.601):float3(.415,.325,.428);
        float3 lavender=lerp(float3(.357,.455,.745),float3(.963,.626,.76),.49+.43*R.x);
        outCol=lerp(cool*level,lavender,.34+u*.21)+high*(.192*glass+.671*shaft+.411*lancet+.384*bow+.88*glint);
        cov=(aqua?.036:.042)+.498*fres+.071*glass+.213*shaft+.119*lancet+.164*bow+.247*glint;
        if(aqua){
            outCol+=float3(.246,.137,.232)*exp(-.78*pow(max(.0,3.43-wig_loc.y),2.));
            float stain=smoothstep(.4,.892,R.y)*smoothstep(.508,.891,-R.x);
            cov+=.107*stain;
            float edge=smoothstep(.835,.995,f);
            outCol+=float3(.172,.329,.422)*edge;
            
            
            float lip=smoothstep(3.245,3.299,wig_loc.y);
            float waterline=fillet(wig_loc.y-2.504063,.008);
            outCol=lerp(outCol,float3(.018,.063,.09),.872*waterline);
            outCol+=lip*high*.474;
            cov+=.327*lip+.356*waterline;
            if(wig_stock==27){
                outCol=float3(.415,.857,.992)+high*.557;
                cov=.007+.684*fres+.081*shaft+.373*glint;
            }
        }
        if(rear){
            cov*=.441;
            outCol*=.85;
        }
    }
    ALBEDO=lerp(outCol*brightness,float3(.04,.044,.058),haze);
    ALPHA=clamp(cov,.008,.868);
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
    float3 f1:TEXCOORD6;
    float3 f2:TEXCOORD7;
    nointerpolation int f3:TEXCOORD8;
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
    o.f0=wig_position;
    o.f1=wig_normal0;
    o.f2=wig_loc;
    o.f3=wig_stock;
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
    wig_position=i.f0;
    wig_normal0=i.f1;
    wig_loc=i.f2;
    wig_stock=i.f3;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,max(0,ALPHA));
}
            ENDCG
        }
    }
    Fallback Off
}
