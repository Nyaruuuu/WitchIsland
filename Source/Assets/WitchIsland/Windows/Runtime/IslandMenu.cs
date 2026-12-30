using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.UI;
using UnityEngine.UI;
using static UnityEngine.Mathf;
using Object=UnityEngine.Object;

public sealed class IslandMenu {
    readonly IslandJourney game;
    readonly IslandPreferences pref;
    readonly RectTransform root,overlay;
    readonly InputSystemUIInputModule bookInput;
    internal readonly IslandKeyPrompt key;
    public IslandFolio Folio {get;}
    bool pausedAudio,inputSuspended;
    float savedTime=1;
    public bool Open=>overlay.gameObject.activeSelf;
    public GameObject Root=>root.gameObject;
    // Overrides last for one pause only. They never enter PlayerPrefs.
    int gate=-1,platform=-1;
    internal int GateChoice=>gate>=0?gate:(game.machinery.gateTarget>.5f?0:1);
    internal int PlatformChoice=>platform>=0?platform:game.Destination;
    internal bool Reserve(int id){
        if(!Open||!Folio.Accepting||id<0||id>=16)return false;
        var m=game.machinery;
        if(id<2){
            if(m.gateFraction!=m.gateTarget)return false;
            gate=id;
        }else{
            if(m.busy)return false;
            platform=id-2;
        }
        return true;
    }
    public IslandMenu(IslandJourney j){
        game=j;pref=j.preferences;
        var o=new GameObject("Thorn & Rose",typeof(RectTransform),typeof(Canvas),typeof(IslandScreenScale),typeof(GraphicRaycaster));
        root=o.GetComponent<RectTransform>();
        var canvas=o.GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceOverlay;canvas.sortingOrder=10;
        var scaling=o.GetComponent<CanvasScaler>();
        scaling.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaling.referenceResolution=new Vector2(1920,1080);scaling.screenMatchMode=CanvasScaler.ScreenMatchMode.Expand;
        if(!EventSystem.current){
            var es=new GameObject("Input",typeof(EventSystem),typeof(InputSystemUIInputModule));
            es.transform.SetParent(root,false);
            bookInput=es.GetComponent<InputSystemUIInputModule>();
            if(bookInput.actionsAsset==null)bookInput.AssignDefaultActions();
        }
        key=new IslandKeyPrompt(root);
        overlay=Stretch(root,"Curtain");
        overlay.gameObject.AddComponent<Image>().color=Color.clear;
        Folio=new IslandFolio(game,this,root,overlay);
        overlay.gameObject.SetActive(false);
    }
    static RectTransform Container(Transform parent,string name,float x,float y,float w,float h){
        var t=new GameObject(name,typeof(RectTransform)).GetComponent<RectTransform>();
        t.SetParent(parent,false);t.anchoredPosition=new Vector2(x,y);t.sizeDelta=new Vector2(w,h);return t;
    }
    static RectTransform Stretch(Transform parent,string name){
        var t=Container(parent,name,0,0,0,0);t.anchorMin=Vector2.zero;t.anchorMax=Vector2.one;
        t.offsetMin=t.offsetMax=Vector2.zero;return t;
    }
    void Stop(bool value){
        bool previous=Open;
        overlay.gameObject.SetActive(value);
        key.Hide();
        if(!previous&&value){
            savedTime=Time.timeScale;pausedAudio=AudioListener.pause;
            Time.timeScale=0;AudioListener.pause=true;
        }else if(previous&&!value){
            Time.timeScale=savedTime;AudioListener.pause=pausedAudio;
        }
        game.CursorState(value||game.AtPanel);
        if(EventSystem.current)EventSystem.current.SetSelectedGameObject(null);
    }
    internal void SuspendInput(){
        key.Hide();
        Folio.CancelGesture();
        // Only our own default module may be reset. It releases cached
        // presses, drags and submit actions without replacing the menu.
        if(Open&&bookInput&&bookInput.enabled){
            inputSuspended=true;
            bookInput.enabled=false;
        }
    }
    internal void ResumeInput(){
        if(!inputSuspended)return;
        inputSuspended=false;
        if(bookInput)bookInput.enabled=true;
    }
    public void Pause()=>Read(false);
    internal void Read(bool animated){
        if(Folio.Open)return;
        gate=platform=-1;
        Stop(true);
        Folio.Begin(animated);
    }
    public void Close(){
        if(!Open)return;
        pref.Save();
        Folio.End();
        Stop(false);
        // Only a completed fold or successful travel resumes the world.
        // A reversed animation, bookmark or lost window cannot dispatch.
        int g=gate,n=platform;
        gate=platform=-1;
        if(g>=0)game.machinery.RequestGate(g==0);
        if(n>=0)game.DispatchStage(n);
    }
    internal void Arrived()=>Close();
    // Windows may deliver the whole switch chord before its focus event,
    // or the release of a modifier in the same update as the Tab edge.
    static bool Chord(UnityEngine.InputSystem.Controls.ButtonControl key)=>
        key.isPressed||key.wasPressedThisFrame||key.wasReleasedThisFrame;
    static bool ToggleBook(Keyboard k)=>k!=null&&k.tabKey.wasPressedThisFrame&&
        !Chord(k.leftAltKey)&&!Chord(k.rightAltKey)&&!Chord(k.leftMetaKey)&&!Chord(k.rightMetaKey)&&
        !Chord(k.leftCtrlKey)&&!Chord(k.rightCtrlKey);
    public bool Poll(){
        var k=Keyboard.current;
        if(ToggleBook(k)){
            if(Folio.Open)Folio.Toggle();else Read(true);
            return true;
        }
        if(Folio.Open){Folio.Navigate(k,Mouse.current);return true;}
        return false;
    }
    public static string Name(string tag,Vector3 p){
        switch(tag){
            case "H":
                // The upper landing and three flights share the lobby's
                // sector. Only a sliver of the top sill has a stair tag.
                if(p.y>.052f&&p.x> -2.348f&&p.x<6.729f&&p.z> -2.357f&&p.z<5.044f)
                    return "楼梯间";
                return p.z>5.0525f?"会客厅":"玄关大厅";
            case "A":return "审判庭";
            case "D":return p.z>9.875f?"厨房":"食堂";
            case "E":return "彩窗长廊";
            case "K":return "仓库";
            case "G":return "中庭";
            case "M":return "医务室";
            case "W":return "淋浴房";
            // R and S are assembly groups. The separate rooms behind
            // these doors use the same names as their interaction text.
            case "R":
                if(p.z< -4.539f)return "南廊";
                return p.x< -13.78f?"备品间":"接客室";
            case "P":return "回廊";
            case "L":return "西廊";
            case "S":
                if(p.x< -33.09f)return "杂物处";
                if(p.x> -23.36f&&p.x< -16.29f)return "盥洗室";
                return p.z>15.807f?"日光房":"北廊";
            case "B":return "地下回廊";
            case "U":return "二楼回廊";
            case "studio":return "画室";
            case "salon":return "娱乐室";
            case "library":return "图书室";
            case "gaol":return "牢房";
            case "cell":return "惩罚室";
            case "kiln":return "焚烧炉";
            case "pipe":return "滑槽";
            case "stair":return "楼梯间";
            case "cold":return "冷冻室";
            case "shaft":return "升降井";
            case "cage":return "升降机";
            case "works":return "操作室";
            case "flume":return "拱顶水道";
            case "magazine":case "gallery":return "保管库";
            case "cabin":return IslandSpace.CabinIndex(p) switch {0=>"火精之室",1=>"水精之室",_=>"地精之室"};
            default:
                if(p.y>85)return "荆棘环岛";
                if(IslandSpace.InLake(p))return IslandSpace.Frozen?"冰封湖畔":"森林湖畔";
                if(p.z>44&&p.z<62&&p.x>24&&p.x<60)return "林间招待所";
                if(new Vector2(p.x-174,p.z-110).sqrMagnitude<180)return "林间树屋";
                if(Abs(p.z-171)<6&&Abs(p.x)<33)return "北谷吊桥";
                if(p.y< -52)return "断崖与海";
                return "玫瑰监牢";
        }
    }
    public void Dispose(){
        Folio.Dispose();
        if(root)Object.Destroy(root.gameObject);
    }
}
