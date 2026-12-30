using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

// The same logical rectangle can move to a different physical pixel grid
// without any RectTransform changing size. Rebuild scale-dependent meshes
// at the scaler's pre-render callback, before the graphic rebuild pass.
[RequireComponent(typeof(Canvas))]
public sealed class IslandScreenScale:CanvasScaler {
    Canvas surface;
    float applied;
    readonly List<Graphic> visible=new();
    protected override void Handle(){
        base.Handle();
        if(!surface)surface=GetComponent<Canvas>();
        if(!surface||surface.scaleFactor==applied)return;
        applied=surface.scaleFactor;
        GetComponentsInChildren(false,visible);
        foreach(var graphic in visible){
            if(graphic is Text label)label.cachedTextGenerator.Invalidate();
            else if(!(graphic is IslandFrame))continue;
            graphic.SetVerticesDirty();
        }
        visible.Clear();
    }
}
