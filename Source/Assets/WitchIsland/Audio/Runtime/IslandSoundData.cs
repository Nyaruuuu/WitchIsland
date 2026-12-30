using System;
using UnityEngine;

// Lossless bank manifest and fitted positions in Unity space. Runtime data is
// deserialized once on Windows. The VR editor flattens it to Udon field arrays.
[Serializable]
public sealed class IslandSoundData
{
    [Serializable] public sealed class Entry {
        public string id,group,key,hash;
        public int index,channels,rate,frames,bytes;
        public bool loop;
    }
    [Serializable] public sealed class DoorEvent {
        public string key;
        public float db,pitch;
    }
    [Serializable] public sealed class Profile {
        public string name;
        public float level,reach,unit,pitch;
        public bool linear;
        public DoorEvent[] events;
    }
    [Serializable] public sealed class Door {
        public string key,owner,source;
        public int profile;
        public int[] indices;
        public float tune,positionError;
        public Vector3 strike,pivot;
    }
    [Serializable] public sealed class Point {
        public string key,source;
        public Vector3 point;
        public float db,pitch,unit,reach;
    }
    [Serializable] public sealed class Space {
        public string key;
        public Vector4 response;
    }
    public int format;
    public Entry[] entries;
    public Profile[] profiles;
    public Door[] doors;
    public Point[] devices,@fixed;
    public Space[] rooms;
    public Vector3[] brook;
}
