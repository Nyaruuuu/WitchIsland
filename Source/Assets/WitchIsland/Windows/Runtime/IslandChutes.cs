using System;
using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class IslandJourney {
    [Serializable] public sealed class Pipe {
        public Vector3[] path;
        public float total;
        public Vector2 cross;
    }
    public Pipe[] routes;
    int branch;
    float[] along,course;
    bool returning,blocked;
    Vector3[] pipeTrack;
    float progress,pipeLength,pipeSpeed,gateAt,aimYaw,aimPitch,biasYaw,biasPitch;
    public float FeedProgress=>IslandSpace.InPipe?(returning?1-progress/pipeLength:progress/pipeLength):0;
    public bool LongPipe=>IslandSpace.InPipe&&branch==1;
    int Remote=>returning?branch:2;
    IslandDoors.Way Cap(int id)=>doors.Find(doors.caps[id]);
    public int Entrance(){
        if(observe!=0||IslandSpace.InPipe)return -1;
        int i=IslandSpace.Region(Feet) switch {"W"=>0,"U"=>1,"B"=>2,_=>-1};
        if(i<0||Cap(i).phase<.999f||Cap(i).target<.999f)return -1;
        Vector3 goal=i==2?routes[0].path[routes[0].path.Length-1]:routes[i].path[0];
        Vector3 d=Head-goal;
        if(Abs(d.y)>.508f)return -1;
        if(i==1){if(d.x<-.298f||d.x>.497f||Abs(d.z)>.636f)return -1;}
        else if(d.z<-.474f||d.z>.617f||Abs(d.x)>.615f)return -1;
        return Vector3.Dot(eye.transform.forward,i==1?Vector3.left:Vector3.back)<.309f?-1:i;
    }
    bool AtLatch()=>gateAt-progress<1.398f&&Cap(Remote).phase<.999f;
    void RequestPipe(Controls key){
        if(IslandSpace.InPipe){
            if(key.interact&&AtLatch()&&Cap(Remote).target<.5f)doors.Toggle(Cap(Remote));
            return;
        }
        int side=Entrance();
        if(side>=0&&(key.bath||side==2&&key.studio))JoinPipe(side,key.studio);
    }
    void JoinPipe(int side,bool studio){
        if(!flight)Fly(true);
        if(!flight)return;
        returning=side==2;branch=returning?(studio?1:0):side;
        var line=routes[branch];
        pipeTrack=(Vector3[])line.path.Clone();
        if(returning)Array.Reverse(pipeTrack);
        pipeTrack[0]=Head;
        int n=pipeTrack.Length;
        along=new float[n];course=new float[n];
        for(int i=1;i<n;i++)along[i]=along[i-1]+Vector3.Distance(pipeTrack[i],pipeTrack[i-1]);
        pipeLength=along[n-1];
        gateAt=pipeLength-(returning?line.cross.x:line.total-line.cross.y);
        int last=-1;
        for(int i=0;i<n;i++){
            var d=pipeTrack[Min(i+1,n-1)]-pipeTrack[Max(i-1,0)];
            if(new Vector2(d.x,d.z).magnitude<.008f)continue;
            course[i]=Atan2(d.x,d.z)*Rad2Deg;
            for(int j=last+1;j<i;j++)course[j]=last<0?course[i]:LerpAngle(course[last],course[i],Curve(along[j],along[last],along[i]));
            last=i;
        }
        for(int i=last+1;i<n;i++)course[i]=course[Max(0,last)];
        progress=pipeSpeed=biasYaw=biasPitch=0;aimYaw=yaw;aimPitch=pitch;blocked=false;
        velocity=Vector3.zero;walking=jogging=swimming=grounded=false;
        IslandSpace.FollowPipe(Head,branch==1);body.enabled=false;
    }
    int Section(float at){
        int k=Array.BinarySearch(along,at);
        return Clamp((k<0?~k:k)-1,0,along.Length-2);
    }
    Vector3 PathAt(float at){
        int i=Section(at);
        return Vector3.Lerp(pipeTrack[i],pipeTrack[i+1],InverseLerp(along[i],along[i+1],at));
    }
    void Feed(float dt,Controls key){
        var cap=Cap(Remote);
        bool near=Min(progress,pipeLength-progress)<3.8f;
        float speed=key.fast?(near?2.36f:6.34f):(near?1.342f:2.73f);
        // The guided inspection has one digital W/S axis. Holding A or D
        // cannot shorten it as it would on a normalised walking diagonal.
        float stick=key.move.y==0?0:Sign(key.move.y);
        pipeSpeed=MoveTowards(pipeSpeed,stick*speed,dt*16);
        float end=cap.phase<.999f?gateAt-.633f:pipeLength;
        float t=Clamp(progress+dt*pipeSpeed,0,end);
        var next=PathAt(t);
        var delta=next-Head;
        if(delta.sqrMagnitude>1e-10f){
            if(Physics.SphereCast(Head,.09f,delta.normalized,out _,delta.magnitude,Obstacles,QueryTriggerInteraction.Ignore)){
                blocked=true;pipeSpeed=0;
            }else{
                body.transform.position=next-Vector3.up*Eye;
                progress=t;blocked=false;
            }
        }
        IslandSpace.FollowPipe(Head,branch==1);
        int i=Section(progress);
        float at=progress+Min(.105f,.021f*Abs(pipeSpeed));
        Vector3 dir=PathAt(at+.229f)-PathAt(at-.157f);
        float u=InverseLerp(along[i],along[i+1],progress);
        float pitchTarget=Clamp(Atan2(dir.y,new Vector2(dir.x,dir.z).magnitude)*Rad2Deg,-86.68f,86.68f);
        aimYaw=LerpAngle(aimYaw,LerpAngle(course[i],course[i+1],u),1-Exp(-dt*16));
        aimPitch=Lerp(aimPitch,pitchTarget,1-Exp(-dt*16));
        if(Abs(pipeSpeed)>.01f){biasYaw=LerpAngle(biasYaw,0,dt*1.96f);biasPitch=Lerp(biasPitch,0,dt*1.96f);}
        yaw=aimYaw+biasYaw;pitch=Clamp(aimPitch+biasPitch,-88,88);
        if(progress>=pipeLength-.0001f&&pipeSpeed>0||progress<=.0001f&&pipeSpeed<0){
            Vector3 f=Feet;
            if(Physics.CheckCapsule(f+Vector3.up*(Radius+.002f),f+Vector3.up*(Height-Radius),Radius-.001f,Obstacles,QueryTriggerInteraction.Ignore)){blocked=true;return;}
            IslandSpace.InPipe=false;pipeTrack=null;body.enabled=true;
            velocity=Vector3.zero; Physics.SyncTransforms();return;
        }
        if(progress>=end&&end<pipeLength)pipeSpeed=Min(0,pipeSpeed);
    }
    void PipePrompt(){
        if(AtLatch())Prompt="E   打开出口   ·   S   后退";
        else Prompt=blocked?"前方受阻   ·   S   后退":"滑槽   ·   W   前进   S   后退";
    }
}
