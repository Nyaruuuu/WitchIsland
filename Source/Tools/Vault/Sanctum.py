"""The vault is one contiguous engine room. A swept magazine on the
work floor clears the cold stores. An open exchange pit puts the principal
wheel, idlers, bull ring and the winding train in the entrance sightline."""
from Chapel import *

# The deck has actual cutouts. Only the walkable foundation is cooked as
# a triangle floor. Cladding, flanges and lamps never become foot contacts.
def tile(g,y,t,ps,c=PAVER,side=SLAG):
    # An arbitrary convex polygon in survey x,z with outward normals.
    if sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(ps,ps[1:]+ps[:1]))>0:ps=ps[::-1]
    top=[(x,y,z)for x,z in ps];bot=[(x,y-t,z) for x,z in ps]
    g.panel(top,c,normal=Y)
    g.panel(bot[::-1],side,.82,normal=D)
    for j in range(len(ps)):
        g.panel((top[j],top[j-1],bot[j-1],bot[j]),side,(1.,1.,.54,.54))
def course(g,y,z1,z2,a,b,c,d,t=.72,pigment=PAVER):
    if z2-z1<1.e-6:return
    tile(g,y,t,[(a,z1),(b,z1),(d,z2),(c,z2)],pigment)
def edge(g,y,t,z1,z2,a,b,inner,outer,c):
    course(g,y,z1,z2,a*inner,a*outer,b*inner,b*outer,t,c)
def foundation(g,x1,x2,z1,z2,y,t=.73,c=PAVER):
    if x2-x1>.0001 and z2-z1>.0001:g.block(x1,x2,y-t,y,z1,z2,c)

def stair(d,g,name,lo,hi,width,count):
    x,y,z=lo;X0,Y0,Z0=hi
    dy=(Y0-y)/count
    run=hypot(X0-x,Z0-z);step=run/count
    b=axis((X0-x,0,Z0-z))
    assert .155<dy<.20 and .246<step<.40
    for j in range(count):
        p=plus(lo,tr(b,(0,(j+.5)*dy,(j+.5)*step)))
        with g.at(p,b):
            g.box((0,-.5*dy-.257,0),(width,dy+.514,step),dye(NEUTRAL,1.-(j%3)*.03))
            g.box((0,-.005,-step*.495),(width+.008,.021,.063),LEAD)
            g.box((0,-.088,-step*.5),(width-.016,.032,.012),SLATE)
    # Character support and the lens both use this surveyed incline.
    # A stepped capsule barrier here would prevent ascent.
    t=unit(sub(hi,lo));side=unit(cross(t,Y));normal=cross(side,t)
    d.body(name+' flight',move(scl(plus(lo,hi),.5),normal,-.18),(math.dist(lo,hi),.36,width),(t,normal,side))
    with g.at(lo,b):
        for s in (-1,1):
            x=s*(width*.5-.135)
            crossbar(g,(x,-.438,0),(x,Y0-y-.438,run),.26,.44,IRON)

def fence(d,g,label,a,b,r=.066):
    # A few solid parapets only at the edge of the stair trench. The
    # magazine remains open to the pit along its full inboard edge.
    x,y,z=a;t,h,u=b
    assert abs(y-h)<1.e-6
    l=hypot(t-x,u-z);n=ceil(l/2.)
    k=axis((t-x,0,u-z))
    with g.at(a,k):
        g.box((0,.22,l*.5),(.197,.51,l),SCHIST)
        g.box((0,.481,l*.5),(.28,.082,l+.016),TARNISH)
        pipe(g,(0,1.,0),(0,1.,l),r,BRONZE,8)
        for j in range(n+1):
            g.rod((0,.445,j*l/n),(0,1.,j*l/n),r*.88,IRON,8)
    d.body(label,((x+t)*.5,y+.48,(z+u)*.5),(.234,1.04,l),k)
def threshold(d,f,g):
    # 4.147 m circle clears the opening AND the nose while rotating.
    # Shelves are placed outside the locus, never in the working envelope.
    r=R+4.192
    for s in (-1,1):
        q=[(x,NOSE-sqrt(r*r-x*x))for x in [j*.3 for j in range(25)]]
        for (x,z),(u,v) in zip(q,q[1:]):
            tile(f,-21.6,2.05,[(s*x,NR-.011),(s*u,NR-.011),(s*u,v),(s*x,z)])
            g.beam((s*x,-21.648,z),(s*u,-21.648,v),.075,.095,BRONZE)
            g.beam((s*x,-21.852,z),(s*u,-21.852,v),.036,.253,IRON)
        foundation(f,min(s*3.015,s*7.2),max(s*3.015,s*7.2),NR-.716,NR-.011,-21.6,2.05)
        stair(d,g,'Jamb',(s*10.656,F,-6.623),(s*7.2,-21.6,-6.623),1.664,12)
        # South threshold makes up the same level at the returned sluice.
        foundation(f,min(0,s*2.04),max(0,s*2.04),56.468,58.785,-21.6,2.05)
        stair(d,g,'Outfall',(s*5.64,F,57.665),(s*2.04,-21.6,57.665),2.372,12)
        g.box((s*1.024,-21.716,56.474),(2.045,.229,.067),IRON)
        g.box((s*1.024,-22.091,56.466),(2.045,.073,.037),BRONZE)
    # All contact heights are top surfaces. A very short solid apron joins
    # the independent arch at the gate and the stone seam at the drain.
    foundation(f,-2.21,2.21,-7.785,NR-.011,-21.6,2.05)
    for s in (-1,1):
        foundation(f,min(1.106*s,2.04*s),max(1.106*s,2.04*s),58.785,END,-21.6,2.05)
    foundation(f,-1.106,1.106,58.785,END,-21.605,2.045)

def pitlines():
    # Shape of the open well seen under the common rotating transfer.
    r=BEAM+.035
    pts=[(r*sin(t),TABLE-r*cos(t)) for t in arc(24,0,radians(70))]
    return pts+[(10.79,20.72),(13.37,23.42),(13.37,33.33),(11.52,40.07),(8.40,43.62),(5.56,45.06)]
def lower_stair(d,f,g):
    # A single stone flight recessed into the west abutment. No freestanding
    # stair tower or horizontal galleries between the load and the viewer.
    x=-26.06
    stair(d,g,'Underdrive A',(x,-30.05,24.76),(x,F,13.24),2.54,36)
    foundation(f,-27.34,-24.78,24.76,26.42,-30.05,.61)
    stair(d,g,'Underdrive B',(x,PIT,37.94),(x,-30.05,26.42),2.54,36)
    for x in (-27.334,-24.786):
        fence(d,g,'Stair edge',(x,F,13.24),(x,F,40.44))
        g.box((x,(F+PIT)*.5-.184,26.84),(.157,F-PIT+.248,27.16),SCHIST)
        d.body('Abutment',(x,(F+PIT)*.5-.12,26.84),(.157,F-PIT+.24,27.20))
        for j in range(7):
            z=14.34+j*4.
            g.box((x,(F+PIT)*.5-.045,z),(.237,F-PIT-.09,.23),IRON)
        if x<-26:
            # Centre between ribs and follow the actual incline of each flight.
            for z in (20.34,28.34,36.34):
                y=F-(z-13.24)*6.4/11.52 if z<24.76 else -30.05-(z-26.42)*6.4/11.52
                tube(g,(x+.0815,y+2.22,z),1.49,1.46,TUBE,6.6,axis(X))
    fence(d,g,'Stair return',(-27.334,F,40.44),(-24.786,F,40.44))
def pavements(d):
    f=d.model('BasaltFloor',zone=8)
    g=d.model('Approaches',zone=8)
    r=4.182
    foundation(f,-THROAT,THROAT,NR,-r,F)
    for s in (-1,1):
        for i in range(48):
            a=i*pi/48;b=a+pi/48
            course(f,F,-r*cos(a),-r*cos(b),s*r*sin(a),s*THROAT,s*r*sin(b),s*THROAT)
    foundation(f,-THROAT,THROAT,r,KNEE,F)
    pts=pitlines()
    lower_stair(d,f,g)
    def rails(a,b,x,u):
        for s in (-1,1):
            cuts=sorted([a,b]+[j for j in (13.24,40.44) if a<j<b])
            for lo,hi in zip(cuts,cuts[1:]):
                trc=s<0 and 13.24<(lo+hi)*.5<40.44
                out=24.79 if trc else HALF
                ax=x+(u-x)*(lo-a)/(b-a);bx=x+(u-x)*(hi-a)/(b-a)
                course(f,F,lo,hi,s*ax,s*out,s*bx,s*out)
                if trc:foundation(f,-HALF,-27.33,lo,hi,F)
    rails(KNEE,pts[0][1],0,0)
    for (x,z),(u,v) in zip(pts,pts[1:]):
        rails(z,v,x,u)
        for s in (-1,1):
            g.beam((s*x,F-.364,z),(s*u,F-.364,v),.11,.708,IRON)
            g.beam((s*x,F-.098,z),(s*u,F-.098,v),.145,.076,TARNISH)
    foundation(f,-HALF,HALF,pts[-1][1],END,F)
    g.box((0,F-.324,pts[-1][1]),(11.14,.641,.134),IRON)
    # A separate flat, rotationally invariant contact surface. The actual
    # riveted table turns above it. It never moves during a lift.
    with f.at((0,F-.25,TABLE),UP):
        f.ring(O,0,BEAM-.003,.50,SLAG,112)
    foundation(f,-HALF,HALF,KNEE,END,PIT,.95,SLATE)
    foundation(f,-THROAT,THROAT,NR,KNEE,PIT,.95,SLATE)
    threshold(d,f,g)
    # The socket liner extends inside the old hoist boundary only below the deck.
    with g.at((0,F,0),UP):
        g.ring((0,0,-.156),4.146,4.34,.296,STEEL,96)
        g.ring((0,0,-.035),4.163,4.423,.078,IRON,96)
        g.ring((0,0,-.096),4.163,4.228,.209,BRONZE,96)
def enclose(d,g,name,a,b,y,h,back=.22,c=SCHIST):
    # Wall centre lines are interior faces. Left hand normal in plan
    # points into the room: travel east then south around the perimeter.
    delta=(b[0]-a[0],0,b[1]-a[1]);k=unit(delta)
    t=(k,Y,cross(k,Y));wid=hypot(delta[0],delta[2]);p=(a[0],y,a[1])
    ctr=plus(p,tr(t,(wid*.5,h*.5,-back*.5)))
    g.box(ctr,(wid+.02,h,back),c,1.,t)
    d.body(name,ctr,(wid+.015,h,back),t)
    return g.at(p,t)
def lining(g,w,h,step,sub=4.7):
    nx=ceil(w/step);ny=ceil(h/sub)
    for i in range(nx):
        for j in range(ny):
            c=dye(SLATE,.93+.018*((i*13+j*11+7)%8))
            surface(g,((i+.5)*w/nx,(j+.5)*h/ny,-.012),w/nx-.015,h/ny-.019,c,.037,.046)
    for y in [.3,1.,h-.43]:
        g.box((w*.5,y,.058),(w,.14,.145),IRON if y<1 else LEAD)
def doorway(d,g):
    a,b=THROAT,NR
    # North door, wall reveal, right and left hand operating masts.
    # The independent old gate and its reverse face are left untouched.
    for s in (-1,1):

        # Recess the two signalling levers into the old wall thickness.
        # Clear step round either side, even with a tall exhibit at the nose.
        for x0,x1,y0,y1,v in [(2.21,3.015,PIT,-4.12,b),(7.2,a,PIT,-4.12,b),
                             (3.015,7.2,PIT,-21.6,b),(3.015,7.2,-17.513,-4.12,b),
                             (3.015,7.2,-21.6,-17.513,b-.66)]:
            lo,hi=sorted([s*x0,s*x1])
            w=hi-lo
            # The pocket landing owns the continuous walking face. Recess the
            # masonry end within its thickness instead of doubling that plane.
            cap=.055 if y1==-21.6 else 0.
            g.block(lo,hi,y0,y1-cap,v-.144,v,SLATE)
            d.body('Side of gate',((lo+hi)/2,(y0+y1)/2,v-.072),(w,y1-y0,.144))
            if y1>F:
                base=max(y0,F)
                with g.at((lo,base,v)):
                    lining(g,w,y1-base,2.91,3.48)
        for x in (3.015,7.2):
            g.box((s*x,-19.564,b-.327),(.107,4.128,.692),IRON)
            d.body('Lever return',(s*x,-19.564,b-.327),(.087,4.128,.692))
        g.box((s*5.109,-17.545,b-.331),(4.24,.116,.716),LEAD)
        d.body('Lever head',(s*5.109,-17.545,b-.331),(4.24,.116,.716))
        x=2.415*s
        g.box((x,-18.25,b+.041),(.38,6.71,.115),IRON)
        g.box((x,-18.25,b+.103),(.146,6.66,.045),LEAD)
        for y in (-20.92,-19.16,-17.4,-15.61):nut(g,x,y,b+.137,.055)
        for v in (4.1,6.76,11.76):
            y=-23.14 if v>7 else -17.50
            g.box((s*v,(y-5.62)/2,b+.071),(.147,-5.62-y,.136),TARNISH)
        b-=.66
        tube(g,(s*4.53,-18.638,b+.037),1.56,1.24)
        # The meter is above and behind the handle, not an implied switch.
        cover(g,(s*5.688,-19.612,b+.039),.861,.844,TARNISH,.141)
        meter(g,(s*5.688,-19.603,b+.209),.287,radians(108 if s<0 else 66))
        for j in (0,1):
            x=s*(6.036+.157*j)
            pipe(g,(x,-19.38,b+.223),(x,-17.526,b+.223),.051,BRONZE,8)
        b=NR
        vent(g,(s*9.27,-17.45,b+.104),3.71,2.234,11)
        stanchion(g,(s*12.864,F,b+.461),.94,.84,18.91)
        d.body('Entrance support',(s*12.864,F+9.45,b+.461),(1.12,18.91,1.06))
        for y in (-12.855,-11.967):
            pipe(g,(s*2.43,y,b+.473),(s*12.95,y,b+.473),.281,BRONZE if y<-12.6 else LEAD,14)
        tube(g,(s*8.92,-8.97,b+.037),2.97,1.91,PEARL,13.)
    for low,high in ((PIT,-21.625),(-15.146,-4.12)):
        g.block(-2.215,2.215,low,high,b-.171,b+.008,SLATE)
        d.body('Return above gate',(0,(low+high)/2,b-.08),(4.426,high-low,.176))
    cover(g,(0,-12.08,b+.115),4.231,5.937,IRON,.116)
    vent(g,(0,-11.771,b+.232),3.512,3.77,12,True)
    g.box((0,-15.017,b+.027),(5.16,.257,.359),LEAD)
    tube(g,(0,-14.62,b+.232),2.736,1.495,MOON,8.67)
    # Rear hydraulic gate. Preserve the entire original sluice beyond this reveal.
    for s in (-1,1):
        a,b=sorted((s*1.039,s*HALF));w=b-a
        with enclose(d,g,'Rear wall',(b,END),(a,END),PIT,31.13,.185):
            with g.at((0,F-PIT,0)):
                lining(g,w,18.074,3.41,4.32)
        for j in range(3):
            x=s*(8.36+8.73*j)
            stanchion(g,(x,F,END-.55),1.03,.959,18.22)
            d.body('Back pier',(x,F+8.95,END-.55),(1.316,17.9,1.18))
            with g.at((x-s*2.795,F,END),yaw(pi)):
                if j!=1:tube(g,(0,4.895,.037),2.681,1.91,TUBE,11.64)
                vent(g,(0,12.715,.103),3.176,3.062,10,True)
                for y in [9.763,10.164]:
                    pipe(g,(-4.386,y,.292),(4.39,y,.292),.143,BRONZE)
        with g.at((s*1.374,-21.60,END),yaw(pi)):
            g.box((0,1.69,.169),(.481,3.48,.355),IRON)
            g.box((0,1.69,.356),(.285,3.53,.123),TARNISH)
            for y in [.23,1.935,3.24]:nut(g,0,y,.421,.061)
            pipe(g,(-s*1.149,-2.032,.311),(-s*1.149,9.675,.311),.183,BRONZE)
            for y in (1.42,7.89):g.box((-s*1.149,y,.21),(.559,.137,.51),TARNISH)
    for low,high in [(PIT,-21.603),(-18.885,-5.318)]:
        g.block(-1.029,1.029,low,high,END,END+.19,SLATE)
        d.body('Rear return',(0,(low+high)*.5,END+.1),(2.079,high-low,.195))
    with g.at((0,-21.60,END),yaw(pi)):
        g.box((0,3.058,.179),(3.348,.541,.502),IRON)
        tube(g,(0,3.144,.433),2.27,1.697,MOON,7.14)
        vent(g,(0,6.949,.137),3.011,3.266,13)

def sides(d,g):
    for s in (-1,1):
        # Keep the short neck between the vault and the cold side banks.
        x=THROAT*s;a,b=(NR,KNEE)if s==1 else (KNEE,NR)
        with enclose(d,g,'Jamb wall',(x,a),(x,b),PIT,32.33,.124):
            with g.at((0,F-PIT,0)):
                w=KNEE-NR
                lining(g,w,18.57,2.606,3.3)
                for j in range(6):g.box((j*2.474+.12,9.39,.072),(.131,18.65,.121),IRON)
                for y in (10.771,11.031,11.63):
                    pipe(g,(0,y,.139),(w,y,.139),.076,TARNISH,10)
                tube(g,(6.46,7.22,.037),3.45,2.81,TUBE,13.58,rz(pi*.5))
                for k in (4.193,10.62):vent(g,(k,14.781,.08),2.926,2.055,8)
        left,right=sorted([s*THROAT,s*HALF])
        with enclose(d,g,'North shoulder',(left,KNEE),(right,KNEE),PIT,33.21):
            for offset,height in ((0,F-PIT),(F-PIT,20.37)):
                with g.at((0,offset,0)):lining(g,HALF-THROAT,height,3.52)
            for i in (1.13,6.06,12.73):
                pipe(g,(i,1.,.361),(i,32.28,.361),.244,TARNISH)
            tube(g,(s*24.1-left,18.86,.037),3.461,2.52,TUBE,12.8,rz(pi*.5))
        x=HALF*s
        t=END-KNEE
        a,b=(KNEE,END)if s==1 else(END,KNEE)
        with enclose(d,g,'Piston hall flank',(x,a),(x,b),PIT,33.34,.32):
            # Horizontal service conduits disappear behind the deep knees.
            for y in (4.461,4.965,20.11,20.604,21.406,27.994):
                pipe(g,(0,y,.315),(t,y,.315),.155 if y<20.8 else .271,BRONZE if y in(4.965,20.11,20.604,21.406)else IRON,12)
            for j in range(6):
                with g.at((j*t/6,0,0)):
                    bay=t/6
                    for off,height in ((0,F-PIT),(F-PIT,19.89)):
                        with g.at((0,off,0)):lining(g,bay,height,2.61,5.001)
                    vent(g,(bay*.5,24.431,.095),4.301,4.513,14,j%2==0)
                    for q in (-1,1):
                        g.box((bay/2+q*2.376,24.382,.19),(.164,5.721,.241),LEAD)
                    if j in (0,2,3,5):tube(g,(bay*.5,18.302,.037),3.249,2.47,PEARL,13.55)
                    for q in (-1,1):
                        cover(g,(bay*.5+q*1.259,15.002,.062),2.023,3.259,TARNISH if j%3==0 else IRON)
                    if j in ((0,1,5) if s<0 else (0,2,4,5)):
                        tube(g,(bay*.5,6.32,.037),2.68,1.72,TUBE,12.18)
                    vent(g,(bay*.5,2.459,.082),3.753,2.586,9,True)
        for j in range(7):
            z=KNEE+.84+j*(t-1.68)/6
            lo=F if s<0 and 13.24<=z<=40.5 else PIT
            stanchion(g,(x-s*.53,lo,z),.78,1.05,-4.78-lo)
            d.body('Side wall pier',(x-s*.53,(lo-4.85)/2,z),(.913,-4.85-lo,1.46))
            crossbar(g,(x-s*.516,-10.131,z),(x-s*5.631,-4.05,z),.789,.998,IRON)
    # Lower tie beams occupy the margins, no permanent structure cuts a load path.
    for s in (-1,1):
        with g.at((s*12.36,PIT,0)):
            for z in (-2.13,5.62):
                # Socket into the slab rather than printing a duplicate cap on its top.
                stanchion(g,(0,0,z),1.11,.868,F-PIT-.19)
                d.body('Foundation jamb',g.p((0,6.4,z)),(1.28,12.8,1.116))
        crossbar(g,(s*12.36,-29.18,-2.13),(s*12.36,-29.18,5.62),.363,.477,IRON)
        tube(g,(s*12.175,-29.391,1.63),3.22,1.75,TUBE,11.55,axis(scl(X,-s)))
        tube(g,(s*6.343,-31.79,NR+.003),2.87,1.43,PEARL,10.1)
    # The entrance wall already continues all the way down to PIT.
def lid(d):
    g=d.model('Firmament',zone=9)
    # First span surrounds the original court liner. Keep its aperture and
    # retracting blades intact. The former transverse floor at -14.41 is gone.
    h=-4.528;r=4.517
    for a,b in ((-THROAT,-r),(r,THROAT)):foundation(g,a,b,NR-.107,KNEE+.021,h+.35,.35,SCHIST)
    for a,b in ((NR-.107,-r),(r,KNEE+.024)):foundation(g,-r,r,a,b,h+.35,.35,SCHIST)
    for s in (-1,1):
        for j in range(32):
            a=j*pi/32;b=a+pi/32
            course(g,h+.38,-r*cos(a),-r*cos(b),s*r*sin(a),s*r,s*r*sin(b),s*r,.38,SCHIST)
        d.body('Crown flank',(s*(THROAT+4.31)*.5,h+.184,-.15),(THROAT-4.31,.376,KNEE-NR+.37))
        d.body('Head span',(0,h+.184,s*5.995),(8.67,.376,3.42))
    # The round wall below the blade remains open so tall apparatus can
    # circulate under it. Two long, plain rolled-girder press heads.
    with g.at((0,-5.362,0),UP):
        g.ring(O,4.527,4.813,1.743,SLAG,80)
        for k in (-.65,.659):g.ring((0,0,k),4.498,4.98,.227,IRON,80)
    for s in (-1,1):
        # Slot is along X, not through the cross-girder.
        for z in (-5.396,5.396):
            g.box((s*6.062,-5.685,z),(12.125,1.94,.41),IRON)
            for y in (-4.913,-6.579):
                g.box((s*6.067,y,z),(12.138,.174,.681),LEAD)
        for x in (7.31,10.68,13.21):
            crossbar(g,(s*x,-4.934,NR),(s*x,-4.934,KNEE+.052),.54,.813)
        for j in range(3):
            x=s*(10.644+j*.558)
            pipe(g,(x,-5.22,NR),(x,-5.22,KNEE+.225),.149 if j else .231,BRONZE if j else IRON)
    g.box((0,-3.777,KNEE+.163),(27.88,1.876,.426),IRON)
    # Three steps follow the earthen overburden. No suspended trim hangs
    # into the envelope of the 14.44 m hourglass.
    for lo,hi,y in [(KNEE,39.21,-3.50),(39.21,50.579,-4.361),(50.579,END+.084,-5.58)]:
        g.block(-HALF-.013,HALF+.013,y,y+.34,lo-.035,hi+.01,SCHIST)
        d.body('Vault roof',(0,y+.172,(hi+lo)/2),(HALF*2.01,.35,hi-lo+.01))
        if lo!=KNEE:
            g.box((0,y+.881,lo),(57.84,1.923,.395),IRON)
            d.body('Roof step',(0,y+.881,lo),(57.84,1.923,.395))
        for x in range(-26,27,4):
            g.box((x,y-.084,(lo+hi)/2),(.202,.184,hi-lo),IRON)
        for side in (-1,1):
            for j in range(3):
                x=side*(14.102+j*.731)
                pipe(g,(x,y-.355,lo),(x,y-.355,hi),.145 if j else .304,BRONZE if j else LEAD,12)
    for j,z in enumerate([7.93,16.12,24.55,32.78,40.91,49.07,57.695]):
        y=-4.082 if j<4 else -4.963 if j<6 else -6.116
        crossbar(g,(-HALF,y,z),(HALF,y,z),.881,1.092 if j<6 else .857)
        for x in (-22.505,-10.64,0,10.64,22.505):
            g.box((x,y,z),(1.405,.786,.499),SLAG)
            for f in (-1,1):
                for offset in (-.43,.43):nut(g,x+offset,y+f*.195,z-.253,.065,LEAD,.096)
        if j<5:
            # Full-depth, riveted truss above the draw, well outside the
            # lift. The paired rails provide attachment points for oil lines.
            crossbar(g,(-25.5,y-1.788,z),(25.5,y-1.788,z),.501,.286,IRON)
            for k in range(20):
                x=-25.5+2.55*k
                h1,h2=(.435,1.816) if k%2 else (1.816,.435)
                g.beam((x,y-h1,z),(x+2.55,y-h2,z),.221,.233,TARNISH)
        # Fix to the bottom flange. Never straddle a web, diagonal or wheel.
        if j<6:
            seat=y-(1.788+.286*.5 if j<5 else 1.092*.5)
            offset=(10.88,6.6,16.87,5.804,16.,8.21)[j]
            for s in (-1,1):
                tube(g,(s*offset,seat-.003,z),3.64,3.78,PEARL,18.15,DOWN,True)
    # Low pressure return in the undercroft and tie beams below the rails.
    g2=d.model('LowerTies')
    for s in (-1,1):
        for j in range(9):
            z=11.16+j*5.43;x=s*(18.568 if j<7 else 14.44)
            if j==0:x=s*16.78
            stanchion(g2,(x,PIT,z),1.14,1.192,F-.213-PIT)
            d.body('Load pier',(x,(PIT+F)/2,z),(1.42,F-PIT,1.51))
            out=-24.693 if s<0 and 12.<z<41.42 else s*(HALF-.59)
            crossbar(g2,(x,F-1.193,z),(out,F-1.193,z),.788,.891,IRON)
            if j in (2,4,6,8):tube(g2,(x-s*.454,-30.665,z),2.57,1.72,TUBE,11.6,mult(axis(scl(X,-s)),rz(pi*.5)))
        for k in range(2):
            x=s*(15.466+k*.537)
            pipe(g2,(x,-25.384-k*.71,KNEE),(x,-25.384-k*.71,END),.28 if k else .182,BRONZE,12)
        for y in [-31.554,-30.721]:
            pipe(g2,(s*.15,y,END-.61),(s*HALF,y,END-.61),.338,IRON,14)
        for x in [6.43,20.21]:
            tube(g2,(s*x,-32.36,END-.003),3.18,1.89,PEARL,11.,axis(N))
def shell(d):
    pavements(d)
    inside=d.model('ThresholdShell',zone=8)
    doorway(d,inside)
    sides(d,d.model('FormedLining'))
    lid(d)
