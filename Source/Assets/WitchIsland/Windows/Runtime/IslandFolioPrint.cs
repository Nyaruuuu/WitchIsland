using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;
using Cue=FolioSound.Cue;
using Object=UnityEngine.Object;

// A live 1920 x 1080 print area inside the 1920 x 1344 trim. Coordinates are in
// printer's space (x right, y down). The exploration scaler owns pixel size.
public sealed partial class IslandFolio {
    internal const int Evidence=0, People=1, Maps=2, Rules=3, Notes=4, Options=5;
    internal enum Modal { None, Travel, Reset, Quit }
    internal static readonly string[] Titles={"证物","人物","地图","规定","记录","设置"};
    static Color Hex(string value){ColorUtility.TryParseHtmlString("#"+value,out Color c);return c;}
    static readonly Color Paper=Hex("C7B8B4"),Ink=Hex("2C2123"),Dull=Hex("5B4345"),
        Chalk=Hex("FFF2E9"),Rose=Hex("FF8EAA"),Blood=Hex("841D3B"),Coal=Hex("271E22");
    static Color With(Color value,float alpha){value.a=alpha;return value;}
    static float Ease(float f){f=Clamp01(f);return f*f*(3-2*f);}
    static float Out(float f){float t=1-Clamp01(f);return 1-t*t*t;}
    static void Show(Component x,bool show){if(x&&x.gameObject.activeSelf!=show)x.gameObject.SetActive(show);}
    static void Fade(CanvasGroup g,float t){if(g&&Abs(g.alpha-t)>.0001f)g.alpha=t;}
    static RectTransform Rt(Component c)=>c.transform as RectTransform;
    static Vector2 V(float x,float y)=>new(x,-y);
    static RectTransform Box(Transform parent,string name,float x,float y,float w,float h){
        var o=new GameObject(name,typeof(RectTransform));
        var r=o.GetComponent<RectTransform>();
        r.SetParent(parent,false);
        r.anchorMin=r.anchorMax=new Vector2(0,1);r.pivot=new Vector2(.5f,.5f);
        r.anchoredPosition=V(x,y);r.sizeDelta=new Vector2(w,h);
        return r;
    }
    static CanvasGroup Panel(Transform parent,string name,float x=960,float y=540,float w=1920,float h=1080)
        =>Box(parent,name,x,y,w,h).gameObject.AddComponent<CanvasGroup>();
    static void Fill(RectTransform r){
        r.anchorMin=Vector2.zero;r.anchorMax=Vector2.one;r.offsetMin=r.offsetMax=Vector2.zero;
    }
    static void Turn(Component target,float degrees)=>target.transform.localRotation=Quaternion.Euler(0,0,degrees);
    static void Scale(Component target,float x,float y)=>target.transform.localScale=new Vector3(x,y,1);
    static void Place(Component target,float x,float y)=>Rt(target).anchoredPosition=V(x,y);
    static Image Rect(Transform parent,string name,float x,float y,float w,float h,Color c,bool hit=false){
        var t=Box(parent,name,x,y,w,h).gameObject.AddComponent<Image>();
        t.color=c;t.raycastTarget=hit;return t;
    }
    readonly Dictionary<string,Texture2D> sheets=new(StringComparer.Ordinal);
    Texture2D Plate(string id){
        if(!sheets.TryGetValue(id,out var t)){
            t=Resources.Load<Texture2D>("Folio/"+id);
            if(!t)throw new InvalidOperationException("Missing folio plate "+id);
            sheets.Add(id,t);
        }
        return t;
    }
    RawImage Print(Transform parent,string id,float x,float y,float w,float h,Color? tint=null){
        var r=Box(parent,id,x,y,w,h).gameObject.AddComponent<RawImage>();
        r.texture=Plate(id);r.raycastTarget=false;r.color=tint??Color.white;
        return r;
    }
    static Rect Art(int i)=>new((i%3)/3f+.002f,1-(i/3+1)/2f+.003f,1f/3-.004f,.494f);
    RawImage Glyph(Transform parent,int which,float x,float y,float size){
        var g=Print(parent,"Emblems",x,y,size,size);
        g.uvRect=Art(which);return g;
    }
    Text Type(Transform p,string words,float x,float y,float w,float h,int size,Color c,
        TextAnchor align=TextAnchor.MiddleCenter,bool shadow=false){
        var t=Box(p,"Type",x,y,w,h).gameObject.AddComponent<Text>();
        t.raycastTarget=false;t.font=face;t.alignByGeometry=true;t.supportRichText=false;
        t.horizontalOverflow=HorizontalWrapMode.Overflow;t.verticalOverflow=VerticalWrapMode.Overflow;
        t.fontSize=size;t.alignment=align;t.color=c;t.text=words;
        if(shadow)Stroke(t);
        return t;
    }
    static void Stroke(Text t){
        var s=t.gameObject.AddComponent<Shadow>();s.effectColor=new Color(.03f,.01f,.02f,.92f);
        s.effectDistance=new Vector2(1.5f,-2);s.useGraphicAlpha=true;
    }
    // Small pieces of letterpress furniture, shared by every section.
    void Rule(Transform p,float x,float y,float width,float alpha=.74f){
        Print(p,"Fleuron",x,y,width,Max(32,width*.14f),With(Ink,alpha));
    }
    Text Heading(Transform p,string title,float x,float y,int size=54,float line=510){
        var t=Type(p,title,x,y,770,103,size,Ink);
        Rule(p,x,y+size*1.13f,line);
        return t;
    }
    RawImage StrokeLine(Transform p,float x,float y,float width,Color c,float height=12)
        =>Print(p,"Thread",x,y,width,height,c);

    internal IslandFolioTarget FindTarget(string id){
        foreach(var h in root.GetComponentsInChildren<IslandFolioTarget>())if(h.name==id)return h;
        return null;
    }
    IslandFolioTarget Hit(Transform parent,string name,float x,float y,float w,float h,Action invoke,
        Action enter=null,Action exit=null,Action<Vector2> drag=null){
        var blank=Rect(parent,name,x,y,w,h,Color.clear,true);
        var p=blank.gameObject.AddComponent<IslandFolioTarget>();
        p.book=this;p.invoke=invoke;p.enter=enter;p.exit=exit;p.drag=drag;return p;
    }
    static void Line(RectTransform thin,Vector2 a,Vector2 b,float thickness=1.6f){
        var d=b-a;
        thin.sizeDelta=new Vector2(d.magnitude,thickness);
        thin.anchoredPosition=V((a.x+b.x)*.5f,(a.y+b.y)*.5f);
        thin.localEulerAngles=new Vector3(0,0,-Atan2(d.y,d.x)*Rad2Deg);
    }
    static float ScreenCoordinate(RectTransform r,Vector2 screen,bool vertical=false){
        RectTransformUtility.ScreenPointToLocalPointInRectangle(r,screen,null,out var p);
        return Clamp01(vertical?(r.rect.yMax-p.y)/r.rect.height:(p.x-r.rect.xMin)/r.rect.width);
    }
    sealed class Tag {
        internal RectTransform root,hit;
        internal RawImage cloth;
        internal Text initial,caption;
        internal float extend;
    }
    static readonly Color Hushed=Hex("E1CECA");
    static float TabY(int i)=>106+i*172;
    Tag Bookmark(int i){
        // The heel is covered by the board. Only the free end is clickable.
        var tab=Box(nav.transform,"Bookmark "+Titles[i],-99,TabY(i),354,175);
        var bg=Print(tab,"Tag",177,87.5f,354,175);
        var first=Type(tab,Titles[i].Substring(0,1),130,82,94,99,67,Paper,TextAnchor.MiddleCenter,true);
        var title=Type(tab,Titles[i].Substring(1),192,94,81,88,51,Chalk,TextAnchor.MiddleCenter,true);
        var target=Hit(tab,"Tab."+i,140,87,196,125,()=>Enter(i),()=>SetHot(i),()=>SetHot(-1,i));
        return new Tag{root=tab,hit=Rt(target),cloth=bg,initial=first,caption=title};
    }
    void SetHot(int value,int was=-1){
        if(was>=0&&hot!=was)return;
        if(value>=0&&hot!=value&&page!=value)Sfx.Play(Cue.Focus);
        hot=value;
    }
    void SetTabs(){
        for(int i=0;i<tags.Length;i++)tags[i].cloth.texture=Plate(page==i?"TagOn":"Tag");
    }
    void PaintTabs(float dt,float t){
        float a=IslandFolioLeaf.Angle(t);
        float s=Sin(a),c=Cos(a);
        Fade(nav,Ease((t-.31f)*4.2f));
        nav.blocksRaycasts=t>.84f&&!closing&&modal==Modal.None;
        float k=4410f/(4410-493*c*c*c);
        for(int i=0;i<tags.Length;i++){
            var tag=tags[i];
            bool current=i==page;
            float next=current?1:i==hot?.55f:0;
            tag.extend=MoveTowards(tag.extend,next,dt*7.45f);
            float v=Ease(tag.extend);
            float wing=-57*(1-Out((t-.33f-i*.044f)*2.65f));
            float h=TabY(i)-540;
            float x=116+46*v+wing;
            Place(tag.root,960-(s*(960+x)+46*c)*k,540+(h-79*c)*k);
            Scale(tag.root,Max(.001f,s)*k,k);
            // The heel is pinned to the cover when the paper slides out.
            // A stationary pointer must never lose its hover to that motion.
            float end=177+x-48;
            tag.hit.sizeDelta=new Vector2(end-45,125);
            Place(tag.hit,(45+end)*.5f,87);
            tag.caption.color=Color.Lerp(Hushed,Chalk,v);
            tag.initial.color=Color.Lerp(Hushed,current?Rose:Chalk,v);
        }
    }
}
