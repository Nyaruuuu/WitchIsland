#if UNITY_EDITOR
using UnityEngine;
using UnityEngine.Experimental.Rendering;
using static UnityEngine.Mathf;

// Compact irradiance field in physical metres for the moving metalwork.
// The source is the fitted scene itself. No opened scene, light probes,
// imported textures or global light settings are modified on disk.
public sealed partial class IslandOrreryFit
{
    sealed class Field
    {
        const int W=192,H=112,Slice=W*H;
        const float Pitch=.36f;
        static readonly Vector3 Origin=new(-34.56f,-39.12f,-60.48f);
        readonly Color32[] brick=new Color32[Slice*W];
        static int Index(int x,int y,int z)=>(z*H+y)*W+x;
        static Vector3 Grid(Vector3 q)=>(q-Origin)/Pitch;
        void Occupied(Vector3 p,byte v)
        {
            if(p.x<0||p.y<0||p.z<0||p.x>=W||p.y>=H||p.z>=W)return;
            int j=Index((int)p.x,(int)p.y,(int)p.z);
            if(brick[j].a<v)brick[j].a=v;
        }
        public void Block(Element frame,Vector3[] model,int[] ix,Color32[] color)
        {
            var m=Matrix4x4.TRS(V(frame.p),Frame(frame.axis),Vector3.one);
            Vector3[] grid=new Vector3[model.Length];
            for(int i=0;i<grid.Length;i++)grid[i]=Grid(m.MultiplyPoint3x4(model[i]));
            for(int i=0;i<ix.Length;i+=3)
            {
                int j=ix[i];
                var family=color[j].a;
                if(family==3||family==4)continue;
                Vector3 a=grid[j],b=grid[ix[i+1]],c=grid[ix[i+2]];
                Vector3 d=b-a,e=c-a;
                float area=Vector3.Cross(d,e).sqrMagnitude;
                if(area<.021f)continue;
                float span=Max(Max(d.sqrMagnitude,e.sqrMagnitude),(c-b).sqrMagnitude);
                int n=Max(1,CeilToInt(Sqrt(span)*1.28f));
                byte value=area<.46f?(byte)85:family==2?(byte)157:(byte)255;
                d/=n;e/=n;
                for(int k=0;k<=n;k++){
                    var p=a+k*d;
                    for(int r=0;r<=n-k;r++){Occupied(p,value);p+=e;}
                }
            }
        }
        void Radiate(Vector3 pos,Wick source,Vector3[] sum)
        {
            Vector3 centre=Grid(pos);
            float end=source.reach/Pitch,inv=1/(end*end);
            int hi=Min(W-1,(int)(centre.x+end)),up=Min(H-1,(int)(centre.y+end)),far=Min(W-1,(int)(centre.z+end));
            int lo=Max(0,(int)(centre.x-end)),bt=Max(0,(int)(centre.y-end)),front=Max(0,(int)(centre.z-end));
            var hue=new Vector3(source.tone[0],source.tone[1],source.tone[2])/255f;
            var light=Vector3.Scale(hue,hue)*source.gain;
            for(int z=front;z<=far;z++)
            for(int y=bt;y<=up;y++)
            for(int x=lo;x<=hi;x++){
                var delta=new Vector3(x+.5f-centre.x,y+.5f-centre.y,z+.5f-centre.z);
                float d=delta.sqrMagnitude;
                float r=1-d*inv;
                if(r<=0)continue;
                float e=r*r/(1+.0157f*d);
                if(e<.002f)continue;
                // March from the luminous body through permanent masonry.
                // Leave space for the cage and for surface interpolation.
                int n=CeilToInt(Sqrt(d)*1.03f);
                var step=delta/Max(1,n);
                var pt=centre+step*2f;
                float trans=1;
                for(int k=2;k<n-1;k++)
                {
                    int slot=Index((int)pt.x,(int)pt.y,(int)pt.z);
                    byte a=brick[slot].a;
                    if(a>0){
                        trans*=1-a*(.917f/255f);
                        if(trans<.06f)break;
                    }
                    pt+=step;
                }
                sum[Index(x,y,z)]+=light*(e*(.15f+.85f*trans));
            }
        }
        static byte Compress(float c)=>(byte)Clamp(RoundToInt(Sqrt(c)*128),0,255);
        public Texture3D Bake(Plan plan)
        {
            int lamps=0;
            var sum=new Vector3[brick.Length];
            foreach(var wick in plan.lamps)foreach(var m in plan.parts){
                if(m.model!=wick.model)continue;
                Vector3 p=V(m.p)+Frame(m.axis)*V(wick.p);
                var c=Grid(p);
                Need(m.drive<0&&m.parent.Length==0&&c.x>0&&c.x<W&&c.y>0&&c.y<H&&c.z>0&&c.z<W,"Unfixed or misplaced lamp "+m.model);
                Radiate(p,wick,sum);lamps++;
            }
            for(int i=0;i<brick.Length;i++){
                var q=sum[i];
                brick[i]=new Color32(Compress(q.x),Compress(q.y),Compress(q.z),brick[i].a);
            }
            var result=new Texture3D(W,H,W,GraphicsFormat.R8G8B8A8_UNorm,TextureCreationFlags.MipChain)
                {name="Vault tube field",wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Trilinear};
            result.SetPixelData(brick,0);result.Apply(true,true);
            Debug.Log($"[Orrery] {lamps} fixed tube samples. {W} x {H} x {W} irradiance field with masonry occupancy.");
            return result;
        }
    }
}
#endif
