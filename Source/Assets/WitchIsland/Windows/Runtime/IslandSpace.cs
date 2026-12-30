using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

// All public positions are in Unity metres. Floor plans stored north-up in the author's X,Z plane.
public static class IslandSpace {
    public static float LiftY=-3.864f;
    public static bool Frozen;
    static bool inPipe;
    static Vector3 pipeHead,pipeFeet;
    static string pipeRoom;
    public static bool InPipe{
        get=>inPipe;
        set{
            inPipe=value;
            if(!value)pipeRoom=null;
        }
    }
    // The upper chute passes through the exterior footprint. Its guided
    // lens remains in the chosen branch until the kiln junction. Match
    // floor.gd's eye height even when a caller supplies the actor's feet.
    public static void FollowPipe(Vector3 head,bool studio){
        pipeHead=head;pipeFeet=head-Vector3.up*IslandJourney.Eye;
        pipeRoom=head.y< -1.6f?"B":studio?"U":"W";
        inPipe=true;
    }
    // Mirror probes, machinery and other world queries still need their
    // own rooms. The first-person camera coincides with the guided head.
    public static bool InPipeAt(Vector3 p)=>inPipe&&(pipeRoom==null||
        (p-pipeHead).sqrMagnitude<.000001f||(p-pipeFeet).sqrMagnitude<.000001f);
    static byte[] way;
    static readonly Dictionary<string,float> values=new();
    public static void Reset(TextAsset ways){
        LiftY=-3.864f; Frozen=InPipe=false; values.Clear(); way=ways?ways.bytes:null;
    }
    public static float State(string id)=>values.TryGetValue(id,out float v)?v:0;
    public static void Set(string id,float v)=>values[id]=v;
    public static bool InLake(Vector3 p)=>Abs(p.x+220)<85 && Abs(p.z-10)<65;
    public static float Water(Vector3 p)=>!Frozen && InLake(p)?-18.60f:-56;
    public static bool InsideLift(Vector3 p)=>WIMachinery.OnCar(p.x,p.y,p.z-53.36f,LiftY);
    public static bool LowerStair(Vector3 p)=>p.x< -5.711f&&p.x> -16.456f&&p.z<5.459f&&p.z>.317f&&p.y<3.636f;
    public static int CabinIndex(Vector3 p)=>Clamp(RoundToInt((p.x-31.59f)/10.35f),0,2);
    public static bool InCabin(Vector3 p)=>p.z<59.01f&&p.z>53.27f&&Abs(p.x-31.59f-10.35f*CabinIndex(p))<3&&p.y>.28f&&p.y<3.56f;
    public static bool InDrum(Vector3 p)=>(p.x-41.94f)*(p.x-41.94f)+(p.z-8.99f)*(p.z-8.99f)<18.33f;
    public const float Tail=51f;
    public const float Outfall=.911f-Tail;
    // Follow the actual stepped roof. Never classify the beach above the
    // rear wall as inside the vault when terrain descends below sea level.
    public static bool InVault(Vector3 p){
        float x=Abs(p.x-41.94f),z=8.99f-p.z;
        bool lever=x>2.88f&&x<7.34f&&p.y> -21.72f&&p.y< -17.39f;
        if(z<(lever?-8.377f:-7.935f)||z>59.139f||x>29.067f||z<7.033f&&x>13.903f)return false;
        return p.y<(z<7.033f?-4.217f:z<39.44f?-3.126f:z<50.816f?-4.043f:-5.292f);
    }
    public static bool InStore(Vector3 p)=>p.y< -24.04f&&InVault(p);
    public static bool InWaterway(Vector3 p)=>p.y< -14.9f&&p.z<Outfall+.33f&&p.z> -63.014f&&p.x>27.169f&&p.x<72.48f;
    public static bool IceHall(Vector3 p)=>p.y> -24.04f&&p.y< -10.1f&&p.z<52.66f&&p.z>2.32f&&(p.x<27.94f||p.x>55.94f);
    // Between the fixed shoulders of the high landing, below the guest room.
    public static bool InHeadroom(Vector3 p)=>p.y>=-.62f && p.y<=.226f &&
        p.x>38.65f && p.x<43.324f && p.z>52.485f && p.z<54.93f;
    public static bool Underground(Vector3 p)=>InHeadroom(p) ||
        p.y<-.57f&&p.x>38.6f&&p.x<50.705f&&p.z<59.19f&&p.z>51.27f ||
        p.y<-.3f&&InDrum(p) || InVault(p) || InWaterway(p) || p.y< -8.1f&&p.x>5.1f&&p.x<86.5f&&p.z<55.26f&&p.z> -12.7f;
    static bool Within(Vector2[] poly,float x,float z){
        // Geometry2D.is_point_in_polygon includes the contour itself.
        // Check a projected point on each actual segment before parity,
        // including horizontal sills where the crossing test is silent.
        const float eps=.00001f;
        bool inside=false;
        Vector2 last=poly[poly.Length-1];
        foreach(var next in poly){
            if(x>=Min(last.x,next.x)-eps&&x<=Max(last.x,next.x)+eps&&
               z>=Min(last.y,next.y)-eps&&z<=Max(last.y,next.y)+eps){
                double dx=next.x-(double)last.x,dz=next.y-(double)last.y;
                double cross=(x-(double)last.x)*dz-(z-(double)last.y)*dx;
                if(cross*cross<=eps*eps*(dx*dx+dz*dz))return true;
            }
            if((next.y>z)!=(last.y>z) && x<(last.x-next.x)*(z-next.y)/(last.y-next.y)+next.x) inside=!inside;
            last=next;
        }
        return inside;
    }
    static bool Outside(float x,float y,float z){
        if(y<-.462f)return x< -62||x>64||z< -32||z>30;
        if(x>25.65f&&y>4.758f){
            var a=Abs(x-41.94f); var b=Abs(z+8.99f);
            var d=Max(Max(a,b),Max(a*.8660254f+b*.5f,a*.5f+b*.8660254f));
            return d>=15.962f||y>=Min(16.62f,20.18f-.446f*d);
        }
        if(y>=6.345f&&y<15.637f&&x>=11.412f&&x<25.558f&&z>=-22.889f&&z<4.062f)
            return y>15.621f-.337f*Abs(x-18.355f);
        if(y>=12.524f || x< -46.096f&&x> -50.695f&&z< -9.304f&&z> -11.243f&&y>4.47f)return true;
        if(y>6.332f)return x< -17.426f&&y>11.81f||!Within(IslandPlans.SECOND,x,z);
        if(x< -35.39f&&z< -17.551f)return y>4.13f||!Within(IslandPlans.STORE,x,z);
        if(x< -23.319f&&x> -33.102f&&z< -15.826f)return y>4.58f||!Within(IslandPlans.CONS,x,z);
        if(x< -49.93f&&x> -52.129f&&z< -13.875f&&z> -16.879f&&y<3.972f)return false;
        if(x> -7.389f&&x<2.031f&&z< -10.993f&&y>4.92f)return true;
        if(x< -40.578f&&z< -15.128f&&y>4.971f||x< -16.199f&&z< -15.124f&&y>5.299f)return true;
        return !Within(IslandPlans.BASE,x,z);
    }
    public static string Region(Vector3 p){
        float x=p.x,y=p.y,z=-p.z;
        if(Underground(p))return "Y";
        if(pipeRoom!=null&&InPipeAt(p))return pipeRoom;
        if(LowerStair(p))return "B";
        if(Outside(x,y,z))return "X";
        if(y<-.3f)return "B";
        if(x>=-38.59f&&x<=-17.85f&&z>=-5.215f&&z<=14.935f)return "G";
        if(y>6.527f&&x<25.645f&&!(x> -2.348f&&x<6.729f&&z> -5.044f&&z<2.357f))return "U";
        if(x< -35.2f&&(z< -17.51f||x> -40.915f&&z< -14.70f))return "K";
        if(x>6.546f){
            if(x>25.644f && (z+8.99f-x+41.94f)*.70710678f<18.792f)return "A";
            if(x>11.78f&&x<=25.627f&&z<2.353f)return "D";
            return "E";
        }
        if(x< -48.695f&&z> -9.24f||x< -39.061f&&z>3.051f||z>15.446f&&x< -13.61f||z>7.35f&&x> -17.268f&&x< -13.61f)return "P";
        if(x> -33.09f&&x< -23.36f&&z> -15.807f&&z< -9.078f)return "L";
        if(x< -5.35f&&x> -17.34f&&z>-.043f)return "R";
        if(x>=-7.105f)return "H";
        if(z< -9.709f&&x< -40.99f)return "M";
        if(z< -9.271f&&x>=-41.027f)return "S";
        if(z> -5.585f&&x< -39.28f)return "W";
        if(x< -17.28f&&(z> -5.054f||y>4.51f&&z> -5.346f))return "G";
        return "L";
    }
    public static string Place(Vector3 p){
        float x=p.x,y=p.y,z=-p.z;
        if(InPipeAt(p))return "pipe";
        string area=Region(p);
        switch(area){
            case "X":
                if(InCabin(p))return "cabin";
                return Abs(x+.3f)<3.47f&&z>7.08f&&z<11.8f&&y<4.95f?"porch":"open";
            case "B":
                if(z+18.379f< -1.435f&&z+18.379f> -5.32f&&Abs(x+34.41f)<12.572f)return "gaol";
                if(Abs(z-10.655f)>2.65f&&Abs(z-10.655f)<9.36f&&Abs(x+9.279f)<10)return "cell";
                if(Abs(x+41.311f)<4.37f&&1.458f-z<6.115f&&1.458f-z> -2.33f)return "kiln";
                return LowerStair(p)?"stair":"B";
            case "U":
                if(x>10.98f&&z<3.84f)return "library";
                if(x> -2.467f&&x<6.729f&&z<2.375f&&z> -5.044f)return "stair";
                if(z>=14.946f&&z<=22.659f&&x> -31.208f&&x< -22.543f)return "studio";
                if(x> -48.629f&&x< -38.973f&&z> -9.236f&&z<2.73f||x> -39.201f&&x< -18.633f&&z>=-10.594f&&z< -5.223f)return "salon";
                if(x> -38.901f&&x< -17.50f&&z> -5.52f&&z<15.23f)return "G";
                return "U";
            case "Y":
                if(InStore(p))return "magazine";
                if(IceHall(p))return "cold";
                if(InDrum(p)&&y> -14.7f)return "shaft";
                if(InWaterway(p))return "flume";
                if(z> -17.16f)return "gallery";
                if(z> -37.2f)return "cold";
                if(InsideLift(p))return "cage";
                if(z< -51&&x>37.5f&&x<51.3f)return "shaft";
                return "works";
            default:return area;
        }
    }
    // heath.gd uses roundi for the half-metre footing map. Its midpoint
    // rule matters at exact quarter metres, including negative coordinates.
    static int WayPoint(float coordinate)=>(int)System.Math.Round(2d*coordinate,System.MidpointRounding.AwayFromZero);
    public static string Ground(Vector3 p){
        float x=p.x,y=p.y,z=-p.z;
        string area=Region(p);
        switch(area){
            case "Y":
                if(InStore(p))return "stone";
                if(InWaterway(p))z-=Tail;
                else if(InVault(p)){
                    float u=z+8.99f,a=Abs(x-41.94f);
                    if(u>56.31f||u< -5.714f&&a>5.8f)return "stone";
                    return y> -23.53f||a<4.149f&&u<13.435f||
                        a*a+(u-22.52f)*(u-22.52f)<87.81f?"iron":"stone";
                }
                if(z>2.949f&&z<9.259f){
                    if(y< -22.984f&&x<69.977f)return "shallow";
                    if(Abs(x-31.118f)<.632f&&z>4.171f&&z<8.039f)return "wood";
                    if(y< -22.54f&&(Abs(x-43.953f)<1.643f&&Abs(z-4.142f)<.441f||Abs(x-45.663f)<1.581f&&Abs(z-8.107f)<.413f))return "wood";
                    return "stone";
                }
                if(z> -16.597f&&z<-.927f&&x>28&&x<55.91f)return "iron";
                if(z< -37&&x>37.73f&&x<51.249f){
                    if(z< -54.457f&&x<44.7f&&y> -2.583f)return "wood";
                    if(z< -51.232f)return "iron";
                }
                return "stone";
            case "X":
                if(InCabin(p)||z< -50.569f&&z> -59&&x>27.2f&&x<55.62f&&y>-.269f||Abs(z+171)<1.65f&&Abs(x)<24)return "wood";
                if(y<=Water(p)+.022f)return "shallow";
                if(y>3.32f&&new Vector2(x-174,z+110).sqrMagnitude<144)return "wood";
                if(way==null)return "grass";
                int i=Clamp(WayPoint(x)+1024,0,2048)+2049*Clamp(WayPoint(z)+1024,0,2048);
                int kind=(way[i>>2]>>((i&3)*2))&3;
                if(kind==1||Frozen&&kind>1)return "stone";
                return kind==2?"shallow":"grass";
            case "B":return "stone";
            case "U":
                string room=Place(p);
                if(room=="G")goto case "G";
                if(room=="stair")room="U";
                if(room!="U"&&y>6.61f+(room=="library"?.28f:.25f))return "wood";
                if(IslandPlans.Carpet(room,x,z))return "felt";
                return room=="studio"||room=="library"||new Vector2(x+8.2275f,z-.719f).sqrMagnitude<5.63113f?"stone":"wood";
            case "A":return y>3.59f?"wood":new Vector2(x-41.94f,z+8.99f).sqrMagnitude<67.7329f?"stone":"felt";
            case "G":
                if(y>.45f)return "stone";
                var q=new Vector2(-x-28.22f,7.055f-z);
                float r=q.magnitude;
                if(r<1.16f)return "shallow";
                return r>1.876f&&r<3.021f||Abs(q.x)>7.01f||q.y< -4.92f||q.y>6.422f&&Abs(q.x)>2.45f?"grass":"stone";
        }
        if(y>.28f)return "wood";
        if(IslandPlans.Carpet(area,x,z))return "felt";
        if(area=="L"||area=="R"||area=="P"||area=="S"&&x< -33.15f)return "wood";
        if(area=="E")return z<2.768f?"wood":"felt";
        return "stone";
    }
}
