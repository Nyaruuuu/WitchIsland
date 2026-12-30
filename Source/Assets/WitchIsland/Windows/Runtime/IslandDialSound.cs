using System;
using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class IslandAudio
{
    [SerializeField,HideInInspector] IslandOrrery dial;
    [SerializeField,HideInInspector] AudioClip[] dialClips;
    static readonly string[] dialKeys={
        "Drive_DialFoundation","Drive_DialWheel","Drive_DialThread","Drive_DialDraw",
        "Drive_DialTension","Drive_DialPalletA","Drive_DialPalletB","Drive_DialLink",
        "Drive_DialTake","Drive_DialSeat","Drive_DialBrake","Drive_DialSlab"
    };
#if UNITY_EDITOR
    public void PackDial(IslandOrrery fit)
    {
        dial=fit;
        dialClips=new AudioClip[dialKeys.Length];
        for(int i=0;i<dialKeys.Length;i++){
            string key=dialKeys[i];
            var recording=UnityEditor.AssetDatabase.LoadAssetAtPath<AudioClip>(
                "Assets/WitchIsland/Windows/Orrery/"+key+".wav");
            if(!recording||recording.name!=key||recording.frequency!=32000||
               recording.channels!=(i==0?2:1)||recording.samples<15500)
                throw new InvalidOperationException("Unfitted transmission sound "+key);
            dialClips[i]=recording;
        }
    }
#endif
    void BindDial()
    {
        if(!dial||dialClips==null||dialClips.Length!=dialKeys.Length)
            throw new InvalidOperationException("Unfitted receiving chamber");
        for(int k=0;k<dialKeys.Length;k++){
            if(!dialClips[k]||dialClips[k].name!=dialKeys[k])
                throw new InvalidOperationException("Wrong recording "+dialKeys[k]);
            singles.Add(dialKeys[k],dialClips[k]);
        }
    }

    readonly float[] previousDraw=new float[3];
    bool seated;
    int previousKey=-1;
    Vector3 lastCentre;
    void RememberDial(WIMachinery w)
    {
        Array.Copy(w.drawLength,previousDraw,previousDraw.Length);
        previousKey=w.branch;
        seated=w.setDown>.1f;
        lastCentre=w.rig[21].position;
    }
    // Distances are the accepted branch distances, also used by the chain and
    // the gear meshes. An obstruction or a frozen simulation emits no teeth.
    int DrawSteps(WIMachinery w,out int rack)
    {
        int count=0;
        rack=w.branch;
        for(int i=0;i<previousDraw.Length;i++){
            float now=w.drawLength[i],old=previousDraw[i];
            if(now==old)continue;
            // Teeth at either end are integral pitches (28 per seat,
            // 120 per full stroke, 75 per traverse). Resolve a rounding
            // residue at each detent symmetrically in both directions.
            float pitch=i==0?WIMachinery.Unit:i==1?.403f:WIMachinery.Unit*.5f;
            int teeth=Abs(RoundToInt(now/pitch)-RoundToInt(old/pitch));
            previousDraw[i]=now;
            if(teeth>0){rack=i;count+=teeth;}
        }
        return count;
    }
    Vector3 Axle(int key,Vector3 end)
    {
        // Spatial image follows the work. At the chain the closest active
        // shoe carries the bite, the main shaft carries the slower roar.
        if(key==WIMachinery.Loop)return dial.upperWheel.position;
        if(key==WIMachinery.Rotary)return dial.transferRing.position-Vector3.up*1.24f;
        if(key==WIMachinery.Draw)return Vector3.Lerp(dial.forks[0].position,end,.52f);
        return Vector3.Lerp(dial.forks[1].position,dial.lowerWheel.position,Soft(19.8f,28f,-feet.y));
    }
    Vector3 NearestSeat(WIMachinery w){
        float best=float.MaxValue;
        Vector3 near=feet;
        for(int i=0;i<w.beds.Length;i++){
            if(i==w.currentPlatform)continue;
            Vector3 a=w.beds[i].position-1.61f*Vector3.up;
            float r=(head-a).sqrMagnitude;
            if(r<best){best=r;near=a;}
        }
        return near;
    }
    float DoorsBetween(WIMachinery w,bool court,float shutter)
    {
        if(court)return .50f+.495f*shutter;
        if(sector!="Y")return 0;
        float gate=Lerp(1,.133f+.85f*w.gate,Soft(16.97f,18.71f,feet.z));
        gate*=Lerp(1,.154f+.36f*w.vaultLeaf,Soft(36.69f,39.1f,feet.z));
        float side=IslandSpace.InVault(feet)||IslandSpace.InWaterway(feet)?1:1-Soft(12.95f,15.48f,Abs(feet.x-hub.x))*(.941f-.165f*w.gate);
        float drain=Lerp(1,.097f+.811f*w.sluice,1-Soft(-.93f,1.417f,feet.z+IslandSpace.Tail));
        return Lerp(gate*side*drain,1,Soft(22.1f,25.56f,-feet.y));
    }
    void DialStrike(int clip,Vector3 point,float air,float wall,float speed)
    {
        Metal(dialKeys[clip],point,air,speed);
        if(wall>.001f)Hit(dialKeys[11],feet,wall,.869f+.117f*speed,Mix.Structure,false);
    }
    void Exchange(WIMachinery w)
    {
        bool run=w.busy,vertical=w.carrying,loaded=w.movingPlatform>=0;
        bool court=sector=="A"||IslandSpace.InDrum(feet)&&feet.y> -9.66f;
        float jack=Jack(w.hoistHeight);
        int crown=Crossings(oldJack,jack,.126f*PI);
        int draw=DrawSteps(w,out int rack);
        float shutter=Clamp01(w.iris/4.318f),slide=w.iris-oldIris;
        var cap=w.rig[21].position+Vector3.up*.07f;
        var load=loaded?w.beds[w.movingPlatform].position-Vector3.up*1.26f:cap;
        if(w.branch==WIMachinery.Loop)load=NearestSeat(w);
        if(w.branch==WIMachinery.Rotary)load=w.beds[w.currentPlatform].position.y< -7&&
            (head-w.beds[w.currentPlatform].position).sqrMagnitude<(head-load).sqrMagnitude
            ?w.beds[w.currentPlatform].position-Vector3.up*1.26f:load;
        var cogs=Axle(run?w.branch:previousKey,load);
        float doors=DoorsBetween(w,court,shutter);
        float lip=Range(Distance(feet,hub),9.82f,30.5f);
        float bearing=Range(Distance(head,cogs),10.74f,51.8f);
        float carriage=Range(Distance(head,load),9.44f,46.91f);
        float reach=Range(Distance(head,cap),10.73f,51.6f);
        var mouth=hub-Vector3.up*.85f;
        if(court){
            bearing=Max(bearing,lip*(.68f+.32f*shutter));
            carriage=Max(carriage,lip*(.617f+.31f*shutter));
            reach=Max(reach,lip*(.58f+.41f*shutter));
            cogs=mouth;cap=Vector3.Lerp(mouth,cap,shutter);
            load=Vector3.Lerp(mouth,load,shutter);
        }
        var panelPos=G(46.518f,-20.13f,-38.014f);
        float console=sector=="Y"?Range(Distance(feet,panelPos),4.41f,12.3f):0;
        float radial=Range(Distance(feet,hub-Vector3.up*28f),12.4f,41.8f);
        support=court?lip*.735f:sector!="Y"?0:
            Max(.286f*console,Max(radial*.71f,Max(carriage,bearing))*(.207f+.793f*doors));
        float gear=Max(doors*bearing,.072f*console);
        if(w.branch==WIMachinery.Loop)gear=Max(gear,.64f*doors*carriage);
        float carrier=Max(doors*carriage,.055f*console);
        float casing=Max(doors*reach,.063f*console);
        float present=Max(Max(carrier,gear),casing);
        var joint=court?mouth:vertical?cap:load;
        bool leg=run&&w.motionIndex!=lastSegment;
        if(command!=run){
            if(run){
                var local=G(41.94f+(feet.x<41.94f?-5.68f:5.68f),-20.453f,-16.753f);
                bool remote=w.focus=="remote"||(w.focus!="exchange"&&Distance(panelPos,feet)<Distance(local,feet));
                exchangeButton=remote?panelPos:local;
                hitTrain=1;
            }
            if(sector=="Y")Metal(run?"relay2":"relay1",exchangeButton,Range(Distance(feet,exchangeButton),2.81f,14)*.456f,.955f);
            if(!run){
                if(!seated)DialStrike(9,lastCentre,present*.69f,support*.48f,.86f);
                hitTrain=Max(hitTrain,.616f);
                lastSegment=-1;
            }
            command=run;
        }
        if(leg||run&&w.pinched!=held){
            if(w.pinched){
                DialStrike(10,joint,present*.658f,support*.396f,.831f);
                hitTrain=.632f;
            }else{
                if(leg&&lastSegment>=0&&!seated)
                    DialStrike(9,lastCentre,present*.453f,support*.26f,.946f);
                bool first=lastSegment<0;
                float take=first?.82f:vertical?.613f:.49f;
                DialStrike(8,first&&court?mouth:vertical?cogs:joint,
                    present*take,support*take*.628f,loaded?.876f:1.019f);
                hitTrain=Max(hitTrain,first?1f:loaded?.818f:.608f);
            }
            if(leg)seated=false;
            lastSegment=w.motionIndex;held=w.pinched;
        }
        if(run&&!w.pinched&&!seated&&w.setDown>.18f){
            bool terminal=w.motionIndex==w.motionCount-1;
            float strike=terminal?.833f:loaded&&vertical?.716f:.502f;
            DialStrike(9,joint,present*strike,support*strike*.654f,terminal?.798f:loaded?.919f:1.079f);
            seated=true;
            hitTrain=Max(hitTrain,terminal?1f:loaded?.851f:.528f);
        }
        // Index by the actual tooth, even across a slow frame. The harder
        // once-per-group stroke and the fine iron contact use different stems.
        bool live=run&&!w.pinched;
        float nominal=Max(.01f,w.nominal);
        float speed=live?Clamp01(w.motionSpeed/nominal):0;
        float strain=live?w.travelLoad:0;
        float energy=strain*(.221f+.779f*Sqrt(speed));
        float weight=loaded?1:.812f;
        weight*=w.branch==WIMachinery.Rotary?1.17f:w.branch==WIMachinery.Loop?1.135f:1f;
        float power=energy*weight;
        if(crown+draw!=0){
            CrownTicks+=crown;ChainTicks+=draw;
            bool screw=crown!=0;
            int index=screw?CrownTicks:ChainTicks;
            int steps=screw?crown:draw;
            bool strong=index/4!=(index-steps)/4;
            bool active=speed<.615f||index/2!=(index-steps)/2;
            if(active){
                var point=court?mouth:Axle(screw?-1:rack,load);
                float level=gear*(strong?.349f:.208f)*(.61f+.39f*speed);
                float ratio=(w.branch==WIMachinery.Rotary?.674f:.774f)+.197f*speed+.037f*((index>>1)%3);
                DialStrike((index&2)==0?5:6,point,level,strong?support*.093f:0,ratio);
                Teeth++;
                if(screw)ScrewTeeth++;
                hitTrain=Max(hitTrain,strong?.302f:.135f);
            }
            if(draw!=0&&active)
                DialStrike(7,load,carrier*(strong?.316f:.179f),0,.692f+.264f*speed);
        }
        // Air travels through the opening. The heavier sound also travels
        // through the closed masonry via its own band-limited stereo return.
        float cutoff=Lerp(862f,16570f,doors*doors);
        float softness=.84f+.16f*Cos(jack*2.173f+w.driveMetres*.75f);
        Follow("Great wheel",dialKeys[1],gear*power*.568f,.654f+.358f*speed,
               Mix.Machine,cogs,true,13.5f,11.5f,cutoff);
        Follow("Screw lead",dialKeys[2],vertical?casing*power*.51f:0,.61f+.36f*speed,
               Mix.Machine,cap,true,15,10.5f,cutoff);
        Follow("Pull chain",dialKeys[3],vertical?0:carrier*power*.482f,.628f+.372f*speed,
               Mix.Machine,load,true,16,11.6f,cutoff);
        float pull=power*.44f+strain*(1-speed)*.46f;
        Follow("Draw dog",dialKeys[4],present*pull*softness*weight,.703f+.241f*speed+.045f*softness,
               Mix.Machine,joint,true,11,9.6f,cutoff);
        Follow("Chancel",dialKeys[0],support*(power*.537f+.08f*strain),.786f+.21f*speed,
               Mix.Structure,default,false,13,6.79f);
        var hatch=hub+new Vector3(w.iris,-6.493f,0);
        int ix=Dir(slide);
        float seam=Range(Distance(feet,hatch),6.47f,25.16f)*doors;
        if(lastIris!=ix){
            if(ix!=0)DialStrike(8,hatch,seam*.401f,support*.202f,1.173f);
            else if(shutter>.997f||shutter<.003f)DialStrike(9,hatch,seam*.587f,support*.296f,1.118f);
            lastIris=ix;
        }
        Halo("slots",hatch,ix!=0?seam*.323f:0,.645f+Min(1,Abs(slide)/dt*.145f)*.42f);
        trainEnergy=Approach(trainEnergy,power*(vertical?.96f:.747f),10.37f,dt);
        oldJack=jack;oldIris=w.iris;
        if(run){previousKey=w.branch;lastCentre=joint;}
    }
}
