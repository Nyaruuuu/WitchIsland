"""Windows closed magazine, survey x east, y up, z south. One court + 13 on the loop.
The slot map is the initial inventory, never a table of assigned destinations.
This file also expands the PC drive only. The common authored machine is intact."""
from pathlib import Path
from math import sin,cos,pi,radians,sqrt,hypot
HERE=Path(__file__).resolve().parent
CENTRE=(41.94,0.,-8.99)
U=.130*pi
R=9.36
PITCH=28*U
LENGTH=13*PITCH
FRONT=-3.32
N=FRONT+R
A=N+7*U
B=A+sqrt(3)*R
S=B+19*U
DECK=-21.97
TABLE=22.52
SWING=4.875
NEAR=TABLE-SWING
FAR=TABLE+SWING
# Keys in positive survey order. The normal resting interchange after any
# completed operation contains the previous exhibit, in the seat just vacated.
INVENTORY=(2,7,5,10,3,9,8,13,6,4,11,1,12)

def track(metres):
    """Contact line, unwrapped tangent and curvature. Straight and curved
    sections meet tangentially. Every wheel and mating run shares one pitch."""
    t=(metres/U)%364
    side=1
    if t>182:side=-1;t=364-t
    if t<=36:
        a=t*pi/72;x=R*sin(a);z=N-R*cos(a);k=1/R
    elif t<=43:
        x=R;z=N+(t-36)*U;a=pi/2;k=0
    elif t<=67:
        b=(t-43)*pi/72;x=2*R-R*cos(b);z=A+R*sin(b);a=pi/2-b;k=-1/R
    elif t<=91:
        b=(91-t)*pi/72;x=R+R*cos(b);z=B-R*sin(b);a=pi/2-b;k=1/R
    elif t<=110:
        x=2*R;z=B+(t-91)*U;a=pi/2;k=0
    else:
        b=(t-110)*pi/144;x=2*R*cos(b);z=S+2*R*sin(b);a=pi/2+b;k=.5/R
    return x*side,z,a if side==1 else 2*pi-a,k

def plan(dockets):
    assert sorted(INVENTORY)==list(range(1,len(dockets))) and len(dockets)==14
    rows=[]
    for k,d in enumerate(dockets):
        j=INVENTORY.index(k) if k else -1
        x,z,a,_=track(j*PITCH)
        home=[CENTRE[0]+x,DECK,CENTRE[2]+z] if j>=0 else list(CENTRE)
        rows.append(dict(d,home=home,turn=pi-a if k else -pi/4,bay=j))
    return rows

def timetable(first,last,rows):
    """Fresh fixture or reference deck. A live run can start in any permutation."""
    if first==last:return 0.,0
    seat=rows[last or first]['bay']
    shift=min(seat,13-seat)*PITCH
    def leg(d,v,h=.49):
        if d<.001:return 0.
        t=d/v
        return h+t+max(.60,min(1.48,.247*t))
    return (leg(shift,3.16,.94)+2*(leg(FAR-FRONT,3.32)+leg(-DECK,4.25,.44)+
            leg(-DECK,2.45,.76)+leg(NEAR,3.32))+leg(pi*SWING,2.12,1.16),9+int(seat!=0))

def convert(code):
    """Replace the desktop transport span, leaving common contact geometry,
    aperture, player signals, elevator, gate and other targets undisturbed."""
    def splice(start,end,value):
        nonlocal code
        a=code.index(start);b=code.index(end,a)
        code=code[:a]+value+code[b:]
    def one(src,dst):
        nonlocal code
        if code.count(src)!=1:raise ValueError('Changed controller anchor '+src)
        code=code.replace(src,dst)
    one('lastExtension=-999f, lastTrain=-999f, previousGate','lastExtension=-999f, previousGate')
    one('    private int priorRolling=-1;','')
    one('    private Vector3 lowerDock=new Vector3(41.94f,-40.15f,-8.99f);','')
    one('        for(int i=0;i<14;i++)orientation[i]=i==0?Face:parkedTurn[i];','        ResetCircuit(currentPlatform);')
    body=(HERE/'Circuit.in').read_text(encoding='utf-8-sig')
    splice('    // One physical carrier','    float CapDistance(',body+'\n')
    one('    bool Advance(float t)','    bool Advance(float t,bool probe=false)')
    one('        float x=TravelRatio(Mathf.Clamp01((t-started[j])/length[j]),ramp[j]);',r'''        float elapsed=t-started[j],left=started[j]+length[j]-t;
        float x=TravelRatio((elapsed-take[j])/(length[j]-take[j]-seat[j]),ramp[j]);
        if(kind[j]==Loop || kind[j]==Rotary)
            return AdvanceGroup(j,t,x,elapsed,left,probe);''')
    one('        if(!empty)\n        {\n            beds[key].localPosition=Mirror(dest);',r'''        if(probe)return true;
        if(!empty)
        {
            beds[key].localPosition=Mirror(dest);''')
    # A tall load at rest is below the closed blades. Open over its first
    # 0.73 m of hoist rise, not in a discontinuous jump at load transfer.
    one('    bool IrisClosing(float top)',r'''    float OpeningAt(float top,float deck)
    {
        return 4.318f*Mathf.Min(Smooth(-12.29f,-7.216f,top),Smooth(-21.97f,-21.24f,deck));
    }
    bool IrisClosing(float top,float deck)''')
    one('float next=Smooth(-12.29f,-7.216f,top)*4.318f;','float next=OpeningAt(top,deck);')
    one('IrisClosing(top))','IrisClosing(top,dest.y))')
    one('iris=4.318f*Smooth(-12.29f,-7.216f,top);','iris=OpeningAt(top,dest.y);')
    one('        float end=Mathf.Min(motionT+dt,motionDuration);',r'''        // Probe the denied pose before trying a shorter sub-step.
        if(pinched && !Advance(rejectedAt,true))return;
        float end=Mathf.Min(motionT+dt,motionDuration);''')
    one('            if(!Advance(next)){if(!pinched)driveDirty=true;pinched=true;motionSpeed=0;return;}',
        '            if(!Advance(next)){rejectedAt=next;if(!pinched)driveDirty=true;pinched=true;motionSpeed=0;return;}')
    one('        if(!empty && destination[j]==hub && t>=started[j]+length[j]-.000001f)currentPlatform=key;', '')
    one('            if(end<stop)break;',r'''            if(end<stop)break;
            // One completion decision. Never compare a separately rounded
            // time against a second sum after a long, low-speed lift.
            if(kind[motionIndex]==Loop){
                for(int k=0;k<14;k++)if(k!=retiring)pocket[k]=(pocket[k]+advance+13)%13;
            }
            if(kind[motionIndex]==Wind&&id[motionIndex]==targetPlatform)
                currentPlatform=targetPlatform;''')
    one('        movePhase=x;',r'''        if(kind[j]==Draw)drawLength[Draw]=phaseStart+(dest.z-origin[j].z);
        SetLoad(j,elapsed,left);
        movePhase=x;''')
    one('            moveDirection=0;',r'''            moveDirection=0;
            pocket[retiring]=0;
            pocket[targetPlatform]=-1;
            branch=-1;travelLoad=takeUp=setDown=0;''')
    splice('    // A single extension drives', '    void Pose(', '')
    splice('    void PumpStation(', '    void RefreshDrive(', '')
    one('        float extension=hoistHeight-(lowerDock.y-Sill);','        float extension=hoistHeight+41.83f;')
    one('lowerDock.y-Sill-.898f','-41.83f-.898f')
    splice('            PumpStation(0,extension);', '        DriveGate();',r'''        }
        driveMetres=drawLength[Loop]+drawLength[Draw]+drawLength[Rotary];
        SetTransmission?.Invoke(this);
''')
    one('        Material main=paint[M_machinery], depot=paint[M_arsenal];','        Material main=paint[M_machinery];')
    splice('        depot.SetFloat("_WI_hoist_y"', '        paint[M_crucible]', '')
    splice('        int reserve=Standby(station);','        rig[R_Hoist].localPosition=Mirror(landing-', '        ResetCircuit(station);\n')
    one('if(Has("passing") && Choose(', 'if((Has("passing")||Has("settled")) && Choose(')
    one('The survey advances a real itinerary to 50.5% without contact', 'The survey advances a real itinerary without contact')
    one('TickExchange(.505f*motionDuration);', 'TickExchange((Has("settled")?1f:.505f)*motionDuration);')
    return code.replace('or a passing truck','or a moving cassette')
