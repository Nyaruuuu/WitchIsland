using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class IslandJourney
{
    // Normal flight through the cover uses the full player capsule.
    // Only a passenger riding into the solid bearing shoulders may
    // need to duck. In the clear part of the roof this stays zero.
    float lowClearance;
    float ContactHeight=>Height-lowClearance;
    const float BodySpan=Height-2f*Radius;
    static bool InWell(Vector3 head)=>IslandSpace.InHeadroom(head) || head.x>38.65f&&head.x<43.358f&&
        Abs(head.z-53.36f)<1.98f&&head.y> -22.42f&&head.y<-.582f;

    void WellShape(float shortage,Vector3 origin)
    {
        if(lowClearance==shortage && origin==Feet)return;
        body.enabled=false;
        lowClearance=shortage;
        float h=ContactHeight;
        body.height=h;
        body.center=Vector3.up*(h*.5f);
        body.transform.position=origin;
        body.enabled=true;
        Physics.SyncTransforms();
    }
    float ReachFrom(Vector3 centre,Vector3 axis,float distance)
    {
        if(distance<=0)return 0;
        float pad=body.skinWidth+.002f;
        return Physics.SphereCast(centre,Radius-.001f,axis,out var hit,distance+pad,
                  Obstacles,QueryTriggerInteraction.Ignore)?Clamp(hit.distance-pad,0,distance):distance;
    }
    void StandInWell(Vector3 feet)
    {
        // Restore full height where clear. Only the outer shoulders and
        // actual beams can limit the rider above the high landing.
        float room=ReachFrom(feet+Vector3.up*Radius,Vector3.up,BodySpan);
        WellShape(BodySpan-room,feet);
    }
}
