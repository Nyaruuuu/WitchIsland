using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;
using Cue=FolioSound.Cue;
using Object=UnityEngine.Object;

// One unscaled timeline; the world keeps its own clocks. The native
// canvas draws the settled spread at display resolution. Only an opening,
// closing or turning leaf needs a transient print of either spread.
public sealed partial class IslandFolio {
    readonly IslandJourney game;
    readonly IslandMenu menu;
    readonly IslandPreferences preferences;
    readonly RectTransform host,root;
    readonly Tag[] tags=new Tag[6];
    readonly CanvasGroup[] paper=new CanvasGroup[6];
    readonly int[] chosen=new int[6];
    const float BookScale=.579f,OpenTime=.540f,CloseTime=.380f,PageTime=.287f;
    // Align the existing clips' main contacts with the ends of the hinge stroke.
    const float SpreadAt=IslandFolioLeaf.HingeStart, SettleAt=1-.100f/OpenTime,
                LatchAt=IslandFolioLeaf.HingeStart+.030f/CloseTime;
    CanvasGroup book,nav,binding;
    RawImage fall,underlay;
    Image shade;
    Image burn;
    IslandFolioLeaf boards,surface,print,penumbra,outgoing,incoming;
    Font face;
    FolioSound sound;
    IslandFolioShelf shelf;
    public IslandFolioShelf Shelf=>shelf??=new IslandFolioShelf();
    internal FolioSound Sfx=>sound??=new FolioSound(host);
    public bool Open=>root.gameObject.activeSelf;
    internal int Page=>page;
    internal int Current=>chosen[page];
    internal int Generation{get;private set;}
    internal bool Accepting=>Open&&!closing&&arrival==null&&game.WindowInputReady;
    internal bool Settled=>Open&&!closing&&progress>=1&&travel>=1&&popupMix>=1;
    internal Modal Dialog=>modal;
    internal int settingRow,revision=-1;
    int page=Evidence,hot=-1;
    Modal modal;
    bool closing,built,choice,backwards;
    float progress,travel,popupMix;
    Vector2 hoverOrigin,pressPoint;
    double clicked,repeatAt;
    int pendingPress=-1,repeatKey;
    bool mouseReady;
    static Vector2 MouseHere=>Mouse.current?.position.ReadValue()??Vector2.zero;
    internal float Extent=>progress;
    internal float Turning=>travel;

    public IslandFolio(IslandJourney g,IslandMenu owner,RectTransform outer,RectTransform parent){
        game=g;menu=owner;host=outer;preferences=g.preferences;
        root=Box(parent,"Witch Folio",0,0,1920,1080);
        root.anchorMin=root.anchorMax=new Vector2(.5f,.5f);
        root.anchoredPosition=Vector2.zero;
        root.gameObject.SetActive(false);
        root.gameObject.AddComponent<IslandFolioPulse>().book=this;
    }
    internal void Dispose(){
        ReleasePrints();
        if(bed)Object.Destroy(bed.gameObject);
        if(studio)Object.Destroy(studio);
        sheets.Clear();
    }
    // Build the dormant print tree while the island is being prepared.
    // Texture and font IO must not be charged to the first Tab press.
    internal void Prepare(){
        if(!built)Build();
        Plate("Binding");Plate("TagOn");
        _=Shelf;
        _=Sfx;
    }
    internal void Begin(bool animated){
        if(!built)Build();
        // Begin is a new reading session. Reversing a fold or returning
        // from another window never calls it. Keep the shelf and preferences.
        Array.Clear(chosen,0,chosen.Length);
        page=Evidence;LeafIndex=settingRow=spot=0;
        pendingPress=-1;arrival=null;
        closing=false;modal=Modal.None;hot=-1;
        progress=animated?0:1;
        root.gameObject.SetActive(true);
        if(animated)Sfx.Play(Cue.Open);
        Enter(page,false);
        if(!animated)Settle();
    }
    internal void End(){
        ++Generation;
        arrival=null;modal=Modal.None;closing=false;repeatKey=0;
        Show(root,false);
        // Only a normal fold reuses these graphics. During player shutdown
        // the canvas can already be gone when the journey returns the prints.
        if(built){
            print.Pose(null,1);outgoing.Pose(null,1);incoming.Pose(null,1);
        }
        ReleasePrints();
    }
    IslandFolioLeaf Mesh(IslandFolioLeaf.Face part){
        var f=Box(book.transform,part.ToString(),960,540,2520,1672).gameObject.AddComponent<IslandFolioLeaf>();
        f.raycastTarget=false;f.face=part;
        return f;
    }
    void Build(){
        face=Resources.Load<Font>("Folio/NotoSerifSC-SemiBold");
        if(!face)throw new InvalidOperationException("Folio typeface unavailable");
        shade=Rect(root,"Reading shade",960,540,6144,3456,new Color(.05f,.027f,.046f,0));
        book=Panel(root,"Binding",960,534);
        Scale(book,BookScale,BookScale);
        fall=Print(book.transform,"Fall",964,587,2560,2165,new Color(.034f,.018f,.026f,.85f));
        nav=Panel(book.transform,"Paper tabs");
        for(int i=0;i<6;i++)tags[i]=Bookmark(i);
        boards=Mesh(IslandFolioLeaf.Face.Stock);
        surface=Mesh(IslandFolioLeaf.Face.Paper);
        print=Mesh(IslandFolioLeaf.Face.Print);
        binding=Panel(book.transform,"Spreads");
        underlay=Print(binding.transform,"Leaves",960,540,1920,IslandFolioLeaf.Trim);
        Show(underlay,false);
        for(int n=0;n<6;n++){
            paper[n]=Panel(binding.transform,Titles[n]);Show(paper[n],false);
        }
        BuildReader(binding.transform);
        BuildMap(paper[Maps].transform);
        BuildSettings(paper[Options].transform);

        penumbra=Mesh(IslandFolioLeaf.Face.Penumbra);
        outgoing=Mesh(IslandFolioLeaf.Face.Before);
        incoming=Mesh(IslandFolioLeaf.Face.After);
        BuildDialog();
        burn=Rect(root,"Transit",960,540,4200,2140,Coal);
        built=true;
    }
    // New navigations replace the previous destination, even if the old
    // animation was interrupted. No delayed input or queued page callbacks.
    bool Capture(bool animate){
        if(!animate||progress<1)return false;
        travel=1;
        Fade(binding,1);
        Contents(1);
        Impression(ref before);
        return true;
    }
    void Unbind(bool leafTurn,bool soundLeaf=true){
        if(soundLeaf&&leafTurn)Sfx.Play(Cue.Leaf,backwards);
        Contents(1);
        if(leafTurn)Impression(ref after);
        fresh=false;
        Paint(0);
    }
    static bool Reading(int n)=>n is Evidence or People or Rules or Notes;
    internal void Enter(int next,bool animate=true){
        if(!Accepting||next<0||next>Options)return;
        if(next==page&&animate)return;
        bool leafTurn=Capture(animate);
        int from=page;
        NewContext();
        if(page==Options&&next!=Options)preferences.Save();
        page=next;
        backwards=page<from;
        modal=Modal.None;hot=-1;
        travel=leafTurn?0:1;popupMix=1;
        Show(promptGroup,false);
        for(int i=0;i<paper.Length;i++)Show(paper[i],i==page);
        Show(reader,Reading(page));
        SetTabs();
        switch(page){
            case Maps: OpenMap();break;
            case Options: OpenSettings();break;
            default: OpenArticle(false);break;
        }
        Unbind(leafTurn,animate);
    }
    internal void Toggle(){
        if(!Open||arrival!=null)return;
        closing=!closing;
        NewContext();
        if(closing){
            if(modal!=Modal.None){modal=Modal.None;Show(promptGroup,false);}
            travel=1;
            fresh=false;
        }
        Sfx.Play(closing?Cue.Close:Cue.Open);
    }
    internal void Back(){
        if(!Accepting)return;
        if(modal!=Modal.None){Dismiss();return;}
    }
    internal void Tick(float dt){
        if(!Open||game.WindowSuspended)return;
        if(closing&&progress<=0){
            if(arrival!=null)CompleteTravel();
            else menu.Close();
            return;
        }
        float start=progress;
        progress=MoveTowards(progress,closing?0:1,dt/(closing?CloseTime:OpenTime));
        if(!closing&&start<SpreadAt&&progress>=SpreadAt)Sfx.Play(Cue.Unfold);
        if(!closing&&start<SettleAt&&progress>=SettleAt)Sfx.Play(Cue.Settle);
        if(closing&&start>LatchAt&&progress<=LatchAt)Sfx.Play(Cue.Latch);
        travel=MoveTowards(travel,1,dt/PageTime);
        popupMix=MoveTowards(popupMix,1,dt/.151f);
        if(Reading(page)&&revision!=Shelf.Revision)OpenArticle(false);
        Paint(dt);
    }
    internal void Settle(){
        progress=closing?0:1;travel=popupMix=1;Paint(1);
    }
    void Contents(float dt){
        if(page==Options)PaintSettings(dt);

    }
    void Paint(float dt){
        float t=progress;
        // Use the same spatial path in both directions. A short push
        // accelerates the spine as it crosses the lower edge, then the
        // remaining lift eases away while the boards finish unfolding.
        float tail=1-t;
        float drop=tail*tail*tail*(1+t*(1.72f-.56f*t));
        Place(book,960,534+1174*drop);
        shade.color=With(shade.color,.248f*Ease(t*1.82f));
        float edge=Sin(IslandFolioLeaf.Angle(t));
        Scale(fall,.14f+.86f*edge,1);
        boards.Pose(Plate("Binding"),t);
        PaintTabs(dt,t);
        Contents(dt);
        bool lifting=t<1;
        bool turning=!lifting&&travel<1;
        Show(penumbra,turning);Show(outgoing,turning);Show(incoming,turning);
        if(lifting){
            if(!fresh&&t>=SpreadAt){
                Fade(binding,1);
                Impression(ref after);
                fresh=true;
            }
            print.Pose(fresh?after:null,t);
        }else if(turning){
            penumbra.Pose(Plate("Binding"),1,travel,backwards);
            outgoing.Pose(before,1,travel,backwards);
            incoming.Pose(after,1,travel,backwards);
        }else fresh=false;
        Show(print,lifting&&fresh);
        Show(surface,!lifting||!fresh);
        if(!lifting||!fresh)surface.Pose(Plate("Leaves"),t);
        Fade(binding,lifting?0:1);
        binding.blocksRaycasts=!closing&&t>=.93f&&modal==Modal.None;
        if(modal!=Modal.None)PaintDialog();
        if(arrival!=null){
            Show(burn,true);burn.color=With(Coal,Ease((1-t)*1.85f));
        }else Show(burn,false);
    }

    GameObject studio;
    Camera press;
    Canvas bed;
    RenderTexture before,after;
    bool fresh;
    void Impression(ref RenderTexture printout){
        if(!studio){
            studio=new GameObject("Folio | print camera",typeof(Camera)){hideFlags=HideFlags.HideAndDontSave};
            studio.transform.position=new Vector3(0,8192,0);
            press=studio.GetComponent<Camera>();
            press.enabled=false;press.clearFlags=CameraClearFlags.SolidColor;
            press.backgroundColor=Ink;press.useOcclusionCulling=false;press.allowHDR=false;
            press.allowMSAA=false;press.nearClipPlane=.01f;press.farClipPlane=2;
            press.cullingMask=1;
            bed=new GameObject("Typesetting bed",typeof(RectTransform),typeof(Canvas)).GetComponent<Canvas>();
            bed.hideFlags=HideFlags.HideAndDontSave;
            bed.renderMode=RenderMode.ScreenSpaceCamera;bed.worldCamera=press;bed.planeDistance=1;
            bed.gameObject.SetActive(false);
        }
        int w=Clamp(Screen.width/16*16,1536,2560);
        if(!printout||!printout.IsCreated()||printout.width!=w){
            if(printout)RenderTexture.ReleaseTemporary(printout);
            printout=RenderTexture.GetTemporary(w,RoundToInt(w*IslandFolioLeaf.Trim/1920f),24,RenderTextureFormat.ARGB32,RenderTextureReadWrite.sRGB);
            printout.filterMode=FilterMode.Bilinear;printout.wrapMode=TextureWrapMode.Clamp;
        }
        var target=RenderTexture.active;
        var r=Rt(binding);
        int index=r.GetSiblingIndex();
        try{
            press.targetTexture=printout;
            bed.gameObject.SetActive(true);
            bed.scaleFactor=printout.width/1920f;
            Show(underlay,true);
            r.SetParent(bed.transform,false);
            Place(r,960,IslandFolioLeaf.Trim*.5f);
            Canvas.ForceUpdateCanvases();
            press.Render();
        }finally{
            r.SetParent(book.transform,false);
            r.SetSiblingIndex(index);Place(r,960,540);
            Show(underlay,false);
            bed.gameObject.SetActive(false);
            press.targetTexture=null;RenderTexture.active=target;
            Canvas.ForceUpdateCanvases();
        }
    }
    void ReleasePrints(){
        if(!built)return;
        fresh=false;
        if(before){RenderTexture.ReleaseTemporary(before);before=null;}
        if(after){RenderTexture.ReleaseTemporary(after);after=null;}
    }
    void ClearHover(){
        hoverOrigin=MouseHere;mouseReady=false;
    }
    void NewContext(){
        ++Generation;repeatKey=0;fresh=false;ClearHover();
    }
    internal void CancelGesture(){
        // Invalidate pending clicks/drags and held-key repeat only. Keep
        // the printed page, any confirmation and both motion clocks intact.
        ++Generation;pendingPress=-1;repeatKey=0;hot=machineHover=-1;
        ClearHover();
    }
    internal bool MayHover(Vector2 at){
        if(!Accepting||travel<.81f||progress<.85f)return false;
        if(!mouseReady&&(at-hoverOrigin).sqrMagnitude>2)mouseReady=true;
        return mouseReady;
    }
    internal bool PermitPress(Vector2 at){
        // A new view must not inherit the second press of a double-click
        // from the view that just went away.
        return Accepting&&(pendingPress<0||pendingPress==Generation||Time.unscaledTimeAsDouble-clicked>.264||(at-pressPoint).sqrMagnitude>49);
    }
    internal void ClickAt(Vector2 at){
        pressPoint=at;clicked=Time.unscaledTimeAsDouble;pendingPress=Generation;
    }
    int Repeated(Keyboard k){
        var keys=arrows;
        int held=0;
        for(int i=0;i<keys.Length;i++){
            var key=k[keys[i]];
            if(key.wasPressedThisFrame){
                repeatAt=Time.unscaledTimeAsDouble+.355;repeatKey=i+1;
                return 1+(i%4);
            }
            if(key.isPressed)held=i+1;
        }
        if(held==0){repeatKey=0;return 0;}
        if(held!=repeatKey||Time.unscaledTimeAsDouble<repeatAt)return 0;
        repeatAt=Time.unscaledTimeAsDouble+(page==Options&&settingRow<3?.061:.114);
        return 1+((held-1)%4);
    }
    static readonly Key[] arrows={Key.UpArrow,Key.DownArrow,Key.LeftArrow,Key.RightArrow,Key.W,Key.S,Key.A,Key.D};
    internal void Navigate(Keyboard k,Mouse m){
        if(!Accepting)return;
        if(k?.backspaceKey.wasPressedThisFrame==true||m?.rightButton.wasPressedThisFrame==true){Back();return;}
        float wheel=m==null?0:m.scroll.ReadValue().y;
        bool confirm=k!=null&&(k.enterKey.wasPressedThisFrame||k.numpadEnterKey.wasPressedThisFrame||k.spaceKey.wasPressedThisFrame);
        // A bookmark is the sole chapter selector. Turning a printed
        // leaf never changes a chapter or commits a settings operation.
        int move=k!=null&&(modal!=Modal.None||page==Options&&Current==0)?Repeated(k):0;
        if(modal!=Modal.None){
            if(move!=0){ClearHover();ChooseAnswer(!choice);return;}
            if(confirm)ConfirmDialog(choice);
            return;
        }
        bool prev=k?.qKey.wasPressedThisFrame==true,next=k?.eKey.wasPressedThisFrame==true;
        if(prev!=next){
            ClearHover();
            Browse(prev?-1:1);
            return;
        }
        if(page==Options&&Current==0){
            if(move!=0||confirm||wheel!=0)ClearHover();
            SettingsInput(move,wheel>0?-1:wheel<0?1:0,confirm);
            return;
        }
        if(page==Maps){
            // These affect only the selected destination on this drawing.
            if(wheel!=0){ClearHover();SelectSpot(spot+(wheel>0?-1:1));}
            if(confirm)Ask(Modal.Travel);
        }
    }
}
