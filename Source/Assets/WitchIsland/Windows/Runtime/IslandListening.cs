using UnityEngine;
public sealed partial class IslandJourney {
    public IslandAudio audioScene;
    partial void ConnectAudio(){
        if(audioScene)doors.Grip+=audioScene.Grip;
        if(Testing&&audioScene&&machinery)machinery.ResetStudySound=audioScene.ResetMachineStudy;
    }
    partial void Sound(){
        if(audioScene)audioScene.Listen(this);
    }
    // Measure along the accepted track relative to its upper lip. JoinPipe
    // replaces just the first guide with the actual eye position. Never
    // stretch every seam to fit the resulting change in track length.
    float UpperLip=>returning?gateAt:pipeLength-routes[branch].total+routes[branch].cross.x;
    internal float PipeMetres=>returning?UpperLip-progress:progress-UpperLip;
    internal float GuidedSpeed=>IslandSpace.InPipe?Mathf.Abs(pipeSpeed):0;
    internal Vector3 PipeJoint(float distance)=>PathAt(UpperLip+(returning?-distance:distance));

    internal void ApplyTremor(Vector2 shake,bool rack){
        if(shake.sqrMagnitude>1e-12f && !IslandSpace.InPipe){
            var t=eye.transform;
            var shift=t.right*shake.x+t.up*shake.y;
            // Lens() rebuilds this base pose each frame. Never feed the
            // vibration back into walking input.
            if(rack){
                var at=t.position;
                var next=at+shift*Sweep(at,shift,.078f);
                if(!Physics.CheckSphere(next,.059f,Obstacles,QueryTriggerInteraction.Ignore))
                    t.position=next;
            }else t.position+=shift;
        }
    }
}
