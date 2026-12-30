using UnityEngine;
using static UnityEngine.Mathf;

// Surveyed flights belong to the island. Locomotion and surface sampling
// share their exact dimensions, independent of animation or a visible rig.
public sealed class IslandFooting
{
    const float Walk=.76895f, Jog=3.35827f;
    const float WalkStep=Walk/1.5f, JogStep=Jog/3f;
    static float Smooth(float lo,float hi,float x)=>SmoothStep(0f,1f,InverseLerp(lo,hi,x));
    sealed class Flight
    {
        internal readonly Vector3 foot, axis;
        internal readonly float length, half, depth, rise, bias, lip;
        internal readonly int count;
        internal readonly string material;
        internal Flight(float x, float y, float z, float X, float Y, float Z, float width, int n,
                        string mat, float offset = .5f, float nose = 0f)
        {
            foot = new Vector3(x, y, -z);
            Vector3 run = new Vector3(X - x, 0f, z - Z);
            length = run.magnitude;
            axis = run / length;
            half = width * .5f;
            count = n;
            depth = length / n;
            rise = (Y - y) / n;
            material = mat;
            bias = offset;
            lip = nose;
        }
        internal float Along(Vector3 p) => Vector3.Dot(p - foot, axis);
        internal float Side(Vector3 p) => Abs((p.z - foot.z) * axis.x - (p.x - foot.x) * axis.z);
        internal float Margin(float u) => Min(u, length - u);
        internal bool Supports(Vector3 p, out float score)
        {
            score = float.PositiveInfinity;
            float along = Along(p), gap = -Margin(along);
            if (Side(p) > half + .03f || gap > (bias == 0f ? .57f : .92f)) return false;
            float slope = foot.y + Clamp(along, 0f, length) * rise / depth;
            float step = Abs(p.y - slope);
            if (step > .37f) return false;
            score = Max(0f, gap) + .6f * step;
            return true;
        }
    }
    static readonly Flight[] flights =
    {
        new Flight(.115f,0,-3.726f,4.287f,2.54231f,-3.726f,2.268f,15,"wood",1),
        new Flight(5.421f,2.54231f,-2.592f,5.421f,4.06769f,-.0888f,2.268f,9,"wood",1),
        new Flight(4.287f,4.06769f,1.0452f,.115f,6.61f,1.0452f,2.268f,15,"wood",1),
        new Flight(-8.49f,-5.76f,-4.09f,-13.944f,-2.88f,-4.09f,2.357f,18,"stone",1,.029f),
        new Flight(-13.944f,-2.88f,-1.67f,-8.49f,0,-1.67f,2.357f,18,"stone",1,.029f),
        new Flight(-.3f,-.295f,11.047f,-.3f,.001f,10.465f,4.51f,2,"stone",0),
        new Flight(-15.324f,-.21f,20.041f,-15.324f,.008f,19.459f,2.602f,2,"stone",0),
        new Flight(-53.394f,-.21f,-7.448f,-52.812f,.008f,-7.448f,2.582f,2,"stone",0),
        new Flight(-41.05f,-.21f,-29.925f,-41.05f,.008f,-29.343f,2.89f,2,"stone",0),
        new Flight(-28.2125f,-.21f,-25.815f,-28.2125f,.008f,-25.233f,2.716f,2,"stone",0),
        new Flight(44.061f,-2.604f,-57.542f,44.061f,.456f,-54.448f,1.21f,17,"wood"),
        new Flight(46.276f,-3.864f,-58.217f,44.666f,-2.604f,-58.217f,1.35f,7,"iron"),
        new Flight(52.596f,-23.65f,-15.613f,49.14f,-21.6f,-15.613f,1.664f,12,"stone"),
        new Flight(31.284f,-23.65f,-15.613f,34.74f,-21.6f,-15.613f,1.664f,12,"stone"),
        new Flight(47.58f,-23.65f,48.675f,43.98f,-21.6f,48.675f,2.372f,12,"stone"),
        new Flight(36.30f,-23.65f,48.675f,39.90f,-21.6f,48.675f,2.372f,12,"stone"),
        new Flight(15.88f,-30.05f,15.77f,15.88f,-23.65f,4.25f,2.54f,36,"stone"),
        new Flight(15.88f,-36.45f,28.95f,15.88f,-30.05f,17.43f,2.54f,36,"stone"),
        new Flight(37.676f,-22.75f,60.641f,35.930f,-21.597f,60.641f,1.109f,7,"stone")
    };
#if UNITY_EDITOR
    // The controller walks on the sloping support plane. At eye height
    // a camera sliding down that plane can hit the front of every tread.
    // Join the exposed nosings so the camera clears them in one motion.
    public static void CameraSteps(System.Action<Vector3,Vector3,Vector3> triangle)
    {
        foreach (Flight f in flights)
        {
            if (f.bias <= 0f) continue; // flush approaches at the five sills
            // Surveyed horizontal overhang. Stone stairs already carry it
            // in the shoe table. Wood in the hall extends 27.2 mm; the
            // utility stairs have half-rise ends and 7–11 mm overhang.
            float nose = f.lip > 0f ? f.lip : f.bias == 1f ? .028f : .011f;
            Vector3 a = f.foot;
            Vector3 b = a - f.axis*nose + Vector3.up*(f.rise*f.bias);
            Vector3 d = a + f.axis*f.length + Vector3.up*(f.count*f.rise);
            Vector3 c = d - f.axis*(f.depth*f.bias+nose);
            Vector3 side = Vector3.Cross(Vector3.up,f.axis)*f.half;
            void Strip(Vector3 x,Vector3 y)
            {
                triangle(x-side,y-side,y+side);
                triangle(x-side,y+side,x+side);
            }
            Strip(a,b); Strip(b,c); Strip(c,d); Strip(d,a);
            triangle(a-side,c-side,b-side);
            triangle(a-side,d-side,c-side);
            triangle(a+side,b+side,c+side);
            triangle(a+side,c+side,d+side);
        }
    }
#endif
    // Restrict the controller's doorstep slope allowance to the five
    // original stone sills and the same approach zone as the shoe solver.
    internal static bool OnSill(Vector3 p)
    {
        foreach (Flight f in flights)
            if (f.bias == 0f && f.Supports(p,out _)) return true;
        return false;
    }
    Flight stairs;
    bool grounded;
    Vector3 forward,feet;
    float hillside;
    internal string StairAt(Vector3 point) =>
        stairs != null && stairs.Margin(stairs.Along(point)) >= 0f && stairs.Side(point) <= stairs.half+.015f
        ? stairs.material : null;
    void ClosestFlight()
    {
        stairs = null;
        if (!grounded) return;
        float best = float.PositiveInfinity;
        foreach (Flight f in flights)
        {
            if (!f.Supports(feet,out float score) || score > best) continue;
            best = score;
            stairs = f;
        }
    }
    float GradeLength(float jog) => 1f - Abs(hillside) *
        (hillside > 0f ? Lerp(.23f, .235f, jog) : Lerp(.139f, .151f, jog));
    float GradeClock(float jog) => 1f + Abs(hillside) * Lerp(.091f, .055f, jog);
    float Crossing() => Smooth(.43f, .84f, Abs(Vector3.Dot(forward, stairs.axis)));
    // The walking capsule rounds the bottom corner before its centre
    // reaches the riser. The smaller ground survey sphere sees it later.
    // Spend only the incline portion of a crossing substep on the slope.
    internal float FirstRiser(Vector3 start, Vector3 step, float radius, float scale)
    {
        if (stairs == null || stairs.bias == 0f || stairs.Side(start) > stairs.half) return scale;
        float along = Vector3.Dot(step, stairs.axis);
        if (along <= .00001f) return scale;
        float slope = stairs.rise / stairs.depth;
        float run = stairs.Along(start) + radius * slope / (1f + Sqrt(1f + slope*slope));
        if (run + along <= 0f || run >= .78f * stairs.depth) return scale;
        float len2 = step.x*step.x + step.z*step.z;
        float cosine = Sqrt(len2 / (len2 + along*along*slope*slope));
        float onGrade = Clamp01(1f + run / along);
        return Min(scale,Lerp(1f,cosine,onGrade));
    }
    static float Cadence(bool jog, float dir) =>
        jog ? (dir > 0f ? 3.94f : 4.08f) : (dir > 0f ? 2.13f : 2.24f);
    internal float Pace(bool jog)
    {
        float original = jog ? Jog : Walk;
        if (!grounded) return original;
        if (stairs == null) return original * GradeLength(jog ? 1 : 0) * GradeClock(jog ? 1 : 0);
        if (stairs.bias == 0f) return original;
        float dir = Vector3.Dot(forward, stairs.axis);
        float gap = stairs.Margin(stairs.Along(feet));
        float approach = Smooth(jog ? -.89f : -.52f, jog ? -.27f : -.12f, gap) * Crossing();
        float cadence = Cadence(jog, dir);
        float limit = Clamp(cadence * stairs.depth / Max(.62f, Abs(dir)), jog ? .91f : .438f, original);
        return Lerp(original, limit, approach);
    }

    // Each fixed collision substep contributes only actual displacement
    // along a supported surface. Sample before moving-deck compensation.
    float metres,activeSeconds,idle,blend,drop,airtime;
    float progress;
    bool landing;
    int side;
    internal float Phase {get;private set;}
    internal float Bob {get;private set;}
    internal float Speed {get;private set;}
    internal float Slope=>hillside;
    internal float Run=>blend;
    internal int Contact {get;private set;}=-1;
    internal bool Landing {get;private set;}
    internal float Strength {get;private set;}
    internal void Reset()
    {
        metres=activeSeconds=idle=progress=blend=drop=airtime=0;
        Bob=Phase=Speed=hillside=0;side=0;Contact=-1;
        landing=Landing=grounded=false;stairs=null;
    }
    internal void Measure(Vector3 delta,float dt,bool before,bool after,bool moving,bool free)
    {
        if(free)return;
        if(!after){
            airtime+=dt;
            drop+=Max(0,-delta.y);
            return;
        }
        if(!before && airtime>.13f && drop>.21f)landing=true;
        if(!landing)airtime=drop=0;
        if(!moving||!before)return;
        float run=Sqrt(delta.x*delta.x+delta.z*delta.z);
        if(run<.038f*dt)return;
        // A contact correction, a doorstep or a steep edge cannot inject
        // a whole stride. Pure vertical motion never contributes distance.
        float rise=Min(run*.86f,Abs(delta.y));
        metres+=Min(Jog*dt,Sqrt(run*run+rise*rise));
        activeSeconds+=dt;
    }
    internal void Commit(float dt,Vector3 position,Vector3 direction,Vector3 normal,bool onFloor,bool muted,bool fresh)
    {
        if(fresh||muted)Reset();
        feet=position;forward=direction;grounded=onFloor&&!muted;
        ClosestFlight();
        float slope=0;
        if(stairs==null&&grounded&&normal.y>.65f){
            float grade=-Vector3.Dot(normal,forward)/normal.y;
            slope=Sign(grade)*Smooth(.064f,.311f,Abs(grade));
        }
        hillside=MoveTowards(hillside,slope,dt*5.78f);
        Contact=-1;Landing=false;
        float length=metres;
        Speed=length/Max(Max(dt,activeSeconds),.00001f);
        activeSeconds=metres=0;
        Bob=MoveTowards(Bob,Smooth(.014f,.502f,Speed),dt*(Speed>.32f?4.72f:4.06f));
        if(!grounded||fresh){if(airtime>.06f)progress=0;return;}
        if(landing){
            Contact=side;side^=1;Landing=true;Strength=Clamp(.78f+.17f*drop,.8f,1.2f);
            landing=false;progress=airtime=drop=0;idle=.15f;return;
        }
        // Ignore numerical chatter when pushing against a wall. Release
        // a partial step after stopping so a warp or a pause cannot fire it.
        if(length<dt*.062f){
            idle+=dt;
            if(idle>.124f)progress=0;
            return;
        }
        float mix=Smooth(.91f,2.82f,Speed);
        blend=idle>.124f?mix:MoveTowards(blend,mix,dt/.115f);
        idle=0;
        float stride=Lerp(WalkStep,JogStep,blend);
        if(stairs!=null&&stairs.bias>0&&stairs.Margin(stairs.Along(feet))>0){
            float along=Abs(Vector3.Dot(forward,stairs.axis));
            float interval=Sqrt(stairs.depth*stairs.depth+stairs.rise*stairs.rise);
            stride=Lerp(stride,Max(interval,Speed/Lerp(2.24f,4.08f,blend)),Smooth(.45f,.9f,along));
        }
        float increment=length/stride;
        Phase=Repeat(Phase+increment,2);
        progress+=increment;
        if(progress<.5f)return;
        progress-=1;
        Contact=side;side^=1;
        Strength=Lerp(.82f,1.04f,blend);
    }
}
