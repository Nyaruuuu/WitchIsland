using UnityEngine;
using UnityEngine.EventSystems;
using System;

// Left-click commands are committed on release to the same live target.
// Drag surfaces (scrubbers and the reading track) update on press and drag.
public sealed class IslandFolioTarget:MonoBehaviour,IPointerEnterHandler,IPointerExitHandler,IPointerMoveHandler,
    IPointerDownHandler,IPointerClickHandler,IBeginDragHandler,IDragHandler,IInitializePotentialDragHandler {
    internal IslandFolio book;
    internal Action enter,exit,invoke;
    internal Action<Vector2> drag;
    int press=-1;
    bool hovered;
    void Hover(PointerEventData p){
        if(hovered||p.dragging||!book.MayHover(p.position))return;
        hovered=true;enter?.Invoke();
    }
    public void OnPointerEnter(PointerEventData p)=>Hover(p);
    public void OnPointerMove(PointerEventData p){
        if(!book.MayHover(p.position)){hovered=false;return;}
        Hover(p);
    }
    public void OnPointerExit(PointerEventData p){
        if(hovered)exit?.Invoke();
        hovered=false;
    }
    void OnDisable(){press=-1;if(hovered)exit?.Invoke();hovered=false;}
    public void OnPointerDown(PointerEventData p){
        if(p.button!=PointerEventData.InputButton.Left||!book.PermitPress(p.position)){press=-1;return;}
        press=book.Generation;
        drag?.Invoke(p.position);
    }
    public void OnInitializePotentialDrag(PointerEventData p){if(drag!=null)p.useDragThreshold=false;}
    public void OnBeginDrag(PointerEventData p){}
    public void OnDrag(PointerEventData p){
        if(press==book.Generation&&p.button==PointerEventData.InputButton.Left&&book.Accepting)drag?.Invoke(p.position);
    }
    public void OnPointerClick(PointerEventData p){
        if(p.button!=PointerEventData.InputButton.Left||press!=book.Generation||!book.Accepting)return;
        press=-1;
        book.ClickAt(p.position);
        invoke?.Invoke();
    }
}