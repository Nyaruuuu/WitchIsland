// Open a clean Windows.unity in Edit Mode and reload it without saving after the survey.
// unity command script run --file Tools/Folio/FolioSurvey.cs --entry FolioSurvey.Scan
// The same scene processors run for the player. Discard this in-memory scene.
// Output outside Assets, little endian. Columns increase east, rows run north to south.
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEditor.SceneManagement;
using System;
using System.IO;
using System.Text;
using System.Collections.Generic;
using System.Globalization;
public static class FolioSurvey {
    const int Mask=IslandJourney.Obstacles;
    const QueryTriggerInteraction Q=QueryTriggerInteraction.Ignore;
    static readonly string folder="Logs/Folio";
    static void Prepare(){
        if(Application.isPlaying)throw new Exception("Run in Edit Mode");
        var s=SceneManager.GetActiveScene();
        if(s.path!=IslandPlayerBuild.Scene||s.isDirty)throw new Exception("Load a clean Windows.unity before fitting");
        if(UnityEngine.Object.FindFirstObjectByType<IslandOrrery>()==null){
            new IslandLiftFit().OnProcessScene(s,null);
            IslandOrreryFit.Prepare(s);
        }
        Physics.SyncTransforms();
        Directory.CreateDirectory(folder);
    }
    // Centerline of the walkable floor, low solid footprint, tall wall cut and
    // the observer's clearance are recorded separately. The last channel is
    // a candidate aid; the actual controller is verified in the built player.
    static void Plan(string key,float west,float north,float east,float south,float ground,float pitch,float dip=.55f){
        int w=Mathf.RoundToInt((east-west)/pitch),h=Mathf.RoundToInt((north-south)/pitch);
        using var file=new BinaryWriter(File.Create(folder+"/"+key+".grid"));
        file.Write(w);file.Write(h);file.Write(west);file.Write(north);file.Write(ground);file.Write(pitch);
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            var at=new Vector3(west+pitch*(x+.5f),ground,north-pitch*(y+.5f));
            var up=Vector3.up;
            bool block=Physics.CheckSphere(at+1.74f*up,.64f*pitch,Mask,Q);
            bool low=Physics.CheckSphere(at+.81f*up,.64f*pitch,Mask,Q);
            float slope=0,dh=-15;
            if(Physics.Raycast(at+1.475f*up,Vector3.down,out RaycastHit b,1.475f+dip,Mask,Q)){
                dh=b.point.y-ground;slope=b.normal.y;
            }
            byte mask=(byte)((low?1:0)|(block?2:0));
            if(dh>-.32f&&dh<.35f&&slope>.995f&&!block&&!low&&
               !Physics.CheckCapsule(at+up*(dh+.243f),at+up*(dh+1.305f),.237f,Mask,Q))mask|=4;
            file.Write((short)Mathf.RoundToInt(1000*dh));file.Write(mask);file.Write((byte)Mathf.Clamp(Mathf.RoundToInt(slope*255),0,255));
        }
    }
    public static string Scan(){
        Prepare();
        var watch=System.Diagnostics.Stopwatch.StartNew();
        Plan("Ground",-55,31,61,-22,0,.08f);
        Plan("Upper",-57,26,27,-29,6.61f,.07f);
        Plan("Prison",-54,29,3,-24,-5.76f,.065f);
        Plan("Lodges",25,62,59,46,.45f,.04f,1.13f);
        Plan("Landing",36,62,54,49,-3.864f,.032f);
        Plan("Frost",0,57,86,1,-21.6f,.075f);
        Plan("Vault",8,19,76,-66,-21.6f,.08f,2.68f);
        Plan("Floor",8,19,76,-66,-23.65f,.08f);
        Plan("Drive",8,19,76,-54,-36.45f,.08f);
        return "Registered " + Directory.GetFiles(folder,"*.grid").Length + " plans. " + watch.Elapsed.TotalSeconds.ToString("F2",CultureInfo.InvariantCulture)+" s";
    }
    public static string Check(){
        if(Application.isPlaying||UnityEngine.Object.FindFirstObjectByType<IslandOrrery>()==null)throw new Exception("Run Scan in the same clean host first");
        var info=CultureInfo.InvariantCulture;
        var rows=new StringBuilder("id\tx\ty\tz\tclear\tfloor\tzone\n");
        foreach(string entry in File.ReadAllLines(folder+"/in.tsv")){
            string[] a=entry.Split('\t');
            var point=new Vector3(float.Parse(a[1],info),float.Parse(a[2],info),float.Parse(a[3],info));
            var best=point;float value=10000;string name="-";
            float reach=float.Parse(a[4],info);
            float top=float.Parse(a[5],info),drop=float.Parse(a[6],info);
            for(int iz=-15;iz<=15;iz++)for(int ix=-15;ix<=15;ix++){
                var t=point+new Vector3(ix,0,iz)*reach/15;
                var up=Vector3.up;
                if(!Physics.Raycast(t+up*top,Vector3.down,out var hit,drop+top,Mask,Q)||hit.normal.y<.91f)continue;
                var q=hit.point;
                if(!a[0].StartsWith("Isle.")&&!a[0].StartsWith("Gardens.")&&Mathf.Abs(q.y-point.y)>.095f)continue;
                if(Physics.CheckCapsule(q+up*.257f,q+up*1.36f,.25f,Mask,Q))continue;
                float r=.32f;
                for(;r<1.081f;r+=.15f)
                    if(Physics.CheckCapsule(q+up*r*1.05f,q+up*Mathf.Max(1.52f-r,r*1.05f),r,Mask,Q))break;
                float score=(q-point).sqrMagnitude-2*r;
                if(score>=value)continue;
                name=hit.collider.name;value=score;best=q;
            }
            var pos=best+Vector3.up*.017f;
            rows.AppendLine(FormattableString.Invariant($"{a[0]}\t{pos.x:F3}\t{pos.y:F3}\t{pos.z:F3}\t{(value<9999?1:0)}\t{name}\t{IslandSpace.Place(pos+Vector3.up)}"));
        }
        File.WriteAllText(folder+"/out.tsv",rows.ToString());
        return rows.Length.ToString();
    }
}
