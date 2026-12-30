using System;
using UnityEngine;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;

// World unit: one metre. The traveller, listener and camera have separate positions.
// All tests use this same input path. The test player never changes user preferences.
[DefaultExecutionOrder(-100)]
public sealed partial class IslandJourney:MonoBehaviour {
    public Camera eye;
    public CharacterController body;
    readonly IslandFooting travelAudio=new();
    internal IslandFooting Footing=>travelAudio;
    public IslandVisibility visibility;
    public IslandDoors doors;
    public GameObject ice;
    public TextAsset ways;
    public Transform ears;
    public bool Testing {get;private set;}
    public const float Height=1.49f,Radius=.224f,Eye=1.313325f;
    public const int Obstacles=~(1<<2);
    public Vector3 Feet=>body.transform.position;
    public Vector3 Head=>Feet+Vector3.up*(Eye-lowClearance);
    public Vector3 Speed=>velocity;
    public Vector3 Direction=>Quaternion.Euler(-pitch,yaw,0)*Vector3.forward;
    public bool Flight=>flight;
    public bool Swimming=>swimming;
    public bool Grounded=>grounded;
    public float Heading=>yaw;
    public float Facing=>face;
    public float Elevation=>pitch;
    public string Prompt {get;private set;}
    public float Night=>night;
    public bool Dark=>evening;
    public bool Frozen=>IslandSpace.Frozen;
    Vector3 velocity,normal=Vector3.up;
    float yaw,pitch,face,rate,pace,night;
    bool flight,grounded,swimming,walking,jogging,evening,started,ignoreMouseDelta,awaitingWindow;
    Vector3 home;
    float homeYaw,homePitch;
    public struct Controls {
        public Vector2 move,pan;
        public bool fast,rise,dive,lift,interact,fly,freeze,dark,change,bath,studio;
    }
    public IslandPreferences preferences=new();
    IslandMenu menu;
    public IslandMenu Menu=>menu;
    public static bool Flag(string key){
        foreach(var val in Environment.GetCommandLineArgs())if(val.TrimStart('-').Equals(key,StringComparison.OrdinalIgnoreCase))return true;
        return false;
    }
    partial void Connect();
    partial void Mechanisms(float dt);
    partial void Appliances(float dt);
    partial void Signal(bool change,bool interact,ref string hint,ref float priority,ref bool engaged);
    partial void Sound();
    void Start(){
        IslandArrival.Startup("journey");
        Testing=Flag("wi-study")||Application.isBatchMode;
#if UNITY_EDITOR
        Testing|=UnityEditor.SessionState.GetBool("WitchIsland.EditorProbe",false);
#endif
        IslandSpace.Reset(ways);
        preferences.Load(Testing);
        QualitySettings.antiAliasing=0;
        QualitySettings.lodBias=1f;
        QualitySettings.vSyncCount=Testing?0:(preferences.sync?1:0);
        if(!Testing){preferences.Apply(true);Grade();}
        else Application.targetFrameRate=-1;
        Application.runInBackground=Testing;
        Physics.queriesHitBackfaces=false;
        awaitingWindow=!Testing;
        ice.SetActive(false);
        eye.nearClipPlane=.023f;eye.farClipPlane=2170;
        Shader.SetGlobalFloat("_WI_Night",0);Shader.SetGlobalFloat("_WI_Ice",0);
        doors.Initialize();
        visibility.Initialize();
        IslandCoverage.Prepare(eye);
        Connect();
        menu=new IslandMenu(this);
        menu.Folio.Prepare();
        started=true;
        IslandArrival.Startup("prepared");
        IslandShaderWarmup.Stage();
        IslandArrival.Startup("warmed");
        Spawn();
        IslandArrival.Startup("spawned");
        if(!Testing&&!Application.isEditor&&eye.TryGetComponent<IslandOptics>(out var render)){
            // Runtime receipt for the native entry. No study flag, external
            // configuration, extra files or player-facing controls are needed.
            Debug.Log(FormattableString.Invariant($"[Witch Island] Entry feet={Feet.x:F4},{Feet.y:F4},{Feet.z:F4} yaw={yaw:F3} pitch={pitch:F3} view=first flight={flight} api={SystemInfo.graphicsDeviceType} color={QualitySettings.activeColorSpace} screen={Screen.width}x{Screen.height} mode={Screen.fullScreenMode} fov={eye.fieldOfView:F2} temporal={render.Temporal.Enabled} adaptive={render.adaptive} contact={render.contact} atmosphere={render.atmosphere} glow={render.glow}"));
        }
    }
    public void Grade(){
        QualitySettings.antiAliasing=preferences.msaa==2?4:preferences.msaa==1?2:0;
        if(eye.TryGetComponent<IslandOptics>(out var optics)){
            optics.Temporal.Enabled=preferences.msaa==3;
            optics.adaptive=preferences.adaptive;
            optics.contact=optics.atmosphere=preferences.lighting==2;
            optics.glow=preferences.lighting>=1;
            optics.enabled=preferences.lighting>0||optics.Temporal.Enabled;
        }
    }
    internal void PreviewFov(){
        // Pausing holds the camera in place. A field-of-view change still
        // needs a fresh frustum, including when returning to the defaults.
        float degrees=preferences.fov;
        if(AtPanel)return;
        if(Abs(eye.fieldOfView-degrees)<.0001f)return;
        eye.fieldOfView=degrees;
        visibility.Present(eye,true);
    }
    bool windowAway,recoverInput;
    internal bool WindowSuspended=>windowAway;
    internal bool WindowInputReady=>!windowAway&&!recoverInput;
    bool Focused=>Testing||Application.isFocused;
    bool Locked=>Testing||Cursor.lockState==CursorLockMode.Locked;
    public void CursorState(bool open){
        open|=windowAway;
        if(Testing)return;
        // The release or recenter delta can arrive one input update after
        // the lock request, even if a launcher already captured the mouse.
        if(!open)ignoreMouseDelta=true;
        Cursor.lockState=open?CursorLockMode.None:CursorLockMode.Locked;
        Cursor.visible=open;
    }
    void OnApplicationFocus(bool active){
        if(!started||Testing)return;
        WindowFocus(active);
    }
    internal void WindowFocus(bool active){
        // A lost window is not a command to pause or open a book. The
        // standalone already stops in the background. Keep ownership of
        // timeScale and listener pause with the currently visible overlay.
        bool away=!active;
        if(awaitingWindow||windowAway==away)return;
        windowAway=away;
        recoverInput=true;
        if(windowAway)menu.SuspendInput();
        CursorState(windowAway||menu.Open||AtPanel);
    }
    void RecoverInput(){
        // Synchronisation can report a held shortcut, a click used to
        // activate the window and a recenter delta in the first update.
        // Drain the gesture without resetting devices shared with Unity.
        if(!menu.Open&&!AtPanel&&!Locked)CursorState(false);
        var mouse=Mouse.current;
        if(Keyboard.current?.anyKey.isPressed==true||
           mouse!=null&&(mouse.leftButton.isPressed||mouse.rightButton.isPressed))return;
        recoverInput=false;
        menu.ResumeInput();
    }
    void OnDisable(){
        if(!started)return;
        if(!Testing){preferences.Save();CursorState(true);}
        if(menu!=null)menu.Dispose();
        Time.timeScale=1;AudioListener.pause=false;
        Shader.SetGlobalFloat("_WI_ExternalTonemap",0);
        Shader.SetGlobalFloat("_WI_Night",0);Shader.SetGlobalFloat("_WI_Ice",0);
        Shader.SetGlobalVector("_WI_Feet",new Vector4(0,-3000,0,0));
    }
    public void Spawn(){
        home=new Vector3(-.30f,-.453f,-34.8f);homeYaw=0;homePitch=.265f*Rad2Deg;
        if(Flag("inside")||Flag("hall")){home=new Vector3(-.478f,.017f,-3.562f);homeYaw=-.378f*Rad2Deg;homePitch=.014f*Rad2Deg;}
        if(Flag("lodges")){home=new Vector3(34.761f,-.306f,44.662f);homeYaw=.592f*Rad2Deg;homePitch=.082f*Rad2Deg;}
        if(Flag("overlook")){home=new Vector3(-24.23f,27.966f,-62.148f);homeYaw=.261f*Rad2Deg;homePitch=-.376f*Rad2Deg;}
        if(Flag("island")){home=new Vector3(10,742,-524);homeYaw=0;homePitch=-1.013f*Rad2Deg;}
        bool aerial=Flag("overlook")||Flag("island");
        Warp(home,homeYaw,homePitch,aerial);
    }
    public void Warp(Vector3 feet,float heading,float elevation,bool fly=false){
        flight=false;
        PlaceBody(feet,heading,elevation,fly);
    }
    void PlaceBody(Vector3 feet,float heading,float elevation,bool fly){
        if(lowClearance>0f)WellShape(0,Feet);
        if(AtPanel){station.Leave();CursorState(menu.Open);}
        menu.key.Hide();
        IslandSpace.InPipe=false;observe=0;pipeTrack=null;
        velocity=Vector3.zero;normal=Vector3.up;rate=pace=0;
        MoveBody(feet);
        if(!fly)RecoverPlacement(feet);
        yaw=face=heading;pitch=Clamp(elevation,-88,88);
        walking=jogging=swimming=false;grounded=Survey(.04f);
        if(fly)Fly(true);
        ResetLens();
        Stage(.016f,true);
    }
    void MoveBody(Vector3 location){
        body.enabled=false;
        // Prepare the destination before re-enabling collision or testing a spawn.
        IslandEscarpment.Prepare(location);
        GroundMinerals(location);
        body.transform.position=location;
        if(!IslandSpace.InPipe)body.enabled=true;
        Physics.SyncTransforms();
    }
    readonly Collider[] startContacts=new Collider[8];
    void RecoverPlacement(Vector3 at){
        Vector3 a=at+Vector3.up*Radius,b=at+Vector3.up*(Height-Radius);
        int count=Physics.OverlapCapsuleNonAlloc(a,b,Radius-.012f,startContacts,Obstacles,QueryTriggerInteraction.Ignore);
        if(count==0)return;
        // A moving platform can put its top above an authored floor point.
        // Resolve only an actual overlap below the centre of the lower cap.
        // The supporting face must be horizontal, beneath the axis, and the
        // whole standing capsule above it clear. Never move a walking body.
        if(Physics.Raycast(a,Vector3.down,out var top,Radius,Obstacles,QueryTriggerInteraction.Ignore)&&
            top.normal.y>.997f&&top.point.y>at.y+.012f&&Array.IndexOf(startContacts,top.collider,0,count)>=0){
            Vector3 lift=Vector3.up*(top.point.y+body.skinWidth-at.y);
            if(!Physics.CheckCapsule(a+lift,b+lift,Radius,Obstacles,QueryTriggerInteraction.Ignore)){
                MoveBody(at+lift);
                return;
            }
        }
        // A controller created inside a thin, double-sided triangle shell
        // can remain embedded indefinitely. Ordinary sweeps already stop at
        // its surface. Only inspect a fresh, non-flying placement and reject
        // normal skin contacts, sloping supports and airborne starts.
        if(count!=1||startContacts[0] is not MeshCollider shell||shell.convex)return;
        bool Support(Vector3 p,out RaycastHit floor)=>Physics.Raycast(p+Vector3.up*.06f,Vector3.down,
            out floor,.12f,Obstacles,QueryTriggerInteraction.Ignore)&&floor.normal.y>.997f&&floor.collider!=shell;
        if(!Support(at,out var baseHit))return;
        // A single penetration vector can refer to a recessed triangle, not
        // the nearest clear exit. Search at most one body radius over the
        // same flat floor, with a complete capsule and a clear centre line.
        float pad=Radius+body.skinWidth;
        a.y=Max(a.y,baseHit.point.y+pad+.001f);
        float best=Radius,heading=0;
        Vector3 correction=Vector3.zero;
        void Probe(float angle){
            Vector3 axis=new(Cos(angle),0,Sin(angle));
            bool Free(float d)=>!Physics.CheckCapsule(a+axis*d,b+axis*d,pad,Obstacles,QueryTriggerInteraction.Ignore);
            if(!Free(best))return;
            float lo=0,hi=best;
            while(hi-lo>.0002f){
                float mid=(lo+hi)*.5f;
                if(Free(mid))hi=mid;else lo=mid;
            }
            var delta=axis*hi;
            if(!Support(at+delta,out var foot)||foot.collider!=baseHit.collider||
                Abs(foot.point.y-baseHit.point.y)>.005f||
                Physics.CapsuleCast(a,b,.01f,axis,hi,Obstacles,QueryTriggerInteraction.Ignore))return;
            best=hi;heading=angle;correction=delta;
        }
        for(int i=0;i<8;i++)Probe(i*PI*.25f);
        if(correction==Vector3.zero)return;
        for(float arc=PI*.125f;arc>.015f;arc*=.5f){
            float centre=heading;
            Probe(centre-arc);Probe(centre+arc);
        }
        MoveBody(at+correction);
    }
    const float ProbeHeight=.342f;
    Vector3 GroundProbe=>Feet+Vector3.up*ProbeHeight;
    bool Survey(float epsilon){
        if(flight||swimming||IslandSpace.InPipe)return false;
        if(Physics.SphereCast(GroundProbe,.181f,Vector3.down,out var hit,.161f+epsilon,Obstacles,QueryTriggerInteraction.Ignore)&&hit.normal.y>.595f){
            normal=hit.normal;return true;
        }
        return false;
    }
    bool FollowLip(bool supported,float epsilon){
        // A narrow probe can report the side of a bridge edge while the
        // controller still rests on the rounded lower cap. Inspect the
        // full contact footprint and the ramp under it. A steeper edge
        // must not hide a walkable second surface within the same gap.
        float rest=ProbeHeight-Radius;
        float reach=rest+epsilon;
        int n=Physics.SphereCastNonAlloc(GroundProbe,Radius+body.skinWidth,Vector3.down,
            sideContacts,reach,Obstacles,QueryTriggerInteraction.Ignore);
        int choice=-1;
        for(int i=0;i<n;i++){
            var hit=sideContacts[i];
            if(hit.distance<=0||hit.distance>reach||hit.normal.y<=.595f)continue;
            choice=i;reach=hit.distance;
        }
        if(choice<0)return false;
        normal=sideContacts[choice].normal;
        if(!supported&&reach>rest+.0001f)
            body.Move(Vector3.down*(reach-rest+.001f));
        return true;
    }
    public void Freeze(bool enabled){
        if(enabled&&IslandSpace.InLake(Feet)&&Feet.y< -18.6f){
            var at=Feet;at.y=-18.586f;MoveBody(at);velocity.y=0;swimming=false;
        }
        ice.SetActive(enabled);
        IslandSpace.Frozen=enabled;
        // Ice is a walkable surface. Commit the seasonal material switch
        // with its collider, before this frame can move a swimmer or render.
        Shader.SetGlobalFloat("_WI_Ice",enabled?1:0);
        Physics.SyncTransforms();
    }
    public void Weather(bool dark,bool frost,bool instant){
        evening=dark;Freeze(frost);
        if(instant)night=dark?1:0;
        UpdateWeather(0);
    }
    void UpdateWeather(float dt){
        night=MoveTowards(night,evening?1:0,dt*.504f);
        Shader.SetGlobalFloat("_WI_Night",night);
    }
    internal Controls ReadKeys(){
        var k=Keyboard.current;var m=Mouse.current;
        if(k==null)return default;
        return new Controls{
            move=Vector2.ClampMagnitude(new Vector2((k.dKey.isPressed?1:0)-(k.aKey.isPressed?1:0),
                (k.wKey.isPressed?1:0)-(k.sKey.isPressed?1:0)),1),
            fast=k.shiftKey.isPressed,rise=k.spaceKey.isPressed,dive=k.ctrlKey.isPressed||k.cKey.isPressed,
            lift=k.spaceKey.wasPressedThisFrame,interact=k.eKey.wasPressedThisFrame,fly=k.fKey.wasPressedThisFrame,
            freeze=k.iKey.wasPressedThisFrame,dark=k.nKey.wasPressedThisFrame,
            change=k.mKey.wasPressedThisFrame,bath=k.rKey.wasPressedThisFrame,studio=k.tKey.wasPressedThisFrame,
            pan=m==null?Vector2.zero:m.delta.ReadValue()
        };
    }
    void Update(){
        if(!started)return;
        if(TryPlayerInput(out var keys))Advance(keys,Min(Time.deltaTime,.091f));
    }
    internal bool TryPlayerInput(out Controls keys){
        keys=default;
        if(!Focused){WindowFocus(false);return false;}
        if(awaitingWindow){awaitingWindow=false;CursorState(menu.Open||AtPanel);}
        if(windowAway)WindowFocus(true); // Polling also covers a late focus notification.
        if(recoverInput){RecoverInput();return false;}
        if(menu.Poll())return false;
        if(AtPanel){
            station.Input(Keyboard.current,Mouse.current);
            return true;
        }
        if(!Locked){
            if(Mouse.current!=null&&Mouse.current.leftButton.wasPressedThisFrame)CursorState(false);
            return false;
        }
        keys=ReadKeys();
        if(ignoreMouseDelta){
            keys.pan=Vector2.zero;ignoreMouseDelta=false;
        }
        return true;
    }
    public void Advance(Controls key,float elapsed){
        elapsed=Max(elapsed,.00001f);
        if(AtPanel)key=default;
        if(key.dark)evening=!evening;
        if(key.freeze)Freeze(!Frozen);
        UpdateWeather(elapsed);
        if(key.fly&&observe==0&&!IslandSpace.InPipe)Fly(!flight);
        bool inPipe=IslandSpace.InPipe;
        if(inPipe){biasYaw=DeltaAngle(0,biasYaw+key.pan.x*preferences.look);biasPitch=Clamp(biasPitch+key.pan.y*preferences.look,-87.89f-aimPitch,87.89f-aimPitch);}
        else{
            yaw=DeltaAngle(0,yaw+key.pan.x*preferences.look);
            pitch=Clamp(pitch+key.pan.y*preferences.look,-88,88);
        }
        if(observe!=0){
            if(key.interact||key.move.y<-.05f)leave=true;
            key.move=Vector2.zero;key.interact=key.change=key.bath=key.studio=false;
        }
        // R/T select the mouth in sight before an ordinary walking or
        // flying step. The first guided turn and W/S belong to this tick.
        // Inside, E acts on the latch that was in reach when pressed.
        if(key.bath||key.studio||inPipe&&key.interact){
            RequestPipe(key);
            inPipe=IslandSpace.InPipe;
        }
        // Keep the original 120 Hz movement bound. Split a rendered frame
        // evenly so a tiny remainder cannot amplify contact motion into speed.
        int steps=Max(1,CeilToInt(elapsed*120f-.00001f));
        float dt=elapsed/steps;
        for(int i=0;i<steps;i++){
            doors.Step(dt,Feet);
            if(!AtPanel){
                if(IslandSpace.InPipe)Feed(dt,key);
                else{
                    // Sample only the displacement resolved by the controller.
                    // Doors, platform carry and warps are outside this interval.
                    Vector3 at=Feet;
                    bool supported=grounded;
                    Walk(dt,key);
                    travelAudio.Measure(Feet-at,dt,supported,grounded,walking,flight||swimming);
                }
            }
            Mechanisms(dt);
            key.lift=false;
        }
        if(Feet.y< -95||Feet.sqrMagnitude>1320f*1320f){
            // The world boundary still levels the first-person view.
            PlaceBody(home,0,0,flight);return;
        }
        if(inPipe&&!IslandSpace.InPipe)key.interact=key.change=key.bath=key.studio=false;
        Stage(elapsed,false,key);
        if(AtPanel||menu.Open||Testing&&preferences.clean)menu.key.Hide();
        else menu.key.Place(eye,keyText,keyAnchor,keySkin,keyOwner,keyEmbedded,Head,keyLid,keyOpening);
    }
    // A flying eye can be between the hidden bow and the wall. The
    // collider is still disabled here. Sweep clear before positioning
    // the camera or making the display visible, including beside the vase.
    void ClearDisplay(){
        if(!fixtures||fixtures.trophy.activeSelf||IslandSpace.Region(Feet)!="H"||
           !(fixtures.decal is BoxCollider panel))return;
        // Extend the upright box vertically by the capsule's half-axis,
        // then use a sphere against that box in the panel's local frame.
        var tr=panel.transform;
        var extent=panel.size*.5f;
        extent.y+=(Height*.5f-Radius)/Abs(tr.lossyScale.y);
        for(int i=0;i<3;i++){
            Vector3 at=Feet;
            var p=tr.InverseTransformPoint(at+Vector3.up*(Height*.5f))-panel.center;
            var delta=tr.TransformVector(p-Vector3.Max(-extent,Vector3.Min(p,extent)));
            float distance=delta.magnitude;
            // The permanent wall keeps the axis outside the box.
            if(distance>=Radius||distance<.00001f)break;
            body.Move(delta*((Radius+body.skinWidth)/distance-1));
            if((Feet-at).sqrMagnitude<1e-10f)break;
        }
    }
    void Stage(float dt,bool fresh,Controls key=default){
        if(key.change&&observe==0&&!IslandSpace.InPipe)ClearDisplay();
        Vector3 feet=Feet;
        var angle=Quaternion.Euler(0,face,0);
        travelAudio.Commit(dt,feet,angle*Vector3.forward,normal,grounded,
            flight||swimming||IslandSpace.InPipe||observe!=0||AtPanel,fresh);
        bool usingDesk=AtPanel;
        if(usingDesk)station.Pose(dt);else Lens(dt);
        Appliances(dt);
        keyText=null;keyLid=-1;keyOpening=null;
        if(!fresh&&!usingDesk){
            bool outside=observe==0;
            Interact(key);
            // An inspection changes the view after picking.
            // Commit its first-person pose before culling or animation,
            // without advancing the path or clock a second time.
            if(outside&&observe!=0){
                walking=jogging=false;
                Lens(0);
            }
        }
        visibility.Present(eye,fresh);
        if(station)station.Display(dt);
        // The renderers also use the controller position for proximity
        // and temporal guards. It no longer projects a visible body shadow.
        Shader.SetGlobalVector("_WI_Feet",new Vector4(feet.x,feet.y,feet.z,0));
        ears.SetPositionAndRotation(Head,Quaternion.Euler(0,yaw,0));
        doors.Light(night);
        Sound();
    }
    void Interact(Controls key){
        doors.ClearFocus();
        if(fixtures)fixtures.ClearFocus();
        if(IslandSpace.InPipe){
            PipePrompt();
            if(AtLatch()&&Cap(Remote).target<.5f)MouthKey(Remote,false);
            return;
        }
        int point=Inspection();
        if(observe==0&&point!=0&&key.interact)Inspect(point);
        if(observe!=0){
            Prompt=observe==1?"树洞    鼠标观察    E 或 S 返回":"保管库低窗    鼠标观察    E 或 S 返回";
            return;
        }
        if(point!=0){
            Prompt=point==1?"E   探看树洞":"E   透过低窗观察";
            MarkKey(point==1?Tree+new Vector3(1.39f,.736f,0):Gate+new Vector3(0,.986f,.325f),.16f);
            return;
        }
        int side=Entrance();
        if(side>=0){
            // E belongs to this mouth even when the open leaf and its latch
            // have swung completely clear of the normal interaction ray.
            if(key.interact){
                var cap=Cap(side);
                doors.Toggle(cap);
                Prompt=cap.opening;
            }else Prompt=side==2?"R  淋浴房    T  画室   ·   E  关门":"R  沿滑槽飞行   ·   E  关闭";
            MouthKey(side,!key.interact);
            if(key.change&&fixtures)fixtures.Change(IslandSpace.Region(Feet));
            return;
        }
        if(key.change&&IslandSpace.Region(Feet)=="B"){
            // Underkeep/Cells is rotated 90 degrees around Y. The lock
            // switch also reaches the central passage, never the stairway.
            Vector3 p=Feet;
            if(Abs(p.z+10.655f)<9.36f&&p.x>=-21.475f&&p.x<1.261f)doors.ChangeLocks();
        }
        string hint=doors.Prompt(Head,Direction,out float score);
        bool engaged=false;
        Signal(key.change,key.interact,ref hint,ref score,ref engaged);
        if(!engaged&&key.interact&&doors.Highlight!=null){
            doors.Use();
            hint=doors.Status();
        }
        if(!engaged&&doors.Highlight!=null)DoorKey(doors.Highlight);
        Prompt=hint;
    }
    public void Carry(Vector3 delta,float angle){
        if(delta.sqrMagnitude>1e-15f){
            if(!flight&&InWell(Feet)&&Feet.y> -2.37f&&delta.y>0f)StandInWell(Feet+delta);
            else MoveBody(Feet+delta);
        }
        if(Abs(angle)>.00001f){yaw+=angle;face+=angle;}
    }
    const float WallRadius=Radius-.001f;
    readonly RaycastHit[] sideContacts=new RaycastHit[8];
    Vector3 Wall(Vector3 start,Vector3 dir,float distance)=>Wall(start,dir,distance,out _);
    Vector3 Wall(Vector3 start,Vector3 dir,float distance,out float contact){
        // Probe above the controller's step allowance. A curb, a ramp or a
        // receding contact is not a wall, even if it was the closest hit.
        int count=Physics.CapsuleCastNonAlloc(start+Vector3.up*.452f,start+Vector3.up*1.25f,WallRadius,
            dir,sideContacts,distance,Obstacles,QueryTriggerInteraction.Ignore);
        Vector3 wall=Vector3.zero;
        for(int i=0;i<count;i++){
            var hit=sideContacts[i];
            if(hit.distance<=0||hit.distance>distance||Abs(hit.normal.y)>=.12f||Vector3.Dot(dir,hit.normal)>=-.0001f)continue;
            wall=new Vector3(hit.normal.x,0,hit.normal.z).normalized;distance=hit.distance;
        }
        contact=distance;
        return wall;
    }
    Vector3 ContactWall(Vector3 start,ref Vector3 step,out bool stopped){
        // Use the full height here, including the lower cap that meets a
        // low, unwalkable plinth. A nearly square hit stops instead of
        // sliding along a cylinder facet. The controller remains in charge
        // of actual clearance, ceilings and any second face of a corner.
        stopped=false;
        Vector3 plan=new(step.x,0,step.z);
        float travel=plan.magnitude;
        if(travel<.000001f)return Vector3.zero;
        Vector3 dir=plan/travel;
        float padding=Radius+body.skinWidth-WallRadius;
        int count=Physics.CapsuleCastNonAlloc(start+Vector3.up*Radius,start+Vector3.up*(Height-Radius),
            WallRadius,dir,sideContacts,travel+padding+.001f,Obstacles,QueryTriggerInteraction.Ignore);
        Vector3 wall=Vector3.zero;
        float nearest=travel;
        float left=float.PositiveInfinity,right=float.PositiveInfinity;
        for(int i=0;i<count;i++){
            var hit=sideContacts[i];
            // At an initial overlap PhysX returns a zero-length sweep and
            // an artificial -dir normal, even for an embedded floor. Let
            // the controller resolve it instead of blocking every direction.
            if(hit.distance<=0)continue;
            if(hit.normal.y<-.12f||hit.normal.y>=.595f)continue;
            if(hit.normal.y>0&&hit.point.y<=start.y+body.stepOffset)continue;
            float incidence=-Vector3.Dot(dir,hit.normal);
            if(incidence<.08f)continue;
            float distance=hit.distance-padding/incidence;
            // At the seam of a closed double door the two pulls can meet
            // the cap together. Sliding along just one normal drives the
            // visitor into the other pull. Preserve the signed distance so
            // an actual stagger still selects the nearer face.
            if(Abs(hit.normal.y)<.12f){
                float side=dir.z*hit.normal.x-dir.x*hit.normal.z;
                if(side>.08f)left=Min(left,distance);
                if(side<-.08f)right=Min(right,distance);
            }
            distance=Max(0,distance);
            if(distance>nearest)continue;
            nearest=distance;
            wall=new Vector3(hit.normal.x,0,hit.normal.z).normalized;
        }
        bool opposed=Min(left,right)<=nearest&&Abs(left-right)<=Radius-WallRadius;
        if(Vector3.Dot(dir,wall)<=-Cos(15f*Deg2Rad)||opposed){
            stopped=true;
            step.x=dir.x*nearest;step.z=dir.z*nearest;
        }
        return wall;
    }
    Vector3 FlightTravel(Vector3 start,Vector3 step,float dt){
        // Floating movement preserves thrust, including its deceleration
        // on reversal. Only the actual path bends or stops at a contact.
        // Let the controller enforce clearance on any subsequent faces.
        float travel=step.magnitude;
        if(travel<.000001f)return step;
        Vector3 dir=step/travel,wall=Vector3.zero;
        float margin=Radius+body.skinWidth-WallRadius;
        float nearest=travel;
        int hits=Physics.CapsuleCastNonAlloc(start+Vector3.up*Radius,start+Vector3.up*(ContactHeight-Radius),
            WallRadius,dir,sideContacts,travel+margin/.05f,Obstacles,QueryTriggerInteraction.Ignore);
        for(int i=0;i<hits;i++){
            var hit=sideContacts[i];
            // The artificial -dir normal of an initial overlap is not a
            // surface. Let the controller depenetrate before using a plane.
            if(hit.distance<=0)continue;
            float approach=-Vector3.Dot(dir,hit.normal);
            if(approach<.05f)continue;
            float distance=Max(0,hit.distance-margin/approach);
            if(distance>=nearest)continue;
            nearest=distance;wall=hit.normal;
        }
        if(wall==Vector3.zero)return step;
        Vector3 portion=dir*nearest;
        // Godot's floating slide angle includes its .01 rad tolerance.
        if(-Vector3.Dot(dir,wall)>Cos(15*Deg2Rad+.01f))return portion;
        // The first glancing contact spends the margin on a normal
        // recovery. The rest of its travel continues along the tangent,
        // so pressing into a wall obliquely does not repeatedly brake.
        var tangent=Vector3.ProjectOnPlane(dir,wall);
        float rest=travel-nearest,recovery=Min(rest,dt*RecoveryRate);
        float span=tangent.magnitude;
        tangent/=span;
        float glide=rest-recovery+span*recovery;
        // A single sweep can report both sides of a narrow recess. Full
        // sliding speed along one face would drive the body into the other
        // and then back again. If the deflections really oppose each other,
        // clip this glide to the second contact plane. Leave an open edge
        // or a direction leading out of the recess to the normal solver.
        Vector3 across=Vector3.ProjectOnPlane(wall,dir);
        for(int i=0;i<hits;i++){
            var hit=sideContacts[i];
            if(hit.distance<=0)continue;
            float approach=-Vector3.Dot(dir,hit.normal);
            if(approach<.05f)continue;
            Vector3 other=hit.normal+dir*approach;
            float pair=Vector3.Dot(across,other);
            if(pair>=0||pair*pair<.995f*across.sqrMagnitude*other.sqrMagnitude)continue;
            float closing=-Vector3.Dot(tangent,hit.normal);
            if(closing<.05f)continue;
            float clear=(hit.distance-nearest)*approach-margin;
            glide=Min(glide,Max(0,clear/closing));
        }
        return portion+tangent*glide;
    }
    float TurnToward(Vector3 dir,float dt){
        float target=Atan2(dir.x,dir.z)*Rad2Deg,gap=DeltaAngle(face,target);
        // Exactly behind keeps the current turn direction. At rest the
        // reference takes positive map yaw, negative in this coordinate frame.
        if(Abs(gap)>180f-.00001f*Rad2Deg)gap=rate>0?180:-180;
        float desired=Clamp(27*gap+1.35f*Rad2Deg*Sign(gap),-848f,848f);
        rate=MoveTowards(rate,desired,dt*318*Rad2Deg);
        if(Abs(gap)<.001f||rate*gap>0&&Abs(rate*dt)>=Abs(gap)){face=target;rate=0;return 0;}
        face=DeltaAngle(0,face+rate*dt);
        return Abs(DeltaAngle(face,target))*Deg2Rad;
    }
    Vector3 RampClearance(Vector3 start,Vector3 step,float allowance){
        // Where the ramp runs underneath an inclined panel, treating the
        // two contacts separately can reverse the next uphill stride. Test
        // the crown's step-up sweep and take just the sideways component
        // needed to follow both surfaces. The body's own sweep still tests
        // every wall, including a blocked side or a flat, low ceiling.
        Vector3 across=Vector3.Cross(normal,Vector3.up).normalized;
        Vector3 plan=new(step.x,0,step.z);
        float rise=-Vector3.Dot(plan,normal)/normal.y;
        if(rise<=.00001f)return step;
        const float below=.116f;
        float lift=below+allowance+rise;
        Vector3 centre=start+plan+Vector3.up*(Height-Radius-below);
        if(!Physics.SphereCast(centre,Radius+body.skinWidth+.004f,Vector3.up,out var roof,
            lift,Obstacles,QueryTriggerInteraction.Ignore)||roof.normal.y>=-.01f)return step;
        float side=Vector3.Dot(roof.normal,across);
        if(Abs(side)<.54f)return step;
        float drift=-(lift-roof.distance)*roof.normal.y/side;
        float limit=.74f*plan.magnitude;
        return step+across*Clamp(drift,-limit,limit);
    }
    // Reference units, independent of the presentation or substep rate.
    // The original 120 Hz body has 2 mm recovery and a 1.25 grade gain
    // ceiling. Slow upstrokes also lose their normal component on contact.
    const float RecoveryRate=.002f*120,MaxGradeGain=1.25f;
    internal float SupportY=>normal.y;
    internal static float RampStride(float speed,float cosine,bool uphill){
        cosine=Clamp01(cosine);
        const float gain=1f;
        float budget=cosine*gain;
        if(uphill){
            // Blend the two projections as the normal speed exceeds the
            // contact margin. The 10% knee is fitted to the clear grades,
            // so a change from walk to run never causes a hard speed jump.
            float into=speed*gain*Sqrt(Max(0,1-cosine*cosine));
            float threshold=RecoveryRate*MaxGradeGain,blend=threshold*.1f;
            budget*=Lerp(cosine,1,1-blend/(blend+Max(0,into-threshold)));
        }
        return speed*Min(1,budget);
    }
    // Move already projects the swimming stroke onto the submerged bank.
    // Feeding the shorter XZ displacement back into the next substep applies
    // that projection repeatedly (and brakes harder at higher frame rates).
    // Keep the approach speed only for a verified uphill slide along the bed.
    // Never move the body a second time, lift it or override a blocking wall.
    bool BankStroke(Vector3 actual){
        if(actual.y<=0f)return false;
        Vector3 stroke=new(velocity.x,0,velocity.z);
        if(stroke.sqrMagnitude<.0001f)return false;
        if(!Physics.SphereCast(GroundProbe,Radius,Vector3.down,out var hit,
                ProbeHeight-Radius+.018f,Obstacles,QueryTriggerInteraction.Ignore)
            ||hit.normal.y<Cos(body.slopeLimit*Deg2Rad)||Vector3.Dot(stroke,hit.normal)>=0f)return false;
        Vector3 along=Vector3.ProjectOnPlane(stroke,hit.normal);
        return (actual-along).sqrMagnitude<.0225f*along.sqrMagnitude;
    }
    void Walk(float dt,Controls k){
        if(lowClearance>0f)StandInWell(Feet);
        Vector3 start=Feet;
        // Include pre-move steering casts, flight, swimming and landing probes.
        IslandEscarpment.Prepare(start);
        GroundMinerals(start);
        bool floor=grounded;
        float wet=flight?-100:IslandSpace.Water(start)-start.y;
        swimming=wet>.43f&&!flight;
        bool move=k.move.sqrMagnitude>.01f;
        walking=move&&!swimming&&!flight&&observe==0;
        jogging=walking&&k.fast;
        Vector3 wish=Quaternion.Euler(0,yaw,0)*new Vector3(k.move.x,0,k.move.y);
        if(flight||observe!=0)rate=0;
        else TurnToward(Quaternion.Euler(0,yaw,0)*Vector3.forward,dt);
        if(flight){
            Vector3 planar=Quaternion.Euler(-pitch,yaw,0)*new Vector3(k.move.x,0,k.move.y);
            planar.y+=(k.rise?1:0)-(k.dive?1:0);
            velocity=Vector3.MoveTowards(velocity,Vector3.ClampMagnitude(planar,1)*(k.fast?8.9f:4.05f),dt*32);
        }else{
            float speed=travelAudio.Pace(jogging);
            Vector3 v=new Vector3(velocity.x,0,velocity.z);
            if(swimming)v=Vector3.MoveTowards(v,wish*(k.fast?3.82f:2.19f),dt*12);
            else v=Vector3.MoveTowards(v,wish*speed,dt*(floor?16:10));
            pace=v.magnitude;
            velocity.x=v.x;velocity.z=v.z;
            // Ground adhesion belongs to the sweep below. Do not carry
            // that downward probe into free fall when ice or a ledge ends.
            velocity.y=floor?0:Max(-30,velocity.y-dt*9.81f);
            if(swimming){
                velocity.y=Lerp(velocity.y,Clamp((wet-1.078f)*12,-3.43f,5.26f),1-Exp(-dt*13.31f));
                if(wet>.65f&&!floor&&(body.collisionFlags&CollisionFlags.Below)==0&&k.lift)velocity.y=3.77f;
            }
        }
        Vector3 step=velocity*dt;
        bool walkingSurface=floor&&!flight&&!swimming;
        bool sill=start.y>-.67f&&start.y<.38f&&IslandFooting.OnSill(start);
        bool steep=walkingSurface&&!sill&&normal.y>.595f&&normal.y<.75f;
        bool ramp=steep||walkingSurface&&!sill&&normal.y>.595f&&normal.y<.96f&&travelAudio.StairAt(start)!=null;
        if(walkingSurface)step.y=-dt*.53f;
        float gradeScale=1f;
        if(walkingSurface&&normal.y>.595f&&normal.y<.997f){
            float rise=-(step.x*normal.x+step.z*normal.z)/normal.y;
            // On an open flight, first person budgets a stride along the
            // incline in both directions. Slow uphill steps project again
            // onto the surface. Preserve the heading of a diagonal input.
            float run=step.x*step.x+step.z*step.z;
            if(run>1e-13f&&pace>.00001f){
                float cosine=Sqrt(run/(run+rise*rise));
                float scale=ramp?RampStride(pace,cosine,rise>0)/pace:cosine;
                // The original solver recovers a contact margin while
                // running downhill against a handrail. Reproduce that
                // measured stride only for a parallel, touching surface.
                if(ramp&&walking&&rise<0){
                    Vector3 across=Vector3.Cross(normal,Vector3.up).normalized;
                    float near=Radius+body.skinWidth-WallRadius+.008f;
                    if(Abs(Vector3.Dot(velocity,across))<pace*.12f&&
                      (Wall(start,across,near)!=Vector3.zero||Wall(start,-across,near)!=Vector3.zero)){
                        scale=Min(1.12f,scale*Min(MaxGradeGain,1+RecoveryRate/pace));
                    }
                }
                gradeScale=scale;rise*=scale;
            }
            // The controller steps up automatically. A positive Y request
            // competes with that step and repeatedly clips running speed
            // on the ramp; only descent needs an explicit height change.
            step.y=Min(0,rise)-dt*.49f;
        }
        if(walkingSurface&&walking&&!sill&&!steep)
            gradeScale=travelAudio.FirstRiser(start,step,Radius,gradeScale);
        step.x*=gradeScale;step.z*=gradeScale;
        float limit=sill?53:48;
        if(Abs(body.slopeLimit-limit)>.1f)body.slopeLimit=limit;
        // A steep flight under a low hatch has just 62 mm of headroom.
        // Gentler flights need to clear the lip where they meet a flat
        // landing (37 mm in the gallery, including skin). Keep their lift
        // inside the walkable arc of the lower cap, as for door sills and
        // turntable joints. This leaves the raised laboratory barriers intact.
        float off=flight||swimming?0:steep?.028f:Radius*(1-Cos(limit*Deg2Rad))-body.skinWidth;
        // A flat landing can meet the ramp exactly, but the controller
        // tests its edge ahead of the theoretical point of tangency. Allow
        // up to half a radius only on a verified flight, while approaching
        // a horizontal top within one radius of the current foot.
        if(ramp&&!steep&&step.x*normal.x+step.z*normal.z<-.000001f){
            const float crest=Radius*.5f;
            Vector3 ahead=start+new Vector3(step.x,0,step.z).normalized*Radius;
            if(Physics.Raycast(ahead+Vector3.up*crest,Vector3.down,out var top,crest,
                    Obstacles,QueryTriggerInteraction.Ignore)&&top.normal.y>.997f)off=crest;
        }
        if(Abs(body.stepOffset-off)>.001f)body.stepOffset=off;
        if(steep)step=RampClearance(start,step,off);
        if(flight)step=FlightTravel(start,step,dt);
        bool stopped=false;
        var wall=walkingSurface?ContactWall(start,ref step,out stopped):Vector3.zero;
        var hits=body.Move(step);
        bool supported=(hits&CollisionFlags.Below)!=0;
        if(floor&&!flight&&!swimming&&!supported&&Physics.SphereCast(GroundProbe,.181f,Vector3.down,out var gap,.479f,Obstacles,QueryTriggerInteraction.Ignore)
            &&gap.normal.y>.62f&&gap.distance>.17f) supported=(body.Move(Vector3.down*Min(.32f,gap.distance-.15f))&CollisionFlags.Below)!=0;
        bool probed=Survey(.026f);
        if(!probed&&walkingSurface)probed=FollowLip(supported,.026f);
        grounded=!flight&&!swimming&&(probed||supported);
        if(!probed)normal=Vector3.up;
        Vector3 actual=(Feet-start)/dt;
        if(!flight){
            if(grounded||(swimming&&supported&&velocity.y<0))velocity.y=0;
            else if((hits&CollisionFlags.Above)!=0&&velocity.y>0)velocity.y=0;
            if(stopped){
                velocity.x=velocity.z=pace=0;
            }else if((hits&CollisionFlags.Sides)!=0){
                // At a glancing first-person contact, preserve the tangent
                // component of the *input*. Reusing the shorter displacement
                // of an obstructed step as next-frame input repeatedly brakes
                // the player around a post, particularly coming down a ramp.
                if(walkingSurface&&pace>.001f){
                    Vector3 intended=new(velocity.x,0,velocity.z);
                    // A nearly parallel rail can fall inside the skin before
                    // a forward cast reaches it. In that case the controller
                    // may spend this whole substep pushing sideways. Confirm
                    // a touching face transverse to the stride, and keep
                    // its tangent through a stop or an uphill transition.
                    if(wall==Vector3.zero&&Vector3.Dot(actual,intended)<pace*pace*.94f){
                        Vector3 across=Vector3.Cross(intended,Vector3.up).normalized;
                        float near=Radius+body.skinWidth-WallRadius+.002f;
                        var side=Wall(start,across,near);
                        if(side==Vector3.zero)side=Wall(start,-across,near);
                        float into=-Vector3.Dot(side,intended);
                        if(into>=-.001f&&into<pace*.16f)wall=side;
                    }
                    if(wall!=Vector3.zero){
                        var slide=Vector3.ProjectOnPlane(intended,wall);
                        float advance=Vector3.Dot(slide,actual);
                        if(advance>0||(advance>-.001f&&Vector3.Dot(wall,actual)>.01f))actual=slide;
                    }
                }
                if(swimming&&move&&velocity.y<=0f&&BankStroke(actual))return;
                velocity.x=actual.x;velocity.z=actual.z;
                pace=Min(pace,new Vector2(actual.x,actual.z).magnitude);
            }
        }
    }
}
