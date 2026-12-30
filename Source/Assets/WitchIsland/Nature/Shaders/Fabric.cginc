// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Instances.cginc"
#if defined(WI_STEM_BATCH)
// The only instance page using Fabric is Sprouts / Mushrooms / plain.
static const float _WI_cloth=15.;
#else
float _WI_cloth;
#endif
Texture2D _WI_vellum;
static float3 wig_wp;
static float3 wig_n0;
static float wig_diff;
static float3 wig_tones;
static float3 wig_dusk;
static float wig_high;
static float wig_dapple;

















void WI_GVertex(){

    wig_wp=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;
    wig_n0=normalize(WI_Mul(MODEL_NORMAL_MATRIX,NORMAL));
    wig_tones=COLOR.rgb;
    wig_diff=COLOR.a;
    wig_dusk=_WI_shade.SampleLevel(WI_trilinear_clamp_sampler,((wig_wp.xz/1024.333+.5)*(3073./3076.)),0.).rgb;
    wig_high=wig_wp.y-y_at(wig_wp.xz);
    if(((int)_WI_cloth)==7&&VERTEX.y<1.271&&dot(MODEL_MATRIX[3].xz,MODEL_MATRIX[3].xz)>1.){
        float k=1.-smoothstep(-.024,1.16,VERTEX.y);
        wig_wp.y+=k*clamp(y_at(wig_wp.xz)-MODEL_MATRIX[3].y,-2.36,1.53);
        wig_high=wig_wp.y-y_at(wig_wp.xz);
    }
    wig_dapple=1.-smoothstep(.22,.959,wig_dusk.r)*.905*(1.-smoothstep(.5,8.,wig_high));
    
    if(((int)_WI_cloth)==9 || (((int)_WI_cloth)==7&&UV.y< -15.9)){
        wig_wp.y+=max(0.,2.027-1.811*length(MODEL_MATRIX[1].xyz));
    }
    if(((int)_WI_cloth)==8||((int)_WI_cloth)==9||((int)_WI_cloth)==14){
        float sway=.061*max(.0,VERTEX.y-1.)*min(.171,2.41/max(.1,length(_WI_island_view-wig_wp)));
        wig_wp.x+=sway*sin(TIME*1.27+wig_wp.x*.426+wig_wp.z*.286);
        POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_wp,1.));
    }else POSITION=WI_Mul(WI_Mul(PROJECTION_MATRIX,VIEW_MATRIX),float4(wig_wp,1.));
}
float hash(float2 a){
    float3 b=frac(a.xyx*float3(.1099,.1059,.0977));
    b+=dot(b,b.yxz+33.44);
    return frac((b.x+b.z)*b.y);
}

void WI_GFragment(){
    if((((int)_WI_cloth)==7||((int)_WI_cloth)==8||((int)_WI_cloth)==9||((int)_WI_cloth)==14)&&inside_walk(wig_wp))discard;
    float3 p=wig_wp;
    float3 v=normalize(_WI_island_view-p);
    float3 n=normalize(wig_n0);
    float len=length(p-_WI_island_view);
    float3 al=pigment(wig_tones);
    float sun=wig_dapple;
    float lumout=wig_dusk.b;
    float3 dusk_light=((float3)(0.));
    float ao=wig_diff;
    float gloss=0.;
    float halo=.0;
    float foliage=0.;
    float3 from_glass=((float3)(10.));
    float post_wood=0.;
    float glass_size=.0;
    if(((int)_WI_cloth)==0||((int)_WI_cloth)==3||((int)_WI_cloth)==5){
        int2 lamp_ix=clamp(((int2)(floor(.5*p.xz+256.))),((int2)(0)),((int2)(511)));
        float4 wick0=_WI_rose_wicks.Load(int3(lamp_ix,0));
        float2 hop=p.xz-(((float2)(lamp_ix))*2.-511.)-wick0.xz;
        from_glass=float3(hop.x,p.y-wick0.y,hop.y);
        glass_size=wick0.a;
        float radius0=length(hop);
        post_wood=(1.-smoothstep(.46,.61,radius0))*smoothstep(.212,.279,radius0);
        post_wood*=step(.1,wick0.a)*(1.-step(.8,wick0.a))*(1.-smoothstep(.38,.47,from_glass.y));
    }
    if(((int)_WI_cloth)==8||((int)_WI_cloth)==9||((int)_WI_cloth)==14){
        foliage=1.;
        float2 plane=p.xz+float2(.535,.841)*p.y;
        float2 plane2=float2(p.x-.79*p.z,p.y+.37*p.x);
        float project=smoothstep(.12,.83,abs(n.z+n.x*.773));
        float3 cg=lerp(_WI_paper.Sample(WI_trilinear_repeat_sampler,plane*.216).rgb,_WI_paper.Sample(WI_trilinear_repeat_sampler,plane2*.216).rgb,project);
        float3 leaf=lerp(_WI_paper.Sample(WI_trilinear_repeat_sampler,plane*.587+cg.gr*.083).rgb,_WI_paper.Sample(WI_trilinear_repeat_sampler,plane2*.587+cg.gr*.083).rgb,project);
        float3 stipple=lerp(_WI_paper.Sample(WI_trilinear_repeat_sampler,plane*2.167+leaf.rg*.12).rgb,_WI_paper.Sample(WI_trilinear_repeat_sampler,plane2*2.167+leaf.rg*.12).rgb,project);
        float n1=cg.r*.31+leaf.g*.287+leaf.r*.234+stipple.g*.169;
        float nl=dot(n,SUN);
        float woody=smoothstep(.057,.673,cg.r+leaf.g*.457-.274);
        float band=smoothstep(.43,.558,n1+.16*nl);
        al*=.626+.512*band+.29*(cg.g-.41)+.37*(leaf.g-.44);
        al*=lerp(float3(.784,.779,.913),float3(1.10,1.044,.945),woody);
        al=lerp(al,al*float3(1.38,1.27,.692),smoothstep(.65,.78,n1+nl*.129)*.89);
        al*=1.-.28*(1.-smoothstep(.294,.50,n1+.15*nl));
        n=normalize(n+float3(stipple.g-.5,.23+leaf.g-.5,leaf.r-.5)*.81);
        halo=sq(1.-sat(dot(v,n)))*smoothstep(-.07,.89,nl)*.082;
    }else if(((int)_WI_cloth)==2){
        float2 a=UV*float2(.446,.8945);
        float3 stone=_WI_paper.Sample(WI_trilinear_repeat_sampler,a*.41).rgb;
        float3 fine=_WI_paper.Sample(WI_trilinear_repeat_sampler,a*float2(1.162,.683)+stone.gr*.111).rgb;
        float3 grit=_WI_paper.Sample(WI_trilinear_repeat_sampler,a*float2(3.1,1.84)).rgb;
        float seed=hash(float2(floor(a.y),73));
        a.x+=seed*.771;
        a+=((stone.rg-.5)*float2(.031,.045)+(fine.gr-.5)*.024+(grit.bg-.5)*.012);
        float k=hash(floor(a));
        float2 u=frac(a);float2 e=min(u,((float2)(1.))-u);
        float corner=(1.-smoothstep(.017,.063,e.x+e.y))*.028;
        float joint=min(e.x*1.79,e.y)-corner-.009*grit.b;
        float f=clamp(fwidth(a.y)*.61,.001,.41);
        float rim=smoothstep(.006-f,.034+f,joint);
        float top=(1.-smoothstep(.021,.068,joint))*rim;
        al*=.821+.383*k+.316*(stone.g-.52)+.328*(fine.g-.51)+.19*(grit.g-.493);
        al*=lerp(float3(.701,.991,1.043),float3(1.219,.897,.794),hash(floor(a)+.245));
        al=lerp(al*.204,al,rim);
        al*=1.+top*(u.y-.5)*1.56;
        float green=smoothstep(.527,.737,(.65*stone.r+.24*fine.r+.11*grit.r)+.134*(1.-rim)+.242*(1.-smoothstep(.1,3.6,wig_high)));
        al=lerp(al,float3(.067,.152,.036)*(.478+fine.g),green*.738);
        al*=float3(1.023,1.105,1.045);
        al+=float3(.036,.043,.019)*grit.g*rim;
        ao*=.653+.347*smoothstep(-.38,4.278,wig_high);
        n=normalize(n+float3(.0,1.,.0)*top*(u.y-.5)*.911);
        sun=lerp(wig_dapple,1.,smoothstep(.891,4.08,wig_high));
        gloss=.048;
    }else if(((int)_WI_cloth)==11){
        float2 u=p.xz*1.13+p.y*float2(1.17,-.71);
        float3 cell=_WI_paper.Sample(WI_trilinear_repeat_sampler,u*.368).rgb;
        float3 twig=_WI_paper.Sample(WI_trilinear_repeat_sampler,u*1.937+cell.gr*.154).rgb;
        al*=.635+.466*cell.r+.356*smoothstep(.27,.746,twig.g);
        al*=lerp(float3(.71,.838,1.03),float3(1.409,1.221,.841),smoothstep(.42,.72,cell.g+twig.r*.184-.12));
        float3 tips=_WI_paper.Sample(WI_trilinear_repeat_sampler,u*3.352+cell.br*.207).rgb;
        float blade=smoothstep(.536,.636,tips.g+.383*twig.r-.194);
        al*=.861+.294*blade+.233*(tips.r-.5);
        n=normalize(n+float3(tips.g-.5,.249*blade,twig.g-.5)*.712);
        ao*=.51+.49*smoothstep(.0,1.7,wig_high);
        sun=.407+.593*smoothstep(.16,2.29,wig_high);
    }else if(((int)_WI_cloth)==5){
        al*=lerp(1.359,3.29,WI_GetNight());
        al+=float3(.784,.348,.091)*lerp(.32,1.25,WI_GetNight());
    }else if(((int)_WI_cloth)==0||((int)_WI_cloth)==7||((int)_WI_cloth)==12){
        float2 uv=UV;
        if(((int)_WI_cloth)==0){
            uv=float2(p.y*.43+p.z*.532,p.x*.136);
            if(abs(n.y)>.64)uv=float2(p.x*.648,p.z*.113);
            else if(abs(n.z)<.64)uv=float2(p.y*.49,p.z*.110);
            float2 timber=float2((p.x+p.z*.711)*1.722,p.y*.081);
            uv=lerp(uv,timber,post_wood);
        }
        if(((int)_WI_cloth)==7)uv*=float2(1.96,.166);
        float4 v0=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*.868);
        float4 v1=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*float2(2.3,1.17)+v0.rr*.073);
        float f=clamp(.19*v0.z+.174*v1.b+.32*v0.a+.316*v1.a,.0,1.);
        al*=.756+.417*f+.39*(v0.g-.43)+.181*(v1.g-.39);
        if(((int)_WI_cloth)==7){
            float ink=_WI_paper.Sample(WI_trilinear_repeat_sampler,float2(uv.x*3.1+v0.a*.078,uv.y*.67)).a;
            float rinde=smoothstep(.294,.61,ink*.47+f*.48+v1.r*.136);
            
            float rib=sin(uv.x*51.39+1.392*v1.g+2.37*v0.r+uv.y*1.329);
            float split=.34*rib+.41*ink+.37*v1.g;
            float scuff=smoothstep(.36,.698,v0.r+.209*v1.a);
            float keep=1.-smoothstep(18.,58.,len);
            al*=1.+keep*(.379*(rinde-.5)-.36*(1.-smoothstep(.093,.184,split))*scuff+.29*smoothstep(.513,.831,split)*scuff);
            al*=.68+.453*rinde+.19*(v0.r-.51);
            al=lerp(al,al*float3(.631,.987,1.203),.517);
            float3 tiny=_WI_paper.Sample(WI_trilinear_repeat_sampler,p.xz*.43+float2(.61,.45)*p.y).rgb;
            al*=.893+.31*tiny.g;
            al=lerp(al,float3(.077,.139,.043),.484*smoothstep(.42,.83,v0.r+.048*v1.b)*(1.-smoothstep(.27,2.7,wig_high)));
            sun*=.863;
        }
        gloss=.046;
    }else if(((int)_WI_cloth)==1||((int)_WI_cloth)==6||((int)_WI_cloth)==13||((int)_WI_cloth)==16){
        float2 a=p.xz+float2(.418,.851)*p.y;
        float project=smoothstep(.227,.719,abs(n.z+.66*n.x));
        float2 b=float2(p.x*1.2-.577*p.z,p.y)*.771;
        float3 c=lerp(_WI_paper.Sample(WI_trilinear_repeat_sampler,a*.51).rgb,_WI_paper.Sample(WI_trilinear_repeat_sampler,b*.51).rgb,project);
        float3 e=lerp(_WI_paper.Sample(WI_trilinear_repeat_sampler,a*1.72+c.rg*.089).rgb,_WI_paper.Sample(WI_trilinear_repeat_sampler,b*1.72+c.rg*.089).rgb,project);
        al*=.737+.36*c.r+.21*e.g;
        if(((int)_WI_cloth)==6){
            
            float meadow=1.-smoothstep(.66,1.,length((p.xz-float2(-169.,149.))/float2(146.,95.)));
            al+=meadow*(.329+.75*smoothstep(.156,.864,n.y))*float3(.38,.323,.243)*(.748+.336*c.b);
            float blend=smoothstep(.681,.811,c.g+e.r*.203+n.y*.137);
            al=lerp(al,float3(.153,.213,.049)*(.63+c.r),.57*blend*smoothstep(-42.,-18.,p.y));
            ao*=.556+.444*smoothstep(.04,.634,wig_high);
        }
        gloss=.074;
        if(((int)_WI_cloth)==16||((int)_WI_cloth)==6&&p.y< -41.){
            float2 coord=float2(p.x*.111-p.z*.081,p.y*.081+p.z*.023);
            float3 joint=_WI_paper.Sample(WI_trilinear_repeat_sampler,coord+e.rg*.124).rgb;
            float seam=smoothstep(.341,.722,(joint.r+e.g)*.5);
            float damp=1.-smoothstep(-55.226,-48.4,p.y+1.31*(e.g-.5));
            al*=.741+.397*seam+.261*(joint.g-.432);
            al=lerp(al,al*float3(.174,.339,.516),damp*.864);
            float band=1.-smoothstep(.153,1.81,abs(p.y+55.01+1.33*(joint.r-.5)));
            al=lerp(al,float3(.036,.086,.042)*(.48+seam*.87),band*.783);
            n=normalize(n+float3(joint.r-.5,joint.g-.5,.5-e.r)*.36);
            gloss=.073+.29*damp;
        }
    }else if(((int)_WI_cloth)==3||((int)_WI_cloth)==4||((int)_WI_cloth)==10){
        gloss=((int)_WI_cloth)==10?.72:.94;
        float glint=dot(normalize(v+SUN),n);
        al+=float3(.211,.231,.279)*sq(1.-sat(dot(n,v)))*(.41+.39*n.y);
        al+=float3(1.,.7,.362)*smoothstep(.936,.98,glint)*.158;
    }
    if(((int)_WI_cloth)==17)al*=pigment(_WI_vellum.Sample(WI_trilinear_clamp_aniso4_sampler,UV*float2(1.,810./812.)).rgb);
    if(((int)_WI_cloth)!=2){
        ao*=1.-.637*wig_dusk.g*(1.-smoothstep(.0,3.6,wig_high));
        ao*=footshadow(p);
    }
    al=frost_coat(al,rime(p.xz)*smoothstep(.097,.76,n.y)*.93);
    if(((int)_WI_cloth)<8||((int)_WI_cloth)==11||((int)_WI_cloth)==12||((int)_WI_cloth)==13){
        if(len<164.){
            float2 shade_uv=p.xz*.196+float2(.149,-.119)*p.y;
            float3 varnish=_WI_paper.Sample(WI_trilinear_repeat_sampler,shade_uv).rgb;
            float lum=.559*varnish.g+.298*varnish.r+.143*_WI_paper.Sample(WI_trilinear_repeat_sampler,shade_uv*3.19).g;
            float pen=rayed(p,n,sun,smoothstep(.43,.67,lum));
            sun=pen;
            ao*=.737+.264*pen;
        }
    }
    float cabin_shell=.0;
    
    if(p.x>172.274 && p.x<177.552 && p.z> -112.778 && p.z< -108.814 && p.y>5.30 && p.y<9.821){
        float3 k=p-float3(174.,5.433,-110.);
        float day=1.-WI_GetNight();
        float zone=smoothstep(-2.77,-2.499,k.z)*(1.-smoothstep(.865,1.183,k.z));
        zone*=smoothstep(-1.726,-1.479,k.x)*(1.-smoothstep(3.299,3.543,k.x));
        float setback=smoothstep(.0,.71,min(min(k.x+1.601,3.43-k.x),min(k.z+2.58,1.-k.z)));
        
        
        float3 to_room=float3(.866,1.374,-.79)-k;
        cabin_shell=zone*lerp(smoothstep(-.214,.424,dot(n,to_room)),1.,setback)
            *(1.-smoothstep(2.63,3.318,k.y));
        float corner=smoothstep(.047,.978,k.y)+.1;
        float planks=1.-smoothstep(.0,.089,k.y);
        float sky=exp2(-.577*sq(k.x-.74)-.432*sq(k.z-.529));
        float opening=exp2(-1.661*sq(k.x+1.06)-.884*sq(k.z+1.728)-.371*sq(k.y-1.46));
        opening+=exp2(-1.761*sq(k.x-2.911)-.66*sq(k.z+.927)-.366*sq(k.y-1.481));
        float pool=exp2(-sq(k.x-.229)*.796-1.27*sq(k.z+2.143));
        float chest=exp2(-3.29*sq(k.x-2.688)-4.37*sq(k.z+1.92));
        float stool=exp2(-21.*sq(k.x+.481)-21.*sq(k.z+1.353));
        float belts=1.-smoothstep(.0,.047,min(abs(k.y-.944),abs(k.y-1.748)));
        float touches=exp2(-73.*sq(k.x-.124)-120.*sq(k.z+2.07));
        touches+=exp2(-53.*sq(k.x-.897)-83.*sq(k.z+2.11));
        touches+=exp2(-115.*sq(k.x+.381)-124.*sq(k.z+2.16));
        touches+=exp2(-52.*sq(k.x-.897)-89.*sq(k.z+2.36));
        float softwall=1.-.275*(1.-setback)*(1.-.579*corner);
        float fold=1.-planks*sat(.69*pool+.67*chest+.369*stool);
        ao*=lerp(1.,(.665+.147*setback+.041*corner)*softwall,zone);
        float3 wick=float3(-.381,1.14,-2.167)-k;
        float d2=dot(wick,wick);
        float facing=sat(dot(n,normalize(wick)));
        float fleck=.967+.017*sin(3.3*TIME)+.014*sin(7.2*TIME)*cos(1.78*TIME);
        float radius=1.-smoothstep(1.03,2.681,d2);
        float WI_GLight=(.281+.817*facing)*radius/(.189+d2*1.822);
        
        WI_GLight*=.091+.909*smoothstep(.663,.947,k.y);
        WI_GLight*=1.-.588*smoothstep(1.684,1.818,k.y)*smoothstep(2.218,2.314,-k.z);
        float3 warm=float3(1.,.489,.176)*WI_GLight*fleck*lerp(1.131,.821,day);
        dusk_light+=warm*zone;
        dusk_light+=float3(.043,.081,.152)*zone*(.321+.77*sky+.897*opening)*(.22+.78*day);
        dusk_light+=float3(.239,.197,.114)*sky*day*zone+float3(.063,.032,.009)*sky*day*cabin_shell;
        float stripe=rp_leaf_light(p.xz+p.y*float2(.59195,-.531));
        dusk_light+=float3(.79,.552,.281)*zone*day*opening*stripe*sat(.15+dot(n,SUN))*(1.-.389*cabin_shell);
        dusk_light+=float3(.101,.049,.026)*(1.-.611*opening)*day*cabin_shell;
        dusk_light+=float3(.277,.352,.472)*opening*day*(.251+.656*sat(n.y))*zone;
        float side=exp2(-sq((k.x-.589-.487*(-k.z))*.983)-.359*sq(k.z+1.12));
        dusk_light+=float3(.71,.481,.235)*side*planks*day*zone;
        lumout+=.451*exp2(-.526*distance(p,float3(172.864,7.309,-108.722)));
        al*=lerp(1.,fold*(1.-.415*sat(touches)*belts),zone);
        if(((int)_WI_cloth)==0||((int)_WI_cloth)==12){
            float2 uv=abs(n.y)>.772?float2(k.x*.861,k.z*.128):float2(k.y*.894,k.x*.112+k.z*.117);
            float4 wiGL_line=_WI_paper.Sample(WI_trilinear_repeat_sampler,uv*1.717);
            al*=.841+.336*wiGL_line.b+.291*(wiGL_line.a-.477);
            float fine=.5+.5*sin(uv.x*93.+.143*uv.y+4.836*wiGL_line.r);
            al*=.872+.217*fine+.112*(wiGL_line.g-.41);
            if(((int)_WI_cloth)==12)al*=.959+.117*cos(k.x*487.)*cos(k.z*440.);
        }
    }
    int skin=RP_STONE;
    if(((int)_WI_cloth)==0)skin=post_wood>.71?RP_STAVE:RP_WOOD;
    if(((int)_WI_cloth)==3)skin=RP_IRON;
    if(((int)_WI_cloth)==4)skin=RP_BRASS;
    if(((int)_WI_cloth)==6||((int)_WI_cloth)==16)skin=p.y< -53.?RP_WET:RP_ROCK;
    if(((int)_WI_cloth)==7)skin=RP_BARK;
    if(foliage>.5||((int)_WI_cloth)==11)skin=RP_LEAF;
    if(((int)_WI_cloth)==10)skin=RP_GLASS;
    if(((int)_WI_cloth)==12)skin=RP_CLOTH;
    if(((int)_WI_cloth)==13)skin=RP_SLATE;
    if(((int)_WI_cloth)==15)skin=RP_PAINT;
    if(((int)_WI_cloth)==17)skin=RP_PAPER;
    RPSurface face=rp_surface(al,p,n,skin);
    bool forgings=((int)_WI_cloth)==3||((int)_WI_cloth)==4;
    if(forgings){
        
        float worn=smoothstep(.17,.646,face.fleck);
        face.colour=lerp(al,face.colour,((int)_WI_cloth)==3?.417:.553);
        face.rough=clamp(face.rough+(((int)_WI_cloth)==3?.19:.126)*(1.-.673*worn),.225,.824);
        face.metal*=((int)_WI_cloth)==3?.414+.206*worn:.811+.157*worn;
    }
    if(((int)_WI_cloth)==0&&post_wood>.077){
        float4 annual=rp_field(RP_WOOD,float2(p.y*.64,(p.x*.728+p.z*.685)*2.39));
        face.colour*=1.+post_wood*(.327*annual.a-.194*max(.0,annual.b));
        face.rough=clamp(face.rough+.154*annual.b*post_wood,.36,.77);
    }
    if(((int)_WI_cloth)==7){
        
        float4 fib=rp_field(RP_BARK,UV.yx*float2(.48,2.21));
        float bark_band=smoothstep(-.366,.31,fib.a-.55*fib.b);
        face.colour*=lerp(float3(.738,.776,.872),float3(1.272,1.182,1.083),bark_band);
        face.colour+=float3(.009,.012,.013)*bark_band;
        face.colour*=1.-.29*(1.-smoothstep(.038,.832,wig_high));
    }
    n=face.normal;
    al=face.colour;
    ao*=face.cavity;
    float2 projected=rp_sky_shadow(p,n);
    float screen0=rp_dapple(p,projected,sun);
    if(skin==RP_LEAF){
        
        
        float outer=smoothstep(.41,4.73,wig_high)*(.36+.64*sat(dot(n,SUN)));
        screen0=lerp(screen0,(1.-projected.x)*sun,.279*outer);
    }
    sun=screen0*rp_cloud(p)*moving_shade(p);
    ao*=rp_canopy_ao(p,wig_high);
    float3 local_lamp=rp_wick(p,n,v,sat(1.-face.rough+.37*face.metal));
    float actual_wick=lumout*.061+.819*local_lamp.x;
    if(((int)_WI_cloth)==0){
        float post=smoothstep(.021,.139,local_lamp.z);
        float hood=exp2(-4.17*abs(from_glass.y));
        float height_mask=1.-smoothstep(.024,.309,from_glass.y);
        actual_wick*=lerp(1.,.229+.314*hood,post);
        actual_wick*=lerp(1.,.219+.781*height_mask,post);
        al*=1.-post*.226;
    }
    actual_wick=lerp(actual_wick,lumout*.917+local_lamp.x*.413,cabin_shell);
    float3 fill=stain(al,n,sun,ao,actual_wick)+al*dusk_light;
    fill+=float3(1.,.534,.192)*(.133+1.26*WI_GetNight())*(local_lamp.y+local_lamp.z*al*.261);
    fill+=al*float3(.089,.137,.253)*ao*(1.-sun)*(.677+.323*n.y)*(1.-.799*WI_GetNight())*(1.-.713*cabin_shell);
    if(skin==RP_LEAF){
        float4 leaf_patch=_WI_paper.Sample(WI_trilinear_repeat_sampler,p.xz*.176+float2(.156,.211)*p.y);
        float top=smoothstep(-.22,.793,dot(n,SUN)+.381*(leaf_patch.g-.5));
        float thin=sat(.31+.413*leaf_patch.b+.31*face.fleck);
        float2 folio=p.xz+float2(.592,-.531)*p.y;
        float4 widths=_WI_rose_sheet.Sample(WI_trilinear_repeat_aniso4_sampler,float3(folio*.206+float2(.19,.08),18.));
        float clump=smoothstep(.087,.681,top*.531+.44*sun+.234*widths.r-.137*widths.g);
        float lightness=smoothstep(.179,.79,top*sun+.29*clump-.064);
        float3 olive=lerp(float3(.667,.901,1.18),float3(1.207,1.084,.756),clump);
        fill*=olive*(.844+.311*lightness);
        float face_light=smoothstep(.162,.651,dot(n,SUN)+.11*face.fleck);
        float edge_area=rp_square(1.-abs(dot(n,v)))*face_light;
        float3 leaf_return=sqrt(max(((float3)(.0)),al))*float3(.209,.254,.067);
        fill+=leaf_return*(.147*lightness+.83*edge_area+.19*widths.g*face_light)*sun*ao*(1.-.907*WI_GetNight());
        fill+=float3(.005,.016,.027)*(1.-top)*(.36+.64*ao)*(1.-.91*WI_GetNight());
        fill+=rp_scatter(al,n,v,sun,thin,ao);
        fill+=al*float3(.028,.084,.168)*ao*(1.-top)*(.291+.71*sun)*(1.-.81*WI_GetNight());
    }else if(((int)_WI_cloth)!=5){
        if(((int)_WI_cloth)==6||((int)_WI_cloth)==16||((int)_WI_cloth)==1){
            
            
            float margin=1.-smoothstep(.04,6.95,abs(p.y-SEA));
            float below=1.-smoothstep(-.39,.823,n.y);
            float coast=(1.-smoothstep(-47.,-37.,p.y));
            float sea_light=smoothstep(-.21,.751,n.z*.638-n.x*.471);
            float3 sea_return=float3(.031,.176,.184)*(margin*.77+.23)*(.164+.836*sea_light);
            float3 turf_return=float3(.064,.092,.037)*(1.-smoothstep(.15,3.13,wig_high));
            fill+=lerp(turf_return,sea_return,coast)*(.068+sqrt(max(((float3)(.0)),al)))*below*ao*(1.-.846*WI_GetNight());
            float rock_ledge=smoothstep(.244,.672,n.y+.13*face.fleck);
            fill+=float3(.129,.104,.077)*rock_ledge*sun*(.43+.57*ao)*(1.-WI_GetNight());
        }
        int zone=rp_land_zone(p);
        float smooth_mat=sat(face.metal+face.coat);
        float glancing=sq(1.-sat(dot(v,n)));
        float sky_lobe=((int)_WI_cloth)==3?.12+.303*glancing:(((int)_WI_cloth)==4?.239+.383*glancing:.61+.39*smooth_mat);
        fill+=rp_ibl(face,zone,p,v,ao*(.48+.52*sun),.446,sky_lobe)*(1.-.573*cabin_shell);
        float3 sky_rim=float3(.162,.229,.366)*sq(1.-sat(dot(n,v)));
        fill+=sky_rim*ao*(al+.012)*(1.-.721*WI_GetNight());
        float3 gleam=lerp(float3(1.,.91,.776),sqrt(al)+.079,face.metal);
        float catchlight=pow(sat(dot(n,normalize(v+SUN))),lerp(142.,17.,face.rough));
        fill+=gleam*(forgings?(((int)_WI_cloth)==3?.103:.214):(.028+smooth_mat*.62))*(.61*catchlight+.39*smoothstep(.471,.782,catchlight))*sun*(1.-.836*WI_GetNight());
    }
    float peak=pow(max(.001,dot(n,normalize(v+SUN))),34.);
    fill+=float3(1.,.865,.644)*gloss*peak*sun*(1.-.76*WI_GetNight());
    fill+=float3(1.,1.113,.61)*halo*(1.-.912*WI_GetNight());
    if(abs(p.x+180.)<56.&&abs(p.z-18.)<52.){
        float leaf=_WI_paper.Sample(WI_trilinear_repeat_sampler,((int)_WI_cloth)==7 ? UV*float2(1.641,.089) : p.xz*.105+p.y*float2(.044,.056)).r;
        fill=bank_light(fill,p,leaf);
        if(((int)_WI_cloth)==7){
            float2 q=shore_local(p.xz);
            float limb=exp2(-sq((q.x-23.)*.141)-sq((q.y-4.)*.176));
            float edge=dot(n,normalize(float3(-.76,.041,-.61)));
            float beam=smoothstep(.06,.739,edge+leaf*.174)*limb*(1.-smoothstep(-12.,-6.,p.y));
            fill+=beam*float3(.079,.141,.17)*(.081+.751*leaf)*(1.-.856*WI_GetNight());
            float wiGL_line=exp2(-sq((q.x-22.38)*.249)-sq((q.y-2.22)*.581));
            float bar=smoothstep(.292,.626,edge+.214*leaf);
            float glint=smoothstep(.381,.735,leaf+wig_tones.g*.229);
            float planes=sin(UV.x*97.388+sin(UV.y*.582)*.602+.473*leaf);
            float silver=smoothstep(-.519,.421,planes)*smoothstep(.281,.847,glint+.263*bar);
            float gleam=(.041+.219*glint+.287*bar)*wiGL_line*(.27+.674*bar)*(.117+.981*silver);
            gleam*=.621+.727*min(.85,wig_tones.r);
            fill*=1.-.242*wiGL_line*(1.-silver);
            fill+=gleam*lerp(float3(.414,.53,.509),float3(.128,.196,.386)*(.26+.94*WI_GetIce()),WI_GetNight());
        }
    }
    if(((int)_WI_cloth)==3&&glass_size>.1){
        float distance0=length(from_glass);
        float source0=rp_clamp(dot(n,normalize(-from_glass)));
        float lip=pow(rp_clamp(dot(n,v+normalize(-from_glass))*.5),4.);
        float edge=rp_square(1.-rp_clamp(dot(v,n)));
        fill+=float3(1.,.576,.228)*exp2(-8.81*distance0)*(.015+.179*source0+.279*lip+.162*edge)*(.201+.799*WI_GetNight());
    }
    if(((int)_WI_cloth)==5){
        float wall=smoothstep(.076,.891,sat(dot(v,n)));
        float core=lerp(.812,1.216,wall)*(.95+.056*face.fleck);
        float4 haze=rp_field(RP_CHINA,float2(p.x+.717*p.z,p.y)*5.37);
        float height0=abs(from_glass.y)*(glass_size>.78?4.82:12.62);
        float centre=1.-smoothstep(.127,1.29,height0+.145*haze.a);
        float WI_GLight=glass_size>.1?(.366+.431*centre+.041*haze.a+.071*wall):1.;
        fill=al*core*lerp(float3(1.,.991,.946),float3(1.,.898,.763),WI_GetNight());
        fill*=lerp(1.,WI_GLight,.23+.77*WI_GetNight());
    }
    ALBEDO=distance_wash(gate_tone(fill,p),p);
}

struct NatureOutput
{
    float4 svpos:SV_POSITION;
    float2 coords:TEXCOORD0;
    float4 tint:TEXCOORD1;
    float3 wig_wp:TEXCOORD2;
    float3 wig_n0:TEXCOORD3;
    float wig_diff:TEXCOORD4;
    float3 wig_tones:TEXCOORD5;
    float3 wig_dusk:TEXCOORD6;
    float wig_high:TEXCOORD7;
    float wig_dapple:TEXCOORD8;
    #if defined(WI_STEM_BATCH) || defined(LOD_FADE_CROSSFADE)
    nointerpolation float3 wiRank:TEXCOORD15;
    #endif
    UNITY_VERTEX_OUTPUT_STEREO
};
NatureOutput NatureVert(NatureInput source)
{
    NatureOutput o;
    UNITY_SETUP_INSTANCE_ID(source);
    UNITY_INITIALIZE_OUTPUT(NatureOutput,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    if(!WI_SetupRoot(source,false))
    {
        o.svpos=float4(2.,2.,2.,1.);
        return o;
    }
    #if defined(WI_STEM_BATCH)
    // MultiMesh modulates vertex colour by its per-instance pigment.
    // Keep the alpha channel for the original material's occlusion.
    COLOR.rgb*=INSTANCE_CUSTOM.rgb;
    #endif
    WI_GVertex();
    o.wig_wp=wig_wp;
    o.wig_n0=wig_n0;
    o.wig_diff=wig_diff;
    o.wig_tones=wig_tones;
    o.wig_dusk=wig_dusk;
    o.wig_high=wig_high;
    o.wig_dapple=wig_dapple;
    WI_ReflectionWave(wig_wp);
    #if defined(WI_STEM_BATCH)
    o.wiRank=float3(paper_origin(MODEL_MATRIX[3].xz),unity_ObjectToWorld._m11);
    #elif defined(LOD_FADE_CROSSFADE)
    o.wiRank=float3(0.,0.,unity_LODFade.x);
    #endif
    o.svpos=POSITION;
    o.coords=UV;
    o.tint=COLOR;
    return o;
}
float4 NatureFrag(NatureOutput incoming, bool front:SV_IsFrontFace):SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(incoming);
    CAMERA_POSITION_WORLD=WI_G(_WorldSpaceCameraPos);
    TIME=_Time.y;
    COLOR=incoming.tint;
    FRONT_FACING=front;
    FRAGCOORD=incoming.svpos;
    UV=incoming.coords;
    ALPHA=1.;
    #if defined(WI_STEM_BATCH)
    // Both sides address the same root and the same rank tile. Incoming
    // keeps ranks below the cut. Outgoing keeps their exact complement.
    [branch] if(incoming.wiRank.z>1.){
        float rank=paper_screen(FRAGCOORD.xy+incoming.wiRank.xy);
        bool leaving=incoming.wiRank.z>=2.;
        float cut=2.*(incoming.wiRank.z-(leaving?2.:1.));
        clip(leaving?rank-cut:cut-rank);
    }
    #elif defined(LOD_FADE_CROSSFADE)
    float amount=incoming.wiRank.z;
    float rank=paper_screen(FRAGCOORD.xy);
    clip(amount-(amount>0.?rank:-rank));
    #endif
    wig_wp=incoming.wig_wp;
    wig_n0=incoming.wig_n0;
    wig_diff=incoming.wig_diff;
    wig_tones=incoming.wig_tones;
    wig_dusk=incoming.wig_dusk;
    wig_high=incoming.wig_high;
    wig_dapple=incoming.wig_dapple;
    #if defined(WI_WATER_RETURN)
    clip(wig_wp.y-POOL+.024);
    CAMERA_POSITION_WORLD.y=2.*POOL-CAMERA_POSITION_WORLD.y;
    #endif
    WI_GFragment();
    #if defined(WI_WATER_RETURN)
    ALBEDO=WI_LakeReturn(ALBEDO,wig_wp);
    #endif
    return float4(WI_Film(ALBEDO),saturate(ALPHA));
}
