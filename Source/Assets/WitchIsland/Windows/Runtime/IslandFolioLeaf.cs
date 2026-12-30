using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;

// A side of the text block hinges about an upright common spine. At zero
// aperture +z faces the reader. The fore-edge fills the visible width and
// the front and back boards face left and right respectively. This geometry
// also renders the stationary book, including the planar printing surface.
[RequireComponent(typeof(CanvasRenderer))]
public sealed class IslandFolioLeaf:MaskableGraphic {
    internal enum Face { Stock, Paper, Print, Penumbra, Before, After }
    [System.NonSerialized] internal Face face;
    Texture materialMap;
    public override Texture mainTexture=>materialMap?materialMap:s_WhiteTexture;
    float opening=-1,turn=-1;
    bool reverse;
    internal void Pose(Texture map,float open,float leaf=1,bool backwards=false){
        if(map==materialMap&&opening==open&&turn==leaf&&reverse==backwards)return;
        if(map!=materialMap){materialMap=map;SetMaterialDirty();}
        opening=open;turn=leaf;reverse=backwards;SetVerticesDirty();
    }
    internal const float Trim=1344;
    const float W=960,H=Trim/2,Focal=4410,Depth=86,Thick=23;
    const int Steps=56;
    const float Leather=.349f,Heel=.654f,Brass=.673f,Polish=.784f;
    float sine,cosine,tilt,arc,offset;
    internal const float HingeStart=.18f;
    internal static float Angle(float open){
        // Keep the fore-edge together for the initial lift. The two covers
        // then accelerate and brake with zero angular speed at both stops.
        float t=Clamp01((open-HingeStart)/(1-HingeStart));
        return PI*.5f*t*t*(3-2*t);
    }
    static Color Value(float k,float a=1)=>new(k,k,k,a);
    static Vector2 UV(float x,float y)=>new Vector2(x,y);
    Vector2 Project(float x,float y,float z){
        float f=Focal/(Focal-cosine*cosine*(z+offset-y*tilt));
        return new Vector2(x*f,(y+tilt*z)*f);
    }
    Vector2 Hinge(int side,float radius,float y,float down){
        return Project(side*(radius*sine+down*cosine),y,radius*cosine-down*sine);
    }
    // A flat bifolium when read. Add cut edges outside its rectangle.
    // Fan and flex only while a side is actually moving on the hinge.
    Vector2 Section(int side,float q,float y,float depth=0){
        float f=depth/Depth;
        float stack=f*sine*sine;
        float x=q*(W+22*stack);
        float h=y*(1+20*stack/H);
        float bend=arc*Sin(PI*q)*(30-11*f);
        return Hinge(side,x,h,depth-bend);
    }
    static void Quad(VertexHelper v,Vector2 a,Vector2 b,Vector2 c,Vector2 d,
        float left,float right,float top,float bottom,Color c0,Color c1,bool sideways=false){
        int i=v.currentVertCount;
        if(sideways){
            v.AddVert(a,c0,UV(left,top));v.AddVert(b,c1,UV(left,bottom));
            v.AddVert(c,c1,UV(right,bottom));v.AddVert(d,c0,UV(right,top));
        }else{
            v.AddVert(a,c0,UV(left,top));v.AddVert(b,c1,UV(right,top));
            v.AddVert(c,c1,UV(right,bottom));v.AddVert(d,c0,UV(left,bottom));
        }
        v.AddTriangle(i,i+1,i+2);v.AddTriangle(i,i+2,i+3);
    }
    // The board has a rolled projecting rim and a thinner inner turn-in.
    // Radius and height are measured before the short perspective projection.
    Vector2 Board(int side,float q,float y,float d){
        float r=q*(979+25*sine*sine);
        float h=y+23*sine*sine*Sign(y);
        return Hinge(side,r,h,d);
    }
    void Covers(VertexHelper v,int side){
        const float top=H+19,back=Depth+Thick;
        float w=side==1?.97f:1;
        Color dim=Value(.63f),edge=Value(w*.93f);
        // Continuous bevel around the three outside edges. Rounded corners
        // are part of the board, independent of the printed paper.
        const int segments=32;
        Vector2 Corner(float q,int sign,float depth,float inset=0){
            float u=Max(0,(q-.978f)/.022f);
            float bend=21*(1-Sqrt(Max(0,1-u*u)));
            return Board(side,q*(1-inset/979f),sign*(top-bend-inset),depth);
        }
        float Index(int i)=>i<=segments?.978f*i/segments:.978f+.022f*Sin((i-segments)*PI/12);
        for(int i=0;i<segments+6;i++){
            float l=Index(i),r=Index(i+1);
            Quad(v,Corner(l,1,Depth),Corner(r,1,Depth),Corner(r,-1,Depth),Corner(l,-1,Depth),
                Lerp(Leather,Heel,l),Lerp(Leather,Heel,r),1,0,Value(w),Value(w));
            for(int sign=-1;sign<=1;sign+=2){
                Quad(v,Corner(l,sign,Depth),Corner(r,sign,Depth),Corner(r,sign,back),Corner(l,sign,back),
                    Leather,Heel,l,r,edge,dim,true);
                // Narrow pressed line. The fine metal inlay is set well
                // inside the rolled leather, never a frame on the page.
                void Edge(float near,float far,float lo,float hi,float brightness){
                    Quad(v,Corner(l,sign,Depth,near),Corner(r,sign,Depth,near),
                        Corner(r,sign,Depth,far),Corner(l,sign,Depth,far),
                        lo,hi,l,r,Value(brightness),Value(brightness*.98f),true);
                }
                Edge(.1f,3,Leather,Heel,1.34f);
                Edge(4,6,.935f,.982f,.79f);
                Edge(8,10,Brass,Polish,.84f);
                Edge(11,15,Leather,Heel,.81f);
                if(l>.882f)Edge(11,13,Brass,Polish,.76f);
            }
        }
        void Lip(float q1,float q2,float z1,float z2,float u0,float u1,float k1,float k2){
            Quad(v,Corner(q1,1,z1),Corner(q2,1,z2),Corner(q2,-1,z2),Corner(q1,-1,z1),
                u0,u1,.998f,.002f,Value(k1),Value(k2));
        }
        Lip(1,1,Depth,back,Leather,Heel,1.06f,.62f);
        Lip(1,1,Depth+2,Depth+5,Leather,Heel,1.35f,.91f);
        Lip(1,1,back-7,back-5,Brass,Polish,.85f,.58f);
        Lip(.985f,.989f,Depth,Depth,Leather,Heel,.78f,.96f);
        Lip(.990f,.992f,Depth,Depth,Brass,Polish,.84f,.93f);
        Lip(.994f,.997f,Depth,Depth,.937f,.969f,1,1);
        Lip(.997f,1,Depth,Depth,Leather,Heel,.97f,1.25f);
        // Rolled spine and woven headbands are bolted into the same hinge.
        for(int sign=-1;sign<=1;sign+=2){
            Vector2 Cap(float x,float y,float d){
                float b=Cos(x*PI*.5f);
                return Hinge(side,x*58,sign*(y+sine*sine*(23+5*b)),d);
            }
            for(int i=0;i<12;i++){
                float a=i/12f,b=(i+1)/12f;
                Quad(v,Cap(a,H+21,Depth),Cap(b,H+21,Depth),Cap(b,H-10,Depth),Cap(a,H-10,Depth),
                    Leather,Heel,.12f,.14f,Value(1.24f-a*.72f),Value(1.24f-b*.72f));
                Quad(v,Cap(a,H+9,Depth-4),Cap(b,H+9,Depth-4),Cap(b,H-11,Depth-4),Cap(a,H-11,Depth-4),
                    .82f,.911f,.14f*a,.14f*b,edge,edge,true);
            }
        }
    }
    void Blocks(VertexHelper v,int side){
        float glare=side<0?1:.96f;
        static float PaperTone(float q)=>.925f-.078f*Exp(-40*q);
        // Separate head, foot and fore-edge. Use a depth texture running
        // across each signature, not a stretch of the printed front face.
        const int count=8;
        for(int j=count-1;j>=0;j--){
            float d0=j*Depth/count,d1=(j+1)*Depth/count;
            float u0=.004f+.322f*j/count,u1=.004f+.322f*(j+1)/count;
            for(int sign=-1;sign<=1;sign+=2){
                float h=sign*H;
                float intensity=glare*(sign>0?1.10f:1.09f)*(1-.31f*j/count-(j%2)*.069f);
                for(int i=0;i<Steps;i++){
                    float a=i/(float)Steps,b=(i+1f)/Steps;
                    Quad(v,Section(side,a,h,d0),Section(side,b,h,d0),Section(side,b,h,d1),Section(side,a,h,d1),
                         u0,u1,a,b,Value(PaperTone(a)*intensity),Value(PaperTone(b)*intensity),true);
                }
            }
            float light=glare*(1-.08f*sine-.27f*j/count-(j%2)*.048f);
            Quad(v,Section(side,1,H,d0),Section(side,1,H,d1),Section(side,1,-H,d1),Section(side,1,-H,d0),
                u0,u1,.999f,.001f,Value(light),Value(light-.08f));
        }
        if(sine<.07f)Quad(v,Section(side,1,H),Section(side,1,H,1.67f),Section(side,1,-H,1.67f),Section(side,1,-H),
            Leather,Heel,.999f,.001f,Value(.41f),Value(.73f));
    }
    // A subpixel extension of the sheet at its free edges. The edge coverage
    // is carried in alpha rather than by relying on the scene's AA method.
    static void Fringe(VertexHelper v,Vector2 l,Vector2 r,float s,float t,float h,Color a,Color b,float sign){
        Vector2 d=new Vector2(0,sign*1.76f);
        int i=v.currentVertCount;
        v.AddVert(l,a,UV(s,h));v.AddVert(r,b,UV(t,h));
        a.a=b.a=0;
        v.AddVert(r+d,b,UV(t,h));v.AddVert(l+d,a,UV(s,h));
        v.AddTriangle(i,i+1,i+2);v.AddTriangle(i,i+2,i+3);
    }
    static readonly float[] bands={H,545,-545,-H};
    void Spread(VertexHelper v,int side,bool fixedLeaf){
        float bright=.66f+.34f*sine;
        float Light(float q)=>bright-arc*(.11f*Cos(q*PI*2)+.043f*q*side);
        float Fixed(float q)=>1-Sin(PI*turn)*(.21f-.164f*q);
        for(int i=0;i<Steps;i++){
            float a=i/(float)Steps,b=(i+1f)/Steps;
            Color ca=Value(fixedLeaf?Fixed(a):Light(a)),cb=Value(fixedLeaf?Fixed(b):Light(b));
            for(int j=0;j<3;j++){
                float y=bands[j],z=bands[j+1];
                var p=Section(side,a,y);var q=Section(side,b,y);
                var r=Section(side,b,z);var s=Section(side,a,z);
                float l=.5f+side*a*.5f,h=.5f+side*b*.5f;
                Quad(v,p,q,r,s,l,h,.5f+y/(2*H),.5f+z/(2*H),ca,cb);
                if(j==0)Fringe(v,p,q,l,h,.9998f,ca,cb,1);
                if(j==2)Fringe(v,s,r,l,h,.0002f,ca,cb,-1);
            }
        }
    }
    Vector2 Curl(int side,float q,float height,float theta){
        float f=Sin(theta),c=Cos(theta);
        float sweep=theta-f*c*(.395f*(1-q)+height/H*.11f*q);
        var low=Section(side,q,height);
        var high=Section(-side,q,height);
        float y=Lerp(low.y,high.y,(1-c)*.5f)+q*f*(8-24*q-height*.026f);
        float z=q*W*Sin(sweep)*.51f;
        return Project(low.x*Cos(sweep)*(1-.051f*f),y,z);
    }
    void Fold(VertexHelper v){
        int from=reverse?-1:1;
        float t=Lerp(turn,turn*turn*(3-2*turn),.49f);
        float theta=PI*t;
        if(face==Face.Penumbra){
            float height=Sin(theta);
            float start=Max(0,from*Curl(from,1,0,theta).x/W);
            float width=.022f+.31f*height;
            for(int i=0;i<16;i++){
                float a=i/16f,b=(i+1f)/16;
                float x=Min(1,start+width*a),y=Min(1,start+width*b);
                Color Shade(float q)=>new Color(.11f,.055f,.065f,(1-q)*(1-q)*height*.49f);
                Quad(v,Section(from,x,H),Section(from,y,H),Section(from,y,-H),Section(from,x,-H),
                    .991f,.992f,1,0,Shade(a),Shade(b));
            }
            return;
        }
        bool old=face==Face.Before;
        // No overlapping transparent text. The back of the turning sheet
        // sweeps over the previous far leaf, which remains opaque until then.
        if(old)Spread(v,-from,true);
        if(old!=(t<.5f))return;
        float inv=old?from:-from;
        float Light(float q)=>1-Sin(theta)*(.167f+.124f*Cos(q*PI*1.8f)+.091f*Cos(theta));
        for(int i=0;i<Steps;i++){
            float l=i/(float)Steps,r=(i+1f)/Steps;
            for(int j=0;j<3;j++){
                float y=bands[j],z=bands[j+1];
                var a=Curl(from,l,y,theta);var b=Curl(from,r,y,theta);
                var c=Curl(from,r,z,theta);var d=Curl(from,l,z,theta);
                float lo=.5f+inv*l*.5f,hi=.5f+inv*r*.5f;
                var u=Value(Light(l));var h=Value(Light(r));
                Quad(v,a,b,c,d,lo,hi,.5f+y/(2*H),.5f+z/(2*H),u,h);
                if(j==0)Fringe(v,a,b,lo,hi,.9998f,u,h,1);
                if(j==2)Fringe(v,d,c,lo,hi,.0002f,u,h,-1);
            }
        }
    }
    protected override void OnPopulateMesh(VertexHelper v){
        v.Clear();
        if(!materialMap||opening<0)return;
        float angle=Angle(opening);
        if(opening>=1){sine=1;cosine=arc=0;}
        else {sine=Sin(angle);cosine=Cos(angle);arc=Sin(angle*2);}
        tilt=.089f*(1-sine);offset=-458*cosine;
        if(face==Face.Stock){
            Covers(v,-1);Covers(v,1);
            Blocks(v,-1);Blocks(v,1);
        }else if(face==Face.Print||face==Face.Paper){
            if(sine>.0004f){Spread(v,-1,false);Spread(v,1,false);}
        }else Fold(v);
    }
}