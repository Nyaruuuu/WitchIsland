using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;
using Cue=FolioSound.Cue;
using Object=UnityEngine.Object;

public sealed partial class IslandFolio {
    static readonly string[] Controls={"鼠标灵敏度","垂直视野","主音量","显示模式","分辨率","帧率上限","垂直同步","恢复默认","退出游戏"};
    sealed class Option {
        internal Text label,value,one,two;
        internal RawImage focus,knob,left,right,toggle;
        internal Image fill;
        internal RectTransform span;
        internal float mix;
    }
    readonly Option[] choices=new Option[9];
    const float BarX=476,RightX=1442,BarWidth=653;
    void BuildSettings(Transform p){
        var opts=personal=Box(p,"Preferences",960,540,1920,1080);
        machines=Box(p,"Mechanisms",960,540,1920,1080);
        BuildMechanisms();
        Show(machines,false);
        Heading(opts,"操作与声音",BarX,96,63,426);
        Heading(opts,"画面设置",RightX,96,63,426);
        for(int i=0;i<7;i++){
            int row=i;
            float y=i<3?287+i*210:291+(i-3)*149;
            float x=i<3?BarX:RightX;
            var r=choices[i]=new Option();
            r.focus=Print(opts,"Diamond",x-366,y,30,30,Blood);
            r.label=Type(opts,Controls[i],x-187,y,290,82,43,Ink,TextAnchor.MiddleLeft);
            Hit(opts,"Setting."+i,x-214,y,292,85,()=>Highlight(row),()=>Highlight(row));
            if(i<3){
                r.value=Type(opts,"",x+218,y,215,82,40,Blood,TextAnchor.MiddleRight);
                r.span=Box(opts,Controls[i],x,y+72,BarWidth,78);
                var tr=r.span;
                for(int tick=0;tick<=20;tick++){
                    bool major=tick%5==0;
                    Rect(tr,"Division",BarWidth*tick/20,major?46:44,major?2:1.6f,major?22:13,With(Ink,major?.75f:.45f));
                }
                Rect(tr,"Axis",BarWidth*.5f,38,BarWidth+4,5,With(Ink,.7f));
                r.fill=Rect(tr,"Value",0,38,100,8,Blood);
                Rt(r.fill).pivot=new Vector2(0,.5f);
                r.knob=Print(tr,"Thumb",0,38,55,55);
                Hit(tr,"Slider."+i,BarWidth*.5f,39,BarWidth+34,81,null,()=>Highlight(row),null,
                    mouse=>Slide(row,ScreenCoordinate(tr,mouse)));
            }else if(i==3||i==6){
                r.one=Type(opts,i==3?"全屏":"关",x+34,y,179,78,40,Ink);
                r.two=Type(opts,i==3?"窗口":"开",x+245,y,179,78,40,Ink);
                Print(opts,"Diamond",x+139,y,14,14,With(Dull,.63f));
                r.toggle=StrokeLine(opts,x+34,y+38,128,Blood,16);
                Hit(opts,"First."+i,x+34,y,185,88,()=>Switch(row,false),()=>Highlight(row));
                Hit(opts,"Second."+i,x+245,y,185,88,()=>Switch(row,true),()=>Highlight(row));
            }else{
                r.value=Type(opts,"",x+139,y,324,81,38,Blood);
                r.left=Print(opts,"Arrow",x-12,y,49,52,Dull);
                Scale(r.left,-1,1);
                r.right=Print(opts,"Arrow",x+297,y,49,52,Dull);
                Hit(opts,"Prev."+i,x+36,y,199,95,()=>Adjust(row,-1),()=>{Highlight(row);r.left.color=Blood;},()=>r.left.color=Dull);
                Hit(opts,"Next."+i,x+244,y,199,95,()=>Adjust(row,1),()=>{Highlight(row);r.right.color=Blood;},()=>r.right.color=Dull);
            }
        }
        // Keep stable action IDs for restore / exit. No index or key sheet.
        for(int i=7;i<choices.Length;i++){
            int row=i;
            var r=choices[i]=new Option();
            float x=i==7?BarX:RightX;
            StrokeLine(opts,x,887,637,With(Dull,.67f),15);
            r.focus=Print(opts,"Diamond",x-136,987,26,26,Blood);
            r.label=Type(opts,Controls[i],x,986,307,96,44,Ink);
            Hit(opts,"Command."+(i+1),x,986,355,104,()=>Command(row),()=>Highlight(row));
        }
    }
    void OpenSettings(){
        Show(personal,Current==0);Show(machines,Current==1);
        machineHover=-1;
        if(Current==0){settingRow=0;ReadSettings();}
        else PaintMechanisms(1);
    }
    RectTransform personal,machines;
    readonly Option[] keys=new Option[16];
    int machineHover=-1;
    void BuildMechanisms(){
        Heading(machines,"保管库大门",BarX,96,63,426);
        Heading(machines,"处刑台",RightX,96,63,426);
        var names=game.machinery.platformNames;
        for(int i=0;i<keys.Length;i++){
            int id=i,n=i-2;
            bool gate=n<0;
            float x=gate?BarX:RightX+(n%2==0?-194:194);
            float y=gate?430+i*262:270+n/2*114;
            string title=gate?(i==0?"开启":"关闭"):names[n];
            var q=keys[i]=new Option();
            q.label=Type(machines,title,x,y,348,88,gate?52:39,Ink);
            q.focus=Print(machines,"Diamond",x-(gate?113:162),y,gate?28:20,gate?28:20,Blood);
            Hit(machines,"Machine."+id,x,y,gate?318:360,gate?116:94,
                ()=>Issue(id),()=>{machineHover=id;Sfx.Play(Cue.Focus);},
                ()=>{if(machineHover==id)machineHover=-1;});
        }
    }
    void Issue(int id){
        if(page!=Options||Current!=1||!Accepting||modal!=Modal.None)return;
        if(menu.Reserve(id))Sfx.Play(Cue.Select);
        PaintMechanisms(1);
    }
    void PaintMechanisms(float dt){
        var m=game.machinery;
        for(int i=0;i<keys.Length;i++){
            var q=keys[i];
            bool gate=i<2;
            bool locked=gate?m.gateTarget!=m.gateFraction:m.busy;
            bool active=gate?menu.GateChoice==i:menu.PlatformChoice==i-2;
            q.mix=MoveTowards(q.mix,active||i==machineHover&&!locked?1:0,dt*12);
            q.label.color=Color.Lerp(locked?With(Dull,.82f):Ink,Blood,q.mix);
            q.focus.color=With(Blood,active?1:0);
        }
    }
    void PaintSettings(float dt){
        if(Current==1){PaintMechanisms(dt);return;}
        for(int i=0;i<choices.Length;i++){
            var q=choices[i];
            float v=q.mix=MoveTowards(q.mix,settingRow==i?1:0,dt*11);
            q.label.color=Color.Lerp(Ink,Blood,v);
            q.focus.color=With(Blood,Ease(v));
        }
    }
    static string Form(float v)=>v.ToString("0.000",System.Globalization.CultureInfo.InvariantCulture);
    void ReadSettings(){
        var a=preferences;
        void Meter(int i,float f,string caption){
            var r=choices[i];
            r.value.text=caption;
            float w=Clamp01(f)*BarWidth;
            Rt(r.fill).sizeDelta=new Vector2(w,8);
            Place(r.knob,w,38);
        }
        void Segments(int i,bool b){
            var r=choices[i];
            r.one.color=b?Dull:Blood;r.two.color=b?Blood:Dull;
            Place(r.toggle,RightX+(b?245:34),291+(i-3)*149+38);
        }
        Meter(0,InverseLerp(.025f,.375f,a.look),Form(a.look));
        Meter(1,InverseLerp(45,95,a.fov),RoundToInt(a.fov)+"°");
        Meter(2,a.volume,RoundToInt(a.volume*100)+"%");
        Segments(3,a.windowed);Segments(6,a.sync);
        int w=IslandPreferences.Widths[a.resolution];
        choices[4].value.text=w+" × "+(w*9/16);
        choices[5].value.text=a.rate==0?"不限":IslandPreferences.Rates[a.rate]+" 帧";
    }
    void Highlight(int i){
        if(settingRow==i)return;
        settingRow=i;Sfx.Play(Cue.Focus);
    }
    void ApplyChange(bool display,bool lens){
        ReadSettings();
        preferences.Apply(display);
        if(lens)game.PreviewFov();
        if(display)preferences.Save();
    }
    internal void Slide(int i,float level){
        level=Clamp01(level);
        var a=preferences;
        settingRow=i;
        float old=Value(i);
        if(i==0)a.look=(5+RoundToInt(70*level))*.005f;
        if(i==1)a.fov=45+RoundToInt(50*level);
        if(i==2)a.volume=RoundToInt(100*level)*.01f;
        if(Approximately(old,Value(i)))return;
        ApplyChange(false,i==1);Sfx.Play(Cue.Adjust);
    }
    float Value(int i)=>i==0?preferences.look:i==1?preferences.fov:preferences.volume;
    void Switch(int index,bool b){
        settingRow=index;
        if(index==3){if(preferences.windowed==b)return;preferences.windowed=b;}
        else{if(preferences.sync==b)return;preferences.sync=b;}
        ApplyChange(index==3,false);Sfx.Play(Cue.Adjust);
    }
    internal void Adjust(int i,int amount){
        settingRow=i;
        var a=preferences;
        if(i==0)Slide(0,InverseLerp(.025f,.375f,a.look+amount*.005f));
        else if(i==1)Slide(1,InverseLerp(45,95,a.fov+amount));
        else if(i==2)Slide(2,a.volume+.01f*amount);
        else if(i==3||i==6)Switch(i,i==3?!a.windowed:!a.sync);
        else if(i==4||i==5){
            int n=i==4?IslandPreferences.Widths.Length:IslandPreferences.Rates.Length;
            if(i==4)a.resolution=(a.resolution+amount+n)%n;
            else a.rate=(a.rate+amount+n)%n;
            ApplyChange(i==4,false);Sfx.Play(Cue.Adjust);
        }
    }
    void Command(int i){
        Ask(i==7?Modal.Reset:Modal.Quit);
    }
    void SettingsInput(int move,int roll,bool confirm){
        if(move is 1 or 2||roll!=0)Highlight((settingRow+choices.Length+(roll!=0?roll:move==1?-1:1))%choices.Length);
        if(move>2){
            int d=move==3?-1:1;
            if(settingRow<7)Adjust(settingRow,d);
            else Highlight(settingRow==7?8:7);
        }
        if(confirm){
            if(settingRow>=7)Command(settingRow);
            else if(settingRow>=3)Adjust(settingRow,1);
        }
    }
}
