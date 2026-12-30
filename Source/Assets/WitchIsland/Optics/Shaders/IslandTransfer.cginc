// Opaque half-rate angular transport. This is House/Chroma/transport.gd's
// hemisphere, 24 cm contact trace and foliage visibility in camera metres.
// Texture rows are in Unity RT order. The world basis is in House space.
#ifndef WITCH_ISLAND_OPTICAL_TRANSFER
#define WITCH_ISLAND_OPTICAL_TRANSFER
float4 _WI_Projection, _WI_LightTransfer, _WI_ContactVector;
float4 _WI_OpticalEye; // w enables the same-side altitude test
float3 _WI_OpticalRight, _WI_OpticalUp, _WI_OpticalBack;
Texture2D<float4> _WI_Crown, _WI_Castle;
SamplerState WI_linear_clamp_sampler;
Texture2D<float4> _WI_HalfReturn;

float3 Reconstruct(int2 px,float z)
{
    float2 uv=(float2(px)+.5)*_WI_OpticalSize.zw;
    return z*float3((2.*uv-1.)*_WI_Projection.xy+_WI_Projection.zw,-1.);
}
float3 PointAt(int2 px) { return Reconstruct(px,DepthAt(px)); }
float3 LeastDiscontinuity(float3 a,float3 b) { return abs(a.z)<abs(b.z) ? a : b; }
float3 Surface(int2 px,float3 p)
{
    const int2 e=int2(1,0);
    float3 a=LeastDiscontinuity(PointAt(px+e)-p,p-PointAt(px-e));
    float3 b=LeastDiscontinuity(PointAt(px+e.yx)-p,p-PointAt(px-e.yx));
    float3 n=cross(a,b)*sign(_WI_Projection.y);
    return n*rsqrt(max(1.e-18,dot(n,n)));
}

float CastNear(float3 p,float3 n,float noise)
{
    if (_WI_ContactVector.w<.0001 || p.z< -46.) return 0.;
    float3 l=_WI_ContactVector.xyz;
    float incidence=smoothstep(.028,.397,dot(n,l));
    if (incidence<.0001) return 0.;
    float3 origin=p+n*(.0031-.0013*incidence-.00038*p.z);
    float blocked=0.;
    [loop] for (int j=0;j<8;j++)
    {
        float t=(float(j)+.31+.68*noise)*.125;
        float3 swept=origin+l*(.24*t*(.521+.479*t));
        if (swept.z>=-.037)break;
        float2 uv=.5+(.5/_WI_Projection.xy)*(swept.xy/(-swept.z)-_WI_Projection.zw);
        if (any(uv<=0.) || any(uv>=1.))break;
        float hit=-swept.z-DepthAt(int2(uv*_WI_OpticalSize.xy));
        float coverage=smoothstep(.0009,.0049,hit)*(1.-smoothstep(.023,.034,hit));
        blocked=max(blocked,coverage*(1.-smoothstep(.637,1.,t)));
    }
    return blocked*_WI_ContactVector.w*incidence*(1.-smoothstep(21.,46.,-p.z));
}

float4 Hemisphere(int2 px,float3 p,float z,float noise)
{
    if (z>=52. || z<=0. || _WI_LightTransfer.z<=0.)return 0.;
    float radius=.473+min(.49,.016*z);
    float extent=min(99.,radius*_WI_OpticalSize.y*.5/(z*abs(_WI_Projection.y)));
    if (extent<1.43)return 0.;
    float3 n=Surface(px,p);
    float reach=0.,contact=0.;
    float3 bleed=0.;
    float invRadius=rcp(radius*radius);
    float2 v;
    sincos(1.57079632679*noise,v.y,v.x);
    [loop] for (int t=0;t<4;t++)
    {
        float arc=0., horizon=0.;
        [unroll] for (int j=0;j<4;j++)
        {
            float s=(float(j)+.63+.325*frac(noise*6.053+.31*t))*.25;
            int2 q=LimitPixel(px+int2(round(v*(1.+(extent-1.)*s*s))));
            float3 d=Reconstruct(q,DepthInside(q))-p;
            float d2=dot(d,d);
            float falloff=saturate(1.-d2*invRadius);
            float cosine=saturate((dot(n,d)-.00145)*rsqrt(.000009+d2)-.086);
            float projected=cosine*falloff;
            arc=max(arc,saturate(cosine+.026)*saturate(1.-d2/(.276*.276)));
            float visible=max(0.,projected-horizon);
            horizon=max(horizon,projected);
            if (visible>.001)
            {
                float3 incident=max(0.,_MainTex.Load(int3(q,0)).rgb);
                bleed+=incident*(visible/(1.+.553*Luminance(incident)));
            }
        }
        reach+=horizon;
        contact+=arc;
        v=float2(-v.y,v.x);
    }
    float fade=1.-smoothstep(19.,52.,z);
    float ambient=pow(saturate(.25*contact-.026),1.36)*.247;
    return float4(bleed*.25,.25*reach+ambient+CastNear(p,n,noise))*fade;
}

float SkyPortion(float3 p,out float forest)
{
    forest=0.;
    if (p.y<=-33. || p.y>=28.)return 0.;
    float2 root=p.xz/1024.+.5;
    float under=_WI_Crown.SampleLevel(WI_linear_clamp_sampler,root,0.).a;
    if (under<=.083)return 0.;
    float2 sweep=float2(.0038,-.00341);
    float clump=_WI_Crown.SampleLevel(WI_linear_clamp_sampler,root+sweep,0.).a;
    float overhang=_WI_Crown.SampleLevel(WI_linear_clamp_sampler,root-sweep,0.).a;
    if (clump+overhang<=.139)return 0.;
    float margin=smoothstep(-33.,-19.,p.y)*(1.-smoothstep(12.,28.,p.y));
    forest=smoothstep(.083,.728,under)*smoothstep(.139,.91,clump+overhang)*margin;
    float2 q=(p.xz+p.y*float2(.59195,-.531))/1024.+.5;
    int2 ix=clamp(int2(q*5120.),int2(0,0),int2(5119,5119));
    float3 cell=_WI_Crown.Load(int3(ix,0)).rgb;
    float h=dot(cell.rg,float2(204.,.796875))-96.;
    float top=cell.b*127.5-54.;
    float leaf=step(.001,cell.b)*smoothstep(.18,2.,top-p.y);
    float shade=(1.-smoothstep(.1,.68,h-p.y))*(1.-.863*leaf);
    const float3 keyX=float3(.88619537,.40919823,.21728916);
    const float3 keyY=float3(0.,-.46899126,.88320281);
    const float3 keyZ=float3(-.46331174,.78269024,.41561788);
    float2 loc=(float2(dot(p,keyX),dot(p,keyY))+float2(55.,33.))*68.;
    if (all(loc>=1.) && all(loc<float2(8060.,4092.)))
    {
        float2 bits=_WI_Castle.Load(int3(int2(loc),0)).rg;
        float depth=dot(bits,float2(102.,.3984375))-51.2;
        if (depth> -51.199)shade*=smoothstep(-.12,.08,dot(p,keyZ)-depth);
    }
    return shade;
}

float3 Air(float3 ray,float dist,float jitter)
{
    if (_WI_LightTransfer.x<.001 || dist<=1.8)return 0.;
    float3 v=normalize(_WI_OpticalRight*ray.x+_WI_OpticalUp*ray.y+_WI_OpticalBack*ray.z);
    // SkyPortion returns zero sky and zero crown outside this height
    // interval. Only reject a whole ray when BOTH endpoints miss on
    // the same side. The last jittered probe lies before the endpoint.
    float reach=min(49.,dist);
    float eyeY=_WI_OpticalEye.y;
    [branch] if(_WI_OpticalEye.w>.5)
    {
        float tipY=eyeY+v.y*reach;
        [branch] if(max(eyeY,tipY)<-33.002 || min(eyeY,tipY)>28.002)return 0.;
    }
    float stepSize=reach*.1;
    float lit=0.,unlit=0.;
    [loop] for (int i=0;i<10;i++)
    {
        float t=(float(i)+jitter)*stepSize;
        if (t<=1.8)continue;
        float3 p=_WI_OpticalEye.xyz+v*t;
        float crown=0.;
        float sun=SkyPortion(p,crown);
        float density=crown*smoothstep(1.8,8.8,t)*(1.-smoothstep(32.,52.,t));
        lit+=sun*density;
        unlit+=(1.-sun)*density;
    }
    float forward=pow(saturate(dot(v,float3(-.46331174,.78269024,.41561788))),5.);
    float3 key=lerp(float3(1.,.946,.713),float3(.354,.542,.936),_WI_LightTransfer.y);
    float evening=1.-.89*_WI_LightTransfer.y;
    float broken=smoothstep(.074,.41,unlit/max(.001,lit+unlit));
    float depth=lit*stepSize;
    float3 gold=key*lit*(.00095+.0077*forward)*(.126+.874*broken)/(1.+.044*depth);
    float3 haze=float3(.00017,.000346,.000529)*unlit*(.47+.53*broken);
    return (gold+haze)*stepSize*_WI_LightTransfer.x*evening;
}

float4 GatherTransfer(v2f_img i):SV_Target
{
    int2 id=int2(i.uv*ceil(.5*_WI_OpticalSize.xy));
    int2 px=LimitPixel(id*2+1);
    float z=DepthInside(px);
    if (z<=0. || z>=52. && _WI_LightTransfer.x<.001)return 0.;
    float3 p=Reconstruct(px,z);
    float noise=frac(52.982*frac(dot(float2(id),float2(.06711056,.00583715))));
    float4 sh=Hemisphere(px,p,z,noise);
    float3 lit=0.;
    if (z<52.)lit=max(0.,_MainTex.Load(int3(px,0)).rgb);
    float3 local=sh.rgb*(.003+.231*sqrt(min(lit,.62)));
    local/=1.+Luminance(local)/(.0025+.16*Luminance(lit));
    return float4(local+Air(p,length(p),noise),sh.a);
}

// The stencil mirror is rasterised with the original lake geometry. At
// composite time both its colour and full resolution depth are already
// resident. Reject a sample if either endpoint leaves the lake plane so
// the foreground, lily pads, swimmer and shoreline stay in place.
float _WI_PoolBound, _WI_Ice, _WI_NoPoolSky;
Texture2DArray<float4> _WI_PoolWind;
Texture2D<float4> _WI_PoolPaper;
SamplerState WI_trilinear_repeat_sampler;

float3 LakePosition(int2 px,float z)
{
    float3 eye=Reconstruct(px,z);
    return _WI_OpticalEye.xyz+eye.x*_WI_OpticalRight+eye.y*_WI_OpticalUp+eye.z*_WI_OpticalBack;
}

// A bilinear lookup spans four texels. The closest texel alone cannot
// rule out a swimmer, a reed or a bright shore pixel in the other three.
float LakeFootprintGap(float2 uv,float pool)
{
    int2 p=clamp(int2(floor(uv*_WI_OpticalSize.xy-.5)),0,int2(_WI_OpticalSize.xy)-2);
    float4 z=float4(DepthAt(p),DepthAt(p+int2(1,0)),DepthAt(p+int2(0,1)),DepthAt(p+1));
    float y=dot(Reconstruct(p,1.),float3(_WI_OpticalRight.y,_WI_OpticalUp.y,_WI_OpticalBack.y));
    float2 stepY=2.*_WI_OpticalSize.zw*_WI_Projection.xy*float2(_WI_OpticalRight.y,_WI_OpticalUp.y);
    float4 gap=abs(_WI_OpticalEye.y-pool+z*(y+float4(0.,stepY.x,stepY.y,stepY.x+stepY.y)));
    return max(max(gap.x,gap.y),max(gap.z,gap.w));
}

float3 PoolReturn(float3 p,int2 px,float z,float pool,float tolerance,float3 source)
{

    // RP_WATER and the paper sheet use the same world axes, time and
    // frequencies as the liquid branch of Nature/Lake.cginc.
    float wet=saturate(1.-_WI_Ice);
    // Freeze by attenuating the liquid displacement below. Multiplying
    // elapsed play time by a changing wet fraction would rewind every
    // wave through the entire session during a short frost transition.
    float t=_Time.y;
    float2 uv=p.xz*.17;
    float lod=max(0.,log2(max(.01,220.*z*abs(_WI_Projection.y)*_WI_OpticalSize.w)));
    float4 a=_WI_PoolPaper.SampleLevel(WI_trilinear_repeat_sampler,uv*.414+t*float2(.019,.024),max(0.,lod-1.3));
    float4 b=_WI_PoolPaper.SampleLevel(WI_trilinear_repeat_sampler,uv*float2(.93,1.933)-t*float2(.047,.017)+a.rg*.159,lod);
    float4 c=_WI_PoolPaper.SampleLevel(WI_trilinear_repeat_sampler,uv*float2(2.41,3.12)+t*float2(.013,.086)-b.gr*.091,lod+.65);
    float2 tn=(a.gr-.5)*.243+(b.rg-.5)*.187+(c.aa-.5)*.061;
    float2 reach=p.xz*.127;
    float2 turned=float2(.807*reach.x+.591*reach.y,-.591*reach.x+.807*reach.y);
    float4 wind=_WI_PoolWind.SampleLevel(WI_trilinear_repeat_sampler,float3(reach+t*float2(.009,-.029),8.),lod)*2.-1.;
    float4 crosswind=_WI_PoolWind.SampleLevel(WI_trilinear_repeat_sampler,float3(turned*2.46+t*float2(-.027,.061),8.),lod+.8)*2.-1.;
    float2 swash=wind.rg+.482*float2(.807*crosswind.r-.591*crosswind.g,.591*crosswind.r+.807*crosswind.g);
    tn=tn*(.709+.217*_WI_Ice)+swash*.088*wet;
    float fade=(1.-smoothstep(61.,121.,z))*wet*_WI_LightTransfer.w;
    float2 delta=tn*float2(-.034,-.068*sign(_WI_Projection.y))*fade;
    float2 target=(float2(px)+.5)*_WI_OpticalSize.zw+delta;
    float gap=LakeFootprintGap(target,pool);
    float valid=(1.-smoothstep(tolerance,2.*tolerance,gap))*saturate(min(min(target.x,target.y),min(1.-target.x,1.-target.y))*123.);
    float3 shifted=_MainTex.SampleLevel(WI_linear_clamp_sampler,target,0.).rgb;
    float3 colour=lerp(source,shifted,valid);
    // Restore the sky return lost in the darkest reflected foliage.
    float channel=smoothstep(.04,.587,wind.a*.607+crosswind.b*.739);
    float crest=.68*swash.y+.58*crosswind.x+.355*(c.r-.5);
    float streak=smoothstep(.267,.615,crest)*smoothstep(-.059,.51,wind.a+swash.x);
    float shade=1.-smoothstep(.061,.235,Luminance(colour));
    float3 sky=float3(.033,.078,.073)*(.48+1.26*channel)+float3(.144,.178,.162)*streak;
    return colour+sky*shade*fade*(1.-_WI_LightTransfer.y)*(1.-_WI_NoPoolSky);
}

#include "IslandAisle.cginc"
float4 CompositeTransfer(v2f_img i):SV_Target
{
    int2 px=LimitPixel(int2(i.uv*_WI_OpticalSize.xy));
    float4 src=_MainTex.Load(int3(px,0));
    float z=DepthInside(px);
    [branch] if (_WI_PoolBound>.5 && _WI_Ice<.998 && _WI_LightTransfer.w>.0001 && z>.023 && z<121.)
    {
        const float pool=-18.60;
        float3 p=LakePosition(px,z);
        float2 shore=p.xz-float2(-220.,-10.);
        float tolerance=.0016+.000075*z;
        [branch] if(abs(p.y-pool)<=tolerance && all(abs(shore)<=float2(85.,65.)))
            src.rgb=PoolReturn(p,px,z,pool,tolerance,src.rgb);
    }
    if (z<=0. || z>=52. && _WI_LightTransfer.x<.001)
        return _WI_OpticalDebug>2.5 && _WI_OpticalDebug<4.5 ? float4(0,0,0,1) : src;
    int2 cell=px>>1;
    int2 odd=px&1;
    int2 side=odd&cell;
    int2 origin=cell-1+odd-side;
    float2 t=lerp(.5,.19+float2(side)*.62,float2(odd));
    float falloff=rcp(.012+.009*z);
    float4 total=0.;
    float weight=0.;
    int2 high=(int2(_WI_OpticalSize.xy)-1)>>1;
    [unroll] for (int j=0;j<=1;j++)
    [unroll] for (int k=0;k<=1;k++)
    {
        int2 pos=clamp(origin+int2(k,j),int2(0,0),high);
        // The half-rate cell is already nonnegative. Its last texel may
        // overhang the full image by one pixel when a dimension is odd.
        float gap=abs(DepthInside(min(pos*2+1,(int2)_WI_OpticalSize.xy-1))-z);
        float f=(k==0 ? 1.-t.x : t.x)*(j==0 ? 1.-t.y : t.y)*exp2(-gap*falloff);
        total+=_WI_HalfReturn.Load(int3(pos,0))*f;
        weight+=f;
    }
    total/=max(.059,weight);
    float y=Luminance(src.rgb);
    float strength=min(.476,total.a*_WI_LightTransfer.z)*(1.-.87*smoothstep(.25,1.28,y));
    strength*=.58+.42*smoothstep(.001,.026,y);
    if (_WI_OpticalDebug==3.)return float4(strength.xxx*2.,1.);
    if (_WI_OpticalDebug==4.)return float4(total.rgb*8.,1.);
    float3 shaded=src.rgb*(1.-strength*float3(.993,.973,.931));
    float3 composite=max(0.,shaded+total.rgb);
    [branch] if(_WI_AisleDay>0.)composite+=WI_AisleLight(px,z);
    return float4(composite,src.a);
}
#endif
