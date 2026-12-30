using UnityEngine;
using System;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// E changes one goal for an opening. Hardware-linked sets move together.
// The ground-floor passage leaves have separate hinges and swept guards.
public sealed class IslandDoors:MonoBehaviour {
    public IslandLeafMotion finishes {get;private set;}
    [Serializable] public sealed class Leaf {
        [NonSerialized] public IslandLeafMotion.Joint skin;
        public Transform hinge;
        public Vector3 grip, axis, rail;
        public Quaternion rest;
        public Collider[] shapes;
        public GameObject backing;
        public GameObject[] locks;
        public float radians,span,expanded,drop;
        public Material[] folds;
        [NonSerialized] public Vector3 pivot;
        [NonSerialized] public float clearanceSquared,phase;
        [NonSerialized] public Vector3 panel;
        [NonSerialized] public float width,height;
        [NonSerialized] public bool blocked;
        public Vector3 Handle(float aperture)=>hinge.TransformPoint(span==0?grip:rail*(Lerp(span,expanded,aperture)-.027f)-Vector3.up*.623f);
    }
    [Serializable] public sealed class Way {
        public string id,title;
        public int index;
        public Leaf[] leaves;
        public float speed,reach,delay,initial;
        public Vector3 anchor;
        public bool fixedGrip,cell;
        [NonSerialized] public float phase,target,pause;
        [NonSerialized] public bool blocked;
        [NonSerialized] public string opening,closing;
        [NonSerialized] public float panelReach,handleReach,handleWidth,minForward;
        [NonSerialized] public Vector3 threshold;
        [NonSerialized] public bool gallery,kiln;
        [NonSerialized] public bool washroom,terrace,acrossX,independent;
        [NonSerialized] public float spread;
        public float LeafPhase(int index)=>independent?leaves[index].phase:phase;
        public float Open=>id=="Court"?phase:Ease(phase);
    }
    public Way[] ways;
    public Material[] service,balcony,feeds,garden,reflected,borrowed,greenhouse,gallery,warehouse;
    float lastNight=-1, lastDim=-1, previousBath=-1,previousClinic=-1;
    static float Curve(float x,float a,float b)=>SmoothStep(0,1,InverseLerp(a,b,x));
    public void Light(float night){
        IslandRoomLights.Update(night,index["D/Service"].Open,index["M/Balcony"].Open,index["Underkeep/Kiln/Hatch"].phase);
        var dim=Shader.GetGlobalFloat("_WI_BathOverride")>.5f?Shader.GetGlobalFloat("_WI_BathNight"):night;
        var shower=index["Showers"].phase;var clinic=index["Clinic"].phase;
        if(shower==previousBath&&clinic==previousClinic&&night==lastNight&&dim==lastDim)return;
        previousBath=shower;previousClinic=clinic;
        lastDim=dim;lastNight=night;
        Vector4 pair=new(Curve(index["Showers"].phase,.01f,.93f)*Lerp(1,.32f,dim),Curve(index["Clinic"].phase,.01f,.92f)*Lerp(1,.28f,night),0,0);
        foreach(var m in borrowed)m.SetVector("_WI_borrowed",pair);
    }
    public string[] caps;
    public CapsuleCollider clearance;
    readonly Dictionary<string,Way> index=new();
    readonly Dictionary<Collider,(Way way,Leaf leaf)> owners=new();
    readonly List<Way> basement=new();
    public Way Highlight {get;private set;}
    Leaf selected;
    public void ClearFocus(){Highlight=null;selected=null;}
    public Way Find(string key)=>index.TryGetValue(key,out var v)?v:null;
    internal Vector3 MovingGrip=>selected!=null?selected.Handle(Highlight.Open):Highlight.anchor;
    public bool Padlocks {get;private set;}=true;
    public bool AnyMotion {get;private set;}
    float pipeLight;
    static readonly int Main=Shader.PropertyToID("_WI_MainDoor");
    static readonly int Pull=Shader.PropertyToID("_WI_pull"),Stretch=Shader.PropertyToID("_WI_stretch"),Gust=Shader.PropertyToID("_WI_gust"),Opened=Shader.PropertyToID("_WI_opened");
    public event Action<int,bool> Grip;
    static float Ease(float phase)=>phase*phase*(3-2*phase);
    static void ConfigureReach(Way way){
        // Values from the original room pickers. In particular, the pulls
        // on adjacent clothes lockers are only 429 mm apart.
        way.panelReach=way.handleReach=way.reach;
        way.handleWidth=0;
        way.independent=way.id is "Dining" or "Garden" or "Palmhouse" or "WestReturn" or
            "Warehouse" or "MainDoor" or "SouthGrounds" or "WestGrounds";
        if(way.fixedGrip){
            // U/panels.gd uses the clear width from each room's corridor
            // record, not the smaller swept volume of the movable leaves.
            switch(way.leaves[0].hinge.name){
                case "Leaf Passage":
                    way.spread=.44f*(way.id.StartsWith("Upper/Salon/",StringComparison.Ordinal)?1.498f:1.248f);
                    break;
                case "Leaf Library east":case "Leaf Library west":
                    way.spread=.44f*2.672f;way.acrossX=true;break;
                case "Leaf Upper S":case "Leaf Upper N":
                    way.spread=.44f*1.747f;break;
                case "Casement L":case "Casement R":
                    way.terrace=way.acrossX=true;break;
            }
            return;
        }
        if(way.id=="Court"||way.id.StartsWith("Underkeep/",StringComparison.Ordinal))return;
        if(way.id.StartsWith("W/",StringComparison.Ordinal)){
            way.washroom=true;
            way.panelReach=2.074f;way.handleReach=1.967f;way.handleWidth=.186f;way.minForward=.009f;
        }else if(way.id.StartsWith("H/",StringComparison.Ordinal)){
            way.handleReach=2.08f;way.handleWidth=.273f;way.minForward=.014f;
        }else if(way.id.StartsWith("D/",StringComparison.Ordinal)||way.id.StartsWith("M/",StringComparison.Ordinal)){
            way.panelReach=2.19f;way.handleReach=1.963f;way.handleWidth=.239f;way.minForward=.014f;
        }else{
            way.panelReach=2.338f;way.handleReach=2.256f;way.handleWidth=.232f;way.minForward=.05f;
        }
    }
    static Vector3 ClosedPoint(Leaf leaf,Vector3 local){
        var hinge=leaf.hinge;
        return hinge.parent.TransformPoint(hinge.localPosition+leaf.rest*Vector3.Scale(hinge.localScale,local));
    }
    void Threshold(Way way){
        if(way.id=="W/Lift"){
            var leaf=way.leaves[0];
            way.threshold=ClosedPoint(leaf,leaf.grip);
        }
        if(!way.id.StartsWith("Underkeep/",StringComparison.Ordinal))return;
        // Recover the centre of the authored doorway from the main panel
        // at rest, including gallery gates which start fully open.
        way.gallery=way.id.StartsWith("Underkeep/Gallery/",StringComparison.Ordinal);
        way.kiln=way.id.StartsWith("Underkeep/Kiln/",StringComparison.Ordinal);
        var centre=Vector3.zero;
        foreach(var leaf in way.leaves){
            if(leaf.shapes.Length==0||leaf.shapes[0] is not BoxCollider box)return;
            var local=leaf.hinge.InverseTransformPoint(box.transform.TransformPoint(box.center));
            centre+=ClosedPoint(leaf,local);
            // Undo the fit allowance in B/*/threshold.gd. The usable face
            // extends to the jamb, a few millimetres beyond the solid box.
            leaf.panel=local;
            leaf.width=way.gallery?box.size.x+.005f:way.kiln?box.size.x:box.size.z+.011f;
            leaf.height=way.gallery?box.size.y+.01f:way.kiln?box.size.y:box.size.y+.017f;
        }
        centre/=way.leaves.Length;
        centre.y=way.leaves[0].pivot.y+(way.gallery?1.233f:way.kiln?(way.id=="Underkeep/Kiln/Hatch"?.736f:1.325f):1.184f);
        way.threshold=centre;
        basement.Add(way);
    }
    public void Initialize(){
        // The query shape has to exist in the native physics scene for ComputePenetration.
        // It lives outside the island, is never a solid, and is queried at explicit poses.
        clearance.enabled=false;
        clearance.transform.position=Vector3.down*2048;
        clearance.gameObject.layer=2;
        clearance.isTrigger=true;
        clearance.enabled=true;
        index.Clear();owners.Clear();basement.Clear();
        finishes??=new IslandLeafMotion();
        finishes.Clear();lastNight=-1;
        bool articulated=!(IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-static-doors"));
        int hinges=0;
        foreach(var d in ways){
            index.Add(d.id,d);
            d.phase=d.target=d.initial;
            d.blocked=false;d.pause=0;
            ConfigureReach(d);
            foreach(var leaf in d.leaves){
                // Move compound door colliders through the dynamic broad
                // phase. The hinge transform still owns every pose. Never
                // queue a delayed MoveRotation or interpolate between poses:
                // Walk and the picking rays consume this substep immediately
                // after SyncTransforms. Curtains stretch the shape itself.
                if(articulated&&leaf.span==0&&!leaf.hinge.TryGetComponent<Rigidbody>(out _)){
                    var motion=leaf.hinge.gameObject.AddComponent<Rigidbody>();
                    motion.isKinematic=true;
                    motion.useGravity=false;
                    motion.interpolation=RigidbodyInterpolation.None;
                    hinges++;
                }
                // All hinges and rails have fixed pivots, including the
                // opening pairs. Only the grip and collider poses move.
                leaf.skin=leaf.span==0?finishes.Add(leaf):null;
                leaf.pivot=leaf.hinge.position;leaf.phase=d.phase;leaf.blocked=false;
                // The outer arch of MainDoor reaches 5.56 m from its hinge.
                // A fixed five metre rejection misses flying visitors there.
                float radius=0;
                foreach(var c in leaf.shapes)if(c){
                    owners[c]=(d,leaf);
                    var bounds=c.bounds;
                    radius=Max(radius,Vector3.Distance(bounds.center,leaf.pivot)+bounds.extents.magnitude);
                }
                if(leaf.span>0)radius=Max(radius,new Vector2(leaf.expanded,leaf.drop+.033f).magnitude+.025f);
                radius+=IslandJourney.Height*.5f;
                leaf.clearanceSquared=radius*radius;
            }
            Threshold(d);
            // Keep the gallery's room label separate from its action. The
            // upper floor uses the same verbs as the original panel prompts.
            d.opening=(d.gallery?"E    开门  ·  ":"E   打开")+d.title;
            d.closing=(d.gallery?"E    关门  ·  ":d.fixedGrip?"E   关上":"E   关闭")+d.title;
            Pose(d);
        }
        if(hinges>0&&IslandJourney.Flag("wi-study"))Debug.Log("[IslandDoors] kinematic hinges="+hinges);
        Padlocks=true;
        pipeLight=0;
        Remap(true);
        Physics.SyncTransforms();
    }
    public static Quaternion Turn(Leaf l,float k)=>Quaternion.AngleAxis(-l.radians*k*Rad2Deg,l.axis)*l.rest;
    void Pose(Way d){
        float u=d.Open,widest=0;
        foreach(var l in d.leaves){
            if(d.independent)u=Ease(l.phase);
            widest=Max(widest,u);
            if(l.span>0){
                float width=Lerp(l.span,l.expanded,u);
                if(l.shapes.Length>0&&l.shapes[0] is BoxCollider box){
                    box.size=new Vector3(width,l.drop,.046f);
                    box.transform.localPosition=l.rail*(width*.5f)-Vector3.up*(l.drop*.5f+.033f);
                }
                var drift=l.rail*(width-l.span);drift.z=-drift.z;
                foreach(var m in l.folds){
                    if(m.HasProperty(Pull))m.SetVector(Pull,drift);
                    if(m.HasProperty(Stretch))m.SetFloat(Stretch,u);
                    if(m.HasProperty(Gust))m.SetFloat(Gust,d.blocked?0:Sin(d.phase*PI));
                }
            }else{
                l.hinge.localRotation=Turn(l,u);
                finishes.Pose(l.skin,u);
            }
            if(l.backing)l.backing.SetActive(u>.001f);
            if(d.cell)foreach(var locker in l.locks)locker.SetActive(Padlocks && d.target<.5f&&u<.0001f);
        }
        // The portal stays visible if any free leaf has opened. Authored
        // floor light follows the first hinge, not the average audio phase.
        IslandSpace.Set(d.id,widest);
        float first=d.LeafPhase(0);
        if(d.id=="MainDoor"){
            var left=d.leaves[2];var right=d.leaves[3];
            Shader.SetGlobalVector(Main,new Vector4(left.radians*Ease(left.phase),right.radians*Ease(right.phase),0,0));
        }
        switch(d.id){
            case "Garden":
                foreach(var m in garden)m.SetFloat("_WI_aperture",Curve(first,0,.87f));
                foreach(var m in reflected)m.SetFloat("_WI_garden",Curve(first,0,.932f));
                break;
            case "CourtPassage":foreach(var m in gallery)m.SetFloat("_WI_gallery_open",Curve(d.phase,0,.79f));break;
            case "Palmhouse":foreach(var m in greenhouse)m.SetFloat("_WI_house",Curve(first,0,.838f));break;
            case "Warehouse":
                IslandSpace.Set("WarehousePhase",first);
                foreach(var m in warehouse)m.SetFloat("_WI_aperture",Curve(first,0,.86f));
                break;
        }
        if(d.id=="D/Service"||d.id=="M/Balcony"){
            foreach(var m in d.id=="D/Service"?service:balcony)m.SetFloat(Opened,u);
            IslandSpace.Set(d.id=="D/Service"?"Service":"Balcony",u);
        }
    }
    public void ChangeLocks(){
        Padlocks=!Padlocks;
        foreach(var d in ways)if(d.cell)Pose(d);
    }
    public void Toggle(Way d){
        if(d==null)return;
        d.target=d.target>=.5f?0:1;
        d.pause=d.target>.5f?d.delay:0;d.blocked=false;
        if(d.independent)foreach(var leaf in d.leaves)leaf.blocked=false;
        Grip?.Invoke(d.index,d.cell&&Padlocks&&d.target>.5f&&d.phase<=.0001f);
        if(d.cell)Pose(d);
    }
    public void Force(string id,float value){
        Way d=Find(id);
        if(d==null)return;
        d.phase=d.target=Clamp01(value);d.pause=0;d.blocked=false;lastNight=-1;
        foreach(var leaf in d.leaves){leaf.phase=d.phase;leaf.blocked=false;}
        Pose(d);Remap(true);
    }
    public void Use()=>Toggle(Highlight);
    static float Penetration(Collider c,Vector3 center,Quaternion q,Collider body,Vector3 p){
        return Physics.ComputePenetration(c,center,q,body,p,Quaternion.identity,out _,out float depth)?depth:0;
    }
    bool Obstructed(Leaf l,float current,float u,Vector3 p){
        if((p-l.pivot).sqrMagnitude>l.clearanceSquared)return false;
        Transform t=l.hinge;
        if(l.span>0){
            if(u<=current)return false;
            Vector3 a=t.InverseTransformPoint(p);float len=Vector3.Dot(a,l.rail);
            if(len<Lerp(l.span,l.expanded,current))return false;
            Vector3 nearest=l.rail*Clamp(len,0,Lerp(l.span,l.expanded,u));nearest.y=Clamp(a.y,-l.drop-.033f,-.033f);
            a.y=MoveTowards(a.y,nearest.y,clearance.height*.5f-clearance.radius);
            return (a-nearest).sqrMagnitude<Pow(clearance.radius+.025f,2);
        }
        Quaternion to=t.parent.rotation*Turn(l,u);
        Quaternion change=to*Quaternion.Inverse(t.rotation);
        foreach(var shape in l.shapes){
            if(!shape.enabled||shape.isTrigger)continue;
            Transform b=shape.transform;
            Vector3 end=t.position+change*(b.position-t.position);
            var after=Penetration(shape,end,change*b.rotation,clearance,p);
            if(after>0 && after>Penetration(shape,b.position,b.rotation,clearance,p)+.000001f)return true;
        }
        return false;
    }
    bool AdvanceDoor(Way d,float dt,Vector3 p){
        if(d.independent){
            // landings.gd ticks both leaves even when one of them is held.
            // MainDoor also shares its command with a second physical pair.
            float sum=0;bool moved=false;
            d.blocked=false;
            foreach(var l in d.leaves){
                if(l.phase!=d.target){
                    float next=MoveTowards(l.phase,d.target,dt*d.speed);
                    l.blocked=Obstructed(l,Ease(l.phase),Ease(next),p);
                    if(l.blocked)d.blocked=true;
                    else{l.phase=next;moved=true;}
                }
                sum+=l.phase;
            }
            d.phase=sum/d.leaves.Length;
            // One remaining float increment on a held leaf can round out
            // of the average. Never let that skip its last physical step.
            if(d.phase==d.target)foreach(var l in d.leaves)if(l.phase!=d.target){d.phase=l.phase;break;}
            return moved;
        }
        bool court=d.id=="Court";
        float rate=court?(1.31f+Sin(d.phase*3.054326f)*1.03f)/1.527163f:d.speed;
        float trial=MoveTowards(d.phase,d.target,dt*rate);
        float u=court?trial:Ease(trial);
        foreach(var l in d.leaves){
            if(!Obstructed(l,d.Open,u,p))continue;
            bool held=d.blocked;d.blocked=true;
            if(!held&&l.span>0)Pose(d);
            return false;
        }
        d.blocked=false;d.phase=trial;
        return true;
    }
    void Remap(bool forced){
        float bath=IslandSpace.State(caps[0]),atelier=IslandSpace.State(caps[1]),fire=IslandSpace.State(caps[2]);
        if(!forced&&IslandSpace.State("Bath")==bath&&IslandSpace.State("Atelier")==atelier&&IslandSpace.State("Fire")==fire)return;
        IslandSpace.Set("Bath",bath);IslandSpace.Set("Atelier",atelier);IslandSpace.Set("Fire",fire);
        // The local shaft follows the eased hinge, while Spouts/lacquer
        // receives the three linear actuator phases from inspection.gd.
        bath=index[caps[0]].phase;atelier=index[caps[1]].phase;fire=index[caps[2]].phase;
        foreach(var f in feeds){
            if(f.HasProperty("_WI_bath"))f.SetFloat("_WI_bath",bath);
            if(f.HasProperty("_WI_artist"))f.SetFloat("_WI_artist",atelier);
            if(f.HasProperty("_WI_furnace"))f.SetFloat("_WI_furnace",fire);
            if(f.HasProperty("_WI_probe"))f.SetFloat("_WI_probe",pipeLight);
        }
    }
    public void Step(float elapsed,Vector3 feet){
        AnyMotion=false;
        bool moved=false;
        bool thin=IslandSpace.InPipe;
        Vector3 p=feet+Vector3.up*(thin?1.313325f:.745f);
        float radius=thin?.092f:.238f;
        if(Abs(clearance.radius-radius)>.0001f){
            if(thin){clearance.radius=radius;clearance.height=.185f;}
            else{clearance.height=1.49f;clearance.radius=radius;}
        }
        foreach(Way d in ways){
            if(d.phase==d.target)continue;
            AnyMotion=true;
            float remaining=elapsed;
            if(d.pause>0){
                float delay=Min(d.pause,remaining);
                d.pause-=delay;remaining-=delay;
            }
            while(remaining>0&&d.phase!=d.target){
                float dt=Min(.0125f,remaining);remaining-=dt;
                if(!AdvanceDoor(d,dt,p))break;
                Pose(d);moved=true;
            }
        }
        float light=MoveTowards(pipeLight,thin?1:0,3.21f*elapsed);
        bool changed=light!=pipeLight;pipeLight=light;Remap(changed);
        IslandSpace.Set("terrace",IslandSpace.State(feet.z< -4?"Upper/Studio/@Node3D@2160":"Upper/Salon/@Node3D@2355"));
        if(moved)Physics.SyncTransforms();
    }
    public static float Score(Vector3 eye,Vector3 look,Vector3 point,float reach,float radius,bool direct=false){
        Vector3 a=point-eye;float d=a.magnitude;
        if(d>reach||d<.001f)return float.PositiveInfinity;
        float z=Vector3.Dot(look,a);
        if(z<.015f && d>.28f || z<d*.28f&&d>.55f)return float.PositiveInfinity;
        float off=Sqrt(Max(0,d*d-z*z));
        if(!direct&&off>radius+.27f*d)return float.PositiveInfinity;
        return d*.74f+off*1.72f+(direct?-.39f:0);
    }
    internal string Status(){
        if(Highlight==null)return null;
        if(Highlight.independent&&selected!=null?selected.blocked:Highlight.blocked){
            if(Highlight.id.StartsWith("Underkeep/",StringComparison.Ordinal))return "请稍退让    ·    E  反向";
            if(Highlight.leaves[0].span>0)return "请让开浴帘    E  反向";
            if(Highlight.id=="W/Lift")return "请让开铁盖    E  反向";
            if(Highlight.washroom||Highlight.id.StartsWith("H/",StringComparison.Ordinal))
                return "请让开柜门    E  反向";
            return "请让开门扇    E  反向";
        }
        if(Highlight.leaves[0].span>0)return Highlight.target>.5f?"E   拉开浴帘":"E   合上浴帘";
        return Highlight.target>.5f?Highlight.closing:Highlight.opening;
    }
    static float FixedScore(Way way,Vector3 eye,Vector3 look){
        // On crossing an open upper-floor doorway the handle is no longer
        // in front of the visitor. Keep E available over the entire sill.
        var d=way.anchor-eye;
        float range=d.magnitude,distance=range;
        if(way.terrace){
            if(Abs(d.x)>1.769f)return float.PositiveInfinity;
            distance=new Vector3(Max(0,Abs(d.x)-.786f),Max(0,Abs(d.y)-.48f),d.z).magnitude;
        }else if(way.spread>0){
            float x=way.acrossX?d.z:d.x,z=way.acrossX?d.x:d.z;
            if(Abs(z)>way.spread+.962f||Abs(d.y)>1.96f)return float.PositiveInfinity;
            distance=new Vector3(x,Max(0,Abs(d.y)-.511f),Max(0,Abs(z)-way.spread)).magnitude;
            if(Abs(x)<.476f&&Abs(d.y)<1.29f)distance=Min(distance,.65f);
        }
        if(distance>way.reach||distance>.69f&&Vector3.Dot(look,d)<range*(way.terrace?.22f:.43f))
            return float.PositiveInfinity;
        return .74f*distance+.075f;
    }
    bool VisibleGrip(Way way,Vector3 eye,Vector3 point,bool fixedPoint=false){
        // A fixed opening and the moving grip use independent sight lines.
        if(!Physics.Linecast(eye,point,out var wall,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore))return true;
        if(owners.TryGetValue(wall.collider,out var owner))return owner.way==way;
        // Some fixed pulls are recessed in their own casing (the film
        // cabinet's authored anchor is 6 mm inside its static front).
        // Never reach past that casing, through a partition, or around
        // another movable leaf.
        return fixedPoint&&wall.collider is BoxCollider box&&(wall.point-point).sqrMagnitude<.012f*.012f
            &&box.ClosestPoint(point)==point;
    }
    float BasementScore(Way d,Vector3 eye,Vector3 look,float best){
        var first=d.leaves[0];
        if(d.gallery||d.kiln){
            // Room axes are the original axes with Z reversed. A stone
            // reveal or furnace side cuts off access to the moving tip.
            Vector3 p=first.hinge.parent.InverseTransformPoint(eye);
            if(d.gallery){
                if(Abs(p.x)>first.width+.838f||p.y>first.height+first.width+.23f||
                    Abs(p.x)>first.width+.13f&&p.z>.08f&&p.z<.69f)return best;
            }else if(d.id=="Underkeep/Kiln/Hatch"){
                if(p.z>.087f&&(Abs(p.x)>.793f||p.z>1.916f||p.y>1.465f))return best;
            }else if(p.z< -6.107f&&Abs(p.x)>.556f)return best;
        }
        float reach=d.gallery?2.196f:d.kiln?2.087f:2.071f;
        float face=d.gallery?.385f:d.kiln?.363f:.39f;
        float close=d.gallery?.877f:d.kiln?.72f:.769f;
        void Consider(Vector3 point,float cost=9f,bool aim=true){
            if(aim){
                Vector3 ray=point-eye;
                float distance=ray.magnitude;
                float dot=Vector3.Dot(look,ray)/Max(.001f,distance);
                if(distance<=reach&&(dot>=face||distance<=close))
                    cost=Min(cost,distance+(d.gallery||d.kiln?.77f:.89f)*(1-dot));
            }
            if(cost<best&&VisibleGrip(d,eye,point))best=cost;
        }
        Consider(d.threshold);
        foreach(var leaf in d.leaves){
            var hinge=leaf.hinge;
            Vector3 p=hinge.InverseTransformPoint(eye);
            Vector3 tip=leaf.grip,ap=leaf.panel;
            float w=leaf.width,h=leaf.height;
            if(d.gallery){
                // Two real grips face into the passage after a paired
                // arch opens. Both the tip and its return towards the
                // pivot are selectable obliquely across the gallery.
                tip.y=1.062f;
                Consider(hinge.TransformPoint(tip));
                Consider(hinge.TransformPoint(Vector3.Lerp(tip,Vector3.up*1.41f,.64f)));
                float side=Sign(tip.x),x=Clamp(p.x*side,0,w);
                ap.x=x*side;
                ap.y=Clamp(p.y,.01f,h+Sqrt(Max(0,w*w-(w-x)*(w-x))));
                float faceGap=Vector3.Distance(ap,p)-.058f;
                tip.y=Clamp(p.y,.871f,1.17f);
                tip.z=Clamp(p.z,tip.z-.11f,tip.z+.11f);
                float tipGap=Vector3.Distance(tip,p)-.079f;
                float near=Min(faceGap,tipGap);
                if(near<.737f)Consider(hinge.TransformPoint(faceGap<tipGap?ap:tip),.381f+near,false);
                continue;
            }
            // Find the nearest point on the moving panel, rather than
            // requiring a direct ray down the middle of a narrow room.
            if(d.kiln){
                ap.x=Clamp(p.x,ap.x-w*.5f,ap.x+w*.5f);
                ap.y=Clamp(p.y,ap.y-h*.5f,ap.y+h*.5f);
            }else{
                tip.z=ap.z+Sign(tip.z)*(d.cell?.304f:.299f);
                tip.y=1.071f;
                ap.z=Clamp(p.z,ap.z-w*.5f,ap.z+w*.5f);
                ap.y=Clamp(p.y,.01f,h);
            }
            Consider(hinge.TransformPoint(tip));
            float gap=Vector3.Distance(ap,p);
            bool beside=d.kiln?gap<.816f:gap<.757f&&Abs(p.y-1.4f)<1.14f;
            Consider(hinge.TransformPoint(ap),beside?gap+(d.kiln?.439f:.412f):9f);
        }
        return best;
    }
    void Nearby(Vector3 eye,Vector3 look,ref float best){
        // The moving iron lid otherwise carries its only target clear of
        // the gaze for almost half a second before R becomes available.
        var lid=index["W/Lift"];
        Vector3 arm=lid.threshold-eye;
        if(lid.phase>0&&arm.sqrMagnitude<lid.handleReach*lid.handleReach){
            float z=Vector3.Dot(arm,look),off=(arm-look*z).magnitude;
            if(z>lid.minForward&&off<lid.handleWidth&&VisibleGrip(lid,eye,lid.threshold)){
                Highlight=lid;best=.74f*arm.magnitude+1.72f*off;return;
            }
        }
        if(eye.y> -1.7f||IslandSpace.Region(eye-Vector3.up*IslandJourney.Eye)!="B")return;
        // B/underkeep.gd and its four threshold pickers retain the empty
        // aperture and the near side of an open leaf as valid E targets.
        float limit=2.38f;
        foreach(var d in basement){
            if((d.threshold-eye).sqrMagnitude>16f)continue;
            float cost=BasementScore(d,eye,look,limit);
            if(cost<limit){Highlight=d;best=limit=cost;}
        }
    }
    public string Prompt(Vector3 eye,Vector3 look,out float best){
        best=float.PositiveInfinity;ClearFocus();
        bool hit=Physics.Raycast(eye,look,out var target,2.68f,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore);
        float limit=hit?target.distance:2.68f;
        if(hit&&owners.TryGetValue(target.collider,out var direct)&&target.distance<=direct.way.panelReach){
            Highlight=direct.way;selected=direct.leaf;
            best=.74f*limit-.39f;
        }
        // A normal straight approach from the centre of the road lands on
        // the 20 mm seam. The two short offsets only pick an adjoining,
        // closed pair closer than any solid already hit by the middle ray.
        Vector3 side=Vector3.Cross(Vector3.up,look).normalized*.016f;
        for(int j=-1;j<=1;j+=2){
            if(!Physics.Raycast(eye+side*j,look,out var edge,limit,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore)
                ||edge.distance>=limit||!owners.TryGetValue(edge.collider,out var owner)
                ||owner.way.leaves.Length<2||edge.distance>owner.way.panelReach)continue;
            if((owner.way.independent?owner.leaf.phase:owner.way.phase)>=.013f)continue;
            limit=edge.distance;Highlight=owner.way;selected=owner.leaf;
            best=.74f*limit-.39f;
        }
        if(Highlight!=null&&Highlight.washroom){
            // A swung pull may stand in front of a neighbouring door's face.
            // Only a precise aim at the exposed, nearer pull wins that tie.
            float tolerance=.074f;
            foreach(var w in ways){
                if(!w.washroom)continue;
                foreach(var l in w.leaves){
                    Vector3 grip=l.Handle(w.Open),v=grip-eye;
                    float z=Vector3.Dot(v,look),length=v.magnitude;
                    if(z<w.minForward||length>Min(w.handleReach,limit+.046f))continue;
                    float off=(v-look*z).magnitude;
                    if(off>=tolerance||!VisibleGrip(w,eye,grip))continue;
                    Highlight=w;selected=l;tolerance=off;best=.74f*length+1.72f*off-.39f;
                }
            }
        }
        if(Highlight!=null)return Status();
        foreach(var d in ways){
            float aperture=d.Open;
            if(d.fixedGrip){
                float fixedScore=FixedScore(d,eye,look);
                if(fixedScore<best&&VisibleGrip(d,eye,d.anchor,true)){Highlight=d;selected=null;best=fixedScore;}
                // Empty upper doorways use the authored sill. An invisible
                // cone around each swung grip must not extend that reach.
                // A real hit on the panel is handled before this fallback.
                if(d.spread>0||d.terrace)continue;
            }
            foreach(var l in d.leaves){
                if((eye-l.pivot).sqrMagnitude>24)continue;
                var a=l.Handle(aperture);
                float val;
                if(d.handleWidth>0){
                    Vector3 v=a-eye;
                    float z=Vector3.Dot(v,look);
                    if(z<d.minForward||v.sqrMagnitude>d.handleReach*d.handleReach)continue;
                    float off=(v-look*z).magnitude;
                    if(off>d.handleWidth)continue;
                    val=.74f*v.magnitude+1.72f*off;
                }else val=Score(eye,look,a,d.reach,d.title.Contains("柜")?.225f:.515f);
                if(val>=best||!VisibleGrip(d,eye,a))continue;
                Highlight=d;selected=l;best=val;
            }
        }
        if(Highlight==null)Nearby(eye,look,ref best);
        if(Highlight==null){
            // The court's paired gates can also be operated while crossing
            // the threshold. Their handles swing away from that crossing.
            var court=index["Court"];
            var left=court.leaves[0].pivot;var right=court.leaves[1].pivot;
            var middle=(left+right)*.5f;
            var v=eye-middle;
            if(v.sqrMagnitude<29&&v.y<2.55f+IslandJourney.Eye&&IslandSpace.Region(eye-Vector3.up*IslandJourney.Eye)=="A"){
                var axis=(right-left).normalized;
                if(Abs(Vector3.Dot(v,axis))<2.27f&&Abs(v.x*axis.z-v.z*axis.x)<2.72f&&
                    VisibleGrip(court,eye,middle+Vector3.up*IslandJourney.Eye)){
                    Highlight=court;best=v.magnitude;
                }
            }
        }
        return Status();
    }
}
