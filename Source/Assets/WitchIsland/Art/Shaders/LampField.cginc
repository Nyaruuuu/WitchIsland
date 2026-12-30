// Original house luminaires, evaluated from a baked spatial index at
// both ends of the day/night cycle. One page per combination of cull masks.
// See Tools/Art/lights.py. No scene-wide Unity light affects the interior.
#ifndef WITCH_ISLAND_LAMP_FIELD
#define WITCH_ISLAND_LAMP_FIELD
#include "Coordinates.cginc"
Texture2D<float4> _WI_Lamps;
float _WI_LightPage;
float4 WI_ReadLamp(int offset)
{
    return _WI_Lamps.Load(int3(offset&511, offset>>9, 0));
}
#if defined(WI_LIVE_LAMPS) || defined(WI_B_SHADOWS)
    #include "RoomLampData.cginc"
#endif
#include "Cast.cginc"
#ifdef WI_LIVE_LAMPS
    float4 _WI_RoomPowers[WI_POWER_COUNT];
#endif
#ifdef WI_DINING
    float _WI_LayerMask;
#endif
#ifdef WI_BATH
    float _WI_BathMirror;
#endif
#ifdef WI_SUN_SLOT
    float4 _WI_SunColours[3];
#endif
float WI_Schlick(float nd)
{
    float x=1-saturate(nd);
    float x2=x*x;
    return x*x2*x2;
}
void WI_DefaultDirect()
{
    float3 h=normalize(VIEW+LIGHT);
    float nv=max(.0001,dot(NORMAL,VIEW));
    float nl=dot(NORMAL,LIGHT);
    float nh=saturate(dot(NORMAL,h));
    float lh=saturate(dot(LIGHT,h));
    float r=saturate(ROUGHNESS);
    float3 radiance=LIGHT_COLOR*ATTENUATION*(1./UNITY_PI);
    #ifdef WI_LAMBERT_WRAP
        float d=max(0.,(nl+r)/((1.+r)*(1.+r)));
    #else
        float edge=2.*lh*lh*r-.5;
        float d=saturate(nl)*(1.+edge*WI_Schlick(nv))*(1.+edge*WI_Schlick(nl));
        #ifdef WI_LAMBERT
            if(_WI_ExternalTonemap>.5)d=saturate(nl);
        #endif
    #endif
    DIFFUSE_LIGHT+=radiance*d;
    #ifndef WI_NO_GLOSS
    if(r>.0001 && nl>0)
    {
        float a=max(.002,r*r);
        float invD=a/max(.000005,1.+nh*nh*(a*a-1.));
        float vis=.5/max(.00001,lerp(2.*nl*nv,nl+nv,a));
        float3 f0=lerp(.16*SPECULAR*SPECULAR,ALBEDO,saturate(METALLIC));
        float f90=clamp(dot(f0,float3(16.5,16.5,16.5)),METALLIC,1.);
        float3 fresnel=lerp(f0,f90,WI_Schlick(lh));
        SPECULAR_LIGHT+=radiance*fresnel*(invD*invD*vis*nl*SPECULAR_AMOUNT);
    }
    #endif
}
void WI_Illuminate(int at,float3 p,float dusk,bool directional)
{
    float4 d0=WI_ReadLamp(at+2), d1=WI_ReadLamp(at+3);
    float4 c0=WI_ReadLamp(at+4), c1=WI_ReadLamp(at+5);
    float3 delta=normalize(lerp(d0.xyz,d1.xyz,dusk));
    float3 toLight=delta;
    float3 lightCenter=0.;
    float attenuation=1.;
    if(!directional)
    {
        float4 p0=WI_ReadLamp(at+0), p1=WI_ReadLamp(at+1);
        lightCenter=lerp(p0.xyz,p1.xyz,dusk);
        float3 ray=lightCenter-p;
        float distance2=dot(ray,ray);
        if(distance2>=p0.w*p0.w)return;
        float dist=max(.0001,sqrt(distance2));
        toLight=ray/dist;
        float f=dist/p0.w;
        float core=1.-f*f*f*f;
        attenuation=core*core*pow(dist,-p1.w);
        if(d0.w>-.999)
        {
            float spot=max(d0.w,dot(toLight,delta));
            float rim=max(1.e-4,(1.-spot)/max(.00001,1.-d0.w));
            attenuation*=1.-pow(rim,abs(d1.w));
        }
        if(attenuation<.00001)return;
    }
    #ifndef WI_NO_SHADOW
    [branch] if(d1.w<0)
    {
        float cast=WI_Cast(at,p,-delta,lightCenter,toLight);
        #ifdef WI_B_SHADOWS
            if(_WI_ExternalTonemap>.5)cast=lerp(1.,cast,WI_ShadowWeight(at));
        #endif
        attenuation*=cast;
        if(attenuation<.00001)return;
    }
    #endif
    LIGHT_IS_DIRECTIONAL=directional;
    LIGHT=WI_Mul((float3x3)VIEW_MATRIX,toLight);
    LIGHT_COLOR=lerp(c0.rgb,c1.rgb,dusk);
    #ifdef WI_SUN_SLOT
        if(directional && WI_HasRoomPose()) LIGHT_COLOR=_WI_SunColours[WI_SUN_SLOT].rgb;
    #endif
    #ifdef WI_LIVE_LAMPS
        if(WI_HasRoomPose())
        {
            // Four scalar coefficients per vector, eight atlas records per lamp.
            int index=at>>3;
            float gain=_WI_RoomPowers[min(index>>2,WI_POWER_COUNT-1)][index&3];
            #ifdef WI_DINING
                if(at==WI_DOORWAY_AT)LIGHT_COLOR=WI_DOORWAY_COLOR;
                if(at==WI_RETURNGLOW_AT)LIGHT_COLOR=WI_RETURNGLOW_COLOR;
            #endif
            LIGHT_COLOR*=gain;
        }
    #endif
    SPECULAR_AMOUNT=c0.a;
    ATTENUATION=attenuation;
    #ifdef WI_CUSTOM_DIRECT
        WI_GLight();
    #else
        WI_DefaultDirect();
    #endif
}
float3 WI_Shade(float3 p)
{
    int3 cell=clamp((int3)floor((p-float3(-72,-24,-44))*.25),0,int3(35,15,23));
    int id=(int)_WI_LightPage+cell.x+36*(cell.y+16*cell.z);
    int4 lights=(int4)WI_ReadLamp(id);
    #ifdef WI_BATH
        // W/silver.gd sees layers 256 and 1024. The local light instances
        // remain on layer 1 even though they illuminate both wall layers
        // for the main camera. Keep all ambient and emissive terms.
        if(_WI_BathMirror>.5)lights=int4(0,0,-1,-1);
    #endif
    float dusk=WI_GetNight();
    [branch] if(lights.z>=0)WI_Illuminate(lights.z,p,dusk,true);
    [branch] if(lights.w>=0)WI_Illuminate(lights.w,p,dusk,true);
    int lampCount=lights.y;
    #ifdef WI_DINING
        // Both spill lights have zero energy at capture and consequently
        // never occur in the baked lists. The return is kitchen-only.
        if(WI_HasRoomPose() && _WI_RoomPose.x>.002)
            lampCount+=((int)_WI_LayerMask&8)!=0?2:1;
    #endif
    int4 groupIds=0;
    [loop] for(int k=0;k<lampCount;++k)
    {
        int at;
        #ifdef WI_DINING
        if(k>=lights.y)at=k==lights.y?WI_DOORWAY_AT:WI_RETURNGLOW_AT;
        else
        #endif
        {
            if((k&3)==0)groupIds=(int4)WI_ReadLamp(lights.x+(k>>2));
            at=groupIds[k&3];
        }
        WI_Illuminate(at,p,dusk,false);
    }
    #ifdef WI_UNLIT_AMBIENT
        float3 sky=0;
    #else
        float3 sky=float3(.0882,.0838,.1119);
    #endif
    float3 ambient=lerp(sky,IRRADIANCE.rgb,saturate(IRRADIANCE.a));
    float directOcclusion=lerp(1.,AO,AO_LIGHT_AFFECT);
    float3 diffuse=ALBEDO*(1.-saturate(METALLIC))*(ambient*AO+DIFFUSE_LIGHT*directOcclusion);
    return diffuse+SPECULAR_LIGHT*directOcclusion+EMISSION;
}
#endif
