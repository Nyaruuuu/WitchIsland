using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;

// The selected interaction is supplied by the real picker. Project the
// moving cover and the fixed passage independently at the final lens.
internal sealed class IslandKeyPrompt {
    readonly RectTransform at,pass,layout,route,keysR,keysT,bath,studio;
    readonly Font serif;
    bool fork;
    internal bool HasE=>at.gameObject.activeSelf;
    internal bool HasRoute=>pass.gameObject.activeSelf;
    internal string Visible=>HasRoute?(HasE?(fork?"E\nR 淋浴房\nT 画室":"E   R"):
        (fork?"R 淋浴房\nT 画室":"R")):HasE?"E":null;
    internal Vector3 World{get;private set;}
    internal Vector3 Mouth{get;private set;}
    internal Vector2 Centre=>at.anchorMin;
    internal Vector2 Passage=>pass.anchorMin;

    static RectTransform Box(string name,Transform parent,float w,float h){
        var t=new GameObject(name,typeof(RectTransform)).GetComponent<RectTransform>();
        t.SetParent(parent,false);t.sizeDelta=new Vector2(w,h);
        return t;
    }
    RectTransform Type(Transform root,string text,bool key){
        var t=Box(text,root,key?56:110,52);
        var label=t.gameObject.AddComponent<Text>();
        label.font=serif;label.fontSize=key?37:32;
        label.alignment=TextAnchor.MiddleCenter;
        label.horizontalOverflow=HorizontalWrapMode.Overflow;
        label.verticalOverflow=VerticalWrapMode.Overflow;
        label.alignByGeometry=true;label.supportRichText=false;
        label.raycastTarget=false;label.text=text;
        label.color=new Color32(255,244,222,255);
        if(!key){
            // Unchanged contrast for the two destination names on bare scenery.
            var edge=t.gameObject.AddComponent<Outline>();
            edge.effectColor=new Color32(20,9,17,246);
            edge.effectDistance=new Vector2(1.7f,-1.7f);
        }
        return t;
    }
    RectTransform Key(Transform parent,string letter){
        var key=Box("Key "+letter,parent,64,60);
        var bg=key.gameObject.AddComponent<IslandKeyInk>();
        bg.color=new Color32(21,22,24,205);bg.raycastTarget=false;
        Type(key,letter,true);
        return key;
    }
    internal IslandKeyPrompt(Transform parent){
        at=Box("Contact",parent,0,0);
        pass=Box("Chute",parent,0,0);
        layout=Box("Key",at,0,0);route=Box("Destinations",pass,0,0);
        serif=Resources.Load<Font>("Folio/NotoSerifSC-SemiBold");
        Key(layout,"E");keysR=Key(route,"R");keysT=Key(route,"T");
        bath=Type(route,"淋浴房",false);studio=Type(route,"画室",false);
        Arrange(false);
        Hide();
    }
    internal void Hide(){
        if(HasE)at.gameObject.SetActive(false);
        if(HasRoute)pass.gameObject.SetActive(false);
    }
    void Arrange(bool two){
        fork=two;
        keysT.gameObject.SetActive(two);
        bath.gameObject.SetActive(two);studio.gameObject.SetActive(two);
        keysR.anchoredPosition=new Vector2(two?-127:0,0);
        bath.anchoredPosition=new Vector2(-42,1);
        keysT.anchoredPosition=new Vector2(54,0);
        studio.anchoredPosition=new Vector2(124,1);
    }
    static bool Part(IslandDoors.Way own,Collider blocker){
        if(own!=null)foreach(var leaf in own.leaves)
            foreach(var c in leaf.shapes)if(c==blocker)return true;
        return false;
    }
    internal static bool Clear(Vector3 from,Vector3 target,float skin,IslandDoors.Way own,bool embedded){
        var ray=target-from;
        float length=ray.magnitude-skin;
        if(length<=0||!Physics.Raycast(from,ray,out var hit,length,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore))return true;
        if(embedded&&(hit.collider is BoxCollider or CapsuleCollider or MeshCollider { convex:true })&&
           (hit.collider.ClosestPoint(target)-target).sqrMagnitude<.000001f)return true;
        return Part(own,hit.collider);
    }

    // Clip the actual rotating broad face, not its world-aligned bounds.
    // Work in homogeneous viewport coordinates to keep edge-on projections
    // continuous. The midpoint stays attached to the visible part of the
    // plate. A plate fully outside the frustum cannot create a screen pin.
    readonly Vector3[] polygon=new Vector3[12],scratch=new Vector3[12];
    static float Distance(Vector3 a,int plane,Camera lens){
        var v=lens.WorldToViewportPoint(a);
        return plane switch {0=>v.z-lens.nearClipPlane,1=>v.x*v.z,2=>(1-v.x)*v.z,
                             3=>v.y*v.z,_=>(1-v.y)*v.z};
    }
    static int Clip(Vector3[] src,int count,Vector3[] dst,int plane,Camera eye){
        var a=src[count-1];
        float d=Distance(a,plane,eye);
        int size=0;
        for(int i=0;i<count;i++){
            var b=src[i];float e=Distance(b,plane,eye);
            if((d<0)!=(e<0))dst[size++]=Vector3.LerpUnclamped(a,b,d/(d-e));
            if(e>=0)dst[size++]=b;
            a=b;d=e;
        }
        return size;
    }
    readonly RaycastHit[] hits=new RaycastHit[12];
    bool LidSight(Vector3 from,Vector3 to,IslandDoors.Way cap){
        // The kiln handle is a second collider. Neither it nor the folded
        // lid may mask its own symbol. Keep every intervening wall.
        var dir=to-from;float length=dir.magnitude-.006f;
        if(length<=0)return true;
        int count=Physics.RaycastNonAlloc(from,dir,hits,length,IslandJourney.Obstacles,QueryTriggerInteraction.Ignore);
        if(count==hits.Length)return false;
        for(int i=0;i<count;i++)if(!Part(cap,hits[i].collider))return false;
        return true;
    }
    bool Lid(Camera eye,Vector3 head,IslandDoors.Way cap,out Vector3 p){
        var box=(BoxCollider)cap.leaves[0].shapes[0];
        var t=box.transform;
        var c=t.TransformPoint(box.center);
        Vector3 u=t.TransformVector(box.size.x<box.size.z?Vector3.forward*box.size.z:Vector3.right*box.size.x)*.5f;
        Vector3 v=t.TransformVector(Vector3.up*box.size.y)*.5f;
        polygon[0]=c-u-v;polygon[1]=c+u-v;polygon[2]=c+u+v;polygon[3]=c-u+v;
        int n=4;var src=polygon;var dst=scratch;
        p=c;
        for(int i=0;i<5;i++){
            n=Clip(src,n,dst,i,eye);
            if(n<3)return false;
            (src,dst)=(dst,src);
        }
        // Area-weight in the plane of the plate. A corner crossing a
        // viewport edge must not change the weight of the other corners.
        float area=0;var sum=Vector3.zero;
        for(int k=2;k<n;k++){
            var a=src[k-1]-src[0];var b=src[k]-src[0];
            float weight=Vector3.Cross(a,b).magnitude;
            sum+=weight*(a+b);area+=weight;
        }
        if(area<.000001f)return false;
        p=src[0]+sum/(3*area);
        return LidSight(head,p,cap)&&LidSight(eye.transform.position,p,cap);
    }
    static bool Project(Camera eye,Vector3 point,RectTransform root,RectTransform content,float hw){
        var p=eye.WorldToViewportPoint(point);
        if(p.z<=eye.nearClipPlane||p.x<=0||p.x>=1||p.y<=0||p.y>=1)return false;
        var centre=new Vector2(p.x,p.y);
        if(root.anchorMin!=centre){root.anchorMin=root.anchorMax=centre;root.anchoredPosition=Vector2.zero;}
        var size=((RectTransform)root.parent).rect.size;
        var mid=Vector2.Scale(size,centre);
        var half=new Vector2(hw,31);
        var safe=Vector2.Max(half,Vector2.Min(mid,size-half));
        content.anchoredPosition=safe-mid;
        return true;
    }
    internal void Place(Camera eye,string text,Vector3 point,float skin,IslandDoors.Way own,bool embedded,
                        Vector3 head,int lid,Vector3? opening){
        if(text==null){Hide();return;}
        bool show=lid>=0?Lid(eye,head,own,out point):Clear(eye.transform.position,point,skin,own,embedded);
        show=show&&Project(eye,point,at,layout,32);
        if(show)World=point;
        if(HasE!=show)at.gameObject.SetActive(show);
        bool travel=false;
        if(opening.HasValue){
            Mouth=opening.Value;
            if(fork!=(lid==2))Arrange(lid==2);
            travel=Clear(head,Mouth,.046f,null,false)&&Clear(eye.transform.position,Mouth,.046f,null,false)
                   &&Project(eye,Mouth,pass,route,fork?162:32);
        }
        if(HasRoute!=travel)pass.gameObject.SetActive(travel);
    }
}

// One analytic circular silhouette at the old 54 x 50 footprint. The
// one-pixel alpha transition only antialiases the outside of the disc.
public sealed class IslandKeyInk:Graphic {
    protected override void OnPopulateMesh(VertexHelper mesh){
        mesh.Clear();
        const int count=72;
        const float radius=26;
        float halfPixel=.5f/Max(.45f,canvas?canvas.scaleFactor:1);
        Color32 core=color,clear=core;clear.a=0;
        mesh.AddVert(Vector3.zero,core,Vector2.zero);
        for(int i=0;i<count;i++){
            float angle=i*(PI*2/count);
            var dir=new Vector3(Sin(angle),Cos(angle),0);
            mesh.AddVert(dir*(radius-halfPixel),core,Vector2.zero);
            mesh.AddVert(dir*(radius+halfPixel),clear,Vector2.zero);
        }
        for(int i=0;i<count;i++){
            int a=i*2+1,b=(i+1)%count*2+1;
            mesh.AddTriangle(0,a,b);
            mesh.AddTriangle(a,a+1,b);
            mesh.AddTriangle(b,a+1,b+1);
        }
    }
}