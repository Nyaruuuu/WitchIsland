using UnityEngine;
using static UnityEngine.Mathf;

// Distinct public application identity and settings namespace.
[System.Serializable]
public sealed class IslandPreferences {
    const string Key="WitchIsland.Public.Options.1";
    public static readonly int[] Rates={-1,60,90,120,144,165,240};
    public static readonly int[] Widths={1280,1600,1920,2560};
    public float look=.115f,fov=63,volume=.68f;
    public int resolution=3,rate=0;
    // Editor scenes and past test profiles must never override the runtime
    // renderer. These controls belong exclusively to the command-line harness.
    [System.NonSerialized] public int msaa=3,lighting=2;
    [System.NonSerialized] public bool adaptive=true;
    public bool windowed,sync;
    // Command-line capture controls only. An older serialized switch must
    // never affect the live HUD or camera. These are not user preferences.
    [System.NonSerialized] internal bool clean;
    [System.NonSerialized] public bool transient;
    public void Load(bool test){
        Restore(!test&&PlayerPrefs.HasKey(Key)?PlayerPrefs.GetString(Key):null);
        transient=test;
        AudioListener.volume=volume;
    }
    // Parsing is independent of storage so automated checks can exercise
    // upgrades and malformed profiles without writing a real preference.
    internal void Restore(string json){
        if(!string.IsNullOrEmpty(json)){
            try{JsonUtility.FromJsonOverwrite(json,this);}catch(System.ArgumentException){Reset();}
        }
        look=float.IsNaN(look)?.115f:Clamp(look,.025f,.375f);
        fov=float.IsNaN(fov)?63:Clamp(fov,45,95);
        volume=float.IsNaN(volume)?.68f:Clamp01(volume);
        msaa=3;lighting=2;adaptive=true;clean=false;
        resolution=Clamp(resolution,0,Widths.Length-1);rate=Clamp(rate,0,Rates.Length-1);
    }
    public void Reset(){
        look=.115f;fov=63;volume=.68f;
        resolution=3;rate=0;windowed=sync=clean=false;
    }
    public void Save(){
        if(transient)return;
        string data=JsonUtility.ToJson(this);
        if(PlayerPrefs.GetString(Key,string.Empty)==data)return;
        PlayerPrefs.SetString(Key,data);
        PlayerPrefs.Save();
    }
    public void Apply(bool screen=false){
        if(AudioListener.volume!=volume)AudioListener.volume=volume;
        if(QualitySettings.vSyncCount!=(sync?1:0))QualitySettings.vSyncCount=sync?1:0;
        if(Application.targetFrameRate!=Rates[rate])Application.targetFrameRate=Rates[rate];
        if(screen&&!Application.isEditor&&!transient){
            int width=Widths[resolution];
            var mode=windowed?FullScreenMode.Windowed:FullScreenMode.FullScreenWindow;
            if(Screen.width!=width||Screen.height!=width*9/16||Screen.fullScreenMode!=mode)
                Screen.SetResolution(width,width*9/16,mode);
        }
    }
}
