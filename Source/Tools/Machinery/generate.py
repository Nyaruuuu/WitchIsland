"""Compile the editable mechanism templates into the Windows runtime."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
TOOLS=ROOT/'Tools/Machinery'
ASSETS=ROOT/'Assets/WitchIsland/Machinery'
DATA=ROOT/'Inputs/Machinery'
RIG="""FireLeaf WaterLeaf EarthLeaf WaterShelf Lip Secret Upright Brace Heel HeelReturn
Cage Surgery VaultLeaf Louvre Ceiling Safe AidWest AidEast Portcullis Latch DrainDoor
Hoist WestIris EastIris Exchange GateTrack Ram0 Ram1 Ram2 Ram3 JackThread0 JackThread1
JackThread2 JackThread3""".split()
PAINT='pine leaf shaft cab lab cold gate machinery arsenal crucible'.split()
def save(path,text):
    raw=text.replace('\r\n','\n').encode('utf8')
    if path.exists() and path.read_bytes()==raw:return
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(raw)
def read(name):
    return (TOOLS/(name+'.in')).read_text(encoding='utf-8-sig').strip('\n')
def fields(prefix,names):
    return '\n'.join('    const int '+prefix+n+'='+str(i)+';' for i,n in enumerate(names))
def csharp(values):
    return ','.join(json.dumps(k,ensure_ascii=False) for k in values)
def desktop_controls(code):
    # A renamed control must fail here rather than silently losing a guard.
    for source,replacement in (
        ('return actor.x>48.615f', 'return actor.y<Lower+3.04f && actor.y+actorHeight>Lower-.12f && actor.x>48.615f'),
        ('if(actor.x>43.179f', 'if(actor.y>2.84f)return true;\n        if(actor.x>43.179f'),
        ('        for(int i=0;i<8;i++)\n        {\n            float k=(liftHeight-Upper)*escapement[i];\n            clockHands[i].localRotation=Spin(k);\n            clockHands[8+i].localRotation=Spin(-k*idler[i]);\n        }\n', '        TurnMill();\n'),
        # Windows only: the independent cover has no lift mode, call or
        # door interlock.
        ('bool aboard=InCab() && !flying && !actorLocked;', 'bool aboard=CarCarries();'),
        # The local controller owns the twenty-second lift.
        ('private float fromY, sendY, rideTime;', 'private float fromY, sendY;'),
        ('''        rideTime+=dt;
        float u0=Mathf.Clamp01(rideTime/7.84f);
        float dst=Mathf.Lerp(fromY,sendY,TravelRatio(u0,.17f));
        float delta=dst-liftHeight;
        liftSpeed=delta/Mathf.Max(.0001f,dt);''',
         '''        rideTime+=dt;
        float dst=LiftPosition();
        float delta=dst-liftHeight;'''),
        ('if(u0>=1f){liftHeight=sendY;', 'if(rideTime>=LiftSeconds){liftHeight=sendY;'),
        ('    bool RoofClear(){return !InCab() || actor.y+actorHeight<=liftHeight+2.101f;}\n',''),
        ('if(key=="lid")return liftMode==0 && InCab()', 'if(key=="lid")return InCab()'),
        ('if(!SillClear() || !RoofClear())return', 'if(!SillClear())return'),
        ('if(!RoofClear())return "请回到轿厢内再操作顶盖";', 'if(!CanTurnCover())return "";'),
        ('if(liftMode==0 && RoofClear())Toggle(7);','if(CanTurnCover())Toggle(7);'),
        ('if(liftMode!=0 || !SillClear() || !RoofClear())return;', 'if(liftMode!=0 || !SillClear())return;'),
        ('        goals[7]=0;\n',''),
        ('if(lid!=goals[7] && RoofClear()){lid=Mathf.MoveTowards(lid,goals[7],dt*1.598f);changed=true;}',
         'if(lid!=goals[7])\n        {\n            float to=Mathf.MoveTowards(lid,goals[7],dt*1.598f);\n'
         '            if(CoverClear(to)){lid=to;changed=true;}\n        }'),
        ('if(liftMode!=1 || cabDoor>0 || lid>0)return;','if(liftMode!=1 || cabDoor>0)return;'),
        ('        if(!RoofClear()){liftMode=0;carOpen=true;return;}\n',''),
        ('paint[M_cab].SetFloat("_WI_lift_y",liftHeight);','paint[M_cab].SetFloat("_WI_lift_y",liftHeight);\n'
         '        paint[M_shaft].SetFloat("_WI_lift_y",liftHeight);'),
        ('return actor.x>=41.626f && actor.x<43.169f && Mathf.Abs(actor.z-ShaftZ)<1.262f &&\n'
         '               actor.y>=liftHeight-.299f && actor.y<liftHeight+3.917f;',
         'return OnCar(actor.x,actor.y,actor.z-ShaftZ,liftHeight);'),
        ('Mathf.Abs(actor.z-ShaftZ)>1.496f','Mathf.Abs(actor.z-ShaftZ)>1.606f'),
        ('float side=-1.234f*eased;', 'float side=-ShutterTravel*eased;'),
        ('size.x=2.432f*scale;','size.x=ShutterWidth*scale;'),
        ('gate=Glide(gateFraction);','gate=GatePosition(gateFraction);'),
        ('if(gateFraction!=gateTarget)\n        {\n'
         '            float u=Mathf.MoveTowards(gateFraction,gateTarget,dt/(gateTarget>.5f?4.2f:4f));\n'
         '            bool obstructed=u<gateFraction && Mathf.Abs(actor.z-GateZ)<.872f && Mathf.Abs(actor.x-HubX)<2.616f &&\n'
         '                actor.y+actorHeight+.121f>Lower+Glide(u)*3.956f;\n'
         '            if(!obstructed){gateFraction=u;changed=true;}\n        }',
         'if(gateFraction!=gateTarget && TurnRack(dt))changed=true;'),
        # Preserve the control lever's authored half turn on the room wall.
        ('rig[R_Latch].localRotation=Quaternion.AngleAxis(-latch*RadToDeg,Vector3.right);', 'rig[R_Latch].localRotation=Quaternion.AngleAxis(180f,Vector3.up)*Quaternion.AngleAxis(-latch*RadToDeg,Vector3.right);'),
        # These pins also define the authored geometry. Leave them intact
        # for assembly but never let them compete for E on the desktop.
        ('if(markKey[i]=="remote")continue;',
         'if(markKey[i]=="remote" || RetiredSwitch(markKey[i]))continue;'),
        ('if(focus=="")return false;', 'if(focus=="" || RetiredSwitch(focus))return false;'),
        ('else if(focus=="gate" || focus=="watch"){if(gateTarget==gateFraction)gateTarget=1f-gateTarget;}\n        ', ''),
        ('if(focus=="remote" || focus=="exchange")\n        {','if(focus=="remote")\n        {'),
        ('else if((focus=="remote" || focus=="exchange") && !busy)','else if(focus=="remote" && !busy)'),
        ('if(!pinched)prompt=Cue();','if(!pinched)prompt=DisplayCue();'),
        ('if(!pinched && selected>=0)prompt=Cue();','if(!pinched && selected>=0)prompt=DisplayCue();'),
        # The input pass follows movement. Report the new target immediately
        # without advancing physics again or picking another switch.
        ('{menuRequested=true;}', '{menuRequested=true;}\n        if(!pinched)prompt=DisplayCue();'),
        # Compare local poses before writing Unity transforms or resizing
        # colliders. Height and leaf motion can change independently.
        ('float eased=Glide(k);',
         'if(shownShutter[i]==k)return;\n        shownShutter[i]=k;\n        float eased=Glide(k);'),
        ('        SetY(rig[R_Cage],liftHeight);\n',''),
        ('SetShutter(2,cabDoor);','SetShutter(2,cabDoor);\n        if(shownHeight==liftHeight)return;\n        shownHeight=liftHeight;\n        SetY(rig[R_Cage],liftHeight);'),
        ('rig[R_Safe].localRotation=', 'if(shownSafe!=safe)rig[R_Safe].localRotation='),
        ('rig[R_AidWest].localRotation=', 'if(shownAid!=aid)rig[R_AidWest].localRotation='),
        ('rig[R_AidEast].localRotation=', 'if(shownAid!=aid)rig[R_AidEast].localRotation='),
        ('SetY(rig[R_Portcullis],Lower+gate*3.956f);',
         'if(shownGate!=gate)SetY(rig[R_Portcullis],Lower+gate*GateStroke);\n        shownSafe=safe;shownAid=aid;shownGate=gate;'),
        # Emit the hold once, keep testing the interlock, publish any travel
        # including a short release followed by another hold in the same step.
        ('if(busy || driveDirty)RefreshDrive(false);','if(driveDirty)RefreshDrive(false);'),
        ('        driveDirty=true;\n        float end=', '        float end='),
        ('if(!Advance(next)){pinched=true;motionSpeed=0;return;}',
         'if(!Advance(next)){if(!pinched)driveDirty=true;pinched=true;motionSpeed=0;return;}\n            driveDirty=true;'),
    ):
        if code.count(source)!=1:raise ValueError('Changed desktop machinery anchor: '+source)
        code=code.replace(source,replacement)
    for begin,until in (('        if(key=="gate" || key=="watch")\n','        if(key=="sluice")'),
                        ('        if(focus=="gate" || focus=="watch")\n','        if(focus=="sluice")')):
        code=code[:code.index(begin)]+code[code.index(until,code.index(begin)):]
    return code
def render():
    import runpy
    sections=['Core','Actions','Doors','Transfer','Transmission','Desktop']
    code='\n\n'.join(read(name) for name in sections)+'\n}\n'
    code=code.replace('@imports@','').replace('@controller@','public sealed class WIMachinery : MonoBehaviour')
    code=code.replace('@rig@',fields('R_',RIG)).replace('@paint@',fields('M_',PAINT))
    code=code.replace('@desktop@','    public static WIMachinery Current;\n    void Awake(){Current=this;}\n    void OnDestroy(){if(Current==this)Current=null;}')
    code=code.replace('@doorPanel@','menuRequested=true;')
    code=runpy.run_path(str(TOOLS/'OrreryPlan.py'))['convert'](desktop_controls(code))
    if '@' in code:raise ValueError('Unresolved template in controller')
    return code

if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('--write',action='store_true',help='Replace WIMachinery.cs after changing the templates')
    args=parser.parse_args()
    code=render()
    target=ASSETS/'Runtime/WIMachinery.cs'
    if args.write:save(target,code)
    if target.read_text(encoding='utf-8-sig')!=code:
        raise SystemExit('Generated WIMachinery.cs differs. Review changes before passing --write.')
    print('WIMachinery.cs OK')
