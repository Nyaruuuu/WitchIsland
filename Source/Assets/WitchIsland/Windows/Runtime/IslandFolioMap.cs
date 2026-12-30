using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;
using Cue=FolioSound.Cue;
using Object=UnityEngine.Object;

public sealed partial class IslandFolio {
#pragma warning disable 0649
    [Serializable] internal sealed class Atlas{public Sheet[] pages;}
    [Serializable] internal sealed class Sheet {
        public string title;
        public PlateMap[] plans;
        public PlaceMark[] places;
        public PlateMap Plan(string name){
            foreach(var p in plans)if(p.key==name)return p;
            return null;
        }
    }
    [Serializable] internal sealed class PlateMap {
        public string key;
        public float left,top,scale,west,north,width,depth;
        public Vector2 Pin(float east,float z)=>new(left+(east-west)*scale,top+(north-z)*scale);
        public bool Covers(Vector3 p)=>p.x>=west&&p.x<=west+width&&p.z<=north&&p.z>=north-depth;
    }
    [Serializable] internal sealed class PlaceMark{
        public string name,id,plan;
        public float x,y,z,yaw,lx,ly;
        public Vector3 Position=>new(x,y,z);
    }
#pragma warning restore 0649
    sealed class PinLabel {
        internal CanvasGroup anchor;
        internal RawImage wash,tip,leader,knee;
        internal Text name;
        internal IslandFolioTarget tipTarget;
    }
    static readonly Color SelectedPlace=Hex("FFE4E6");
    Atlas atlas;
    RawImage planInk;
    readonly List<PinLabel> pins=new();
    Text mapName,here,chosenPlace;
    RawImage hereArrow;
    CanvasGroup inks,needle;
    RawImage arrow;
    int spot;
    string localPlan;
    bool displaced;
    PlaceMark arrival;
    internal PlaceMark Location=>CurrentMap.places[spot];
    internal Sheet CurrentMap=>atlas.pages[chosen[Maps]];
    internal int Spot=>spot;
    internal Atlas Directory=>atlas;
    internal bool Marker=>needle.gameObject.activeSelf;
    internal Vector2 MarkerXY=>new(Rt(needle).anchoredPosition.x,-Rt(needle).anchoredPosition.y);
    internal float NeedleAngle=>-Rt(arrow).localEulerAngles.z;
    internal string LocalPlan=>localPlan;
    // Never infer a floor just from an overhead overlap. From the court
    // down there can be a tabletop, a chain path and a separate foundation.
    internal static string Locate(Vector3 p){
        string zone=IslandSpace.Place(p);
        float x=p.x,y=p.y,z=p.z;
        if(IslandSpace.InPipeAt(p)){
            if(y< -1.6f)return "Prison";
            return x> -38?"Upper":"Ground";
        }
        if(IslandSpace.InCabin(p)||x>25&&x<59&&z>51.25f&&z<60.6f&&y>=.1f&&y<4.65f)return "Lodges";
        if(IslandSpace.Underground(p)){
            if(z>51.1f&&y> -12.56f)return "Landing";
            if(IslandSpace.InVault(p))return y< -30.05f?"Drive":"Vault";
            if(IslandSpace.InDrum(p)||IslandSpace.InWaterway(p)||z<17.12f&&x>27.94f&&x<55.96f)return "Vault";
            if(z>=1&&z<56.99f&&x>0&&x<86.025f)return "Frost";
        }
        if(zone=="porch")return "Gardens";
        string region=IslandSpace.Region(p);
        if(IslandSpace.LowerStair(p))return y< -2.88f?"Prison":"Ground";
        if(region=="B"&&x> -55&&x<3&&z> -24&&z<29&&y< -1.21f)return "Prison";
        if((region=="U"||zone=="G"&&y>=5.8f||zone=="H"&&y>3.23f)&&x<26&&z> -29&&z<26)return "Upper";
        if(region!="X"&&region!="Y"&&region!="B"&&x> -55&&x<61&&z> -22&&z<31)return "Ground";
        return y<54&&x> -65&&x<131&&z> -76&&z<84?"Gardens":"Isle";
    }
    void BuildMap(Transform p){
        atlas=JsonUtility.FromJson<Atlas>(Resources.Load<TextAsset>("Folio/Atlas").text);
        inks=Panel(p,"Etching");
        var cuts=inks.transform;
        planInk=Print(cuts,"Diamond",960,540,1,1);
        var marks=Panel(cuts,"Leaders");
        var labels=Panel(cuts,"Place names");
        int capacity=0;
        foreach(var page in atlas.pages)capacity=Max(capacity,page.places.Length);
        for(int i=0;i<capacity;i++){
            int number=i;
            var marker=new PinLabel();
            pins.Add(marker);
            marker.leader=Print(marks.transform,"Lead",0,0,6,2,With(Ink,.54f));
            marker.knee=Print(marks.transform,"Lead",0,0,6,2,With(Ink,.54f));
            marker.tip=Print(marks.transform,"Diamond",0,0,13,13,Ink);
            marker.tipTarget=Hit(marks.transform,"Pin."+i,0,0,37,37,()=>Visit(number),()=>SelectSpot(number));
            marker.anchor=Panel(labels.transform,"Spot",0,0,234,59);
            var parent=marker.anchor.transform;
            marker.wash=Print(parent,"Legend",117,33,231,79,Coal);
            marker.name=Type(parent,"",117,29,253,65,38,Chalk);
            var edge=marker.name.gameObject.AddComponent<UnityEngine.UI.Outline>();
            edge.effectColor=new Color(.092f,.046f,.054f,.89f);
            edge.effectDistance=new Vector2(1.65f,-1.9f);
            edge.useGraphicAlpha=true;
            Hit(parent,"Spot."+i,117,29,234,57,()=>Visit(number),()=>SelectSpot(number));
        }
        needle=Panel(cuts,"You",0,0,90,90);
        Print(needle.transform,"Heading",45,45,62,62,Chalk);
        Print(needle.transform,"Heading",45,45,58,58,Blood);
        arrow=Print(needle.transform,"PlayerMark",45,45,47,47,Blood);
        Print(arrow.transform,"PlayerMark",23.5f,24.5f,30,30,Chalk);
        // One plan across the gutter. Place names are the destinations;
        // the short heading identifies the floor after a physical page turn.
        mapName=Type(p,"",481,65,762,95,53,Ink);
        here=Type(p,"",1475,67,643,87,38,Ink);
        hereArrow=Print(p,"PlayerMark",1243,68,44,44,Blood);
        Hit(p,"Here",1439,67,718,88,RecenterMap,()=>here.color=Blood,()=>here.color=Ink);
        chosenPlace=Type(p,"",480,143,596,71,35,Blood);
        Show(chosenPlace,false);
    }
    int LocalIndex(){
        // The observed room and its available drawing are independent.
        // For rooms without a dedicated plate use the smallest overview
        // covering the actual X/Z. Never snap to a nearby destination.
        int overview=0;
        for(int i=0;i<atlas.pages.Length;i++){
            var page=atlas.pages[i];
            if(page.Plan(localPlan)!=null)return i;
            if(page.Plan("Gardens")?.Covers(game.Feet)==true)overview=i;
        }
        return overview;
    }
    void RecenterMap(){
        int home=LocalIndex();
        if(home!=Current)PickLeaf(home);
        else {ShowSheet();Sfx.Play(Cue.Select);}
    }
    void OpenMap(){
        localPlan=Locate(game.Feet);
        // The first spread is always the island. Only "Here" recentres.
        ShowSheet();
    }
    static string PlayerRoom(string current,Vector3 feet){
        string place=IslandSpace.Place(feet);
        // Distinguish the corridors joined in a single exploration sector.
        // These bounds follow the wall runs on the respective floor plates.
        if(current=="Ground"){
            if(feet.z>5.45f&&feet.z<9.26f&&feet.x> -38.55f&&feet.x< -17.82f)return "北廊";
            if(place=="P"&&feet.z< -15.08f&&feet.x> -39.28f)return "南廊";
        }
        if(current=="Upper"){
            if(place=="G")return feet.z>0?"北阳台":"南阳台";
            if(place=="U"){
                if(feet.z>11.49f)return feet.x< -50.17f?"西侧休憩区":"北侧长廊";
                if(feet.x>7.08f&&feet.z< -3.83f)return "书廊";
                if(feet.x< -38.58f&&feet.z<0)return "西侧长廊";
            }
        }
        if(current=="Landing")return "电梯上站";
        if(current=="Drive")return "传动层";
        if(current=="Frost"){
            if(place=="shaft")return "电梯下站";
            if(IslandSpace.IceHall(feet))return feet.x<27.94f?"西侧冷库":"东侧冷库";
        }
        if(place=="porch")return "玄关前廊";
        if(current=="Isle"&&place=="open"&&!IslandSpace.InLake(feet))return "荆棘环岛";
        return IslandMenu.Name(place,feet);
    }
    // Printed size follows the width of the room, not the number of
    // markers on the floor. Hit boxes use the same ink metrics.
    static int LetterSize(PlaceMark loc)=>loc.id switch {
        "Ground.ward" or "Ground.sundry" or "Ground.powder" or "Ground.salon"
        or "Ground.stair"=>31,
        "Ground.foyer" or "Ground.bath"=>34,
        _=>38
    };
    static float CaptionWidth(PlaceMark loc)=>loc.name.Length*LetterSize(loc)+12;
    static readonly float[] CaptionShifts={-54,54,-78,78,-93,93,-112,112,-134,134};
    void ShowSheet(){
        Show(chosenPlace,false);
        var model=CurrentMap;
        var drawing=model.plans[0];
        // Scaling belongs to the drawing, independent of page order.
        float factor=drawing.key switch{"Isle"=>1.29f,"Gardens"=>1.24f,"Ground"=>1.132f,_=>1.25f};
        Scale(inks,factor,factor);
        const float center=664;
        Place(inks,960,center);
        var feet=game.Feet;
        var plan=model.Plan(localPlan);
        if(drawing.key=="Isle"||drawing.key=="Gardens"&&localPlan!="Isle"&&drawing.Covers(feet))plan=drawing;
        mapName.text=model.title;
        string room=PlayerRoom(localPlan,feet),at=room;
        // A nearby destination on the other side of a wall cannot name
        // this room. Player location is independent of the clickable list.
        float closest=32f;
        foreach(var panel in atlas.pages)foreach(var site in panel.places){
            if(site.plan!=localPlan)continue;
            float d=(site.Position-feet).sqrMagnitude;
            if(d>=closest||PlayerRoom(localPlan,site.Position)!=room)continue;
            closest=d;at=site.name;
        }
        Turn(hereArrow,-game.Heading);
        displaced=false;
        Vector2 player=new(-500,-500);
        if(plan!=null){
            player=plan.Pin(feet.x,feet.z);
            if(!plan.Covers(feet)){
                player=new Vector2(Clamp(player.x,plan.left,plan.left+plan.width*plan.scale),
                  Clamp(player.y,plan.top,plan.top+plan.depth*plan.scale));
                displaced=true;
            }
            Place(needle,player.x,player.y);
            Turn(arrow,-game.Heading);
        }
        Show(needle,plan!=null);
        here.text=displaced?"当前位置　在图外":"当前位置　"+at;
        Place(hereArrow,1456-Min(307,here.text.Length*18.85f)-22,68);
        float width=drawing.scale*drawing.width,height=drawing.scale*drawing.depth;
        planInk.texture=Plate("Plan"+drawing.key);
        Place(planInk,drawing.left+width*.5f,drawing.top+height*.5f);
        Rt(planInk).sizeDelta=new Vector2(width,height);
        int nearest=0;float merit=float.MaxValue;
        for(int i=0;i<pins.Count;i++){
            var r=pins[i];bool active=i<model.places.Length;
            Show(r.anchor,active);Show(r.leader,false);Show(r.knee,false);Show(r.tip,false);Show(r.tipTarget,false);
            if(!active)continue;
            var loc=model.places[i];
            float d=(loc.Position-feet).sqrMagnitude;
            if(loc.plan==localPlan&&d<merit){nearest=i;merit=d;}
            var pt=model.Plan(loc.plan).Pin(loc.x,loc.z);
            r.name.fontSize=LetterSize(loc);
            float w=CaptionWidth(loc);
            float x=loc.lx,y=loc.ly;
            bool Hits(float yy)=>Abs(x-player.x)<w*.5f+29&&Abs(yy-player.y)<49;
            if(Hits(y)){
                // Shift a label alone if the player's arrow would cover it.
                // The player's arrow and destination always stay in survey space.
                float best=float.PositiveInfinity,alternate=y;
                foreach(float delta in CaptionShifts){
                    float py=y+delta;
                    float baseline=center+(py-540)*factor;
                    if(baseline<132||baseline>1046||Hits(py))continue;
                    float hit=Abs(delta);
                    for(int m=0;m<model.places.Length;m++)if(m!=i){
                        var q=model.places[m];
                        var other=m<i?Rt(pins[m].anchor).anchoredPosition:new Vector2(q.lx,-q.ly);
                        if(Abs(-other.y-py)<52&&Abs(other.x-x)<(CaptionWidth(q)+9+w)/2)hit+=260;
                    }
                    if(hit<best){best=hit;alternate=py;}
                }
                y=alternate;
            }
            Place(r.anchor,x,y);
            r.name.text=loc.name;
            Rt(r.anchor.transform.GetComponentInChildren<IslandFolioTarget>(true)).sizeDelta=new Vector2(w+4,49);
            Rt(r.wash).sizeDelta=new Vector2((w+7)*1.21f,2.08f*r.name.fontSize);
            // Only outdoor names set outside the contour need a pointer.
            if(drawing.key is not ("Isle" or "Gardens"))continue;
            bool leader=Abs(pt.x-x)>w*.5f+18||Abs(pt.y-y)>40;
            if(!leader)continue;
            int side=pt.x>x?1:-1;
            bool along=Abs(pt.x-x)>w*.5f+5;
            var end=along?new Vector2(x+side*(w*.5f-1),y):new Vector2(x,y+Sign(pt.y-y)*17);
            var join=along?end+Vector2.right*side*Min(58,Abs(pt.x-end.x)*.29f):end;
            Line(Rt(r.leader),pt,join,4.6f);
            Show(r.leader,true);
            if(along){Line(Rt(r.knee),join,end,4.6f);Show(r.knee,true);}
            Place(r.tip,pt.x,pt.y);Place(r.tipTarget,pt.x,pt.y);
            Show(r.tip,true);Show(r.tipTarget,true);
        }
        spot=nearest;RefreshSelection();
    }
    void RefreshSelection(){
        for(int i=0;i<CurrentMap.places.Length;i++){
            var p=pins[i];bool on=i==spot;
            p.wash.color=With(on?Blood:Coal,on?1:.83f);
            p.name.color=on?SelectedPlace:Chalk;
            p.tip.color=on?Blood:Ink;
            p.leader.color=p.knee.color=on?With(Blood,.89f):With(Ink,.61f);
        }
        Show(chosenPlace,false);
    }
    void SelectSpot(int id){
        int count=CurrentMap.places.Length;
        id=(id%count+count)%count;
        if(spot==id)return;
        spot=id;RefreshSelection();Sfx.Play(Cue.Focus);
    }
    void Visit(int id){
        spot=id;RefreshSelection();Ask(Modal.Travel);
    }
    void CompleteTravel(){
        if(game.TryBookTravel(arrival)){
            menu.Arrived();return;
        }
        // The target changed after opening the map. Never force the player
        // through a moving barrier. Keep the world paused and allow a retry.
        arrival=null;progress=1;closing=false;NewContext();
        chosenPlace.text="落点暂时被占用";Show(chosenPlace,true);
        Paint(0);
    }
}

public sealed partial class IslandJourney {
    // Check the currently loaded destination, not the photo survey. Dynamic
    // doors and furniture may be in a different state. Only use a nearby,
    // supported capsule in the original stratum. Never edit lock or lift state.
    internal bool TryBookTravel(IslandFolio.PlaceMark place){
        Vector3 target=place.Position;
        IslandEscarpment.Prepare(target);
        GroundMinerals(target);
        bool enabledBody=body.enabled;
        bool ok=false;
        var up=Vector3.up;
        bool freeFlight=flight&&!IslandSpace.InPipe;
        Vector3 chosen=target;
        try{
            body.enabled=false;
            Physics.SyncTransforms();
            // Even the smallest clear radius includes a little controller skin.
            bool Find(Vector3 q){
                if(!Physics.Raycast(q+up*.28f,Vector3.down,out var floor,.64f,Obstacles,QueryTriggerInteraction.Ignore)
                   ||floor.normal.y<.85f||Abs(floor.point.y-target.y)>.237f)return false;
                Vector3 at=floor.point+up*.017f;
                if(Physics.CheckCapsule(at+up*Radius,at+up*(Height-Radius),Radius+.006f,Obstacles,QueryTriggerInteraction.Ignore))
                    return false;
                chosen=at;
                return true;
            }
            ok=Find(target);
            for(int ring=1;!ok&&ring<=3;ring++){
                for(int k=0;k<12&&!ok;k++){
                    float t=PI*k/6;
                    ok=Find(target+new Vector3(Cos(t),0,Sin(t))*(ring*.38f));
                }
            }
        }finally{
            if(!ok){
                IslandEscarpment.Prepare(Feet);GroundMinerals(Feet);
                body.enabled=enabledBody;Physics.SyncTransforms();
            }
        }
        if(!ok)return false;
        doors.ClearFocus();if(fixtures)fixtures.ClearFocus();
        Prompt="";
        Warp(chosen,place.yaw,-4.5f,freeFlight);
        return true;
    }
}
