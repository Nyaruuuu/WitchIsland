#ifndef WITCH_ISLAND_PLAQUE
#define WITCH_ISLAND_PLAQUE
#include "Assets/WitchIsland/Art/Shaders/ArtCore.cginc"
sampler2D _Inscription;
float4 _Inscription_TexelSize;
struct WIPlatePoint
{
    float4 position : POSITION;
    float3 normal : NORMAL;
    float4 pigment : COLOR0;
    float4 coordinates : TEXCOORD0;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct WIPlateScreen
{
    float4 clip : SV_POSITION;
    float3 world : TEXCOORD0;
    float3 normal : TEXCOORD1;
    float4 paint : TEXCOORD2;
    float4 uv : TEXCOORD3;
    UNITY_VERTEX_OUTPUT_STEREO
};
WIPlateScreen PlateV(WIPlatePoint v)
{
    UNITY_SETUP_INSTANCE_ID(v);
    WIPlateScreen o;
    UNITY_INITIALIZE_OUTPUT(WIPlateScreen,o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    o.clip=UnityObjectToClipPos(v.position);
    o.world=mul(unity_ObjectToWorld,v.position).xyz;
    o.normal=UnityObjectToWorldNormal(v.normal);
    o.paint=v.pigment;
    o.uv=v.coordinates;
    return o;
}
float WI_Granule(float3 p)
{
    p=frac(p*float3(.1031,.11369,.13787));
    p+=dot(p,p.yzx+19.19);
    return frac((p.x+p.y)*p.z);
}
float WI_Stone(float3 p)
{
    float3 a=floor(p),b=frac(p);
    b=b*b*(3.-2.*b);
    float x=lerp(lerp(WI_Granule(a),WI_Granule(a+float3(1,0,0)),b.x),
                 lerp(WI_Granule(a+float3(0,1,0)),WI_Granule(a+float3(1,1,0)),b.x),b.y);
    a.z+=1;
    float y=lerp(lerp(WI_Granule(a),WI_Granule(a+float3(1,0,0)),b.x),
                 lerp(WI_Granule(a+float3(0,1,0)),WI_Granule(a+float3(1,1,0)),b.x),b.y);
    return lerp(x,y,b.z);
}
float4 PlateF(WIPlateScreen i) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    float night=WI_GetNight(),ice=WI_GetIce();
    float kind=i.uv.z;
    float id=i.uv.w;
    float3 p=i.world;
    float3 v=normalize(_WorldSpaceCameraPos-p);
    float3 n=normalize(i.normal);
    float3 albedo=GammaToLinearSpace(i.paint.rgb);
    float activity=id<.5?0:(id<1.5?night:(id<2.5?ice:0));
    float3 signal=id<1.5?float3(1,.46,.090):float3(.23,.84,1.35);
    float metal=0;
    float gloss=.06;
    float3 glow=0;
    float3 dx=ddx(p),dy=ddy(p);
    float lod=1-smoothstep(.002,.018,max(length(dx),length(dy)));
    if(kind<1.5)
    {
        float broad=WI_Stone(p*15.);
        float fine=lerp(.5,WI_Stone(p*185.),lod);
        if(kind<.5)
        {
            float seam=1.-smoothstep(.002,.055,abs(broad+fine*.058-.457));
            albedo*=.64+broad*.53+fine*.22+lod*seam*.33;
        }
        else
        {
            metal=.88;
            gloss=.59+.18*fine;
            albedo*=.79+.18*broad+.17*fine;
            albedo=lerp(albedo,float3(.066,.127,.099),smoothstep(.61,.93,broad*.69+fine*.31)*.49);
        }
    }
    else if(kind<2.5)
    {
        float2 uv=i.uv.xy;
        float4 surface=tex2D(_Inscription,uv);
        float h=surface.a;
        float2 texel=_Inscription_TexelSize.xy;
        float2 slope=float2(tex2D(_Inscription,uv+float2(texel.x,0)).a-tex2D(_Inscription,uv-float2(texel.x,0)).a,
                            tex2D(_Inscription,uv+float2(0,texel.y)).a-tex2D(_Inscription,uv-float2(0,texel.y)).a);
        float3 r1=cross(dy,n),r2=cross(n,dx);
        float det=dot(dx,r1);
        float3 gradient=r1*(slope.x*ddx(uv.x)+slope.y*ddx(uv.y))+r2*(slope.x*ddy(uv.x)+slope.y*ddy(uv.y));
        n=normalize(n-.21*lod*sign(det)*gradient/max(abs(det),1e-10));
        albedo=surface.rgb;
        metal=.51*h;
        gloss=.43+.37*h;
        // Give lettering a warm return in dark rooms. The ice and night
        // medallions additionally pick up the actual local world uniforms.
        glow=albedo*(.21+.36*night)*h;
        glow+=signal*activity*h*.18;
    }
    else if(kind<3.5)
    {
        gloss=.82;
        glow=albedo*(.19+.38*night);
    }
    else
    {
        gloss=.9;
        glow=albedo*.27+signal*activity*1.62;
    }
    float3 key=normalize(float3(-.54,.81,-.23));
    float hemi=.5+.5*n.y;
    float diffuse=.51+.34*hemi+.51*saturate(dot(n,key));
    float3 ambient=lerp(float3(1.01,.99,.97),float3(.34,.43,.665),night);
    float3 back=reflect(-v,n);
    float edge=pow(1-saturate(dot(v,n)),4);
    float spec=pow(saturate(dot(back,key)),lerp(13.,87.,gloss));
    float sky=smoothstep(-.13,.47,back.y);
    float horizon=exp(-abs(back.y-.13)*13.);
    float3 warm=lerp(float3(1,.805,.62),float3(.683,.807,1),night);
    float3 glossColor=lerp(float3(.046,.045,.052),albedo,metal);
    float3 sheen=(.18+.33*sky+.49*horizon)*glossColor*gloss*.61;
    sheen+=warm*spec*gloss*(.57+metal*1.3);
    sheen+=warm*edge*(.065+.25*gloss);
    float3 original=(albedo*diffuse*ambient+sheen)*i.paint.a+glow;
    return float4(WI_Film(original),1);
}
#endif
