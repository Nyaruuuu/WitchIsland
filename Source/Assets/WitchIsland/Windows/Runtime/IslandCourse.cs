using UnityEngine;
using UnityEngine.Rendering;

// A single stationary vertex/index buffer. Every slice contains one
// representation of each whole part, plus the permanent backing.
// Editing the draw range does not require a new mesh or a fade pass.
[System.Serializable]
public sealed class IslandCourse {
    public int slot,vertices;
    public int[] starts,ends;
    Mesh mesh;
    SubMeshDescriptor original;
    int level,last;
    public int Level=>level;
    const MeshUpdateFlags Fast=MeshUpdateFlags.DontRecalculateBounds|MeshUpdateFlags.DontValidateIndices;

    internal bool Bind(Mesh source){
        if(!source||!source.isReadable||source.vertexCount!=vertices||source.subMeshCount!=1||
           starts==null||ends==null||starts.Length!=ends.Length||starts.Length<2||starts[0]!=0)return false;
        int count=starts.Length-1;
        for(int n=0;n<=count;n++){
            if(ends[n]<=starts[n]||starts[n]%3!=0||ends[n]%3!=0||starts[n]>ends[0]||
               n>0&&(starts[n]<starts[n-1]||ends[n]<ends[n-1]))return false;
        }
        var section=source.GetSubMesh(0);
        if(section.indexStart!=0||section.indexCount!=ends[0]||section.baseVertex!=0||
           section.topology!=MeshTopology.Triangles)return false;
        using var data=Mesh.AcquireReadOnlyMeshData(source);
        int available=source.indexFormat==IndexFormat.UInt16?
            data[0].GetIndexData<ushort>().Length:data[0].GetIndexData<int>().Length;
        if(available!=ends[count])return false;
        original=section;
        mesh=source;level=0;last=count;
        return true;
    }
    // Drawing a diagnostic image must not advance the normal hysteresis.
    internal void Draw(int n){
        var slice=original;
        if(n!=0){
            slice.indexStart=starts[n];slice.indexCount=ends[n]-slice.indexStart;
            slice.firstVertex=0;slice.vertexCount=vertices;
        }
        mesh.SetSubMesh(0,slice,Fast);
    }
    internal void Release(){
        if(mesh&&level!=0)Draw(0);
        mesh=null;level=0;
    }
    internal bool Present(float sq,float range,bool full,bool single){
        int target;
        if(full)target=0;
        else if(single){
            float d=range*(level==0?1.095f:.93f);
            target=sq<d*d?0:last;
        }else{
            // Ignore sub-centimetre jitter and defer reversals by a little
            // more than one step. A new view still resolves in one pass.
            const float start=.96f,width=.84f;
            if(sq<=range*range*start*start)target=0;
            else if(sq>=range*range*((start+width)*(start+width)))target=last;
            else{
                float u=(Mathf.Sqrt(sq)/range-start)*(last/width);
                if(u>level+1.15f)target=Mathf.FloorToInt(u-.15f);
                else if(u<level-1.15f)target=Mathf.CeilToInt(u+.15f);
                else return false;
            }
        }
        if(target==level)return false;
        bool different=starts[target]!=starts[level]||ends[target]!=ends[level];
        if(different)Draw(target);
        level=target;
        return different;
    }
}
