"""Details taken from the underground control room: porcelain lamps, fine
copper conduits, inspection covers, meters and split bearing housings.
Shop coordinates, front toward +Z. No external mesh or art dependencies."""
from Wheels import *
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'Machinery'))
from OrreryPlan import track,PITCH,U,LENGTH,R,N as NOSE,A,B,S,FRONT,DECK,TABLE,SWING
F=DECK-1.68
PIT=-36.45
END=58.95
HALF=28.8
THROAT=13.79
KNEE=7.28
BEAM=9.28
NR=-7.59

def nut(g,x,y,z,r=.047,c=STEEL,d=.035):
    g.ring((x,y,z),0,r,d,c,6,.94,face=CUT)

def plate(g,p,w,h,d,c,r=.08,face=None):
    with g.at(p):
        a=w*.5;b=h*.5
        t=min(a*.5,b*.5,r)
        g.prism([(-a,-b+t),(-a+t,-b),(a-t,-b),(a,-b+t),(a,b-t),(a-t,b),(-a+t,b),(-a,b-t)],0,d,c,face)
def cover(g,p,w,h,c=LEAD,t=.17,bolts=True):
    with g.at(p):
        plate(g,(0,0,-.023),w+.13,h+.13,.052,BLACK)
        plate(g,O,w,h,t*.73,IRON)
        plate(g,(0,0,t*.72),w-.12,h-.12,t*.26,c,.054)
        if bolts:
            for s in [-1,1]:
                for f in [-1,1]:nut(g,s*(w*.5-.13),f*(h*.5-.13),t,.043)
def vent(g,p,w,h,num,vertical=False):
    with g.at(p,rz(pi*.5 if vertical else 0)):
        if vertical:w,h=h,w
        cover(g,O,w,h,TARNISH,.1)
        g.box((0,0,.105),(w-.26,h-.24,.05),INK)
        period=(h-.275)/num
        for j in range(num):
            g.box((0,(j-(num-1)/2)*period,.143),(w-.31,period*.44,.073),SLAG if j%3 else IRON,.86,((1,0,0),(0,.866,.5),(0,-.5,.866)))
        g.box((0,-h*.5+.096,.135),(w-.14,.065,.14),BRONZE)
def meter(g,p,r,needle=.86):
    with g.at(p):
        g.ring((0,0,.081),0,r,.248,SLAG,32)
        g.ring((0,0,.195),r*.84,r*.973,.215,BRONZE,32)
        g.ring((0,0,.292),r*.848,r*.931,.052,CUT,32)
        g.ring((0,0,.237),0,r*.843,.043,IVORY,32)
        for j in range(31):
            with g.at(O,rz(radians(-36+8.4*j))):
                g.box((r*.697,0,.261),((.185 if j%5==0 else .087)*r,.027*r,.007),WINE if j<5 else BLACK)
        g.box((0,-r*.397,.263),(r*.417,r*.094,.013),TARNISH)
        g.ring((0,0,.281),0,r*.105,.037,SLAG,10)
        with g.at(O,rz(needle)):
            g.prism([(-.193*r,-.057*r),(.723*r,0),(-.193*r,.057*r)],.273,.29,BLACK)
def pipe(g,a,b,r,c=BRONZE,n=10,band=True):
    v=sub(b,a);h=sqrt(dot(v,v))
    with g.at(a,axis(v)):
        g.ring((0,0,h*.5),0,r,h,c,n)
        if band and h>r*3:
            for z in (r*.731,h-r*.731):
                g.ring((0,0,z),0,1.166*r,.61*r,TARNISH,n)
                g.ring((0,0,z),0,1.256*r,.221*r,LEAD,n)
def bend(g,a,b,c,r,metal=BRONZE):
    # A quarter-round pipe return tangent to two straight runs.
    u=sub(a,b);v=sub(c,b)
    pts=[plus(b,plus(scl(u,1-sin(t)),scl(v,1-cos(t))))for t in arc(7,0,pi*.5)]
    for p,q in zip(pts,pts[1:]):g.rod(p,move(q,unit(sub(q,p)),.18*r),r,metal,8)
def tube(g,p,w,power=1,shade=TUBE,reach=8.,B=I,twin=False):
    with g.at(p,B):
        g.box((0,0,.076),(w+.46,.24 if not twin else .43,.166),SLAG)
        g.box((0,0,.163),(w+.383,.177 if not twin else .33,.042),STEEL)
        for s in (-1,1):
            g.box((s*(.5*w+.102),0,.236),(.17,.24 if not twin else .43,.154),IRON)
        for o in ((-.089,.089) if twin else (0,)):
            g.rod((-.5*w,o,.263),(.5*w,o,.263),.069,shade,10)
            for s in (-1,1):
                g.rod((s*(w*.5-.031),o,.263),(s*(w*.5+.102),o,.263),.08,TARNISH,10)
        lights=2 if w>2.05 else 1
        for t in range(lights):g.wick(((t+.5-lights*.5)*.49*w,0,.403),shade,reach,power/lights)
def surface(g,p,w,h,c,lip=.07,t=.088):
    # Hairline joints, rolled arrises and edge occlusion at panel seams.
    with g.at(p):
        a=w/2;b=h/2;m=lip
        uv=[(-a,-b,0),(a,-b,0),(a,b,0),(-a,b,0)]
        ps=[(-a+m,-b+m,t),(a-m,-b+m,t),(a-m,b-m,t),(-a+m,b-m,t)]
        for j in range(4):
            g.panel([uv[j-1],uv[j],ps[j],ps[j-1]],c,(.31,.31,.89,.89))
        g.panel(ps,c,(.78,.86,1,.939))
def crossbar(g,a,b,w,h,c=IRON,up=Y,recess=True):
    v=sub(b,a);l=sqrt(dot(v,v))
    with g.at(scl(plus(a,b),.5),axis(v,up)):
        # Stop the web and the edge fillets just short of the flange ends.
        # Otherwise the three end caps fight on exposed beam ends.
        inset=min(.026,l*.15) if recess else 0.
        g.box(O,(w*.34,h*.89,l-inset),c,.81)
        for s in (-1,1):
            g.box((0,s*h*.438,0),(w,h*.124,l),c)
            g.box((0,s*h*.461,0),(w*1.022,h*.042,l-2*inset),LEAD)
def stanchion(g,p,w,b,h,c=IRON):
    with g.at(p):
        # Cast pads cap the profile. The shaft ends INSIDE each 294 mm pad.
        run=h-min(.182,.24*h)
        g.box((0,h*.5,0),(w*.79,run,b*.84),c,.824)
        for s in (-1,1):
            g.box((0,h*.5,s*.44*b),(w,run-.04,.159*b),c)
            for k in (-1,1):g.box((w*.425*k,h*.5,s*.47*b),(w*.076,run-.08,.116*b),LEAD)
        for k in (0,h):
            f=1 if k==0 else -1
            for y,q,sz,m in [(.147,.294,1.53,SLAG),(.472,.36,1.27,IRON),(.72,.138,1.333,TARNISH),(.913,.274,1.143,LEAD)]:
                g.box((0,k+f*y,0),(w*sz,q,b*sz),m)
            for s in (-1,1):g.box((0,k+f*.459,s*b*.647),(.85*w,.249,.054),BRONZE)
def bearing(g,p,r,bottom,scale=1.):
    # Split bearing, keeper bolts, foundation and an A-frame pier.
    with g.at(p):
        d=scale
        g.ring(O,.47*r,r,.91*d,SLAG,20)
        g.ring((0,0,.411*d),.51*r,.89*r,.216*d,IRON,20)
        g.ring((0,0,.579*d),.48*r,.664*r,.176*d,BRONZE,20)
        g.box((0,-.61*r,0),(1.87*r,.48*r,d*.965),IRON)
        g.box(O,(2.49*r,.268*r,1.081*d),LEAD)
        for s in (-1,1):
            g.cornice((s*1.041*r,0,0),.128*r,.128*r,-.40*r,.35*r,STEEL,6)
            g.cornice((s*1.041*r,0,0),.175*r,.175*r,.147*r,.303*r,BRONZE,6)
        g.box((0,-.867*r,0),(2.475*r,.297*r,d*1.24),LEAD)
        if p[1]-bottom<1.3*r:return
        h=bottom-p[1]
        for s in (-1,1):
            crossbar(g,(s*1.48*r,h+.4,0),(s*.771*r,-.94*r,0),.95*d,r*.452,IRON,up=X)
            g.box((s*1.48*r,h+.21,0),(1.21*r,.493,1.28*d),SLAG)
        g.box((0,h*.637,0),(r*2.62,.34*r,.499*d),IRON)
