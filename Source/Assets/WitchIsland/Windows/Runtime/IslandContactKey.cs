using System;
using UnityEngine;

public sealed partial class IslandJourney {
    public IslandConsole station;
    internal bool AtPanel=>station&&station.Engaged;
    internal int Destination=>machinery.busy?machinery.targetPlatform:machinery.currentPlatform;
    internal bool DispatchStage(int n){
        if(menu.Open||!machinery||!machinery.Choose(n))return false;
        if(station)station.Accepted(n);
        return true;
    }

    Vector3 keyAnchor;
    float keySkin;
    bool keyEmbedded;
    string keyText;
    IslandDoors.Way keyOwner;
    int keyLid=-1;
    Vector3? keyOpening;

    // No second search or broad trigger volume: the winning hinge, fixture
    // or machine publishes its own point. Test both the hand and camera rays.
    void MarkKey(Vector3 p,float skin,string legend="E",IslandDoors.Way owner=null,bool embedded=false){
        if(!IslandKeyPrompt.Clear(Head,p,skin,owner,embedded))return;
        keyEmbedded=embedded;
        keyText=legend;keyAnchor=p;keyOwner=owner;keySkin=skin;
    }
    void DoorKey(IslandDoors.Way d){
        int side=Array.IndexOf(doors.caps,d.id);
        if(side>=0)MouthKey(side,false);
        // Furniture, curtains and chute covers share the door solver with
        // room entrances. Ordinary passage leaves never publish a key.
        else if(d.leaves[0].span>0||d.title.Contains("柜"))
            MarkKey(doors.MovingGrip,.074f,"E",d);
    }
    void MouthKey(int side,bool pass){
        keyOwner=Cap(side);keyLid=side;keyText="E";
        // A cover can be operable even without an available route.
        // During travel the remote latch likewise belongs to the cover.
        if(pass)keyOpening=side switch {
            0=>new Vector3(-41.21f,1.04f,-1.65f),
            1=>new Vector3(-30.35f,7.96f,-21.777f),
            _=>new Vector3(-41.31f,-5.10f,-1.397f)
        };
    }
}
