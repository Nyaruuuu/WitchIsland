using UnityEngine;
using System;
using static UnityEngine.Mathf;
public sealed partial class IslandJourney {
    public WIMachinery machinery;
    public IslandFixtures fixtures;
    partial void Connect(){
        if(machinery)Mechanisms(0);
        // Bind the cold-room wheel leaf, not the execution-store gate.
        if(eye.TryGetComponent<IslandOptics>(out var lens)){
            if(machinery)lens.Temporal.Seal=machinery.rig[12];
            lens.Temporal.Leaves=doors.finishes;
        }
        if(station)station.Bind(this);
        ConnectAudio();
    }
    partial void ConnectAudio();
    partial void Mechanisms(float dt){
        var m=machinery;if(!m)return;
        m.flying=flight;m.onFloor=grounded;m.actorLocked=observe!=0||IslandSpace.InPipe;
        m.Step(dt,Feet,Head,Direction,ContactHeight,Radius);
        // The enclosed lift also transports an airborne passenger. The
        // machinery itself excludes free flight from open moving platforms.
        if(observe==0&&!IslandSpace.InPipe)Carry(m.rideDelta,m.rideYaw);
        IslandSpace.LiftY=m.liftHeight;
        IslandSpace.Set("cabin",m.cabinDoors[IslandSpace.CabinIndex(Feet)]);
        IslandSpace.Set("Hatch",m.hatch);
        IslandSpace.Set("VaultLeaf",m.vaultLeaf);
        IslandSpace.Set("Surgery",m.surgery);
        IslandSpace.Set("gate",m.gateFraction);
        IslandSpace.Set("lid",m.lid);
        IslandSpace.Set("vent",m.louvre);
        IslandSpace.Set("sluice",m.sluice);
        IslandSpace.Set("safe",m.safe);
        IslandSpace.Set("aid",m.aid);
    }
    partial void Appliances(float dt){
        if(fixtures)fixtures.Tick(eye,Feet,night,dt);
    }
    partial void Signal(bool change,bool interact,ref string hint,ref float priority,ref bool engaged){
        if(change&&fixtures)fixtures.Change(IslandSpace.Region(Feet));
        var m=machinery;
        if(m&&!string.IsNullOrEmpty(m.prompt)){
            engaged=true;doors.ClearFocus();
            bool desk=m.focus=="remote";
            if(m.HasKey()){
                if(desk&&station)MarkKey(station.Surface,.055f);
                else if(!desk){
                    // The lower lift push and dial are both valid input
                    // targets. The actual control sits between the two arrows.
                    var pin=m.focus=="ride"?m.marks[10].TransformPoint(m.markPoint[10]):m.KeyPoint;
                    MarkKey(pin,.095f);
                }
            }
            if(interact&&(!desk||station&&keyText!=null)){
                m.Press();
                if(m.menuRequested){
                    m.menuRequested=false;
                    walking=jogging=false;
                    velocity=Vector3.zero;pace=rate=0;
                    Prompt=hint="";
                    station.Enter();
                    CursorState(true);
                    return;
                }
            }
            hint=m.prompt;
            return;
        }
        if(fixtures){
            var label=fixtures.Prompt(Head,Direction,out float s);
            if(!string.IsNullOrEmpty(label)&&s<=priority){
                hint=label;priority=s;engaged=true;doors.ClearFocus();
                MarkKey(fixtures.Aim,.068f,embedded:fixtures.Selection>=7&&fixtures.Selection<=10);
                if(interact){
                    fixtures.Use();
                    hint=fixtures.CurrentPrompt;
                }
            }else fixtures.ClearFocus();
        }
    }
}
