// Generated from Tools/Machinery. Inputs, outputs and all Transform references
// are in Unity world metres. The authored mechanism equations run in the right-
// handed coordinates of Depths and convert only at scene/API boundaries.
using UnityEngine;


public sealed class WIMachinery : MonoBehaviour
{
    public static WIMachinery Current;
    void Awake(){Current=this;}
    void OnDestroy(){if(Current==this)Current=null;}
    public Transform[] rig, clockHands, rollers, links, beds, units, drives;
    public Transform[] pushers, shutters, gears, marks;
    public BoxCollider[] shutterBoxes;
    public Material[] paint;
    public string[] markKey, markPart, platformKeys, platformNames;
    public Vector3[] markPoint, homes, hullOrigin, hullX, hullY, hullZ;
    public Vector4[] hullSize;
    public bool[] hullSpin;
    public int[] hullStart, slot;
    public float[] reach, heights, parkedTurn, jackLead, pump, rack, rail;
    public Vector3[] assemblyOrigin;

    // Published channels for the player, UI, acoustics and diagnostics.
    public string prompt="";
    public string focus="";
    public bool menuRequested, busy, pinched, carrying, flying, actorLocked;
    public bool onFloor=true;
    public int currentPlatform, targetPlatform, movingPlatform=-1;
    public int liftMode, motionIndex, motionCount, lastCall, moveDirection;
    public float[] cabinDoors=new float[3];
    public float hatch, sluice, gate, gateFraction, gateTarget;
    public float liftHeight=-3.864f, liftSpeed, cabDoor, topDoor, bottomDoor;
    public float surgery, vaultLeaf, louvre, lid, safe, aid, latch=.558f;
    public float motionT, motionDuration, motionSpeed, turnAngle, motionProgress, movePhase;
    public float rideYaw, iris, hoistHeight, driveMetres;
    public Vector3 rideDelta, platePosition, travelStart, travelEnd;

    const float Upper=-3.864f;
    const float Lower=-21.60f;
    const float HubX=41.94f;
    const float GateZ=-17.153f;
    const float ShaftZ=-53.36f;
    const float Face=-.7853981633974483f;
    const float Tau=6.283185307179586f;
    const float RadToDeg=57.29577951308232f;
    private Vector3 hub=new Vector3(41.94f,0f,-8.99f);
    private Vector3 landing=new Vector3(41.94f,-21.97f,-8.99f);

    private Vector3 porch=new Vector3(41.94f,-21.97f,-12.31f);
    const float Sill=1.68f;
    private Vector3 actor, gaze, head, ride;
    private float actorHeight, actorRadius;
    private int selected=-1;
    private bool initialized;
    private int[] id=new int[22];
    private Vector3[] origin=new Vector3[22];
    private Vector3[] destination=new Vector3[22];
    private bool[] carry=new bool[22];
    private float[] started=new float[22];
    private float[] length=new float[22];
    private float[] ramp=new float[22];
    private float[] turnStart=new float[22];
    private float[] turnEnd=new float[22];
    private float[] orientation=new float[14];
    private float[] goals=new float[12];
    private bool carOpen;
    private float fromY, sendY;
    private float lastExtension=-999f, previousGate=-1f;

    private float[] escapement=new float[] {1f,-1.616f,.862f,-1.038f,1.296f,-1.022f,.712f,-1.491f};
    private float[] idler=new float[] {1.526f,1.42f,1.9f,1.44f,1.83f,1.89f,1.386f,1.609f};
    const int R_FireLeaf=0;
    const int R_WaterLeaf=1;
    const int R_EarthLeaf=2;
    const int R_WaterShelf=3;
    const int R_Lip=4;
    const int R_Secret=5;
    const int R_Upright=6;
    const int R_Brace=7;
    const int R_Heel=8;
    const int R_HeelReturn=9;
    const int R_Cage=10;
    const int R_Surgery=11;
    const int R_VaultLeaf=12;
    const int R_Louvre=13;
    const int R_Ceiling=14;
    const int R_Safe=15;
    const int R_AidWest=16;
    const int R_AidEast=17;
    const int R_Portcullis=18;
    const int R_Latch=19;
    const int R_DrainDoor=20;
    const int R_Hoist=21;
    const int R_WestIris=22;
    const int R_EastIris=23;
    const int R_Exchange=24;
    const int R_GateTrack=25;
    const int R_Ram0=26;
    const int R_Ram1=27;
    const int R_Ram2=28;
    const int R_Ram3=29;
    const int R_JackThread0=30;
    const int R_JackThread1=31;
    const int R_JackThread2=32;
    const int R_JackThread3=33;
    const int M_pine=0;
    const int M_leaf=1;
    const int M_shaft=2;
    const int M_cab=3;
    const int M_lab=4;
    const int M_cold=5;
    const int M_gate=6;
    const int M_machinery=7;
    const int M_arsenal=8;
    const int M_crucible=9;
    Vector3 Mirror(Vector3 p){return new Vector3(p.x,p.y,-p.z);}
    float Glide(float t){return t*t*(3f-2f*t);}
    float Smooth(float a,float b,float t){return Glide(Mathf.Clamp01((t-a)/(b-a)));}
    float Flat(Vector3 p){return p.x*p.x+p.z*p.z;}
    Quaternion Yaw(float a){return Quaternion.AngleAxis(-RadToDeg*a,Vector3.up);}
    Quaternion Spin(float a){return Quaternion.AngleAxis(RadToDeg*a,Vector3.forward);}
    Vector3 Rotate(Vector3 v,float a)
    {
        float c=Mathf.Cos(a), s=Mathf.Sin(a);
        return new Vector3(v.x*c+v.z*s,v.y,-v.x*s+v.z*c);
    }
    void SetY(Transform t,float y)
    {
        Vector3 p=t.localPosition;
        p.y=y;
        t.localPosition=p;
    }
    void SetX(Transform t,float x)
    {
        Vector3 p=t.localPosition;
        p.x=x;
        t.localPosition=p;
    }
    void InitializeMotion()
    {
        if(initialized)return;
        initialized=true;
        ResetCircuit(currentPlatform);
        ApplyCabin();
        ApplyCold();
        ApplyLiftFit();
        ApplyCage();
        RefreshDrive(true);
    }
    void Integrate(float dt,Vector3 feet,Vector3 eye,Vector3 look,float height,float radius)
    {
        InitializeMotion();
        actor=Mirror(feet);
        head=Mirror(eye);
        gaze=Mirror(look).normalized;
        actorHeight=Mathf.Max(.38f,height);
        actorRadius=Mathf.Clamp(radius,.08f,actorHeight*.5f);
        ride=Vector3.zero;
        rideYaw=0;
        float duration=Mathf.Clamp(dt,0,.32f);
        int slices=Mathf.Max(1,Mathf.CeilToInt(duration/.02f));
        float step=duration/slices;
        if(step>0)
        {
            bool stopped=false;
            for(int j=0;j<slices;j++)
            {
                TickCabin(step);
                TickLift(step);
                TickCold(step);
                if(busy && !stopped)TickExchange(step);
                if(pinched)stopped=true;
            }
            if(driveDirty)RefreshDrive(false);
            if(previousGate!=gate)DriveGate();
        }
        rideDelta=Mirror(ride);
        FindMark();
    }
    void Transport(Vector3 delta,float spin)
    {
        actor+=delta;
        head+=delta;
        ride+=delta;
        rideYaw-=spin*RadToDeg;
    }

    bool InCab()
    {
        return OnCar(actor.x,actor.y,actor.z-ShaftZ,liftHeight);
    }
    bool SillClear()
    {
        return actor.x<42.912f || actor.x>43.796f || Mathf.Abs(actor.z-ShaftZ)>1.606f ||
               actor.y>liftHeight+2.441f || actor.y<liftHeight-.43f;
    }
    bool InGrille(){return actor.y<Lower+3.04f && actor.y+actorHeight>Lower-.12f && actor.x>48.615f && actor.x<50.067f && Mathf.Abs(actor.z+42.412f)<.739f;}
    bool InSafePath()
    {
        Vector3 d=actor-Mirror(rig[R_Safe].position);
        return d.y<1.013f && d.y>-1.616f && d.x<.47f && d.z<.091f && Flat(d)<1.465f*1.465f;
    }
    bool HatchClear()
    {
        if(actor.y>2.84f)return true;
        if(actor.x>43.179f && actor.x<44.916f && actor.z>-56.696f && actor.z<-54.182f && actor.y>-1.937f)return false;
        if(actor.x>44.034f && actor.x<44.91f && actor.z>-55.26f && actor.z<-53.363f && actor.y>-.66f)return false;
        return true;
    }
    bool DoorClear(Transform t,float angle,float width,float height)
    {
        Vector3 p=actor-Mirror(t.position);
        if(p.y>height+.016f || p.y< -Mathf.Max(1.65f,actorHeight))return true;
        Vector3 q=Rotate(p,-angle);
        float dx=q.x-Mathf.Clamp(q.x,Mathf.Min(0,width),Mathf.Max(0,width));
        float r=Mathf.Max(.348f,actorRadius+.048f);
        return dx*dx+q.z*q.z>r*r;
    }
    bool Accept(int i,float direction)
    {
        string key=markKey[i], part=markPart[i];
        if(key=="leaf" && head.z<-53.28f && Mathf.Abs(head.x-marks[i].parent.position.x)>2.799f)return false;
        if(key=="hatch")
        {
            if(head.y>2.85f || head.y<.534f || head.x>44.739f || head.z<-56.74f || head.z>-53.381f)return false;
            if(part=="WaterShelf" && hatch>.41f)return false;
            if(part=="Stair" && head.y>1.201f)return false;
        }
        if(key=="upper" || key=="lower")return liftMode==0 && !InCab() && head.x>=43.18f;
        if(key=="ride")return liftMode==0 && InCab() && head.y<=liftHeight+2.28f;
        if(key=="lid")return InCab() && direction>=.613f;
        if(key=="vent")return head.y<=Lower+3.421f && head.x<=49.796f && direction>=.581f && (part!="Louvre" || louvre>=.941f);
        if(key=="remote")return head.z<=-37.747f;
        if(key=="safe" && head.z>-30.621f)return false;
        if(key=="sluice")return head.y<-18.52f && direction>.418f;
        return true;
    }
    void FindMark()
    {
        selected=-1;
        focus="";
        prompt=pinched?"请让开换台轨道或升降井    ·    移开后自动继续":"";
        if(head.z>-43f && head.y>-2.08f)return;
        if(head.z<-37.946f && head.z>-39.638f && gaze.z>.127f && head.y<Lower+3.36f)
        {
            float t=(-37.978f-head.z)/gaze.z;
            Vector3 a=head+gaze*t-new Vector3(46.614f,Lower+1.476f,-37.978f);
            if(t>=0 && t<1.654f && Mathf.Abs(a.x)<.325f && Mathf.Abs(a.y)<.27f)
            {
                focus="remote";
                if(!pinched)prompt=DisplayCue();
                return;
            }
        }
        float best=.201f;
        for(int i=0;i<marks.Length;i++)
        {
            if(markKey[i]=="remote" || RetiredSwitch(markKey[i]))continue;
            Vector3 d=Mirror(marks[i].TransformPoint(markPoint[i]))-head;
            float r2=d.sqrMagnitude;
            if(r2>reach[i]*reach[i])continue;
            float dist=Mathf.Sqrt(r2);
            float cosine=Vector3.Dot(gaze,d)/Mathf.Max(.0001f,dist);
            float score=cosine-.136f*dist;
            if(score<=best || !Accept(i,cosine))continue;
            best=score;
            selected=i;
            focus=markKey[i];
        }
        if(!pinched && selected>=0)prompt=DisplayCue();
    }
    int LeafId(){return markPart[selected]=="FireLeaf"?0:(markPart[selected]=="WaterLeaf"?1:2);}
    string Cue()
    {
        if(focus=="leaf")return goals[LeafId()]<.5f?"E   打开木门":"E   关上木门";
        if(focus=="hatch")
        {
            if(!HatchClear())return "请退到茶几这侧，避开翻板和书架";
            return goals[3]<.5f?"E   移开书架，掀起地板":"E   合上暗门，复位书架";
        }
        if(focus=="upper" || focus=="lower")
        {
            if(Mathf.Abs(liftHeight-(focus=="upper"?Upper:Lower))>.1f)return "E   召回电梯";
            return carOpen?"E   关闭栅门":"E   收拢栅门";
        }
        if(focus=="ride")
        {
            if(!SillClear())return "请站到轿厢内侧";
            return liftHeight>Lower+.01f?"E   下降至地下设施":"E   返回半地下层";
        }
        if(focus=="lid")
        {
            if(!CanTurnCover())return "";
            return goals[7]<.5f?"E   掀开顶盖":"E   合上顶盖";
        }
        if(focus=="Surgery")return goals[4]<.5f?"E   打开操作室门":"E   关上操作室门";
        if(focus=="VaultLeaf")return goals[5]<.5f?"E   打开密闭门":"E   关上密闭门";
        if(focus=="vent")
        {
            if(InGrille())return "请退开一步，给格栅留出位置";
            return goals[6]<.5f?"E   取下通风格栅":"E   装回通风格栅";
        }
        if(focus=="safe")
        {
            if(goals[8]<.5f && InSafePath())return "退到保险箱门外侧，再按 E";
            return goals[8]<.5f?"E   打开保险箱":"E   关上保险箱";
        }
        if(focus=="aid")return goals[9]<.5f?"E   打开应急柜":"E   关上应急柜";
        if(focus=="sluice")return goals[11]<.5f?"E   打开检修门":"E   关上检修门";
        if(focus=="remote")
        {
            if(pinched)return "请让开移动轨道   ·   换台暂停";
            string title=platformNames[currentPlatform];
            if(!busy)return "E   处刑台控制    ·    当前  "+title;
            string percent=Mathf.FloorToInt(motionProgress*100f).ToString()+"%";
            if(currentPlatform==targetPlatform)return "当前  "+title+"   ·   机械归位中    "+percent;
            return "换台中   "+title+"  →  "+platformNames[targetPlatform]+"    "+percent;
        }
        return "";
    }
    void Toggle(int channel){goals[channel]=1f-goals[channel];}
    public bool Press()
    {
        if(focus=="" || RetiredSwitch(focus))return false;
        if(focus=="leaf")Toggle(LeafId());
        else if(focus=="hatch"){if(HatchClear())Toggle(3);}
        else if(focus=="upper" || focus=="lower" || focus=="ride")CallLift();
        else if(focus=="Surgery")Toggle(4);
        else if(focus=="VaultLeaf")Toggle(5);
        else if(focus=="vent"){if(!InGrille())Toggle(6);}
        else if(focus=="lid"){if(CanTurnCover())Toggle(7);}
        else if(focus=="safe"){if(goals[8]>.5f || !InSafePath())Toggle(8);}
        else if(focus=="aid")Toggle(9);
        else if(focus=="sluice")Toggle(11);
        else if(focus=="remote" && !busy){menuRequested=true;}
        if(!pinched)prompt=DisplayCue();
        return true;
    }

    Vector2 RotateArm(Vector2 v,float a)
    {
        float s=Mathf.Sin(a),c=Mathf.Cos(a);
        return new Vector2(v.x*c-v.y*s,v.x*s+v.y*c);
    }
    void ApplyCabin()
    {
        Vector4 angles=Vector4.zero;
        for(int i=0;i<3;i++)
        {
            angles[i]=Glide(cabinDoors[i]);
            rig[R_FireLeaf+i].localRotation=Yaw(1.639f*angles[i]);
        }
        float k=Smooth(.382f,1f,hatch);
        float slide=Smooth(0,.354f,hatch);
        Vector3 p=rig[R_WaterShelf].localPosition;
        p.z=-.473f-1.656f*slide;
        rig[R_WaterShelf].localPosition=p;
        rig[R_Lip].localPosition=new Vector3(1.874f-.392f*Smooth(.177f,.389f,hatch),-.113f*Smooth(0,.177f,hatch),.455f);
        float a=-1.052f*k;
        float h=.383f*k;
        SetY(rig[R_Secret],h);
        rig[R_Secret].localRotation=Spin(a);
        Vector2 heel=RotateArm(new Vector2(-.025f,-.067f),a)+Vector2.up*(h+.129f);
        Vector2 top=RotateArm(new Vector2(-.829f,-.069f),a)+Vector2.up*(h+.129f);
        for(int b=0;b<4;b++)
        {
            Transform arm=rig[R_Upright+b];
            bool show=k>.035f;
            if(arm.gameObject.activeSelf!=show)arm.gameObject.SetActive(show);
            if(!show)continue;
            Vector2 delta=(b==0?top:heel)+Vector2.right*(b>=2?.057f:.483f);
            arm.localRotation=Spin(Mathf.Atan2(delta.y,delta.x)-.5f*Mathf.PI);
            float stretch=delta.magnitude/.11f;
            for(int j=0;j<arm.childCount;j++)
            {
                Transform rod=arm.GetChild(j);
                Vector3 scale=rod.localScale;scale.y=stretch;rod.localScale=scale;
            }
        }
        for(int c=0;c<2;c++)
        {
            paint[c].SetVector("_WI_door",angles);
            paint[c].SetFloat("_WI_hatch",k);
            paint[c].SetFloat("_WI_slide",slide);
        }
    }
    void TickCabin(float dt)
    {
        bool dirty=false;
        for(int i=0;i<3;i++)
        {
            if(cabinDoors[i]==goals[i])continue;
            float u=Mathf.MoveTowards(cabinDoors[i],goals[i],dt*1.54f);
            if(!DoorClear(rig[R_FireLeaf+i],1.639f*Glide(u),.884f,2.08f))continue;
            cabinDoors[i]=u;
            dirty=true;
        }
        if(hatch!=goals[3] && HatchClear()){hatch=Mathf.MoveTowards(hatch,goals[3],.501f*dt);dirty=true;}
        if(dirty)ApplyCabin();
    }
    void CallLift()
    {
        if(liftMode!=0 || !SillClear())return;
        lastCall++;
        float target=focus=="upper"?Upper:(focus=="lower"?Lower:(liftHeight>Lower+.1f?Lower:Upper));
        if(Mathf.Abs(target-liftHeight)<.01f){carOpen=!carOpen;return;}
        carOpen=false;
        liftMode=1;
        sendY=target;
        fromY=liftHeight;
        rideTime=0;
    }
    void SetShutter(int i,float k)
    {
        if(shownShutter[i]==k)return;
        shownShutter[i]=k;
        float eased=Glide(k);
        float scale=1f-.952f*eased;
        float side=-ShutterTravel*eased;
        Vector3 size=shutters[i].localScale;
        size.x=scale;
        shutters[i].localScale=size;
        SetX(shutters[i],side);
        size=shutterBoxes[i].size;
        size.x=ShutterWidth*scale;
        shutterBoxes[i].size=size;
        SetX(shutterBoxes[i].transform,side);
    }
    void ApplyCage()
    {
        topDoor=Mathf.Abs(liftHeight-Upper)<.023f?cabDoor:0;
        bottomDoor=Mathf.Abs(liftHeight-Lower)<.023f?cabDoor:0;
        SetShutter(0,topDoor);SetShutter(1,bottomDoor);SetShutter(2,cabDoor);
        if(shownHeight==liftHeight)return;
        shownHeight=liftHeight;
        SetY(rig[R_Cage],liftHeight);
        TurnMill();
        paint[M_cab].SetFloat("_WI_lift_y",liftHeight);
        paint[M_shaft].SetFloat("_WI_lift_y",liftHeight);
    }
    void ApplyLiftFit()
    {
        rig[R_Surgery].localRotation=Yaw(Mathf.PI+1.645f*Glide(surgery));
        rig[R_VaultLeaf].localRotation=Yaw(Mathf.PI+1.526f*Glide(vaultLeaf));
        float x=49.73f-.742f*Smooth(0,.332f,louvre)+.186f*Smooth(.786f,1,louvre);
        float y=2.55f-2.2584f*Smooth(.257f,.925f,louvre);
        rig[R_Louvre].localPosition=new Vector3(x,Lower+y,42.412f);
        rig[R_Louvre].localRotation=Yaw(-.5f*Mathf.PI-.036f*Smooth(.668f,1,louvre))*
            Quaternion.AngleAxis(.4435f*RadToDeg*Smooth(.51f,1,louvre),Vector3.right);
        rig[R_Ceiling].localRotation=Spin(1.451f*Glide(lid));
        paint[M_lab].SetFloat("_WI_grille",Smooth(.81f,.996f,louvre));
        paint[M_lab].SetFloat("_WI_passage",Glide(vaultLeaf));
        paint[M_shaft].SetFloat("_WI_tree",Glide(surgery));
        paint[M_cold].SetFloat("_WI_vault",Glide(vaultLeaf));
    }
    void TickLift(float dt)
    {
        bool changed=false;
        if(surgery!=goals[4])
        {
            float u=Mathf.MoveTowards(surgery,goals[4],dt*1.598f);
            if(DoorClear(rig[R_Surgery],Mathf.PI+1.645f*Glide(u),1.638f,2.5f)){surgery=u;changed=true;}
        }
        if(vaultLeaf!=goals[5])
        {
            float u=Mathf.MoveTowards(vaultLeaf,goals[5],dt*1.1f);
            if(DoorClear(rig[R_VaultLeaf],Mathf.PI+1.526f*Glide(u),1.418f,2.25f)){vaultLeaf=u;changed=true;}
        }
        if(louvre!=goals[6] && !InGrille()){louvre=Mathf.MoveTowards(louvre,goals[6],dt*1.598f);changed=true;}
        if(lid!=goals[7])
        {
            float to=Mathf.MoveTowards(lid,goals[7],dt*1.598f);
            if(CoverClear(to)){lid=to;changed=true;}
        }
        if(changed)ApplyLiftFit();
        if(liftMode!=2)
        {
            bool blocked=!carOpen && !SillClear();
            if(blocked && liftMode==1){liftMode=0;carOpen=true;}
            if(carOpen || !blocked)
            {
                float next=Mathf.MoveTowards(cabDoor,carOpen?1f:0f,dt*1.44f);
                if(next!=cabDoor){cabDoor=next;ApplyCage();}
            }
            if(liftMode!=1 || cabDoor>0)return;
                liftMode=2;
        }
        bool aboard=CarCarries();
        rideTime+=dt;
        float dst=LiftPosition();
        float delta=dst-liftHeight;
        liftHeight=dst;
        if(aboard)Transport(Vector3.up*delta,0);
        if(rideTime>=LiftSeconds){liftHeight=sendY;liftMode=0;liftSpeed=0;carOpen=true;}
        ApplyCage();
    }
    void ApplyCold()
    {
        if(shownSafe!=safe)rig[R_Safe].localRotation=Yaw(Mathf.PI-1.849f*Glide(safe));
        if(shownAid!=aid)rig[R_AidWest].localRotation=Yaw(-1.614f*Glide(aid));
        if(shownAid!=aid)rig[R_AidEast].localRotation=Yaw(1.614f*Glide(aid));
        gate=GatePosition(gateFraction);
        if(shownGate!=gate)SetY(rig[R_Portcullis],Lower+gate*GateStroke);
        shownSafe=safe;shownAid=aid;shownGate=gate;
        paint[M_cold].SetFloat("_WI_open",gate);
        paint[M_cold].SetFloat("_WI_safe",Glide(safe));
        paint[M_cold].SetFloat("_WI_aid",Glide(aid));
        paint[M_gate].SetFloat("_WI_open",gate);
    }
    void TickCold(float dt)
    {
        bool changed=false;
        if(safe!=goals[8])
        {
            float u=Mathf.MoveTowards(safe,goals[8],dt*.863f);
            if(DoorClear(rig[R_Safe],Mathf.PI-1.849f*Glide(u),1.139f,.895f)){safe=u;changed=true;}
        }
        if(aid!=goals[9])
        {
            float u=Mathf.MoveTowards(aid,goals[9],dt*1.451f);
            float angle=1.614f*Glide(u);
            if(DoorClear(rig[R_AidWest],-angle,.816f,1.529f) && DoorClear(rig[R_AidEast],angle,-.816f,1.529f))
            {aid=u;changed=true;}
        }
        if(gateFraction!=gateTarget && TurnRack(dt))changed=true;
        if(changed)ApplyCold();
        if(sluice!=goals[11])
        {
            float u=Mathf.MoveTowards(sluice,goals[11],dt*1.24f);
            float phi=-1.365f*Glide(u);
            if(DoorClear(rig[R_DrainDoor],phi,2.042f,2.699f)){sluice=u;rig[R_DrainDoor].localRotation=Yaw(phi);}
        }
        float angleGoal=busy?-.63f:.558f;
        if(latch!=angleGoal)
        {
            latch=Mathf.MoveTowards(latch,angleGoal,dt*4.85f);
            rig[R_Latch].localRotation=Quaternion.AngleAxis(180f,Vector3.up)*Quaternion.AngleAxis(-latch*RadToDeg,Vector3.right);
        }
    }

    // Windows magazine. Every stored disc occupies exactly one moving seat.
    // slot[] is the reference permutation. pocket[] is the live assignment.
    public const int Loop=0,Draw=1,Rotary=2,Wind=3;
    public const float Unit=.130f*Mathf.PI, SeatPitch=28f*Unit, Guide=9.36f;
    public const float PivotZ=22.52f, Arm=4.875f;
    public readonly int[] pocket=new int[14];
    public readonly float[] drawLength=new float[3];
    public int branch=-1;
    public float travelLoad,takeUp,setDown,nominal;
    internal System.Action<WIMachinery> SetTransmission=null;
    readonly float[] take=new float[22],seat=new float[22],span=new float[22],speed=new float[22];
    readonly int[] kind=new int[22];
    readonly Vector3[] proposed=new Vector3[14];
    readonly float[] proposedTurn=new float[14];
    int retiring,advance;
    float phaseStart,rejectedAt;
    bool driveDirty;

    // One side in pitch coordinates: 36,7,24,24,19,72 teeth. Positive
    // tangent points east at the nose. The mirrored half runs in reverse.
    public static Vector3 Raceline(float address,out float turn)
    {
        const float r=Guide,n=6.04f,a=n+7f*Unit,b=a+r*1.7320508075688772f,s=b+19f*Unit;
        const float angle=Mathf.PI/72f;
        float t=address*28f;
        if(t<0)t+=364f;
        if(t>=364f)t-=364f;
        bool other=t>182f;
        if(other)t=364f-t;
        float x,z,alpha,u;
        if(t<=36){
            alpha=t*angle;x=r*Mathf.Sin(alpha);z=n-r*Mathf.Cos(alpha);
        }else if(t<=43){
            x=r;z=n+(t-36f)*Unit;alpha=Mathf.PI*.5f;
        }else if(t<=67){
            u=(t-43)*angle;x=2*r-r*Mathf.Cos(u);z=a+r*Mathf.Sin(u);alpha=Mathf.PI*.5f-u;
        }else if(t<=91){
            u=(91-t)*angle;x=r+r*Mathf.Cos(u);z=b-r*Mathf.Sin(u);alpha=Mathf.PI*.5f-u;
        }else if(t<=110){
            x=2*r;z=b+(t-91)*Unit;alpha=Mathf.PI*.5f;
        }else{
            u=(t-110)*angle*.5f;x=2*r*Mathf.Cos(u);z=s+2*r*Mathf.Sin(u);alpha=Mathf.PI*.5f+u;
        }
        turn=other?alpha-Mathf.PI:Mathf.PI-alpha;
        return new Vector3(HubX+(other?-x:x),-21.97f,-8.99f+z);
    }

    void SetDisc(int k,Vector3 p,float angle)
    {
        beds[k].localPosition=Mirror(p);
        orientation[k]=angle;
        if(k!=0)units[k].localRotation=Yaw(angle);
    }

    void ResetCircuit(int station)
    {
        // A survey view may begin with any exhibit upstairs. Exchange the
        // requested slot with the initial court, without inventing a standby.
        for(int k=0;k<14;k++)
        {
            int item=k==station?-1:k==0?slot[station]:slot[k];
            pocket[k]=item;
            if(item<0)SetDisc(k,hub,Face);
            else {Vector3 home=Raceline(item,out float angle);SetDisc(k,home,angle);}
        }
        drawLength[Loop]=drawLength[Draw]=drawLength[Rotary]=0;
        phaseStart=nominal=travelLoad=takeUp=setDown=rejectedAt=0;
        branch=-1;advance=0;
    }
    float TravelRatio(float t,float edge)
    {
        if(t<=0f)return 0f;
        if(t>=1f)return 1f;
        float u=Mathf.Min(t,1f-t);
        if(u>=edge)return (t-.5f*edge)/(1f-edge);
        float f=u/edge;
        float d=f*f*f*(1f-.5f*f)*edge/(1f-edge);
        return t<.5f?d:1f-d;
    }
    float ShortAngle(float a,float b)=>Mathf.Repeat(b-a+Mathf.PI,Tau)-Mathf.PI;

    void AddLeg(int type,int key,Vector3 a,Vector3 b,float yawA,float yawB,float path=0)
    {
        float metres=path!=0?path:Vector3.Distance(a,b);
        if(metres<.001f)return;
        int j=motionCount++;
        bool lift=type==Wind;
        float v=lift?(key<0?4.25f:2.45f):type==Loop?3.16f:type==Rotary?2.12f:3.32f;
        float cruise=metres/v,edge=Mathf.Clamp(cruise*.247f,.60f,1.48f);
        take[j]=lift?(key<0?.26f:.43f):type==Loop?.55f:type==Rotary?.63f:.28f;
        seat[j]=lift?(key<0?.18f:.33f):type==Loop?.39f:type==Rotary?.53f:.21f;
        kind[j]=type;
        id[j]=key;origin[j]=a;destination[j]=b;carry[j]=lift;
        span[j]=metres;speed[j]=v;started[j]=motionDuration;
        length[j]=take[j]+cruise+edge+seat[j];
        ramp[j]=edge/(cruise+edge);
        turnStart[j]=yawA;turnEnd[j]=yawB;
        motionDuration+=length[j];
    }
    public bool Choose(int index)
    {
        if(busy || index==currentPlatform || index<0 || index>=14)return false;
        InitializeMotion();
        menuRequested=false;
        motionIndex=motionCount=0;
        motionT=motionDuration=motionSpeed=motionProgress=0;
        retiring=currentPlatform;
        targetPlatform=index;
        advance=pocket[index]>6?13-pocket[index]:-pocket[index];
        var near=landing+new Vector3(0,0,PivotZ-Arm);
        var far=landing+new Vector3(0,0,PivotZ+Arm);
        // Index the entire chain. The withdrawn seat remains at the mouth.
        // Both loads use the same drawbar and exchange the ends of the beam.
        if(advance!=0)AddLeg(Loop,index,Mirror(beds[index].localPosition),porch,
            orientation[index],Mathf.PI,Mathf.Abs(advance)*SeatPitch);
        AddLeg(Draw,index,porch,far,Mathf.PI,Mathf.PI);
        AddLeg(Wind,-1,landing,hub,0,0);
        AddLeg(Wind,retiring,hub,landing,Face,0);
        AddLeg(Draw,retiring,landing,near,0,0);
        AddLeg(Rotary,index,far,near,Mathf.PI,0,Mathf.PI*Arm);
        AddLeg(Draw,index,near,landing,0,0);
        AddLeg(Wind,index,landing,hub,0,Face);
        AddLeg(Wind,-1,hub,landing,0,0);
        // There are only thirteen seats. Until the outgoing load fills the
        // vacant socket, neither the long drawbar nor the chain is free.
        AddLeg(Draw,retiring,far,porch,-Mathf.PI,-Mathf.PI);
        busy=true;pinched=false;
        BeginLeg();
        RefreshDrive(false);
        return true;
    }
    void BeginLeg()
    {
        int j=motionIndex;
        movingPlatform=id[j];travelStart=origin[j];travelEnd=destination[j];
        platePosition=travelStart;
        movePhase=0;carrying=carry[j];
        branch=kind[j];
        phaseStart=carrying?0:drawLength[branch];
        nominal=speed[j];
        travelLoad=takeUp=setDown=0;
        moveDirection=carrying?1:2;
    }
    void SetLoad(int j,float elapsed,float left)
    {
        takeUp=Smooth(0,take[j],elapsed);
        setDown=1f-Smooth(0,seat[j],left);
        travelLoad=takeUp*(1f-setDown);
    }

    // One transaction for all 13 coupled seats or both turntable loads.
    // No rider, insert, gear or command clock advances on a failed probe.
    bool AdvanceGroup(int j,float t,float step,float elapsed,float left,bool probe)
    {
        bool loop=kind[j]==Loop;
        int rider=-1;
        bool ridingBridge=false;
        Vector3 shift=Vector3.zero;
        float spin=0;
        float beta=Mathf.PI*step;
        if(!loop){
            Vector3 mid=landing+new Vector3(0,0,PivotZ);
            // The exposed plate between the saddles turns with them.
            // Only a grounded occupant of the bridge follows the rotation.
            Vector3 deck=actor-mid;
            if(!actorLocked&&!flying&&onFloor&&Mathf.Abs(deck.y+Sill)<.101f&&Flat(deck)<9.28f*9.28f){
                ridingBridge=true;
                spin=Mathf.PI*(movePhase-step);
                shift=Rotate(deck,spin)-deck;
            }
            var q=step>=1?new Vector3(0,0,Arm):new Vector3(Arm*Mathf.Sin(beta),0,-Arm*Mathf.Cos(beta));
            proposed[retiring]=mid+q;proposed[targetPlatform]=mid-q;
            proposedTurn[retiring]=-beta;proposedTurn[targetPlatform]=Mathf.PI-beta;
        }
        for(int k=0;k<14;k++)
        {
            if(loop){
                if(k==retiring)continue;
                proposed[k]=Raceline(pocket[k]+advance*step,out proposedTurn[k]);
            }
            else if(k!=retiring && k!=targetPlatform)continue;
            if(actorLocked||ridingBridge)continue;
            Vector3 old=Mirror(beds[k].localPosition),before=actor-old;
            Vector3 near=actor-proposed[k];
            if(Mathf.Min(Flat(before),Flat(near))>=19.87f)continue;
            if(IsRider(k,before)){
                rider=k;
                shift=proposed[k]-old;
                if(k!=0 && Flat(before)<15.23f){
                    spin=ShortAngle(orientation[k],proposedTurn[k]);
                    shift+=Rotate(before,spin)-before;
                }
                continue;
            }
            if(near.y>heights[k]+.086f || near.y+actorHeight<=-Sill-.026f)continue;
            if(HitsPlate(k,before,near,proposedTurn[k]))return false;
            if(Flat(near)<Flat(before) && near.y<-.802f && near.y+actorHeight>-1.664f)return false;
        }
        if(probe)return true;
        for(int k=0;k<14;k++)
        {
            if(loop?k==retiring:(k!=retiring && k!=targetPlatform))continue;
            SetDisc(k,proposed[k],proposedTurn[k]);
        }
        if(rider>=0||ridingBridge)Transport(shift,spin);
        drawLength[kind[j]]=phaseStart+step*(loop?advance*SeatPitch:Mathf.PI*Arm);
        motionSpeed=span[j]*Mathf.Max(0,step-movePhase)/Mathf.Max(.0001f,t-motionT);
        platePosition=proposed[targetPlatform];turnAngle=proposedTurn[targetPlatform];
        movePhase=step;SetLoad(j,elapsed,left);
        return true;
    }

    float CapDistance(Vector3 q,float radius,float halfHeight)
    {
        float x=Mathf.Max(0,Mathf.Sqrt(Flat(q))-radius);
        float y=Mathf.Max(0,Mathf.Abs(q.y)-halfHeight);
        return x*x+y*y;
    }
    float HullDistance(int i,Vector3 middle,float halfHeight)
    {
        Vector3 d=middle-hullOrigin[i];
        Vector3 x=hullX[i], y=hullY[i], z=hullZ[i];
        Vector3 q=new Vector3(Vector3.Dot(x,d),Vector3.Dot(y,d),Vector3.Dot(z,d));
        Vector4 ext=hullSize[i];
        if(ext.w>0)return CapDistance(q,ext.w,ext.y+halfHeight);
        float dx=Mathf.Max(0,Mathf.Abs(q.x)-ext.x-Mathf.Abs(x.y)*halfHeight);
        float dy=Mathf.Max(0,Mathf.Abs(q.y)-ext.y-Mathf.Abs(y.y)*halfHeight);
        float dz=Mathf.Max(0,Mathf.Abs(q.z)-ext.z-Mathf.Abs(z.y)*halfHeight);
        return dx*dx+dy*dy+dz*dz;
    }
    bool HitsPlate(int key,Vector3 prior,Vector3 near,float angle)
    {
        float hh=actorHeight*.5f-actorRadius;
        float r2=(actorRadius+.008f)*(actorRadius+.008f);
        Vector3 offset=Vector3.up*(actorHeight*.5f);
        Vector3 start=prior+offset, end=near+offset;
        Vector3 a=start,b=end;
        if(key!=0)
        {
            a=Rotate(start-assemblyOrigin[key],-orientation[key]);
            b=Rotate(end-assemblyOrigin[key],-angle);
        }
        int stop=hullStart[key+1];
        for(int i=hullStart[key];i<stop;i++)
        {
            float distance=HullDistance(i,hullSpin[i]?b:end,hh);
            if(distance<r2 && distance<HullDistance(i,hullSpin[i]?a:start,hh))return true;
        }
        return false;
    }
    float OpeningAt(float top,float deck)
    {
        return 4.318f*Mathf.Min(Smooth(-12.29f,-7.216f,top),Smooth(-21.97f,-21.24f,deck));
    }
    bool IrisClosing(float top,float deck)
    {
        if(actor.y>-6.252f || actor.y+actorHeight<-6.735f)return false;
        float next=OpeningAt(top,deck);
        return next<iris-.000001f && Mathf.Abs(actor.x-HubX)+actorRadius+.023f>next && Flat(actor-hub)<18.33f;
    }
    bool IsRider(int key,Vector3 offset)
    {
        if(flying || Flat(offset)>17.2f)return false;
        if(key==5)return offset.y>-.16f && offset.y<.88f;
        return offset.y>.268f && offset.y<Mathf.Max(2.03f,heights[key]+.032f) && (offset.y<1.69f || onFloor);
    }
    bool Advance(float t,bool probe=false)
    {
        int j=motionIndex, key=id[j];
        bool empty=key<0;
        float elapsed=t-started[j],left=started[j]+length[j]-t;
        float x=TravelRatio((elapsed-take[j])/(length[j]-take[j]-seat[j]),ramp[j]);
        if(kind[j]==Loop || kind[j]==Rotary)
            return AdvanceGroup(j,t,x,elapsed,left,probe);
        Vector3 dest=x<1f?Vector3.Lerp(origin[j],destination[j],x):destination[j];
        Vector3 old=empty?Mirror(rig[R_Hoist].localPosition)+Vector3.up*Sill:Mirror(beds[key].localPosition);
        Vector3 delta=dest-old;
        float spin=0;
        float angle=turnStart[j]+ShortAngle(turnStart[j],turnEnd[j])*Smooth(.18f,.82f,x);
        float top=dest.y-Sill+.041f;
        if(!empty && carry[j])top=dest.y+heights[key];
        Vector3 before=actor-old, near=actor-dest;
        float prior=Flat(before), next=Flat(near);
        bool passenger=false, hoistRider=false;
        if(!actorLocked)
        {
            if(!empty)
            {
                passenger=IsRider(key,before);
                if(passenger && carry[j])
                {
                    top=Mathf.Max(top,dest.y+before.y+actorHeight+.27f);
                    if(key!=0 && prior<15.23f)spin=ShortAngle(orientation[key],angle);
                }
            }
            else
            {
                hoistRider=!flying && prior<17.1f && Mathf.Abs(before.y+Sill)<.121f;
                if(hoistRider)
                {
                    if(destination[j]==hub)return false;
                    top+=actorHeight+.13f;
                }
            }
            if(!passenger && !hoistRider)
            {
                if(carry[j] && IrisClosing(top,dest.y))return false;
                if(Mathf.Min(next,prior)<19.87f)
                {
                    if(carry[j])
                    {
                        float hh=actorHeight*.5f-actorRadius+.441f;
                        Vector3 centre=Vector3.up*(actorHeight*.5f+Sill+.425f);
                        float gap=CapDistance(near+centre,4.15f,hh);
                        if(gap<(actorRadius+.012f)*(actorRadius+.012f) && gap<CapDistance(before+centre,4.15f,hh))return false;
                    }
                    if(!empty && near.y<heights[key]+.086f && near.y+actorHeight>-Sill-.026f)
                    {
                        if(HitsPlate(key,before,near,angle))return false;
                        if(!carry[j] && next<prior && near.y<-.802f && near.y+actorHeight>-1.664f)return false;
                    }
                }
            }
            if((passenger || hoistRider) && delta.y>0 && dest.y+before.y+actorHeight>14.93f)return false;
        }
        if(probe)return true;
        if(!empty)
        {
            beds[key].localPosition=Mirror(dest);
            orientation[key]=angle;
            if(key!=0)units[key].localRotation=Yaw(angle);
        }
        if(carry[j])
        {
            rig[R_Hoist].localPosition=Mirror(dest-Vector3.up*Sill);
            iris=OpeningAt(top,dest.y);
            SetX(rig[R_WestIris],HubX-iris);
            SetX(rig[R_EastIris],HubX+iris);
        }
        if(passenger || hoistRider)
        {
            if(Mathf.Abs(spin)>.000001f)delta+=Rotate(before,spin)-before;
            Transport(delta,spin);
        }

        if(kind[j]==Draw)drawLength[Draw]=phaseStart+(dest.z-origin[j].z);
        SetLoad(j,elapsed,left);
        movePhase=x;
        motionSpeed=(dest-old).magnitude/Mathf.Max(.0001f,t-motionT);
        platePosition=dest;
        turnAngle=angle;
        return true;
    }
    void TickExchange(float dt)
    {
        // Probe the denied pose before trying a shorter sub-step.
        if(pinched && !Advance(rejectedAt,true))return;
        float end=Mathf.Min(motionT+dt,motionDuration);
        while(motionIndex<motionCount)
        {
            float stop=started[motionIndex]+length[motionIndex];
            float next=Mathf.Min(stop,end);
            if(!Advance(next)){rejectedAt=next;if(!pinched)driveDirty=true;pinched=true;motionSpeed=0;return;}
            driveDirty=true;
            pinched=false;
            motionT=next;
            if(end<stop)break;
            // One completion decision. Never compare a separately rounded
            // time against a second sum after a long, low-speed lift.
            if(kind[motionIndex]==Loop){
                for(int k=0;k<14;k++)if(k!=retiring)pocket[k]=(pocket[k]+advance+13)%13;
            }
            if(kind[motionIndex]==Wind&&id[motionIndex]==targetPlatform)
                currentPlatform=targetPlatform;
            motionIndex++;
            if(motionIndex<motionCount)BeginLeg();
        }
        motionProgress=Mathf.Clamp01(motionT/motionDuration);
        if(motionIndex>=motionCount)
        {
            currentPlatform=targetPlatform;
            busy=false;pinched=false;carrying=false;
            motionProgress=1;
            movingPlatform=-1;
            motionSpeed=0;
            moveDirection=0;
            pocket[retiring]=0;
            pocket[targetPlatform]=-1;
            branch=-1;travelLoad=takeUp=setDown=0;
        }
    }

    void Pose(Transform t,Vector3 p,Quaternion q)
    {
        t.localPosition=Mirror(p);
        t.localRotation=q;
    }
    void DriveGate()
    {
        if(previousGate==gate)return;
        previousGate=gate;
        float lift=rig[R_Portcullis].localPosition.y-rig[R_GateTrack].localPosition.y;
        float radius=.5f*rack[1]*rack[2];
        for(int i=0;i<8;i++)
        {
            float side=i<4?-1f:1f;
            Quaternion rear=i<4?Yaw(Mathf.PI):Quaternion.identity;
            float y=rack[3+(i/2)%2], z=rack[5+i%2];
            float turn=Mathf.PI/rack[1]-(y+lift)/radius;
            float spin=(Mathf.PI-rack[1]*turn)/rack[0];
            Pose(gears[i],new Vector3(side*rack[7],y,z),rear*Spin(spin));
            Pose(gears[8+i],new Vector3(side*rack[8],y,z),rear*Spin(turn));
        }
    }
    void RefreshDrive(bool force)
    {
        driveDirty=false;
        hoistHeight=rig[R_Hoist].localPosition.y;
        float extension=hoistHeight+41.83f;
        if(extension!=lastExtension || force)
        {
            lastExtension=extension;
            float turn=0;
            for(int i=3;i>=0;i--)
            {
                SetY(rig[R_Ram0+i],-41.83f-.898f-.188f*i+extension*(1f-i*.25f));
                turn+=Tau*extension*.25f/jackLead[i];
                rig[R_JackThread0+i].localRotation=Yaw(turn);
            }
        }
        driveMetres=drawLength[Loop]+drawLength[Draw]+drawLength[Rotary];
        SetTransmission?.Invoke(this);
        DriveGate();
        Vector3 a=Mirror(beds[2].localPosition), c=Mirror(beds[1].localPosition);
        float running=busy && !pinched?1f:0;
        Material main=paint[M_machinery];
        main.SetVector("_WI_plates",new Vector4(a.x,a.y,c.x,c.y));
        main.SetVector("_WI_near_z",new Vector4(a.z,c.z,0,0));
        main.SetFloat("_WI_running",running);
        main.SetFloat("_WI_hoist_y",hoistHeight);
        paint[M_crucible].SetFloat("_WI_exposure",Smooth(-5f,-.11f,beds[5].localPosition.y));
    }

    // Dimensions in the survey basis. The assembly fit checks these against
    // the independently generated Windows drawing before packing the player.
    public const float CarHalf=1.7225f, CarRear=39.913f, CarFront=43.169f;
    public const float ShutterWidth=2.652f, ShutterTravel=1.334f;
    public const float LiftSeconds=20f, LiftRatedSpeed=1f;
    // Integral of a smoothstep velocity ramp. Two half-area ramps cost
    // exactly one ramp in cruise time. Evaluate from the nearer landing
    // to keep the last millimetres monotone in both directions.
    const double LiftRamp=LiftSeconds-((double)Upper-Lower)/LiftRatedSpeed;
    double rideTime;
    float LiftPosition()
    {
        if(rideTime>=LiftSeconds){liftSpeed=0;return sendY;}
        bool first=rideTime<=LiftSeconds*.5;
        double t=first?rideTime:LiftSeconds-rideTime;
        double f=t<LiftRamp?t/LiftRamp:1;
        double distance=LiftRatedSpeed*(t<LiftRamp
            ?LiftRamp*f*f*f*(1-.5*f):t-LiftRamp*.5);
        int sign=sendY>fromY?1:-1;
        liftSpeed=(float)(sign*LiftRatedSpeed*f*f*(3-2*f));
        return (float)(first?fromY+sign*distance:sendY-sign*distance);
    }
    internal static bool OnCar(float x,float y,float axial,float height)
        =>x>=CarRear && x<CarFront && Mathf.Abs(axial)<CarHalf &&
          y>=height-.299f && y<height+3.917f;

    // The editor fits the original wheel patterns to the fixed supports.
    // The unassembled authoring preview and test fixture still use the
    // original local pivots. The shipped player has one row per bearing.
    public float[] spindlePhase,spindleRate;
    void TurnMill()
    {
        float d=liftHeight-Upper;
        if(spindleRate!=null && spindleRate.Length==clockHands.Length){
            for(int i=0;i<clockHands.Length;i++)
                clockHands[i].localRotation=Spin(spindlePhase[i]+d*spindleRate[i]);
            return;
        }
        for(int i=0;i<8;i++){
            float k=d*escapement[i];
            clockHands[i].localRotation=Spin(k);
            clockHands[8+i].localRotation=Spin(-k*idler[i]);
        }
    }

    // The lift is independent of the portcullis. The rack and all driven
    // wheels use metres, never time; only the motor law is retimed.
    public const float GateStroke=3.956f, GateUp=40f, GateDown=36f;
    const float Ramp=.16f;
    // Local force from the moving rack. Only accepted travel can cross a
    // tooth. A blocked descent brakes once and releases the motor hum.
    // Rendering, listener and diagnostic replay all sample this one source.
    internal float GateLoad {get;private set;}
    internal float GateEnergy {get;private set;}
    internal float RackPitch=>rack!=null && rack.Length>=9 ? Mathf.Max(.005f,Mathf.PI*rack[2]) : .1432566f;
    internal int ToothAt(float metres)=>Mathf.FloorToInt(metres/RackPitch+.5f);
    internal bool RackActive=>gateDirection!=0 || gateShock!=0 || GateEnergy>0;
    int gateDirection;
    double motorSeconds;
    float gateShock,shockTime,gearRate;
    void ResetRackResponse()
    {
        gateDirection=0;
        motorSeconds=0;
        GateLoad=GateEnergy=gateShock=shockTime=gearRate=0;
    }
    void StepRackResponse(float elapsed,float from,float before)
    {
        int dir=gateFraction>from?1:gateFraction<from?-1:0;
        if(dir==0 && !RackActive)return;
        float speed=GateLoadSpeed;
        float age=gateTarget>.5f?gateFraction:1-gateFraction;
        float speedRoot=Mathf.Sqrt(speed);
        GateLoad=dir==0?0:(.10f+.90f*Smooth(.006f,.086f,age))*(.61f+.39f*speedRoot);
        float impulse=0;
        if(dir!=gateDirection)
        {
            if(dir!=0){
                // Take up slack or re-engage after a hold.
                impulse=dir*(from==0||from==1?.82f:.48f);
            }else{
                // A latch at the top and a heavier foot against the lower sill.
                impulse=-gateDirection*(gateFraction==gateTarget?(gateFraction==0?1.38f:1.12f):.49f);
            }
            gateDirection=dir;
        }
        if(dir!=0 && ToothAt(before*GateStroke)!=ToothAt(gate*GateStroke))
            impulse=dir*(.38f+.29f*speed);
        if(impulse!=0){gateShock=impulse;shockTime=0;}
        if(gateShock!=0 && (shockTime+=elapsed)>.86f)gateShock=0;
        GateEnergy+=(GateLoad-GateEnergy)*(1-(float)System.Math.Exp(-elapsed*(dir==0?14:15)));
        if(dir==0 && GateEnergy<.0001f)GateEnergy=0;
        if(dir!=0)gearRate=.70f+.30f*speedRoot;
        motorSeconds+=elapsed*gearRate;
        if(!RackActive)ResetRackResponse();
    }

    // Crosswise buzz, vertical drive and a damped contact pulse. The
    // clock follows motor speed; impulses are locked to the actual teeth.
    internal Vector3 RackForce(float delay)
    {
        if(!RackActive)return Vector3.zero;
        double t=(motorSeconds-delay*gearRate)*(2*System.Math.PI);
        float side=(float)System.Math.Sin(t*5.637);
        float heave=(float)(.78*System.Math.Sin(t*8.77)+.22*System.Math.Sin(t*14.802));
        float a=shockTime-delay;
        float knock=gateShock!=0 && a>0?gateShock*Mathf.Sin(65.3f*a)*(float)System.Math.Exp(-13.6f*a):0;
        return new Vector3(GateEnergy*side,GateEnergy*heave,knock);
    }

    double gateClock;
    internal bool GateHeld {get;private set;}
    static float GatePosition(float u)
    {
        // Integrate 2t - t² over each ramp. Constant flank speed between
        // ramps, continuous velocity and zero acceleration at both joins.
        float edge=Mathf.Min(u,1f-u);
        float t=edge/Ramp;
        float y=(edge<Ramp?edge*t*(1f-t/3f):edge-Ramp/3f)/(1f-2f*Ramp/3f);
        return u<=.5f?y:1f-y;
    }
    internal float GateLoadSpeed
    {
        get {
            float t=Mathf.Clamp01(Mathf.Min(gateFraction,1f-gateFraction)/Ramp);
            return t*(2f-t);
        }
    }
    bool TurnRack(float dt)
    {
        // Keep the fractional substep. Thousands of 120/240 Hz additions
        // to a float would otherwise shift the physical stop and the cue.
        if((float)gateClock!=gateFraction)gateClock=gateFraction;
        double next=gateClock+(gateTarget>.5f?(double)dt/GateUp:-(double)dt/GateDown);
        if(gateTarget>.5f ? next>1-.00001 : next<.00001)next=gateTarget;
        float u=(float)next;
        GateHeld=u<gateFraction && actor.y<Lower+gate*GateStroke+6.48f &&
                 Mathf.Abs(actor.z-GateZ)<.872f && Mathf.Abs(actor.x-HubX)<2.616f &&
                 actor.y+actorHeight+.121f>Lower+GatePosition(u)*GateStroke;
        if(GateHeld)return false;
        gateClock=next;
        gateFraction=u;
        return true;
    }

// The lift car carries its own shutter. Once closed, its local shape
    // stays fixed for the entire trip. Avoid dirtying static landing shapes
    // or the gate and its neighbouring cupboards while only one is moving.
    readonly float[] shownShutter={-1,-1,-1};
    float shownHeight=0,shownSafe=-1,shownAid=-1,shownGate=-1;

    // Read-only probes for same-frame input checks in the Windows player.
    // The portcullis uses gateTarget directly, not slot 10 in this table.
    internal float ReviewGoal(int channel)=>goals[channel];
    internal bool ReviewCarOpen=>carOpen;
    internal int ReviewCabin=>focus=="leaf" && selected>=0?LeafId():-1;

    // The two landing doors and the car shutter form the lift interlock.
    // The maintenance cover has an independent handle. Compare the next
    // swept section to the actual capsule, not to the entire car volume.
    // (x,z) below are the shaft's authored coordinates.
    float LidGap(float position)
    {
        float angle=1.451f*Glide(position),co=Mathf.Cos(angle),si=Mathf.Sin(angle);
        float u=.445f-(actor.z-ShaftZ);
        float bottom=actor.y+actorRadius-liftHeight-2.285f;
        float top=bottom+actorHeight-2f*actorRadius;
        float v=Mathf.Clamp(u*si/co,bottom,top);
        float along=Mathf.Clamp(u*co+v*si,-.001f,.891f);
        float across=Mathf.Max(0,Mathf.Abs(actor.x-41.512f)-.4715f);
        float dx=u-along*co,dy=Mathf.Clamp(along*si,bottom,top)-along*si;
        return dx*dx+dy*dy+across*across;
    }
    bool CoverClear(float next)
    {
        if(actor.y+actorHeight<liftHeight+2.22f || actor.y>liftHeight+3.23f ||
            Mathf.Abs(actor.x-41.512f)>.85f || Mathf.Abs(actor.z-ShaftZ)>.84f)return true;
        float r=actorRadius+.0415f;
        float gap=LidGap(next);
        return gap>=r*r || gap>LidGap(lid);
    }
    bool CanTurnCover()=>CoverClear(Mathf.MoveTowards(lid,1f-goals[7],.021f));
    bool CarCarries()
    {
        if(actorLocked || !InCab())return false;
        // Air inside the cab continues to travel with it. Above the opening
        // a flyer belongs to the shaft, not to a tall phantom passenger box.
        if(flying)return head.y<liftHeight+2.206f && head.y>=liftHeight;
        return actor.y<liftHeight+2.275f || onFloor;
    }

    static bool RetiredSwitch(string key)=>key=="gate" || key=="watch" || key=="exchange";
    // Same stops, clearances and direction lock as Press and CallLift. A
    // retired pin, a blocked action and a plain hinged door have no glyph.
    internal bool HasKey()
    {
        if(pinched || string.IsNullOrEmpty(focus))return false;
        switch(focus) {
            case "remote":return !busy;
            case "hatch":return HatchClear();
            case "upper":case "lower":case "ride":return liftMode==0 && SillClear();
            case "lid":return CanTurnCover();
            case "vent":return !InGrille();
            case "safe":return goals[8]>.5f || !InSafePath();
            case "aid":case "sluice":return true;
            default:return false;
        }
    }
    internal Vector3 KeyPoint=>selected<0?Vector3.zero:marks[selected].TransformPoint(markPoint[selected]);
    internal bool RequestGate(bool open)
    {
        if(gateFraction!=gateTarget || gateTarget==(open?1f:0f))return false;
        gateTarget=open?1f:0f;
        return true;
    }

    // The desk and book use the same immutable title table. At 120 Hz
    // most samples have the same station, destination and displayed percent.
    // Every other cue (including a held transfer) remains instantaneous.
    int cueStation=-1,cueTarget=-1,cuePercent=-2;
    string deskText;
    string DisplayCue()
    {
        if(focus!="remote" || pinched)return Cue();
        int value=busy?Mathf.FloorToInt(motionProgress*100f):-1;
        if(cueStation!=currentPlatform || cueTarget!=targetPlatform || cuePercent!=value)
        {
            deskText=Cue();
            cueStation=currentPlatform;
            cueTarget=targetPlatform;
            cuePercent=value;
        }
        return deskText;
    }

    // The loaded disk takes tension before the first shunt, then again
    // at each loaded lift or under a nearby rider (Depths/resonance.gd).
    // Only mesh leaves consume this displacement. The carriage, the rider
    // and the fitted collision shapes all stay on the unmodified trajectory.
    public int DeflectedBed {get;private set;}=-1;
    public float Deflection {get;private set;}
    int lastSegment=-1;
    bool movingLastStep,heldLastStep;
    float amplitude,phase;
    void Impulse(int platform,float weight)
    {
        DeflectedBed=platform;
        phase=0;
        amplitude=weight;
    }
    void Vibrate(float dt)
    {
        if(busy && !pinched)
        {
            if(!movingLastStep)Impulse(currentPlatform,1f);
            else if((motionIndex!=lastSegment || heldLastStep) && movingPlatform>=0 &&
                    (carrying || (platePosition-actor).sqrMagnitude<4.37f*4.37f))
                Impulse(movingPlatform,.697f);
        }
        movingLastStep=busy;
        heldLastStep=pinched;
        lastSegment=motionIndex;
        if(amplitude==0)return;
        phase+=dt;
        amplitude*=(float)System.Math.Exp(-6.51f*dt);
        if(amplitude<.0002f)
        {
            amplitude=Deflection=0;
            DeflectedBed=-1;
        }
        else Deflection=.0068f*amplitude*Mathf.Sin(phase*58f);
    }
    public void Step(float dt,Vector3 feet,Vector3 eye,Vector3 look,float height,float radius)
    {
        float fire=cabinDoors[0],water=cabinDoors[1],earth=cabinDoors[2],deck=hatch;
        float cage=liftHeight,shutter=cabDoor,cap=lid,ward=surgery,seal=vaultLeaf,vent=louvre;
        float box=safe,cupboard=aid,lockY=gate,drain=sluice,elapsed=motionT;
        bool first=!initialized;
        float from=gateFraction;
        Integrate(dt,feet,eye,look,height,radius);
        if(dt>0)StepRackResponse(Mathf.Min(dt,.32f),from,lockY);
        if(dt>0)Vibrate(Mathf.Min(dt,.32f));
        // Multiple player steps can run before the next FixedUpdate.
        // Carry() synchronizes a passenger together with the rig. Also
        // publish a moving door or a moving cassette to a stationary observer.
        if(rideDelta.sqrMagnitude<=1e-15f && (first || motionT!=elapsed ||
            cage!=liftHeight || shutter!=cabDoor || cap!=lid || ward!=surgery || seal!=vaultLeaf ||
            vent!=louvre || box!=safe || cupboard!=aid || lockY!=gate || drain!=sluice ||
            fire!=cabinDoors[0] || water!=cabinDoors[1] || earth!=cabinDoors[2] || deck!=hatch))
            Physics.SyncTransforms();
    }

    // The listener is optional. A deliberate study warp has no mechanical
    // travel and must not produce a false impulse on the next audio update.
    internal System.Action<WIMachinery> ResetStudySound;

    // Explicit camera-deck setup only. Called before a reference view, never
    // by the explorer controls. Each record starts from a complete parked pose.
    public void StudyPose(string opts)
    {
        InitializeMotion();
        var tags=(opts??"").Split((char[])null,System.StringSplitOptions.RemoveEmptyEntries);
        bool Has(string key)=>System.Array.IndexOf(tags,key)>=0;
        float Open(string key)=>Has(key)?1f:0f;
        var leaves=Open("doors");
        for(int i=0;i<3;i++)cabinDoors[i]=goals[i]=leaves;
        hatch=goals[3]=Open("open");
        ApplyCabin();

        liftHeight=fromY=sendY=Has("down")?Lower:Upper;
        liftMode=0;
        liftSpeed=0;rideTime=0;
        cabDoor=Open("cab");
        carOpen=cabDoor>.5f;
        surgery=goals[4]=Open("Surgery");
        vaultLeaf=goals[5]=Open("VaultLeaf");
        louvre=goals[6]=Open("vent");
        lid=goals[7]=Open("lid");
        ApplyCage();
        ApplyLiftFit();

        safe=goals[8]=Open("safe");
        aid=goals[9]=Open("aid");
        gateFraction=gateTarget=Open("lock");
        gateClock=gateFraction;GateHeld=false;
        ResetRackResponse();
        ApplyCold();
        sluice=goals[11]=Open("sluice");
        rig[R_DrainDoor].localRotation=Yaw(-1.365f*sluice);

        int home=System.Array.IndexOf(platformKeys,"Sundial");
        int chair=System.Array.IndexOf(platformKeys,"Curule");
        int station=Has("seat")?chair:home;
        foreach(string token in tags)
        {
            int found=System.Array.IndexOf(platformKeys,token);
            if(found>=0)station=found;
        }
        currentPlatform=targetPlatform=station;
        menuRequested=busy=pinched=carrying=false;
        movingLastStep=heldLastStep=false;
        DeflectedBed=lastSegment=-1;
        Deflection=phase=amplitude=0;
        focus=prompt="";
        selected=movingPlatform=-1;
        rideDelta=ride=Vector3.zero;
        rideYaw=0;
        motionIndex=motionCount=moveDirection=0;
        motionT=motionDuration=motionProgress=motionSpeed=movePhase=turnAngle=0;
        travelStart=travelEnd=platePosition=Vector3.zero;
        ResetCircuit(station);
        rig[R_Hoist].localPosition=Mirror(landing-Vector3.up*Sill);
        iris=0;
        SetX(rig[R_WestIris],HubX);
        SetX(rig[R_EastIris],HubX);
        if((Has("passing")||Has("settled")) && Choose(station==chair?home:chair))
        {
            // The survey advances a real itinerary without contact
            // tests against the player left over from the preceding view.
            bool wasLocked=actorLocked;
            actorLocked=true;
            TickExchange((Has("settled")?1f:.505f)*motionDuration);
            actorLocked=wasLocked;
        }
        latch=busy?-.63f:.558f;
        rig[R_Latch].localRotation=Quaternion.AngleAxis(180f,Vector3.up)*Quaternion.AngleAxis(-latch*RadToDeg,Vector3.right);
        RefreshDrive(true);
        movingLastStep=busy;
        lastSegment=motionIndex;
        Physics.SyncTransforms();
        ResetStudySound?.Invoke(this);
    }
}
