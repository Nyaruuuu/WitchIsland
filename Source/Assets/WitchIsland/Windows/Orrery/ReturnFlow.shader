// Coordinate variant made by Tools/Vault/Cast.py
// Built from House/Depths/flow.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Windows/ReturnFlow"
{
    Properties
    {
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_plate ("plate", 2D) = "white" {}
        [NoScaleOffset] _WI_cells ("cells", 3D) = "white" {}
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
#include "../../Art/Shaders/Chroma.cginc"
#include "../../Art/Shaders/Coordinates.cginc"
Texture2D _WI_grain;
Texture2D _WI_wash;
Texture2D _WI_plate;
Texture3D _WI_cells;
float3 _WI_visitor;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_at;
static float3 wig_nrm;
static float3 wig_local;
static int wig_fabric;


static const int rp_joinery[32]={
    RP_WOOD,RP_STAVE,RP_IRON,RP_BRASS,RP_STONE,RP_ROCK,RP_LIME,RP_CLOTH,
    RP_VELVET,RP_HIDE,RP_SLATE,RP_CHINA,RP_VELVET,RP_PAPER,RP_LEAF,RP_GLASS,
    RP_PAINT,RP_PAINT,RP_GLASS,RP_LIME,RP_GLASS,RP_GLASS,RP_PAPER,RP_SLATE,
    RP_ICE,RP_STEEL,RP_ICE,RP_STEEL,RP_IRON,RP_WET,RP_WATER,RP_LIME};
bool rp_is_body(int rpv_stock){
    return rpv_stock<18||rpv_stock>21;
}

RPSurface rp_under_finish(RPSurface r,float3 ink,float3 macro_n,int stock,float alloy,float relief){
    bool worked=stock==2||stock==3||stock==25||stock==27||stock==28;
    if(worked){
        float seal=clamp(.85-alloy,.11,.79);
        r.colour=lerp(ink,r.colour,.57-seal*.26);
        r.metal=lerp(r.metal,alloy,.418+.261*seal);
        r.rough=clamp(r.rough+.093*seal,.119,.976);
    }else if(relief<1.){
        r.colour=lerp(ink,r.colour,relief);
    }
    r.normal=normalize(lerp(macro_n,r.normal,sqrt(relief)));
    return r;
}

float sq(float x){return x*x;}
float sat(float x){return clamp(x,0.,1.);}
float power2(float2 d){return dot(d,d);}
float power3(float3 d){return dot(d,d);}
float lobe(float3 n,float3 dir){return sat(dot(n,normalize(dir)));}
float glint(float3 n,float3 v,float3 l,float f){return pow(sat(dot(n,normalize(v+normalize(l)))),f);}
float hot(float3 p,float3 source){return power3(source-p);}
float shadow(float3 p){
    float3 d=p-WI_FootValue;
    return 1.-.598*exp2(-17.8*power2(d.xz)-6.*abs(d.y));
}
float soot(float3 p,float3 n,float3 origin,float3 scale,float step_len){
    float near=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*1.21*n)/scale).r;
    float far=_WI_cells.Sample(WI_linear_clamp_sampler,(p-origin+step_len*3.04*n)/scale).r;
    return clamp(1.063-near*.685-far*.633,.289,1.);
}
float dust_hash(float2 a){
    float3 t=frac(a.xyx*float3(.12391,.10643,.1361));
    t+=dot(t,t.yxz+33.46);
    return frac(t.x*t.y+t.z*t.x);
}
float upper(float u,float start,float end){return 1.-smoothstep(start,end,u);}
float3 baseink(float3 a){return a*a*(.834+.166*a);}
float3 textile(float3 c,float2 uv,float3 p,float3 n,out float metal,out float gloss,out float rough){
    int m=wig_fabric;
    float3 al=baseink(c);
    float2 q=abs(n.y)>.672?p.xz:(abs(n.x)>.707?p.zy:p.xy);
    float3 brush=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.417).rgb;
    float3 hue=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.1471+brush.rg*.026).rgb;
    metal=0.;
    gloss=.08;
    rough=hue.g;
    if(m==0||m==1||m==15){
        float2 wood=uv*float2(.316,.481);
        if(m==1)wood=uv.yx*float2(.286,.51);
        float3 a=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood).rgb;
        float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,wood*float2(2.78,2.23)+.341).rgb;
        float figure=1.+(a.r-.491)*(m==15?.842:1.061)+(b.r-.5)*.38;
        float cut=smoothstep(.53,.69,a.r*.714+b.r*.286);
        gloss=(m==15?.631:.199)*(.633+.49*figure);
        rough=.7*a.r+.3*b.r;
        al*=lerp(float3(.89,.857,.873),float3(1.146,1.065,.934),a.g);
        al*=max(.153,figure+.173*cut+.22*(hue.g-.505));
    }else if(m==2||m==3||m==25||m==27){
        metal=m==3?.923:m==25?.882:.624;
        gloss=m==3?.86:m==25?.634:.413;
        float3 oxide=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.337+brush.br*.018).rgb;
        float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(.611,1.58)+((float2)(.39))).rgb;
        al*=.604+.422*hue.g+.283*oxide.b+.26*(brush.g-.36)+.264*(scratch.r-.53);
        float rust=upper(.4*oxide.g+.36*scratch.g+.24*hue.g,.186,.349);
        al=lerp(al,al*float3(.51,.797,.822)+float3(.031,.027,.016),rust*.657);
        rough=.44*oxide.g+.36*scratch.g+.2*brush.g;
        gloss*=max(.31,1.+(rough-.5)*1.479);
    }else if(m==7||m==8||m==9||m==12||m==13){
        float weft=dot(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(1.57,2.035)).rg,float2(.7,.3));
        al*=.819+.198*weft+.165*hue.g;
        al+=al*upper(brush.r,.2,.62)*.026;
        gloss=m==9?.314:.07;
        if(m==8||m==12)al*=.856+.32*_WI_wash.Sample(WI_trilinear_repeat_sampler,q*4.).r;
    }else if(m==10){
        gloss=.416;metal=.317;
        al*=.811+.437*hue.g+.23*(_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,uv*.518).b-.47);
    }else if(m==22){
        float4 art=_WI_plate.Sample(WI_trilinear_clamp_aniso4_sampler,uv);
        if(art.a<.46)discard;
        al=baseink(art.rgb)*al;
        gloss=.061;
    }else if(m==4){
        float2 grid=q*float2(2.089,4.716);
        grid.x+=.5*WI_Mod(floor(grid.y),2.);
        grid+=(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*.921).gb-.48)*float2(.027,.059);
        float2 v=frac(grid);
        float seam=min(min(v.x,1.-v.x)*1.98,min(v.y,1.-v.y));
        float r=dust_hash(floor(grid));
        float fade=upper(length(fwidth(q)),.037,.183);
        float bed=lerp(1.,smoothstep(.011,.044,seam),fade);
        al*=.73+.38*r+.42*(hue.g-.42)+.316*(brush.g-.502);
        al*=lerp(float3(1.165,.839,.797),float3(.889,1.041,1.14),dust_hash(floor(grid)+.462));
        al*=.528+.468*bed;
        al*=1.+.594*(v.y-.5)*bed*fade*upper(seam,.043,.117);
        gloss=.129;
    }else if(m==5||m==6||m==23||m==24||m==29){
        float3 frost=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.567+brush.rg*.046).rgb;
        float mark=.48*hue.g+.31*brush.g+.21*frost.g;
        gloss=m==23?.247:.108;
        al*=.928+.73*(mark-.38)+.246*(frost.b-.492)+.243*(_WI_wash.Sample(WI_trilinear_repeat_sampler,q*1.69).r-.528);
        if(m==24){
            al=lerp(baseink(c),al,.48);
            gloss=.428;
        }
        if(m==29)al*=lerp(float3(.98,.743,.64),float3(.817,1.138,.926),smoothstep(.29,.641,hue.g));
    }else if(m==11){
        gloss=.523;
    }else if(m==14){
        al*=.711+.588*brush.g;
    }
    return max(al,((float3)(.0001)));
}

float rp_linear_lamp(float3 eye,float3 normal0,float3 offset,float3 axis,float span,float softness){
    float3 ray=reflect(-eye,normal0);
    float c=dot(ray,axis);
    float u=(c*dot(ray,offset)-dot(axis,offset))/max(.006,1.-c*c);
    float3 q=offset+axis*clamp(u,-span,span);
    float t=dot(ray,q);
    float3 err=q-t*ray;
    float blur=.044+(.015+.141*softness*softness)*max(.017,t);
    float miss=dot(err,err)/(blur*blur);
    return smoothstep(.0,.17,t)*(.76*exp2(-miss)+.24*exp2(-.116*miss))/(1.+.042*dot(q,q));
}
float3 gleam(float3 n,float3 v,float3 al,float metal,float gloss,float texture_phase,float3 k){
    float3 refl=reflect(-v,n);
    float edge=pow(sat(1.-dot(n,v)),3.15);
    float contour=abs(refl.y-.04+.11*refl.x+.17*refl.z+.129*(texture_phase-.5));
    float sky=smoothstep(.215,.561,refl.y);
    float face=.25+.37*sky+.68*upper(contour,.032,.137)+.26*smoothstep(.612,.672,refl.y);
    float3 spec=lerp(((float3)(.224)),al*1.626+.196,metal);
    return gloss*(k*(edge*.43+float3(.118,.148,.19)*face)*spec);
}
void WI_GVertex(){
    wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz; wig_at.z-=51.;
    wig_nrm=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_local=VERTEX;
    wig_fabric=int(round(COLOR.a*255.));
}

float mirror_lamp(float3 p,float3 v,float x,float y,float spread,float rough){
    float3 ray=float3(x,y,6.103+sign(v.z)*spread)-p;
    float2 u=normalize(ray.xz);
    float r=power2(u-normalize(v.xz));
    float h=abs(normalize(ray).y-v.y);
    float core=exp2(-91.*r-.208*abs(x-p.x)-5.42*h);
    float pen=exp2(-47.*r-.207*abs(x-p.x)-4.68*h);
    return (.17+.881*rough)*(.91*core+.091*pen);
}
void WI_GFragment(){
    float3 p=wig_at+float3(0.,21.6,0.);
    float3 look=normalize(CAMERA_POSITION_WORLD-float3(0,0,51.)-wig_at);
    float length0=length(CAMERA_POSITION_WORLD-float3(0,0,51.)-wig_at);
    float rush=UV.y;
    float time=TIME*(.168+.946*rush);
    float2 a=p.xz;
    float slow=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,a*.097+time*float2(.157,.063)).g;
    float center=slow-.5;
    float2 tex0=float2(a.x+time+.194*center,a.y+center*.522);
    float3 fast=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,tex0*float2(.416,.133)).rgb;
    float m=fast.g-.508;
    float3 b=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,float2(.263*(a.x+.753*time)+.125*m,.166*a.y+.076*center+.045*time)).rgb;
    float wave=sin((a.x+time*.473)*9.06+8.23*center+6.*b.g+.76*sin(3.472*p.z-.79*time));
    float fold=sin((a.x+time)*16.52+6.39*fast.g+9.832*b.g+.71*sin(7.56*p.z-.91*time));
    float skin=.46*fast.g+.268*slow+.271*b.g;
    float3 mirror=reflect(-look,normalize(float3(.193*m+.061*fold+.034*wave,1.,.159*(b.g-.491)+.038*wave)));
    float4 current=rp_field(RP_WATER,float2(a.y*.311,a.x*.167+time*.201));
    float4 eddy=rp_field(RP_WATER,float2(a.y*.507-time*.048,a.x*.311+time*.347));
    float3 slope=normalize(float3(.161*current.g+.084*eddy.g+.039*wave,1.,.124*current.r+.077*eddy.r));
    mirror=normalize(lerp(mirror,reflect(-look,slope),.641));
    float fade=1.-smoothstep(7.611,27.71,length0);
    float lamp=mirror_lamp(p,mirror,48.589,1.138,2.778,skin);
    lamp+=mirror_lamp(p,mirror,55.217,1.138,2.778,skin);
    lamp+=mirror_lamp(p,mirror,34.386,1.763,4.52,skin);
    lamp+=mirror_lamp(p,mirror,38.594,1.763,4.52,skin);
    lamp+=mirror_lamp(p,mirror,p.x>60.?71.64:28.239,p.x>60.?1.434:.282,2.443,skin);
    float d=abs(p.z-6.103);
    float f=smoothstep(.481,1.649,d);
    float wiGL_line=smoothstep(.51,.72,skin)*smoothstep(.761,.96,.44*wave+.56*fold);
    float sparkle=pow(sat(1.-look.y),2.);
    float3 al=lerp(float3(.0011,.0023,.0014),float3(.0087,.0143,.0107),smoothstep(.34,.711,skin));
    float lightshaft=upper(abs(mirror.y-.348+.126*b.g+.026*wave),.031,.142);
    al+=float3(.063,.093,.069)*lightshaft*(.046+.395*slow)*sparkle;
    al+=float3(.299,.376,.337)*(.19+.322*fade)*wiGL_line;
    al+=float3(.017,.013,.008)*lamp*skin*(.186+sparkle*.824);
    al*=1.-.72*f;
    float wash0=sat(f*.439+rush*.616+upper(abs(p.x-66.563+.2*fast.g),.163,.655)*.783);
    float mark=smoothstep(.51,.692,skin*.586+.414*fast.g+fold*.036);
    al+=float3(.086,.128,.111)*wash0*wash0*mark*(.628+.362*rush);
    float key=smoothstep(.343,.592,fast.g)*smoothstep(.805,.978,.387*wave+.613*fold);
    float oldlight=exp2(-.026*sq(p.x-49.673)-.41*sq(d-.354));
    al+=float3(.152,.177,.144)*key*key*(.317+.965*oldlight);
    float mat=smoothstep(.514,.62,.563*slow+.437*b.g+.101*m)*smoothstep(1.111,1.997,d-.211*center);
    al=lerp(al,float3(.021,.053,.009)*(.53+skin),mat*(.858-.618*rush));
    float oil=.29+.71*smoothstep(.312,.666,b.g+.026*wave);
    float glade=exp2(-.016*sq(p.x-52.32)-.467*sq(d-.184));
    al*=float3(.76,.832,.719)*oil;
    al+=glade*float3(.026,.036,.019)*(.6+.277*skin+.072*fold);
    al+=rush*(.218+.777*mark)*float3(.016,.031,.017);
    al+=float3(.192,.208,.187)*smoothstep(.909,.994,fold)*smoothstep(.428,.736,fast.r+.17*m)*(.677-.44*rush)*(.085+.58*glade+.217*fade);
    
    
    float3 ripples=_WI_wash.Sample(WI_trilinear_repeat_sampler,float2(p.x*.27+.073*TIME+center*.116,p.z*.687)).rgb;
    float swash=sin(8.26*p.x+1.674*time+.357*sin(p.z*6.2+slow)+2.397*m+1.149*center+1.256*ripples.r);
    float band=exp2(-sq(p.z-6.061+sin(p.x*3.356+time)*.286)*6.331);
    float strand=smoothstep(.276,.671,.643*fast.g+.357*b.g+.135*sin(7.455*p.z+2.766*p.x));
    float edge_mask=smoothstep(1.03,1.59,d+.134*slow);
    float slit=smoothstep(.925,.99,swash)*(.471+.743*strand)+.284*smoothstep(.721,.988,swash);
    al*=float3(.841,.856,.904)*(.656+.385*oil);
    al+=float3(.136,.177,.155)*(slit*(.276+.424*smoothstep(.213,.937,ripples.g))+.012*wave)*strand*strand*(.12+.881*band)*(.39+.722*fade);
    al+=float3(.031,.056,.013)*smoothstep(.47,.652,.41*slow+.355*fast.g+.235*ripples.g)*edge_mask;
    al*=.352+.647*soot(p,float3(0.,1.,0.),float3(27.52,-1.97,-1.22),float3(45.08,6.958,12.544),.098);
    float fresnel0=pow(1.-sat(dot(look,slope)),3.);
    float3 ray0=rp_box(32,wig_at,mirror,.226);
    float3 wet=rp_radiance(32,ray0,1.344+smoothstep(.0,12.,length0));
    float line0=smoothstep(.359,.884,current.b+.351*eddy.a);
    
    
    float broken=smoothstep(.332,.921,line0+.137*wave);
    float gust=rp_clamp(.177+.767*fresnel0);
    float rayHit=rp_clamp(lamp*1.91);
    float3 reflected=wet/(1.+rp_luma(wet)*3.38);
    al+=reflected*(.026+.088*fresnel0)*(.454+.546*fade)*(.38+.62*broken);
    al+=float3(.002,.007,.005)*(.112+.491*line0)*(.274+.65*band);
    float shore=exp2(-4.36*sq(d-1.186+.21*wave));
    float lit=exp2(-.323*sq(p.x-48.589))+.794*exp2(-.379*sq(p.x-55.217));
    float stripe=smoothstep(.424,.811,.38*fast.g+.336*slow+.371*ripples.g+.133*wave);
    float streak=shore*lit*stripe*stripe*gust*rayHit;
    al+=float3(.137,.087,.034)*lamp*gust*(.113+.884*broken*stripe);
    al+=float3(.041,.027,.011)*streak;
    al+=float3(.004,.014,.009)*fresnel0*(.091+.468*line0)*(.156+.741*band);
    al*=shadow(wig_at);
    ALBEDO=lerp(al,float3(.019,.026,.027),1.-exp2(-.000584*length0*sqrt(length0)));
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=p;
    
    WI_FootValue=actor.w>.5?p:_WI_visitor; WI_FootValue.z-=51.;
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
    o.f0=wig_at;
    o.f1=wig_nrm;
    o.f2=wig_local;
    o.f3=wig_fabric;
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
    wig_at=i.f0;
    wig_nrm=i.f1;
    wig_local=i.f2;
    wig_fabric=i.f3;
    WI_GFragment();
    
    float3 finalColour=WI_Film((ALBEDO+EMISSION));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
