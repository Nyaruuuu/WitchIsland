// Built from House/U/L/Materials/interior.gdshader by Tools/Art/bridge.py. Source masks and coordinates are preserved.
Shader "WitchIsland/Architecture/U_L_interior_s74"
{
    Properties
    {
        _WI_stock ("stock", Float) = 0
        [NoScaleOffset] _WI_oak ("oak", 2D) = "white" {}
        [NoScaleOffset] _WI_nap ("nap", 2D) = "white" {}
        [NoScaleOffset] _WI_litho ("litho", 2D) = "white" {}
        [NoScaleOffset] _WI_floor_map ("floor_map", 2D) = "white" {}
        [NoScaleOffset] _WI_reflected ("reflected", 2D) = "white" {}
        [NoScaleOffset] _WI_sky ("sky", 2D) = "white" {}
        [NoScaleOffset] _WI_nacre ("nacre", 2D) = "white" {}
        [NoScaleOffset] _WI_grain ("grain", 2D) = "white" {}
        [NoScaleOffset] _WI_damask ("damask", 2D) = "white" {}
        [NoScaleOffset] _WI_lenticels ("lenticels", 2D) = "white" {}
        [NoScaleOffset] _WI_paper_shadow ("paper_shadow", 2D) = "white" {}
        _WI_feet ("feet", Vector) = (0.0,30.0,0.0,0)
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
#include "Assets/WitchIsland/Windows/IslandDoorFrame.cginc"
#include "../Coordinates.cginc"
float _WI_stock;
Texture2D _WI_oak;
Texture2D _WI_nap;
Texture2D _WI_litho;
Texture2D _WI_floor_map;
Texture2D _WI_reflected;
Texture2D _WI_sky;
Texture2D _WI_nacre;
Texture2D _WI_grain;
Texture2D _WI_damask;
Texture2D _WI_lenticels;
Texture2D _WI_paper_shadow;
float3 _WI_feet;
float _WI_AfterDark,_WI_HasAfterDark;
static float3 WI_FootValue;
static float3 wig_wp;
static float3 wig_wn;


float3 paper_tone(float3 c){
    return lerp(c,((float3)(dot(c,float3(.24,.63,.13)))),.147);
}
float3 cool_fill(float3 body,float3 radiance) {
    float3 t=lerp(float3(.069,.076,.107),float3(.029,.037,.067),WI_GetNight());
    return paper_tone(radiance)*.82+body*t;
}

void WI_GVertex(){wig_wp=VERTEX;wig_wn=WI_Mul(MODEL_NORMAL_MATRIX,NORMAL);}
float sq(float v){return v*v;}
float glassy(float d,float size){return 1./(1.+sq(d/size));}

void WI_GFragment(){
    float3 base=COLOR.rgb;
    float gloss=clamp(dot(NORMAL,VIEW),0.,1.);
    float edge=pow(1.-gloss,3.22);
    float3 wview=(WI_Mul(INV_VIEW_MATRIX,float4(VIEW,0.))).xyz;
    float3 reflection=reflect(-wview,normalize(wig_wn));
    float h=wig_wp.y;
    float x=abs(wig_wp.x);
    float z=wig_wp.z;
    float3 add=((float3)(0.));
    float rough=.71;
    float shine=.237;
    float metal=0.;
    float ao=1.;
    float3 soil=_WI_floor_map.Sample(WI_trilinear_clamp_sampler,wig_wp.xz/float2(14.,28.)+.5).rgb;
    float at_edge=clamp(max((x-4.65)*.473,(abs(z)-10.871)*.497),0.,1.);
    float2 fixed_uv=float2(wig_wp.x-wig_wp.z*.73,wig_wp.y+.422*wig_wp.z);
    if(((int)_WI_stock)<2 || ((int)_WI_stock)==9){
        float3 fiber=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(.641,1.11)).rgb;
        float3 streak=_WI_oak.Sample(WI_trilinear_repeat_aniso4_sampler,UV*float2(1.176,3.045)+fiber.xy*.0051).rgb;
        float groove=(fiber.x-.516)*1.22+(streak.r-.511)*.971;
        float paste=smoothstep(.541,.856,fiber.y*.886+streak.z*.267+edge*.093);
        float flake=smoothstep(.628,.744,streak.y*.53+fiber.z*.396+streak.x*.257);
        base*=max(.323,1.+groove+.184*(fiber.z-.492));
        base=lerp(base,base*float3(.637,.692,.676),paste*.73);
        base+=float3(.051,.019,.006)*flake;
        float sheen=glassy(reflection.y-.7,.321);
        rough=.557+(fiber.y-.525)*.24+paste*.109;
        shine=.267;
        float3 wax=lerp(float3(.016,.005,.003),float3(.057,.029,.009),edge);
        add=(.201+.671*sheen)*wax*(1.097-paste*.455)*(.85+.3*fiber.g);
        if(((int)_WI_stock)==1){
            rough=.451+(fiber.x-.5)*.267;
            shine=.376;
            float2 local=wig_wp.xz+reflection.xz*clamp((2.406-h)/max(reflection.y,.001),.0,19.);
            float dx=abs(local.x)-1.433;
            float dz=min(abs(local.y-6.132),min(abs(local.y+2.378),abs(local.y+7.978)));
            float tint=glassy(dx,.2)*glassy(dz,.26);
            float window=glassy(local.x,1.643)*glassy(local.y+12.71,1.001);
            add+=float3(.136,.067,.024)*tint*(.679+streak.x)+float3(.029,.045,.072)*window*edge;
            base*=float3(.739,.662,.706);
            if(wig_wn.y>.61){
                float i=z>5.?0.:(z< -4.?2.:1.);
                float2 c=i==0.?float2(3.477,8.446):(i==1.?float2(3.399,1.027):float2(4.877,-10.583));
                float2 at=float2(wig_wp.x-c.x*sign(wig_wp.x),c.y-z)/float2(3.28,1.23)+.5;
                float occ=_WI_paper_shadow.Sample(WI_trilinear_clamp_aniso4_sampler,(at+float2(step(.0,wig_wp.x),i))/float2(2.,3.)).r;
                base*=.159+.841*occ;
                add*=occ;
                shine*=occ;
                ao*=.66+.34*occ;
                float ring=clamp(.54+groove*1.52-paste*.9,0.,1.);
                add+=float3(.012,.0051,.0017)*ring*edge*occ;
            }
        }
        ao*=.493+.507*smoothstep(.004,.279,h);
        float darkwood=smoothstep(.907,1.933,x)*smoothstep(1.012,2.013,h);
        if(((int)_WI_stock)==0){
            float face=step(.523,abs(wig_wn.z));
            base*=lerp(float3(.79,.84,.881),float3(.48,.573,.697),darkwood*face);
            add*=1.-.699*face*darkwood;
            
            float case_end=(1.-smoothstep(.021,.173,abs(x-1.69)))*step(.63,abs(wig_wn.x));
            float along=min(abs(z-6.132),min(abs(z+2.378),abs(z+7.978)));
            float wall_light=case_end*(1.-smoothstep(.351,.806,along));
            add+=float3(.049,.019,.013)*wall_light*glassy(h-2.10,1.277)*(.854+groove*1.544);
            float sill_glint=smoothstep(.777,.971,wig_wn.y)*step(2.44,h)*wall_light;
            add+=float3(.061,.026,.011)*sill_glint;
        }
        base*=lerp(((float3)(1.)),float3(.464,.496,.664),smoothstep(4.558,7.147,h));
        add*=1.-smoothstep(3.866,6.478,h)*.736;
        if(((int)_WI_stock)==9){rough=.72;shine=.119;add*=.31;base*=float3(1.,1.064,1.084);}
        if(((int)_WI_stock)==0){
            float deskmin=min(abs(z-8.446),min(abs(z-1.027),abs(z+10.583)));
            float bottom=step(1.717,x)*(1.-smoothstep(.503,.774,deskmin))*(1.-smoothstep(.64,.781,h));
            base*=1.-bottom*.293;
        }
    }else if(((int)_WI_stock)==2 || ((int)_WI_stock)==3 || ((int)_WI_stock)==11){
        float3 patina=_WI_nap.Sample(WI_trilinear_repeat_sampler,fixed_uv*.777).rgb;
        float3 oxide=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,fixed_uv*.416).rgb;
        float stain=smoothstep(.466,.762,patina.r*.262+patina.b*.161+oxide.g*.592);
        base*=1.+.541*(patina.b-.524)+.493*(oxide.r-.521)-stain*.235;
        metal=((int)_WI_stock)==2?.711:.572;
        rough=.397+stain*.226+(patina.x-.488)*.22;
        shine=.443;
        if(((int)_WI_stock)==2){
            base*=lerp(((float3)(1.)),float3(.611,.763,.667),stain);
            add=base*float3(.107,.084,.063)*(.477+edge*1.872);
            add+=float3(.052,.029,.009)*glassy(reflection.y,.251)*(.899-.47*stain);
            if(h>4.2){base*=.785;add*=.534;}
            else{
                
                float band=glassy(reflection.y-.526+.025*oxide.y,.103);
                float trace=glassy(reflection.y+.258,.07);
                float3 catch0=float3(.143,.091,.042)*band+float3(.049,.029,.011)*trace;
                float hot=glassy(reflection.x-.494,.073)*glassy(reflection.y-.754,.29);
                float gap=max(.0,.842-stain*.68+patina.x*.237);
                add+=gap*(catch0+float3(.389,.251,.126)*hot)*(.76+.978*edge);
                add*=.937+.317*patina.y;
            }
        }else if(((int)_WI_stock)==11){
            base*=float3(.981,1.052,1.121);
            add=base*float3(.156,.176,.187);
            metal=.367;
        }
    }else if(((int)_WI_stock)==4 || ((int)_WI_stock)==5){
        float3 stone=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*.557).rgb;
        float3 dots=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*2.768).rgb;
        float3 wash=_WI_sky.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*.173).rgb;
        float2 relief=_WI_nacre.Sample(WI_trilinear_repeat_sampler,wig_wp.xz*.557).xy*2.-1.;
        float speck=smoothstep(.611,.719,stone.g*.321+dots.r*.625+wash.r*.136);
        float var0=(stone.r-.511)*1.627+(dots.x-.52)*.864+(wash.x-.57)*.54;
        base*=max(.41,1.+var0-speck*.192);
        base*=lerp(float3(.308,.342,.351),float3(1.161,.954,.685),soil.g);
        base*=.697+.373*soil.b;
        base*=soil.r;
        rough=.481+(stone.g-.5)*.182+speck*.184;
        shine=.297;
        if(wig_wn.y>.82){
            float3 micro=normalize(wig_wn+float3(relief.x,.0,relief.y)*.13);
            NORMAL=normalize((WI_Mul(VIEW_MATRIX,float4(micro,.0))).xyz);
            float3 ray=reflect(-wview,micro);
            float2 hit=wig_wp.xz+ray.xz*(2.406/max(.001,ray.y));
            float dx=abs(hit.x)-1.433;
            float dz=min(abs(hit.y-6.132),min(abs(hit.y+2.378),abs(hit.y+7.978)));
            float gleam=glassy(dx,.111)*glassy(dz,1.684);
            float width=glassy(dx,.314)*glassy(dz,.847);
            add+=float3(.207,.077,.016)*(gleam*.611+width*.532)*(.717+edge)*(1.+var0*.774)*soil.r;
            add+=float3(.011,.009,.012)*edge*soil.r*soil.b;
        }
        if(((int)_WI_stock)==5){base*=.44;add*=.291;}
        ao*=.546+.454*soil.r;
    }else if(((int)_WI_stock)==6 || ((int)_WI_stock)==7){
        float3 weave=_WI_nap.Sample(WI_trilinear_repeat_sampler,UV*.681).rgb;
        float sheen=.21+.743*edge;
        base*=.932+.414*(weave.y-.5)+.589*(weave.x-.5);
        rough=.863;shine=.098;
        if(((int)_WI_stock)==7){
            float3 print0=_WI_damask.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*.722).rgb;
            float emboss=print0.x*.161+weave.z*.083;
            float3 mottle=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,wig_wp.xz*.387).rgb;
            base*=.826+.674*(mottle.y-.483)-emboss+.124*mottle.x;
            base*=float3(1.064,1.134,1.201);
            base*=soil.r*(.491+.586*soil.g);
            ao*=soil.r;
            add=base*.056*sheen;
        }else{
            base*=.769;
            add=base*float3(.078,.139,.208)*sheen;
        }
    }else if(((int)_WI_stock)==8){
        float2 st=float2(wig_wp.x+wig_wp.z,wig_wp.y);
        float3 pattern=_WI_damask.Sample(WI_trilinear_repeat_aniso4_sampler,st*float2(1.398,.93)).rgb;
        float3 plaster=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,st*.387).rgb;
        float3 stain=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,st*1.97).rgb;
        float velvet=pattern.x*.527+pattern.g*.214;
        base*=max(.23,1.+(plaster.r-.524)*1.335+(stain.r-.53)*.511-.463*velvet);
        base+=float3(.051,.018,.006)*max(0.,pattern.b-pattern.x)*.441;
        base*=float3(.712,.753,.693)*(.634+.357*smoothstep(.86,4.373,h));
        base*=1.-.379*smoothstep(4.87,6.918,h);
        rough=.71-.376*velvet;
        shine=.187;
    }else if(((int)_WI_stock)==10){
        float2 wiGL_line=float2(wig_wp.x*.906+wig_wp.z,h*3.64+.173*wig_wp.z);
        float3 skin=_WI_grain.Sample(WI_trilinear_repeat_sampler,wiGL_line*float2(.528,.444)).rgb;
        float3 cut=_WI_grain.Sample(WI_trilinear_repeat_sampler,UV*float2(.556,1.088)+skin.xz*.016).rgb;
        float3 tear=_WI_nap.Sample(WI_trilinear_repeat_sampler,fixed_uv*1.57).rgb;
        float3 silver=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,fixed_uv*1.667).rgb;
        float dark=smoothstep(.583,.696,skin.r*.521+cut.g*.534+tear.z*.147);
        float moss=smoothstep(.559,.737,tear.r*.552+silver.b*.584);
        float chip=smoothstep(.653,.754,skin.g*.77+cut.b*.277+silver.g*.18);
        base=lerp(base,base*float3(.64,.862,.78)+float3(.029,.026,.017),moss);
        base*=max(.273,.819+.736*(skin.r+cut.r-1.)+.892*(silver.r-.534)+.838*(tear.b-.541)+chip*.746-dark*.416);
        base*=.555+.484*smoothstep(.042,.445,h);
        add=base*float3(.073,.044,.027);
        shine=.084;rough=.872;
        base*=float3(.681,.775,.868);
        add*=.698;
        float2 bole=float2(UV.x*.98,wig_wp.y*.979+.019*sin(wig_wp.x*15.41+wig_wp.z*17.31+wig_wp.y*5.73));
        float3 lent=_WI_lenticels.SampleBias(WI_trilinear_repeat_aniso4_sampler,bole,-.16).rgb;
        float3 rind=_WI_lenticels.Sample(WI_trilinear_repeat_aniso4_sampler,bole*float2(1.86,2.032)+skin.xz*.013).rgb;
        float raised=smoothstep(.457,.85,lent.r*.731+rind.r*.456);
        float patchy=smoothstep(.364,.744,silver.y*.51+skin.y*.449);
        float3 inner=float3(.303,.201,.174);
        base*=clamp(.13+1.01*lent.r+.749*rind.r-.598*lent.g-.374*rind.g,.187,1.76);
        base+=inner*(.34*lent.b+.18*rind.b+.241*raised*patchy);
        add+=inner*(.086*lent.b+.023*raised);
        rough=.879-.285*raised;
        shine=.143;
    }else if(((int)_WI_stock)==12){
        float2 st=wig_wp.xy*float2(.158,.173);
        float3 clouds=_WI_sky.Sample(WI_trilinear_repeat_sampler,st+reflection.xy*.018).rgb;
        float vapor=.443*clouds.x+.502*clouds.g;
        base=float3(.003,.006,.011);
        add=lerp(float3(.009,.019,.034),float3(.034,.058,.093),vapor)*(.584+smoothstep(3.617,8.31,h)*.601);
        
        float2 ray=reflection.xy/max(.039,reflection.z);
        float2 far_hit=wig_wp.xy-ray*z;
        float2 mirror=.5-(far_hit-float2(0.,5.22))/float2(58.75,33.047);
        float2 panel=floor(float2((wig_wp.x+3.337)*4.195,(h-3.47)*4.192));
        float3 bleed=_WI_sky.Sample(WI_trilinear_repeat_sampler,(panel+.5)*.187).rgb;
        float2 jitter=(bleed.xz-.5)*.007+float2(clouds.z-.52,clouds.y-.5)*.0033;
        float3 ghost=_WI_reflected.SampleLevel(WI_trilinear_clamp_sampler,mirror+jitter,1.35+edge*1.8).rgb;
        float2 inside=min(mirror,1.-mirror);
        float mask=smoothstep(.012,.143,min(inside.x,inside.y))*smoothstep(.12,.62,reflection.z);
        add*=(.803+.276*bleed.y)*(1.-.657*WI_GetNight());
        add+=ghost*float3(.246,.312,.389)*(.868+3.127*edge)*mask;
        add+=float3(.05,.036,.035)*edge;
        add+=float3(.014,.014,.023)*glassy(reflection.y+.296,.053)*(.468+.86*bleed.x);
        shine=0.;rough=.981;metal=.0;
    }else{
        float3 spot=_WI_litho.Sample(WI_trilinear_repeat_aniso4_sampler,fixed_uv*2.213).rgb;
        float hot=.51+gloss*.697;
        add=float3(1.811,1.19,.735)*(.673+spot.g*.515+(spot.r-.492)*2.95)*hot;
        if(((int)_WI_stock)==14)add=float3(8.,5.6,2.91);
        base=((float3)(.003));rough=.762;shine=.0;
    }
    if((((int)_WI_stock)==4 || ((int)_WI_stock)==7 || ((int)_WI_stock)==1) && WI_FootValue.y<1.25 && h<=WI_FootValue.y+.04){
        float2 dd=wig_wp.xz-WI_FootValue.xz;
        float mah=abs(WI_FootValue.y-h);
        float weight=dot(dd,dd)/(.027+mah*.136);
        float near_shoe=1.-(.76*exp(-weight)+.216*exp(-weight*.21))*(1.-smoothstep(.008,.476,mah));
        base*=near_shoe;
        add*=near_shoe;
    }
    ao*=(1.-(.112*at_edge));
    AO=ao;
    if(((int)_WI_stock)==4){
        float lamp_pool=smoothstep(.136,.868,soil.g);
        base*=float3(.561,.6,.604)+float3(.17,.142,.097)*lamp_pool;
        base*=1.-smoothstep(8.173,11.211,z)*.118;
        add*=.642;
        add+=COLOR.rgb*float3(.115,.09,.068)*lamp_pool*soil.r*(.489+.669*soil.b);
        float polish_mark=glassy(x-.128,.524)*glassy(z-6.047,1.674);
        add+=float3(.017,.006,.002)*polish_mark*soil.r;
    }
    float3 wash=max(base,((float3)(0.)));
    float3 rp_p=(WI_Mul(INV_VIEW_MATRIX,float4(VERTEX,1.))).xyz;
    float3 rp_v=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),VIEW));
    float3 rp_n=normalize(WI_Mul(((float3x3)(INV_VIEW_MATRIX)),NORMAL));
    int skin=RP_WOOD;
    if(((int)_WI_stock)==1)skin=RP_VARNISH;
    if(((int)_WI_stock)==2)skin=RP_BRASS;
    if(((int)_WI_stock)==3||((int)_WI_stock)==11)skin=RP_IRON;
    if(((int)_WI_stock)==4)skin=RP_MARBLE;
    if(((int)_WI_stock)==5)skin=RP_STONE;
    if(((int)_WI_stock)==6||((int)_WI_stock)==7)skin=RP_VELVET;
    if(((int)_WI_stock)==8)skin=RP_CLOTH;
    if(((int)_WI_stock)==10)skin=RP_BARK;
    if(((int)_WI_stock)==12)skin=RP_GLASS;
    RPSurface rp_m=WI_LeafSubstrate(wash,rp_p,rp_n,skin,((int)_WI_stock)==0||((int)_WI_stock)==1||((int)_WI_stock)==9);
    if(((int)_WI_stock)==0||((int)_WI_stock)==1||((int)_WI_stock)==9)rp_m=rp_boards(rp_m,wash,rp_p,rp_n,UV);
    if(((int)_WI_stock)<13){
        wash=rp_m.colour;
        NORMAL=normalize(WI_Mul(((float3x3)(VIEW_MATRIX)),rp_m.normal));
        rough=lerp(rough,rp_m.rough,lerp(.575,.254,rp_m.metal));
        metal=lerp(metal,rp_m.metal,.249);
        AO=rp_m.cavity*ao;
    }
    ALBEDO=paper_tone(wash);
    METALLIC=metal;
    ROUGHNESS=clamp(rough+(((int)_WI_stock)==4?.041:.0),.04,1.);
    SPECULAR=((int)_WI_stock)==4?shine*.694:shine;
    EMISSION=cool_fill(wash,add);
    if(((int)_WI_stock)<13){
        
        
        float3 daylight=float3(.037,.056,.096)*(.2+.8*rp_clamp(dot(rp_n,normalize(float3(.34,.62,-.761)))));
        float window=smoothstep(4.6,12.,-z)*(.063+.937*(1.-WI_GetNight()));
        float shelf=1.-smoothstep(.492,4.927,h);
        EMISSION+=wash*ao*(daylight*(.27+window)+float3(.044,.023,.016)*shelf*soil.r*(1.-rp_clamp(rp_n.y)));
        EMISSION+=rp_ibl(rp_m,24,rp_p,rp_v,ao,.772,.746);
        float3 window_key=rp_focus(rp_m,24,rp_p,rp_v,ao);
        EMISSION+=window_key*(.448-.186*smoothstep(.5,.98,rp_n.y));
        
        
        if(((int)_WI_stock)==4||((int)_WI_stock)==1){
            float3 ray=reflect(-rp_v,rp_m.normal);
            float3 hit=wig_wp+ray*clamp((2.406-h)/max(ray.y,.012),.0,24.);
            float stretch=((int)_WI_stock)==4?.47:.27;
            float lamp=glassy(abs(hit.x)-1.43264,stretch);
            float pairs=glassy(hit.z-6.132,1.33)+glassy(hit.z+2.378,1.21)+glassy(hit.z+7.978,1.337);
            float streak=smoothstep(.056,.419,ray.y)*lamp*pairs;
            EMISSION+=float3(.094,.05,.024)*streak*(.224+.776*edge)*ao*rp_m.cavity;
        }
        if(((int)_WI_stock)==0||((int)_WI_stock)==2||((int)_WI_stock)==9||((int)_WI_stock)==10){
            float along=glassy(z-6.132,2.48)+glassy(z+2.378,2.21)+glassy(z+7.978,2.27);
            float ledge_return=along*glassy(x-1.433,2.19)*glassy(h-2.406,1.82);
            EMISSION+=sqrt(wash)*ledge_return*float3(.051,.026,.012)*ao*rp_m.cavity;
        }
    }
}
void WI_ReceiveContact()
{
    float4 actor=WI_Contact();
    float3 p=actor.xyz;
    p=mul(unity_WorldToObject,float4(WI_G(p),1)).xyz*float3(1,1,-1);
    
    WI_FootValue=actor.w>.5?p:_WI_feet;
}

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
    float3 f1:TEXCOORD6;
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
    o.f0=wig_wp;
    o.f1=wig_wn;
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
    wig_wp=i.f0;
    wig_wn=i.f1;
    WI_SkinAt(i.src); WI_GFragment();
    
    float3 finalColour=WI_Film(lerp(WI_Shade(i.src),FOG.rgb,saturate(FOG.a)));
    return float4(finalColour,1);
}
            ENDCG
        }
    }
    Fallback Off
}
