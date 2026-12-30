using System;
using UnityEngine;
using static UnityEngine.Mathf;

// Runtime-only control of the author's devices. Geometry and door occluders are
// shared with the architectural prefab. The input owner chooses the closest prompt.
[DisallowMultipleComponent]
public sealed partial class IslandFixtures : MonoBehaviour
{
    [Serializable]
    public sealed class Site
    {
        public Vector3 point, spout, axis;
        public int style;
        public Transform knob;
        public GameObject toggle;
        public Material[] paints;
        [NonSerialized] public bool on;
        [NonSerialized] public float supply, pressure, impact, wet, level;
    }

    [HideInInspector] public Site[] sites;
    [HideInInspector] public Transform[] drops, reels;
    [HideInInspector] public GameObject trophy;
    [HideInInspector] public Collider decal;
    [HideInInspector] public GameObject[] scars;
    [HideInInspector] public Material[] mural, quarry, picture, clocks, hall, screens, deskGlow, television;
    [HideInInspector] public Renderer bathGlass, linenGlass;
    [HideInInspector] public Vector3 bathCentre, linenCentre, bathFacing;
    [HideInInspector] public Transform kitchen;
    public float FilmTime { get=>(float)filmElapsed; private set=>filmElapsed=value; }
    // The original short film exposes integer frames at 16 fps. Advance
    // at full precision and quantize once, before sending time to the GPU.
    float FilmSample => (float)(Math.Floor(filmElapsed*16d)/16d);
    public float BathNight { get; private set; }
    public int Selection { get; private set; } = -1;
    public int ReflectionFrames => (bath?.Frames ?? 0) + (linen?.Frames ?? 0);
    public bool MuralVisible { get; private set; }
    public bool ScarsVisible { get; private set; }
    static readonly int Wet = Shader.PropertyToID("_WI_wet");
    static readonly int Spray = Shader.PropertyToID("_WI_pressure");
    static readonly int Splash = Shader.PropertyToID("_WI_wetness");
    static readonly int Override = Shader.PropertyToID("_WI_BathOverride");
    static readonly int BathTime = Shader.PropertyToID("_WI_BathNight");
    static readonly string[] Keys = {
        "device0","device1","device2","device3","device4","device5","device6","device7","device8","device9","device10","device11"
    };
    static readonly string[] Off = {
        "E   打开水龙头","E   打开手持花洒","E   打开淋浴","E   打开淋浴","E   打开淋浴","E   打开水龙头","E   打开水龙头",
        "E   放映黑白短片","E   播放留声机","E   打开电视","E   打开台灯","E   调低照明"
    };
    static readonly string[] On = {
        "E   关水","E   关闭手持花洒","E   关闭淋浴","E   关闭淋浴","E   关闭淋浴","E   关闭水龙头","E   关闭水龙头",
        "E   关闭放映机","E   停止留声机","E   关闭电视","E   关闭台灯","E   恢复常态照明"
    };
    static void Paint(Material[] materials, string property, float value)
    {
        int id = Shader.PropertyToID(property);
        foreach (var material in materials) material.SetFloat(id,value);
    }
    bool started, initialized, linked = true, changed, busy, worldDark;
    float lastNight = -1f;
    double gramophone, spinner, clock, filmElapsed;
    Vector3 moisture, feet;
    Camera viewer;
    SilverMirror bath, linen;

    void StartOnce()
    {
        if (started) return;
        started = true;
        if (!initialized)
        {
            sites[9].on = true;
            sites[9].level = 1f;
            initialized = true;
        }
        // Also restore the current machine states if a room is re-enabled.
        for (int i=0;i<sites.Length;i++) Level(i,sites[i].level);
        for (int i=1;i<=6;i++)
        {
            sites[i].paints[0].SetFloat(Spray,sites[i].pressure);
            foreach (var paint in sites[i].paints) paint.SetFloat(Splash,sites[i].impact);
        }
        Paint(mural,"_WI_drawing",MuralVisible ? 1f : 0f);
        foreach (var paint in quarry) paint.SetVector(Wet,moisture);
        Paint(picture,"_WI_picture",sites[7].level);
        Paint(clocks,"_WI_film_time",FilmSample);
        Shader.SetGlobalFloat(BathTime,BathNight);
        Shader.SetGlobalFloat(Override,linked ? 0f : 1f);
        IslandSpace.Set("bathNight",BathNight);
        Lamps();
        IslandSpace.Set("trophy",trophy.activeSelf ? 1f : 0f);
        bath = new SilverMirror(bathGlass,bathCentre,bathFacing,true);
        linen = new SilverMirror(linenGlass,linenCentre,Vector3.right,false);
        Camera.onPreCull += RenderMirrors;
    }

    void RenderMirrors(Camera source)
    {
        if (source != viewer || busy || !isActiveAndEnabled) return;
        busy = true;
        try
        {
            // The current camera is final here, including LateUpdate follow, IK
            // and head motion. Mirror cameras are ignored by this same callback.
            bath.Update(source, changed || (feet-bathCentre).sqrMagnitude<45f);
            linen.Update(source, changed || (feet-linenCentre).sqrMagnitude<39f);
            changed = false;
        }
        finally { busy = false; }
    }

    public void ClearFocus() => Selection = -1;
    internal Vector3 Aim { get; private set; }
    internal string CurrentPrompt => Selection<0 ? null : sites[Selection].on ? On[Selection] : Off[Selection];

    public string Prompt(Vector3 head, Vector3 forward, out float score)
    {
        StartOnce();
        Selection = -1;
        score = float.PositiveInfinity;
        forward.Normalize();
        string room = null;
        for (int i=0;i<sites.Length;i++)
        {
            var s = sites[i];
            if ((s.point-head).sqrMagnitude>12.5f) continue;
            room ??= IslandSpace.Region(head-Vector3.up*IslandJourney.Eye);
            if (room != (i==0 ? "D" : i<=6 || i==11 ? "W" : i==7 ? "U" : "H")) continue;
            if (i==0 && kitchen.InverseTransformPoint(head).x>=-9.84f) continue;
            float reach = i switch {
                0 => 2.128f, 7 => 1.914f, 9 => 2.414f, 8 or 10 => 2.077f, 11 => 1.623f, _ => 2.031f
            };
            float radius = i switch {
                0 => .246f, 1 => .252f, 7 => 2f, 9 => .714f, 8 or 10 => .321f, 11 => .183f, _ => .209f
            };
            float slack = i switch {
                0 => .396f, 1 => .439f, 7 => .544f, 8 or 9 => .786f, 10 => .521f, 11 => .186f, _ => .245f
            };
            // Both valve and nozzle may be targeted. Enforce the original
            // transverse tolerances before comparing against nearby handles.
            for (int j=0;j<(i<7 ? 3 : 1);j++)
            {
                Vector3 p = j==0 ? s.point : j==1 ? s.spout : Vector3.Lerp(s.point,s.spout,i==0 ? .53f : .58f);
                Vector3 delta = p-head;
                float d = delta.magnitude, dot = Vector3.Dot(delta,forward);
                if (d>reach) continue;
                float off = Sqrt(Max(0f,d*d-dot*dot));
                if (i==7)
                {
                    if (d>.713f && dot<.497f*d) continue;
                }
                else if (dot < (i==11 ? 0f : i==0 ? .022f : i<7 ? .011f : .05f) || off>radius) continue;
                float cost = .74f*d+1.72f*off;
                if (i==11) cost -= .19f;
                if (cost>=score) continue;
                if (d>slack && Physics.Raycast(head,delta,out var hit,d-slack,~(1<<2),QueryTriggerInteraction.Ignore)
                    && hit.distance<d-slack) continue;
                Selection = i;
                Aim = p;
                score = cost;
            }
        }
        return CurrentPrompt;
    }

    public void Use()
    {
        if (Selection<0) return;
        var s = sites[Selection];
        s.on = !s.on;
        if (Selection==0 || Selection==7 && !s.on && s.level==0f) s.toggle.SetActive(s.on);
        if (Selection>=1 && Selection<=7 && s.on) s.toggle.SetActive(true);
        if (Selection>=8 && Selection<=10)
        {
            Level(Selection,s.on ? 1f : 0f);
            if (Selection!=8) Lamps();
        }
        if (Selection==11)
        {
            linked = false;
            Rock();
            Shader.SetGlobalFloat(BathTime,BathNight);
            Shader.SetGlobalFloat(Override,1f);
        }
        changed = true;
    }

    public void Change(string region)
    {
        StartOnce();
        switch(region)
        {
            case "H":
                bool show = !trophy.activeSelf;
                trophy.SetActive(show);
                decal.enabled = show;
                IslandSpace.Set("trophy",show ? 1 : 0);
                break;
            case "W":
                MuralVisible = !MuralVisible;
                Paint(mural,"_WI_drawing",MuralVisible ? 1f : 0f);
                IslandSpace.Set("mural",MuralVisible ? 1 : 0);
                break;
            case "K":
                ScarsVisible = !ScarsVisible;
                foreach (var scar in scars) scar.SetActive(ScarsVisible);
                IslandSpace.Set("scar",ScarsVisible ? 1 : 0);
                break;
        }
        changed = true;
    }

    void Level(int i, float level)
    {
        sites[i].level = level;
        IslandSpace.Set(Keys[i],level);
    }

    void Lamps()
    {
        float tv = sites[9].on ? 1f : 0f, lamp = sites[10].on ? 1f : 0f;
        IslandSpace.Set("receiver",tv);
        IslandSpace.Set("table",lamp);
        Paint(hall,"_WI_table",lamp);
        Paint(hall,"_WI_monitor",tv);
        Paint(screens,"_WI_power",tv);
        Paint(deskGlow,"_WI_on",lamp);
        Paint(television,"_WI_on",tv);
    }

    void Rock()
    {
        bool down = sites[11].on;
        sites[11].knob.localRotation = Quaternion.AngleAxis(down ? -.643501f*Rad2Deg : 0f,Vector3.right);
        Level(11,down ? 1f : 0f);
    }

    void Lighting(float night, float dt)
    {
        if (lastNight!=night)
        {
            bool target = lastNight<0f ? night>.5f : night>lastNight;
            // Reconnect on a world switch, not on every interpolation
            // sample. A manual reversal during dusk must finish locally.
            if (lastNight<0f || worldDark!=target && sites[11].on!=target)
            {
                sites[11].on = target;
                linked = true;
                Rock();
                Shader.SetGlobalFloat(Override,0f);
            }
            worldDark = target;
            lastNight = night;
            changed = true;
        }
        // W/bath.gd toggles its rocker immediately. The light itself has
        // a short ballast response that can be reversed part-way through.
        float value = linked ? night : MoveTowards(BathNight,sites[11].on ? 1f : 0f,dt*6.4f);
        if (BathNight!=value)
        {
            BathNight = value;
            Shader.SetGlobalFloat(BathTime,value);
            IslandSpace.Set("bathNight",value);
        }
    }

    void Sink(float dt)
    {
        var s = sites[0];
        if (!s.on && s.level==0f) return;
        // Original gain envelope runs linearly in dB.
        Level(0,MoveTowards(s.level,s.on ? 1f : 0f,dt*(s.on ? 219f : 121f)/43.5f));
        if (!s.on) return;
        // Each frequency is an integer number of cycles in 1000 s.
        // Wrapping the common phase here keeps the sub-frame precision
        // and leaves every droplet on its original orbit.
        clock = (clock+dt)%1000d;
        for (int j=0;j<drops.Length;j++)
        {
            float phi = j*2.39996f, t = (float)((j*.61803d+clock*(3.817d+j*.338d))%1d);
            drops[j].localPosition = new Vector3(Sin(phi),0f,-Cos(phi))*(.004f+.073f*t)
                + Vector3.up*(.003f+.119f*t*(1f-t)*(1f+j*.069f));
        }
    }

    void Water(int i, float dt)
    {
        var s = sites[i];
        if (!s.on && s.level==0f && s.wet==0f && s.supply==0f && !s.toggle.activeSelf) return;
        float goal = s.on ? 1f : 0f;
        float speed = s.style==2 ? 1.831f : s.style==1 ? 3.29f : 5.43f;
        if (s.supply!=goal)
        {
            s.supply = MoveTowards(s.supply,goal,dt*5.12f);
            s.knob.localRotation = Quaternion.AngleAxis(-SmoothStep(0f,1f,s.supply)*1.223f*Rad2Deg,s.axis);
        }
        float previous = s.pressure, was = s.impact;
        s.pressure = MoveTowards(s.pressure,goal,dt*speed*(s.on ? 1f : 1.96f));
        s.impact = MoveTowards(s.impact,s.pressure>.669f ? 1f : 0f,dt*5.25f);
        s.wet = MoveTowards(s.wet,s.on && s.impact>.25f ? 1f : 0f,dt*(s.on ? .39f : .11f));
        if (s.level!=goal) Level(i,MoveTowards(s.level,goal,dt*4.416f));
        if (previous!=s.pressure) s.paints[0].SetFloat(Spray,s.pressure);
        if (was!=s.impact) foreach (var paint in s.paints) paint.SetFloat(Splash,s.impact);
        if (s.toggle.activeSelf && !s.on && s.pressure<=0f && s.impact<=0f) s.toggle.SetActive(false);
    }

    void Project(float dt)
    {
        var s = sites[7];
        if (s.level==0f && !s.on) return;
        float previous=FilmSample;
        double elapsed=(double)dt*s.level;
        filmElapsed += elapsed;
        spinner = (spinner+elapsed*2.07d)%(2d*Math.PI);
        var rotation = Quaternion.AngleAxis((float)spinner*Rad2Deg,Vector3.forward);
        foreach (var reel in reels) reel.localRotation = rotation;
        if (s.level!=(s.on ? 1f : 0f))
        {
            Level(7,MoveTowards(s.level,s.on ? 1f : 0f,dt*1.421f));
            Paint(picture,"_WI_picture",s.level);
        }
        float sample=FilmSample;
        if(previous!=sample) Paint(clocks,"_WI_film_time",sample);
        if (s.level==0f && !s.on) s.toggle.SetActive(false);
    }

    public void Tick(Camera camera, Vector3 feet, float night, float dt)
    {
        StartOnce();
        viewer = camera;
        this.feet = feet;
        Lighting(Clamp01(night),dt);
        Sink(dt);
        for (int i=1;i<=6;i++) Water(i,dt);
        Vector3 current = new Vector3(sites[2].wet,sites[3].wet,sites[4].wet);
        if (current!=moisture)
        {
            moisture = current;
            foreach (var paint in quarry) paint.SetVector(Wet,current);
        }
        Project(dt);
        if (sites[8].on)
        {
            gramophone = (gramophone+dt*3.491d)%(2d*Math.PI);
            sites[8].knob.localRotation = Quaternion.AngleAxis((float)gramophone*Rad2Deg,Vector3.up);
        }
    }

    void OnDisable()
    {
        if (!started) return;
        Camera.onPreCull -= RenderMirrors;
        bath.Dispose();
        linen.Dispose();
        bath = linen = null;
        // Material assets are shared with the map. Leave them in their recorded
        // baseline state when stopping editor play mode or replacing the scene.
        for (int i=1;i<=6;i++)
        {
            sites[i].paints[0].SetFloat(Spray,0f);
            foreach (var paint in sites[i].paints) paint.SetFloat(Splash,0f);
        }
        Paint(mural,"_WI_drawing",0f);
        foreach (var paint in quarry) paint.SetVector(Wet,Vector4.zero);
        Paint(picture,"_WI_picture",0f);
        Paint(clocks,"_WI_film_time",0f);
        Paint(hall,"_WI_table",0f);
        Paint(hall,"_WI_monitor",1f);
        Paint(screens,"_WI_power",1f);
        Paint(deskGlow,"_WI_on",0f);
        Paint(television,"_WI_on",1f);
        Shader.SetGlobalFloat(Override,0f);
        Shader.SetGlobalFloat(BathTime,0f);
        started = false;
    }
}
