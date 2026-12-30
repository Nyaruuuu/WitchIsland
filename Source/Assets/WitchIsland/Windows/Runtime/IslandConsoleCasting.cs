using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;
using static UnityEngine.Mathf;

public sealed partial class IslandConsole {
    // The upper row runs left to right before the lower one.
    static Vector4 Key(int k)=>k==Submit?new(92,-50,34,33):new(-140+k%7*31.5f,k<7?-30:-70,27,28);
    const float Face=165;
    MeshRenderer stock,caps,type;
    Mesh fixedMesh,movingMesh,letters;
    Vector3[] rest,moving;
    Color32[] normal,patina;
    MaterialPropertyBlock readout;
    static readonly int SupplyID=Shader.PropertyToID("_Supply");
    static readonly int DocketID=Shader.PropertyToID("_Docket");
    internal float Charge{get;private set;}
    internal bool Emitting=>type.enabled;
    int litName=-1;
    readonly int[] start=new int[17];
    static Color32 Finish(int rgb,int substrate=2)=>new((byte)(rgb>>16),(byte)(rgb>>8),(byte)rgb,(byte)substrate);

    // The room shader reads its metal recipe in the alpha byte. Keep that
    // contract, individual facets, collar shadows and the steel worn edges.
    sealed class Cast {
        public readonly List<Vector3> v=new(),normals=new();
        public readonly List<Color32> tint=new();
        readonly List<Vector2> uv=new();
        readonly List<int> ix=new();
        public static Vector3 Corner(Vector4 p,float z,float inset,float bevel,int j){
            float a=p.z*.5f-inset,b=p.w*.5f-inset;
            float u=j switch {0 or 5=>-a+bevel,1 or 4=>a-bevel,2 or 3=>a,_=>-a};
            float v=j switch {0 or 1=>b,2 or 7=>b-bevel,3 or 6=>-b+bevel,_=>-b};
            return new Vector3(p.x+u,p.y+v,-z)*.001f;
        }
        void Add(Vector3 a,Vector3 n,Color32 c){
            v.Add(a);normals.Add(n);tint.Add(c);uv.Add(new Vector2(a.x,a.y));
        }
        public void Block(Vector4 r,float bottom,float top,float notch,float edge,int side,int face,int fabric=2){
            for(int j=0;j<8;j++){
                int next=(j+1)%8;
                for(int k=0;k<2;k++){
                    int at=v.Count;
                    var a=Corner(r,k==0?bottom:top-edge,0,notch,j);
                    var b=Corner(r,k==0?bottom:top-edge,0,notch,next);
                    var c=Corner(r,k==0?top-edge:top,k==0?0:edge,k==0?notch:notch*.72f,next);
                    var d=Corner(r,k==0?top-edge:top,k==0?0:edge,k==0?notch:notch*.72f,j);
                    var n=Vector3.Cross((b-a)*1000,(d-a)*1000).normalized;
                    var col=Finish(k==0?side:face,fabric);
                    Add(a,n,col);Add(b,n,col);Add(c,n,col);Add(d,n,col);
                    ix.Add(at);ix.Add(at+1);ix.Add(at+2);ix.Add(at);ix.Add(at+2);ix.Add(at+3);
                }
            }
            int center=v.Count;
            for(int j=0;j<8;j++)Add(Corner(r,top,edge,notch*.72f,j),Vector3.back,Finish(face,fabric));
            for(int j=2;j<8;j++){ix.Add(center);ix.Add(center+j-1);ix.Add(center+j);}
        }
        // Turn the sheet into the glass recess. No caps
        // are added over the original front or the readout opening.
        public void Fold(Vector4 outside,Vector4 inside,float back,float faceZ,float clip,float innerClip,int tint0,int tint1) {
            for(int j=0;j<8;j++){
                int next=(j+1)%8,at=v.Count;
                var a=Corner(outside,back,0,clip,j);
                var b=Corner(outside,back,0,clip,next);
                var c=Corner(inside,faceZ,0,innerClip,next);
                var d=Corner(inside,faceZ,0,innerClip,j);
                var n=Vector3.Cross((b-a)*1000,(d-a)*1000).normalized;
                Add(a,n,Finish(tint0));Add(b,n,Finish(tint0));Add(c,n,Finish(tint1));Add(d,n,Finish(tint1));
                ix.Add(at);ix.Add(at+1);ix.Add(at+2);ix.Add(at);ix.Add(at+2);ix.Add(at+3);
            }
        }
        // A dull brass socket, with a real lip, an inner wall and a dark
        // bottom. Not selectable. Recessed rings differ from the keys.
        public void Socket(float x,float y) {
            const int count=20;
            void Shell(float radius,float z,float radius2,float z2,int color) {
                Vector3 Point(int j,float r,float h) {
                    float t=2*PI*j/count;
                    return new Vector3(x+r*Cos(t),y-r*Sin(t),-h)*.001f;
                }
                var c=Finish(color,25);
                for(int j=0;j<count;j++){
                    int at=v.Count;
                    var a=Point(j,radius,z);var b=Point(j+1,radius,z);
                    var q=Point(j+1,radius2,z2);var d=Point(j,radius2,z2);
                    var n=Vector3.Cross((b-a)*1000,(d-a)*1000).normalized;
                    Add(a,n,c);Add(b,n,c);Add(q,n,c);Add(d,n,c);
                    ix.Add(at);ix.Add(at+1);ix.Add(at+2);
                    if(radius2>0){ix.Add(at);ix.Add(at+2);ix.Add(at+3);}
                }
            }
            Shell(13.5f,146,13.5f,155,0x644531);
            Shell(13.5f,155,11.7f,157,0xB19169);
            Shell(11.7f,157,7.2f,157,0xAC8A65);
            Shell(7.2f,157,6.5f,150.4f,0x493123);
            Shell(6.5f,150.4f,0,150.4f,0x271F19);
        }
        public void Window(){
            Vector4 seat=new(-77,59,179,90);
            Vector4 aperture=new(-77,59,165,76);
            Fold(seat,aperture,147.9f,154,13,10,0x402D24,0x66452D);
            Fold(aperture,new(-77,59,158,69),154,148,10,9,0x241C19,0x19191B);
            // Smoky glass catches a muted reflection along the lower edge.
            int i=v.Count;
            Vector4 glass=new(-77,59,159,70);
            for(int j=0;j<8;j++){
                var p=Corner(glass,148.2f,0,9,j);
                Add(p,Vector3.back,Finish(p.y>.059f?0x181A1B:0x636567));
            }
            for(int j=2;j<8;j++){ix.Add(i);ix.Add(i+j-1);ix.Add(i+j);}
        }
        public Mesh FinishMesh(string title,bool dynamic=false){
            var m=new Mesh{name=title};
            if(dynamic)m.MarkDynamic();
            m.SetVertices(v);m.SetNormals(normals);m.SetColors(tint);m.SetUVs(0,uv);
            m.SetTriangles(ix,0,true);
            return m;
        }
    }
    MeshRenderer Attach(Mesh mesh,Material paint){
        var o=new GameObject(mesh.name,typeof(MeshFilter),typeof(MeshRenderer)){layer=room.gameObject.layer};
        o.transform.SetParent(transform,false);
        o.GetComponent<MeshFilter>().sharedMesh=mesh;
        var r=o.GetComponent<MeshRenderer>();
        r.sharedMaterial=paint;
        r.shadowCastingMode=ShadowCastingMode.Off;
        r.receiveShadows=false;r.lightProbeUsage=LightProbeUsage.Off;
        r.reflectionProbeUsage=ReflectionProbeUsage.Off;
        return r;
    }
    void Assemble(){
        var baseplate=new Cast();
        // Keep the housing, its four fasteners, the three old slider tracks
        // and their original linkage. Only the face fittings are replaced.
        baseplate.Window();
        for(int row=0;row<2;row++){
            float y=-28-row*39;
            baseplate.Block(new(-172,y,13,24),146,160,1,1.4f,0x4D3326,0x967258,25);
            baseplate.Socket(136,y);
            baseplate.Socket(169,y);
        }
        var bank=new Cast();
        for(int i=0;i<=Submit;i++){
            Vector4 r=Key(i);
            start[i]=bank.v.Count;
            // One plain die-cast key per shaft. The submit key uses the
            // same stock and finish. Only its size and spacing differ.
            bank.Block(r,145,Face,1.6f,1.35f,0x684E3C,0xBD9E80,25);
        }
        start[15]=bank.v.Count;
        fixedMesh=baseplate.FinishMesh("Face fittings");
        movingMesh=bank.FinishMesh("Plungers",true);
        rest=bank.v.ToArray();normal=bank.tint.ToArray();
        moving=(Vector3[])rest.Clone();patina=(Color32[])normal.Clone();
        stock=Attach(fixedMesh,room.sharedMaterial);
        caps=Attach(movingMesh,room.sharedMaterial);
        // A single light-emitting layer just inside the bevel. When unlit,
        // only the underlying, room-shaded smoked glass is visible.
        letters=new Mesh{name="Readout"};
        var window=new Vector4(-77,59,158,69);
        var corners=new Vector3[8];var uv=new Vector2[8];
        for(int i=0;i<8;i++){
            var a=corners[i]=Cast.Corner(window,148.9f,0,9,i);
            uv[i]=new Vector2(.5f+(a.x+.077f)/.158f,.5f+(a.y-.059f)/.069f);
        }
        letters.vertices=corners;letters.uv=uv;
        letters.triangles=new[]{0,1,2,0,2,3,0,3,4,0,4,5,0,5,6,0,6,7};
        readout=new MaterialPropertyBlock();
        type=Attach(letters,enamel);
        type.enabled=false;
    }
    void Illuminate(bool visible){
        // A reversible envelope driven by the same travel as the camera.
        // Book pause, mid-move Esc and focus changes require no timers.
        float charge=visible&&Engaged?SmoothStep(0,1,InverseLerp(.09f,.86f,motion)):0;
        if(charge==Charge&&(charge==0||litName==Selection))return;
        Charge=charge;
        if(charge<=0){
            type.enabled=false;
            return;
        }
        litName=Selection;
        readout.SetFloat(SupplyID,charge);
        readout.SetFloat(DocketID,litName);
        type.SetPropertyBlock(readout);
        if(!type.enabled)type.enabled=true;
    }
    void Stamp(){
        for(int i=0;i<=Submit;i++){
            Vector3 dz=Vector3.forward*(deflection[i]*.001f);
            for(int j=start[i];j<start[i+1];j++){
                moving[j]=rest[j]+dz;
                patina[j]=i==Selection&&rest[j].z<-.162f?Finish(0x82654E,25):normal[j];
            }
        }
        movingMesh.vertices=moving;
        if(Selection!=shown){
            movingMesh.colors32=patina;
            shown=Selection;
        }
    }
    void OnDestroy(){
        if(fixedMesh)Destroy(fixedMesh);
        if(movingMesh)Destroy(movingMesh);
        if(letters)Destroy(letters);
    }
}
