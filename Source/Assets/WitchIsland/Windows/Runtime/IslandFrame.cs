using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;

// UI ornament built from the island's lancet windows and five-petal rose.
[RequireComponent(typeof(CanvasRenderer))]
public sealed class IslandFrame:MaskableGraphic {
    public enum Style {Book,Rose,Label,Sigil,Slider,Dusk,Rule}
    public Style style;
    static Color32 Bronze=new Color32(155,114,72,230),Gold=new Color32(232,203,144,255),Ink=new Color32(34,22,32,240);
    static Vector2 P(float a,float r)=>new(Cos(a)*r,Sin(a)*r);
    VertexHelper geo;
    void Fill(Vector2 a,Vector2 b,Vector2 c,Color tint){
        int n=geo.currentVertCount;
        geo.AddVert(a,tint,Vector2.zero);geo.AddVert(b,tint,Vector2.zero);geo.AddVert(c,tint,Vector2.zero);
        geo.AddTriangle(n,n+1,n+2);
    }
    float pixel;
    // One section of a stroke filtered by a screen pixel. Alpha is the
    // overlap of the authored line with the pixel, so a hairline halfway
    // between neighbouring sample centres remains visible on both sides.
    int Section(Vector2 p,Vector2 normal,float width,Color col,int previous=-1){
        float edge=Max(pixel,.0001f);
        var outside=normal*(.5f*(width+edge));
        var core=normal*(.5f*Abs(width-edge));
        col.a*=Min(1,width/edge);
        Color clear=col;clear.a=0;
        int at=geo.currentVertCount;
        geo.AddVert(p-outside,clear,Vector2.zero);geo.AddVert(p-core,col,Vector2.zero);
        geo.AddVert(p+core,col,Vector2.zero);geo.AddVert(p+outside,clear,Vector2.zero);
        if(previous>=0)for(int j=0;j<3;j++){
            int a=previous+j,b=at+j;
            geo.AddTriangle(a,a+1,b+1);geo.AddTriangle(a,b+1,b);
        }
        return at;
    }
    void Line(Vector2 a,Vector2 b,float width,Color col,bool join=true){
        var u=(b-a).normalized;var v=new Vector2(-u.y,u.x);
        if(join){a-=u*(width*.28f);b+=u*(width*.28f);}
        int first=Section(a,v,width,col);
        Section(b,v,width,col,first);
    }
    void Arc(Vector2 p,float radius,float start,float delta,float width,Color col,int count=36){
        int previous=-1;
        for(int i=0;i<=count;i++){
            var axis=P(start+delta*i/count,1);
            previous=Section(p+radius*axis,axis,width,col,previous);
        }
    }
    void Jewel(Vector2 p,float r,Color tint){
        var h=new Vector2(r*.72f,0);var v=new Vector2(0,r);
        Fill(p-h,p+v,p+h,tint);Fill(p-h,p+h,p-v,tint);
    }
    void Petals(Vector2 p,float r,float angle,Color tint,int count=5){
        for(int j=0;j<count;j++){
            float a=angle+2*PI*j/count;
            Vector2 x=P(a,r),y=P(a+PI/2,r);
            Vector2 old=p+x*.1f;
            for(int k=1;k<=28;k++){
                float u=k*PI/14f;
                Vector2 b=p+x*(.52f-.42f*Cos(u)) + y*(.366f*Sin(u)*(1-.3f*Cos(u)));
                Fill(p+.57f*x,old,b,tint);
                old=b;
            }
            int previous=-1;
            for(int k=7;k<=22;k++){
                float u=k*PI/14f;
                Vector2 b=p+x*(.52f-.42f*Cos(u))+y*(.366f*Sin(u)*(1-.3f*Cos(u)));
                Vector2 t=x*(.42f*Sin(u))+y*(.366f*(Cos(u)-.3f*Cos(2*u)));
                previous=Section(b,new Vector2(t.y,-t.x).normalized,Max(.7f,r*.027f),Gold,previous);
            }
        }
    }
    void Flower(Vector2 p,float r){
        Arc(p,r,0,PI*2,1.35f,Gold,58);
        Arc(p,r*.913f,0,PI*2,.85f,Bronze,52);
        for(int i=0;i<10;i++)Jewel(p+P(i*PI/5,r*1.005f),r*.074f,Gold);
        Petals(p,r*.94f,PI*.5f,new Color32(124,38,60,255));
        Petals(p,r*.66f,PI*.7f,new Color32(172,50,73,255));
        Petals(p,r*.40f,PI*.54f,new Color32(101,24,50,255));
        Jewel(p,r*.16f,Gold);
    }
    void Boundary(Rect r,float inset,float tip,float stroke,Color col){
        Vector2 d=r.size*.5f-Vector2.one*inset;
        for(int ix=-1;ix<=1;ix+=2)for(int iy=-1;iy<=1;iy+=2){
            Vector2 c=r.center+Vector2.Scale(d,new Vector2(ix,iy)),i=new Vector2(-ix,0),j=new Vector2(0,-iy);
            Line(c+i*tip,c+i*d.x,stroke,col);Line(c+j*tip,c+j*d.y,stroke,col);
            Line(c+i*tip,c+j*tip,stroke,col);
        }
    }
    protected override void OnPopulateMesh(VertexHelper helper){
        helper.Clear();geo=helper;
        var r=rectTransform.rect;var mid=r.center;
        float rad=Min(r.width,r.height)*.5f;
        pixel=canvas&&canvas.scaleFactor>0?1/canvas.scaleFactor:1;
        switch(style){
            case Style.Rule:
                if(r.width>=r.height)
                    Line(new Vector2(r.xMin,mid.y),new Vector2(r.xMax,mid.y),r.height,color,false);
                else Line(new Vector2(mid.x,r.yMin),new Vector2(mid.x,r.yMax),r.width,color,false);
                break;
            case Style.Dusk:
                // Diffuse left edge backing for the chapter caption, on both snow and foliage.
                const int cols=8,rows=8;
                for(int j=0;j<=rows;j++)for(int k=0;k<=cols;k++){
                    float u=k/(float)cols,v=j/(float)rows;
                    float coverage=(1-SmoothStep(0,1,InverseLerp(.2f,1f,u)))*
                        (1-SmoothStep(0,1,InverseLerp(.24f,.5f,Abs(v-.5f))));
                    geo.AddVert(new Vector2(r.xMin+u*r.width,r.yMin+v*r.height),new Color(.058f,.021f,.073f,.72f*coverage),Vector2.zero);
                    if(j>0&&k>0){
                        int b=j*(cols+1)+k;
                        geo.AddTriangle(b-cols-2,b-1,b);geo.AddTriangle(b-cols-2,b,b-cols-1);
                    }
                }
                break;
            case Style.Book:
                Boundary(r,8,24,1.6f,Bronze);
                Boundary(r,14,20,.8f,new Color32(178,131,87,164));
                for(int x=-1;x<=1;x+=2)for(int y=-1;y<=1;y+=2){
                    var p=mid+Vector2.Scale(r.size*.5f-Vector2.one*19,new Vector2(x,y));
                    var j=new Vector2(0,-y);var i=new Vector2(-x,0);
                    Line(p+i*63,p+i*28+j*5,1.2f,Gold);
                    Line(p+j*63,p+j*28+i*5,1.2f,Gold);
                    Line(p+i*28+j*5,p+j*28+i*5,1.2f,Gold);
                    Jewel(p+i*13+j*13,7.7f,Gold);Jewel(p+i*13+j*13,4.2f,Ink);
                    Jewel(p+i*69,2.8f,Bronze);Jewel(p+j*69,2.8f,Bronze);
                }
                break;
            case Style.Rose:Flower(mid,rad*.89f);break;
            case Style.Label:
                Boundary(r,3,10,1,Bronze);
                Jewel(mid-new Vector2(r.width*.5f-19,0),4,Gold);
                Jewel(mid+new Vector2(r.width*.5f-19,0),4,Gold);
                break;
            case Style.Slider:
                Jewel(mid,rad,Gold);Jewel(mid,rad*.57f,new Color32(124,38,60,255));break;
            case Style.Sigil:
                Arc(mid,rad*.75f,.14f,PI-.28f,1.7f,new Color32(38,22,32,188),16);
                Arc(mid,rad*.75f,PI+.14f,PI-.28f,1.7f,new Color32(38,22,32,188),16);
                for(int a=0;a<4;a++)Line(mid+P(a*PI*.5f,rad*.58f),mid+P(a*PI*.5f,rad*.98f),1.4f,Gold);
                Jewel(mid,3.05f,Ink);Jewel(mid,2,Gold);break;
        }
    }
}
