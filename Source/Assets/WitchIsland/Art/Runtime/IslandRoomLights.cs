using UnityEngine;
using static UnityEngine.Mathf;

// The shared light atlas describes two static exposures. Door spill, local
// firelight and the colour of the sun are functions of the live scene.
// Upload only the animated coefficients. The lamp grid, layer masks, depth
// atlas, attenuation and material response remain those of the baked lamps.
public static partial class IslandRoomLights
{
    static readonly int RoomPose=Shader.PropertyToID("_WI_RoomPose");
    static readonly int RoomPowers=Shader.PropertyToID("_WI_RoomPowers");
    static readonly int SunColours=Shader.PropertyToID("_WI_SunColours");
    static readonly int WardA=Shader.PropertyToID("_WI_WardA");
    static readonly int WardB=Shader.PropertyToID("_WI_WardB");
    static readonly int Upper=Shader.PropertyToID("_WI_UpperOpenings");
    static readonly Vector4[] powers=NeutralPowers();
    static readonly Vector4[] suns=new Vector4[3];
    static Vector4 wardA,wardB,upper;
    static float sunAt=-1f;

#if UNITY_STANDALONE_WIN && !UNITY_EDITOR
    // The independent player uses the original room response. Keep a
    // diagnostic path to the port's static point shadow for direct comparisons.
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
    static void MatchRoomProjection()
    {
        bool study=IslandJourney.Flag("wi-study");
        bool torch=!(study && IslandJourney.Flag("wi-torch-point"));
        // Match the stone reveal and the moving grating on the visitor as well.
        // The two reference modes are confined to the isolated review player.
        int ward=study && IslandJourney.Flag("wi-ward-solid")?0:
                 study && IslandJourney.Flag("wi-ward-reveal")?2:1;
        Shader.SetGlobalVector("_WI_RoomProjection",new Vector4(torch?1f:0f,ward,0f,0f));
        if(study)Debug.Log("[House] Visitor grille "+ward);
        bool wicks=!(study && IslandJourney.Flag("wi-step-candles"));
        Shader.SetGlobalFloat("_WI_WickGrowth",wicks?1f:0f);
        if(study)Debug.Log("[House] Continuous wicks "+wicks);
        if(study)Debug.Log("[House] Reference torch projection "+torch);
    }

    // Internal A/B switch. Use only the material verified by GalleryLighting
    // during assembly. Never turn on a missing or unverified specialization.
    static bool galleryPending;
    // Arrival may be the first scene. Wait for the actual machinery in
    // Windows instead of binding to the loading screen.
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
    static void ArmGalleryStudy()
    {
        galleryPending=IslandJourney.Flag("wi-study") && IslandJourney.Flag("wi-gallery-parallel");
    }

    static void StudyGallery()
    {
        galleryPending=false;
        var machine=WIMachinery.Current;
        if(machine && machine.paint!=null)
            foreach(var material in machine.paint)
            {
                if(!material || material.shader.name!="WitchIsland/Architecture/Depths_drum_s123" ||
                   !material.IsKeywordEnabled("WI_GALLERY39") || material.GetFloat("_WI_WindowReady")<.5f)continue;
                var branch=new UnityEngine.Rendering.LocalKeyword(material.shader,"WI_GALLERY39_PARALLEL");
                if(!branch.isValid)break;
                material.DisableKeyword("WI_GALLERY39");
                material.EnableKeyword(branch);
                Debug.Log("[Gallery] Parallel branch active on "+material.name);
                return;
            }
        Debug.LogWarning("[Gallery] Parallel study unavailable, retaining original lighting");
    }
#endif

    static Vector4[] NeutralPowers()
    {
        var result=new Vector4[PowerCount];
        for (int i=0;i<result.Length;++i) result[i]=Vector4.one;
        return result;
    }
    static void Set(int id,float value) => powers[id>>2][id&3]=value;
    static float Ease(float a,float b,float value) => SmoothStep(0f,1f,InverseLerp(a,b,value));
    static float Sine(double phase) => (float)System.Math.Sin(phase);
    static float Cosine(double phase) => (float)System.Math.Cos(phase);

    // Source scripts interpolate sRGB tint and energy independently. Interpolating
    // two premultiplied, linear endpoint colours loses the hue at mid-twilight.
    static Color Tint(int rgb) => new Color32((byte)(rgb>>16),(byte)(rgb>>8),(byte)rgb,255);
    static Vector4 Sun(int from,int to,float day,float night,float dusk)
    {
        Color c=Color.Lerp(Tint(from),Tint(to),dusk).linear*(PI*Lerp(day,night,dusk));
        return new Vector4(c.r,c.g,c.b,0f);
    }

    public static void Update(float night,float service,float balcony,float hatch)
    {
#if UNITY_STANDALONE_WIN && !UNITY_EDITOR
        if(galleryPending && WIMachinery.Current)StudyGallery();
#endif
        // Share the actor's double-precision clock. The authored frequencies
        // are floats. Converting elapsed seconds first would lose wick phases
        // in long sessions, particularly at the 29.124 rad/s torch harmonic.
        double t=Time.timeAsDouble;
        float kitchen=Ease(.046f,.808f,service);
        float clinic=Ease(.055f,.86f,balcony);
        // The service lamps are absent from the static grid because both
        // snapshots had the service door closed. Their values are absolute.
        Set(Doorway,kitchen*Lerp(.503f,.206f,night));
        Set(ReturnGlow,kitchen*.232f);
        Set(Spill,clinic>.005f ? clinic : 0f);
        Set(Threshold,Lerp(.162f,1f,clinic));
        Set(Refractory,1f+(.303f/.018f)*Ease(.01f,.767f,hatch));

        // Dining room, kitchen and clinic. Keep each flame's original phase
        // and intensity relative to its own exported endpoint energy.
        Set(Logs,(Lerp(.394f,.544f,night)+.046f*Sine(6.17f*t)+.036f*Cosine(11.319f*t)+.029f*Sine(17.3f*t))
                 /Lerp(LogsDay,LogsNight,night));
        Set(Range,(.699f+.074f*Sine(8.076f*t)+.073f*Cosine(14.263f*t))/Lerp(RangeDay,RangeNight,night));
        Set(Coals,(Lerp(.287f,.334f,night)+.032f*Sine(7.1f*t)+.021f*Cosine(13.673f*t)+.017f*Sine(17.11f*t))
                  /Lerp(CoalsDay,CoalsNight,night));
        for (int i=0;i<DiningWicks.Length;++i)
        {
            float energy=(.449f+.029f*Sine(t*6.21f+i*3.23f)+.024f*Sine(t*10.449f-i*6.117f))*DiningWicks[i];
            Set(DiningStart+i,energy/Lerp(DiningDay,DiningNight,night));
        }
        // The base clinic lights already fade from zero to their night value.
        for (int i=0;i<ClinicWicks.Length;++i)
        {
            float energy=(.573f+.026f*Sine(t*6.21f+i*3.23f)+.017f*Sine(t*10.44f-i*4.561f))*ClinicWicks[i];
            Set(ClinicStart+i,energy/ClinicNight);
        }
        foreach (var lamp in Pulses)
        {
            float k=lamp.phase;
            Set(lamp.id,1f+lamp.amount*(Sine(t*8.711f+k)+.456f*Sine(t*16.9f+3.27f*k)+.333f*Cosine(t*29.124f+k*.511f)));
        }
        // Shadow silhouettes use source-space angles. The same eased door
        // pose drives the moving leaf and the seven independent ray tests.
        GrilleAngles(out Vector4 four,out Vector4 three);
        if (sunAt<0f || !wardA.Equals(four) || !wardB.Equals(three))
        {
            Shader.SetGlobalVector(WardA,wardA=four);
            Shader.SetGlobalVector(WardB,wardB=three);
        }
        Vector4 openings=UpperOpenings();
        if (sunAt<0f || !upper.Equals(openings))
            Shader.SetGlobalVector(Upper,upper=openings);
        if (night!=sunAt)
        {
            SampleSuns(suns,night);
            Shader.SetGlobalVectorArray(SunColours,suns);
            sunAt=night;
        }
        Shader.SetGlobalVectorArray(RoomPowers,powers);
        // w=0 is uninitialised, 1 is normal exploration, 2 is pipe travel.
        // The inspection lamp follows the rendering eye only in the kiln.
        Shader.SetGlobalVector(RoomPose,new Vector4(kitchen,clinic,hatch,IslandSpace.InPipe?2f:1f));
    }
}
