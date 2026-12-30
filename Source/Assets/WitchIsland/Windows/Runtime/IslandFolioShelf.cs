using UnityEngine;
using System;
using System.Collections.Generic;

// The shipped catalogue is immutable. A session can add or replace entries by
// stable ID without an inventory, a character switch or a story/save system.
public sealed class IslandFolioShelf {
    [Serializable] public sealed class Entry {
        public string id,title,body,portrait,colour;
        // Runtime pictures are optional for new evidence. A Resources name
        // is used by the built-in profiles. The caller owns runtime textures.
        [NonSerialized] public Texture2D image;
    }
    [Serializable] sealed class Catalogue {
#pragma warning disable 0649
        public Entry[] evidence,people,rules,notes;
#pragma warning restore 0649
    }
    readonly List<Entry> people=new(),evidence=new(),rules=new(),notes=new();
    internal int Revision {get;private set;}
    internal IslandFolioShelf(){
        var built=JsonUtility.FromJson<Catalogue>(Resources.Load<TextAsset>("Folio/Catalogue").text);
        evidence.AddRange(built.evidence);people.AddRange(built.people);
        rules.AddRange(built.rules);notes.AddRange(built.notes);
    }
    internal IReadOnlyList<Entry> Entries(int page)=>page switch{0=>evidence,1=>people,3=>rules,4=>notes,_=>Array.Empty<Entry>()};
    public void PutEvidence(Entry e)=>Put(evidence,e);
    public void PutProfile(Entry e)=>Put(people,e);
    public void PutRecord(Entry e)=>Put(notes,e);
    void Put(List<Entry> list,Entry next){
        if(next==null||string.IsNullOrWhiteSpace(next.id)||string.IsNullOrWhiteSpace(next.title))
            throw new ArgumentException("Provide a stable ID and a title");
        int n=list.FindIndex(e=>e.id==next.id);
        if(n<0)list.Add(next);else list[n]=next;
        ++Revision;
    }
}

// Cues remain on the root, outside the retiring page. The last latch is free
// to finish after the player has resumed. Two alternating focus voices avoid
// restarting a playing sample on the audio thread. World buses are untouched.
internal sealed class FolioSound {
    public enum Cue { Open, Close, Focus, Adjust, Select, Back, Leaf, Stamp, Travel, Unfold, Settle, Latch }
    readonly AudioClip[] samples=new AudioClip[12];
    readonly AudioSource[] bank=new AudioSource[6];
    readonly double[] next=new double[12];
    int turn,click,latch;
    double quietUntil;
    internal int Plays{get;private set;}
    internal int MutedInputs{get;private set;}
    internal Cue Last{get;private set;}
    internal int Live {
        get{int count=0;foreach(var a in bank)if(a&&a.isPlaying&&a.ignoreListenerPause)++count;return count;}
    }
    internal FolioSound(Transform owner){
        var bus=new GameObject("Binding sounds");bus.transform.SetParent(owner,false);
        for(int i=0;i<bank.Length;i++){
            var a=bank[i]=bus.AddComponent<AudioSource>();
            a.playOnAwake=false;a.loop=false;a.ignoreListenerPause=true;a.ignoreListenerVolume=false;
            a.spatialBlend=0;a.dopplerLevel=0;a.bypassReverbZones=true;a.priority=16;
        }
        for(int i=0;i<samples.Length;i++)samples[i]=Resources.Load<AudioClip>("Folio/Ui"+(Cue)i);
    }
    internal void Play(Cue which,bool reverse=false){
        double now=Time.unscaledTimeAsDouble;
        int key=(int)which;
        bool quick=which is Cue.Focus or Cue.Adjust;
        bool cover=which is Cue.Open or Cue.Close or Cue.Unfold or Cue.Settle or Cue.Latch;
        if(!samples[key]||now<next[key]||quick&&now<quietUntil){++MutedInputs;return;}
        next[key]=now+(quick?.058:cover?.114:.075);
        quietUntil=now+(quick?.042:.065);
        int n=quick?(click++&1):cover?4+(latch++&1):2+(turn++&1);
        var a=bank[n];
        a.clip=samples[key];
        // A short return stroke on a backwards leaf. Transport confirmation
        // shares the action pair; neither it nor focus can steal a cover voice.
        a.pitch=which==Cue.Leaf&&reverse?1.042f:1;
        a.volume=quick?.63f:cover?.78f:which==Cue.Travel?.52f:.72f;
        a.Play();
        Last=which;Plays++;
    }
    internal bool Loaded{
        get{foreach(var c in samples)if(!c||c.loadState!=AudioDataLoadState.Loaded)return false;return true;}
    }
}