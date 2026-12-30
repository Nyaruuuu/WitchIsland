using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using static System.Math;
using System.Globalization;


// North-up chapter diagrams in Unity metres. The survey locates visitors;
// the printing plate describes rooms and connections only.
// No imported game UI sprites, fonts, saved progress or screenshot tracing.
public static class EngraveAtlas {
    static string output;
    static double N(string s)=>double.Parse(s,CultureInfo.InvariantCulture);
    static int B(double a)=>Max(0,Min(255,(int)Round(a)));
    static double H(int x,int y,int seed=0) {
        uint t=unchecked((uint)(x*17634841+y*897791981+seed*1140071481));
        unchecked{t=(t^(t>>16))*0x7feb352d;t=(t^(t>>15))*0x846ca68b;t^=t>>16;}
        return t/4294967296.0;
    }
    static double L(double a,double b,double t)=>a+(b-a)*t;
    static double Noise(double u,double v,int seed=0){
        int i=(int)Floor(u),j=(int)Floor(v); u-=i;v-=j;
        u=u*u*(3-2*u);v=v*v*(3-2*v);
        return L(L(H(i,j,seed),H(i+1,j,seed),u),L(H(i,j+1,seed),H(i+1,j+1,seed),u),v);
    }
    static int W,Ht;
    static Bitmap Bit(int[] v){
        var b=new Bitmap(W,Ht,PixelFormat.Format32bppArgb);
        var d=b.LockBits(new Rectangle(0,0,W,Ht),ImageLockMode.WriteOnly,b.PixelFormat);
        Marshal.Copy(v,0,d.Scan0,v.Length);b.UnlockBits(d);return b;
    }
    static void Save(Bitmap b,string key){
        // Dry, slightly broken edges printed onto the same paper as the text.
        int[] pixels=new int[W*Ht];
        var r=new Rectangle(0,0,W,Ht);
        var data=b.LockBits(r,ImageLockMode.ReadOnly,b.PixelFormat);
        Marshal.Copy(data.Scan0,pixels,0,pixels.Length);b.UnlockBits(data);
        int[] ink=new int[pixels.Length];
        for(int j=0;j<Ht;j++)for(int i=0;i<W;i++){
            int k=j*W+i;
            double n=H(i,j,45);
            double u=Noise(i*.18,j*.18,7);
            int px=Min(W-1,Max(0,i+(int)Round((n-.5)*1.67+(u-.5)*2.33+(Noise(i*.028,j*.028,71)-.5)*3.9)));
            int py=Min(Ht-1,Max(0,j+(int)Round((H(i,j,2)-.5)*1.67+(Noise(i*.17,j*.17,17)-.5)*2.4+(Noise(i*.024,j*.024,43)-.5)*3.8)));
            int p=pixels[py*W+px];
            double a=(uint)p>>24;
            a=(a*.67+.33*((uint)pixels[k]>>24))*(.946+(n-.5)*.42+(u-.5)*.28+(Noise(i*.048,j*.051,157)-.5)*.24);
            ink[k]=(p&0xFFFFFF)|(B(a)<<24);
        }
        using var result=Bit(ink);
        result.Save(Path.Combine(output,"Plan"+key+".png"),ImageFormat.Png);
    }

    sealed class Plate:IDisposable {
        readonly Bitmap paper;
        readonly Graphics g;
        readonly double west,north,factor;
        const float S=2;
        public Plate(string[] row){
            west=N(row[6]);north=N(row[7]);factor=N(row[5])*S;
            W=4*(int)Ceiling(N(row[8])*factor/4);
            Ht=4*(int)Ceiling(N(row[9])*factor/4);
            paper=new Bitmap(W,Ht,PixelFormat.Format32bppArgb);
            g=Graphics.FromImage(paper);
            g.SmoothingMode=SmoothingMode.AntiAlias;
            g.PixelOffsetMode=PixelOffsetMode.HighQuality;
            g.Clear(Color.Transparent);
        }
        public void Dispose(){g.Dispose();paper.Dispose();}
        public void Finish(string key){g.Flush();Save(paper,key);}
        PointF Pt(double x,double z)=>new PointF((float)((x-west)*factor),(float)((north-z)*factor));
        static Pen Nib(float weight,int depth){
            return new Pen(Color.FromArgb(depth,54,33,39),S*weight){
                LineJoin=LineJoin.Miter,StartCap=LineCap.Square,EndCap=LineCap.Square
            };
        }
        // One broad ink nib and a dry offset. Interiors remain clear, so a
        // label and the moving compass needle never compete with furniture.
        void Draw(GraphicsPath path,float w,int density=218){
            if(w>3.2){
                using var edge=Nib(w+5,21);
                using var rim=Nib(w+1.7f,37);
                g.DrawPath(edge,path);
                var shift=g.Save();g.TranslateTransform(1.8f,2.8f);g.DrawPath(rim,path);g.Restore(shift);
            }
            using var p=Nib(w,density);g.DrawPath(p,path);
        }
        void Path(float width,bool closed,params double[] xy){
            if(xy.Length<4||xy.Length%2!=0)throw new InvalidDataException("Expected pairs");
            var points=new PointF[xy.Length/2];for(int i=0;i<points.Length;i++)points[i]=Pt(xy[i*2],xy[i*2+1]);
            using var trace=new GraphicsPath();trace.AddLines(points);
            if(closed)trace.CloseFigure();Draw(trace,width);
        }
        void Outer(params double[] xy)=>Path(8.1f,true,xy);
        void Face(params double[] xy)=>Path(8.1f,false,xy);
        void Part(params double[] xy)=>Path(5.2f,false,xy);
        void Thin(params double[] xy)=>Path(2.67f,false,xy);
        void Room(double x0,double z0,double x1,double z1,float w=5.2f)=>Path(w,true,x0,z0,x1,z0,x1,z1,x0,z1);
        void Door(double x,double z,double angle=0,double units=39){
            var a=Pt(x,z);
            var state=g.Save();g.TranslateTransform(a.X,a.Y);g.RotateTransform((float)angle);
            float extent=S*(float)units*.5f,half=S*5.9f;
            using var white=new SolidBrush(Color.FromArgb(255,202,184,182));
            using var pen=Nib(2.72f,239);
            g.FillRectangle(white,-extent,-half,extent*2,half*2);
            g.DrawRectangle(pen,-extent,-half,extent*2,half*2);
            g.Restore(state);
        }
        void Steps(double x0,double z0,double x1,double z1,int n,bool alongX){
            Room(x0,z0,x1,z1,3.1f);
            for(int j=1;j<n;j++){
                double t=j/(double)n;
                if(alongX)Thin(L(x0,x1,t),z0,L(x0,x1,t),z1);
                else Thin(x0,L(z0,z1,t),x1,L(z0,z1,t));
            }
        }
        void Circle(double x,double z,double radius,float width){
            var c=Pt(x-radius,z+radius);float d=(float)(2*factor*radius);
            using var ring=new GraphicsPath();
            ring.AddEllipse(c.X,c.Y,d,d);Draw(ring,width);
        }
        public void Ground(){
            // Main floor and the circular court. The entrance joins the
            // southwest tangent of the court at the actual door.
            Face(29.12,.51,27.29,-1.99,25.67,-1.99,25.67,16.55,
                15.05,16.55,15.05,9.92,11.56,9.92,11.56,6.49,6.8,6.49,6.8,5.06,
                1.95,5.06,1.95,16.21,-7.36,16.21,-7.36,9.23,-16.29,9.23,-16.29,15.84,
                -23.48,15.84,-23.48,22.42,-25.51,24.62,-30.91,24.62,-32.94,22.42,
                -32.94,15.84,-35.45,15.84,-35.45,28.63,-50.1,28.63,-50.1,9.26,
                -51.94,9.26,-51.94,-6.55,-42.48,-6.55,-42.48,-18.69,-13.67,-18.69,
                -13.67,-7.24,-2.25,-7.24,-2.25,-10.05,1.64,-10.05,1.64,-7.24,
                31.9,-7.24,30,-5.48,33.4,-3.87);
            Circle(41.94,8.99,15.52,8.1f);
            Part(-50.1,17.55,-40.7,17.55,-40.7,15.84,-35.45,15.84);
            Part(-40.7,15.84,-40.7,9.34);
            Part(-50.1,9.26,-32.94,9.26,-32.94,15.84,-23.48,15.84,-23.48,9.26,-16.29,9.26);
            Part(-48.18,9.26,-48.18,-3.47,-38.55,-3.47);
            Part(-48.18,5.45,-38.55,5.45);
            Room(-38.55,5.45,-17.82,-15.08);
            Part(-17.82,5.45,-5.31,5.45);
            Part(-17.82,.12,-5.31,.12,-5.31,-7.24);
            Part(-17.82,-4.62,-5.31,-4.62);
            Part(-13.3,.12,-13.3,-4.62);
            Part(-2.25,-7.24,1.64,-7.24);
            Part(6.81,5.06,6.81,-7.24);
            Part(11.56,6.49,11.56,-2.48,25.67,-2.48,25.67,-1.99);
            Part(15.05,9.92,25.67,9.92);
            Steps(-13.93,.18,-8.5,5.29,6,true);
            Thin(-13.93,2.72,-8.5,2.72);
            Steps(.12,2.65,4.25,5.05,5,true);
            Steps(4.25,.03,6.75,2.65,3,false);
            Door(-41.05,28.63,0,49);Door(-28.22,24.62,0,46);
            Door(-42.28,9.26,0,34);Door(-37.3,9.26,0,30);Door(-20.4,9.26,0,35);
            Door(-51.94,7.44,90,32);Door(-48.18,7.44,90,32);
            Door(-42.33,5.45);Door(-28.22,5.45,0,52);Door(-15.32,-18.69);
            Door(-5.31,-1.67,90,31);Door(-5.31,-6.17,90,24);Door(-15.42,-4.62,0,30);
            Door(-.3,-7.24,0,46);Door(-.3,-10.05,0,46);
            Door(6.81,-5.35,90,38);Door(11.56,1.75,90,47);Door(22.71,9.92);
            Door(30.96,-1.98,45,54);
        }
        public void Upper(){
            Outer(-54.18,14.87,-13.63,14.87,-13.63,10.85,-2.42,10.85,-2.42,5.13,
                  7.08,5.13,7.08,-3.83,11.98,-3.83,11.98,22.15,25.8,22.15,25.8,-3.83,
                  22.35,-3.83,22.35,-7.38,-13.65,-7.38,-13.65,-19.01,-18.62,-19.01,
                  -18.62,-26.3,-34.98,-26.3,-34.98,-18.78,-42.72,-18.78,-42.72,-6.53,
                  -52.23,-6.53,-52.23,5.14,-54.18,5.14);
            Part(-50.17,5.14,-50.17,11.49,-18.4,11.49,-18.4,5.44);
            Part(-50.17,8.9,-38.86,8.9,-38.86,10.1,-18.4,10.1);
            Part(-48.16,8.9,-48.16,-2.8,-38.58,-2.8);
            Room(-38.58,5.44,-17.62,-15.15);
            Part(-30.23,5.44,-30.23,3.41,-26.18,3.41,-26.18,5.44);
            Part(-30.23,-15.15,-30.23,-13.05,-26.18,-13.05,-26.18,-15.15);
            Part(-31.37,-15.15,-31.37,-22.83,-22.57,-22.83,-22.57,-15.15);
            Part(-2.42,5.13,-2.42,-2.45,7.08,-2.45);
            Part(11.98,-3.83,22.35,-3.83);
            Steps(.05,-2.3,4.32,.02,6,true);Steps(4.32,.02,6.78,2.7,3,false);
            Door(-28.22,5.44,0,47);Door(-28.22,-15.15,0,47);
            Door(-22.57,-20.62,90,37);Door(-18.4,7.85,90,34);
            Door(-2.42,-.89,90,33);Door(18.35,-3.83,0,45);
        }
        public void Prison(){
            // Seven cells, the common hall, and the two opposed punishment
            // wings. Show partitions and doors. No furniture or machinery.
            Outer(-47.2,24,-21.78,24,-21.78,19.8,-20.03,19.8,-20.03,16,
                -20.91,16,-20.91,13.28,-5.34,13.28,-5.34,2.93,-13.86,2.93,
                -13.86,5.45,-8.52,5.45,-8.52,10.09,-22.4,10.09,-22.4,-9.33,
                -19.29,-9.33,-19.29,-1.1,.79,-1.1,.79,-20.24,-19.29,-20.24,
                -19.29,-12.96,-22.4,-12.96,-22.4,-13.65,-26.1,-13.65,-26.1,10.09,
                -39.82,10.09,-39.82,4.86,-36.65,4.86,-36.65,-4.42,-45.74,-4.42,
                -45.74,4.86,-42.87,4.86,-42.87,13.28,-26.69,13.28,-26.69,16,
                -48.42,16,-48.42,19.8,-47.2,19.8);
            Part(-47.2,19.8,-21.78,19.8);
            for(int i=1;i<7;i++){double x=-47.2+i*25.42/7;Part(x,19.8,x,24);}
            Part(-26.69,16,-20.91,16);Part(-26.69,9.51,-20.91,9.51);
            Part(-26.69,10.09,-26.69,13.28);Part(-42.87,5.2,-39.82,5.2);
            Part(-22.4,-9.33,-22.4,-12.96);Part(-19.29,-7.78,.79,-7.78);Part(-19.29,-13.6,.79,-13.6);
            for(int i=1;i<4;i++){
                double x=-19.29+i*5.02;Part(x,-1.1,x,-7.78);Part(x,-13.6,x,-20.24);
            }
            Steps(-13.86,2.93,-8.52,5.45,6,true);
            for(int i=0;i<7;i++)Door(-47.2+(i+.5)*25.42/7,19.8,0,19);
            for(int i=0;i<4;i++){
                double x=-19.29+(i+.5)*5.02;
                Door(x,-7.78,0,28);Door(x,-13.6,0,28);
            }
            Door(-41.3,5.2,0,26);Door(-26.69,11.73,90,30);
            Door(-23.28,16,0,41);Door(-24.26,9.51,0,39);Door(-22.4,-10.65,90,33);
        }
        public void Lodges(){
            foreach(double x in new[]{31.59,41.94,52.29}){
                Room(x-2.89,58.86,x+2.89,53.37,7.8f);
                Part(x-2.89,58.86,x-4.19,58.86,x-4.19,52.17,x+2.89,52.17,x+2.89,53.37);
                Door(x+1.43,53.37,0,34);
            }
            Steps(43.79,55.35,46.02,56.53,4,true);
        }
        public void Landing(){
            Outer(38.5,55.43,43.41,55.43,43.41,59.02,50.64,59.02,50.64,51.2,38.5,51.2);
            Part(43.41,55.43,48.89,55.43,48.89,57.5,44.25,57.5);
            Part(43.56,55.43,43.56,51.2);
            Steps(44.25,57.5,46.32,59.02,5,true);Door(43.56,53.36,90,72);
        }
        public void Frost(){
            Outer(6.84,52.83,27.96,52.83,27.96,37.48,37.72,37.48,37.72,46.11,
                43.75,46.11,43.75,51.3,38.53,51.3,38.53,55.49,49.6,55.49,
                49.6,48.74,46.42,48.74,46.42,46.11,49.92,46.11,49.92,37.48,
                55.92,37.48,55.92,52.83,85.16,52.83,85.16,2.05,55.92,2.05,
                55.92,17.06,27.96,17.06,27.96,2.05,6.84,2.05);
            Part(27.96,37.48,27.96,31);Part(27.96,24,27.96,17.06);
            Part(55.92,37.48,55.92,29);Part(55.92,26,55.92,17.06);
            Part(37.72,37.48,49.92,37.48);Part(43.75,46.11,46.42,46.11);
            Part(43.75,55.49,43.75,51.3,47.01,51.3);
            Door(43.75,53.36,90,38);Door(45.97,37.48,0,37);Door(41.94,17.06,0,68);
        }
        public void Hall(bool lower){
            const double a=13.02,b=70.85;
            Face(a,-50.05,a,1.9,28.03,1.9,28.03,16.96,55.89,16.96,55.89,1.9,b,1.9,b,-50.05);
            Part(a,-50.05,b,-50.05);
            // Only the stone flight joins these elevations on foot.
            Steps(14.61,-6.37,17.57,-30.65,9,false);
            if(!lower){
                Door(41.94,16.96,0,50);
                Part(40.65,-50.05,40.65,-52.1,27.96,-52.1,27.96,-62.2,46.9,-62.2,
                     46.9,-60.39,71.84,-60.39,71.84,-54.24,46.9,-54.24,
                     46.9,-52.1,43.12,-52.1,43.12,-50.05);
                Door(41.94,-50.05,0,29);
            }
        }
        void Stream(float size,params double[] xz){
            var pts=new PointF[xz.Length/2];
            for(int i=0;i<pts.Length;i++)pts[i]=Pt(xz[2*i],xz[2*i+1]);
            using var path=new GraphicsPath();
            path.AddCurve(pts,.5f);
            Draw(path,size,138);
            using var incise=Nib(size*.53f,200);
            incise.Color=Color.FromArgb(179,184,167,161);
            g.DrawPath(incise,path);
        }
        void Compound(bool garden){
            if(garden){
                Stream(14,-76,1,-68,7,-60,7,-51,7);
                Stream(11,-42,36,-42,29);
                Stream(14,-40,36,-12,36,22,42,44,43,63,39,68,20,
                     66,-12,39,-22,4,-32,-15,-30,-35,-33,-53,-25,-59,7,-52,30,-40,36);
                Stream(13,0,-8,-.3,-30,0,-57,4,-62);
                Stream(18,-125,-47,-100,-43,-70,-49,-48,-42,-27,-49,-21,-51);
            } else {
                Stream(6,-180,-32,-122,-29,-79,-43,-43,-42,-23,-50);
            }
            float rim=garden?5.8f:3.4f;
            // This is the whole precinct. Only the building envelopes, the
            // inner court, and the entrance belong on this scale.
            Path(rim,true,-52,10,-50,10,-50,28.6,-35.4,28.6,-35.4,15.8,-32.9,15.8,
                -32.9,22.5,-30.9,24.6,-25.5,24.6,-23.5,22.5,-23.5,15.8,-16,15.8,
                -16,9,-7.3,9,-7.3,16.2,2,16.2,2,5,11.6,5,11.6,10,15,10,
                15,16.5,25.7,16.5,25.7,-2.1,27.4,-2.1,29,.3,33,-3.8,
                30,-7.3,2,-7.3,2,-11,-2,-11,-2,-7.3,-13.6,-7.3,-13.6,-18.7,
                -42.5,-18.7,-42.5,-6.5,-52,-6.5);
            Circle(41.94,8.99,15.52,rim);
            Room(-38.55,5.45,-17.82,-15.08,garden?4:2);
            foreach(double x in new[]{31.59,41.94,52.29})Room(x-3.41,59,x+3.41,52,garden?4.7f:2);
        }
        public void Isle(string source,long relief){
            // Follow the coast of the shipped terrain. Use a single
            // smoothed outline instead of elevation contours or hill shading.
            using var fs=File.OpenRead(System.IO.Path.Combine(source,"Inputs/Folio/Relief.f32"));
            fs.Position=relief;
            var buf=new byte[1025*1025*4];fs.ReadExactly(buf);
            var heights=new float[1025*1025];Buffer.BlockCopy(buf,0,heights,0,buf.Length);
            const int samples=108;
            double[] radii=new double[samples];
            for(int i=0;i<samples;i++){
                double a=i*PI*2/samples;
                for(int j=450;j>=80;j--){
                    int x=(int)Round(j*Cos(a)),z=(int)Round(j*Sin(a));
                    if(heights[x+512+(512-z)*1025]>-55.99){radii[i]=j;break;}
                }
                if(radii[i]<100)throw new InvalidDataException("Island relief missing");
            }
            var pts=new PointF[samples];
            for(int i=0;i<samples;i++){
                double a=i*PI*2/samples;
                double r=radii[i]*.54+.23*(radii[(i+samples-1)%samples]+radii[(i+1)%samples]);
                pts[i]=Pt(r*Cos(a),r*Sin(a));
            }
            using var coast=new GraphicsPath();coast.AddClosedCurve(pts,.54f);
            Draw(coast,7.8f);
            using var lake=new GraphicsPath();
            lake.AddClosedCurve(new[]{Pt(-276,31),Pt(-247,58),Pt(-188,49),Pt(-157,53),
                Pt(-154,25),Pt(-150,8),Pt(-164,-24),Pt(-221,-35),Pt(-258,-28),Pt(-254,-6)});
            Draw(lake,4.4f,185);
            Room(-22,174,24,167,3.6f);
            Room(146,-34,259,-104,4.5f);
            Compound(false);
        }
        public void Roads()=>Compound(true);
    }
    public static void Render(string source,long relief,string destination,string selection=""){
        output=destination;
        var chosen=new HashSet<string>(selection.Split(','),StringComparer.OrdinalIgnoreCase);
        foreach(string raw in File.ReadLines(Path.Combine(source,"Inputs/Folio/Sheets.txt"))){
            if(string.IsNullOrWhiteSpace(raw)||raw.StartsWith("#"))continue;
            string[] t=raw.Split((char[])null,StringSplitOptions.RemoveEmptyEntries);
            string key=t[0];
            if(selection.Length!=0&&!chosen.Contains(key))continue;
            using var plate=new Plate(t);
            switch(key){
            case "Isle":plate.Isle(source,relief);break;
            case "Gardens":plate.Roads();break;
            case "Ground":plate.Ground();break;
            case "Upper":plate.Upper();break;
            case "Prison":plate.Prison();break;
            case "Lodges":plate.Lodges();break;
            case "Landing":plate.Landing();break;
            case "Frost":plate.Frost();break;
            case "Vault":plate.Hall(false);break;
            case "Drive":plate.Hall(true);break;
            default:throw new InvalidDataException("Missing drawing for "+key);
            }
            plate.Finish(key);
        }
    }
}