using UnityEngine;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;

// Fitted in the transient Windows scene. Local +x is the reader's right,
// -z the outward normal. Dimensions and switch travel below use millimetres.
public sealed partial class IslandConsole:MonoBehaviour {
    public static readonly Vector3 Base=new(46.614f,-20.124f,37.812f);
    public MeshRenderer room;
    public Material enamel;
    public Vector3 Surface=>Base+Vector3.forward*.174f;
    public bool Engaged{get;private set;}
    internal bool Ready=>Engaged&&!leaving&&motion>=1;
    internal int Selection{get;private set;}
    internal int Legend=>Emitting?litName:-1;
    internal float Travel(int k)=>deflection[k];

    IslandJourney game;
    Vector3 from;
    Quaternion attitude;
    float field,motion,duration;
    bool leaving;
    const int Submit=14;
    readonly float[] deflection=new float[15],pressed=new float[15];
    int shown=-1;

    internal void Bind(IslandJourney g){
        game=g;
        Assemble();
        Selection=game.Destination;
        Display(0);
    }
    internal void Enter(){
        var eye=game.eye;
        from=eye.transform.position;attitude=eye.transform.rotation;
        field=eye.fieldOfView;
        duration=Clamp(.37f+Vector3.Distance(from,Rest)*.082f,.4f,.74f);
        Engaged=true;leaving=false;motion=0;
        Selection=game.Destination;
    }
    internal void Accepted(int index)=>Selection=index;
    internal void Leave(){
        Engaged=leaving=false;
        Selection=game.Destination;
        motion=0;
        Illuminate(false);
    }
    // The two endpoints are on the room side of the same faceplate.
    // The eye comes in along the existing orbit towards the head before
    // crossing to the control, without changing body yaw, zoom or mode.
    Vector3 Rest=>Surface+Vector3.forward*.509f;
    internal void Pose(float dt){
        var eye=game.eye;
        motion=MoveTowards(motion,leaving?0:1,dt/(leaving?.84f*duration:duration));
        float t=motion*motion*motion*(10+motion*(-15+6*motion));
        var pos=Vector3.Lerp(from,Rest,t);
        var look=Quaternion.Slerp(attitude,transform.rotation,t);
        eye.transform.SetPositionAndRotation(pos,look);
        float fit=Max(.456f,.617f/Max(.45f,eye.aspect));
        float lens=2*Atan(fit/(2*.509f))*Rad2Deg;
        eye.fieldOfView=Lerp(field,lens,t);
        if(motion<=0&&leaving){
            Leave();
            game.RestoreExploration();
        }
    }
    // Hit the machined face at its current depth, not a window-space
    // list. Using the actual lens also keeps hit testing correct while
    // the rack is running, after resizes and at every supported aspect.
    internal Vector3 Centre(int i){
        var p=Key(i);
        return transform.TransformPoint(new Vector3(p.x,p.y,-Face+deflection[i])*.001f);
    }
    internal int Pick(Ray ray){
        Vector3 origin=transform.InverseTransformPoint(ray.origin)*1000;
        Vector3 dir=transform.InverseTransformDirection(ray.direction);
        if(dir.z<=.0001f)return -1;
        for(int i=0;i<=Submit;i++){
            var r=Key(i);
            float d=(deflection[i]-Face-origin.z)/dir.z;
            if(d<=0)continue;
            float x=Abs(origin.x+dir.x*d-r.x),y=Abs(origin.y+dir.y*d-r.y);
            if(x<=r.z*.5f&&y<=r.w*.5f&&x+y<=(r.z+r.w)*.5f-1.6f)return i;
        }
        return -1;
    }
    internal void Input(Keyboard board,Mouse mouse){
        if(board?.escapeKey.wasPressedThisFrame==true){leaving=true;return;}
        if(!Ready||mouse==null||!mouse.leftButton.wasPressedThisFrame)return;
        Press(game.eye.ScreenPointToRay(mouse.position.ReadValue()));
    }
    internal void Press(Ray ray){
        if(!Ready||game.Menu.Open||!game.WindowInputReady)return;
        int i=Pick(ray);
        if(i<0)return;
        pressed[i]=.118f;
        if(game.audioScene)game.audioScene.KeyContact(Centre(i),i==Submit);
        if(i==Submit)game.DispatchStage(Selection);
        else if(!game.machinery.busy)Selection=i;
    }
    internal void Display(float dt){
        if(!Engaged)Selection=game.Destination;
        bool visible=room.enabled&&!room.forceRenderingOff;
        if(stock.enabled!=visible)stock.enabled=caps.enabled=visible;
        Illuminate(visible);
        if(!visible)return;
        bool repaint=Selection!=shown;
        for(int k=0;k<=Submit;k++){
            float last=deflection[k];
            float goal=pressed[k]>0?6.3f:k==Selection?2.6f:0;
            deflection[k]=MoveTowards(last,goal,dt*(last<goal?124:62));
            pressed[k]=Max(0,pressed[k]-dt);
            repaint|=last!=deflection[k];
        }
        if(repaint)Stamp();
    }
}

public sealed partial class IslandJourney {
    internal void RestoreExploration(){
        Lens(0);
        CursorState(false);
    }
}

public sealed partial class IslandAudio {
    internal void KeyContact(Vector3 at,bool confirm){
        Metal(confirm?"relay1":"relay0",at,confirm?.41f:.345f,confirm?.954f:1.14f);
    }
}
