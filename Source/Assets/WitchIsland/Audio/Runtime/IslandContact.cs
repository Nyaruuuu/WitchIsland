using UnityEngine;
using static UnityEngine.Mathf;
using static IslandSoundData;

public sealed partial class IslandAudio
{
    sealed class Surface
    {
        public readonly string kind,walk,jog,pivot,land,roll,lift;
        public Surface(string kind)
        {
            this.kind=kind;
            walk="step_"+kind;jog=walk+"_run";pivot=walk+"_pivot";
            land=walk+"_down";roll=walk+"_roll";lift=walk+"_lift";
        }
    }
    readonly System.Collections.Generic.Dictionary<string,Surface> surfaces=new();
    internal string LastFooting {get;private set;}
    Surface MaterialAt(Vector3 p)
    {
        string kind=traveller?traveller.Footing.StairAt(p):null;
        if(string.IsNullOrEmpty(kind))kind=FloorAt(p);
        else if(kind=="wood")kind="plank";
        return surfaces.TryGetValue(kind,out var surface)?surface:surfaces["stone"];
    }
    int sounded=-1;
    void ContactSound()
    {
        if(!traveller||sounded==stepFrame||stepFrame!=Time.frameCount)return;
        sounded=stepFrame;
        var gait=traveller.Footing;
        int side=gait.Contact;
        if(side<0||fly||swim||IslandSpace.InPipe||!ground||teleport)return;
        Vector3 p=feet+Quaternion.Euler(0,traveller.Facing,0)*new Vector3(side==0?-.086f:.086f,.012f,.035f);
        var surface=MaterialAt(p);
        float running=gait.Run, hill=gait.Slope;
        float motion=Clamp01(gait.Speed/Lerp(.76895f,3.35827f,running));
        float db=-3.85f+Decibel(Max(.081f,gait.Strength*.917f+.113f))+Lerp(-2.14f,0,motion)-.54f*hill;
        float pitch=1+.007f*(side==0?1:-1)+.019f*hill+.012f*(motion-.8f);
        string key=running>.5f?surface.jog:surface.walk;
        if(gait.Landing){key=surface.land;pitch*=.982f;db+=1.61f;}
        if(Hit(key,p,DB(db+R(-.579f,.579f)),pitch*R(.973f,1.027f),Mix.Contact,unit:1.45f)!=null){
            LastFooting=surface.kind;Footfalls++;
        }
    }

    sealed class Fitting
    {
        public Door slot;
        public Profile palette;
        public Transform leaf;
        public IslandDoors.Way way;
        public Vector3 latch,bearing;
        public Line motion;
        public bool initialized,primed,locked,delayed;
        public float open,motionGain,pressure,energy,ratio,tune,reverse,travel;
        public double grip=-1,strike=-1;
        public int direction,first=-1;
        float left,right;
        public Vector3 Handle=>first>=0?latch:leaf?leaf.TransformPoint(latch):slot.strike;
        public Vector3 Pin=>first>=0?bearing:leaf?leaf.TransformPoint(bearing):slot.pivot;
        // A pair shares one sound. Only the moving half contributes to
        // its origin when the other panel is stopped by the traveller.
        public float Pair(out bool seated)
        {
            float a=way.LeafPhase(first),b=way.LeafPhase(first+1);
            bool l=!initialized||left!=a,r=!initialized||right!=b;
            left=a;right=b;
            seated=(l&&a==way.target)||(r&&b==way.target);
            if(l||r)
            {
                var door=way.leaves[l?first:first+1];
                latch=door.hinge.TransformPoint(door.grip);bearing=door.pivot;
                if(l&&r)
                {
                    var other=way.leaves[first+1];
                    latch=(latch+other.hinge.TransformPoint(other.grip))*.5f;
                    bearing=(bearing+other.pivot)*.5f;
                }
                bearing.y+=1.18f;
            }
            float mean=(a+b)*.5f;
            // Averaging 1 and the previous representable float can
            // round to 1 even though one panel has yet to seat.
            return mean==1&&(a<1||b<1)?.99999994f:mean;
        }
    }
    Fitting[] fittings;
    IslandDoors openings;
    readonly System.Collections.Generic.HashSet<Transform> grilles=new();
    readonly System.Collections.Generic.Dictionary<string,Fitting> interfaces=new();
    readonly System.Collections.Generic.Stack<Line> bearings=new();
    void BindWays()
    {
        openings=FindFirstObjectByType<IslandDoors>(FindObjectsInactive.Include);
        if(!openings)return;
        // The entrance has four leaves on one Way, but Front and Porch
        // belong to two distinct physical thresholds (landings.gd).
        foreach(var d in fittings)
        {
            if(d.slot.indices.Length==0)continue;
            d.way=openings.Find(d.slot.key);
            d.delayed=d.slot.owner.StartsWith("Underkeep/",System.StringComparison.Ordinal);
            if(d.way==null||d.slot.indices.Length!=2||
               !d.slot.owner.StartsWith("Openings/",System.StringComparison.Ordinal))continue;
            int offset=d.slot.indices[0]-d.way.index;
            if(offset<0||offset+1>=d.way.leaves.Length||d.way.leaves[offset].hinge!=d.leaf)
                throw new System.InvalidOperationException("Unmatched pair "+d.slot.owner);
            d.first=offset;
        }
    }
    float Phase(string id)=>interfaces.TryGetValue(id,out var f)&&f.way!=null?f.way.LeafPhase(0):IslandSpace.State(id);
    float LidPhase(int i)=>openings?Phase(openings.caps[i]):IslandSpace.State(i==2?"Fire":sluices[i]);
    float PortalDistance(string id)
    {
        if(!interfaces.TryGetValue(id,out var f))return 1000;
        return Distance(feet,f.leaf?f.leaf.position:f.slot.pivot);
    }
    readonly RaycastHit[] occlusion=new RaycastHit[24];
    void PrepareDoors()
    {
        fittings=new Fitting[data.doors.Length];
        for(int i=0;i<fittings.Length;i++)
        {
            Door slot=data.doors[i];
            Profile shape=data.profiles[slot.profile];
            Transform leaf=hinges[i];
            fittings[i]=new Fitting{
                slot=slot,palette=shape,leaf=leaf,tune=slot.tune*shape.pitch,
                latch=leaf?leaf.InverseTransformPoint(slot.strike):slot.strike,
                bearing=leaf?leaf.InverseTransformPoint(slot.pivot):slot.pivot
            };
            if(!interfaces.ContainsKey(slot.key))interfaces.Add(slot.key,fittings[i]);
            if(leaf&&slot.key.StartsWith("Underkeep/Ward/",System.StringComparison.Ordinal))grilles.Add(leaf);
        }
    }
    float Blocking(Vector3 target,Transform source)
    {
        float range=Distance(head,target);
        if(range<1.68f)return 0;
        Vector3 axis=(target-head)/range;
        Vector3 across=Vector3.Cross(axis,Vector3.up).normalized*.254f+Vector3.up*.148f;
        float blocked=0;
        for(int side=-1;side<=1;side+=2)
        {
            Vector3 start=head+side*across;
            int count=Physics.RaycastNonAlloc(start,axis,occlusion,range-.36f,Physics.DefaultRaycastLayers,QueryTriggerInteraction.Ignore);
            float best=range,remaining=0;
            Transform obstruction=null;
            for(int k=0;k<count;k++)
            {
                var hit=occlusion[k];Transform other=hit.collider.transform;
                if(hit.distance>=best||hit.distance<.19f||!other)continue;
                if(source&&(other==source||other.IsChildOf(source)))continue;
                if(traveller&&other==traveller.body.transform)continue;
                obstruction=other;best=hit.distance;remaining=Distance(hit.point,target);
            }
            if(!obstruction)continue;
            bool thin=false;
            for(Transform t=obstruction;t;t=t.parent)
            {
                if(grilles.Contains(t)){thin=true;break;}
            }
            blocked+=.5f*(thin?.43f:Lerp(.53f,1,Soft(.44f,1.45f,remaining)));
        }
        return blocked;
    }
    void Strike(Fitting d,int choice,float trim=0)
    {
        var spec=d.palette.events[choice];
        if(string.IsNullOrEmpty(spec.key))return;
        // doors.gd replaces the stream on a single catch per fitting. A
        // quick reversal must not drag the old slam along with a new pull.
        // The bearing and any other thresholds have independent voices.
        for(int i=playing.Count-1;i>=0;i--)
            if(playing[i].fitting==d){Park(i);break;}
        Vector3 point=d.Handle;
        float gain=DB(d.palette.level+trim+spec.db+R(-.69f,.37f));
        if(Hit("door_"+spec.key,point,gain,spec.pitch*d.tune*R(.969f,1.032f),Mix.Doors,true,d.first>=0?null:d.leaf,d.latch,
               d.palette.unit,d.palette.reach,gain*1.2022644f,d)!=null)
            DoorHits++;
    }
    void Release(Fitting d,bool locked)
    {
        if(elapsed-d.grip<.105f)return;
        d.grip=elapsed;
        Strike(d,locked&&!string.IsNullOrEmpty(d.palette.events[6].key)?6:0);
    }
    public void Grip(int doorIndex,bool locked=false)
    {
        if(!ready || doorIndex<0)return;
        string key=null;
        foreach(Fitting d in fittings)
            if(System.Array.IndexOf(d.slot.indices,doorIndex)>=0){key=d.slot.key;break;}
        if(key==null)return;
        foreach(Fitting d in fittings)
        {
            // Only the four underkeep mechanisms unlock before any motion.
            // Other doors must not sound while physically held at rest.
            if(d.slot.key!=key||!d.delayed)continue;
            d.locked=locked||openings&&d.way!=null&&d.way.cell&&openings.Padlocks;
            if(d.open>0)continue;
            d.primed=d.way==null||d.way.target>.5f;
            if(d.primed)Release(d,d.locked);
        }
    }
    float Hardware(string part)
    {
        WIMachinery w=WIMachinery.Current;
        if(!w)return 0;
        switch(part)
        {
            case "FireLeaf":return w.cabinDoors[0];
            case "WaterLeaf":return w.cabinDoors[1];
            case "EarthLeaf":return w.cabinDoors[2];
            case "WaterShelf":return Clamp01(w.hatch/.354f);
            case "Secret":return Clamp01((w.hatch-.382f)/.618f);
            case "Surgery":return w.surgery;
            case "VaultLeaf":return w.vaultLeaf;
            case "Louvre":return w.louvre;
            case "Safe":return w.safe;
            case "AidWest":return w.aid;
            case "DrainDoor":return w.sluice;
            default:return 0;
        }
    }
    void Bearing(Fitting d,float velocity,int sign)
    {
        var spec=d.palette.events[2];
        if(string.IsNullOrEmpty(spec.key))return;
        Vector3 point=d.Pin;
        if(d.motion==null || !d.motion.sound.isPlaying)
        {
            if(Distance(head,point)>d.palette.reach)return;
            if(d.motion==null)d.motion=bearings.Count>0?bearings.Pop():NewLine("Bearing",false);
            var v=d.motion;
            d.ratio=d.tune*spec.pitch*R(.96f,1.04f);
            d.motionGain=DB(d.palette.level+spec.db+R(-.54f,.28f));
            v.sound.clip=Next("door_"+spec.key);
            if(!v.sound.clip)return;
            v.sound.pitch=d.ratio*.82f;
            v.MixTo(0,1);v.sound.priority=62;v.width=.73f;
            v.near=d.palette.unit;v.reach=d.palette.reach;v.level=0;v.ceiling=0;
            v.bus=Mix.Doors;v.Set(point,true);
            v.owner=null;v.fitting=d.first>=0?d:null;
            if(v.fitting==null)v.Pin(d.leaf,d.bearing);
            v.sound.time=R(0,.063f);
            v.active=true;
            UpdateVoice(v,true);
            v.sound.Play();
        }
        float pitch=d.ratio*(.783f+.232f*velocity)*(sign<0?.959f:1);
        d.motion.sound.pitch=Approach(d.motion.sound.pitch,pitch,27,dt);
    }
    void ParkBearing(Fitting d)
    {
        d.motion.Stop();d.energy=0;
        d.motion.owner=null;d.motion.fitting=null;bearings.Push(d.motion);d.motion=null;
    }
    void ResetDoorStudy()
    {
        // SetStart can still override individual ways after StudyPose.
        // Read the final installed phases in the next Doors pass.
        foreach(var d in fittings)
        {
            if(d.motion!=null)ParkBearing(d);
            d.initialized=d.primed=d.locked=false;
            d.energy=d.pressure=d.travel=d.reverse=0;
            d.grip=d.strike=-1;d.direction=0;
        }
        alignHatches=true;
    }
    void Doors()
    {
        foreach(var d in fittings)
        {
            bool underground=d.slot.indices.Length==0;
            bool seated=false;
            float progress=Clamp01(underground?Hardware(d.slot.key):d.first>=0?d.Pair(out seated):
                d.way!=null?d.way.phase:IslandSpace.State(d.slot.key));
            if(d.initialized&&progress==d.open&&d.motion==null)continue;
            if(d.way!=null)
            {
                if(d.way.cell&&openings)d.locked=openings.Padlocks;
                if(d.palette.name=="Rings")
                {
                    var rail=d.way.leaves[0];
                    Vector3 draw=rail.rail*Lerp(rail.span,rail.expanded,d.way.Open);
                    d.latch=draw-Vector3.up*.285f;
                    d.bearing=draw-Vector3.up*.058f;
                    if(d.motion!=null)d.motion.local=d.bearing;
                }
            }
            if(!d.initialized){d.open=progress;d.initialized=true;continue;}
            float a=d.open,b=progress;
            d.open=progress;
            d.pressure=0;
            // MoveTowards terminates exactly. Its final residual can be
            // under 1e-6 (e.g. the kiln cover closing at 165 Hz).
            if(b!=a)
            {
                int sign=b>a?1:-1;
                if(a==0&&!d.primed)Release(d,d.locked);
                if(a==1 && elapsed-d.strike>.136f)Strike(d,1);
                d.primed=false;
                if(sign!=d.direction)
                {
                    d.travel=0;d.direction=sign;
                    if(d.motion!=null&&d.motion.active)d.reverse=.042f;
                }
                d.travel+=Abs(b-a);
                float da=(underground||d.way!=null)&&!d.palette.linear?Abs(Soft(0,1,b)-Soft(0,1,a)):Abs(b-a);
                float velocity=Clamp(.46f*da/dt,0,1.32f);
                d.pressure=.061f+.913f*Sqrt(velocity);
                if(d.reverse>0){d.pressure*=.56f;d.reverse=Max(0,d.reverse-dt);}
                Bearing(d,velocity,sign);
                if(b==0||b==1)
                {
                    d.pressure=0;
                    if(elapsed-d.strike>.075f)
                    {
                        d.strike=elapsed;
                        int index=d.locked&&!string.IsNullOrEmpty(d.palette.events[5].key)?5:4;
                        Strike(d,b>.5f?3:index,-12*(1-Soft(0,.357f,d.travel)));
                    }
                }
                else if(seated&&elapsed-d.strike>.075f)
                {
                    // A free panel seats quietly. Do not fire the full
                    // catch until the other edge closes the pair.
                    d.strike=elapsed;
                    Strike(d,d.way.target>.5f?3:4,-6);
                }
            }
            if(d.motion==null || !d.motion.active)continue;
            d.energy=Approach(d.energy,d.pressure,d.pressure>d.energy?47:62,dt);
            if(d.pressure==0 && d.energy<.003f)
                ParkBearing(d);
            else
            {
                d.motion.level=d.motionGain*Max(.001f,d.energy);
                d.motion.ceiling=d.motion.level*1.2022644f;
                UpdateVoice(d.motion,false);
            }
        }
    }
}
