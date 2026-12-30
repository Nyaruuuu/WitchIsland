// Built from House/Depths/ice.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/Depths_ice_s122"
{
    Properties
    {
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        _WI_visitor ("visitor", Vector) = (0.0,444.0,0.0,0)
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
Texture2D _WI_wash;
Texture2D _WI_grain;
Texture2D _WI_plate;
float3 _WI_visitor;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_pos;
static float3 wig_ray;
static float3 wig_local;
static float3 wig_norm;
static float4 wig_seed;
static int wig_kind;


void WI_GVertex(){
    wig_pos=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_norm=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_ray=WI_Mul(transpose(((float3x3)(MODEL_MATRIX))),(wig_pos-CAMERA_POSITION_WORLD));
    wig_ray/=float3(dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz),dot(MODEL_MATRIX[1].xyz,MODEL_MATRIX[1].xyz),dot(MODEL_MATRIX[2].xyz,MODEL_MATRIX[2].xyz));
    wig_local=VERTEX;
    wig_seed=INSTANCE_CUSTOM;
    wig_kind=int(round(COLOR.a*255.));
}
float sq(float v){return v*v;}
float sat(float v){return clamp(v,0.,1.);}

void WI_GFragment(){
    float3 n=normalize(wig_norm);
    float3 v=normalize(CAMERA_POSITION_WORLD-wig_pos);
    if(dot(n,v)<0.)n=-n;
    float3 refl=reflect(-v,n);
    float edge=pow(1.-max(dot(n,v),0.),2.627);
    float3 c=COLOR.rgb*COLOR.rgb;
    float shadow=1.-.517*exp2(-3.29*dot(WI_FootValue-wig_pos,WI_FootValue-wig_pos));
    float3 result;
    if(wig_kind==26){
        
        
        float3 l=normalize(wig_ray);
        float3 p=wig_local;
        float3 b=p+l*clamp(-dot(p.xz,l.xz),.0,.528);
        float2 a=float2(b.x*.816+b.z*.478,b.y);
        float2 scroll=float2(wig_seed.r+2.*wig_seed.g,wig_seed.b+wig_seed.g);
        float3 melt=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,a*.256+scroll).rgb;
        float3 bubbles=_WI_wash.Sample(WI_trilinear_repeat_sampler,a*.817+scroll+melt.rr*.154).rgb;
        float3 cut=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(p.x*.731-p.z*.551,p.y)*.637+scroll).rgb;
        float inner=.68*melt.b+.36*bubbles.g;
        float scale=.844+.314*wig_seed.b;
        float flake=pow(abs(cut.b),3.);
        float root=exp2(-5.57*sq(p.y-.213));
        float head=exp2(-3.963*sq(p.y-2.52));
        float mid=smoothstep(.28+.279*wig_seed.g,.794+.434*wig_seed.r,p.y)*(1.-smoothstep(1.773+.33*wig_seed.b,2.39+.14*wig_seed.g,p.y));
        float2 core=b.xz+(melt.gb-.5)*.19+(wig_seed.rg-.5)*.192;
        core+=float2(.09,.064)*sin(float2(3.3,2.4)*b.y+wig_seed.bg*5.8);
        float trace=exp2(-12.44*dot(core,core)/scale)*mid;
        float smoke=exp2(-10.87*sq(b.y-1.215-1.011*wig_seed.b)-6.823*sq(b.x-.413*wig_seed.r+.213));
        trace=sat(.932*trace+.396*smoke*inner);
        float turbulent=pow(max(0.,1.-abs((melt.b-.45)*1.75+bubbles.r-.56)*3.02),6.);
        float rim=min(UV.x,1.-UV.x);
        float aa=min(.209,.741*length(fwidth(UV)));
        float wiGL_line=(1.-smoothstep(.0,.006+aa,rim))/(1.+83.*aa);
        wiGL_line*=.094+.87*smoothstep(.469,.647,cut.g+.072*melt.g);
        float wear=smoothstep(.586,.862,head*.224+root*.252+melt.g*.344+cut.b*.418+bubbles.g*.211);
        
        float2 plane=float2(p.x*.723-p.z*.831,p.y)+float2(l.x-l.z,l.y)*.083;
        float slip=dot(plane,float2(.81*sign(wig_seed.r-.5),.456))-.786-.55*(wig_seed.b-.49);
        float hair=abs(slip+.097*(melt.b-.5)+.039*(bubbles.r-.5));
        float chip=1.-smoothstep(.0,.004+.42*min(.013,fwidth(slip)),hair);
        chip*=smoothstep(.429,.695,cut.g)*smoothstep(.276,.383,p.y)*(1.-smoothstep(2.16,2.515,p.y));
        float rough=.143+bubbles.g*.314+melt.r*.138;
        float spec=smoothstep(.848,.993,sat(dot(refl,normalize(float3(.231,.886,.532)))));
        float streak=abs(dot(float3(.484,.297,.333),refl)+.064*(melt.r-.54));
        float shine=spec*rough+.35*(1.-smoothstep(.035,.089,streak));
        float3 glass=lerp(float3(.047,.128,.209),float3(.102,.273,.413),inner*scale);
        glass=lerp(glass,float3(.143,.338,.488),.747*head+.317*root);
        glass+=float3(.68,.826,.887)*(.211*wear+.056*flake+.011*turbulent+.081*chip);
        glass*=1.-trace*(.426+.142*wig_seed.r);
        glass+=float3(.313,.546,.741)*(.452*edge+.299*wiGL_line+shine*.413);
        float hero=smoothstep(623.,624.,wig_seed.w);
        float angle=.651+.392*sat(dot(n,normalize(float3(-.627,.773,-.286))));
        float lane=.935+.239*cos(1.219*wig_pos.z+.368)*(.64+.31*wig_seed.r);
        result=glass*(.347+.653*c)*angle*lane*(.253+.089*wig_seed.b-.064*hero);
        result+=float3(.011,.024,.038)*head;
        result*=.62+.341*smoothstep(.24,1.247,p.y)+.092*sin(wig_pos.z*1.201);
        result+=float3(.03,.049,.067)*pow(edge,1.6)*head;
    }else{
        float glint=.52*edge+.74*pow(sat(refl.y),5.5);
        float cut=smoothstep(.135,.169,wig_local.y);
        float sheen=1.-smoothstep(.0,.076,abs(refl.y+.214*refl.x-.518));
        result=c*float3(.092,.136,.187)*(.735+.315*cut+.424*n.y+glint+sheen*.441);
        if(wig_kind==3)result=c*float3(.183,.164,.136)*(.794+glint+sheen*.724);
        if(wig_kind==2&&abs(wig_local.x)<.112&&abs(wig_local.z)>.498&&abs(wig_local.y-.081)<.019){
            float tick=abs(frac((wig_local.x+.015)*36.)-.5);
            float bar=step(.031,abs(wig_local.x))*step(tick,.172)*step(.56,frac(wig_seed.w*.35488+floor((wig_local.x+.015)*36.)*.389));
            float gem=1.-smoothstep(.011,.016,abs(wig_local.x)+abs(wig_local.y-.081));
            result+=float3(.132,.095,.064)*(bar+gem)*(1.-smoothstep(.75,2.2,length(CAMERA_POSITION_WORLD-wig_pos)));
        }
    }
    if(wig_kind==26){
        
        
        RPSurface rime=rp_surface(c,wig_pos,n,RP_ICE);
        float3 glazing=normalize(lerp(n,rime.normal,.21));
        float3 grazing=reflect(-v,glazing);
        float3 probe0=rp_radiance(31,rp_box(31,wig_pos,grazing,.204),1.514);
        
        
        
        float3 drift=normalize(wig_ray);
        float3 back=normalize(drift*float3(.626,.892,.626)+float3(.0,-.143,.013));
        float2 grain0=wig_seed.rb*.615+wig_seed.gb*.437;
        float deep=1.-smoothstep(.016,.492,length(wig_local.xz+back.xz*.317));
        float top0=smoothstep(1.073,2.593,wig_local.y);
        float heel=1.-smoothstep(.153,.592,wig_local.y);
        float mid0=smoothstep(.247,.717,wig_local.y)*(1.-smoothstep(1.911,2.552,wig_local.y));
        float3 inner0=((float3)(.0));
        float remain=1.;
        for(int i=0;i<3;i++){
            float depth0=.039+.147*float(i)+.032*float(i*i);
            float3 slice=wig_local+back*depth0;
            float2 uv0=float2(.727*slice.x+.527*slice.z,.862*slice.y-.289*slice.z);
            uv0+=float2(.119,-.073)*slice.y+float2(.376,.671)*float(i);
            float4 shape=rp_field(20,uv0*(.342+.089*float(i))+grain0);
            float seam=smoothstep(.235,.941,shape.b)*(.32+.68*smoothstep(-.196,.715,shape.a));
            float facet=smoothstep(-.67,.793,shape.a+.315*shape.g);
            float cut=smoothstep(.061,.582,shape.r-shape.g*.84);
            float gap=_WI_wash.Sample(WI_trilinear_repeat_sampler,uv0*.493+grain0).g;
            float density=smoothstep(.263,.797,gap+.057*float(i));
            float strength=.057*facet+(.049+.174*density)*seam+.024*cut;
            inner0+=float3(.489,.81,.982)*strength*remain*(.912-.19*float(i));
            remain*=.772-.287*seam;
        }
        float facing=sat(dot(n,v));
        float3 tube=float3(wig_pos.x<41.94?36.815:46.334,-15.966,wig_pos.z< -28.342?-35.449:-20.402);
        float3 front=normalize(tube-wig_pos);
        float through=rp_clamp(dot(-v,front));
        float strip=abs(grazing.y-.471-.123*grazing.x+.17*inner0.y);
        float light0=.383*pow(sat(dot(grazing,front)),11.)+.109*(1.-smoothstep(.016,.144,strip))*smoothstep(.0,.63,grazing.y);
        float cool=sat(.427+.577*dot(front,rime.normal));
        float3 scatter=float3(.061,.182,.316)*(cool*.769+through*.48)*(.184+top0+heel*.286);
        float thickness=deep*mid0*facing;
        result*=float3(.806,.85,.885)*(1.-.344*thickness);
        
        
        float travel_loss=exp2(-1.82*thickness-.71*mid0);
        float3 shards=max(((float3)(0.)),inner0-float3(.018,.029,.035));
        result+=scatter*travel_loss*.168+shards*(.211+.127*cool+.143*top0)*(.812-.467*thickness);
        result+=probe0*(.077+.248*edge);
        result+=float3(.069,.343,.517)*(.337*edge+.093*heel)*(.279+.721*cool);
        result+=float3(.762,.94,1.)*(light0*.142+.073*pow(edge,2.))*(.593+.407*cool);
        rime.colour=float3(.129,.285,.384);
        rime.normal=glazing;
        rime.coat=.147;
        rime.rough=.489;
        float3 incident=rp_focus(rime,31,wig_pos,v,.861);
        result+=incident*.117/(1.+1.738*rp_luma(incident));
    }else{
        RPSurface footing=rp_surface(c,wig_pos,n,wig_kind==3?RP_BRASS:RP_STEEL);
        result+=rp_ibl(footing,31,wig_pos,v,1.,.539,.684);
        result+=rp_focus(footing,31,wig_pos,v,.674)*.227;
    }
    float d=length(CAMERA_POSITION_WORLD-wig_pos);
    ALBEDO=lerp(result*shadow,float3(.038,.068,.094),1.-exp2(-.00144*d*sqrt(d)));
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
    float3 f3:TEXCOORD8;
    float4 f4:TEXCOORD9;
    nointerpolation int f5:TEXCOORD10;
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
    o.f0=wig_pos;
    o.f1=wig_ray;
    o.f2=wig_local;
    o.f3=wig_norm;
    o.f4=wig_seed;
    o.f5=wig_kind;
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
    wig_pos=i.f0;
    wig_ray=i.f1;
    wig_local=i.f2;
    wig_norm=i.f3;
    wig_seed=i.f4;
    wig_kind=i.f5;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
