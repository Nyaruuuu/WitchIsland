using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using static System.Math;

// All of the binding surfaces and pictograms are procedurally drawn in this file.
// Coordinates in the generators are independent from the runtime UI canvas.
// No desktop capture, picture input, bitmap font, or remote dependency.
public static class BindPress {
    static string dst,selection;
    static int width,height;
    static int[] pixels;
    static double C(double t)=>Max(0,Min(t,1));
    static double L(double a,double b,double t)=>a+(b-a)*t;
    static double SS(double s,double e,double x){double t=C((x-s)/(e-s));return t*t*(3-2*t);}
    static int U(double t)=>Max(0,Min(255,(int)(t+.5)));
    static int Rgba(double r,double g,double b,double a=255)=>U(a)<<24|U(r)<<16|U(g)<<8|U(b);
    static int Tone(double v,double a=255,double color=1)=>Rgba(v+8*color,v-3*color,v-5*color,a);
    static int Mask(double a)=>Rgba(255,255,255,255*a);
    static double Dist(double x,double y)=>Sqrt(x*x+y*y);
    static double H(int x,int y,int seed=0) {
        uint t=unchecked((uint)(x*17634841+y*897791981+seed*1140071481));
        unchecked{t=(t^(t>>16))*0x7feb352d;t=(t^(t>>15))*0x846ca68b;t^=t>>16;}
        return t/4294967296.0;
    }
    // Narrow value noise is used for fibrous edges, coarse fields for pigment.
    static double N(double u,double v,int seed=0){
        int i=(int)Floor(u),j=(int)Floor(v);u-=i;v-=j;
        u=u*u*(3-2*u);v=v*v*(3-2*v);
        return L(L(H(i,j,seed),H(i+1,j,seed),u),L(H(i,j+1,seed),H(i+1,j+1,seed),u),v);
    }
    static double F(double x,double y,int seed=0)=>N(x,y,seed)*.56+N(2.1*x-19,2.1*y+7,seed+1)*.27+N(4.3*x,4.3*y,seed+2)*.17;
    static double Grain(double x,double y)=>.47*(H((int)x,(int)y,421)-.5)+.29*(N(x*.34,y*.42,75)-.5)+.24*(N(.147*x,.096*y,1)-.5);
    static double Rim(double x,double y)=>Min(Min(x,width-1-x),Min(y,height-1-y));
    static bool Want(string name)=>selection.Length==0||Array.IndexOf(selection.Split(','),name)>=0;
    static void Start(int w,int h){width=w;height=h;pixels=new int[w*h];}
    static void Deposit(string name){
        using var bmp=new Bitmap(width,height,PixelFormat.Format32bppArgb);
        var block=bmp.LockBits(new Rectangle(0,0,width,height),ImageLockMode.WriteOnly,bmp.PixelFormat);
        Marshal.Copy(pixels,0,block.Scan0,pixels.Length);bmp.UnlockBits(block);
        bmp.Save(Path.Combine(dst,name+".png"),ImageFormat.Png);
    }
    static void Paint(string name,int w,int h,Func<double,double,int> fn){
        if(!Want(name))return;
        Start(w,h);
        System.Threading.Tasks.Parallel.For(0,h,new System.Threading.Tasks.ParallelOptions{MaxDegreeOfParallelism=4},y=>{for(int x=0;x<w;x++)pixels[y*w+x]=fn(x,y);});
        Deposit(name);
    }
    static double Fibres(double x,double y,int d){
        return (F(x*.018,y*.023,d)-.5)*.77+(F(x*.05,y*.061,d+5)-.5)*.22+(N(.27*x,.3*y,d+8)-.5)*.09;
    }

    static double Flax(double x,double y,int d){
        double p=F(x*.0032,y*.0031,d)-.5;
        double f=Fibres(x,y,d+21),g=Grain(x,y);
        double lay=SS(.83,.978,Sin(.52*y+f*1.78+p*5))*.64+SS(.93,.999,Sin(x*.109+g*.4));
        double mottle=SS(.42,.67,Abs(.76*f+.94*g+.22*p))*32;
        double strand=(N(.52*x,.082*y,d+8)-.5)*3.4;
        return 18*p+18.5*f+27*g-lay*1.83+strand-mottle;
    }
    // Distances to three independently torn outlines. Directional, seeded
    // fibres leave the tear attached to the paper as it bends and turns.
    static double Torn(double along,double across,int seed,double wide) {
        double q=F(along*.0042,across*.002,seed);
        double b=F(along*.022,across*.013,seed+9);
        double a=N(along*.166,across*.07,seed+31);
        return (q-.5)*wide+(b-.5)*wide*.35+(a-.5)*3.17;
    }
    static double Salt(double x,double y,double size,int seed){
        // Small satellites near an irregular wash boundary.
        int ix=(int)Floor(x/size),iy=(int)Floor(y/size);
        double p=H(ix,iy,seed);
        if(p<.73)return 0;
        double radius=size*(.014+.184*Pow((p-.73)/.27,3));
        double dx=x-size*(ix+.24+.52*H(ix,iy,seed+1));
        double dy=y-size*(iy+.24+.52*H(ix,iy,seed+2));
        return SS(radius+.51,radius-.65,Dist(dx,dy*1.2));
    }
    static int Vellum(double x,double y) {
        double mid=width*.5,spine=x-mid+.5,ex=MinEdge(x,width),ey=MinEdge(y,height);
        double d=Abs(spine+.92+4.2*(F(.1,y*.005,87)-.5)+2*(N(4.2,y*.027,731)-.5));
        double u=Abs(spine)/mid,v=(y+.5)/height;
        double g=Grain(x,y),f=Fibres(x,y,832);
        double broad=F(x*.0029,y*.0032,54)-.5;
        double n=F(x*.011,y*.012,432)-.5;
        double corner=SS(.74,1,u)*SS(480,0,ey);
        double distance=Min(ex,ey);
        // A diffuse cool grey-pink sheet. Water tide marks are mostly at
        // the perimeter to keep a quiet field for Chinese text and line art.
        double lay=SS(.9,1,Sin((x-y)*.71+2.8*n+1.19*f));
        double light=-4*Pow(u,5)-4*Pow(Abs(2*v-1),5);
        double mark=broad*.54+n*.24+.22*f+.04*g;
        double rust=SS(.155,.18,mark)+.45*SS(.102,.13,mark);
        double fox=SS(0,1,1-distance/485)*SS(.14,.21,n*.8+f*.39+g*.18+broad*.3);
        double watermark=SS(.012,.0018,Abs(mark-.146))*SS(.16,.3,.15+n*.43);
        double t=f*13+g*21+18*broad+8*n+light-rust*3-5.7*fox-6*watermark-12*corner-1.35*lay;
        double warmth=SS(300,-10,distance)*4.5+broad*6+3*fox;
        if(distance<270){
            // Raised lips of the top sheet, a second rough sheet showing
            // slightly through, shallow dark cracks only on their outlines.
            double top=y<height*.5?1:0,up=top==1?x:width-x;
            double outer=SS(185,0,ex),atHead=SS(250,0,ey);
            double a=Torn(up,ey,13,top==1?165:114)+32*top+9;
            double b=Torn(y,x,580,113)+7;
            double fold=Max(a-ey+outer*53,b-ex+atHead*25)+f*14+g*4+corner*22;
            double under=Min(ey-15+Torn(x,y,329,64)*.92-26*corner,
                              ex-6+Torn(y,x,432,58)-12*corner)+7*f+2*g;
            double rim=SS(16,-2,-fold);
            double lip=SS(3,-2,Abs(fold)-1.3);
            double bevel=SS(10,1,Abs(fold+6))*(.64+f);
            double thread=SS(3.1,.35,Abs(under));
            double back=SS(-2,3,fold);
            double crease=SS(112,0,distance);
            t+=bevel*13-rim*12-back*(11+17*n+10*f)-lip*(43+39*n)-24*SS(15,0,Abs(fold-3))*back;
            t-=SS(10,0,Abs(under))*15*rim+thread*46*rim;
            t+=SS(-3,5,-under)*(10+16*n)*back;
            t-=crease*(5+14*f+9*g)+29*SS(8,0,distance+f*4);
            t-=3*SS(33,-8,distance)*lay;
            double pool=SS(.13,.29,n*.74+f*.59+.07*g)*SS(117,0,distance);
            t-=pool*(19+13*g);
            if(distance<132)t-=18*pool*Salt(x,y,14,87);
            warmth+=5*rim;
        }
        // A broken, fine line of ink is printed across a continuous sheet.
        // Keep broad shading and any page curl out of the resting spread.
        double ink=SS(.05,.7,F(y*.003,.3,517)-.12+f*.32+g*.14);
        double width0=.67+1.6*ink+f*.9+SS(46,0,ey)*4.1;
        double hair=SS(width0+1.2,width0-1.1,d);
        t-=hair*(23+59*ink+17*g)+Exp(-d*.185)*(5+13*ink);
        t-=SS(36,0,ey)*SS(width0+6,width0+1,d)*72;
        double cool=5*(N(.001*x,.001*y,77)-.48)+3*SS(.2,.8,u);
        return Rgba(181+t+.62*warmth,170+t-.15*warmth,169+t-.31*warmth+cool);
    }
    static double MinEdge(double v,int side)=>Min(v,side-1-v);
    static void Stationery(){
        Paint("Leaves",2880,2016,Vellum);
        // Leather, cut edges, warm metal, hand-woven bands, recessed joints.
        // Every strip runs vertically. UV ranges are specified in IslandFolioLeaf.
        Paint("Binding",1536,1536,(x,y)=>{
            double f=Fibres(x,y,153),g=Grain(x,y);
            double s=Sin(y*.031)+.13*g;
            if(x<512){
                double t=x*.187+f*.143+s*.086+N(.004*x,.005*y,32)*1.46;
                double k=t-Floor(t);
                double ruled=SS(.68,.93,k)*36-SS(.4,.03,k)*19;
                double sig=SS(.8,1,Sin(t*.807+.6))*22;
                double b=Flax(x*.42,y*.65,71)+g*17-ruled-sig+26*(H((int)t,8)-.5)+f*8;
                return Rgba(181+b,163+b,151+b);
            }
            if(x<1024){
                double n=N(x*.31,y*.27,888);
                double grain=Sin(.53*x+.61*y+f*20);
                double t=f*27+g*39+grain*2+N(x*.037,y*.027,51)*9-4;
                double edge=SS(.63,.83,n)*7-SS(.3,.12,n)*8;
                double c=t+edge;
                return Rgba(75+c*1.14,36+c*.77,44+c*.89);
            }
            if(x<1232){
                double a=-13*Cos(x*.03+y*.027)+f*46+g*41;
                double t=a+SS(.8,1,Sin(y*.02+.01*x))*18;
                return Rgba(186+t,154+t,122+t*.85);
            }
            if(x<1420){
                double k=Sin(y*.43+x*.018+f*.27);
                double a=f*32+g*29+32*Sin(y*.874);
                return k>0?Rgba(177+a,139+a,97+a):Rgba(97+a,39+a,47+a);
            }
            return Rgba(49+f*15+g*14,25+f*15+g*13,30+f*16+g*16);
        });
        Paint("Fall",776,552,(x,y)=>{
            double a=Abs(x-388)-301,b=Abs(y-266)-181;
            double r=Min(Max(a,b),0)+Dist(Max(0,a),Max(0,b));
            double blur=SS(82,-16,r),cast=SS(33,1,r);
            return Mask(.47*blur*blur+.41*cast);
        });
        Paint("Slip",1376,628,(x,y)=>{
            double g=Grain(x,y),f=Fibres(x,y,2);
            double d=Min(Abs(x-688)-550,0);
            double u=Abs(x-688)-585,v=Abs(y-299)-223;
            double r=Min(Max(u,v),0)+Dist(Max(0,u),Max(0,v));
            double a=SS(3.7,-3,r+f*6+g*2.8);
            double shadow=SS(88,0,r-14*(y>300?1:-1));
            if(a<.004)return Rgba(35,14,24,184*shadow*shadow);
            double t=Flax(x,y,164)+SS(-27,1,r)*(-13+21*f);
            double body=Abs(-r-16)+.6*g;
            double cut=SS(1.5,.6,body);
            double b=t-67*cut;
            return Rgba(209+b,195+b,189+b,255*a);
        });
    }
    static void Ribbon(bool selected){
        Paint(selected?"TagOn":"Tag",708,350,(x,y)=>{
            int seed=selected?496:254;
            double g=Grain(x,y),f=Fibres(x,y,seed);
            double u=F(x*.006,y*.007,seed+77)-.5;
            double v=F(x*.025,y*.027,seed+17)-.5;
            // A cut paper tongue runs under the board. The outer point,
            // glued return at the foot, and exposed fibre all belong to it.
            double cut=46+Max(0,270-y)*.52+14*u;
            double foot=296+3*Sin(x*.021)+f*5;
            double edge=Min(Min(foot-y,y-48+4*u),x-cut)+f*7+g*3;
            double fold=Min(Min(y-270,308-y),Min(x-57,419-x))+5*f+g*4;
            double rent=Dist(x-406,(y-303)*1.12)-19+f*14;
            edge=Min(edge,rent);
            double a=SS(-1.8,1.7,Max(edge,fold));
            if(a<.004){
                double cast=SS(-37,0,Max(edge+5,fold)+.043*(y-147));
                return Rgba(18,9,14,cast*cast*177*SS(2,16,Rim(x,y)));
            }
            double stripe=SS(.79,1,Sin(x*.73+y*.59+f*4));
            double pool=SS(-.09,.05,u*.71+v*.42+g*.29+f*.3-.01);
            double soaking=SS(165,7,edge)*(12+37*v+14*u);
            double dry=.17+.56*SS(.06,.17,u*.48+v*.52+.22*g+.43*f);
            double rough=dry*(SS(.05,.27,N(x*.16,y*.16,6)-.5+g*.53)+.33);
            double field=SS(88,265,x)*SS(496,320,x)*SS(0,146,edge);
            double b=17*g+9*f+13*u+23*v+3*stripe+soaking-12*field;
            // The stamp is double-hit toward the heel. Exposed fibres at
            // the torn edge and irregular specks break the dense pigment.
            double print=SS(0,99,edge)*SS(.057,-.096,u*.35+v*.32+f*.49+g*.16-.061);
            double flake=SS(.15,.26,.31*v+.59*f+.49*g)*(1-SS(30,91,edge)*.49);
            b-=print*21;b+=64*flake+19*SS(42,-5,edge);
            double ink=SS(26,2,edge+g*11)*29-SS(1,0,Abs(edge-7)*.28)*14;
            double light=SS(10,1,Abs(y-272+2*g+6*f))*SS(118,164,x)*SS(502,381,x);
            double split=SS(9,.8,Abs(y-280+f*3));
            b+=light*57-split*36;
            b+=rough*46+pool*10-ink-SS(429,544,x)*15;
            if(edge<0)b-=13;
            double red=SS(131,10,edge)*(.95+.23*v)+pool*.20;
            if(selected)return Rgba(62+b+39*red,11+b*.79+12*red,25+b*.82+19*red,255*a);
            return Rgba(27+b,21+b*.93,24+b*.94,255*a);
        });
    }
    // Hand-drawn copperplate curls meet the two edges of a stippled seal.
    // The Roman numeral is real type, selectable per entry at runtime.
    static void Medallion(){
        Start(1488,536);
        using var canvas=new Bitmap(width,height,PixelFormat.Format32bppArgb);
        using(var g=Graphics.FromImage(canvas)){
            g.SmoothingMode=SmoothingMode.AntiAlias;
            using var ink=new SolidBrush(Color.FromArgb(48,33,39));
            using var pen=new Pen(ink,1.65f);
            using var white=new Pen(Color.FromArgb(224,207,195),1.45f);
            using var hair=new Pen(Color.FromArgb(62,49,46),.93f);
            for(int side=-1;side<=1;side+=2){
                g.ResetTransform();
                g.TranslateTransform(744,268);
                g.ScaleTransform(2*side,2);
                void Jet(Pen p,params float[] v){
                    var pts=new PointF[v.Length/2];
                    for(int j=0;j<pts.Length;j++)pts[j]=new PointF(v[j*2],v[j*2+1]);
                    g.DrawBeziers(p,pts);
                }
                void Wash(params float[] v){
                    var pts=new PointF[v.Length/2];
                    for(int j=0;j<pts.Length;j++)pts[j]=new PointF(v[j*2],v[j*2+1]);
                    using var shape=new GraphicsPath();shape.AddBeziers(pts);shape.CloseFigure();
                    g.FillPath(ink,shape);g.DrawPath(hair,shape);
                }
                Wash(93,3,132,-87,185,-78,239,-13,268,22,329,54,344,10,
                     334,63,267,40,218,-4,169,-49,134,-72,93,3);
                Wash(107,-16,150,-66,183,-33,213,9,236,45,257,54,270,51,
                     226,62,202,26,180,-10,153,-51,124,-37,107,-16);
                Wash(193,-53,225,-40,248,18,286,-15,265,17,219,-17,193,-53);
                Wash(136,-32,157,-41,183,-6,178,26,174,57,143,70,118,42,
                     151,66,182,20,156,-13,150,-20,147,-28,136,-32);
                Wash(186,14,195,25,214,44,237,56,216,52,193,63,186,14);
                Jet(pen,92,12,121,-57,170,-72,236,-8,277,29,317,47,335,24);
                Jet(pen,96,17,124,-37,156,-47,178,-11,199,23,205,55,243,63);
                Jet(pen,99,-19,151,-91,203,-65,240,-21,270,13,310,10,304,-18);
                Jet(hair,91,7,135,-86,172,-96,249,-25,277,2,288,-15,278,-21);
                Jet(pen,134,-30,181,-13,160,62,126,39,104,23,130,-5,144,13,153,27,129,30,133,15);
                Jet(hair,126,-22,160,-27,166,35,140,40);
                Jet(hair,187,-21,202,5,246,65,290,48);
                Jet(pen,253,10,278,41,337,68,346,10,350,-22,311,-19,315,8,320,25,342,8,326,-1);
                Jet(hair,296,24,338,66,374,-12,334,-17,308,-19,304,14,322,18);
                Jet(white,109,-20,146,-76,192,-53,229,-13,250,11,291,41,320,34);
                Jet(white,158,-54,198,-55,214,-21,253,9);
                Jet(white,155,-32,190,-9,201,34,241,48);
                Jet(white,170,6,175,38,154,57,131,48);
                Jet(white,196,32,198,42,209,48,216,50);
                Jet(hair,132,-19,156,-25,148,7,126,1);
                Jet(hair,98,-39,165,-103,188,-76,215,-59);
                g.FillEllipse(ink,130,12,5,5);g.FillEllipse(ink,323,-4,6,6);
                g.FillEllipse(ink,271,-22,7,7);
            }
        }
        var info=canvas.LockBits(new Rectangle(0,0,width,height),ImageLockMode.ReadOnly,canvas.PixelFormat);
        Marshal.Copy(info.Scan0,pixels,0,pixels.Length);
        canvas.UnlockBits(info);
        for(int y=0,k=0;y<height;y++)for(int x=0;x<width;x++,k++){
            double a=x-743.5,b=y-267.5,r=Dist(a,b);
            double u=Fibres(x,y,758),q=Grain(x,y);
            double drip=F(x*.027,y*.031,39)-.5;
            if(r<259){
                double e=r+11*u+q*3,phi=Atan2(b,a);
                double radial=(1+Cos(phi*24))*.5;
                double outer=212+9*radial+u*5;
                double band=Max(SS(3,1,Abs(e-outer)),SS(4,2,Abs(e-208)));
                double edge=SS(227,176,e)*SS(96,189,e);
                double dot=Dist((a+538+b*.19)%18-9,(b+548-a*.19)%18-9);
                double screen=SS(6*edge+1.4,4*edge,dot+q*2.8);
                double pool=SS(205,94,e+drip*46)*SS(-.19,.06,drip+.7*u);
                double core=SS(202,139,e)*SS(105,180,e);
                double absorb=Max(band*.84,Max(screen*edge*.96,Max(.36*core,edge*pool*.79)));
                if(e>184)absorb=Max(absorb,Salt(x,y,25,675)*SS(252,178,e));
                double haze=SS(228,183,e)*(1-absorb);
                double dust=q*34+u*28+drip*38;
                double alpha=Max(absorb,haze*.71);
                if(alpha*255>((uint)pixels[k]>>24)){
                    double stain=alpha>.001?absorb/alpha:0;
                    pixels[k]=Rgba(L(213,54,stain)+dust,L(196,36,stain)+dust,L(182,39,stain)+dust,alpha*255);
                    continue;
                }
            }
            int c=pixels[k];
            if(c==0)continue;
            double l=(u+q)*27;
            pixels[k]=Rgba(((c>>16)&255)+l,((c>>8)&255)+l,(c&255)+l,((uint)c>>24)*(1-.74*SS(.13,.41,.46*u+q*.48+drip)));
        }
        Deposit("Drill");
    }
    static void Marks(){
        // Square gelatin print. The source image is composited in Unity
        // over this continuous dark field. Inside is quiet negative space,
        // outside is a ragged mat, a thin old keyline and loose ink.
        Paint("Cameo",1488,1488,(x,y)=>{
            double dx=x-743.5,dy=y-743.5,s=Max(Abs(dx),Abs(dy)),t=Min(Abs(dx),Abs(dy));
            double f=Fibres(x,y,11),g=Grain(x,y);
            double broad=F(x*.0042,y*.0044,603)-.5;
            double coarse=F(x*.013,y*.014,135)-.5;
            double medium=.72*coarse+.5*broad+.41*f+.16*g;
            double grain=21*g+16*f+11*coarse+13*broad;
            double inner=s-542+6*f+3*g+11*coarse;
            double bow=5*Sin(.01*dx-.007*dy)+coarse*11;
            double outer=s-605+bow+6*f+4*g+SS(543,620,t)*8;
            if(inner<0){
                double halo=Exp(-Pow((dx+220)/526,2)-Pow((dy+156)/581,2));
                double k=grain*.74+47*halo-SS(379,555,s)*17-SS(277,557,dy)*21;
                k-=32*SS(-22,-3,inner)-5*SS(-36,-29,inner);
                double cloud=SS(.08,.21,medium)*SS(401,546,s);
                k+=cloud*16;
                return Rgba(47+k,42+k,46+k);
            }
            if(outer<0){
                double dark=SS(15,0,-outer-f*9)*57+SS(6,0,-outer)*48;
                double mark=SS(.05,.26,medium);
                double corner=SS(366,621,t);
                double edge=SS(28,-1,inner+g*10);
                double stain=(23*edge+34*SS(-52,0,outer)+corner*42)*(.59+.72*mark+coarse*.68);
                double tear=SS(2.4,.7,Abs(edge*48-15+f*17+g*6+5*coarse));
                double line=SS(4,1,Abs(outer+8))*SS(.25,-.04,medium);
                double k=grain*1.4+mark*9-stain-dark-26*line-73*SS(5,0,inner)-corner*17*tear;
                return Rgba(203+k,187+k,181+k);
            }
            double ii=s-610;
            double cast=SS(51,0,outer-20*SS(0,562,dy));
            double pool=Min(SS(.41,.78,.5+medium-.33*Abs(dx+dy)/1420),SS(720,379,t));
            double cut=ii-41-172*medium-24*Sin(.012*t+3.2);
            double halo2=SS(99,2,ii)*SS(-.21,.06,medium)*SS(637,461,t);
            double soak=SS(11,-4,cut)*(.22+.56*pool)*SS(637,500,t);
            double key=SS(3.2,1,Abs(cut))*.19*SS(641,315,t);
            double drop=Salt(x,y,46,64)*.94+Salt(x,y,18,43)*.89+Salt(x,y,8,65)*.62+Salt(x,y,75,910)*.76;
            double fleck=drop*SS(731,208,t)*SS(168,24,ii+g*17);
            double dry=SS(.11,.29,coarse*.53+f*.61+g*.44)*SS(630,268,t);
            fleck+=dry*SS(681,583,s);
            double edgeFade=SS(735,690,s);
            double pigment=Max(Max(key,soak+fleck),Max(halo2*.38+cast*cast*.49,SS(7,0,outer)*.86));
            double l=grain+23*(1-SS(.07,.17,medium));
            return Rgba(36+l,26+l,31+l,255*C(pigment)*edgeFade);
        });
        Paint("Initial",512,512,(x,y)=>{
            double dx=Abs(x-255.5),dy=Abs(y-255.5),g=Grain(x,y),f=Fibres(x,y,29);
            double v=F(x*.022,y*.022,139)-.5;
            double p=dx+dy-229+g*4+f*5;
            double bloom=SS(.02,.16,v+f*.47+g*.24)*SS(149,5,-p);
            double tint=g*22+f*13+v*16+57*bloom+41*SS(3,.5,Abs(p+3));
            double w=SS(-.22,-.34,g*.59+v*.71+f*.43)*SS(160,11,-p);
            double alpha=SS(2,-1,p)*(1-.67*w)+SS(4,.5,Abs(p-10))*.8;
            return Rgba(27+tint,21+tint*.73,31+tint*.77,250*alpha);
        });
        // Dry brush beneath a geographical place name.
        Paint("Legend",496,132,(x,y)=>{
            double g=Grain(x,y),f=Fibres(x,y,103);
            double s=Abs(x-248),t=Abs(y-66);
            double warp=Torn(x,y,87,29)*.73;
            double d=Min(213-s+f*51+g*9,36-t+warp+f*26+g*5)-SS(125,246,s)*23;
            double wash=SS(-6,8,d)+.54*SS(-12,10,Min(225-s,26-t+g*5+16*f));
            return Mask(C(wash)*(.93+f*.29+g*.22)*SS(235,158,s));
        });
        Paint("Fleuron",924,168,(x,y)=>{
            double g=Grain(x,y),f=Fibres(x,y,156);
            double d=Abs(y-83.5+.43*Sin(.041*x)+1.4*g+f*1.91),s=Abs(461.5-x);
            double m=Min(432-s,3.6-d);
            double kite=Abs(s-354)+d;
            m=Max(m,36-kite);
            double thin=Min(Max(2.6-Abs(kite-48),Max(1.92-Abs(kite-57),1.5-Abs(kite-67))),33+f*16-Abs(s-354));
            double bands=Abs(s-60)+d*1.19;
            thin=Max(thin,Max(1.5-Abs(bands-36),2.13-Abs(bands-26)));
            m=Max(m,13-bands);
            thin=Max(thin,Min(35-d,1.83-Abs(Abs(s-196)-d*.86)));
            double stain=SS(.04,.23,.46*f+.37*g+.46*(F(x*.026,y*.021,72)-.5));
            double w=Max(SS(13,-1,kite-39),Max(SS(43,0,bands),SS(27,0,d)));
            double rough=Max(w*stain*.47,Salt(x,y,19,308)*SS(95,15,kite)*.85);
            double a=Max(SS(-1,1,m+2*f+1.7*g),SS(-1,1,thin+.85*f+.41*g)*.72);
            return Mask(Max(rough,a*(1-.47*stain))*SS(83,61,d));
        });
        Paint("Arrow",160,152,(x,y)=>{
            double s=Abs(y-76),g=Grain(x,y);
            double m=Min(Min(56-s,x-46-s*.47),121-x-s*1.09);
            double chevron=Min(49-s,5-Abs(78-x-s*1.08));
            return Mask(SS(-1,.95,Max(chevron,m)+g*2));
        });
        // Soft coverage across a fine engraved leader survives subpixel tilt.
        Paint("Lead",16,32,(x,y)=>Mask(SS(10,1,Abs(y-15.5))));
        if(Want("Drill"))Medallion();
        Paint("Thumb",140,140,(x,y)=>{
            double d=Dist(x-70,y-70),g=Grain(x,y);
            double l=Flax(x,y,21)*.87;
            if(d<19)return Rgba(127+l,28+l,56+l);
            if(d<32)return Rgba(240+l,220+l,203+l);
            if(d<44)return Rgba(129+l,84+l,64+l);
            return Rgba(62+l,38+l,44+l,255*SS(50,47,d+g));
        });
        Paint("Thread",896,20,(x,y)=>{
            double g=Grain(x,y),p=Abs(y-10+g*2.4+2*(N(x*.012,.2)-.5));
            return Mask(SS(2.8,.28,p)*SS(-1,44,Rim(x,10)*4)*(1+g*.53));
        });
        Paint("Diamond",256,256,(x,y)=>{
            double p=Abs(x-127)+Abs(y-127),f=Fibres(x,y,92),g=Grain(x,y);
            double a=Max(SS(105,101,p+f*5+g*2),SS(3.5,1.4,Abs(p-114)+f*3+g*3));
            double wear=SS(.14,.32,f+.33*g);
            return Mask(a*(1.023+g*.26-wear*.18));
        });
        Paint("PlayerMark",128,128,(x,y)=>{
            double a=Abs(x-64),b=y-9;
            double tip=Min(b*.417-a,102-.462*(51-a)-b);
            return Mask(SS(-2.7,.6,tip));
        });
        Paint("Heading",180,180,(x,y)=>{
            double x1=x-90,y1=y-90;double r=Dist(x1,y1);
            double line=Max(2.5-Abs(r-76),1.65-Abs(r-66));
            return Mask(SS(-1,.35,line+.42*Grain(x,y)));
        });
    }
    // Small pen-cut ornament on the otherwise empty evidence half-title.
    // Directional barbs, stem and the line it writes are parametric.
    static void PenCut(){
        Paint("Quill",864,560,(x,y)=>{
            double g=Grain(x,y),f=Fibres(x,y,119);
            double a=x-157,b=464-y;
            double along=.838*a+.546*b;
            double perp=.838*b-.546*a;
            double q=along/691;
            double curve=56*Sin(PI*q)+14*Sin(2*PI*q);
            double wick=perp-curve;
            double field=Min(along+7,674-along);
            double weight=Max(1,6.5*Pow(1-C(q),.7));
            double stem=SS(-1.4,1.3,Min(field,weight-Abs(wick)+.7*g));
            double light=SS(.237,.364,q)*SS(.999,.93,q);
            double t=(q-.246)/.754;
            double reach=Pow(Max(0,Sin(PI*Pow(C(t),.905))),.74);
            double ray=along-(wick>0?.93:1.19)*Abs(wick)+.0026*wick*wick;
            double notch=SS(.57,.96,N(ray*.054,3.24,16))*36+SS(.79,.94,N(ray*.19,.284,5))*26;
            double width=reach*(wick>0?113:84)+f*13+3*g-notch;
            double fibers=Sin(ray*.764+f*1.4+.013*perp);
            double fan=light*SS(width+2,width-3,Abs(wick))*
                SS(5,11,Abs(wick))*(.35+.49*SS(.24,.45,fibers)+.21*SS(width-32,width-6,Abs(wick)));
            double n=141+7*f;
            double under=Abs(y-472+Sin(x*.018)*3+2*Sin(.06*x)+1.25*g);
            double line=SS(3,1,under)*SS(52,n,x)*SS(748,301,x);
            double flourish=SS(2,.44,Abs(y-497+Sin(x*.014)*9))*SS(88,178,x)*SS(549,303,x);
            return Mask(Max(Max(stem,line),Max(fan,flourish))*(.95+g*.23+f*.14));
        });
    }
    static void Base(){PenCut();Stationery();Marks();Ribbon(false);Ribbon(true);}
    // Six screen-print symbols. The same high contrast shapes are readable
    // in small ribbon proofs. Draw on transparency.
    static void Icons(){
        if(!Want("Emblems"))return;
        Start(1536,1024);
        using var b=new Bitmap(width,height,PixelFormat.Format32bppArgb);
        using var g=Graphics.FromImage(b);g.SmoothingMode=SmoothingMode.AntiAlias;
        using var ivory=new SolidBrush(Color.FromArgb(255,250,235,225));
        using var red=new SolidBrush(Color.FromArgb(255,237,150,157));
        using var mid=new SolidBrush(Color.FromArgb(255,190,164,166));
        using var dim=new SolidBrush(Color.FromArgb(255,60,44,50));
        using var dark=new SolidBrush(Color.FromArgb(255,38,30,35));
        using var line=new Pen(ivory,11){LineJoin=LineJoin.Round,StartCap=LineCap.Round,EndCap=LineCap.Round};
        using var thin=new Pen(mid,5){LineJoin=LineJoin.Round,StartCap=LineCap.Round,EndCap=LineCap.Round};
        using var hair=new Pen(ivory,4);
        using var accent=new Pen(red,13){LineJoin=LineJoin.Round};
        using var nib=new Pen(dark,9){LineJoin=LineJoin.Round,EndCap=LineCap.Round,StartCap=LineCap.Round};
        PointF[] P(params float[] seq){
            var pts=new PointF[seq.Length/2];
            for(int i=0;i<pts.Length;i++)pts[i]=new PointF(seq[i*2],seq[2*i+1]);
            return pts;
        }
        void Face(Brush brush,Pen border,params float[] v){
            var pts=P(v);if(brush!=null)g.FillPolygon(brush,pts);if(border!=null)g.DrawPolygon(border,pts);
        }
        void Ink(Pen stroke,params float[] v)=>g.DrawLines(stroke,P(v));
        void Disc(Brush brush,Pen border,float x,float y,float r){
            if(brush!=null)g.FillEllipse(brush,x-r,y-r,r*2,r*2);if(border!=null)g.DrawEllipse(border,x-r,y-r,r*2,r*2);
        }
        void Cell(int id,float tilt=0){
            g.ResetTransform();g.TranslateTransform(256+(id%3)*512,256+(id/3)*512);g.RotateTransform(tilt);g.TranslateTransform(-256,-256);
        }
        // A sheet and magnifier.
        Cell(0,-8);
        Face(dim,thin,89,115,302,76,352,362,141,400);
        Face(dark,line,110,80,301,80,360,139,360,375,110,375);
        Ink(thin,300,81,300,139,359,139);
        Ink(line,143,143,236,143);Ink(thin,143,175,316,175);Ink(thin,143,206,254,206);Ink(thin,143,237,216,237);
        Ink(thin,143,312,205,312);Ink(thin,143,340,219,340);
        Disc(dark,null,291,274,110);Disc(dim,line,291,274,87);
        g.DrawArc(hair,226,209,130,130,192,85);
        Face(ivory,nib,364,323,444,405,409,440,335,346);Ink(accent,365,344,423,408);
        Ink(nib,392,356,361,386);
        Face(red,null,293,228,304,260,336,272,304,284,293,318,280,284,248,272,280,260);
        // Single head in an identity photograph.
        Cell(1,4);
        g.TranslateTransform(257,255);g.RotateTransform(-11);g.DrawRectangle(thin,-132,-165,278,328);g.RotateTransform(11);g.TranslateTransform(-257,-255);
        Face(dark,line,107,89,391,89,391,413,107,413);
        g.DrawRectangle(thin,126,110,246,231);
        using(var head=new GraphicsPath()){
            head.AddBezier(174,228,148,117,272,100,309,164);
            head.AddBezier(309,164,326,189,311,233,336,267);
            head.AddBezier(336,267,320,269,291,259,280,249);
            head.AddBezier(280,249,271,266,269,280,286,290);
            head.AddBezier(286,290,311,295,345,307,354,339);
            head.AddLine(354,339,145,339);
            head.AddBezier(145,339,148,311,177,304,208,291);
            head.AddBezier(208,291,222,282,224,264,214,252);
            head.AddBezier(214,252,195,268,166,270,154,267);
            head.AddBezier(154,267,167,260,172,242,174,228);head.CloseFigure();g.FillPath(ivory,head);
        }
        Ink(nib,217,290,247,316,280,290);Face(red,null,247,301,263,318,247,338,232,318);
        Ink(accent,148,374,264,374);
        Ink(thin,283,374,350,374);
        Face(red,nib,269,75,347,75,359,104,281,104);
        // Folded plan, contour, and location mark.
        Cell(2,-4);
        Face(dim,line,63,148,185,104,306,148,431,104,431,367,306,412,185,367,63,412);
        Ink(hair,185,105,185,368);Ink(hair,306,148,306,411);
        Ink(thin,79,238,126,221,126,156);Ink(thin,155,146,155,246,80,271);
        Ink(thin,205,148,235,158,235,209,284,227);
        Ink(thin,205,348,205,253,258,273,258,303,286,313);
        Ink(thin,326,383,326,329,377,312,377,256,416,242);
        using (var route=new Pen(ivory,8){DashStyle=DashStyle.Dash})g.DrawCurve(route,P(103,349,158,301,239,341,301,306,329,259),.63f);
        Disc(ivory,null,103,349,11);
        using(var pin=new GraphicsPath()){
            pin.AddBezier(328,262,311,230,249,178,249,124);
            pin.AddBezier(249,124,250,19,407,19,407,124);
            pin.AddBezier(407,124,407,175,347,224,328,262);g.FillPath(red,pin);g.DrawPath(nib,pin);
        }
        Disc(dark,null,328,126,32);Disc(ivory,null,328,126,20);
        // Rules: a judge's hammer and block in profile.
        Cell(3);
        Face(mid,nib,80,387,288,387,312,418,56,418);Ink(line,61,416,307,416);
        Face(red,null,99,363,268,363,286,385,80,385);
        var state=g.Save();g.TranslateTransform(208,202);g.RotateTransform(-37);
        Face(ivory,nib,-24,37,23,37,27,250,39,271,31,303,-29,303,-37,272,-26,250);
        Ink(nib,-10,250,-10,82);Ink(accent,-23,255,22,255);
        Face(dim,line,-96,-54,96,-54,96,53,-96,53);
        for(int side=-1;side<=1;side+=2){
            var ss=g.Save();g.ScaleTransform(side,1);
            Face(ivory,nib,81,-73,112,-73,131,-86,164,-86,164,86,131,86,112,72,81,72);
            Ink(nib,130,-70,130,70);Ink(thin,56,-52,56,52);g.Restore(ss);
        }
        Face(red,null,0,-34,27,0,0,34,-27,0);
        g.Restore(state);
        // A notebook with a real spine, margin and silk marker.
        Cell(4,2);
        Face(dim,line,54,125,452,125,452,400,301,400,274,417,238,417,209,400,54,400);
        for(int side=-1;side<=1;side+=2){
            var ss=g.Save();g.TranslateTransform(254,0);g.ScaleTransform(side,1);
            using(var page=new GraphicsPath()){
                page.AddBezier(0,130,38,98,117,92,173,99);
                page.AddLine(173,99,173,370);
                page.AddBezier(173,370,117,361,43,365,0,394);page.CloseFigure();
                g.FillPath(dark,page);g.DrawPath(line,page);
            }
            for(int y=173;y<347;y+=41)g.DrawBezier(thin,27,y,60,y-19,101,y-21,y==337?86:142,y-22);
            g.Restore(ss);
        }
        Face(red,nib,304,104,355,96,355,232,330,204,304,240);
        // Eight-tooth mechanism, cut from one plate.
        Cell(5,8);
        var cogs=new List<PointF>();
        for(int k=0;k<8;k++)foreach(var a in new[]{(-22.5,158),(-12.5,158),(-9.5,201),(9.5,201),(12.5,158)}){
            double d=(k*45+a.Item1)*PI/180;
            cogs.Add(new PointF(256+(float)(a.Item2*Cos(d)),256+(float)(a.Item2*Sin(d))));
        }
        g.FillPolygon(dim,cogs.ToArray());g.DrawPolygon(line,cogs.ToArray());
        Disc(dark,thin,256,256,119);Disc(dark,line,256,256,85);Disc(red,null,256,256,50);Disc(dark,null,256,256,28);
        for(int k=0;k<8;k++){
            double d=k*PI/4;
            Disc(ivory,null,256+139*(float)Cos(d),256+139*(float)Sin(d),6);
        }
        // Very slight dry ink dropout and registration variation. Source
        // strokes and the transparent gutter are preserved even in BC7.
        g.Flush();
        var data=b.LockBits(new Rectangle(0,0,width,height),ImageLockMode.ReadOnly,b.PixelFormat);
        Marshal.Copy(data.Scan0,pixels,0,pixels.Length);b.UnlockBits(data);
        for(int y=0,k=0;y<height;y++)for(int x=0;x<width;x++,k++){
            int t=pixels[k];if(t==0)continue;
            double a=(uint)t>>24;double grain=Grain(x,y),f=Fibres(x,y,31);
            double fade=SS(.135,.31,f+grain*.38);
            double value=1+grain*.22+f*.21;
            pixels[k]=Rgba(((t>>16)&255)*value,((t>>8)&255)*value,(t&255)*value,a*(.986-fade*.65));
        }
        Deposit("Emblems");
    }
    public static void Run(string folder,string picks){dst=folder;selection=picks;Base();Icons();}
}
