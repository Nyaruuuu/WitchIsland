using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;

// A very high-order superellipse leaves a near-square photographic opening.
// The rim is feathered, the original portrait (including alpha) is untouched.
// A quiet dark gradient is confined to the foot where the name is printed.
[RequireComponent(typeof(CanvasRenderer))]
public sealed class IslandFolioOval:RawImage {
    protected override void OnPopulateMesh(VertexHelper v){
        v.Clear();
        var bounds=rectTransform.rect;
        var uv=uvRect;
        const int cells=40;
        for(int j=0;j<=cells;j++){
            float y=j/(float)cells;
            float ring=1-Pow(1-Pow(Abs(2*y-1),46),1f/46f);
            float corner=.045f*ring;
            for(int i=0;i<=cells;i++){
                float t=i/(float)cells;
                float x=Lerp(corner,1-corner,t);
                float rough=PerlinNoise(t*21+1.7f,y*31+3.2f)-.5f;
                var a=new Vector2(x+.008f*rough*Pow(Abs(t*2-1),22),
                    y+.009f*rough*Pow(Abs(y*2-1),20));
                float height=.39f-.20f*x;
                float ink=SmoothStep(.19f,1,Clamp01((y-.01f)/height));
                float fade=1-.16f*Pow(Abs(x*2-1),5)-.09f*Pow(Abs(2*y-1),9);
                float l=ink*fade;
                var c=color*new Color(l,l,l,1);
                v.AddVert(bounds.min+bounds.size*a,c,uv.min+uv.size*a);
                if(i==0||j==0)continue;
                int tr=v.currentVertCount-1,bl=tr-cells-2;
                v.AddTriangle(bl,tr-1,tr);v.AddTriangle(tr,bl+1,bl);
            }
        }
    }
}