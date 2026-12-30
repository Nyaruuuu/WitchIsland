#ifndef WI_TRACERY_AIR
#define WI_TRACERY_AIR

// House coordinates (metres). Only fixed coloured corridor lights
// whose glass looks out in +Z. No window returns, opal panes, court
// or exterior surfaces. One optical-depth resolve for the visible ray.
float _WI_AisleDay;
float4 _WI_AisleRows;

// Centre X, half width, sill and crown above the local floor.
// A pair is not assumed symmetric. At the bends a single mesh also
// carries glass facing +/-X; those faces are intentionally absent.
static const float4 WI_Lights[39]={
    // Arcade / Rose bays and the final bay before the oblique jamb.
    float4( 8.377,.581,1.166,3.972),float4(10.555,.581,1.166,3.972),
    float4(12.961,.581,1.166,3.972),float4(15.139,.581,1.166,3.972),
    float4(17.545,.581,1.166,3.972),float4(19.723,.581,1.166,3.972),
    float4(22.129,.581,1.166,3.972),float4(24.307,.581,1.166,3.972),
    float4(26.721,.581,1.166,3.972),float4(28.754,.581,1.166,3.972),
    // Continuous upper gallery, including the six lights along the
    // open side of the hall, the stair return and the book passage.
    float4(-12.74983,.617,1.214,4.281),float4(-11.14183,.617,1.214,4.281),
    float4(-9.0315,.617,1.214,4.592),float4(-7.4235,.617,1.214,4.592),
    float4(-5.31317,.617,1.214,4.281),float4(-3.70517,.617,1.214,4.281),
    float4(-1.455,.693,1.172,3.780),float4(  .935,.693,1.172,3.780),
    float4( 3.325,.693,1.172,3.780),float4( 5.715,.693,1.172,3.780),
    float4( 8.087,.510,1.126,3.676),float4(10.047,.510,1.126,3.676),
    float4(12.388,.510,1.126,3.676),float4(14.348,.510,1.126,3.676),
    float4(16.7415,.510,1.126,3.676),float4(18.7015,.510,1.126,3.676),
    float4(21.051,.480,1.126,3.517),
    // Upper south walk: Vesper, Crook, Reed, Southern, Atelier.
    float4(-37.900,.506,1.117,3.327),float4(-36.154,.506,1.117,3.327),
    float4(-17.2525,.573,1.156,3.564),float4(-15.3365,.573,1.156,3.564),
    float4(-33.841,.452,1.147,3.287),float4(-32.403,.452,1.147,3.287),
    float4(-30.1675,.526,1.146,3.280),float4(-28.1975,.526,1.146,3.280),
    float4(-25.6125,.526,1.146,3.280),float4(-23.6425,.526,1.146,3.280),
    float4(-21.340,.509,1.140,3.453),float4(-19.794,.509,1.140,3.453)
};

float WI_GlassIntegral(float3 p,float3 v,float2 chord,float4 pane,bool gallery,int k)
{
    // Four-point Gauss quadrature confined to this visible chord.
    // A change beyond an aperture cannot shift samples in its shaft.
    float4 t=lerp(chord.x,chord.y,float4(.069431844,.330009478,.669990522,.930568156));
    float4 u=(p.x-pane.x+v.x*t)/pane.y;
    float4 h=p.y+v.y*t;
    float4 d=p.z+v.z*t;
    float4 slit=1.-smoothstep(.370,1.282,abs(u));
    // The projecting stone lip blocks the lowest part of the glass.
    float4 low=smoothstep(pane.z+.035,pane.z+.596,h);
    float4 high=1.-smoothstep(pane.w-.802,pane.w,h+.469*pane.y*u*u);
    float4 span=smoothstep(.045,.386,d)*(1.-smoothstep(1.75,3.412,d));
    float4 height=h-1.128*d;
    float4 sight=smoothstep(1.45,3.94,t);
    float4 air=slit*low*high*span*sight*sight*(.079+.921*smoothstep(.655,2.39,height));
    // Curtains on the outer pair either side of the wider walk.
    // In projection their tied edges clear the middle of the glass.
    // A soft profile follows their measured lower and upper widths.
    [branch] if(k==10 || k==11 || k==14 || k==15){
        float4 f=(h-pane.z)/(pane.w-pane.z);
        bool leftEdge=(k&1)==0;
        float4 at=leftEdge ? -u:u;
        float4 folded=smoothstep(.418,.776,f);
        float4 edge=(leftEdge?1.066:1.316)-.707*folded-.525*(1.-smoothstep(.033,.265,f));
        float4 blocked=smoothstep(edge-.104,edge+.104,at);
        air*=1.-blocked*smoothstep(.284,.493,d);
    }
    if(gallery){
        float4 crossWall=7.128-(p.x+v.x*t)-.815*d;
        air*=smoothstep(18.724,19.074,36.01294837+.70710678*crossWall);
    }
    return (chord.y-chord.x)*dot(air,float4(.173927423,.326072577,.326072577,.173927423));
}

// p is measured from the wall in projection space. v remains
// unnormalised after the shear: t is always eye distance in metres.
float WI_WindowRow(float3 p,float3 v,float3 inv,float2 interval,
                   float2 limits,int first,int last,bool gallery)
{
    float3 lo=(float3(limits.x,1.14,.045)-p)*inv;
    float3 hi=(float3(limits.y,4.592,3.412)-p)*inv;
    float3 a=min(lo,hi), b=max(lo,hi);
    float start=max(interval.x,max(a.x,max(a.y,a.z)));
    float stop=min(interval.y,min(b.x,min(b.y,b.z)));
    float energy=0.;
    [branch] if(stop>start){
        // Each long row is ordered along X. Limit work to the
        // projected ray extent, never to a fixed number of windows.
        // In units of the average pitch even the most offset edge,
        // including the penumbra, lies within 1.094 of its index.
        int begin=first,endIndex=last;
        if(last-first>=8){
            float originX=WI_Lights[first].x;
            float pitchInv=(last-first-1)/(WI_Lights[last-1].x-originX);
            float2 cells=(p.x-originX+v.x*float2(start,stop))*pitchInv;
            begin=max(first,first+(int)ceil(min(cells.x,cells.y)-1.35));
            endIndex=min(last,first+1+(int)floor(max(cells.x,cells.y)+1.35));
        }
        [loop] for(int k=begin;k<endIndex;k++){
            float4 pane=WI_Lights[k];
            float delta=1.282*pane.y;
            float2 l=(float2(pane.x-delta,pane.z+.035)-p.xy)*inv.xy;
            float2 r=(float2(pane.x+delta,pane.w)-p.xy)*inv.xy;
            float2 nearSide=min(l,r),farSide=max(l,r);
            float2 chord=float2(max(start,max(nearSide.x,nearSide.y)),min(stop,min(farSide.x,farSide.y)));
            [branch] if(chord.y>chord.x) energy+=WI_GlassIntegral(p,v,chord,pane,gallery,k);
        }
    }
    return energy;
}

float2 WI_AboveFloor(float height,float dy,float farEnd){
    float ground=-height/(dy<0.?min(-1.e-7,dy):max(1.e-7,dy));
    return float2(dy<0.?1.45:max(1.45,ground),dy<0.?min(farEnd,ground):farEnd);
}
float3 WI_RowOrigin(float3 eye,float wall,float level){
    float d=wall-eye.z;
    return float3(eye.x+.185*d,eye.y-level+1.128*d,d);
}
float3 WI_AisleLight(int2 pixel,float depth)
{
    float3 lens=Reconstruct(pixel,1.);
    float3 view=lens.x*_WI_OpticalRight+lens.y*_WI_OpticalUp-_WI_OpticalBack;
    float scale=length(view);
    view/=scale;
    float3 eye=_WI_OpticalEye.xyz;
    float farEnd=depth*scale;
    float3 v=float3(view.xy-float2(.185,1.128)*view.z,-view.z);
    float3 inv=lerp(-1.,1.,step(0.,v))/max(abs(v),1.e-7);
    float energy=0.;
    // Restrict every ray to foreground depth and the respective
    // corridor floor. Visibility through a doorway remains continuous.
    [branch] if(_WI_AisleRows.x>0. && min(eye.y,eye.y+view.y*farEnd)<3.972){
        float2 span=WI_AboveFloor(eye.y,view.y,farEnd);
        energy+=_WI_AisleRows.x*WI_WindowRow(WI_RowOrigin(eye,7.128,0.),v,inv,span,float2(7.62,29.51),0,10,true);
    }
    [branch] if(max(eye.y,eye.y+view.y*farEnd)>6.610){
        float2 upper=WI_AboveFloor(eye.y-6.610,view.y,farEnd);
        [branch] if(_WI_AisleRows.y>0.)
            energy+=_WI_AisleRows.y*WI_WindowRow(WI_RowOrigin(eye,7.20,6.610),v,inv,upper,float2(-13.55,21.68),10,27,false);
        [branch] if(_WI_AisleRows.z>0.){
            float side=WI_WindowRow(WI_RowOrigin(eye,18.584,6.610),v,inv,upper,float2(-38.56,-35.49),27,29,false);
            side+=WI_WindowRow(WI_RowOrigin(eye,18.839,6.610),v,inv,upper,float2(-17.99,-14.59),29,31,false);
            side+=WI_WindowRow(WI_RowOrigin(eye,26.14,6.610),v,inv,upper,float2(-34.43,-19.13),31,39,false);
            energy+=_WI_AisleRows.z*side;
        }
    }
    float amount=energy*(1.-.745*abs(view.z));
    // Original east_air chromatic basis, adapted once for Windows
    // linear HDR and its existing resolve. No extra sky or fog layer.
    float3 tint=float3(.046,.105,.204)*float3(1.075,1.977,2.866);
    return _WI_AisleDay*tint*(1.-exp2(-2.035*amount));
}
#endif