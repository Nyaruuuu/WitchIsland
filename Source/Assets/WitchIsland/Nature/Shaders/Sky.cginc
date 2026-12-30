// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
#include "Assets/WitchIsland/Art/Shaders/ArtCore.cginc"
#if !defined(WI_SKY_RETURN)
float _WI_SubmergedSky;
float3 WI_SeaMist(float depth,float elevation)
{
    float3 haze=lerp(float3(.006,.091,.124),float3(.002,.013,.041),WI_GetNight());
    haze*=.25+.75*exp2(-.12*depth);
    haze*=.58+.42*smoothstep(-.72,.6,elevation);
    return haze;
}
#endif
float _WI_AerialSea;
Texture2D _WI_clouds;
Texture2D _WI_wash;
#if defined(WI_SKY_RETURN)
#include "LakeTint.cginc"
Texture2D _WI_relief;
static const float3 WI_LakeCentre=float3(-220.,-18.6,-10.);
#endif
struct NatureInput
{
    float4 vertex:POSITION;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct NatureOutput
{
    float4 position:SV_POSITION;
    float3 eye:TEXCOORD0;
    UNITY_VERTEX_OUTPUT_STEREO
};
NatureOutput NatureVert(NatureInput w)
{
    NatureOutput o;
    UNITY_SETUP_INSTANCE_ID(w);
    UNITY_INITIALIZE_OUTPUT(NatureOutput,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    o.position=UnityObjectToClipPos(w.vertex);
    #if defined(WI_SKY_RETURN)
    // The same two triangles that defined the lake stencil. Keep the
    // perspective interpolator, but test the depth cleared by LakeMask.
    // Reflected trees, shoreline and visitor already occupy closer pixels.
    float3 p=mul(unity_ObjectToWorld,w.vertex).xyz;
    o.eye=(p-_WorldSpaceCameraPos.xyz)*float3(1,-1,-1);
    #if defined(UNITY_REVERSED_Z)
    o.position.z=0.;
    #else
    o.position.z=o.position.w;
    #endif
    float3 delta=_WorldSpaceCameraPos.xyz*float3(1,1,-1)-WI_LakeCentre;
    if(dot(delta,delta)>=151.*151.||delta.y<=.02)o.position=float4(2.,2.,2.,1.);
    #else
    o.eye=w.vertex.xyz*float3(1,1,-1);
    #endif
    return o;
}










float3 bank_sky(float3 v,float3 sky,float3 m,float3 n,float3 fine){
    if(v.y<.005 || v.y>.549)return sky;
    float angle=atan2(v.x,-v.z);
    float x=angle*(23./6.283185307)+.49;
    float u=x-floor(x);
    float bulge=.009*sin(13.*angle+.477)+.024*sin(5.*angle-.946)+.018*cos(8.*angle);
    float fluting=.017*(n.r-.483)+.049*(fine.g-.48)+.052*(m.b-.5);
    float y=v.y-.188-bulge+fluting;
    float curl=.076*sin(angle*19.)+.061*cos(angle*15.-.44);
    float shape=-5.;
    for(int j=-1;j<2;j++){
        float step0=floor(x)+float(j);
        float r=frac(sin(WI_Mod(step0,23.)*21.115+6.28)*128.71);
        float px=u-.48-float(j)+.283*(r-.47)+.324*(n.r-.494)+.16*(fine.b-.483);
        float cy=-.021+.052*r+.322*curl;
        float2 scale=float2(px/(.184+r*.215),(y-cy)/(.038+.057*r));
        shape=max(shape,1.-dot(scale,scale));
        scale=float2((px+.371)/(.139+.078*r),(y-.009-.31*cy)/(.024+.034*r));
        shape=max(shape,1.-dot(scale,scale));
    }
    float bottom=smoothstep(-.052,-.019,y-.026*curl+.071*(fine.r-.49));
    float detail=.49*(m.g-.486)+.731*(n.g-.493)+.78*(fine.r-.493);
    float border=smoothstep(-.265,.12,shape+detail)*bottom;
    float glow=smoothstep(-.019,.087,y+.143*detail+.023*shape-.103*(m.g-.47));
    float3 down=lerp(float3(.087,.136,.346),float3(.416,.545,1.047),smoothstep(-.073,.034,y+.07*detail));
    float3 crest=lerp(float3(.667,.783,1.126),float3(1.253,1.478,1.691),smoothstep(-.263,.147,detail+.137*y));
    float3 bank=lerp(down,crest,glow);
    return lerp(sky,bank,border*.882);
}
float3 high_clouds(float3 v, float3 base, float sun){
    float2 p=v.xz/(.327+max(.0,v.y)*.811);
    float2 coord=p*float2(.103,.142)+float2(.138,.414);
    float3 a=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord).rgb;
    float3 b=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord*2.61+a.bg*.044).rgb;
    float3 e=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord*6.371+b.rb*.029).rgb;
    float tide=dot(a,float3(.367,.134,.238))+.124*b.g+.178*b.r+.052*e.b+.033*e.r-.044*smoothstep(.34,.837,v.y);
    float edge=smoothstep(.623,.692,tide-.034*(1.-smoothstep(.20,.32,v.y)));
    float WI_GLight=smoothstep(.649,.717,tide+.044*(b.b-.5));
    float crown=smoothstep(.665,.729,tide);
    float3 sky=lerp(float3(.088,.415,1.218),float3(.009,.092,.618),smoothstep(.022,.449,v.y));
    sky+=float3(1.36,1.128,.782)*pow(max(sun,0.),27.);
    sky=lerp(sky,base,.022);
    
    
    float3 streak=_WI_clouds.Sample(WI_trilinear_repeat_sampler,float2(coord.x*.761+coord.y*.321,coord.y*3.539)).rgb;
    sky+=float3(.121,.191,.271)*smoothstep(.492,.84,streak.r*.64+streak.g*.36)*.28;
    sky+=float3(.021,.046,.113)*smoothstep(.548,.72,tide);
    
    
    float2 advance=float2(-.019,.023);
    float3 air0=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord+advance).rgb;
    float3 air1=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord*2.61+advance*2.61+air0.bg*.044).rgb;
    float next=dot(air0,float3(.367,.134,.238))+.124*air1.g+.178*air1.r+.085*e.b;
    float lining=smoothstep(.012,.192,tide-next);
    float billow=smoothstep(.353,.759,.337*e.r+.206*b.r+.457*air1.g);
    
    
    float3 far_air=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord+advance*2.37).rgb;
    float3 detail_air=_WI_clouds.Sample(WI_trilinear_repeat_sampler,coord*6.371+b.rb*.029+advance*.957).rgb;
    float pocket=smoothstep(.572,.782,next+.049*(far_air.r-.47));
    float relief=.619*(b.b-air1.b)+.343*(e.g-detail_air.g)+.327*(a.g-air0.g);
    float fold=smoothstep(-.094,.259,relief+.193*(billow-.553)+.167*(crown-.5));
    float veil=smoothstep(.036,.132,tide-.618);
    float shaded=smoothstep(.049,.823,pocket*(1.-fold*.738)+.175*(1.-billow));
    float ledge0=.32*WI_GLight+.16*billow+.31*fold+.21*lining;
    float3 bottom=lerp(float3(.152,.262,.596),float3(.412,.666,1.102),.32+.68*ledge0);
    float3 ceiling=lerp(float3(.646,.836,1.263),float3(1.714,1.639,1.523),smoothstep(.27,.92,ledge0));
    float3 mist=lerp(bottom,ceiling,clamp(.827-.891*shaded+.136*veil,.067,.968));
    mist+=float3(.947,.806,.565)*lining*(.468+.532*max(.0,sun))*(.649+.351*fold);
    mist+=float3(.097,.119,.205)*smoothstep(.42,.671,detail_air.r)*(.66-.479*veil);
    float silver_edge=smoothstep(.072,.254,relief+lining*.138)*(1.-smoothstep(.731,.823,tide));
    mist+=float3(.372,.33,.205)*silver_edge;
    mist*=lerp(float3(.888,.93,1.076),float3(1.113,1.071,.986),smoothstep(.174,.673,ledge0));
    sky=lerp(sky,mist,edge*.974);
    sky=bank_sky(v,sky,a,b,e);
    sky=lerp(sky,float3(.654,.865,1.062),1.-smoothstep(.006,.146,v.y));
    return sky;
}

float3 scatter(float2 tile){
    float3 p=frac(tile.xyx*float3(.1031,.11369,.13787));
    p+=dot(p,p.yzx+19.19);
    return frac((p.xxy+p.yzz)*p.zyx);
}
float3 stars(float2 sheet,float size,float chance){
    float2 place=sheet*size;
    float3 seed=scatter(floor(place));
    float2 offset=(frac(place)-(.15+.70*seed.xy))/(size*.000605);
    float luma=clamp((seed.z-chance)/(1.-chance),0.,1.);
    float core=dot(offset,offset);
    float vivid=luma*luma;
    float intensity=.92*exp2(-core/(.63+.81*vivid))+.05*exp2(-core*.078);
    intensity+=.154*vivid*vivid*exp2(-min(offset.x*offset.x,offset.y*offset.y)*1.35-core*.14);
    return lerp(float3(.523,.689,1.),float3(1.,.901,.748),seed.y)*luma*intensity;
}

float4 NatureFrag(NatureOutput incoming):SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(incoming);
    float3 EYEDIR=normalize(incoming.eye);
    float3 POSITION=_WorldSpaceCameraPos.xyz*float3(1,1,-1);
    #if defined(WI_SKY_RETURN)
    POSITION.y=2.*WI_LakeCentre.y-POSITION.y;
    #endif
    float3 COLOR=0.;
    #if !defined(WI_SKY_RETURN)
    // Only the main sky. The reflected eye intentionally sits below
    // the water and must continue to see the original cloud layer.
    [branch] if(_WI_SubmergedSky>.5&&POSITION.y< -56.)
        COLOR=WI_SeaMist(-56.-POSITION.y,EYEDIR.y);
    else
    #endif
    {

    float3 v=normalize(float3(-1.,1.,-1.)*EYEDIR);
    float sy=max(.01,v.y);
    float2 u=v.xz/(.58+sy)*.85;
    float3 waves=_WI_wash.Sample(WI_trilinear_repeat_sampler,u).rgb;
    float3 colors=lerp(float3(.946,1.23,1.38),float3(.204,.553,.984),pow(sy,.821));
    float mask=smoothstep(.57,.905,waves.r*.891+waves.b*.083+waves.g*.148);
    colors=lerp(colors,float3(1.039,1.28,1.34),mask*.713);
    float WI_GLight=dot(v,normalize(float3(5.7,14.83,3.47)));
    colors+=float3(1.,.931,.742)*pow(max(0.,WI_GLight),24.)*.652;
    colors+=float3(1.,.964,.895)*smoothstep(.9988,.99987,WI_GLight)*.91;
    float3 dark=float3(.023,.059,.149)*(1.1-.54*sy)+float3(.023,.033,.047)*mask;
    if(WI_GetNight()>.002){
        float2 sheet=v.xz/(1.+max(v.y,0.));
        float3 glints=stars(sheet,39.,.715)*2.68+stars(sheet+4.19,84.,.712)*.341;
        
        
        float3 eddy=_WI_wash.Sample(WI_trilinear_repeat_sampler,sheet*.287+float2(.71,.281)).rgb;
        float3 brume=_WI_wash.Sample(WI_trilinear_repeat_sampler,sheet*.969+.049*eddy.gb).rgb;
        float3 detail=_WI_wash.Sample(WI_trilinear_repeat_sampler,sheet*3.233+brume.rg*.012).rgb;
        float dust=smoothstep(.337,.708,.449*eddy.r+.264*brume.r+.074*detail.g+.213*brume.b);
        float ribbon=exp(-3.26*pow(abs(sheet.x+.58*sheet.y-.241+.262*(eddy.b-.5)),2.));
        float clear=smoothstep(.162,.639,sy);
        float3 ink=lerp(float3(.0018,.0041,.012),float3(.014,.046,.142),dust);
        ink+=float3(.026,.089,.266)*ribbon*dust*dust;
        ink+=float3(.026,.009,.054)*smoothstep(.53,.773,brume.b)*ribbon;
        dark=lerp(dark*.624,ink*.81,clear);
        glints+=stars(sheet+34.326,137.,.568)*(.291+.466*ribbon)*clear;
        glints+=stars(sheet-12.443,267.,.814)*(.061+.091*dust)*clear;
        dark+=float3(.012,.017,.032)*ribbon*dust*clear*(.35+.65*brume.b);
        dark+=glints*smoothstep(.215,.698,v.y)*(1.-.718*mask);
        float cloudline=smoothstep(.495,.713,dot(eddy,float3(.57,.129,.143))+.179*brume.r+.112*detail.g);
        dark=lerp(dark,float3(.016,.038,.093)+cloudline*float3(.025,.033,.088),.73*(1.-smoothstep(.073,.519,sy)));
    }
    colors=lerp(colors,dark,WI_GetNight());
    {
        float2 past=abs(POSITION.xz-float2(-28.22,4.86))-float2(10.54,10.24);
        float ext=smoothstep(.0,6.,max(POSITION.y-9.,max(past.x,past.y)));
        float3 day=high_clouds(EYEDIR,colors,dot(EYEDIR,normalize(float3(-.544,.919,.488))));
        #if !defined(WI_SKY_RETURN)
        float3 farSky=colors;
        #endif
        colors=lerp(colors,day,ext*(1.-WI_GetNight()));
        colors=lerp(colors,float3(.026,.064,.162),ext*WI_GetNight()*(1.-smoothstep(.0,.108,EYEDIR.y)));
        
        
        #if !defined(WI_SKY_RETURN)
        float phase=WI_GetNight();
        float skirt=(1.-smoothstep(.0,.108,EYEDIR.y))*ext*ext;
        colors+=_WI_AerialSea*(phase*(1.-phase)*skirt)*(day-farSky);
        #endif
        float3 origin=float3(-249.,-175.,187.);
        float3 right=float3(.52156,0.,.853215);
        float3 plane=float3(.853215,0.,-.52156);
        float plane_ray=dot(plane,EYEDIR);
        float dist=dot(plane,origin-POSITION);
        if(abs(plane_ray)>.012&&plane_ray*dist>0.&&WI_GetNight()<.999){
            float3 q=POSITION-origin+EYEDIR*(dist/plane_ray);
            float radius=length(float2(dot(q,right),q.y));
            float d=(radius-217.)*.107;
            float3 bands=.51+.49*cos(6.2831853*(float3(.369,.048,-.216)-d));
            float paint=(1.-smoothstep(.217,.639,abs(d)))*smoothstep(178.,193.,q.y)*(1.-.68*smoothstep(.679,1.24,colors.r));
            paint*=1.-smoothstep(206.,423.,abs(dist));
            paint*=smoothstep(.03,.29,abs(plane_ray))*ext*(1.-WI_GetNight());
            float3 lightband=min(colors,float3(1.09,1.12,1.139))*float3(.569,.643,.691)+.653*bands+.054;
            colors=lerp(colors,lightband,paint*.715);
        }
        float moon=dot(normalize(float3(-.88,.512,.312)),EYEDIR);
        colors+=ext*WI_GetNight()*float3(.725,.914,1.38)*(1.851*smoothstep(.99974,.99984,moon)+.29*exp2((moon-1.)*184.));
    }
    COLOR=colors;

    }
    #if defined(WI_SKY_RETURN)
    [branch] if(_WI_PoolRelay<.5){
        float2 hit=POSITION.xz+incoming.eye.xz;
        float floorY=_WI_relief.SampleLevel(WI_linear_clamp_sampler,hit/1025.+.5,0.).r;
        COLOR=WI_LakeTint(COLOR,max(.0,WI_LakeCentre.y-floorY),EYEDIR.y*EYEDIR.y,WI_GetIce());
    }
    #endif
    return float4(WI_Film(COLOR),1.);
}
