#if UNITY_EDITOR
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;

// Fit the standalone car in the transient Play/Build scene. Never write overrides
// to the SDK prefab, the authoring scene or the imported geometry bundles.
// The cabin and the stationary structures have different owners for LOD.
public sealed class IslandLiftFit : IProcessSceneWithReport
{
    public int callbackOrder=>-180;
    const string Asset="Assets/WitchIsland/Windows/LiftCar";
#pragma warning disable 0649
    [Serializable] sealed class Layout {
        public float width,depth,mouth,shoe,shutter;
        public Part[] parts;
        public float soffit;
        public float[] bay;
        public Wheel[] wheels;
    }
    [Serializable] sealed class Wheel {
        public int pattern;
        public float[] at;
        public float scale,rate,phase,radius,breadth;
    }
    [Serializable] sealed class Part {
        public string name,path,draw,source;
        public int farVertices,farIndices;
        public float[] at;
        public bool mesh;
        public Shape[] boxes;
        public Target[] targets;
    }
    [Serializable] sealed class Shape {
        public string id;
        public float[] at,size;
        public bool extra;
    }
    [Serializable] sealed class Target {
        public int index;
        public string key;
        public float[] at;
        public float reach;
    }
#pragma warning restore 0649

    static void Require(bool ok,string why) {
        if(!ok)throw new BuildFailedException("[Windows lift] "+why);
    }
    static Vector3 Local(float[] a)=>new(a[0],a[1],-a[2]);
    static T Single<T>(Scene scene) where T:Component =>
        scene.GetRootGameObjects().SelectMany(g=>g.GetComponentsInChildren<T>(true)).Single();

    public void OnProcessScene(Scene scene,BuildReport report) {
        if(scene.path!=IslandPlayerBuild.Scene||
           report!=null && report.summary.platform!=BuildTarget.StandaloneWindows64)return;
        Fit(scene);
    }

    // The old shaft had only six walls, the floor and the cap. Fit
    // physical relief on the three inner faces from the actual casting.
    // Exclude flush masonry and horizontal joints already covered by boxes.
    // This is a fixed non-convex mesh; it never moves with a LOD or the car.
    static void WellRelief(Transform root,Transform surface,Mesh casting,Wheel[] wheels) {
        using var src=MeshUtility.AcquireReadOnlyMeshData(casting);
        var d=src[0];
        using var v=new Unity.Collections.NativeArray<Vector3>(d.vertexCount,Unity.Collections.Allocator.TempJob);
        using var t=new Unity.Collections.NativeArray<int>(d.GetSubMesh(0).indexCount,Unity.Collections.Allocator.TempJob);
        d.GetVertices(v);d.GetIndices(t,0);
        var vertices=new List<Vector3>();
        var indices=new List<int>();
        var lookup=new Dictionary<int,int>();
        bool Raised(Vector3 p) {
            if(p.y< -22.385f || p.y>.224f || Mathf.Abs(p.x)>1.967f)return false;
            return p.z>2.66f && p.z<3.271f || Mathf.Abs(p.x)>1.845f && p.z<2.66f && p.z> -1.408f;
        }
        for(int i=0;i<t.Length;i+=3) {
            var p0=v[t[i]];var p1=v[t[i+1]];var p2=v[t[i+2]];
            if(!Raised(p0)&&!Raised(p1)&&!Raised(p2))continue;
            if(Vector3.Cross(p1-p0,p2-p0).sqrMagnitude<1e-12f)continue;
            for(int j=i;j<i+3;j++) {
                int k=t[j];
                if(!lookup.TryGetValue(k,out int id)) {
                    id=vertices.Count;
                    lookup[k]=id;
                    vertices.Add(v[k]);
                }
                indices.Add(id);
            }
        }
        Require(vertices.Count>300&&indices.Count>3000,"Missing well relief");
        // A fixed collision envelope for each swept rim. The shaft has
        // solid links and hubs too. There is no sheet over the openings.
        foreach(var wheel in wheels) {
            int at=vertices.Count;
            const int n=32;
            float width=wheel.breadth*.56f;
            var center=Local(wheel.at);
            for(int side=0;side<2;side++){
                float z=(side==1?width:-width);
                for(int k=0;k<n;k++){
                    float a=k*Mathf.PI*2/n;
                    vertices.Add(center+new Vector3(wheel.radius*Mathf.Cos(a),wheel.radius*Mathf.Sin(a),z));
                }
            }
            for(int i=0;i<n;i++){
                int a=at+i,b=at+(i+1)%n;
                indices.Add(a);indices.Add(b);indices.Add(a+n);
                indices.Add(a+n);indices.Add(b);indices.Add(b+n);
                if(i>0&&i<n-1){
                    indices.Add(at);indices.Add(b);indices.Add(a);
                    indices.Add(at+n);indices.Add(a+n);indices.Add(b+n);
                }
            }
        }
        var mesh=new Mesh{name="Shaft castings",indexFormat=vertices.Count>65534?
            UnityEngine.Rendering.IndexFormat.UInt32:UnityEngine.Rendering.IndexFormat.UInt16};
        mesh.SetVertices(vertices);mesh.SetTriangles(indices,0,true);mesh.RecalculateBounds();
        var node=new GameObject("Shaft contacts");
        node.transform.SetParent(surface,false);
        node.transform.SetParent(root,true);
        node.layer=root.GetComponentInChildren<BoxCollider>(true).gameObject.layer;
        node.AddComponent<MeshCollider>().sharedMesh=mesh;
        Debug.Log($"[Windows lift] {indices.Count/3} fixed contact faces for well relief.");
    }

    // Open the actual bearing below the guest-room threshold, including
    // both soil meshes and the independent contact mesh. The ground is
    // horizontal here. Keep all triangles beyond the four reveal planes.
    static Mesh Excavate(Transform owner,Mesh original,Rect cut) {
        Require(original.isReadable && original.subMeshCount==1 &&
                original.vertexAttributeCount==1 && original.GetVertexBufferStride(0)==12,
                "Check the terrain layout under the guest room");
        var src=original.vertices;
        var world=src.Select(p=>owner.TransformPoint(p)).ToArray();
        var vertices=src.ToList();
        var lookup=new Dictionary<Vector3,int>();
        for(int i=0;i<world.Length;i++)lookup[world[i]]=i;
        var tris=original.triangles;
        var result=new List<int>(tris.Length+320);
        float removed=0;
        int Index(Vector3 p) {
            if(lookup.TryGetValue(p,out int k))return k;
            lookup[p]=vertices.Count;
            vertices.Add(owner.InverseTransformPoint(p));
            return vertices.Count-1;
        }
        void Emit(List<Vector3> poly,bool drop) {
            for(int j=2;j<poly.Count;j++) {
                var normal=Vector3.Cross(poly[j-1]-poly[0],poly[j]-poly[0]);
                if(normal.sqrMagnitude<1e-14f)continue;
                if(drop) {
                    Require(Mathf.Abs(poly[0].y+.344f)<.0002f && Mathf.Abs(normal.x)+Mathf.Abs(normal.z)<.0002f,
                            "Unexpected surface in well");
                    removed+=Mathf.Abs(normal.y)*.5f;
                } else {
                    result.Add(Index(poly[0]));result.Add(Index(poly[j-1]));result.Add(Index(poly[j]));
                }
            }
        }
        float Distance(Vector3 p,int plane)=>plane switch {
            0=>p.x-cut.xMin,1=>cut.xMax-p.x,2=>p.z-cut.yMin,_=>cut.yMax-p.z
        };
        var clip=new List<Vector3>(8);var keep=new List<Vector3>(8);var next=new List<Vector3>(8);
        for(int i=0;i<tris.Length;i+=3) {
            var a=world[tris[i]];var b=world[tris[i+1]];var c=world[tris[i+2]];
            var lo=Vector3.Min(a,Vector3.Min(b,c));var hi=Vector3.Max(a,Vector3.Max(b,c));
            if(hi.x<=cut.xMin||lo.x>=cut.xMax||hi.z<=cut.yMin||lo.z>=cut.yMax) {
                result.Add(tris[i]);result.Add(tris[i+1]);result.Add(tris[i+2]);
                continue;
            }
            clip.Clear();clip.Add(a);clip.Add(b);clip.Add(c);
            for(int k=0;k<4 && clip.Count>=3;k++) {
                keep.Clear();next.Clear();
                var prev=clip[clip.Count-1];float h=Distance(prev,k);
                foreach(var v in clip) {
                    float d=Distance(v,k);
                    if(d*h<0) {
                        var mid=h<0?prev+(v-prev)*(h/(h-d)):v+(prev-v)*(d/(d-h));
                        keep.Add(mid);next.Add(mid);
                    }
                    if(d>=0)next.Add(v);
                    if(d<=0)keep.Add(v);
                    prev=v;h=d;
                }
                Emit(keep,false);
                (clip,next)=(next,clip);
            }
            Emit(clip,true);
        }
        // The old stair hatch already occupies x>=43, z>=54 on this tile.
        float hatch=Mathf.Max(0,cut.xMax-43f)*Mathf.Max(0,cut.yMax-54f);
        Require(Mathf.Abs(removed-(cut.width*cut.height-hatch))<.001f,"Incomplete soil opening: "+original.name+" area="+removed);
        var fitted=new Mesh{name=original.name,indexFormat=original.indexFormat};
        fitted.SetVertices(vertices);fitted.SetTriangles(result,0,false);fitted.bounds=original.bounds;
        return fitted;
    }

    static void Headroom(Scene scene, Layout layout) {
        var roots=scene.GetRootGameObjects();
        Require(layout.bay!=null && layout.bay.Length==2 && Mathf.Abs(layout.soffit-.223f)<.0001f,
                "Check high landing soffit");
        // The cut ends 20 mm inside the returns. Retain a continuous
        // upper face and the full bearing under both porch piers.
        var cut=Rect.MinMaxRect(38.647f,layout.bay[0]-.02f,43.318f,layout.bay[1]+.02f);
        var footings=roots.SelectMany(g=>g.GetComponentsInChildren<BoxCollider>(true))
            .Where(c=>(c.name=="@CollisionShape3D@18794"||c.name=="@CollisionShape3D@18795")&&c.transform.parent.name=="Water").ToArray();
        Require(footings.Length==2,"High landing foundations");
        foreach(var box in footings) {
            var tr=box.transform;
            Vector3 Abs(Vector3 v)=>new(Mathf.Abs(v.x),Mathf.Abs(v.y),Mathf.Abs(v.z));
            var size=Abs(tr.TransformVector(box.size));
            var centre=tr.TransformPoint(box.center);
            var lo=centre-size*.5f;var hi=centre+size*.5f;
            float slab=layout.soffit+.015f;
            Require(lo.x<cut.xMin && hi.x>cut.xMax && lo.z<cut.yMax && hi.z>cut.yMin &&
                    Mathf.Abs(lo.y+.365f)<.001f && Mathf.Abs(hi.y-.365f)<.001f &&
                    Mathf.Abs(size.x*size.y*size.z-box.size.x*box.size.y*box.size.z)<.001f,"Check guest-room plinth");
            void Fit(BoxCollider piece,Vector3 low,Vector3 high) {
                piece.center=tr.InverseTransformPoint((low+high)*.5f);
                piece.size=Abs(tr.InverseTransformVector(high-low));
            }
            Fit(box,new Vector3(lo.x,slab,lo.z),hi);
            void Block(float x0,float x1,float z0,float z1) {
                if(x0>=x1||z0>=z1)return;
                var piece=tr.gameObject.AddComponent<BoxCollider>();
                piece.sharedMaterial=box.sharedMaterial;
                Fit(piece,new Vector3(x0,lo.y,z0),new Vector3(x1,slab,z1));
            }
            Block(lo.x,cut.xMin,lo.z,hi.z);Block(cut.xMax,hi.x,lo.z,hi.z);
            Block(cut.xMin,cut.xMax,lo.z,cut.yMin);Block(cut.xMin,cut.xMax,cut.yMax,hi.z);
        }
        var soils=roots.SelectMany(g=>g.GetComponentsInChildren<MeshFilter>(true))
            .Where(c=>c.sharedMesh && (c.sharedMesh.name=="Cottage_0"||c.sharedMesh.name=="Cottage_1")).ToArray();
        Require(soils.Length==2,"Both terrain grades required");
        foreach(var c in soils)c.sharedMesh=Excavate(c.transform,c.sharedMesh,cut);
        var bed=roots.SelectMany(g=>g.GetComponentsInChildren<MeshCollider>(true))
                     .Single(c=>c.name=="BedContact_Terrain_Earth_0_-64");
        bed.sharedMesh=Excavate(bed.transform,bed.sharedMesh,cut);
    }

    // The lower wheels in 31_2 / 350_1 are visible *through* the red
    // guard. The higher set in 690_1 is beyond the roof rail. Both views
    // use the same shaft. Only the axle phase follows travel.
    static void MountMill(Transform shaft,Material iron,WIMachinery driver,
            IslandChambers.Section[] sections,Wheel[] wheels) {
        var cab=sections[IslandChambers.Lift];
        var well=sections[IslandChambers.Stairs];
        var tools=driver.clockHands;
        Require(tools.Length==16 && wheels.Length>=tools.Length && iron,"Incomplete lift patterns");
        var templates=tools.Select(t=>t.GetComponentInChildren<MeshFilter>(true)).ToArray();
        var indices=templates.Select(f=>Array.IndexOf(cab.filters,f)).ToArray();
        var patterns=templates.Select(f=>f.GetComponent<Renderer>()).ToArray();
        Require(patterns.All(d=>Array.IndexOf(cab.renders,d)>=0),"Wheel not assigned to lift");
        var used=new bool[tools.Length];
        var bank=new Transform[wheels.Length];
        var phases=new float[wheels.Length];
        var turns=new float[wheels.Length];
        var draws=well.renders.ToList();
        var filters=well.filters.ToList();var movers=well.movers.ToList();
        var near=well.near.ToList();var far=well.far.ToList();var ranges=well.ranges.ToList();
        for(int i=0;i<wheels.Length;i++){
            Wheel data=wheels[i];
            int k=data.pattern;
            Require(k>=0 && k<tools.Length && data.scale>0 && data.breadth>0 &&
                    data.at[2]+data.breadth< -2.635f,"Unseated spindle "+i);
            // The 16 patterns are nested in the source prefab. They cannot
            // be reparented. Share their mesh data, never their live transform.
            var pivot=UnityEngine.Object.Instantiate(tools[k],shaft,false);
            pivot.name=tools[k].name+"_At_"+i;
            Require(pivot.parent==shaft && !pivot.IsChildOf(tools[k].parent),
                    "Bearing still attached to cab "+i);
            used[k]=true;
            pivot.localScale=Vector3.one*data.scale;
            pivot.localPosition=Local(data.at);
            pivot.localRotation=Quaternion.AngleAxis(data.phase*Mathf.Rad2Deg,Vector3.forward);
            bank[i]=pivot;phases[i]=data.phase;turns[i]=data.rate;
            var filter=pivot.GetComponentInChildren<MeshFilter>(true);
            var renderer=filter.GetComponent<MeshRenderer>();
            renderer.sharedMaterial=iron;
            renderer.ResetLocalBounds();
            draws.Add(renderer);
            int ri=indices[k];
            if(ri>=0){
                filters.Add(filter);movers.Add(renderer);near.Add(cab.near[ri]);far.Add(cab.far[ri]);
                ranges.Add(Mathf.Clamp(12f*data.scale,10f,18f));
            }
        }
        Require(used.All(v=>v),"Missing spindle pattern");
        foreach(var pattern in tools){
            Require(pattern.GetComponentsInChildren<Collider>(true).Length==0,
                    "New wheel collider requires a contact drawing");
            pattern.gameObject.SetActive(false);
        }
        cab.renders=cab.renders.Where(d=>Array.IndexOf(patterns,d)<0).ToArray();
        // Keep the parallel arrays together even if a source mesh has no
        // distinct far grade. Never register the same draw in two sections.
        int[] keep=Enumerable.Range(0,cab.filters.Length).Where(i=>Array.IndexOf(indices,i)<0).ToArray();
        cab.filters=keep.Select(i=>cab.filters[i]).ToArray();
        cab.movers=keep.Select(i=>cab.movers[i]).ToArray();
        cab.near=keep.Select(i=>cab.near[i]).ToArray();
        cab.far=keep.Select(i=>cab.far[i]).ToArray();
        cab.ranges=keep.Select(i=>cab.ranges[i]).ToArray();
        well.renders=draws.ToArray();well.filters=filters.ToArray();well.movers=movers.ToArray();
        well.near=near.ToArray();well.far=far.ToArray();well.ranges=ranges.ToArray();
        driver.clockHands=bank;driver.spindlePhase=phases;driver.spindleRate=turns;
        Debug.Log($"[Mill] {tools.Length} patterns on {bank.Length} shaft bearings. No rotors on cage.");
    }

    static void Fit(Scene scene) {
        var layout=JsonUtility.FromJson<Layout>(File.ReadAllText(Asset+".json"));
        var ready=AssetDatabase.LoadAllAssetsAtPath(Asset+".rosemesh").OfType<Mesh>().ToDictionary(m=>m.name);
        var architecture=scene.GetRootGameObjects().Single(g=>g.name=="Architecture").transform;
        var driver=Single<WIMachinery>(scene);
        var sight=Single<IslandVisibility>(scene);
        var groups=driver.GetComponent<IslandChambers>().zones;
        Require(layout.parts.Length==24 && ready.Count==14,"Incomplete drawing");
        Require(Mathf.Abs(layout.shutter-WIMachinery.ShutterWidth)<1e-5f &&
                Mathf.Abs(layout.shoe-WIMachinery.ShutterTravel)<1e-5f &&
                Mathf.Abs(layout.width-2*WIMachinery.CarHalf)<1e-5f &&
                Mathf.Abs(layout.depth-(43.204f-WIMachinery.CarRear))<1e-5f,
                "Drawing and Windows mechanism disagree");
        int contacts=0,extra=0,anchors=0,geometry=0,swaps=0,relief=0;
        foreach(var row in layout.parts) {
            var pivot=architecture.Find(row.path);
            Require(pivot&&pivot.name==row.name,"Missing "+row.path);
            pivot.localPosition=Local(row.at);
            if(row.mesh) {
                var filter=pivot.Find(row.draw).GetComponent<MeshFilter>();
                Mesh fine=ready[row.name+"_Near"], coarse=ready[row.name+"_Far"];
                Require(fine.subMeshCount==filter.sharedMesh.subMeshCount&&fine.subMeshCount==coarse.subMeshCount,
                        "Changed material layout for "+row.name);
                Require(coarse.vertexCount==row.farVertices && coarse.subMeshCount==1 &&
                        coarse.GetIndexCount(0)==row.farIndices,"Drawing or far page changed at "+row.path);
                if(row.name=="Shaft")WellRelief(pivot,filter.transform,fine,layout.wheels);
                filter.sharedMesh=fine;
                filter.GetComponent<Renderer>().ResetLocalBounds();
                geometry++;
                void Replace(MeshFilter[] list,Mesh[] near,Mesh[] far) {
                    int at=Array.IndexOf(list,filter);
                    if(at<0)return;
                    // Keep the original protected placements. Fit-LiftRelief
                    // uses IslandRelief.Repair before the packer writes the
                    // new index ranges. The player must check the independently
                    // recorded extent of that repaired page, not the old proxy.
                    if(list==sight.owners) {
                        var checks=sight.reliefChecks;
                        for(int k=0;k<checks.Length;k+=3)if(checks[k]==at) {
                            Require(near[at].name==row.source && far[at].name.StartsWith("Relief_"+row.source+"_",
                                    StringComparison.Ordinal) && far[at].vertexCount==checks[k+1] &&
                                    far[at].GetIndexCount(0)==checks[k+2], "Unexpected protected LOD "+row.path);
                            checks[k+1]=row.farVertices;checks[k+2]=row.farIndices;relief++;
                        }
                    }
                    near[at]=fine;far[at]=coarse;swaps++;
                }
                Replace(sight.owners,sight.near,sight.far);
                foreach(var group in groups)Replace(group.filters,group.near,group.far);
            }
            foreach(var box in row.boxes) {
                var node=pivot.Find(box.id);
                if(box.extra) {
                    extra++;
                    if(!node) {
                        node=new GameObject(box.id).transform;
                        node.SetParent(pivot,false);
                        node.gameObject.layer=pivot.GetComponentInChildren<BoxCollider>(true).gameObject.layer;
                        node.gameObject.AddComponent<BoxCollider>();
                    }
                }
                Require(node&&node.GetComponent<BoxCollider>(),"Missing contact "+row.path+"/"+box.id);
                var collider=node.GetComponent<BoxCollider>();
                // In particular, do not straighten the cloth-covered ladder.
                node.localPosition=Local(box.at);
                collider.size=new Vector3(box.size[0],box.size[1],box.size[2]);
                contacts++;
            }
            foreach(var target in row.targets) {
                int i=target.index;
                Require(driver.marks[i]==pivot&&driver.markKey[i]==target.key,"Control mismatch "+target.key);
                driver.markPoint[i]=Local(target.at);
                driver.reach[i]=target.reach;
                anchors++;
            }
        }
        Require(geometry==7&&swaps==7&&relief==3&&contacts==60&&extra==10&&anchors==7,"Incomplete frame or hardware");
        var shaftRow=layout.parts.Single(t=>t.name=="Shaft");
        var shaft=architecture.Find(shaftRow.path);
        MountMill(shaft,shaft.Find(shaftRow.draw).GetComponent<Renderer>().sharedMaterial,driver,groups,layout.wheels);
        Headroom(scene,layout);
        for(int i=0;i<3;i++)Require(Mathf.Abs(driver.shutterBoxes[i].size.x-layout.shutter)<1e-5f,
                                    "Missing landing/car interlock "+i);
        Debug.Log(FormattableString.Invariant($"[Windows lift] clear={layout.width:F3}x{layout.depth:F3} mouth={layout.mouth:F3} meshes={geometry} pairs={swaps} boxes={contacts} added={extra} anchors={anchors} pivots={layout.parts.Length} soffit={layout.soffit:F3} protectedLOD={relief}"));
    }
}
#endif
