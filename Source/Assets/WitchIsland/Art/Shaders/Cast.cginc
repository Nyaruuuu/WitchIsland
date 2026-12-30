// Static depth fields for directional, conical and omnidirectional lights.
// Tools/Art/shadows.py stores positive linear depth, with each face oriented
// exactly as WI_Projection below. Masks and atlas addresses are per lamp.
#ifndef WITCH_ISLAND_STATIC_CAST
#define WITCH_ISLAND_STATIC_CAST
Texture2D<float> _WI_CastAtlas;
float4 _WI_MainDoor, _Udon_WI_MainDoor;

float3 WI_Projection(float3 q,float3 z)
{
    float3 up=abs(z.y)<.999?float3(0,1,0):float3(1,0,0);
    float3 x=normalize(cross(up,z));
    return float3(dot(q,x),dot(q,cross(z,x)),dot(q,z));
}
float WI_FacePCF(Texture2D<float> field,int2 origin,int side,float2 tile,float receiver,float2 depthSlope,float softness,float3 grille)
{
    float2 pointPx=tile*side;
    int2 center=(int2)floor(pointPx);
    float2 phase=pointPx-(center+.5);
    float visible=0,weight=0;
    [unroll] for(int y=-1;y<=1;y++)
    {
        [unroll] for(int x=-1;x<=1;x++)
        {
            int2 shift=int2(x,y);
            int2 tap=clamp(center+shift,0,side-1);
            float depth=field.Load(int3(origin+tap,0));
            float2 delta=shift-phase;
            float compare=receiver+dot(depthSlope,delta);
            float2 k=max(0.,1.5-abs(delta));
            float w=k.x*k.y;
            float transmission=saturate(.5+(depth-compare)/softness);
            #ifdef WI_WARD_GRILLE
                // Only a depth sample on the door surround is represented by
                // the authored aperture. Preserve every other blocker tap.
                float inFrame=step(abs(depth-grille.x),grille.y);
                transmission=max(transmission,inFrame*grille.z);
            #endif
            visible+=w*transmission;
            weight+=w;
        }
    }
    return visible/max(.0001,weight);
}

#if defined(WI_TORCH_SHADOW) || defined(WI_ACTOR_SURFACE)
    float4 _WI_RoomProjection;
#endif

#ifdef WI_CASTLE
float WI_PortalPose(int2 start,int side,int sampleId,float2 uv,float receiver)
{
    int2 origin=start+int2((uint)sampleId%11u,(uint)sampleId/11u)*side;
    float2 pt=uv*side;
    int2 pixelBase=(int2)floor(pt-.5);
    float2 k=frac(pt-.5);
    float4 mask;
    mask.x=_WI_CastAtlas.Load(int3(origin+clamp(pixelBase,0,side-1),0));
    mask.y=_WI_CastAtlas.Load(int3(origin+clamp(pixelBase+int2(1,0),0,side-1),0));
    mask.z=_WI_CastAtlas.Load(int3(origin+clamp(pixelBase+int2(0,1),0,side-1),0));
    mask.w=_WI_CastAtlas.Load(int3(origin+clamp(pixelBase+int2(1,1),0,side-1),0));
    mask=saturate(.5+(mask-receiver)*side);
    return lerp(lerp(mask.x,mask.y,k.x),lerp(mask.z,mask.w,k.x),k.y);
}
float WI_LeafSun(float3 p,float3 axis,int4 region,float4 projection,int sampleId)
{
    float a=(float)((uint)sampleId%38u)*(1.521/37.);
    float3 offset=.1395*float3((sampleId<38?1.:-1.)*sin(a),0.,1.-cos(a));
    float3 q=(WI_Projection(p-offset,axis)-projection.xyz)/projection.w+.5;
    if(q.z<0 || any(q.xy<=0) || any(q.xy>=1))return 1.;
    return WI_PortalPose(region.xy,region.z,sampleId,q.xy,min(q.z-.0045,.997));
}
float WI_FrontGate(float3 p,float3 axis,int4 region,float4 projection)
{
    float2 frameId=saturate(max(abs(_WI_MainDoor.xy),abs(_Udon_WI_MainDoor.xy))/1.521)*37.;
    int2 base=min((int2)floor(frameId),36);
    float2 k=frameId-base;
    float l=WI_LeafSun(p,axis,region,projection,base.x);
    float r=WI_LeafSun(p,axis,region,projection,base.y+38);
    [branch] if(k.x>.001)l=lerp(l,WI_LeafSun(p,axis,region,projection,base.x+1),k.x);
    [branch] if(k.y>.001)r=lerp(r,WI_LeafSun(p,axis,region,projection,base.y+39),k.y);
    return min(l,r);
}
#endif

#ifdef WI_WARD_GRILLE
// Linear depth at both sides of the reveal. Limit substitution to this
// interval, so e.g. the bunk between a grille and the actor still occludes.
float3 WI_WardReveal(float receiver,float reach,float2 wall)
{
    float inside=reach-(.349+wall.y);
    float t=receiver/max(.001,reach);
    return float3((.349+.5*(wall.x+wall.y))*t,(.1+.5*(wall.y-wall.x))*t,
                  smoothstep(0.,.493,inside));
}
#endif

float WI_Cast(int at,float3 p,float3 axis,float3 center,float3 toward
    #ifdef WI_ACTOR_SURFACE
        ,float3 n
    #endif
)
{
    int4 region=(int4)WI_ReadLamp(at+6);
    // In the replay of Cells and Gallery, switching only these eleven
    // point shadows off in the source renderer leaves the capture unchanged.
    // A second static projection from the same fixture produces dark fans.
    #if defined(WI_TORCH_SHADOW) || defined(WI_ACTOR_SURFACE)
        if(_WI_ExternalTonemap>.5 && _WI_RoomProjection.x>.5 && WI_TorchAt(at))region.w=0;
    #endif
    float4 metadata=WI_ReadLamp(at+7);
    if(region.w==0)return 1.;
    #ifdef WI_CASTLE
        if(region.w==4)return WI_FrontGate(p,axis,region,metadata);
    #endif
    bool distant=region.w==1;
    float3 relative=distant?p:p-center;
    int face=0;
    if(region.w==3)
    {
        float3 d=abs(relative);
        int a=d.x>=d.y && d.x>=d.z?0:(d.y>=d.z?1:2);
        face=2*a+(relative[a]<0?1:0);
        region.xy+=int2((uint)face%3u,(uint)face/3u)*region.z;
        axis=a==0?float3(1,0,0):(a==1?float3(0,1,0):float3(0,0,1));
        if((face&1)!=0)axis=-axis;
    }
    float3 q=WI_Projection(relative,axis);
    #ifndef WI_ACTOR_SURFACE
        float3 n=WI_Mul((float3x3)INV_VIEW_MATRIX,NORMAL);
    #endif
    float3 ns=WI_Projection(n,axis);
    float scale=distant?metadata.w:2.*q.z*metadata.x;
    float rangeInv=distant?1./metadata.w:metadata.y;
    float perTexel=max(.0001,scale/region.z);
    #if defined(WI_SUN_SLOT) && WI_SUN_SLOT == 0
        // G/garden.gd, Afternoon. At grazing angles the clamped plane
        // slope alone leaves the far taps inside their own wall. Restore
        // the lateral normal bias only. Cap its scale at the original
        // 30.4 m shadow distance; the full courtyard bake is wider.
        // Retain the depth bias so rail and paving contacts do not lift.
        if(_WI_ExternalTonemap>.5 && distant && ns.z<0.)
            q.xy+=ns.xy*(.559*min(metadata.w,30.4)/region.z);
    #endif
    float3 depthRay=distant?float3(0,0,1):q/max(q.z,.0001);
    float denominator=dot(ns,depthRay);
    float2 slope=-ns.xy/((denominator<0?-1.:1.)*max(.25,abs(denominator)));
    float2 uv=distant?(q.xy-metadata.xy)/scale+.5:q.xy/max(.0001,scale)+.5;
    float receiver=distant?(q.z-metadata.z)*rangeInv+.5:q.z*rangeInv;
    if((!distant && q.z<=.018) || any(uv<=0) || any(uv>=1) || receiver<=0)return 1.;
    float grade=1.-saturate(abs(dot(n,toward)));
    float bias=max(.0011,perTexel*(.21+.69*grade));
    float depth=min(receiver-bias*rangeInv,1.-perTexel*rangeInv*.72);
    float feather=max(.00005,perTexel*rangeInv*.64);
    float2 depthSlope=clamp(slope,-1.35,1.35)*(perTexel*rangeInv);
    float3 grille=0.;
    #ifdef WI_WARD_GRILLE
        // The seven violet spots already receive the arch and rotating
        // gate transmission in B/Ward/pigments.gdshader. The two-sided
        // static bake also covers the thickness of every reveal. Map the
        // jamb interval onto this ray, using its 10 cm moulding margin.
        #ifdef WI_ACTOR_SURFACE
            if(_WI_RoomProjection.y>.5 && WI_GratingAt(at))
                grille=WI_WardReveal(receiver,center.z-p.z,float2(1.435,1.79));
        #else
            if(WI_HasRoomPose() && WI_GratingAt(at))
                grille=WI_WardReveal(receiver,.349-wig_wp.x,_WI_body.xy);
        #endif
    #endif
    return WI_FacePCF(_WI_CastAtlas,region.xy,region.z,uv,depth,depthSlope,feather,grille);
}
#endif
