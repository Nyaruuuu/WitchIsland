using System;
using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

/// <summary>
/// Windows-only scene sound. Travel, joints, contacts and acoustic zones are
/// observed after the controller and animation. No player state is modified.
/// </summary>
[DefaultExecutionOrder(850)]
public sealed partial class IslandAudio : MonoBehaviour
{
    public static IslandAudio Current { get; private set; }
    public TextAsset layout,habitat,footing;
    public AudioClip galleryEmbers;
    public AudioClip[] takes;
    public Transform[] hinges;
    public string Room {get;private set;}="open";
    public int Footfalls {get;private set;}
    public int Transfers {get;private set;}
    public int DoorHits {get;private set;}
    public int MachineHits {get;private set;}
    public float ThroughWall {get;private set;}
    public float SurfaceExposure=>opening;
    internal string Sector=>sector;
    public float Immersion {get;private set;}
    public Vector2 Shake {get;private set;}
    public float RoomReturn=>room.w;

    IslandSoundData data;
    IslandJourney traveller;
    AudioReverbZone air;
    AudioListener listener;
    IslandLimiter ceiling;
    bool ownLimiter;
    readonly Dictionary<string,AudioClip> singles=new();
    readonly Dictionary<string,Takes> choices=new();
    readonly Dictionary<string,IslandSoundData.Point> spots=new();
    readonly Dictionary<string,Vector4> profiles=new();
    readonly Dictionary<string,Line> drone=new();
    readonly System.Random random=new(746389);
    readonly List<Line> playing=new();
    readonly List<Line> idle=new();
    readonly List<Line> allocated=new();
    Vector3 feet,head,prior,velocity;
    float darkness,speed;
    float dt,waterHF=17780,outdoorHF=17500;
    // Seconds since session start must retain sub-frame precision for
    // contact guards even at high refresh rates and after extended play.
    double elapsed,previousDsp,dspDelta;
    volatile bool outputChanged;
    float machineSend=1;
    Vector4 room=new(.18f,.82f,5,.015f),machineRoom=new(.85f,.56f,33,.18f);
    bool havePosition,ready,ground,fly,swim,longPass,teleport;
    int serial,stepFrame;

    enum Mix { Local,Outside,Music,Doors,Machine,Structure,Duct,Contact,Dry }

    // Shuffled, without replacement, and with a short history across refills.
    sealed class Takes
    {
        public readonly List<AudioClip> records=new();
        readonly List<int> order=new();
        readonly Queue<int> recent=new();
        public AudioClip Next(System.Random r)
        {
            if(order.Count==0)
                for(int k=0;k<records.Count;k++)order.Insert(r.Next(k+1),k);
            int i=order.Count-1;
            while(i>0 && recent.Contains(order[i]))i--;
            int choice=order[i];order.RemoveAt(i);
            recent.Enqueue(choice);
            if(recent.Count>Min(5,records.Count/2))recent.Dequeue();
            return records[choice];
        }
    }

    // Each mono location retains its own short envelope and occlusion. Filters
    // are attached only when a bus is muffled. Once quiet a line parks.
    sealed class Line
    {
        public string label;
        public AudioSource sound;
        public AudioLowPassFilter low;
        public AudioHighPassFilter high;
        IslandAirLoss shelf;
        public Mix bus;
        public float level,limit=18000,damping,obstruction,speed=1;
        public float near,reach,ceiling,release=7,projection=-1,width=1;
        public double stopAt,playhead,scan;
        public float playbackRate=1,checkpoint;
        public Fitting fitting;
        public Transform owner;
        public Vector3 local;
        public int frame;
        public bool active,gated;
        float amplitude,send=1,cutoff=18000,spatial;
        bool band;
        bool stereo=AudioSettings.speakerMode==AudioSpeakerMode.Stereo;
        public Vector3 position;
        public void Configure(int rate,bool twoChannels)
        {
            if(shelf)shelf.Configure(rate);
            stereo=twoChannels;
            if(!sound)return;
            bool directional=spatial>0;
            spatial=-1;
            Set(position,directional);
            sound.volume=amplitude;
            sound.reverbZoneMix=send;
            if(low)
            {
                low.enabled=cutoff<17000;
                if(low.enabled)low.cutoffFrequency=Max(110,cutoff);
            }
            if(high)high.enabled=band;
        }
        public void Place(Vector3 p)
        {
            if(p==position)return;
            sound.transform.position=p;position=p;
        }
        public void Set(Vector3 p,bool directional)
        {
            if(directional)Place(p);
            // Spread applies to multichannel recordings. The positioned
            // recordings here are mono. Keep Unity's native panner.
            float blend=directional?(stereo?StereoBlend(width):.5f*width):0;
            if(spatial==blend)return;
            sound.spatialBlend=spatial=blend;
        }
        public void AirLoss(float gain,bool onset)
        {
            if(!shelf)shelf=sound.gameObject.AddComponent<IslandAirLoss>();
            shelf.Set(gain,bus==Mix.Doors,onset);
            if(onset)shelf.enabled=true;
        }
        public void Stop()
        {
            if(sound)sound.Stop();
            if(shelf)shelf.enabled=false;
            active=false;level=0;
        }
        public void Pin(Transform pivot,Vector3 offset)
        {
            owner=pivot;local=offset;
            if(owner)Place(owner.TransformPoint(local));
        }
        public void MixTo(float volume,float reverb)
        {
            if(Abs(send-reverb)>.00001f){send=reverb;sound.reverbZoneMix=reverb;}
            if(Abs(amplitude-volume)>.000001f){amplitude=volume;sound.volume=volume;}
        }
        public void Filter(float cut)
        {
            // A pooled transient can follow a filtered duct return.
            bool duct=bus==Mix.Duct;
            if(duct!=band)
            {
                if(!high)
                {
                    high=sound.gameObject.AddComponent<AudioHighPassFilter>();
                    high.cutoffFrequency=133;high.highpassResonanceQ=1;
                }
                high.enabled=band=duct;
            }
            bool activeFilter=cut<17000;
            if(activeFilter==(cutoff<17000) && (!activeFilter || Abs(cutoff-cut)<=4f))return;
            cutoff=cut;
            if(activeFilter)
            {
                if(!low)
                {
                    low=sound.gameObject.AddComponent<AudioLowPassFilter>();
                    low.lowpassResonanceQ=1f;
                }
                if(!low.enabled)low.enabled=true;
                low.cutoffFrequency=Max(110,cut);
            }
            else if(low && low.enabled)low.enabled=false;
        }
    }

    // Godot's stereo panner defines an opposite/near amplitude ratio r
    // at ±90 degrees. Unity blends (sqrt(.5),sqrt(.5)) towards (0,1)
    // in amplitude, so the control is not the panning strength itself.
    internal static float StereoBlend(float width)
    {
        float strength=.5f*width;
        return strength/(1+.41421356237f*(1-strength));
    }
    static float DB(float db)=>Pow(10f,db*.05f);
    static float Decibel(float amplitude)=>20*Log10(Max(.00001f,amplitude));
    static float Soft(float a,float b,float x)
    {
        float t=Clamp01((x-a)/(b-a));return t*t*(3-2*t);
    }
    static float Approach(float from,float to,float speed,float delta)=>Lerp(from,to,1-Exp(-speed*delta));
    static float Distance(Vector3 a,Vector3 b)=>(a-b).magnitude;
    // Inverse distance multiplies the source before the maximum is
    // applied. The finite reach then fades linearly all the way to zero.
    static float Projected(float gain,float range,float near,float far,float maximum)
    {
        float volume=Min(maximum,gain/(range/near+.00001f));
        return far>0?volume*Max(0,1-range/far):volume;
    }
    float R(float a,float b)=>Lerp(a,b,(float)random.NextDouble());
    int Rand(int count)=>random.Next(count);
    static Vector3 G(float x,float y,float z)=>new(x,y,-z);
    AudioClip Next(string id)
    {
        if(choices.TryGetValue(id,out var bag))return bag.Next(random);
        if(singles.TryGetValue(id,out var clip))return clip;
        return null;
    }

    void Awake()
    {
        Current=this;
        if(!layout || !habitat || takes==null){enabled=false;return;}
        data=JsonUtility.FromJson<IslandSoundData>(layout.text);
        if(data==null || data.entries.Length!=takes.Length || data.format!=5)
            throw new InvalidOperationException("Stale sound manifest");
        for(int i=0;i<takes.Length;i++)
        {
            var e=data.entries[i];
            if(!takes[i])throw new InvalidOperationException("No recording "+e.id);
            if(e.index>=0)
            {
                string key=e.group=="Door"?"door_"+e.key:"step_"+e.key;
                if(!choices.TryGetValue(key,out var bag)){bag=new Takes();choices.Add(key,bag);}
                bag.records.Add(takes[i]);
            }
            else singles.Add(e.key,takes[i]);
        }
        if(galleryEmbers)singles.Add("galleryEmbers",galleryEmbers);
        BindVaultRecordings();
        foreach(var item in data.rooms)profiles.Add(item.key,item.response);
        foreach(var item in data.@fixed)spots.Add(item.key,item);
        foreach(var entry in data.entries)
            if(entry.group=="Step" && entry.index==0 && entry.key.EndsWith("_run",StringComparison.Ordinal))
            {
                string kind=entry.key.Substring(0,entry.key.Length-4);
                var s=new Surface(kind);
                if(!choices.ContainsKey(s.walk)||!choices.ContainsKey(s.land)||!choices.ContainsKey(s.pivot)||
                   !choices.ContainsKey(s.roll)||!choices.ContainsKey(s.lift))
                    throw new InvalidOperationException("Incomplete shoe bank "+kind);
                surfaces.Add(kind,s);
            }
        if(surfaces.Count!=12)throw new InvalidOperationException("Stale shoe surface set");
        PrepareGround();
        PrepareField();
        PrepareDoors();
        var acoustics=new GameObject("Listener space");
        acoustics.transform.SetParent(transform,false);
        air=acoustics.AddComponent<AudioReverbZone>();
        air.reverbPreset=AudioReverbPreset.User;
        air.maxDistance=9;air.minDistance=7;
        air.HFReference=5200;air.LFReference=240;
        ApplyRoom();
        ready=true;
    }

    void Start()
    {
        if(!ready)return;
        // The editor fits the travelling rig between scene Awake and Start.
        BindDial();
        BindWays();
        fixtures=FindFirstObjectByType<IslandFixtures>(FindObjectsInactive.Include);
        listener=FindFirstObjectByType<AudioListener>();
        if(listener)
        {
            ceiling=listener.GetComponent<IslandLimiter>();
            if(!ceiling){ceiling=listener.gameObject.AddComponent<IslandLimiter>();ownLimiter=true;}
        }
    }

    void OnDestroy()
    {
        if(ownLimiter && ceiling)Destroy(ceiling);
        if(Current==this)Current=null;
    }

    void OnEnable()=>AudioSettings.OnAudioConfigurationChanged+=OutputChanged;
    void OutputChanged(bool deviceWasChanged)=>outputChanged=true;

    internal static void Rebase(double before,double after,ref double lamps,ref double record)
    {
        lamps+=after-before;
        record+=after-before;
    }

    // Windows follows the current system device. Unity reloads imported
    // clips on an output reset but does not guarantee their play state or
    // the previous clock origin. Reconcile that on the main thread, even
    // if a dispatch or focus-loss menu has paused the rest of the island.
    void ObserveOutput()
    {
        double now=AudioSettings.dspTime;
        dspDelta=now-previousDsp;
        if(outputChanged||dspDelta<0)
        {
            outputChanged=false;
            Rebase(previousDsp,now,ref galleryOrigin,ref discOrigin);
            int rate=AudioSettings.outputSampleRate;
            bool stereo=AudioSettings.speakerMode==AudioSpeakerMode.Stereo;
            foreach(var line in allocated)line.Configure(rate,stereo);
            foreach(var line in playing)
                if(line.frame!=Time.frameCount)line.stopAt+=dspDelta;
            if(ceiling)ceiling.Configure(rate);
            if(traveller&&traveller.Menu!=null&&traveller.Menu.Open&&!AudioListener.pause)
                AudioListener.pause=true;
            ApplyRoom();
            dspDelta=0;
        }
        previousDsp=now;
    }

    void OnDisable()
    {
        AudioSettings.OnAudioConfigurationChanged-=OutputChanged;
        foreach(var line in allocated)line.Stop();
        foreach(var line in playing)idle.Add(line);
        playing.Clear();
        if(fittings!=null)
            foreach(var d in fittings)
            {
                if(d==null)continue;
                if(d.motion!=null){bearings.Push(d.motion);d.motion=null;}
                d.initialized=d.primed=false;d.energy=d.pressure=d.travel=0;d.direction=0;
            }
        havePosition=priorTube=driveArmed=false;
        switchesArmed=swimArmed=false;
        Shake=Vector2.zero;
    }

    void Park(int i)
    {
        Line v=playing[i];
        playing.RemoveAt(i);v.Stop();idle.Add(v);
    }

    Line NewLine(string name,bool loop)
    {
        var node=new GameObject(name);
        node.transform.SetParent(transform,false);
        var source=node.AddComponent<AudioSource>();
        source.playOnAwake=false;
        source.loop=loop;
        source.volume=0;
        source.dopplerLevel=0;
        source.rolloffMode=AudioRolloffMode.Linear;
        source.maxDistance=5200;source.minDistance=4800;
        source.priority=loop?155:100;
        var line=new Line{label=name,sound=source};
        allocated.Add(line);
        return line;
    }

    // Pool short takes across buses. Prevent an ambient onset from stealing
    // the player's most recent contact or a nearby unlocked catch.
    Line Borrow(Mix bus,Vector3 p,bool directional,float width)
    {
        Line voice;
        if(idle.Count>0)
        {
            int last=idle.Count-1;voice=idle[last];idle.RemoveAt(last);
        }
        else if(playing.Count<60)voice=NewLine("Contact "+serial++,false);
        else
        {
            int j=0;float best=float.MaxValue;
            for(int i=0;i<playing.Count;i++)
            {
                var old=playing[i];
                float score=old.sound.volume*(old.bus==Mix.Doors||old.bus==Mix.Contact?2:1);
                if(score<best){j=i;best=score;}
            }
            voice=playing[j];playing.RemoveAt(j);
        }
        if(voice.active)voice.Stop();
        voice.owner=null;voice.fitting=null;voice.damping=0;voice.obstruction=0;voice.scan=-1;
        voice.width=width;
        voice.bus=bus;voice.limit=18000;voice.Set(p,directional);
        playing.Add(voice);
        return voice;
    }

    Line Hit(string id,Vector3 point,float linear,float pitch=1,Mix bus=Mix.Local,
             bool directional=true,Transform owner=null,Vector3 local=default,
             float unit=0,float reach=0,float cap=1,Fitting fitting=null,float width=1)
    {
        if(!ready || !isActiveAndEnabled || linear<.00065f)return null;
        if(reach>0&&Distance(head,point)>reach+.8f)return null;
        var clip=Next(id);
        if(!clip)return null;
        width=bus switch {
            Mix.Contact=>1.01f,Mix.Machine=>.654f,Mix.Doors=>.73f,
            Mix.Outside=>.78f,_=>width
        };
        var line=Borrow(bus,point,directional,width);
        var a=line.sound;
        line.level=linear;line.active=true;line.frame=Time.frameCount;
        line.near=unit;line.reach=reach;line.ceiling=cap;line.fitting=fitting;
        if(owner)line.Pin(owner,local);
        a.clip=clip;
        a.pitch=Clamp(pitch,.25f,2.5f);
        a.priority=bus==Mix.Contact?35:bus==Mix.Doors?49:bus==Mix.Machine?88:112;
        line.stopAt=AudioSettings.dspTime+clip.length/a.pitch+.13;
        UpdateVoice(line,true);a.Play();
        return line;
    }

    Line Follow(string label,string id,float gain,float pitch,Mix bus,Vector3 at=default,
                 bool direction=false,float attack=10,float release=5,float cutoff=18000,float projection=-1,bool gated=false)
    {
        float threshold=gated?0:.00037f;
        if(!drone.TryGetValue(label,out Line line))
        {
            if(gain<=threshold)return null;
            var clip=Next(id);
            if(!clip)return null;
            line=NewLine(label,true);drone.Add(label,line);
            line.sound.clip=clip;
            line.width=projection>=0?1:bus switch {
                Mix.Outside=>label=="Brook"?.65f:.48f,
                Mix.Machine when label!="grille"&&label!="lid"=>.58f,
                _=>.72f
            };
            line.sound.priority=bus==Mix.Music?78:bus==Mix.Machine?109:146;
            line.bus=bus;

        }
        line.frame=Time.frameCount;
        if(gain<=threshold && !line.active)return line;
        line.gated=gated;
        line.speed=pitch;line.release=release;
        line.limit=cutoff;line.projection=projection;
        line.Set(at,direction);
        Envelope(line,gain,attack,release);
        return line;
    }

    void Envelope(Line line,float gain,float attack,float release)
    {
        if(line.gated)
        {
            // inspection.gd drives these two sources directly from the
            // inspection glow and hatch. Mute on the transition itself.
            // Let the native mixer process the zero gain before stopping
            // the decoder, even when several frames share one DSP clock.
            if(gain<=0)
            {
                if(line.level>0)
                {
                    line.MixTo(0,1);line.level=0;
                    line.stopAt=AudioSettings.dspTime;
                }
                else if(previousDsp!=line.stopAt)line.Stop();
                return;
            }
            if(line.active&&line.level<=0)line.Stop();
            line.level=gain;
        }
        else
        {
            line.level=Approach(line.level,gain,gain>line.level?attack:release,dt);
            if(gain<=.00037f&&line.level<.00048f)
            {
                line.Stop();return;
            }
        }
        // Keep a per-loop cursor independent of the output device's epoch.
        // Poll the native position infrequently to bound long-run drift
        // under changing pitch without a seek or a per-frame sample read.
        if(line.active)
        {
            line.playhead+=dspDelta*line.playbackRate;
            line.checkpoint+=(float)dspDelta;
        }
        float pitch=line.sound.pitch;
        if(Abs(pitch-line.speed)>.0008f)line.sound.pitch=pitch=Clamp(line.speed,.25f,2.5f);
        line.playbackRate=pitch;
        UpdateVoice(line,false);
        if(!line.sound.isPlaying)
        {
            var clip=line.sound.clip;
            if(!clip||clip.loadState==AudioDataLoadState.Loading||clip.samples<=0)return;
            double seconds=(double)clip.samples/clip.frequency;
            // A deliberate restart uses the authored attack or room
            // offset. Only an interrupted live loop retains its cursor.
            line.playhead=line.active?line.playhead%seconds:InitialOffset(line.label)*seconds;
            if(line.playhead>0)line.sound.timeSamples=Min(clip.samples-1,(int)(line.playhead*clip.frequency));
            line.checkpoint=0;
            line.sound.Play();
        }
        else if(line.checkpoint>=2)
        {
            line.playhead=(double)line.sound.timeSamples/line.sound.clip.frequency;
            line.checkpoint=0;
        }
        line.active=true;
    }

    void UpdateVoice(Line v,bool onset)
    {
        if(v.fitting!=null)v.Place(v.fitting.motion==v?v.fitting.Pin:v.fitting.Handle);
        else if(v.owner)v.Place(v.owner.TransformPoint(v.local));
        float cutoff=Min(waterHF,v.limit);
        float gain=v.level;
        if(v.near>0)gain=Projected(gain,Distance(head,v.position),v.near,v.reach,v.ceiling);
        // Room and door transmission modify the post-projection signal.
        // Body voices and Bank.located loops have no air shelf.
        if(v.projection>=0)v.AirLoss(v.projection,!v.active);
        else if(v.near>0&&v.bus!=Mix.Contact)v.AirLoss(gain,onset);
        float send=1;
        switch(v.bus)
        {
            case Mix.Dry:send=0;break;
            case Mix.Outside:cutoff=Min(cutoff,outdoorHF);send=0;break;
            case Mix.Structure:cutoff=Min(cutoff,243);send=0;break;
            case Mix.Duct:cutoff=Min(cutoff,1650);break;
            case Mix.Machine:send=machineSend;break;
            case Mix.Doors:
                if(onset||v.scan<=elapsed)
                {
                    v.scan=elapsed+.052f;
                    v.obstruction=Blocking(v.position,v.owner);
                    if(onset)v.damping=v.obstruction;
                }
                v.damping=Approach(v.damping,v.obstruction,15,dt);
                cutoff=Min(cutoff,17800*Exp(-2.86f*v.damping));
                gain*=DB(-17.3f*v.damping);
                ThroughWall=Max(ThroughWall,v.damping);
                break;
        }
        v.Filter(cutoff);
        v.MixTo(Clamp01(send>0?gain*.976f:gain),send);
    }

    // Unity's 0..1 region is linear, but 1..1.1 is a +10 dB boost.
    // The source's 1.057 factor is an amplitude ratio (about +0.48 dB).
    internal static float ReverbSend(float ratio)
        =>ratio<=1?Max(0,ratio):1+Min(.1f,.01f*Decibel(ratio));

    void ApplyRoom()
    {
        // Unity uses millibels plus seconds, the source uses linear return,
        // normalized room size, HF loss and milliseconds of predelay.
        air.room=Clamp(RoundToInt(100*Decibel(room.w)),-10000,0);
        air.roomHF=RoundToInt(-2750*room.y);
        air.roomLF=-140;
        air.decayTime=Clamp(.126f+3.44f*room.x*room.x,.1f,12f);
        air.decayHFRatio=Clamp(1.21f-room.y,.12f,1.6f);
        air.reflections=-184;
        air.reflectionsDelay=room.z*.001f;
        air.reverb=-88;
        air.reverbDelay=Min(.094f,.003f+room.z*.00121f);
        air.density=61+39*room.x;
        air.diffusion=94;
    }

    /// <summary>The listener follows the traveller, independent of camera framing.</summary>
    internal void Listen(IslandJourney player)
    {
        traveller=player;
        feet=player.Feet;head=player.Head;
        darkness=Clamp01(player.Night);ground=player.Grounded;fly=player.Flight;swim=player.Swimming;
        stepFrame=Time.frameCount;
        if(!havePosition){prior=feet;havePosition=true;}
    }

    void LateUpdate()
    {
        if(!ready)return;
        ObserveOutput();
        if(!havePosition || Time.frameCount-stepFrame>4 || AudioListener.pause)return;
        dt=Min(.15f,Time.deltaTime);
        if(dt<.000001f)return;
        elapsed+=dt;
        Vector3 move=feet-prior;prior=feet;
        teleport=move.sqrMagnitude>6.25f;
        velocity=teleport?Vector3.zero:move/dt;speed=new Vector2(velocity.x,velocity.z).magnitude;
        longPass=traveller.LongPipe;
        // In a chute the guide crosses empty space outside the floor plan.
        // Keep the inlet bed until the listener descends into the cellar.
        // The narrow pipe reverb is independent of that background mix.
        sector=IslandSpace.InPipe ? (head.y< -1.6f?"B":longPass?"U":"W") : IslandSpace.Region(feet);
        Room=IslandSpace.Place(feet);
        if(!profiles.TryGetValue(Room,out Vector4 profile))profile=profiles["H"];
        float k=1-Exp(-5.76f*dt);
        bool closeMachinery=IslandSpace.Underground(feet)||Room=="A";
        var other=closeMachinery?profile:new Vector4(.734f,.723f,25,.096f);
        other.w=Max(.072f,other.w*1.057f);
        machineRoom=Vector4.Lerp(machineRoom,other,k);
        if((room-profile).sqrMagnitude>.000001f){room=Vector4.Lerp(room,profile,k);ApplyRoom();}
        machineSend=ReverbSend(machineRoom.w/Max(.001f,room.w));
        air.transform.position=head;
        Immersion=sector=="X"?Soft(-.075f,.174f,IslandSpace.Water(feet)-head.y):0;
        waterHF=Approach(waterHF,17780*Exp(-3.21f*Immersion),14,dt);
        ThroughWall=0;
        ContactSound();Outdoors();LocalAudio();Devices();Places();Doors();Machinery();
        if(Time.frameCount==stepFrame)traveller.ApplyTremor(Shake,WIMachinery.Current && WIMachinery.Current.RackActive);
        foreach(var pair in drone)
        {
            var line=pair.Value;
            if(line.active && line.frame!=Time.frameCount)Envelope(line,0,10,line.release);
        }
        double now=previousDsp;
        for(int i=playing.Count-1;i>=0;i--)
        {
            Line v=playing[i];
            if((!v.sound.isPlaying && v.frame!=Time.frameCount) || v.stopAt<now)
            {
                Park(i);
            }
            else UpdateVoice(v,false);
        }
    }
}
