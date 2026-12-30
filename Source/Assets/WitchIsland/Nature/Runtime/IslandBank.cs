using System;
using System.Runtime.CompilerServices;
using UnityEngine;
using static UnityEngine.Mathf;

// Horizontal sections of a cone from the eye to a whole group of leaves.
// Each table entry bounds BOTH levels of every terrain face under the
// section. A summed area table excludes holes and missing terrain pages.
public sealed class IslandBank
{
    public const int Half=384,Pitch=Half/2+1,Area=Pitch*Pitch,Length=8*Area;
    public const float Datum=-84f;
    readonly byte[] map;
    readonly ushort[] gaps=new ushort[Area];
    Vector3 eye,forward;
    int ix,iz;

    internal IslandBank(byte[] data)
    {
        map=data;
        Buffer.BlockCopy(map,6*Area,gaps,0,2*Area);
    }

    internal bool Prepare(Camera camera,in Vector3 point)
    {
        if(camera.cameraType!=CameraType.Game||camera.orthographic||camera.stereoEnabled||
           !camera.CompareTag("MainCamera")||Abs(point.x)>Half-4||Abs(point.z)>Half-4)return false;
        // Permit the horizontal/vertical offsets of a jittered lens. Skip
        // oblique projections, virtual viewpoints and long near planes.
        var p=camera.projectionMatrix;
        if(p.m32!=-1||p.m33!=0||p.m30!=0||p.m31!=0||p.m20!=0||p.m21!=0||
           p.m01!=0||p.m10!=0||p.m03!=0||p.m13!=0||p.m00<=0||p.m11<=0)return false;
        float x=(1f+Abs(p.m02))/p.m00,y=(1f+Abs(p.m12))/p.m11;
        float near=p.m23/(p.m22-1f);
        if(!(near>0&&near*near*(1f+x*x+y*y)<.09f))return false;
        var view=camera.worldToCameraMatrix;
        if(view.MultiplyPoint3x4(point).sqrMagnitude>.0001f)return false;
        forward=new Vector3(-view.m20,-view.m21,-view.m22);
        if(Abs(forward.sqrMagnitude-1f)>.001f)return false;
        ix=Grid(point.x);
        iz=Grid(point.z);
        int k=ix+iz*Pitch;
        // The full near plane fits in a 30 cm ball. It must be entirely
        // above the highest terrain near the eye, even over a steep ramp.
        if(map[k]==0||point.y<Datum+.5f*map[5*Area+k]+.41f)return false;
        eye=point;
        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    static int Grid(float v)=>(int)((v+(Half+2f))*.25f);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    bool Section(float dx,float dy,float dz,float radius,float t)
    {
        float x=eye.x+t*dx,z=eye.z+t*dz,r=t*radius;
        if(Abs(x)>Half-4||Abs(z)>Half-4||r>25.8f)return false;
        // Centres lie on the 4 m grid. Include 2 m rounding and a 20 cm
        // guard. The five square footprints have radii 4, 8, 12, 20, 28 m.
        int level=r<=1.8f?0:r<=5.8f?1:r<=9.8f?2:r<=17.8f?3:4;
        int u=Grid(x),v=Grid(z);
        byte low=map[level*Area+v*Pitch+u];
        if(low==0||eye.y+t*dy+.42f>=Datum+.5f*low)return false;
        // The entire cone section is below the lowest possible relief.
        // A ray must have met a front face first, unless its path might
        // intersect an aperture. Include all tiles swept from the eye.
        int width=level<3?level+1:level==3?5:7;
        int a=Min(ix-1,u-width),b=Max(ix+1,u+width);
        int c=Min(iz-1,v-width)*Pitch,d=Max(iz+1,v+width)*Pitch;
        return gaps[d+b]-gaps[d+a]==gaps[c+b]-gaps[c+a];
    }

    internal bool Hidden(in Vector3 at,in Vector3 extent,bool treeCard=false)
    {
        float dx=at.x-eye.x,dy=at.y+extent.y-eye.y,dz=at.z-eye.z;
        float radius=Max(extent.x,extent.z);
        if(!Section(dx,dy,dz,radius,.1875f)&&!Section(dx,dy,dz,radius,.3125f)&&
           !Section(dx,dy,dz,radius,.6875f))return false;
        if(!treeCard)return true;
        // Tree cards can pull depth forward by .874 times their largest
        // scaled radius (currently up to 13.82 m). Even at the farthest
        // section leave at least 56 * (1 - 11/16) = 17.5 m of eye depth.
        float front=forward.x*dx+forward.y*(at.y-eye.y)+forward.z*dz;
        return front-(Abs(forward.x)*extent.x+Abs(forward.y)*extent.y+Abs(forward.z)*extent.z)>56f;
    }
}
