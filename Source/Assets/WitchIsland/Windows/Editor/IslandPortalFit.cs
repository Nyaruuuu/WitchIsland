#if UNITY_EDITOR
using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Collections.Generic;
using Unity.Collections;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using static UnityEngine.Mathf;
using VA=UnityEngine.Rendering.VertexAttribute;

// Hall joinery: the four entrance leaves and the timber grand staircase.
// Only the Windows scene copy is modified.
// Source spaces and shared island assets remain usable on their own.
public sealed class IslandPortalFit:IProcessSceneWithReport {
    public int callbackOrder=>95;
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontValidateIndices;
    static void Check(bool ok,string why){
        if(!ok)throw new BuildFailedException("[Joinery] "+why);
    }
    // Work in metres from the centre line. The reliefs, caps and all
    // precomputed mesh collapse endpoints use the very same continuous fit.
    static Vector3 Fit(int part,Vector3 q){
        float x=q.x,y=q.y,z=-q.z,r=Abs(x+.30f),s=x<-.30f?-1:1;
        switch(part){
            case 130:
                // The second landing frame was 0.5 mm ABOVE the finished
                // boards (H144). Recess it by the same 35 mm as landing 1.
                if(y>4.06f)y-=.035f;
                break;
            case 4345: // coursed masonry. Keep the lintel at its true height.
                x+=s*.099f*Clamp01((r-1.39f)/.39f)*Clamp01((2.55f-r)/.52f)*Clamp01((z-8.94f)/.35f);
                break;
            case 4347: // radius of the outer archivolt, springing at 3.60 m
                float h=Max(0,y-3.6f),a=Sqrt(r*r+h*h);
                float cut=.178f*Clamp01((z-9.44f)/.147f)*Clamp01((10.43f-z)/.31f)
                             *Clamp01((2.46f-a)/.48f)*Clamp01((a-1.25f)/.42f)/Max(a,.2f);
                x+=s*cut*r;
                y+=cut*h*.60f;
                // Return the plinths and soffit inside the vestibule.
                x+=s*Clamp01((r-.73f)/.32f)*Clamp01((1.696f-r)/.25f)*Clamp01((8.971f-z)/.135f)
                       *(.034f+.105f*Clamp01((z-7.369f)/.189f));
                y+=.135f*Clamp01((y-3.25f)/.19f)*Clamp01((5.21f-y)/1.24f)
                        *Clamp01((8.99f-z)/.16f)*Clamp01((2.28f-r)/.55f);
                break;
            case 4351:case 4353:
                if(z<8.98f)y+=.135f; // retain the existing fitting under the soffit
                break;
            case 42:case 43:
                if(z>6.99f){
                    x+=s*.040f*Clamp01((1.484f-r)/.205f)*Clamp01((r-1.1f)/.14f)*Clamp01((4-y)/.30f);
                    if(r<1.56f)y+=.028f*Clamp01((y-3.538f)/.010f)*Clamp01((4-y)/.25f);
                }
                break;
            case 2194:case 2200:case 2196:case 2202:
                x-=s*Clamp01((r-1.208f)/.070f)*(part==2196||part==2202?.021f:.009f);
                break;
            case 2199:case 2204:
                if(r<.01f)x=-.30f+(part==2199?-.0014f:.0014f);
                if(y<0)y=.001f;
                break;
            case 2225:case 2228:
                // Rebate the old closing edge behind the actual meeting
                // stiles. Both leaves touch on the plane of their pintles.
                s=part==2225?-1:1;
                if(r<.012f&&z<9.4f)x=-.30f+s*.0168f;
                if(r<.012f&&Abs(z-9.501f)<.0004f)x=-.30f+s*.0032f;
                if(r<.010f&&Abs(z-9.5875f)<.0004f)x=-.30f;
                if(r<.09f&&z>=9.5269f&&z<9.598f){
                    if(Abs(y-.033f)<.0001f)y=.022f;
                    if(Abs(y-5.227f)<.0001f)y=5.300f;
                }
                break;
        }
        return new Vector3(x,y,-z);
    }

    static Mesh Cut(int part,Mesh m,Transform owner,Dictionary<int,int> endpoints){
        Check(m.subMeshCount==1&&m.vertexBufferCount==1&&m.GetVertexAttributeOffset(VA.Position)==0&&
            m.GetVertexAttributeFormat(VA.Position)==VertexAttributeFormat.Float32,"Vertex format "+m.name);
        using var src=MeshUtility.AcquireReadOnlyMeshData(m);
        var d=src[0];
        int stride=m.GetVertexBufferStride(0)/4;
        bool facade=part==4347||part==4351;
        if(facade)Check(stride==9&&m.GetVertexAttributeOffset(VA.TexCoord2)==32,"Facade "+m.name);
        using var bytes=new NativeArray<byte>(d.GetVertexData<byte>(),Allocator.TempJob);
        var raw=bytes.Reinterpret<float>(1);
        var toWorld=owner.localToWorldMatrix;
        var local=owner.worldToLocalMatrix;
        var b=m.bounds;
        int count=0;
        // The frame and oak include painted rails, wall panels, risers and
        // nosings. The vertex bake placed even broad open faces at the same
        // 0.287 minimum as trapped edges. Restore a modest wood bounce on
        // this flight only. Keep brush variation and visible daylight (UV2.y).
        bool joinery=part is 132 or 134 or 136 or 138 or 140 or 142 or 147 or 148;
        if(joinery)Check(m.GetVertexAttributeFormat(VA.TexCoord1)==VertexAttributeFormat.Float16&&
            m.GetVertexAttributeOffset(VA.TexCoord1)==4*stride-4,"Joinery bake "+m.name);
        bool oak=part is 134 or 138 or 142;
        bool landing=part==144;
        var tint=bytes;
        if(oak||landing)Check(m.GetVertexAttributeFormat(VA.Color)==VertexAttributeFormat.UNorm8&&
            m.GetVertexAttributeOffset(VA.Color)==20&&m.GetVertexAttributeFormat(VA.Normal)==VertexAttributeFormat.Float16&&
            m.GetVertexAttributeOffset(VA.Normal)==12,"Stair colour "+m.name);
        var halves=bytes.Reinterpret<ushort>(1);
        for(int j=0;j<raw.Length;j+=stride){
            if(landing){
                // The upper faces pick up the same muted, oiled finish
                // as the boards adjoining the landings. Keep the joints.
                int rgb=j*4+20;
                if(HalfToFloat(halves[j*2+7])>.65f && tint[rgb]>28){
                    tint[rgb]=(byte)RoundToInt(tint[rgb]*.897f);
                    tint[rgb+1]=(byte)Min(255,RoundToInt(tint[rgb+1]*1.052f));
                    tint[rgb+2]=(byte)Min(255,RoundToInt(tint[rgb+2]*1.195f));
                    count++;
                }
                continue;
            }
            if(joinery){
                int field=(j+stride-1)*2;
                float value=HalfToFloat(halves[field]);
                if(value>.01f&&value<.78f){
                    float restore=Clamp01((.78f-value)/.50f);
                    float bounce=.231f;
                    if(oak){
                        // The 35 mm strip over the riser is a horizontal
                        // wearing surface. It used the underside's bake on
                        // all 39 steps. Never recolour balusters or fascia.
                        float h=raw[j+1],rise=.16948718f;
                        int level=RoundToInt(h/rise);
                        int n=level-(part==134?1:part==138?16:25);
                        float inset=(part==134?raw[j]-.115f:part==138?2.592f-raw[j+2]:4.287f-raw[j])-.27813333f*n;
                        if(n>=0&&n<(part==138?9:15)&&Abs(inset-.011f)<.026f&&Abs(h-rise*level)<.009f&&
                            HalfToFloat(halves[j*2+7])>.61f){
                            bounce=.435f;
                            int rgb=j*4+20;
                            if(tint[rgb]<84){
                                tint[rgb]=(byte)RoundToInt(Lerp(tint[rgb],78f,.72f));
                                tint[rgb+1]=(byte)RoundToInt(Lerp(tint[rgb+1],29f,.72f));
                                tint[rgb+2]=(byte)RoundToInt(Lerp(tint[rgb+2],12f,.72f));
                            }
                        }
                    }
                    halves[field]=FloatToHalf(value+bounce*restore*restore);
                    count++;
                }
                continue;
            }
            var p=new Vector3(raw[j],raw[j+1],raw[j+2]);
            if(facade){
                uint key=(uint)raw[j+8];
                if((key>>22)>0)endpoints[(int)(key&0x3fffffu)]=part;
            }
            var pos=toWorld.MultiplyPoint3x4(p);
            var q=Fit(part,pos);
            if(q==pos)continue;
            q=local.MultiplyPoint3x4(q);
            raw[j]=q.x;raw[j+1]=q.y;raw[j+2]=q.z;
            b.Encapsulate(q);count++;
        }
        Check(count>0,"Missing detail "+m.name);
        var copy=new Mesh{name=m.name};
        copy.SetVertexBufferParams(m.vertexCount,m.GetVertexAttributes());
        copy.SetVertexBufferData(bytes,0,0,bytes.Length,0,Fast);
        // Retain the entire immutable index buffer including every inactive
        // slice. SetTriangles alone would discard the far facade and courses.
        void Index<T>(NativeArray<T> srcIndices) where T:struct {
            copy.SetIndexBufferParams(srcIndices.Length,m.indexFormat);
            copy.SetIndexBufferData(srcIndices,0,0,srcIndices.Length,Fast);
        }
        if(m.indexFormat==IndexFormat.UInt32)Index(d.GetIndexData<int>());
        else Index(d.GetIndexData<ushort>());
        var section=d.GetSubMesh(0);section.bounds=b;
        copy.subMeshCount=1;copy.SetSubMesh(0,section,Fast);copy.bounds=b;
        return copy;
    }

    static void CorrectStops(MeshFilter left,MeshFilter right){
        // The rounded inside edge of the right board was part of the left
        // mesh (20 triangles). Return that entire cap to its own hinge.
        Mesh a=left.sharedMesh,b=right.sharedMesh;
        Check(a.vertexCount==154&&b.vertexCount==74&&a.GetVertexAttributes().SequenceEqual(b.GetVertexAttributes())
             &&left.transform.position==Vector3.zero&&right.transform.position==Vector3.zero,"Inner joint");
        using var src=MeshUtility.AcquireReadOnlyMeshData(new Mesh[]{a,b});
        int split=a.vertexCount,step=a.GetVertexBufferStride(0);
        using var joined=new NativeArray<byte>(step*(split+b.vertexCount),Allocator.TempJob);
        var sides=new[]{new List<int>(),new List<int>()};
        int transferred=0;
        for(int j=0;j<2;j++){
            int offset=j==0?0:split;
            var d=src[j];
            NativeArray<byte>.Copy(d.GetVertexData<byte>(),0,joined,offset*step,step*d.vertexCount);
            using var idx=new NativeArray<int>(d.GetSubMesh(0).indexCount,Allocator.Temp);
            using var xyz=new NativeArray<Vector3>(d.vertexCount,Allocator.Temp);
            d.GetVertices(xyz);d.GetIndices(idx,0);
            for(int i=0;i<idx.Length;i+=3){
                int which=xyz[idx[i]].x<-.30f?0:1;
                if(which!=j)transferred++;
                for(int k=0;k<3;k++){
                    Check((xyz[idx[i+k]].x<-.30f?0:1)==which,"Board spans both leaves");
                    sides[which].Add(offset+idx[i+k]);
                }
            }
        }
        Check(transferred==20&&sides[0].Count==180&&sides[1].Count==180,"Inner cap survey");
        for(int i=0;i<2;i++){
            var owner=i==0?left:right;
            var list=sides[i];
            var remap=new Dictionary<int,int>();
            for(int j=0;j<list.Count;j++){
                int key=list[j];
                if(!remap.TryGetValue(key,out int slot)){slot=remap.Count;remap.Add(key,slot);}
                list[j]=slot;
            }
            using var verts=new NativeArray<byte>(remap.Count*step,Allocator.TempJob);
            foreach(var it in remap)NativeArray<byte>.Copy(joined,it.Key*step,verts,it.Value*step,step);
            var copy=new Mesh{name=owner.sharedMesh.name};
            copy.SetVertexBufferParams(remap.Count,a.GetVertexAttributes());
            copy.SetVertexBufferData(verts,0,0,verts.Length,0,Fast);
            copy.SetTriangles(list,0,true);
            // SetTriangles computes the submesh box but the build pipeline can
            // serialize a zero whole-mesh box after the raw vertex upload.
            var bounds=copy.GetSubMesh(0).bounds;
            Check(bounds.size.x>1f&&bounds.size.y>3.5f&&bounds.size.z>.04f,"Inner slab bounds");
            copy.bounds=bounds;
            owner.sharedMesh=copy;
            owner.GetComponent<Renderer>().ResetLocalBounds();
        }
    }

    static int Endpoints(IslandMasonry masonry,Dictionary<int,int> slots){
        var src=masonry.targets;
        using var file=File.OpenRead(AssetDatabase.GetAssetPath(src));
        using var head=new BinaryReader(file);
        Check(System.Text.Encoding.ASCII.GetString(head.ReadBytes(8))=="WIPAGE01"&&src.format==TextureFormat.RGBAFloat,"Facade atlas");
        int size=head.ReadInt32();
        file.Seek(size,SeekOrigin.Current);
        using var inflate=new DeflateStream(file,CompressionMode.Decompress);
        var copy=new Texture2D(src.width,src.height,src.format,false,true) {
            name=src.name,filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp,anisoLevel=0
        };
        using var stream=new BinaryReader(inflate);
        var pixels=stream.ReadBytes(src.width*src.height*16);
        Check(pixels.Length==src.width*src.height*16,"Facade target bytes");
        copy.LoadRawTextureData(pixels);
        var data=copy.GetRawTextureData<Vector4>();
        int moved=0;
        foreach(var it in slots){
            int pos=it.Key*2;
            var p=data[pos];
            // Gatehouse vertices are in Unity space. The archive stores
            // WI_G coordinates (positive south) because WI_PageTargets
            // blends AFTER WI_G(i.p.xyz). Fit both ends in Unity space.
            var source=new Vector3(p.x,p.y,-p.z);
            Vector3 q=Fit(it.Value,source);
            if(q==source)continue;
            data[pos]=new Vector4(q.x,q.y,-q.z,p.w);
            moved++;
        }
        Check(moved>0,"No portal collapse endpoints");
        copy.Apply(false,true);masonry.targets=copy;
        return moved;
    }

    public void OnProcessScene(Scene scene,BuildReport report){
        if(scene.path!=IslandPlayerBuild.Scene||report!=null&&report.summary.platform!=BuildTarget.StandaloneWindows64)return;
        var roots=scene.GetRootGameObjects();
        T[] All<T>() where T:Component=>roots.SelectMany(o=>o.GetComponentsInChildren<T>(true)).ToArray();
        var sight=All<IslandVisibility>().Single();
        var gate=All<IslandDoors>().Single().ways.Single(x=>x.id=="MainDoor");
        var owners=All<MeshFilter>();
        var slots=new Dictionary<int,int>();
        MeshFilter Lookup(int part){
            string label=part switch {4345=>"Course_2361",4347=>"Facade_Gatehouse_0",4351=>"Facade_Gatehouse_1",_=>"H"+part};
            return owners.Single(o=>o.sharedMesh&&o.sharedMesh.name==label);
        }
        foreach(int part in new[]{42,43,130,132,134,136,138,140,142,144,147,148,2194,2196,2199,2200,2202,2204,2225,2228,4345,4347,4351,4353}){
            var filter=Lookup(part);
            int index=Array.IndexOf(sight.owners,filter);
            var src=filter.sharedMesh;
            var cut=Cut(part,src,filter.transform,slots);
            if(index>=0){
                Check(sight.near[index]==src,"Near owner "+part);
                sight.near[index]=cut;
                sight.far[index]=sight.far[index]==src?cut:Cut(part,sight.far[index],filter.transform,slots);
            }
            int id=Array.FindIndex(sight.facade.patches,x=>x.mesh==src);
            if(id>=0)sight.facade.patches[id].mesh=cut;
            filter.sharedMesh=cut;
        }
        CorrectStops(Lookup(2197),Lookup(2203));
        int points=Endpoints(sight.facade,slots);
        Check(gate.leaves.Length==4,"Door count");
        for(int i=0;i<4;i++){
            var leaf=gate.leaves[i];
            Transform root=leaf.hinge;
            Check(Abs(root.position.z+(i<2?7.164f:9.448f))<.0001f&&root.rotation==Quaternion.identity,"Initial pose");
            // Put the pintle on the outside arris. Retain the precise
            // closed position of every renderer, box, latch and handle.
            var offset=Vector3.back*(i<2?.076f:.1395f);
            var local=root.InverseTransformVector(offset);
            foreach(Transform item in root)item.localPosition-=local;
            leaf.grip-=local;root.position+=offset;
        }
        // Pull only the inner faces of the stationary outer wall boxes
        // back to the fitted masonry. The inner brick opening is unchanged.
        int boxes=0;
        foreach(var box in All<BoxCollider>()){
            if(!box.transform.parent||box.transform.parent.name!="Fabric")continue;
            float d=box.name switch {
                "@CollisionShape3D@5825" or "@CollisionShape3D@5827"=>.099f,
                "@CollisionShape3D@5830" or "@CollisionShape3D@5831"=>.165f,_=>0};
            if(d==0)continue;
            Check(Abs(box.bounds.center.z+9.55f)<.4f&&box.transform.rotation==Quaternion.identity,"Portal wall box");
            box.center+=Vector3.right*(Sign(box.bounds.center.x+.3f)*d*.5f);
            box.size-=Vector3.right*d;
            boxes++;
        }
        Check(boxes==4,"Wall boxes");
        Debug.Log($"[Joinery] 4 leaves, 2 reveals, 1 landing, 9 pairs of stair timber meshes, 20 reattached edge triangles, {points} moving endpoints, {boxes} wall boxes.");
    }
}
#endif
