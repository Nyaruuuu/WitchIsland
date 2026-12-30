#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using Object=UnityEngine.Object;

// Derive the live Windows assembly from the shared source scene. The common
// authoring prefab, imported render streams and other scene targets stay intact.
public sealed partial class IslandOrreryFit : IProcessSceneWithReport
{
    public int callbackOrder=>93;
    const string Folder="Assets/WitchIsland/Windows/Orrery/";
    const int G=IslandChambers.Gallery,S=IslandChambers.Store,K=IslandChambers.FirstBed;
#pragma warning disable 0649
    [Serializable] sealed class Element {
        public string model,name,parent;
        public float[] p,axis;
        public int zone,drive;
        public float rate,phase,slide,pitch;
    }
    [Serializable] sealed class Body { public string name;public float[] p,size,axis; }
    [Serializable] sealed class Station { public string key; public float[] home;public float turn;public int bay; }
    [Serializable] sealed class Pair {public int driver,follower,z1,z2;public float module,line;}
    [Serializable] sealed class Wick {
        public string model;
        public float[] p;
        public int[] tone;
        public float reach,gain;
    }
    [Serializable] sealed class Plan {
        public Wick[] lamps;
        public int version;
        public Element[] parts;
        public string[] models;
        public Body[] contacts;
        public Station[] register;
        public Pair[] pairs;
    }
#pragma warning restore 0649
    static Vector3 V(float[] p,int j=0)=>new Vector3(p[j],p[j+1],-p[j+2]);
    static Quaternion Frame(float[] a)=>Quaternion.LookRotation(-V(a,3),V(a));
    static void Need(bool ok,string why){if(!ok)throw new BuildFailedException("[Orrery] "+why);}
    static T One<T>(Scene scene) where T:Component =>
        scene.GetRootGameObjects().SelectMany(x=>x.GetComponentsInChildren<T>(true)).Single();
    static Transform Child(Transform parent,string name)
    {
        var t=new GameObject(name).transform;
        t.SetParent(parent,false);
        return t;
    }
    static Dictionary<string,Mesh> ReadMeshes(Plan spec,Field field)
    {
        var names=spec.models;
        var data=AssetDatabase.LoadAssetAtPath<TextAsset>(Folder+"Orrery.bytes").bytes;
        using var src=new BinaryReader(new MemoryStream(data,false));
        Need(new string(src.ReadChars(6))=="WIOR7\0"&&src.ReadInt32()==names.Length,"Wrong mesh book");
        var archive=new Dictionary<string,Mesh>();
        foreach(string key in names){
            int n=src.ReadInt32(),k=src.ReadInt32();
            Need(n>0&&n<2000000&&k>0&&k%3==0&&k<6000000,"Bad extents: "+key);
            var m=new Mesh{name="R6_"+key,indexFormat=n>65535?IndexFormat.UInt32:IndexFormat.UInt16};
            // Explicit channels also work on a headless import worker. Avoid
            // implicit conversions of the byte material tag to a colour.
            var pv=new Vector3[n];var normals=new Vector3[n];var c=new Color32[n];var uv=new Vector2[n];
            for(int i=0;i<n;i++){
                pv[i]=new Vector3(src.ReadSingle(),src.ReadSingle(),src.ReadSingle());
                normals[i]=new Vector3(src.ReadSingle(),src.ReadSingle(),src.ReadSingle());
                c[i]=new Color32(src.ReadByte(),src.ReadByte(),src.ReadByte(),src.ReadByte());
                uv[i]=new Vector2(src.ReadSingle(),src.ReadSingle());
            }
            m.vertices=pv;m.normals=normals;m.colors32=c;m.uv=uv;
            var ix=new int[k];
            Buffer.BlockCopy(data,(int)src.BaseStream.Position,ix,0,4*k);
            src.BaseStream.Position+=4*k;
            m.SetIndices(ix,MeshTopology.Triangles,0,true);
            m.RecalculateBounds();
            Need(m.bounds.extents.sqrMagnitude>0&&m.bounds.extents.sqrMagnitude<10000,"Invalid bounds "+key+" "+m.bounds.ToString("F5"));
            foreach(var mount in spec.parts){
                if(mount.model!=key||mount.drive>=0||mount.parent.Length!=0)continue;
                field.Block(mount,pv,ix,c);
            }
            if(key!="BasaltFloor")m.UploadMeshData(true);
            archive.Add(key,m);
        }
        Need(src.BaseStream.Position==data.Length,"Excess mesh data");
        return archive;
    }

    // Only whole triangles are selected. Position, normal, packed colour
    // (including surface code), UV, winding and ordering of the base survive.
    static Mesh Extract(Mesh source,string name,List<int> keep,bool moveLevers=false)
    {
        Need(source.subMeshCount==1&&keep.Count>0&&keep.Count%3==0,"Unexpected surface "+name);
        var pos=source.vertices;var norm=source.normals;var colour=source.colors32;var uv=source.uv;
        Need(pos.Length==norm.Length&&pos.Length==colour.Length&&pos.Length==uv.Length&&source.GetVertexAttributes().Length==4,
            "Unexpected vertex channels "+name);
        var used=new bool[pos.Length];
        foreach(int i in keep)used[i]=true;
        int count=used.Count(x=>x),dst=0;
        var p=new Vector3[count];var n=new Vector3[count];var c=new Color32[count];var t=new Vector2[count];
        int[] remap=new int[pos.Length];
        for(int j=0;j<pos.Length;j++){
            if(!used[j])continue;
            remap[j]=dst;
            p[dst]=pos[j];n[dst]=norm[j];c[dst]=colour[j];t[dst]=uv[j];
            if(moveLevers&&pos[j].y<1.6f)p[dst]+=new Vector3(Mathf.Sign(pos[j].x)*2.523f,0,.66f);
            dst++;
        }
        int[] triangles=keep.Select(v=>remap[v]).ToArray();
        var model=new Mesh{name=name,indexFormat=count>65535?IndexFormat.UInt32:IndexFormat.UInt16,
            vertices=p,normals=n,colors32=c,uv=t};
        model.SetIndices(triangles,MeshTopology.Triangles,0);
        return model;
    }
    // The rail yoke was both baked into H5732/H5744 and separately instanced.
    // Verify exact triangle identity (including multiplicity), not just a Y cut.
    readonly struct Face:IEquatable<Face>{
        readonly Vector3 a,b,c;
        static bool Less(Vector3 p,Vector3 q)=>p.x<q.x||p.x==q.x&&(p.y<q.y||p.y==q.y&&p.z<q.z);
        public Face(Vector3[] v,int[] indices,int i){
            Vector3 x=v[indices[i]],y=v[indices[i+1]],z=v[indices[i+2]];
            if(Less(y,x))(x,y)=(y,x);
            if(Less(z,y))(y,z)=(z,y);
            if(Less(y,x))(x,y)=(y,x);
            a=x;b=y;c=z;
        }
        public bool Equals(Face other)=>a.Equals(other.a)&&b.Equals(other.b)&&c.Equals(other.c);
        public override int GetHashCode()=>unchecked((a.GetHashCode()*31+b.GetHashCode())*31+c.GetHashCode());
    }
    static Mesh Plate(Mesh high,Mesh yoke)
    {
        var ix=high.GetIndices(0);var axle=yoke.GetIndices(0);
        var a=high.vertices;var b=yoke.vertices;
        int cut=ix.Length-axle.Length;
        Need(axle.Length==21300&&cut==(high.name=="H5732"?40296:45384),"Source span changed "+high.name);
        var bank=new Dictionary<Face,int>();
        for(int i=0;i<axle.Length;i+=3){
            var f=new Face(b,axle,i);
            bank.TryGetValue(f,out int n);bank[f]=n+1;
        }
        for(int i=0;i<ix.Length;i+=3){
            var f=new Face(a,ix,i);
            if(i<cut){Need(!bank.ContainsKey(f),"Overlapping protected face "+i);continue;}
            Need(bank.TryGetValue(f,out int n)&&n>0,"Unmatched undercarriage triangle "+i);
            if(n==1)bank.Remove(f);else bank[f]=n-1;
        }
        Need(bank.Count==0,"Missing original interface");
        Mesh kept=Extract(high,"Casting_"+high.name,ix.Take(cut).ToList());
        Need(Mathf.Abs(kept.vertices.Min(p=>p.y)+1.388f)<.0001f&&
            Mathf.Abs(kept.vertices.Max(p=>new Vector2(p.x,p.z).magnitude)-4.1470566f)<.00001f,"Casting envelope changed");
        Debug.Log($"[Orrery] {high.name}: retained {cut/3} original faces; removed {axle.Length/3} matched yoke faces");
        return kept;
    }
    static Mesh Neck(Mesh high)
    {
        var v=high.vertices;var ix=high.GetIndices(0);
        var keep=new List<int>();
        bool Handle(Vector3 p)=>Mathf.Abs(p.x)>2.79f&&Mathf.Abs(p.x)<3.54f&&p.z>6.803f&&p.z<7.587f&&p.y>=-.001f&&p.y<1.49f;
        int levers=0;
        for(int i=0;i<ix.Length;i+=3){
            Vector3 a=v[ix[i]],b=v[ix[i+1]],c=v[ix[i+2]];
            bool trim=Handle(a)&&Handle(b)&&Handle(c);
            if(trim)levers++;
            if(!trim&&(a.y<14.671f||b.y<14.671f||c.y<14.671f))continue;
            keep.Add(ix[i]);keep.Add(ix[i+1]);keep.Add(ix[i+2]);
        }
        Need(levers>150&&keep.Count>levers*3,"Missing gate handles or upper well");
        return Extract(high,"R6_ThroatAndLevers",keep,true);
    }

    static void Reframe(IslandChambers.Section zone,ISet<Renderer> retired,Renderer[] add,Renderer fringe)
    {
        var ids=Enumerable.Range(0,zone.filters.Length).Where(i=>!retired.Contains(zone.movers[i])).ToArray();
        zone.filters=ids.Select(i=>zone.filters[i]).ToArray();
        zone.near=ids.Select(i=>zone.near[i]).ToArray();
        zone.far=ids.Select(i=>zone.far[i]).ToArray();
        zone.movers=ids.Select(i=>zone.movers[i]).ToArray();
        zone.ranges=ids.Select(i=>zone.ranges[i]).ToArray();
        zone.renders=zone.renders.Where(r=>!retired.Contains(r)).Concat(add).ToArray();
        zone.fringe=fringe;
    }
    static void Steps(IslandJourney game)
    {
        var points=new List<Vector3>();
        var tri=new List<int>();
        IslandFooting.CameraSteps((a,b,c)=>{
            for(int i=0;i<3;i++)tri.Add(points.Count+i);
            points.Add(a);points.Add(b);points.Add(c);
        });
        var m=new Mesh{name="Windows camera stair clearance",vertices=points.ToArray()};
        m.SetIndices(tri.ToArray(),MeshTopology.Triangles,0);
        game.lensRamps.sharedMesh=m;
    }
    static int Recut(Transform exchange,Transform stair,Transform depot)
    {
        var all=depot.GetComponentsInChildren<Collider>(true).Concat(stair.GetComponentsInChildren<Collider>(true)).ToArray();
        Need(all.Length==728+29,"Stockroom contact plan changed");
        int count=0;
        void Remove(Collider a){
            Need(!a.isTrigger&&a.gameObject.layer==0&&a.transform.childCount==0&&a.gameObject.GetComponents<Component>().Length==2,"Not an independent contact: "+a.name);
            Object.DestroyImmediate(a.gameObject);
            count++;
        }
        foreach(var a in all)Remove(a);
        foreach(var a in exchange.GetComponentsInChildren<Collider>(true)){
            int j=int.Parse(a.name.Substring(a.name.LastIndexOf('@')+1));
            // Keep the two hand controls and the uninterrupted
            // 36 upper column segments above the court's original iris.
            if(j>=20594&&j<=20664&&j%2==0)continue;
            if(j<20589||j>20592)Remove(a);
            else{
                var t=a.transform;
                t.localPosition+=new Vector3(2.523f*Mathf.Sign(t.localPosition.x),0,.66f);
            }
        }
        Need(count==1487,"Wrong retired collision set "+count);
        return count;
    }

    static void CheckGears(Plan plan){
        foreach(var gear in plan.pairs){
            Element a=plan.parts[gear.driver],b=plan.parts[gear.follower];
            float distance=Vector3.Distance(V(a.p),V(b.p));
            float tooth=(gear.z1+gear.z2)*gear.line+gear.z2*Mathf.PI-gear.z1*a.phase-gear.z2*b.phase;
            Need(a.drive==b.drive&&Mathf.Abs(gear.z1*a.rate+gear.z2*b.rate)<.0001f&&
                Mathf.Abs(distance-.5f*gear.module*(gear.z1+gear.z2))<.00002f&&Mathf.Cos(tooth)<-.99998f,
                "Tooth phase or pitch failed: "+a.name+"/"+b.name);
        }
    }
    public static IslandOrrery Prepare(Scene scene)
    {
        Need(scene.path==IslandPlayerBuild.Scene,"Wrong input scene");
        var machine=One<WIMachinery>(scene);
        var fitted=machine.GetComponent<IslandOrrery>();
        if(fitted)return fitted;
        var zones=machine.GetComponent<IslandChambers>().zones;
        var plans=JsonUtility.FromJson<Plan>(AssetDatabase.LoadAssetAtPath<TextAsset>(Folder+"Orrery.json").text);
        Need(plans.version==7&&plans.register.Length==14&&plans.register.Count(r=>r.bay>=0)==13&&plans.register.Select(x=>x.bay).OrderBy(x=>x).SequenceEqual(Enumerable.Range(-1,14)),"Bad inventory");
        CheckGears(plans);
        var field=new Field();
        var shapes=ReadMeshes(plans,field);
        var plates=new Dictionary<string,Mesh>();
        var extra=zones.Select(z=>new List<Renderer>()).ToArray();
        var remove=new HashSet<Renderer>();
        var detached=new HashSet<Renderer>();
        var legacy=machine.rollers.Concat(machine.links).Concat(machine.pushers).ToArray();
        var arch=machine.rig[24].parent.parent;
        var yoke=zones[K].renders.Single(r=>r.name=="RailYoke_machinery").GetComponent<MeshFilter>().sharedMesh;
        var well=zones[G].fringe;
        var originalFilter=well.GetComponent<MeshFilter>();
        var step=machine.rig[24].parent.Find("ReturnStair");
        var depot=zones[S].fringe.transform.parent;
        // Translate the entire connected watercourse in one operation.
        // Its door, floor, latch, water surface and hit boxes share this parent.
        var race=machine.rig[20].parent;
        var culvert=zones[IslandChambers.Culvert];
        Need(race.name=="sluice"&&culvert.renders.All(r=>r.transform.IsChildOf(race)),"Unexpected race");
        race.position+=Vector3.back*IslandSpace.Tail;
        var coatings=new Dictionary<Material,Material>();
        foreach(var r in culvert.renders){
            var from=r.sharedMaterial;
            if(!coatings.TryGetValue(from,out var lining)){
                var code=from.shader.name.Split('/').Last();
                Need(code=="Depths_moss_s127"||code=="Depths_flow_s128","Unexpected drain shader "+code);
                string file=code=="Depths_moss_s127"?"Conduit":"ReturnFlow";
                var source=AssetDatabase.LoadAssetAtPath<Shader>(Folder+file+".shader");
                Need(source&&!ShaderUtil.ShaderHasError(source),"Missing drain mapping "+code);
                lining=new Material(from){name=from.name+" return",shader=source};
                coatings.Add(from,lining);
                // The simulation still writes the same state to these two materials.
                for(int m=0;m<machine.paint.Length;m++)if(machine.paint[m]==from)machine.paint[m]=lining;
            }
            r.sharedMaterial=lining;
        }
        int contacts=Recut(machine.rig[24],step,depot);
        Mesh neck=Neck(originalFilter.sharedMesh);
        originalFilter.sharedMesh=neck;
        well.ResetLocalBounds();
        detached.Add(well);
        extra[G].Add(well);
        foreach(var rr in zones[G].renders.Concat(zones[S].renders)){
            if(rr==well||rr.transform.IsChildOf(machine.rig[22])||rr.transform.IsChildOf(machine.rig[23]))continue;
            remove.Add(rr);
        }
        Need(remove.Count==30,"Unexpected number of retired structural parts "+remove.Count);
        int keptFixtures=0;
        for(int i=0;i<14;i++){
            var record=plans.register[i];
            var bed=machine.beds[i];
            Need(record.key==machine.platformKeys[i]&&bed.name==record.key,"Part key mismatch "+i);
            var group=zones[K+i];
            int gone=0;
            foreach(var item in group.renders){
                var filter=item.GetComponent<MeshFilter>();
                string name=filter.sharedMesh.name;
                if(name=="H5736"||name=="H5737"||name=="H5738"){
                    remove.Add(item);gone++;
                }
                else if(name=="H5732"||name=="H5744"){
                    if(!plates.TryGetValue(name,out Mesh pl))plates.Add(name,pl=Plate(filter.sharedMesh,yoke));
                    filter.sharedMesh=pl;
                    item.ResetLocalBounds();
                    // Preserve the complete circle at all ranges. Simplified
                    // source pages fold parts of the old frame into its skirt.
                    detached.Add(item);
                    extra[K+i].Add(item);
                }else keptFixtures++;
            }
            Need(gone==(i==0?13:12)&&extra[K+i].Count==1,"Unclassified frame "+record.key);
            machine.homes[i]=new Vector3(record.home[0],record.home[1],record.home[2]);
            machine.parkedTurn[i]=record.turn;
            machine.slot[i]=record.bay;
            if(record.bay>=0&&i!=0){
                bed.localPosition=V(record.home);
                machine.units[i].localRotation=Quaternion.AngleAxis(-Mathf.Rad2Deg*record.turn,Vector3.up);
            }
            var collar=Child(bed,"Cast support");
            collar.localPosition=new Vector3(0,-1.301f,0);
            collar.localScale=new Vector3(3.668f,.747f,3.668f);
            var reference=machine.rig[21].GetComponentInChildren<MeshCollider>();
            Need(reference.sharedMesh.name=="WindowsCylinder","Lost contact cylinder");
            var contact=collar.gameObject.AddComponent<MeshCollider>();
            contact.sharedMesh=reference.sharedMesh;contact.convex=true;
        }
        Need(plates.Count==2&&legacy.Length==184&&legacy.All(t=>remove.Contains(t.GetComponent<Renderer>())),"Legacy drives changed");
        for(int k=33;k<=34;k++){
            Need(machine.markKey[k]=="exchange"&&Mathf.Abs(Mathf.Abs(machine.markPoint[k].x)-3.157f)<.001f,"Changed lever");
            machine.markPoint[k]+=new Vector3(k==33?-2.523f:2.523f,0,.66f);
        }
        machine.rollers=machine.links=machine.pushers=Array.Empty<Transform>();
        machine.rail=machine.pump=Array.Empty<float>();
        var root=Child(arch,"Engine room");
        root.position=new Vector3(41.94f,0,8.99f);
        var controller=machine.gameObject.AddComponent<IslandOrrery>();
        controller.machine=machine;
        var shader=AssetDatabase.LoadAssetAtPath<Shader>(Folder+"Champleve.shader");
        Need(shader&&!ShaderUtil.ShaderHasError(shader),"Missing enamel shader");
        var paint=controller.enamel=new Material(shader){name="Machine iron"};
        paint.SetTexture("_Votive",field.Bake(plans));
        foreach(string key in new[]{"_WI_grain","_WI_wash"}){
            var grain=well.sharedMaterial.GetTexture(key);
            Need(grain,"Missing metal texture: "+key);
            paint.SetTexture(key,grain);
        }
        var tr=new List<IslandOrrery.Part>();
        var axes=controller.wheels=new Transform[4];
        var forks=controller.forks=new Transform[2];
        Renderer side=null,roof=null;
        foreach(var el in plans.parts){
            Transform parent=string.IsNullOrEmpty(el.parent)?root:
                el.parent=="T"?controller.transferRing:el.parent[0]=='B'?
                machine.beds[int.Parse(el.parent.Substring(1))]:machine.rig[int.Parse(el.parent.Substring(1))];
            var t=Child(parent,el.name);
            var go=t.gameObject;
            t.localPosition=V(el.p);
            t.localRotation=Frame(el.axis);
            go.layer=IslandVisibility.Magazine;
            var mesh=shapes[el.model];
            go.AddComponent<MeshFilter>().sharedMesh=mesh;
            var r=go.AddComponent<MeshRenderer>();
            r.sharedMaterial=paint;
            r.shadowCastingMode=ShadowCastingMode.Off;r.receiveShadows=false;
            r.lightProbeUsage=LightProbeUsage.Off;r.reflectionProbeUsage=ReflectionProbeUsage.Off;
            r.allowOcclusionWhenDynamic=false;
            extra[el.zone].Add(r);
            if(el.model=="ThresholdShell")side=r;
            if(el.model=="Firmament")roof=r;
            if(el.name=="Crossbeam")controller.transferRing=t;
            if(el.name=="Mainshaft")controller.upperWheel=axes[0]=t;
            if(el.name=="WestDrum")forks[0]=axes[1]=t;
            if(el.name=="BullRing")axes[2]=t;
            if(el.name=="EastDrum")forks[1]=axes[3]=t;
            if(el.name=="ScrewGear")controller.lowerWheel=t;
            if(el.name=="Haul")controller.haul=t;
            if(el.drive>=0){
                var piece=new IslandOrrery.Part{pivot=t,home=t.localRotation,seat=t.localPosition,input=el.drive,
                    origin=el.phase,radians=el.rate,travel=el.slide,pitch=el.pitch};
                piece.Turn(0);
                tr.Add(piece);
            }
        }
        Need(side&&roof&&controller.upperWheel&&controller.lowerWheel&&controller.transferRing&&
            controller.haul&&axes.All(p=>p)&&forks.All(p=>p),"Incomplete reduction train");
        controller.parts=tr.ToArray();
        controller.toothPairs=plans.pairs.Length;
        var solid=Child(root,"Arcade");
        solid.gameObject.AddComponent<MeshCollider>().sharedMesh=shapes["BasaltFloor"];
        foreach(var b in plans.contacts){
            var t=Child(solid,b.name);
            t.localPosition=V(b.p);t.localRotation=Frame(b.axis);
            t.gameObject.AddComponent<BoxCollider>().size=new Vector3(b.size[0],b.size[1],b.size[2]);
        }
        detached.UnionWith(remove);
        for(int i=0;i<zones.Length;i++)
            if(i==S||i==G||i>=K)Reframe(zones[i],detached,extra[i].ToArray(),i==S?roof:i==G?side:null);
        Need(zones.SelectMany(z=>z.renders).All(r=>r&&!remove.Contains(r)),"Stale rendering reference");
        var visibility=One<IslandVisibility>(scene);
        Need(!visibility.owners.Any(f=>f&&remove.Contains(f.GetComponent<Renderer>())),"Outside renderer owner");
        foreach(var r in remove){
            Need(r.transform.childCount==0&&!r.TryGetComponent<Collider>(out _),"Retired parent "+r.name);
            Object.DestroyImmediate(r.gameObject);
        }
        // Dormant link/pump grouping transforms have no children or remaining
        // bindings in the desktop rig. Only discard the old grouping nodes.
        foreach(var owner in machine.beds.Concat(new[]{machine.rig[24],machine.rig[21],depot})){
            foreach(var t in owner.GetComponentsInChildren<Transform>(true).Reverse().ToArray()){
                string nm=t.name;
                if(!(nm.StartsWith("Rail",StringComparison.Ordinal)||nm.StartsWith("Pump",StringComparison.Ordinal)
                     ||nm=="BarrelSeat"||nm=="ThrustBed"))continue;
                if(t.childCount==0&&t.GetComponents<Component>().Length==1)Object.DestroyImmediate(t.gameObject);
            }
        }
        One<IslandAudio>(scene).PackDial(controller);
        Steps(One<IslandJourney>(scene));
        Need(machine.beds.All(t=>t)&&machine.rig.All(t=>t)&&machine.gears.Length==16&&machine.gears.All(t=>t),
            "Missing retained driver");
        Debug.Log($"[Orrery] {plans.models.Length} patterns, {plans.parts.Length} bodies ({tr.Count} transmitted), {plans.pairs.Length} pairs, {contacts} old contacts out; {plans.contacts.Length} fitted boxes + floor + 14 cradles. All 14 platforms and {keptFixtures} fixture draws retained");
        return controller;
    }
    public void OnProcessScene(Scene scene,BuildReport report)
    {
        if(scene.path!=IslandPlayerBuild.Scene||report!=null&&report.summary.platform!=BuildTarget.StandaloneWindows64)return;
        try{Prepare(scene);}
        catch(BuildFailedException){throw;}
        catch(Exception e){throw new BuildFailedException(e);}
    }
}
#endif
