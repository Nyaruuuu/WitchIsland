using System;
using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class IslandAudio
{
    float[] habitatMap;
    readonly float[] regionData=new float[9];
    Vector3 sampleAt=new(9999,9999,9999),springAt,coastAt,lakeAt,brookSound;
    float opening,breeze,birdClock=3.4f,dripClock=2.71f,regular=.821f,stroke,arm=1;
    int bird,drip;
    bool oldSwim,swimArmed,switchesArmed,alignHatches;
    float priorPipe,jointWait,oldFlue,ventGlow;
    bool priorTube,priorLong;
    internal int PipeJoints {get;private set;}
    internal float JointError {get;private set;}
    // Work in metres from the lip, always in the order of travel. The
    // original 96 ms guard applies at each crossing, not at frame start.
    // Two joints 136 ms apart can fall on consecutive hitch frames.
    internal struct PipeCrossings
    {
        readonly bool atelier;
        readonly int last;
        readonly float from,to,duration;
        int cursor;
        float wait;
        internal float Remaining=>Max(0,wait-duration);
        internal PipeCrossings(bool atelier,float from,float to,float duration,float wait)
        {
            this.atelier=atelier;this.from=from;this.to=to;
            this.duration=duration;this.wait=wait;
            last=atelier?25:4;
            cursor=Abs(to-from)>.0001f?0:last+1;
        }
        internal bool Next(out int section,out float at)
        {
            while(cursor<=last&&wait<=duration)
            {
                section=to>from?cursor:last-cursor;
                cursor++;
                if(atelier?section==7||section==8:section==1)continue;
                at=.186f+section*(atelier?1.141f:.86f);
                if(!(from<at&&to>=at || from>at&&to<=at))continue;
                float crossing=duration*(at-from)/(to-from);
                if(crossing<wait)continue;
                wait=crossing+.096f;
                return true;
            }
            section=-1;at=0;
            return false;
        }
    }
    readonly float[] beforeDevice=new float[12],deviceState=new float[12],previousHatch=new float[2];
    readonly string[] deviceKey=new string[12];
    readonly string[] sluices={"Bath","Atelier"};
    readonly Vector3[] mouths={new(-41.21f,1.489f,-.247f),new(-28.956f,8.098f,-21.548f)};
    static readonly Vector3 kilnExit=new(-41.311f,-4.263f,.235f);

    static readonly string[] interior={"H","D","M","W","G","A"};
    static readonly float[] tone={1,1.04f,.89f,1.14f,1.13f,.913f};
    static readonly float[] bedLevel={-25.2f,-25.7f,-28.4f,-24.5f,-21.6f,-23.65f};
    static readonly string[] valveLabels={"D0","W0","W1","W2","W3","W4","W5"};
    static readonly string[] torches={"Torch0","Torch1","Torch2","Torch3","Torch4","Torch5","Torch6","Torch7","Torch8","Torch9","Torch10"};
    // B/Gallery/room.json lamp phi, in order. The original lights start
    // at fmod(phi,5) seconds and keep their phase outside audible range.
    static readonly float[] galleryStart={1.7905707f,2.8683694f,3.900415f,3.1391004f,3.9249985f};
    double galleryOrigin;
    static readonly float[] cellAxes={-7.36f,-2.37f,2.62f,7.61f};
    static readonly string[] approaches={"MainDoor","SouthGrounds","WestGrounds","Warehouse","Palmhouse"};
    string sector;

    void PrepareField()
    {
        previousDsp=galleryOrigin=AudioSettings.dspTime;
        byte[] bytes=habitat.bytes;
        if(bytes.Length!=257*257*9*4)throw new InvalidOperationException("Habitat grid size");
        habitatMap=new float[bytes.Length/4];
        Buffer.BlockCopy(bytes,0,habitatMap,0,bytes.Length);
        for(int k=0;k<12;k++)deviceKey[k]="device"+k;
    }
    void SampleField()
    {
        float x=Clamp(feet.x*.25f+128,0,255.999f),z=Clamp(-feet.z*.25f+128,0,255.999f);
        int at=((int)z*257+(int)x)*9;
        float dx=x-(int)x,dz=z-(int)z;
        for(int k=0;k<9;k++)
        {
            int i=at+k;
            float a=Lerp(habitatMap[i],habitatMap[i+9],dx);
            float b=Lerp(habitatMap[i+2313],habitatMap[i+2322],dx);
            regionData[k]=Lerp(a,b,dz);
        }
        float nearest=float.MaxValue;
        for(int i=1;i<data.brook.Length;i++)
        {
            Vector3 start=data.brook[i-1],edge=data.brook[i]-start;
            Vector3 here=start+edge*Clamp01(Vector3.Dot(feet-start,edge)/Max(.0001f,edge.sqrMagnitude));
            float range=(here-feet).sqrMagnitude;
            if(range<nearest){nearest=range;springAt=here;}
        }
        sampleAt=feet;
    }
    float Exposure()
    {
        if(sector=="X")
        {
            if(!IslandSpace.InCabin(feet))return 1;
            int cabin=IslandSpace.CabinIndex(feet);
            return .115f+.413f*Hardware(cabin==0?"FireLeaf":cabin==1?"WaterLeaf":"EarthLeaf");
        }
        if(sector=="H"||sector=="P"||sector=="K"||sector=="S")
        {
            float gain=0;
            foreach(var id in approaches)
            {
                float fraction=Phase(id);
                if(fraction>.005f)gain=Max(gain,.65f*fraction*(1-Soft(1,10,PortalDistance(id))));
            }
            return gain;
        }
        if(sector=="G")return .255f;
        if(sector=="M")
            return (.06f+.622f*IslandSpace.State("M/Balcony"))*(1-Soft(.94f,8.44f,PortalDistance("M/Balcony")));
        if(sector=="U")
        {
            float near=new Vector2(Max(0,Abs(feet.x+28.22f)-10.36f),Max(0,Abs(feet.z+4.86f)-10.08f)).magnitude;
            return .134f*(1-Soft(0,4,near));
        }
        if(sector=="Y"&&feet.y>-4&&feet.z>51.27f&&feet.x>38.6f&&feet.x<50.705f)
            return .154f*(WIMachinery.Current?WIMachinery.Current.hatch:0)*Soft(-4,-.75f,feet.y);
        return 0;
    }
    void Outdoors()
    {
        float target=Exposure();
        opening=Approach(opening,target,4.32f,dt);
        float fc=Room=="cabin"?1110+7530*Clamp01((target-.115f)/.413f):sector!="X"&&sector!="G"?1680+8140*opening:17500;
        outdoorHF=Approach(outdoorHF,fc,5.76f,dt);
        if(opening<.0001f&&target<.001f)return;
        float direct=Lerp(opening,Soft(0,1,opening),.18f);
        bool outside=sector=="X"&&!IslandSpace.InCabin(feet);
        if((sampleAt-feet).sqrMagnitude>.057f)SampleField();
        float high=Soft(18,69,feet.y),above=Soft(3.3f,20,feet.y);
        float cold=IslandSpace.Frozen?1-Soft(62,101,new Vector2(feet.x+220,feet.z-10).magnitude):0;
        float calm=(1-high)*(1-cold);
        var r=regionData;
        float flood=(1-Soft(7,93,r[3]))*(1-.86f*Soft(7,117,Abs(feet.y+56)));
        if(IslandSpace.Water(feet)==-56&&feet.y< -51)flood=Max(flood,.41f);
        float lapping=(1-Soft(3,38,r[6]))*(1-Soft(2,29,Abs(feet.y+18.6f)))*(1-cold);
        float d=Distance(feet,springAt);
        float creek=(1-Soft(2.9f,24,d))+.32f*(1-Soft(15,91,d));
        float forest=r[0]*.83f+r[1]*.28f,meadow=r[2],inland=(1-flood*.79f)*(1-above*.7f);
        float move=teleport||lakeAt==Vector3.zero?1:1-Exp(-5.4f*dt);
        lakeAt=Vector3.Lerp(lakeAt,new Vector3(feet.x+r[7],-18.6f,feet.z-r[8]),move);
        coastAt=Vector3.Lerp(coastAt,new Vector3(feet.x+r[4],-56,feet.z-r[5]),move);
        Follow("Sea","sea",.134f*flood*direct,.996f,Mix.Outside);
        Follow("Breakers","breaker",.079f*flood*direct*(1-Soft(3,38,r[3])),.89f,Mix.Outside,coastAt,true);
        brookSound=Vector3.Lerp(brookSound,springAt,move);
        Follow("Brook","stream",.124f*creek*direct*(1-cold),.987f,Mix.Outside,brookSound,true);
        Follow("Lake","lake",.115f*lapping*direct,.99f,Mix.Outside,lakeAt,true);
        breeze=Repeat(breeze+dt*.117f,16*PI);
        float gust=.862f+.126f*Sin(breeze*3.25f+.042f*feet.x)+.098f*Cos(breeze*5.875f-.038f*feet.z);
        Follow("Canopy","oak",(.019f+.098f*forest+.013f*meadow)*inland*direct*calm*(1-darkness*.39f)*gust,.922f+gust*.031f,Mix.Outside);
        Follow("Flowers","meadow",(.023f+.038f*meadow)*inland*direct*calm*(1-darkness),.986f,Mix.Outside);
        Follow("Night","night",(.033f+.021f*meadow+.019f*forest)*inland*darkness*direct*(1-cold*.95f),.98f,Mix.Outside);
        Follow("Air","air",(.030f+.041f*high+.036f*cold+.009f*(1-r[0]))*direct,1+.122f*high,Mix.Outside);
        birdClock-=dt*(1-darkness)*calm*inland*opening;
        if(birdClock<=0&&outside&&darkness<.47f&&inland>.1f)
        {
            bird=(bird+1+Rand(3))%4;
            float angle=R(-PI,PI),radius=R(9.5f,20);
            var perch=feet+new Vector3(radius*Cos(angle),R(3,8),radius*Sin(angle));
            Hit("bird"+bird,perch,DB(R(-22,-17.5f))*Max(.004f,calm),R(.916f,1.137f),Mix.Outside,unit:6.7f,reach:48,cap:.1f);
            birdClock=R(7.81f,21.3f)/(1+.47f*forest);
        }
    }

    void Splash()
    {
        bool water=swim&&sector=="X";
        if(oldSwim!=water)
        {
            if(swimArmed&&!teleport)Spot(water?"pool4":"pool5",feet+Vector3.up*.71f,DB(Abs(velocity.y)>2.84f?-11.6f:-16.3f),R(.897f,1.013f));
            stroke=0;oldSwim=water;
        }
        swimArmed=true;
        if(water&&speed>.18f&&!teleport)
        {
            stroke+=speed*dt;
            if(stroke>1.22f)
            {
                stroke=Repeat(stroke,1.22f);arm=-arm;
                Vector3 point=feet+(Quaternion.Euler(0,traveller.Facing,0)*Vector3.right)*(.293f*arm);
                point.y=IslandSpace.Water(feet)+.051f;
                Spot("pool"+Rand(4),point,DB(-23.32f+Min(3,speed)),R(.91f,1.077f));
            }
        }
        float strength=water?Soft(.085f,2.56f,speed):0;
        Follow("Swim","swim",.115f*strength,.832f+.352f*strength,Mix.Local,default,false,9,5.7f);
        float flow=0,flight=0,pipeSpeed=0;
        if(IslandSpace.InPipe)
        {
            float metre=traveller.PipeMetres;
            float jump=priorTube && priorLong==longPass && !teleport?Abs(metre-priorPipe):0;
            pipeSpeed=jump/dt;flow=Soft(.006f,2.42f,pipeSpeed);
            var seams=new PipeCrossings(longPass,jump>0?priorPipe:metre,metre,dt,jointWait);
            while(seams.Next(out int j,out float at))
            {
                Vector3 joint=traveller.PipeJoint(at);
                Spot("joint"+(j%4),joint,DB(-28.6f+5.3f*flow),R(.84f,1.034f));
                PipeJoints++;
                JointError=Max(JointError,Distance(head,joint));
            }
            priorTube=true;priorLong=longPass;priorPipe=metre;jointWait=seams.Remaining;
        }
        else
        {
            priorTube=false;jointWait=0;
            if(fly&&!teleport)flight=Soft(.8f,8.76f,velocity.magnitude);
        }
        ventGlow=MoveTowards(ventGlow,IslandSpace.InPipe?1:0,dt*3.21f);
        if(IslandSpace.InPipe)
        {
            float glow=Max(.001f,ventGlow);
            float guided=traveller.GuidedSpeed;
            Follow("Inspection","pit",DB(-32)*glow,.77f+guided*.037f,Mix.Local,attack:96,gated:true);
        }
        Follow("Tube slide","slide",.136f*flow,.664f+.457f*flow,Mix.Local,default,false,11,8.2f);
        Follow("Flight","flight",flight*(sector=="X"?.126f:.078f),.711f+.45f*flight,Mix.Dry,default,false,5.4f,8.2f);
    }

    // Air from the kiln and return water share the actual two ends and three
    // movable hatches. The studio branch is the longer, more attenuated one.
    void Ducts()
    {
        float fire=LidPhase(2);
        float near=1-Soft(.33f,6.14f,Distance(feet,kilnExit));
        bool active=IslandSpace.InPipe,kilnSide=Room=="kiln"||active;
        float flow=0;
        for(int i=1;i<=6;i++)flow=Max(flow,deviceState[i]);
        float level=kilnSide?near*flow*(.096f+.904f*fire)*(.11f+.89f*LidPhase(0)):0;
        Follow("Duct water","sprinkler",level*.076f,.786f,Mix.Duct,kilnExit,true);
        for(int i=0;i<2;i++)
        {
            float open=LidPhase(i),reach=i==0?1:.46f;
            bool hear=Room==(i==0?"W":"studio")||active&&longPass==(i==1);
            float gain=hear?.107f*(1-Soft(.61f,6.63f,Distance(feet,mouths[i])))*(.114f+.886f*open)*(.138f+.862f*fire)*reach:0;
            Follow(sluices[i],"kiln",gain,i==0?.857f:.769f,Mix.Duct,mouths[i],true);
            if(hear&&(fire<=0||fire>=1)&&oldFlue!=fire&&!alignHatches)
                Spot("joint0",mouths[i],DB(-26)*(.23f+.77f*open)*reach,.729f,Mix.Duct);
            if(kilnSide&&(open<=0||open>=1)&&previousHatch[i]!=open&&!alignHatches)
                Spot("joint3",kilnExit,DB(-28)*(.23f+.77f*fire)*reach,.851f,Mix.Duct);
            previousHatch[i]=open;
        }
        oldFlue=fire;alignHatches=false;
    }

    // Original local_audio and room_sound use different interpolation
    // domains. The beds crossfade in amplitude, the five room returns in dB.
    static readonly string[] passageNames={"H","D","G","W","M"};
    readonly float[] passageDb={0,-58,-58,-58,-58};
    readonly float[] returnGain=new float[5],returnCut=new float[5];
    float cryptDb=-70;
    IslandFixtures fixtures;
    double discOrigin;
    public float PassageDb(string key)
    {
        int i=Array.IndexOf(passageNames,key);
        return i<0?0:passageDb[i];
    }
    float InitialOffset(string id)
    {
        switch(id)
        {
            case "H":return .227f;
            case "D":return .410f;
            case "A":return .593f;
            case "G":return .776f;
            case "M":return .959f;
            case "W":return .142f;
            case "Upper rooms":return .873f;
            case "Crypt":return .533f;
            case "Cellar air":return .386f;
            case "G0":return .222f;
            case "H0":case "M0":case "D1":case "D2":return R(.1f,.94f);
            case "H1":
                if(singles.TryGetValue("nocturne",out var music)&&music.length>0)
                    return (float)(((AudioSettings.dspTime-discOrigin)/music.length)%1);
                break;
        }
        if(!id.StartsWith("Torch",StringComparison.Ordinal))return 0;
        int lamp=Array.IndexOf(torches,id)-6;
        if(lamp<0||!galleryEmbers)return R(0,.999f);
        double seconds=galleryStart[lamp]+(AudioSettings.dspTime-galleryOrigin)*spots[id].pitch;
        return (float)((seconds/galleryEmbers.length)%1);
    }
    static float ViaDoor(float phase,float distance)
        =>Lerp(-32,-3.7f,Soft(0,.81f,phase))-Min(23,distance*1.43f);
    float PassageTarget(string id,float depth)
    {
        if(id==sector)return 0;
        string path=null;
        if(sector=="L")
        {
            if(id=="G")path="Garden";
            if(id=="W")path="Showers";
            if(id=="M")path="Clinic";
            if(id=="H")return -Clamp((-7.1f-feet.x)*1.76f,0,48);
        }
        else if(sector=="E"&&id=="H")path="CourtPassage";
        else if(sector=="R"&&id=="H")path=-feet.z<4.54f?"Reception":"WestPassage";
        else if(sector=="E"&&id=="D")path="Dining";
        else if(sector=="U"&&id=="G")return Lerp(-.84f,-56,Soft(0,5.2f,depth));
        else if(sector=="B"&&id=="H"&&feet.y> -2.2f)return Lerp(-.1f,-55,Soft(5.715f,10.278f,-feet.x));
        return path!=null?ViaDoor(Phase(path),PortalDistance(path)):-56;
    }
    void LocalAudio()
    {
        float x=feet.x,y=feet.y,z=-feet.z;
        float crypt=sector=="B"?(y<-.2f?1:Soft(5.72f,8.319f,-x)):0;
        bool top=sector=="U";
        bool stairs=top||sector=="H"&&y>5.68f&&x> -2.348f&&x<6.729f&&z> -5.044f&&z<2.357f;
        float upper=top?1:0;
        if(stairs&&new Vector2(x+2.33f,z-.891f).sqrMagnitude<1.81f*1.81f)
            upper=1-Soft(-1.4f,1.4f,x+2.33f);
        float depth=Max(0,Max(z-14.935f,Max(-5.215f-z,Max(-38.58f-x,x+17.86f))));
        float garden=sector=="G"?1:0;
        if(sector=="L")garden=.38f*Phase("Garden")*(1-Soft(1,8,PortalDistance("Garden")));
        if(top)garden=1-Soft(.02f,4.41f,depth);
        bool corridor=sector=="R"||sector=="P"||sector=="L"||sector=="E"||sector=="K"||sector=="S";
        for(int i=0;i<interior.Length;i++)
        {
            string zone=interior[i];
            float scale=zone==sector?1:0;
            if(zone=="H"&&(corridor||top||sector=="B"))scale=1-Max(upper,crypt);
            if(zone=="G")scale=garden;
            string sound=zone=="G"?"oak":zone=="A"||zone=="W"?"arch":"mansion";
            Follow(zone,sound,DB(bedLevel[i])*scale,tone[i],Mix.Dry,attack:7.4f,release:7.4f);
        }
        float hush=Room=="library"?-29.6f:-25.3f;
        Follow("Upper rooms","mansion",DB(hush)*upper*(1-garden),.957f,Mix.Local,attack:7.4f,release:7.4f);
        cryptDb=Approach(cryptDb,Decibel(Max(.0002f,crypt)),11,dt);
        float blend=Soft(3.72f,8.65f,z+12.805f)*(1-Soft(-12.8f,-11.4f,x+23.621f));
        float volume=DB(-22.5f+cryptDb);
        Follow("Crypt","arch",volume*Cos(blend*PI*.5f),.91f,Mix.Local,attack:160,release:160);
        Follow("Cellar air","pit",volume*Sin(blend*PI*.5f),.912f,Mix.Local,attack:160,release:160);
        for(int i=0;i<passageNames.Length;i++)
        {
            float db=passageDb[i],target=PassageTarget(passageNames[i],depth);
            if(Abs(db-target)>.022f)db=Approach(db,target,7.4f,dt);
            passageDb[i]=db;
            returnGain[i]=DB(db);
            returnCut[i]=17300*Exp(-2.63f*Clamp01(-db*.032f));
        }
    }

    void Places()
    {
        Splash();
        Ducts();
        var w=WIMachinery.Current;
        bool deep=sector=="Y";
        Vector3 hatch=G(44.077f,.207f,-55.451f);
        float under=0;
        if(Room=="cabin")
        {
            Follow("Timber","mansion",.026f,.921f,Mix.Dry);
            if(IslandSpace.CabinIndex(feet)==1 && w)under=.079f*Soft(.382f,1,w.hatch)*(1-Soft(1,5.87f,Distance(feet,hatch)));
        }
        else if(deep)under=.084f*(1-Soft(.81f,6.21f,Distance(feet,hatch)));
        Follow("Under the hatch","pit",under,.727f,Mix.Local,hatch,true);
        if(sector=="B")
        {
            Vector3 kiln=G(-41.291f,-4.75f,2.258f);
            float grate=Phase("Underkeep/Kiln/Hatch");
            bool inside=Abs(feet.x+41.311f)<.951f&&feet.z< -1.44f&&feet.z> -3.499f&&feet.y< -4.42f;
            float open=inside?1:grate;
            Follow("Kiln","kiln",(.054f+.162f*open)*(1-Soft(1.5f,10.86f,Distance(feet,kiln))),
                   .843f+.117f*open,Mix.Local,kiln,true);
        }
        if(deep && w)
        {
            Vector3 frost=G(44.8f,-19.12f,-28.6f),shaft=G(49.62f,-19.05f,-42.41f);
            float fan=w.louvre,seal=1-Max(fan,w.vaultLeaf);
            float cold=1-Soft(3,18,Distance(feet,frost));
            float side=1-Soft(-17.61f,-16.62f,-feet.z)*(1-.62f*w.gate);
            float lab=1-(1-Soft(-37.33f,-36.6f,-feet.z))*.85f*seal;
            if(IslandSpace.IceHall(feet))side=lab=1;
            float chill=(.035f+.071f*cold)*side*lab*(1-Soft(2,9,Abs(feet.y+21.6f)));
            Follow("Ice halls","frost",chill,.99f,Mix.Local,frost,true);
            Follow("Lift shaft","pit",(.025f+.157f*fan)*(1-Soft(1.38f,10.44f,Distance(feet,shaft))),.974f,Mix.Local,shaft,true);
            Vector3 drain=G(Clamp(feet.x,25.4f,69.63f),-21.81f,IslandSpace.Tail+Clamp(-feet.z-IslandSpace.Tail,4.41f,7.95f));
            float leak=1-(1-Soft(-.894f,2.2f,-feet.z-IslandSpace.Tail))*(1-w.sluice)*.951f;
            Follow("Waterway","drain",.192f*leak*(1-Soft(1.3f,14.26f,Distance(feet,drain))),.93f,Mix.Local,drain,true);
            Follow("Deep air","breath",Room=="gallery"||Room=="magazine"||Room=="flume"?.030f:.039f,.91f,Mix.Local);
        }
        if(Room=="cell")
        {
            regular-=dt;
            if(regular<=0)
            {
                float axis=-feet.x-9.279f;
                int j=axis< -4.74f?0:axis<0?1:axis<5.24f?2:3;
                var point=G(-9.279f-cellAxes[j]+.65f,-5.59f,10.655f-Sign(feet.z+10.655f)*7.91f);
                Spot("drip"+drip,point,DB(-26.32f+R(-.79f,.61f)),R(.735f,.805f));
                drip=(drip+1+Rand(7))%8;regular+=1.036f;
            }
        }
        else if(Room=="B"||Room=="gaol"||Room=="stair"||Room=="cold"||Room=="flume"||Room=="shaft"||Room=="works"||Room=="kiln")
        {
            dripClock-=dt;
            if(dripClock<=0)
            {
                Vector3 at=Room=="flume"?G(Clamp(feet.x,25.4f,69.63f),-21.58f,IslandSpace.Tail+Clamp(-feet.z-IslandSpace.Tail,4.41f,7.95f)):
                    feet+new Vector3(R(-2.1f,2.1f),.116f,R(-2.7f,2.7f));
                drip=(drip+1+Rand(7))%8;
                Spot("drip"+drip,at,DB(Room=="flume"?-24.27f:-30.1f),R(.81f,1.084f));
                dripClock=R(6.7f,18.3f)*(Room=="flume"?.46f:1);
            }
        }
    }
    void FixedLoop(string key,string clip,float gain,float capDb,int passage=-1,Mix bus=Mix.Local,float ratio=0,bool gated=false)
    {
        if(gain<=.00001f||!spots.TryGetValue(key,out var point))return;
        float range=Distance(head,point.point);
        if(range>=point.reach)return;
        float projection=Projected(gain,range,point.unit,point.reach,DB(capDb));
        float value=projection;
        float cutoff=18000;
        if(passage>=0)
        {
            value*=returnGain[passage];cutoff=returnCut[passage];
        }
        if(key[0]=='T')value*=DB(cryptDb);
        // These sources already have an authored motor/valve envelope.
        Follow(key,clip,value,ratio>0?ratio:point.pitch,bus,point.point,true,96,96,cutoff,projection,gated);
    }
    void Spot(string key,Vector3 point,float gain,float pitch=1,Mix bus=Mix.Local)
    {
        Hit(key,point,gain,pitch,bus,unit:1.97f,reach:14,cap:gain*1.1220185f,width:.66f);
    }
    public void Cue(string key,Vector3 point,float strength=1)
    {
        if(!ready)return;
        string id=key;
        float level=-18.5f,pitch=1;
        switch(key)
        {
            case "tap":id="click"+Rand(6);level=-19.4f;pitch=R(.874f,1.076f);break;
            case "bathLight":id="click5";level=-16;break;
            case "switch":id="click2";pitch=1.03f;break;
            case "sink":id=strength>.5f?"click3":"click5";level=-19;pitch=1.16f;strength=1;break;
            case "projector":id=strength>.5f?"relay2":"relay0";level=-18;pitch=1.043f;strength=1;break;
            case "chime":id="Chime";break;
            case "grille":id="Grate"+Rand(3);break;
            case "joint":id="joint"+Rand(4);break;
        }
        float source=DB(level)*strength;
        if(key=="switch")Hit(id,point,source,pitch,unit:10,cap:DB(-17));
        else if(key=="bathLight")Hit(id,point,source,pitch,unit:10,reach:8.11f);
        else if(key=="tap")Hit(id,point,source,pitch,unit:10,reach:5,cap:DB(-16.5f));
        else Spot(id,point,source,pitch);
    }
    void Devices()
    {
        for(int i=0;i<12;i++)
        {
            float v=deviceState[i]=Clamp01(IslandSpace.State(deviceKey[i]));
            bool on=fixtures&&fixtures.sites.Length>i?fixtures.sites[i].on:v>.015f;
            if(switchesArmed&&on!=(beforeDevice[i]>.5f))
            {
                var pos=data.devices[i].point;
                if(i==0)Cue("sink",spots["D0"].point,on?1:0);
                else if(i<=6)Hit("click"+((i+5)%6),pos,DB(-19.4f),R(.874f,1.076f),unit:10,reach:5,cap:DB(-16.5f));
                else if(i==7)Cue("projector",spots["Screen"].point,on?1:0);
                else if(i==11)
                {
                    if(!fixtures||fixtures.Selection==11)Cue("bathLight",pos);
                }
                else Cue("switch",pos);
            }
            if(i==8&&on!=(beforeDevice[i]>.5f))
            {
                if(on)discOrigin=AudioSettings.dspTime;
                // The motor switch stops the record immediately and starts
                // it from the beginning. Walking away keeps the DSP timeline.
                if(drone.TryGetValue("H1",out var disc)&&disc.active)
                {
                    disc.Stop();
                }
            }
            beforeDevice[i]=on?1:0;
        }
        switchesArmed=true;
        if(deviceState[0]>0)FixedLoop("D0","supply",DB(-58+43.5f*deviceState[0]),-15.4f,1);
        for(int i=1;i<=6;i++)
        {
            if(deviceState[i]<=0)continue;
            bool spray=i<=4;
            float db=i>=2&&i<=4?-15.21f:-16.521f;
            FixedLoop(valveLabels[i],spray?"sprinkler":"supply",Max(.004f,deviceState[i])*DB(db),-17,3);
        }
        float film=deviceState[7];
        FixedLoop("Screen","flicker",film*DB(-12-53*(1-Soft(4.56f,6.53f,feet.y))),-16,ratio:.47f+.53f*film);
        FixedLoop("H1","nocturne",deviceState[8]*DB(-13.6f),3,0,Mix.Music);
        FixedLoop("H0","wood",DB(spots["H0"].db),-13.6f,0);
        FixedLoop("M0","wood",DB(spots["M0"].db),-13.6f,4);
        bool kitchen=feet.z>9.875f;
        float sealedAmount=1-IslandSpace.State("D/Service");
        FixedLoop("D1","wood",DB(-15.8f-(kitchen?sealedAmount*12:0)),-13.6f,1);
        FixedLoop("D2","wood",DB(-21.7f-(!kitchen?sealedAmount*14:0)),-13.6f,1);
        FixedLoop("G0","spring",DB(-16.4f),-14.6f,2);
        for(int i=0;i<torches.Length;i++)
        {
            string key=torches[i];
            FixedLoop(key,i<6||!galleryEmbers?"wood":"galleryEmbers",DB(spots[key].db),i<6?-21.4f:3);
        }
        // The local vent uses the eased panel angle. The inter-room duct
        // above follows the actuator phases, as in the original slide.
        float bath=IslandSpace.State("Bath");
        if(bath>.007f)FixedLoop("W6","pit",DB(Lerp(-44,-18,Sqrt(bath))),-15.8f,3);
        float atelier=LidPhase(1);
        if(!IslandSpace.InPipe&&atelier>0&&(Distance(traveller.eye.transform.position,spots["StudioPipe"].point)<4.45f))
            FixedLoop("StudioPipe","pit",DB(-23)*atelier,3,gated:true);
    }
}
