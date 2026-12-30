using UnityEngine;
using UnityEngine.Rendering;
using System.Collections.Generic;

// Same pose for the material coordinates, the collision leaves and the
// temporal resolve. No change to the shared material of a fixed door frame.
public sealed class IslandLeafMotion {
    static readonly int Pivot=Shader.PropertyToID("_WI_LeafPivot");
    static readonly int Rotation=Shader.PropertyToID("_WI_LeafRotation");
    static readonly int TurnDepth=Shader.PropertyToID("_TurnDepth");
    static readonly int TurnHistory=Shader.PropertyToID("_TurnHistory");
    static readonly int TurnEye=Shader.PropertyToID("_TurnEye");
    static readonly int TurnLens=Shader.PropertyToID("_TurnLens");
    static readonly int TurnId=Shader.PropertyToID("_TurnId");
    static readonly int Owners=Shader.PropertyToID("_HingeOwners");
    static readonly int Active=Shader.PropertyToID("_HingeActive");
    static readonly int Back=Shader.PropertyToID("_HingeBack");

    public sealed class Joint {
        public Transform hinge;
        public MeshRenderer[] draws;
        public MeshFilter[] surfaces;
        public Quaternion rest;
        public Matrix4x4 previous,current;
        public float amount=-1;
        public bool dirty;
    }
    readonly List<Joint> all=new List<Joint>();
    readonly MaterialPropertyBlock finish=new MaterialPropertyBlock();
    readonly MaterialPropertyBlock mark=new MaterialPropertyBlock();
    const int Capacity=100; // 97 rigid leaves. Curtains have their own non-rigid program.
    readonly Matrix4x4[] back=new Matrix4x4[Capacity];
    CommandBuffer coverage;
    Material stamp;
    bool changed;

    public void Clear(){all.Clear();changed=false;}
    public Joint Add(IslandDoors.Leaf leaf){
        var hinge=leaf.hinge;
        var render=hinge.GetComponentsInChildren<MeshRenderer>(true);
        var j=new Joint{
            hinge=hinge,rest=hinge.parent.rotation*leaf.rest,
            draws=render,surfaces=new MeshFilter[render.Length]
        };
        for(int i=0;i<render.Length;i++)
            j.surfaces[i]=render[i].GetComponent<MeshFilter>();
        all.Add(j);
        return j;
    }
    public void Pose(Joint j,float amount){
        if(j==null||j.amount==amount)return;
        j.amount=amount;
        j.current=j.hinge.localToWorldMatrix;
        j.dirty=changed=true;
        var pivot=j.hinge.position;
        var turn=j.hinge.rotation*Quaternion.Inverse(j.rest);
        // The translated architecture shaders work in the authored
        // south-positive system. Rotations transform as axial vectors.
        var q=new Vector4(-turn.x,-turn.y,turn.z,turn.w);
        var origin=new Vector4(pivot.x,pivot.y,-pivot.z,amount!=0?1:0);
        foreach(var draw in j.draws){
            draw.GetPropertyBlock(finish);
            finish.SetVector(Pivot,origin);
            finish.SetVector(Rotation,q);
            draw.SetPropertyBlock(finish);
        }
    }

    public void Close(){
        coverage?.Release();coverage=null;
        if(stamp){
            if(Application.isPlaying)Object.Destroy(stamp);else Object.DestroyImmediate(stamp);
            stamp=null;
        }
    }
    static Vector4 Projection(Vector4 lens,Vector4 dim,Vector4 sample){
        return new Vector4(lens.x,lens.y,-lens.z+2*sample.x*dim.z,-lens.w+2*sample.y*dim.w);
    }

    // Rasterize only turning leaves, using the mesh and detail page actually
    // drawn. Compare to camera depth: never drag a jamb, person or wall
    // through history just because it intersects a leaf's bounding box.
    public RenderTexture Prepare(ComputeShader kernel,int pass,RenderTexture depth,RenderTexture prior,
                                 Matrix4x4 view,Matrix4x4 oldView,Vector4 dim,Vector4 lens,
                                 Vector4 oldLens,Vector4 sample){
        RenderTexture mask=null;
        int used=0;
        if(changed){
            Matrix4x4 inv=view.inverse;
            Vector4 now=Projection(lens,dim,sample);
            Vector4 old=Projection(oldLens,dim,Vector4.zero);
            foreach(var j in all){
                if(!j.dirty)continue;
                j.dirty=false;
                var start=j.previous;
                j.previous=j.current;
                if(sample.z<.5f||start.Equals(j.current))continue;
                // Shared parent transform at each instant is independent of
                // the visual child (which may sit several metres off axis).
                var carry=start*j.hinge.worldToLocalMatrix;
                var before=oldView*carry;
                if(used>=Capacity)throw new System.InvalidOperationException("Check rigid leaf capacity");
                back[used]=before*view;
                int id=++used;
                if(!mask){
                    if(!stamp){
                        stamp=new Material(Resources.Load<Shader>("IslandLeafOwnership")){hideFlags=HideFlags.HideAndDontSave};
                        coverage=new CommandBuffer{name="Island / turning leaves"};
                    }
                    mask=RenderTexture.GetTemporary(depth.width,depth.height,0,RenderTextureFormat.RG16,RenderTextureReadWrite.Linear);
                    mask.filterMode=FilterMode.Point;
                    coverage.Clear();
                    coverage.SetRenderTarget(mask);
                    coverage.ClearRenderTarget(false,true,Color.clear);
                    mark.SetTexture(TurnDepth,depth);mark.SetTexture(TurnHistory,prior);
                }
                for(int i=0;i<j.draws.Length;i++){
                    var draw=j.draws[i];
                    if(!draw.enabled||!draw.gameObject.activeInHierarchy||!j.surfaces[i])continue;
                    var m=j.surfaces[i].sharedMesh;
                    if(!m)continue;
                    Matrix4x4 model=draw.localToWorldMatrix;
                    for(int k=0;k<2;k++){
                        mark.SetMatrix(TurnEye,(k==0?inv:before)*model);
                        mark.SetVector(TurnLens,k==0?now:old);
                        mark.SetFloat(TurnId,k==0?id/255f:0f);
                        for(int sub=0;sub<m.subMeshCount;sub++)
                            coverage.DrawMesh(m,Matrix4x4.identity,stamp,sub,0,mark);
                    }
                }
            }
            changed=false;
        }
        if(mask){
            var dest=RenderTexture.active;
            try{Graphics.ExecuteCommandBuffer(coverage);}
            finally{RenderTexture.active=dest;coverage.Clear();}
            kernel.SetMatrixArray(Back,back);
        }
        kernel.SetTexture(pass,Owners,mask?(Texture)mask:Texture2D.blackTexture);
        kernel.SetInt(Active,used);
        return mask;
    }
}
