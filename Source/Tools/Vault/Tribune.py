"""Single feed, exchange bridge and drives. Positions are in the same
survey as Circuit.in. Angles are signed in shaft coordinates, metres
are accepted displacements. No free-running clock."""
from Sanctum import *
PULL=(TABLE*2-FRONT)/120.
SWEEP=-1./SWING
WEST,EAST=-1,1
REDUCER=30.97
AXLE=36.716
LOWER=-17.31
OUTER=20.96
FLANK=9.38

def runway(d):
    g=d.model('ChainRace',zone=8)
    q=d.model('WalkingPlates',zone=8)
    for j in range(12,352):
        x,z,a,_=track(j*U)
        # Rigid short shoes. A single vertex stream carries the pitch
        # address. It slides along the exact arc, not across a chord.
        q.link=j
        with q.at((x,F,z),yaw(a)):
            q.box((0,.013,0),(U*.77,.014,.481),'59524b8')
            q.box((0,.021,0),(U*.54,.006,.327),'81644f9' )
            q.box((U*.461,.013,0),(.093,.017,.274),'8880798')
        for w in (0,1.66,-1.66):
            def tangent(k,off):
                X0,Z0,ang,_=track(k*U)
                return (X0-sin(ang)*off,F,Z0+cos(ang)*off)
            def strip(v,h,c):
                pts=[tangent(j,w-v),tangent(j,w+v),tangent(j+1,w+v),tangent(j+1,w-v)]
                g.panel([move(p,Y,h)for p in pts],c,normal=Y)
            if not w:
                strip(.476,.003,BLACK)
                strip(.278,.006,INK)
                for s in (-1,1):
                    g.beam(move(tangent(j,s*.364),Y,.011),move(tangent(j+1,s*.364),Y,.011),.113,.014,LEAD)
            elif j>14 and j<349:
                strip(.211,.003,SLAG)
                strip(.144,.009,LEAD)
                strip(.084,.012,STEEL)
                if j%3==0:
                    with g.at((x,F,z),yaw(a)):
                        g.box((0,.012,w),(.117,.009,.683),TARNISH)
    # The front transfer head passes below the two jaws of the pull. The
    # interrupted section is covered, leaving the cap free to rise.
    for s in (-1,1):
        with g.at((0,F,0),UP):
            for a,b,c,h in ((4.206,4.91,SLAG,.008),(4.247,4.339,STEEL,.017),(4.687,4.821,TARNISH,.015)):
                g.sector(0 if s>0 else pi*.5,pi*.5 if s>0 else pi,a,b,0,h,c,22)
        for j in range(11,15):
            x,z,a,_=track(j*U)
            with g.at((s*x,F,z),yaw(s*a)):
                # Chairs end below the sliding shoes. Avoid flush faces during indexing.
                g.box((0,.005,0),(.377,.009,.997),SLAG)
                g.box((0,.011,0),(.094,.004,.784),IRON)
    for s in [-1,1]:
        g.box((s*1.66,F+.004,8.85),(.44,.008,9.64),SLAG)
        g.box((s*1.66,F+.011,8.85),(.239,.014,9.64),STEEL)
        g.box((s*.413,F+.005,8.67),(.13,.012,8.965),BRONZE)
    g.box((0,F+.005,8.696),(.746,.009,8.96),INK)
    for z in (4.38,12.978):
        g.box((0,F+.015,z),(.91,.017,.532),IRON)
    pull(d,'Haul',4.39,21,'',1,8)
    # Near-side reduction for the endless draw beneath its covered nose.
    c=wheel(d,'Winch',(0,-26.667,9.72),axis(X),40,PULL/pi,6,.674,1,1/(40*PULL/tau))
    subdrive=driven(d,'WinchPinion',c,-pi*.5,20,5,.482)
    g=d.model('DrawBearing')
    for item in (c,subdrive):
        x,y,z=item[5]
        pipe(g,(-4.15,y,z),(4.15,y,z),.297,IRON,16)
        for s in (-1,1):
            with g.at((0,0,z),axis(scl(X,s))):
                bearing(g,(0,y,3.285),.579,PIT,.77)
            d.body('Pull pier',(s*3.285,(PIT+y)*.5,z),(1.17,y-PIT+.4,1.84))
    for s in (-1,1):
        pipe(g,(s*.488,c[5][1],9.72-2.468),(s*.488,F-.241,9.72-2.468),.171,BRONZE)
        for x in (-.94,.94):g.box((s*5.626+x,-24.732,10.453),(.104,.938,.104),IRON)
        tube(g,(s*5.626,-25.204,10.453),2.27,1.634,PEARL,9.501,DOWN)
def pull(d,name,start,count,parent,drive,zone):
    g=d.shape(name)
    for j in range(count):
        z=j*PULL
        g.box((0,.013,z),(.529,.011,PULL*.837),IRON)
        g.box((0,.019,z),(.339,.006,PULL*.59),TARNISH)
        g.box((0,.014,z+.187),(.361,.016,.083),STEEL)
    d.put(name,(0,-start,0)if parent else (0,F,start),DOWN if parent else I,name=name,zone=zone,parent=parent,drive=drive,slide=1.,pitch=PULL)

def bridge(g):
    # Local XY is the work surface. U channels and two exchange seats,
    # split longitudinally for the shared pull. Bearings extend below.
    g.ring((0,0,-.175),0,BEAM,.367,LEAD,112)
    g.ring((0,0,-.198),BEAM-.283,BEAM+.003,.409,SLAG,112)
    g.ring((0,0,.002),BEAM-.362,BEAM-.25,.023,STEEL,112)
    g.ring((0,0,-.503),7.731,9.063,.461,TARNISH,104)
    g.ring((0,0,-.816),7.986,8.851,.482,IRON,104)
    for j in range(12):
        with g.at(O,rz(j*tau/12)):
            g.box((7.986,0,-1.047),(1.09,.766,.619),IRON)
            g.box((7.824,0,-1.451),(.63,.57,.304),BRONZE)
    studs(g,BEAM-.196,.079,.014,.012,64)
    for s in (-1,1):
        g.ring((0,s*SWING,.011),3.621,3.895,.009,SLAG,64)
        g.ring((0,s*SWING,.015),3.827,3.861,.006,BRONZE,64)
        for j in range(20):
            with g.at((0,s*SWING,0),rz(tau*j/20)):
                g.box((3.353,0,.013),(.391,.455,.007),SLAG)
                g.box((3.353,0,.017),(.263,.28,.006),LEAD)
                g.ring((3.374,0,.02),0,.073,.004,IRON,6)
                if j%2==0:
                    g.box((2.964,0,.011),(.347,.102,.007),TARNISH)
        g.box((s*1.66,0,.013),(.441,17.845,.009),BLACK)
        g.box((s*1.66,0,.018),(.238,17.796,.008),STEEL)
        g.box((s*.413,0,.017),(.13,17.926,.009),BRONZE)
        g.box((0,s*8.958,.018),(.99,.61,.013),LEAD)
        g.box((s*2.35,0,-1.043),(.659,16.421,1.849),TARNISH)
        g.box((s*2.35,0,-1.953),(1.01,16.446,.317),IRON)
        for j in range(7):
            x=2.863+j*.842
            h=2*sqrt((BEAM-.52)**2-x*x)
            g.box((s*x,0,.011),(.021,h,.006),SLAG)
    g.box((0,0,.011),(.724,17.932,.007),INK)
    for y in (-6.68,-4.874,-2.155,0,2.155,4.874,6.68):
        crossbar(g,(-sqrt(7.788**2-y*y),y,-1.15),(sqrt(7.788**2-y*y),y,-1.15),.73,.94,SLAG,up=Z,recess=False)
    for r,z,w,c in [(2.543,-1.445,1.558,IRON),(2.051,-2.642,1.229,TARNISH),(1.733,-4.522,3.499,STEEL)]:
        g.ring((0,0,z),0,r,w,c,48)
def raised_reduction(d,g,spur,s):
    # The two exposed vertical reductions drive opposite points of the
    # turntable rim. The vertical bevel shaft enters the same mating spur.
    x,y,z=spur[5];m=.156
    u=s*11.959
    centre=-14.81;low=centre-46*m
    view=axis(scl(X,s))
    top=wheel(d,'Capstan_'+str(s),(u,centre,z),view,72,m,7,.733,2,-s*spur[4]*20/72,.131*s,'iron',8)
    pin=driven(d,'Takeup_'+str(s),top,-pi/2,20,5,.673,'gunmetal')
    assert abs(pin[4]-s*spur[4])<.0001 and abs(pin[5][1]-low)<.0001
    shaft(d,'Arbor_'+str(s),top,-1.577,1.689,.39)
    shaft(d,'Corner box shaft_'+str(s),pin,-1.187,1.136,.237)
    pipe(g,(x,y,z),(x,low,z),.31,STEEL,16)
    oilbox(g,(x,low,z),1.016,1.16,1.086,axis(N))
    with g.at((u,0,z),view):
        bearing(g,(0,centre,1.2),.918,PIT,.709)
        g.ring((0,low,1.04),.27,.583,.569,IRON,16)
        g.box((0,low,1.51),(1.842,.381,.337),LEAD)
        # An independent brake jaw on the outer face with two oil lines.
        for i in [-1,1]:
            x0=1.746*i
            pipe(g,(x0,centre-3.3,1.03),(x0,centre+3.731,1.03),.102,BRONZE)
            g.box((x0,centre+3.711,.917),(.548,.885,.823),TARNISH)
            g.box((x0,centre-3.317,.896),(.607,1.114,.842),IRON)
            g.beam((x0,centre+3.75,1.),(i*.248,centre+.21,1.26),.389,.352,IRON)
            g.beam((x0,centre-3.34,1.),(i*.297,centre-.317,1.21),.438,.428,IRON)
        g.box((0,centre-3.412,1.33),(3.615,.306,.339),TARNISH)
    d.body('Reduction cheek',(u+s*1.22,(PIT+centre)*.5,z),(.851,centre-PIT+1.11,3.21))
    # Contacts follow the rim and housing; no invisible slab between the
    # floor and the head. The gear planes themselves have a thin guard.
    for a in (top,pin):
        x0,y0,z0=a[5];w=a[1]*m*.5
        for j in range(18):
            beta=(j+.5)*tau/18
            base=plus(a[5],tr(view,xy(beta,w-.146)))
            d.body('Cast tyre',base,(.557,.359*w,.733),mult(view,rz(beta)))
        d.body('Reduction hub',a[5],(2.404,1.827,1.717))
    g.box((x,PIT+6.431,z),(.436,1.153,.811),TARNISH)
    for q in (-1,1):
        pipe(g,(x+.273*s,low,z+q*.332),(x+.273*s,y,z+q*.332),.084,TARNISH)

def table(d):
    g=d.model('Crossbeam',(0,F,TABLE),UP,drive=2,rate=SWEEP,zone=8)
    bridge(g)
    pull(d,'DrawBridge',-8.795,43,'T',5,8)
    a=wheel(d,'BullRing',(0,F-1.329,TABLE),UP,150,.13,12,.728,2,SWEEP,0.,'ring')
    g=d.model('ExchangeBed')
    with g.at((0,PIT,TABLE),UP):
        for z,r,h,c in [(1.312,3.772,2.624,SCHIST),(3.134,3.296,1.77,IRON),(5.063,2.506,3.341,SLAG),
                         (6.391,2.844,.527,BRONZE),(6.963,2.359,.722,STEEL)]:
            g.ring((0,0,z),0,r,h,c,56)
        studs(g,2.606,.128,6.703,.195,24)
    for s in (-1,1):
        b=driven(d,'Traverse_'+str(s),a,-.381 if s>0 else pi+.381,24,6,.682)
        x,y,z=b[5]
        raised_reduction(d,g,b,s)
        # Lower compound reduction, keyed to the very same pinion.
        c=wheel(d,'Foot_'+str(s),(x,-29.503,z),UP,18,.154,5,.568,2,b[4])
        r=driven(d,'Servo_'+str(s),c,-pi*.5,42,6,.704,'iron')
        for item in (b,r):
            x,y,z=item[5]
            with g.at((x,PIT,z),UP):
                for height,rad,c in ((1.733,1.198,SLAG),(3.516,.89,IRON),(5.891,.597,TARNISH)):
                    g.ring((0,0,height*.5),0,rad,height,c,18)
                g.ring((0,0,(y-PIT)*.5),0,.317,y-PIT,STEEL,16)
                if item==b:
                    for yi in (-26.122,-28.319):
                        g.ring((0,0,yi-PIT),0,.534,.613,IRON,16)
                        g.ring((0,0,yi-PIT),0,.611,.264,BRONZE,16)
            d.body('Traversing stock',(x,(PIT+y)*.5,z),(1.52,y-PIT+.35,1.52))
        for z in (18.83,25.738):
            stanchion(g,(s*5.462,PIT,z),1.437,.912,8.092)
            d.body('Bridge frame',(s*5.462,PIT+4,z),(1.516,8.076,1.289))
            crossbar(g,(s*1.158,-30.386,TABLE),(s*5.421,-29.726,z),.476,.87)
            tube(g,(s*5.459,-31.02,z+.477),1.89,1.73,WARM,9.804)
        # A single pair hangs from the rear return beyond the rotating bridge.
        x=s*13.792;z=33.271
        for offset in [-.962,.962]:
            g.box((x,F-.826,z+offset),(.21,.716,.186),STEEL)
        tube(g,(x-s*.108,F-1.023,z),2.601,2.18,TUBE,10.53,axis(scl(X,-s)))
    # Tangential curbs around the stationary pedestal only.
    for j in range(16):
        beta=(j+.5)*tau/16
        d.body('Pivot',plus((0,0,TABLE),polar(beta,2.747,PIT+3.507)),(1.465,7.14,1.22),inward(beta))
    d.body('Core bearing',(0,PIT+3.39,TABLE),(4.585,6.78,4.575))
def shaft(d,name,gear,start,end,r,c=STEEL):
    p=gear[5];B0=gear[6]
    g=d.model(name,p,B0,drive=gear[7],rate=gear[4],phase=gear[3],zone=gear[8])
    g.ring((0,0,(start+end)*.5),0,r,end-start,c,20)
    for s,k in [(start,1),(end,-1)]:
        g.ring((0,0,s+k*r*.713),0,1.278*r,r*.642,IRON,24)
        g.ring((0,0,s+k*r*.396),0,1.331*r,r*.148,BRONZE,24)
        g.ring((0,0,s),0,r*.847,r*.56,SLAG,8,face=IRON)
        studs(g,r*.702,.091*r,s-k*.285*r,r*.146,6)
    g.box((r,0,(start+end)*.5),(.067*r,.156*r,end-start),LEAD)
def oilbox(g,p,w,h,b,orient=I):
    with g.at(p,orient):
        g.box(O,(w,h,b),SLAG)
        cover(g,(0,0,b*.5),w*.89,h*.873,TARNISH,.179)
        g.ring((0,0,b*.5+.177),0,min(w,h)*.28,.191,IRON,24)
        g.ring((0,0,b*.5+.287),0,min(w,h)*.176,.117,BRONZE,12)
        for s in (-1,1):g.box((0,h*.413*s,0),(w*1.076,.119,b+.158),LEAD)
def head(d):
    g=d.model('Headstocks')
    # One chain pitch per input tooth while indexing. After that, the
    # clutches isolate the parked chain. The same axle runs the pumps.
    primary=wheel(d,'Mainshaft',(0,LOWER,AXLE),I,72,.26,8,1.106,6,1./4.68,radians(17),'gunmetal')
    shaft(d,'Equaliser',primary,-4.646,5.304,.711)
    for s in (-1,1):
        z=AXLE+(-3.208 if s<0 else 3.733)
        with g.at((0,0,z),axis(scl(Z,s))):
            bearing(g,(0,LOWER,0),1.654,PIT,1.668)
            plate(g,(0,-24.856,.832),2.585,2.477,.282,SLAG)
            meter(g,(0,-24.856,1.126),.807,2.16)
            pipe(g,(0,-26.177,.955),(0,-35.42,.955),.127,BRONZE)
            tube(g,(0,-23.839,1.117),2.01,1.924,WARM,11.76)
        # Tapered contacts on the supporting piers, split below the bearing.
        for side in (-1,1):
            d.body('Main bearing leg',(side*1.876,-27.26,z),(1.936,18.54,1.641))
        d.body('Bearing cap',(0,LOWER,z),(3.712,3.042,1.681))
        theta=-acos(9.36/(.13*92))
        idler=driven(d,'Idler_'+str(s),primary,theta if s>0 else pi-theta,20,5,1.022,'iron')
        x,y,_=idler[5]
        shaft(d,'Cross spindle '+str(s),idler,REDUCER-AXLE,2.505,.444)
        oilbox(g,(x,y,REDUCER),1.85,2.013,1.91,axis(N))
        with g.at((x,0,AXLE+1.859)):
            bearing(g,(0,y,0),.879,PIT,.871)
        d.body('Idler foot',(x,(y+PIT)*.5,AXLE+1.859),(2.002,y-PIT+.53,.964))
        # Twin wet clutch housings and pump returns. The magazine
        # drive is the output beneath the casing. The pressure mains join
        # the transverse feeds under the floor, passing outside the rim.
        g.box((x+s*1.368,y,REDUCER),(1.036,1.243,1.524),TARNISH)
        oilbox(g,(x+s*2.343,y,REDUCER),1.344,1.94,1.632,axis(N))
        for j in (-1,1):
            xh=s*(13.143+j*.498)
            yp=-27.249-(j+1)*.32
            z0=FLANK+1.37+j*.423
            pipe(g,(x+s*2.55,y+j*.269,REDUCER),(xh,y+j*.269,REDUCER),.185,STEEL,12)
            pipe(g,(xh,y+j*.269,REDUCER),(xh,yp,REDUCER),.191,TARNISH,12)
            pipe(g,(xh,yp,REDUCER),(xh,yp,z0),.182,BRONZE if j==1 else LEAD,12)
            bottom=(-30.515 if s>0 else -29.431)-1.29-(j+1)*.49
            pipe(g,(xh,yp,z0),(xh,bottom,z0),.187,TARNISH,12)
            for a in (y+j*.269,yp):
                g.box((xh,a,REDUCER),(.617,.682,.678),IRON)
        shaftY=-27.79
        k=wheel(d,'Bevel_'+str(s),(x,shaftY,REDUCER),UP,20,.13,5,.74,0,1./1.30)
        c=driven(d,'Magazine_'+str(s),k,0 if s>0 else pi,62,7,.825,'iron')
        for i,e in enumerate((k,c)):
            x,_,z=e[5]
            shaft(d,'Chain return '+str(s)+' '+str(i),e,PIT-shaftY+.734,y-shaftY if i==0 else 2.469,.38 if i==0 else .536)
            with g.at((x,PIT,z),UP):
                g.ring((0,0,1.233),0,1.311,2.466,IRON,24)
                g.ring((0,0,2.405),0,1.127,.797,STEEL,24)
                g.ring((0,0,4.706),0,.684,4.524,SLAG,24)
                for n in [3.386,6.293]:
                    g.ring((0,0,n),0,.788,.327,TARNISH,24)
            d.body('Rim shaft',(x,PIT+4.38,z),(1.488,8.78,1.487))
        # Guide cage and covered chain rise at the common tangent.
        g.box((s*18.71,F-2.119,REDUCER),(1.528,3.974,3.125),SLAG)
        for f in (-1,1):
            g.box((s*18.718,F-2.116,REDUCER+f*1.581),(1.64,4.019,.223),IRON)
        for x in (s*6.158,s*9.564):
            z=AXLE+3.571
            # The light ladder hangs from the cross truss and terminates on a foot.
            g.box((x,-20.599,z),(.193,31.606,.192),TARNISH)
            g.box((x,-5.087,AXLE+3.859),(.305,.574,.771),LEAD)
            g.box((x,-36.209,z),(.42,.482,.44),IRON)
            if abs(x)<7.:tube(g,(x,-16.569,z-.099),4.02,3.241,PEARL,16.9,mult(axis(N),rz(pi*.5)),True)
    # One lighter reduction is above the main hub, at the service side.
    high=driven(d,'Governor',primary,radians(144),24,6,.986,'iron')
    x,y,z=high[5]
    shaft(d,'Brake barrel',high,-1.765,2.292,.495)
    oilbox(g,(x,y,z+1.994),2.251,2.427,1.754)
    for x1 in (x-.809,x+.809):
        g.box((x1,y+.79,z+2.091),(.36,4.591,.66),LEAD)
        crossbar(g,(x1,y,z+2.224),(x1,-5.621,z+3.715),.304,.393,IRON)
    # A separate, keyed take-off on the near end drives the brake drum.
    # Its axis is socketed into the forward trestle rather than a wall.
    c=wheel(d,'Backstop',(0,LOWER,AXLE-1.861),I,40,.16,6,.568,6,primary[4],.011,'iron')
    b=driven(d,'BrakeDrum',c,-.416,30,6,.524)
    x,y,z=b[5]
    shaft(d,'Brake spindle',b,-2.53,.817,.36)
    with g.at((x,0,z-1.71),axis(N)):
        bearing(g,(0,y,0),.831,PIT,1.06)
        oilbox(g,(0,y-4.796,0),1.761,1.817,1.428)
        for h in (-1,1):
            pipe(g,(h*.694,y-.886,.439),(h*.694,y-4.167,.439),.097,BRONZE)
    d.body('Brake pedestal',(x,(y+PIT)*.5,z-1.71),(2.025,y-PIT+1.12,1.197))
    # Oil headers and access at the foundation, not bridges across the view.
    for s in (-1,1):
        x=s*4.452
        for v in [-1.0,.0,.88]:
            pipe(g,(x+v,-35.79,AXLE+2.284),(x+v,-28.91,AXLE+2.284),.287,TARNISH,12)
        pipe(g,(x-1.37,-28.79,AXLE+2.284),(x+1.28,-28.79,AXLE+2.284),.394,IRON,12)
        d.body('Oil distribution',(x,-32.742,AXLE+2.284),(2.54,7.32,.829))
        tube(g,(s*6.451,-33.238,AXLE-1.976),2.281,1.824,TUBE,10.953,axis(N))
        crossbar(g,(s*6.451,PIT,AXLE-1.754),(s*6.451,-33.038,AXLE-1.754),.299,.438,IRON)

def flanks(d):
    g=d.model('ClutchHouses',zone=8)
    for s in (-1,1):
        x=s*OUTER;key=3 if s>0 else 1
        # Clutched flywheels on independent winding / draw inputs.
        a=wheel(d,'EastDrum' if s>0 else 'WestDrum',(x,-13.824,FLANK),I,56,.24,7,.935,key,s/4.389,.125*s,'iron',8)
        shaft(d,'Drive axle '+str(s),a,-1.745,2.691,.642)
        with g.at((0,0,FLANK+1.933)):
            bearing(g,(x,-13.824,0),1.311,F,1.22)
        d.body('Shoulder bearing',(x,-18.76,FLANK+1.933),(3.89,9.945,1.39))
        theta=-acos((26.079-OUTER)/8.88)
        b=driven(d,'Clutch_'+str(s),a,theta if s>0 else pi-theta,18,4,.831,'gunmetal')
        x0,y,z=b[5]
        shaft(d,'Lower horn '+str(s),b,-1.366,1.391,.337)
        oilbox(g,(x0,y,z+1.372),1.667,1.947,1.164)
        g.box((x0,F+1.15,z+1.381),(1.54,2.44,1.043),SLAG)
        d.body('Heel of reduction',(x0,F+1.671,z+1.367),(1.855,3.54,1.21))
        # Bound the lower quadrant only; no invisible full-height wall.
        for unit,n,m in ((a,56,.24),(b,18,.24)):
            x1,y1,z1=unit[5]
            r=.5*m*n+.88*m
            for j in range(16):
                a0=(j+.5)*tau/16
                if y1+sin(a0)*r> -15.38:continue
                d.body('Flywheel rim',(x1+cos(a0)*(r-.218),y1+sin(a0)*(r-.218),z1),(.636,.388*r,1.012),rz(a0))
            d.body('Flywheel hub',(x1,y1,z1),(1.68,1.68,1.533))
        # Driven halfshafts meet the draw winch and the thrust collar.
        h=-30.515 if s>0 else -29.431
        t=wheel(d,'Undershaft_'+str(s),(x0,h,z+1.37),UP,20,.19,5,.768,key,b[4])
        k=driven(d,'Undercounter_'+str(s),t,pi if s>0 else 0,44,6,.883,'iron')
        shaft(d,'Take off '+str(s),t,PIT-h+.47,y-h,.436)
        for c in (t,k):
            q,_,u=c[5]
            stanchion(g,(q,PIT,u),1.51,1.369,h-.841-PIT)
            d.body('Lower stock',(q,(h+PIT)*.5,u),(1.672,h-PIT,1.552))
        q,_,u=k[5]
        oilbox(g,(q,h-1.748,u),2.256,1.76,1.912)
        pipe(g,(q,h,u),(q,h-2.771,u),.436,STEEL,12)
        for j in range(3):
            y0=h-1.29-j*.49;z0=u+(j-1)*.423
            dest=4.66 if s>0 else -3.711
            pipe(g,(q,y0,z0),(dest,y0,z0),.214,BRONZE if j==1 else IRON,12)
            if s>0:
                bend(g,(4.66,y0,z0),(4.14,y0,z0),(4.14,y0,z0-.52),.214,IRON)
                pipe(g,(4.14,y0,z0-.52),(4.14,y0,1.14),.214,IRON,12)
        # A rim in light, clear of the moving wheel.
        for q in (-1,1):g.box((x+q*1.772,-4.473,FLANK+2.885),(.202,2.14,.202),STEEL)
        crossbar(g,(x-1.88,-5.44,FLANK+2.885),(x+1.88,-5.44,FLANK+2.885),.44,.69,IRON)
        tube(g,(x,-5.788,FLANK+2.885),3.28,2.86,TUBE,12.46,DOWN,True)
    with g.at((0,-32.121,0),UP):
        for r,R,y,h,c in [(4.016,4.851,0,1.847,SLAG),(4.03,4.941,.821,.229,IRON),(4.119,4.929,-.774,.281,TARNISH),(4.029,4.617,-2.612,3.615,IRON),(4.014,5.482,-4.023,.881,SCHIST)]:
            g.ring((0,0,y),r,R,h,c,80)
    for j in range(24):
        theta=(j+.5)*tau/24
        d.body('Thrust collar',polar(theta,4.497,-33.713),(1.223,5.593,.891),inward(theta))
    k=wheel(d,'ScrewGear',(0,-30.126,0),UP,84,.13,8,.632,3,-1/5.46,0,'ring')
    pin=driven(d,'JackDrive',k,-.528,22,5,.801)
    x,y,z=pin[5]
    shaft(d,'Screw trunnion',pin,-4.615,1.27,.388)
    stanchion(g,(x,PIT,z),1.424,1.358,2.573)
    d.body('Pump',(x,PIT+1.63,z),(1.68,3.46,1.611))
    with g.at((0,-30.126,0),UP):
        g.ring(O,4.019,4.689,.586,SLAG,76)
def exchange(d):
    runway(d);table(d);head(d);flanks(d)
