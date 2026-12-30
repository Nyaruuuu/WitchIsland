using System;
using System.IO;
using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

// Unity owns the two-second intro. The indicator belongs only to this
// loading scene, and leaves with it on single-mode scene activation.
[RequireComponent(typeof(Camera))]
public sealed class IslandArrival:MonoBehaviour {
    ThreadPriority priority;
    int upload;
    // In a loading study only. Keep timestamps in memory until the first
    // completed world frame. There is no synthetic progress clock.
    static System.Collections.Generic.List<(string phase,double time,float loaded)> events;
    static string setup;
    static void Note(string step,float loaded){
        events?.Add((step,Time.realtimeSinceStartupAsDouble,loaded));
    }
    internal static void Startup(string step){
        if(events!=null)Note(step,1);
    }
    internal static void WorldReady(){
        if(events!=null)Note("world",1);
    }
    internal static void ReceivedFrame(string folder){
        if(events==null)return;
        Note("readback",1);
        using var file=new StreamWriter(Path.Combine(folder,"arrival.csv"));
        file.WriteLine("stage,uptime_s,elapsed_s,interval_ms,loaded,priority,upload_ms,buffer_mb,stream_profile");
        double begin=events[0].time,previous=begin;
        foreach(var e in events){
            file.WriteLine(FormattableString.Invariant($"{e.phase},{e.time:F6},{e.time-begin:F6},{(e.time-previous)*1000:F4},{e.loaded:F7},{setup}"));
            previous=e.time;
        }
        events=null;
    }
    RectTransform spinner;
    Texture2D arc;
    double started;
    // One small, antialiased white stroke with round ends. The transparent
    // centre and gap let the black camera clear show through.
    static Texture2D SpinnerArc(){
        const int n=96;
        const float radius=38f,halfWidth=4.5f;
        var image=new Texture2D(n,n,TextureFormat.RGBA32,false){
            name="Loading arc",wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Bilinear
        };
        var pixels=new Color32[n*n];
        const float gap=.63f;
        float tx=radius*Mathf.Cos(gap),ty=radius*Mathf.Sin(gap);
        for(int y=0;y<n;y++)for(int x=0;x<n;x++){
            float u=x+.5f-n*.5f,v=Mathf.Abs(y+.5f-n*.5f);
            float distance=(v*tx>=u*ty)?Mathf.Abs(Mathf.Sqrt(u*u+v*v)-radius):
                Mathf.Sqrt((u-tx)*(u-tx)+(v-ty)*(v-ty));
            pixels[y*n+x]=new Color32(255,255,255,(byte)Mathf.RoundToInt(255f*Mathf.Clamp01(halfWidth+.5f-distance)));
        }
        image.SetPixels32(pixels);
        image.Apply(true,true);
        return image;
    }
    void ShowLoading(){
        var canvas=new GameObject("Loading",typeof(RectTransform),typeof(Canvas)).GetComponent<Canvas>();
        canvas.transform.SetParent(transform,false);
        canvas.renderMode=RenderMode.ScreenSpaceOverlay;
        var text=new GameObject("Label",typeof(RectTransform),typeof(Text)).GetComponent<Text>();
        text.transform.SetParent(canvas.transform,false);
        text.raycastTarget=false;
        text.font=Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
        float scale=Mathf.Min(Screen.width/1920f,Screen.height/1080f);
        int em=Mathf.Max(14,Mathf.RoundToInt(20f*scale));
        text.fontSize=em;
        text.alignment=TextAnchor.MiddleRight;
        text.color=Color.white;
        text.supportRichText=false;
        text.horizontalOverflow=HorizontalWrapMode.Overflow;
        text.verticalOverflow=VerticalWrapMode.Overflow;
        text.text="Loading...";
        var rect=text.rectTransform;
        rect.anchorMin=rect.anchorMax=Vector2.right;
        rect.pivot=new Vector2(1,.5f);
        rect.anchoredPosition=new Vector2(-Mathf.Round(2.1f*em),Mathf.Round(1.9f*em));
        rect.sizeDelta=new Vector2(Mathf.Ceil(text.preferredWidth),em*2f);
        var icon=new GameObject("Spinner",typeof(RectTransform),typeof(RawImage)).GetComponent<RawImage>();
        icon.transform.SetParent(canvas.transform,false);
        icon.texture=arc=SpinnerArc();
        icon.raycastTarget=false;
        spinner=icon.rectTransform;
        spinner.anchorMin=spinner.anchorMax=Vector2.right;
        spinner.sizeDelta=Vector2.one*Mathf.Round(em*1.18f);
        spinner.anchoredPosition=rect.anchoredPosition-Vector2.right*(rect.sizeDelta.x+Mathf.Round(em*1.08f));
        // Use the book's existing CJK face. The loading scene removes this
        // label with its own canvas when the island takes over.
        var credit=new GameObject("FanWork",typeof(RectTransform),typeof(UnityEngine.UI.Text)).GetComponent<UnityEngine.UI.Text>();
        credit.transform.SetParent(canvas.transform,false);
        credit.raycastTarget=false;
        credit.font=Resources.Load<Font>("Folio/NotoSerifSC-SemiBold");
        credit.fontSize=em;
        credit.alignment=TextAnchor.MiddleCenter;
        credit.color=Color.white;
        credit.supportRichText=false;
        credit.horizontalOverflow=HorizontalWrapMode.Overflow;
        credit.verticalOverflow=VerticalWrapMode.Overflow;
        credit.text="非官方同人作品　/　非公式のファンメイド作品";
        var line=credit.rectTransform;
        line.anchorMin=line.anchorMax=new Vector2(.5f,0f);
        line.pivot=new Vector2(.5f,.5f);
        line.sizeDelta=new Vector2(Mathf.Ceil(credit.preferredWidth)+em,em*2f);
        line.anchoredPosition=new Vector2(0,rect.anchoredPosition.y);
        started=Time.realtimeSinceStartupAsDouble;
    }
    void Update(){
        if(spinner)spinner.localRotation=Quaternion.Euler(0,0,-360f*(float)((Time.realtimeSinceStartupAsDouble-started)%1.0));
    }
    IEnumerator Start(){
        bool testing=IslandJourney.Flag("wi-study");
        priority=Application.backgroundLoadingPriority;
        upload=QualitySettings.asyncUploadTimeSlice;
        Application.runInBackground=testing;
        bool measure=testing&&IslandJourney.Flag("wi-load-clock");
        if(testing&&!measure&&!IslandJourney.Flag("wi-loading")){
            Time.captureDeltaTime=1f/60;
            SceneManager.LoadScene(1,LoadSceneMode.Single);
            yield break;
        }
        // With the standalone archive the early texture pages dominate
        // streaming time. Preserve the established upload budget.
        // Keep the original combinations available to compare on device.
        bool baseline=measure&&(IslandJourney.Flag("wi-load-baseline")||
            IslandJourney.Flag("wi-load-medium")||IslandJourney.Flag("wi-upload-fast"));
        Application.backgroundLoadingPriority=baseline?ThreadPriority.High:ThreadPriority.Normal;
        if(!baseline&&upload>6)QualitySettings.asyncUploadTimeSlice=6;
        if(measure){
            if(IslandJourney.Flag("wi-load-medium"))Application.backgroundLoadingPriority=ThreadPriority.Normal;
            if(IslandJourney.Flag("wi-upload-fast"))QualitySettings.asyncUploadTimeSlice=6;
            events=new(512);
            setup=$"{Application.backgroundLoadingPriority},{QualitySettings.asyncUploadTimeSlice},{QualitySettings.asyncUploadBufferSize},"+
                (baseline?"control":"native");
            Note("start",0);
        }
        Application.targetFrameRate=60;QualitySettings.vSyncCount=0;
        ShowLoading();
        // Submit the first UI batch before starting scene I/O. Otherwise the
        // default UI material and font can resolve behind the island archive
        // and stall the first render until streaming is already complete.
        yield return new WaitForEndOfFrame();
        var begin=Time.realtimeSinceStartupAsDouble;
        if(measure)Note("request",0);
        var load=SceneManager.LoadSceneAsync(1,LoadSceneMode.Single);
        load.allowSceneActivation=false;
        while(load.progress<.9f){
            if(measure)Note("loading",Mathf.Clamp01(load.progress/.9f));
            yield return null;
        }
        if(measure)Note("complete",1);
        Debug.Log($"[Witch Island] World streamed in {Time.realtimeSinceStartupAsDouble-begin:F2}s");
        if(measure)Note("activation",1);
        load.allowSceneActivation=true;
    }
    void OnDestroy(){
        if(arc)Destroy(arc);
        Application.backgroundLoadingPriority=priority;
        if(upload>0&&QualitySettings.asyncUploadTimeSlice!=upload)QualitySettings.asyncUploadTimeSlice=upload;
    }
}
