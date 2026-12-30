using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.InputSystem;
using static UnityEngine.Mathf;
using Cue=FolioSound.Cue;
using Object=UnityEngine.Object;

public sealed partial class IslandFolio {
    CanvasGroup promptGroup,query;
    Text question,answer,yes,no;
    RawImage yesMark,noMark;
    void BuildDialog(){
        promptGroup=Panel(root,"Decision");
        var parent=promptGroup.transform;
        Rect(parent,"Dimming",960,540,4300,2420,new Color(.053f,.026f,.052f,.235f),true);
        // A removable paper slip laid across the center fold.
        query=Panel(parent,"Slip",960,540,900,426);
        var p=query.transform;
        Print(p,"Slip",450,228,1054,494);
        question=Type(p,"",450,131,839,99,46,Ink);
        answer=Type(p,"",450,204,812,74,30,Dull);
        Rule(p,450,253,494);
        noMark=Print(p,"Diamond",236,310,25,25,Blood);
        yesMark=Print(p,"Diamond",532,310,25,25,Blood);
        no=Type(p,"取消",300,310,213,78,37,Ink);
        yes=Type(p,"确定",596,310,213,78,37,Ink);
        Hit(p,"No",300,310,252,90,()=>ConfirmDialog(false),()=>ChooseAnswer(false));
        Hit(p,"Yes",596,310,252,90,()=>ConfirmDialog(true),()=>ChooseAnswer(true));
        Show(promptGroup,false);
    }
    void ChooseAnswer(bool value){
        if(choice==value)return;
        choice=value;Sfx.Play(Cue.Focus);
    }
    void Ask(Modal type){
        if(!Accepting||modal!=Modal.None||type==Modal.None)return;
        modal=type;NewContext();choice=type==Modal.Travel;
        if(type==Modal.Travel){
            var to=Location;
            question.text="前往「"+to.name+"」？";answer.text=CurrentMap.title;
            yes.text="前往";
        }else if(type==Modal.Reset){
            question.text="恢复默认设置？";
            answer.text="操作、声音和显示设置将恢复默认值。";yes.text="恢复";
        }else{
            question.text="退出游戏？";answer.text="当前的设置将自动保存。";yes.text="退出";
        }
        popupMix=0;Show(promptGroup,true);PaintDialog();
        Sfx.Play(Cue.Select);
    }
    void PaintDialog(){
        float f=Out(popupMix);
        Scale(query,.716f,.716f);Place(query,960,527-(1-f)*68);
        Fade(promptGroup,.41f+f*.59f);
        Show(yesMark,choice);Show(noMark,!choice);
        yes.color=choice?Blood:Ink;no.color=choice?Ink:Blood;
    }
    void Dismiss(){
        NewContext();modal=Modal.None;Show(promptGroup,false);popupMix=1;
        Sfx.Play(Cue.Back);
    }
    internal void ConfirmDialog(bool accepted){
        if(!Accepting||modal==Modal.None)return;
        if(!accepted){Dismiss();return;}
        Modal task=modal;
        NewContext();Show(promptGroup,false);modal=Modal.None;
        if(task==Modal.Travel){
            arrival=Location;closing=true;travel=1;fresh=false;
            Sfx.Play(Cue.Travel);Sfx.Play(Cue.Close);
        }else if(task==Modal.Reset){
            preferences.Reset();
            ApplyChange(true,true);
            Sfx.Play(Cue.Stamp);
        }else{
            preferences.Save();
            if(game.Testing)return;
#if UNITY_EDITOR
            UnityEditor.EditorApplication.ExitPlaymode();
#else
            Application.Quit();
#endif
        }
    }
}
