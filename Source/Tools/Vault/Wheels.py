"""Cast iron line shafts and removable cradles. The same pitch and
pressure angle apply to every member of a meshing pair."""
from Foundry import *

def studs(g,q,r,y,f,count=8,pitch=0,c=STEEL):
    for j in range(count):
        g.ring(xy(tau*j/count+pitch,q,y),0,r,f,c,6,.94,face=CUT)

def cog(g,n,m,spokes,depth,style):
    r=.5*n*m
    crown=r+.88*m;root=r-1.10*m
    window=root-min(.196*r,max(3.12*m,.134*r))
    if style=='ring':window=.81436*r
    side=depth/2
    metal=TARNISH if style=='gunmetal' else IRON
    band=TARNISH if style=='ring' else DARK if style=='gunmetal' else SLAG
    # Tapered flanks sampled from the involute, slightly shortened addendum.
    # A positive running clearance is important at low mesh counts.
    pressure=radians(20);base=r*cos(pressure)
    def flank(rad):
        phi=acos(min(1.,base/rad))
        return (pi*.478/n)+(tan(pressure)-pressure)-(tan(phi)-phi)
    r1=max(base,root+.19*m)
    half=flank(r1)
    assert half>flank(crown)>.0001 and window<root and window>.05
    g.ring(O,window,root+.004*m,depth,band,n*2,face=band)
    for i in range(n):
        a=i*tau/n
        # Each of three trapezoids has a flat root, pitch shoulder and a
        # smaller land at the crown. The back is visible through the spokes.
        cuts=[(root-.042*m,half+.12/n),(r1,half),(r,flank(r)),(crown,flank(crown))]
        for j,((lo,b),(hi,c)) in enumerate(zip(cuts,cuts[1:])):
            if hi<=lo+.00001:continue
            ps=[xy(a-b,lo),xy(a-c,hi),xy(a+c,hi),xy(a+b,lo)]
            g.prism(ps,-side+.006,side-.006,LEAD if j==2 else IRON,(SLAG,metal,LEAD)[j])

    k=max(n,32);w=root-window;h=min(depth*.119,w*.204)
    for f in (-1,1):
        g.ring((0,0,f*side),window-.005*w,window+.19*w,1.37*h,metal,k)
        g.ring((0,0,f*side),window+.72*w,window+w*.95,.94*h,metal,k)
        g.ring((0,0,f*(side+.42*h)),window+.88*w,window+.935*w,.25*h,STEEL,k)
        if r>1.55:
            studs(g,window+.46*w,.096*w,f*(side+.264*h),.9*h,spokes*3,.22/spokes,LEAD)
    if style=='ring':return
    hub=r*(.197 if n>24 else .315)
    g.ring(O,.22*hub,hub,depth*1.51,metal,32)
    # Three cast sections form one stiff I-section spoke with splayed heels.
    # There is a real return flange on BOTH sides. No decorative tracery.
    for i in range(spokes):
        with g.at(O,rz(i*tau/spokes)):
            l=hub*.78;end=window+.046*w;b=min(.08*r,pi*hub/spokes*.72)
            s=[(l,b*1.5),(l+(end-l)*.22,b*.94),(end-.21*(end-l),b*.71),(end,b*1.43)]
            for j in range(3):
                (a,u),(q,v)=s[j:j+2]
                g.prism([(a,-u),(q,-v),(q,v),(a,u)],-side*.55,side*.55,band,metal)
                g.prism([(a,-u*.28),(q,-v*.28),(q,v*.28),(a,u*.28)],-side*.91,side*.91,metal,metal)
            if r<1.35:continue
            for sg in (-1,1):
                g.box((end-.026*r,0,0),(.056*r,2.78*b,depth*1.03),metal)
                if i%2==0 and n>=38:
                    g.box((end+.36*w,0,sg*(side+.49*h)),(.89*w,.17*w,.43*h),band)
                for f in (-1,1):
                    g.ring((end-.03*r,b*.89*f,sg*(side+.023*depth)),0,b*.17,depth*.094,LEAD,6)
    for s in (-1,1):
        g.ring((0,0,s*side*1.445),hub*.64,hub*.971,.31*side,band,32)
        g.ring((0,0,s*side*1.704),hub*.52,hub*.745,.61*side,metal,32)
        g.ring((0,0,s*side*1.37),hub*.38,hub*.59,1.71*side,STEEL,24)
        g.ring((0,0,s*side*1.81),0,hub*.425,1.08*side,SLAG,12,face=LEAD)
        g.box((hub*.4,0,s*side*2.26),(hub*.15,hub*.13,.21*depth),CUT)
        if r>1.4:studs(g,hub*.834,hub*.061,s*side*1.62,side*.163,spokes,.5*pi/spokes,IRON)
    # An offset key, balance pad and foundry mark make a turning wheel legible.
    if r>2.9:
        g.box((window-.118*r,0,0),(.109*r,.124*r,1.08*depth),band)
        g.box((window-.112*r,0,-.55*depth),(.065*r,.074*r,.06*depth),BRONZE)
        for c in (-1,1):g.ring((window-.119*r,c*.021*r,-.581*depth),0,r*.006,.044,IRON,6)

    # Raised cheek plates, split rim joints, bolt flats and throat ribs.
    # The central web has a second narrow land standing proud of each spoke.
    if n>=32 and r>2.41:
        for sg in (-1,1):
            for l0,l1,h1,c in [(.05,.13,.077,LEAD),(.283,.71,.061,TARNISH),(.75,.89,.098,IRON),(.88,.941,.105,STEEL)]:
                g.ring((0,0,sg*(side+h1*.696)),window+w*l0,window+w*l1,h1*1.11,c,k)
            for j in range(spokes):
                with g.at(O,rz(tau*(j+.5)/spokes)):
                    g.box((window+w*.5,0,sg*(side+.069)),(w*.987,.112,.172),BLACK)
                    for m1 in (-1,1):
                        g.box((window+w*.48,m1*.176,sg*(side+.094)),(w*.956,.215,.15),IRON)
                        for f in (.27,.64):
                            g.ring((window+w*f,m1*.175,sg*(side+.204)),0,.073,.103,STEEL,6)
            for j in range(spokes):
                with g.at(O,rz(tau*j/spokes)):
                    l=hub*.984;end=window*.997
                    b=min(.071*r,pi*hub/spokes*.72)
                    for sign in (-1,1):
                        g.beam((l,b*sign*1.093,sg*side*.698),(end,b*.724*sign,sg*side*.698),.318*side,.364*b,metal,up=Y)
                        for k1,k2 in ((.091,1.),(.873,.68)):
                            g.ring((l+k1*(end-l),k2*sign*b,sg*side*.91),0,b*.146,.208*side,STEEL,6)
                    g.box(((l+end)*.5,0,sg*side*.951),(end-l,.264*b,.175*side),TARNISH)
                    g.box((end-.343*b,0,sg*(side+.035)),(.679*b,1.814*b,.114),BRONZE)
                    for off in (-.512,.512):
                        g.ring((end-.341*b,b*off,sg*(side+.101)),0,b*.16,.079,STEEL,6)
        if r>5.:
            for sg in (-1,1):
                g.ring((0,0,sg*side*1.447),hub*.766,hub*.986,.096,TARNISH,56)
                g.ring((0,0,sg*side*1.66),hub*.938,hub*1.03,.112,STEEL,56)
                studs(g,hub*.839,.067*hub,sg*side*1.686,.217*side,spokes*2,.391*pi/spokes,STEEL)

def wheel(d,name,p,B,n,m,spokes,depth,drive,speed,phase=0.,style='iron',zone=9):
    key=f'Wheel_{n}_{round(m*10000)}_{spokes}_{round(depth*1000)}_{style}'
    d.shape(key,lambda g:cog(g,n,m,spokes,depth,style))
    d.put(key,p,B,name=name,zone=zone,drive=drive,rate=speed,phase=phase)
    return (len(d.parts)-1,n,m,phase,speed,p,B,drive,zone)

def driven(d,name,u,a,n,k=6,depth=.218,style='gunmetal'):
    idx,z,m,phase,speed,p,B,drive,zone=u
    centre=plus(p,tr(B,xy(a,(z+n)*m*.5)))
    engage=((z+n)*a+n*pi-pi-z*phase)/n%(tau/n)
    slave=wheel(d,name,centre,B,n,m,k,depth,drive,-speed*z/n,engage,style,zone)
    d.gears.append(dict(driver=idx,follower=slave[0],z1=z,z2=n,module=m,line=a))
    return slave


def dais(g):
    # Matched locating feet below the untouched circular deck. A pallet
    # engages either the curved running rail or the transverse grab slot.
    with g.at(O,UP):
        for r,R,a,b,c in [(1.12,3.16,-1.24,-1.108,IRON),(.70,1.18,-1.53,-1.38,BRONZE),
                          (3.02,3.43,-1.274,-1.121,DARK),(3.11,3.46,-1.158,-1.126,LEAD),
                          (2.85,3.41,-1.548,-1.266,SLAG),(1.08,3.61,-1.629,-1.501,IRON),
                          (2.58,3.638,-1.657,-1.616,STEEL),(3.44,3.66,-1.602,-1.582,BRONZE),
                          (1.,1.41,-1.659,-1.507,DARK)]:
            g.ring((0,0,(a+b)*.5),r,R,b-a,c,64)
        g.ring((0,0,-1.391),3.11,3.46,.089,TARNISH,64)
        for j in range(16):
            with g.at(O,rz(tau*j/16)):
                g.box((3.456,0,-1.378),(.361,.343,.30),IRON)
                g.box((3.638,0,-1.376),(.029,.196,.15),LEAD)
                g.box((2.07,0,-1.36),(1.9,.316,.312),DARK)
                g.box((1.91,0,-1.622),(1.472,.225,.066),IRON)

def lift(g):
    with g.at(O,UP):
        g.ring((0,0,-.49),0,4.135,.794,SLAG,96)
        g.ring((0,0,-.05),0,4.115,.10,IRON,96)
        g.ring((0,0,-.94),0,3.31,.106,STEEL,72)
        for r,w,z,h,c in [(4.01,.122,-.074,.152,LEAD),(4.115,.023,-.174,.035,CUT),(4.09,.051,-.324,.053,TARNISH),(3.78,.361,-.684,.106,BRONZE),(3.11,.994,-.812,.146,INK),(.69,.21,.004,.012,SLAG),(3.82,.05,.004,.012,BRONZE)]:
            g.ring((0,0,z),r,r+w,h,c,96)
        studs(g,3.954,.059,.003,.024,32)
        g.ring((0,0,.002),0,.685,.005,TARNISH,24)
        for j in range(16):
            with g.at(O,rz(tau*j/16)):
                g.box((4.1,0,-.463),(.069,.356,.556),IRON)
                g.box((4.131,0,-.448),(.017,.158,.184),LEAD)
    for sg in [-1,1]:
        g.box((sg*1.66,.004,0),(.39,.008,7.35),BLACK)
        g.box((sg*1.66,.01,0),(.21,.012,7.32),STEEL)
    for i in range(17):
        z=pi*.13*(i-8)
        g.box((0,.007,z),(.57,.021,.36),BLACK)
        g.box((0,.014,z),(.46,.012,.19),TARNISH)

def sleeve(g,j):
    r=3.175+.213*j
    with g.at(O,UP):
        g.ring((0,0,-5.442),r-.096,r-.024,10.884,INK,80)
        for level in [-.206,-10.651]:
            g.ring((0,0,level),r-.118,r+.065,.245,BRONZE,80)
            g.ring((0,0,level+.052),r+.039,r+.079,.044,STEEL,80)
        for z in [-.48,-2.641,-5.418,-8.194,-10.371]:
            g.ring((0,0,z),r-.053,r+.013,.104,TARNISH,80)
        for n in range(12):
            with g.at(O,rz(tau*n/12)):
                g.box((r-.022,0,-5.44),(.083,.156,10.52),STEEL)
                for y in [-1.45,-3.86,-6.86,-9.34]:
                    g.box((r+.021,0,y),(.024,.072,.59),IRON)
        for h in (-.376,-10.479):
            g.ring((0,0,h),r-.059,r+.074,.091,BRONZE,80)
            g.ring((0,0,h-.013),r+.058,r+.084,.041,STEEL,80)
        # JackThread shares the lead and handedness of the driving screw.
def helix(g,j,lead):
    r=3.175+.213*j+.068
    runs=[5,7,6,8][j]
    for s in range(runs):
        n=ceil(11*74/abs(lead))
        for i in range(n):
            u=-10.511+10.18*i/n;v=u+10.18/n
            a=tau*(s/runs+u/lead);b=tau*(s/runs+v/lead)
            def pt(x,y,f):return polar(x,r+f,y)
            g.panel((pt(a,u-.117,0),pt(a,u+.117,0),pt(b,v+.117,0),pt(b,v-.117,0)) if lead>0 else
                    (pt(b,v-.117,0),pt(b,v+.117,0),pt(a,u+.117,0),pt(a,u-.117,0)),BRONZE)
            # Give the lands a real root. The polished flanks run into the
            # sleeve, including where its lower end enters the next collar.
            for k in (1,-1):
                l=.117*k;back=.136*k
                ps=[pt(a,u+l,.0),pt(b,v+l,.0),pt(b,v+back,-.103),pt(a,u+back,-.103)]
                g.panel(ps if lead*k<0 else ps[::-1],IRON if k>0 else DARK)
                g.beam(pt(a,u+l,.0),pt(b,v+l,.0),.056,.046,STEEL if k>0 else DARK)
def lift_parts(d,src):
    d.shape('LoadShoe',dais)
    for k in range(14):d.put('LoadShoe',zone=12+k,parent='B'+str(k),name='Cradle_'+str(k))
    d.shape('ThrustCrown',lift)
    d.put('ThrustCrown',zone=8,parent='R21')
    for i in range(4):
        sleeve(d.model(f'Sleeve{i}',zone=8,parent='R'+str(26+i)),i)
        helix(d.model(f'Lead{i}',zone=8,parent='R'+str(30+i)),i,src['gear'][f'JackThread{i}']['lead'])
