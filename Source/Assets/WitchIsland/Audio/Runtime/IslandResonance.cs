using UnityEngine;
using static UnityEngine.Mathf;
using Math=System.Math;

public sealed partial class IslandAudio
{
    static readonly Vector3 hub=new(41.94f,0,8.99f),sill=new(41.94f,-21.60f,17.153f);
    bool driveArmed,command,held,riding;
    int lastGate,lastIris,lastLid,lastGrille,lastSegment=-1,lastCall;
    int lastTooth=-1;
    static readonly string[] teeth={"tooth0","tooth1","tooth2","tooth3"};
    static readonly string[] settles={"settle0","settle1","settle2"};
    // Count physical crossings separately from the deliberately sparser
    // audible tooth pattern. Substeps may cross several pitches in one frame.
    internal int GateTicks {get;private set;}
    internal Vector3 GateContact {get;private set;}
    internal int CrownTicks {get;private set;}
    internal int ChainTicks {get;private set;}
    // The sum of the fourteen carriage offsets can leave a few microns of
    // signed round-off at the common datum. Do not count that as a tooth.
    static float Datum(float value)=>Abs(value)<.0001f?0:value;
    internal static int Crossings(float a,float b,float pitch,float phase=0)
        =>Abs(FloorToInt(Datum(b)/pitch+phase)-FloorToInt(Datum(a)/pitch+phase));
    float oldLeaf,oldLift,oldIris,oldDoor,oldLid,oldJack;
    Vector3 exchangeButton;
    float trainEnergy,liftEnergy,hitTrain,hitLift,through,support,panel;
    public int Teeth {get;private set;}
    public int ScrewTeeth {get;private set;}
    public int ArrivalBells {get;private set;}

    static float Range(float distance,float near,float far)
    {
        if(distance>=far)return 0;
        float t=Max(0,distance-near);
        return (1-Soft(far*.61f,far,distance))/Sqrt(1+t*t/(near*near));
    }
    static int Dir(float change,float resolution=100000)
        =>change*resolution>.5f?1:change*resolution<-.5f?-1:0;
    void Metal(string key,Vector3 at,float gain,float ratio=1)
    {
        if(gain>=.0018f&&Hit(key,at,gain,ratio,Mix.Machine)!=null)MachineHits++;
    }
    void Foundation(float gain,float ratio=1)
    {
        if(gain>=.002f)Hit(settles[Rand(3)],feet,gain,ratio,Mix.Structure,false);
    }
    void Tooth(Vector3 at,float gain,float ratio)
    {
        lastTooth=(lastTooth+1+Rand(3))%4;
        Metal(teeth[lastTooth],at,gain*R(.84f,1.04f),ratio*R(.92f,1.054f));
        Teeth++;
    }
    void Halo(string label,Vector3 point,float gain,float pitch)
    {
        string id=label=="grille"?"bogie":label=="lid"?"slots":label;
        Follow(label,id,gain,pitch,Mix.Machine,point,true,17,9.3f);
    }
    // A structure-borne low pass through the prison foundations, independent
    // of the air path through the freezer. Use broad continuous falloffs:
    // crossing a door, a ceiling or a sector boundary must not switch it.
    internal static float GateCoupling(Vector3 at)
    {
        float r=Distance(at,sill);
        float edge=Max(0,Max(Abs(at.x-2.4f)-54.3f,Abs(at.z-4)-25));
        float rim=Max(edge,at.y-15);
        float ground=1f-.89f*Soft(0,30,rim);
        float basement=Soft(1,12,-at.y)*(1-Soft(7,29,Max(0,
            Max(Abs(at.x-44)-17,Abs(at.z-26)-29))));
        float slab=Lerp(ground,1f,basement);
        return slab*(.44f+.56f*Range(r,14,118))*(1-Soft(99,145,r));
    }
    // These six recordings belong to the standalone vault only. The
    // interchangeable 938-entry bank (also used by other machines) is intact.
    [SerializeField,HideInInspector] AudioClip[] vaultRecordings;
    static readonly string[] vaultNames={
        "Drive_VaultIron","Drive_VaultFrame","Drive_VaultBiteA",
        "Drive_VaultBiteB","Drive_VaultCatch","Drive_VaultBlow"
    };
#if UNITY_EDITOR
    // The Windows build processor calls this on its in-memory scene copy.
    // Editor play also uses the same assets without saving a modified scene.
    public void PackVaultRecordings()
    {
        var clips=new AudioClip[vaultNames.Length];
        for(int i=0;i<clips.Length;i++){
            var name=vaultNames[i];
            var src=UnityEditor.AssetDatabase.LoadAssetAtPath<AudioClip>("Assets/WitchIsland/Windows/"+name+".wav");
            if(!src||src.name!=name||src.frequency!=32000||src.channels!=(i==1?2:1)||src.samples<16000)
                throw new System.InvalidOperationException("Invalid Windows gate recording: "+name);
            clips[i]=src;
        }
        vaultRecordings=clips;
    }
#endif
    void BindVaultRecordings()
    {
#if UNITY_EDITOR
        PackVaultRecordings();
#endif
        if(vaultRecordings==null||vaultRecordings.Length!=vaultNames.Length)
            throw new System.InvalidOperationException("Missing Windows gate recordings");
        for(int i=0;i<vaultNames.Length;i++){
            var clip=vaultRecordings[i];
            if(!clip||clip.name!=vaultNames[i])
                throw new System.InvalidOperationException("Mismatched Windows gate recording: "+vaultNames[i]);
            singles.Add(vaultNames[i],clip);
        }
    }

    // One event, two propagation paths. The spatial casting has a short
    // metallic edge. The masonry returns the slower body of the same impact.
    // Only Metal/Tooth count a mechanical action. Layers never advance either
    // the simulation, the shared RNG or the diagnostic event counter.
    void VaultStrike(Vector3 point,float airGain,float wallGain,bool bite,int sequence,float pitch)
    {
        string casting=bite?((sequence&1)==0?"Drive_VaultBiteA":"Drive_VaultBiteB"):"Drive_VaultCatch";
        Hit(casting,point,airGain,pitch,Mix.Machine);
        Hit("Drive_VaultBlow",feet,wallGain,.842f+.184f*pitch,Mix.Structure,false);
    }
    float oldGateTime;
    internal float GateStrength=>WIMachinery.Current?through*WIMachinery.Current.GateEnergy:0;

    void Portcullis(WIMachinery w)
    {
        float y=w.gate*WIMachinery.GateStroke;
        // The very last millimetre can span many frames. Use accepted
        // motor time for the edges, not a rounded world-space velocity.
        int direction=w.gateFraction>oldGateTime?1:w.gateFraction<oldGateTime?-1:0;
        float ratio=w.GateLoadSpeed;
        Vector3 where=sill+Vector3.up*(y+1.78f);
        float gain=Range(Distance(where,feet),7.8f,43),pass=0;
        if(sector=="Y")
        {
            pass=feet.z<37.41f&&feet.z>.51f-IslandSpace.Tail?1:feet.z<=.51f-IslandSpace.Tail?.138f+.49f*w.sluice:.162f+.37f*w.vaultLeaf;
            if(IslandSpace.InStore(feet))pass*=.485f;
            if(IslandSpace.IceHall(feet))pass*=.29f;
        }
        gain*=pass;
        through=GateCoupling(feet);
        if(direction!=lastGate)
        {
            if(direction!=0)
            {
                bool start=oldGateTime==0 || oldGateTime==1;
                Metal(start?"bolt":"shackle",where,gain*(start?.745f:.405f),direction>0?.797f:.712f);
                Foundation(through*(start?.48f:.293f),.762f);
                VaultStrike(where,gain*(start?.686f:.355f),through*(start?.526f:.247f),
                            false,0,start?(direction>0?.901f:.825f):1.128f);
            }
            else
            {
                bool seated=w.gateFraction==w.gateTarget;
                Metal(seated?"seat":"step",where,gain*(seated?.817f:.327f),y<.004f?.726f:.82f);
                Foundation(through*(seated?.872f:.287f),y<.004f?.716f:.813f);
                bool sillStop=seated&&w.gateFraction==0;
                VaultStrike(where,gain*(sillStop?.754f:seated?.593f:.327f),
                            through*(sillStop?.647f:seated?.475f:.226f),
                            false,0,sillStop?.792f:seated?.92f:1.158f);
            }
            lastGate=direction;
        }
        float[] rack=w.rack;
        bool authored=rack!=null&&rack.Length>=9;
        int count=Abs(w.ToothAt(y)-w.ToothAt(oldLeaf));
        if(direction!=0&&count!=0)
        {
            GateTicks+=count;
            int tick=GateTicks;
            // GateTrack.small_x is the rack pinion. The larger wheel on
            // rack[7] sits 684 mm farther in and never touches the rack.
            float side=(tick%2==1?1:-1)*(authored?rack[8]:1.755f);
            float level=authored?rack[3+((tick>>1)%2)]:1.32f;
            float face=authored?rack[feet.z<=sill.z?6:5]:0;
            GateContact=sill+G(side,y+level,face);
            // The same rack crossing excites the face, the foundation and
            // this spatialised pinion. Leave the mechanical event count intact.
            Tooth(GateContact,gain*(.216f+.224f*ratio),.722f+.156f*ratio);
            // The two pinion banks and the two rows carry slightly different
            // material and speed; the actual contact chooses the variant.
            VaultStrike(GateContact,gain*(.400f+.260f*ratio),through*(.164f+.147f*ratio),
                        true,tick,.868f+.18f*ratio+((tick&2)!=0?.034f:-.021f));
        }
        float load=w.GateLoad;
        var force=w.RackForce(0);
        float bite=Abs(force.z);
        Halo("rack",where,gain*load*(.567f+.092f*bite),.552f+.28f*ratio);
        Halo("rake",where,gain*load*(.141f+.097f*(1-ratio))*(.86f+.14f*Cos(y*6.42f)),.691f+.141f*ratio);
        Follow("Foundation","foundation",through*load*(.702f+.135f*bite),.674f+.19f*ratio,Mix.Structure,default,false,13,4.4f);
        // The grinding gear case climbs with the actual leaf. Its slow
        // wind-up follows the drive; the load ripple comes from the shaft.
        // A different, diffuse, near-fixed-pitch plate response travels
        // through the existing building transfer even outside the freezer.
        Follow("VaultIron","Drive_VaultIron",gain*load*(.476f+.185f*ratio+.068f*force.y+.198f*bite),
               .693f+.26f*ratio,Mix.Machine,where,true,24,13);
        Follow("VaultFrame","Drive_VaultFrame",through*load*(.454f+.103f*ratio+.16f*bite),
               .901f+.115f*ratio,Mix.Structure,default,false,16,7.8f);
        oldLeaf=y;
        oldGateTime=w.gateFraction;
    }

    // No roll, pitch or yaw. Listen to the delayed motor and tooth
    // response of the leaf. Vertical loading dominates the cross-axis buzz.
    Vector2 GateWave(WIMachinery w)
    {
        if(!w.RackActive || through<=0)return Vector2.zero;
        float delay=Max(0,Distance(sill,feet)-3f)*.0016f;
        var force=w.RackForce(delay);
        return new Vector2(.0054f*force.x,-.022f*force.y-.046f*force.z)*(through*(fly?.74f:1f));
    }

    // A shaft is not a rail. The two pairs of crankshafts take their phase
    // respectively from the extension above the lower dock and the signed
    // sum of the carriages' horizontal offsets. A stalled request changes
    // neither. Use the original yard reference, including the loaded scale.
    const float lowerDockY=-40.15f,hoistSill=1.68f;
    static float Jack(float height)=>height-(lowerDockY-hoistSill);
    void Cage(WIMachinery w)
    {
        var car=new Vector3(41.512f,w.liftHeight+1.13f,53.36f);
        var call=new Vector3(43.35f,car.y,car.z);
        bool shaft=sector=="Y"&&feet.z>37.07f&&feet.x>37.5f&&feet.x<51.3f;
        bool cab=IslandSpace.InsideLift(feet);
        float close=Range(Distance(feet,car),3.41f,24.7f);
        float gain=shaft?(cab?.77f:close):0;
        if(!shaft&&IslandSpace.InCabin(feet))gain=close*.156f*w.hatch;
        panel=cab?gain:gain*.393f;
        if(w.lastCall!=lastCall)
        {
            int mark=cab?10:feet.y> -12?6:8;
            Vector3 button=w.marks[mark].TransformPoint(w.markPoint[mark]);
            Metal("relay0",button,.421f*Range(Distance(feet,button),2.66f,7),1.117f);
            lastCall=w.lastCall;
        }
        int door=Dir(w.cabDoor-oldDoor,10000);
        if(door!=lastGrille)
        {
            if(door!=0)Metal("shear",call,gain*.384f,door>0?1.156f:.974f);
            else if(w.cabDoor>.997f||w.cabDoor<.003f)Metal("step",call,gain*.296f,w.cabDoor>.5f?1.267f:.935f);
            lastGrille=door;
        }
        int latch=Dir(w.lid-oldLid);
        if(latch!=lastLid)
        {
            if(latch!=0)Metal("relay1",car+Vector3.up,gain*.429f,.715f);
            else if(w.lid>.997f||w.lid<.003f)Metal("shackle",car+Vector3.up,gain*.274f,1.222f);
            lastLid=latch;
        }
        // Use the controller's analytic velocity even when two successive
        // samples round to the same height near a landing.
        bool running=w.liftMode==2;
        float speed=Clamp01(Abs(w.liftSpeed)/WIMachinery.LiftRatedSpeed);
        if(running!=riding)
        {
            Metal(running?"take":"stop",car,gain*.391f,running?1.123f:1.04f);
            hitLift=running?.641f:.912f;
            Foundation(panel*.221f,1.371f);
            if(!running&&w.liftMode==0&&gain*.249f>=.0018f)
            {
                Metal("Chime",call,gain*.249f,.866f);
                ArrivalBells++;
            }
            riding=running;
        }
        float load=running?.22f+.78f*speed:0;
        var roof=car+Vector3.up*1.239f;
        Halo("cable",roof,gain*load*.363f,.751f+.276f*speed);
        Halo("cabinet",car,gain*load*.227f,.885f+.123f*speed);
        Halo("pulley",roof,gain*load*.235f,.732f+.352f*speed);
        Halo("grille",call,door!=0?gain*.313f:0,door>0?1.184f:.979f);
        Halo("lid",roof,latch!=0?gain*.226f:0,1.197f);
        if(running&&FloorToInt(w.liftHeight/2.58f)!=FloorToInt(oldLift/2.58f))
        {
            Tooth(car,gain*.148f,.85f);hitLift=Max(hitLift,.295f);
        }
        Follow("Car frame","steel",.197f*panel*load,.797f+.22f*speed,Mix.Structure,default,false,13,7);
        liftEnergy=Approach(liftEnergy,load,10.3f,dt);
        oldDoor=w.cabDoor;oldLid=w.lid;oldLift=w.liftHeight;
    }
    void RememberMotion(WIMachinery w)
    {
        oldGateTime=w.gateFraction;oldLeaf=w.gate*WIMachinery.GateStroke;oldLift=w.liftHeight;RememberDial(w);oldJack=Jack(w.hoistHeight);oldIris=w.iris;
        oldLid=w.lid;oldDoor=w.cabDoor;lastCall=w.lastCall;driveArmed=true;
    }
    // A camera-deck cut installs a complete mechanism pose instantly.
    // It is not a full-stroke gate movement or an elevator arrival. Keep
    // event counters intact and measure the next accepted motion normally.
    internal void ResetMachineStudy(WIMachinery w)
    {
        if(!ready||!traveller||!traveller.Testing||!w||w!=WIMachinery.Current)return;
        for(int i=playing.Count-1;i>=0;i--)
            if(playing[i].bus==Mix.Machine||playing[i].bus==Mix.Structure||playing[i].bus==Mix.Doors)Park(i);
        foreach(var line in drone.Values)
            if(line.active&&(line.bus==Mix.Machine||line.bus==Mix.Structure))line.Stop();
        lastGate=lastIris=lastLid=lastGrille=0;
        trainEnergy=liftEnergy=hitTrain=hitLift=through=support=panel=0;
        riding=false;command=w.busy;held=w.pinched;lastSegment=command?w.motionIndex:-1;
        exchangeButton=G(41.94f,-20.13f,-15.53f);
        Shake=Vector2.zero;
        RememberMotion(w);
        ResetDoorStudy();
    }
    void Machinery()
    {
        WIMachinery w=WIMachinery.Current;
        if(!w){Shake=Vector2.zero;driveArmed=false;return;}
        if(!driveArmed)RememberMotion(w);
        if(lastGate!=0||w.RackActive||oldGateTime!=w.gateFraction)Portcullis(w);
        if(command||w.busy||trainEnergy>.00001f||lastIris!=0||Abs(w.iris-oldIris)>.000002f)Exchange(w);
        if(w.liftMode!=0||riding||liftEnergy>.00001f||lastLid!=0||lastGrille!=0||w.cabDoor!=oldDoor||
           w.lid!=oldLid||w.liftHeight!=oldLift||lastCall!=w.lastCall)Cage(w);
        hitTrain*=Exp(-dt*6.16f);hitLift*=Exp(-dt*8.175f);
        float drive=(.0047f*trainEnergy+.0081f*hitTrain)*support;
        float lift=(.00196f*liftEnergy+.00592f*hitLift)*panel;
        if(drive+lift<.000001f && !w.RackActive){Shake=Vector2.zero;return;}
        double angle=elapsed*2*Math.PI;
        Vector2 value=Vector2.zero;
        value+=new Vector2((float)(Math.Sin(angle*13.34)*.417),(float)(.618*Math.Cos(angle*11.2)+.382*Math.Sin(angle*15.18)))*drive;
        value+=new Vector2((float)(Math.Sin(angle*7.16)*.332),(float)(.724*Math.Sin(angle*5.34)+.276*Math.Cos(angle*11.07)))*lift;
        Shake=Vector2.ClampMagnitude(fly?value*.28f:value,.0186f)+GateWave(w);
    }
}
