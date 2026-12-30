using System;
using UnityEngine;

// Win64 magazine. A physical shaft, not a free-running animation clock,
// is authoritative for every visible mesh, bearing, and moving chain.
[DisallowMultipleComponent]
public sealed class IslandOrrery:MonoBehaviour
{
    [Serializable] public struct Part {
        public Transform pivot;
        public Vector3 seat;
        public Quaternion home;
        public int input;
        public float radians, origin, travel, pitch;
        public void Turn(float metres)
        {
            if(pitch>0)
            {
                // A covered return at both ends hides the wrap. Forward in
                // the survey is -z here. Slide by one real pitch, never scale.
                float slide=Mathf.Repeat(travel*metres,pitch);
                pivot.localPosition=seat+home*(Vector3.back*slide);
            }
            else pivot.localRotation=home*Quaternion.AngleAxis(
                Mathf.Rad2Deg*(origin+metres*radians),Vector3.forward);
        }
    }
    public WIMachinery machine;
    public Material enamel;
    public Part[] parts;
    public Transform[] wheels;
    public Transform transferRing,upperWheel,lowerWheel,haul;
    public Transform[] forks;
    public int toothPairs;
    static readonly int Drive=Shader.PropertyToID("_Power");
    static readonly int Shadow=Shader.PropertyToID("_Weight");
    readonly float[] stage=new float[7],last=new float[7];
    readonly Vector4[] cups=new Vector4[14];
    bool bound,painted;
    void Start(){if(!bound)OnEnable();}
    void OnEnable()
    {
        if(!machine||!Application.isPlaying)return;
        machine.SetTransmission=Pose;
        bound=true;
        painted=false;
    }
    void OnDisable()
    {
        if(bound&&machine)machine.SetTransmission=null;
        bound=painted=false;
    }
    public void Pose(WIMachinery m)
    {
        // The controller commits only accepted travel, including across
        // several short controller steps before a render. A held request
        // leaves the previous angle and the exact chain phase in place.
        stage[0]=m.drawLength[0];
        stage[1]=m.drawLength[1];
        stage[2]=m.drawLength[2];
        stage[3]=m.hoistHeight+41.83f;
        stage[4]=m.iris;
        // The draw on the bridge reverses in its local frame after every
        // half-turn. The 150-tooth bridge advances 75 teeth per exchange.
        stage[5]=stage[1]*(Mathf.Cos(stage[2]/WIMachinery.Arm)<0?-1f:1f);
        // Common input with four clutched outputs. Only the engaged
        // branch changes, and reversals take place at rest. The casing
        // isolates the stationary magazine during draw, traverse and lift.
        stage[6]=stage[0]+.72f*stage[1]+.875f*stage[2]+.6f*(stage[3]-18.18f);
        bool changed=!painted;
        for(int i=0;i<stage.Length;i++)changed|=stage[i]!=last[i];
        if(changed){
            for(int i=0;i<parts.Length;i++){
                int k=parts[i].input;
                if(!painted||stage[k]!=last[k])parts[i].Turn(stage[k]);
            }
            Array.Copy(stage,last,stage.Length);
            for(int i=0;i<14;i++){
                Vector3 p=m.beds[i].position;
                cups[i]=new Vector4(p.x,p.z,p.y,0);
            }
            enamel.SetVectorArray(Shadow,cups);
            enamel.SetVector(Drive,new Vector4(Mathf.Repeat(stage[0]/WIMachinery.Unit,1f),
                stage[1],stage[3],stage[4]));
        }
        painted=true;
    }
}
