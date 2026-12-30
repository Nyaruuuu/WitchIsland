"""Local survey mesh compiler. +X east, +Y up, +Z south. Coordinates in metres.
The binary stream is consumed only by IslandOrreryFit, never parsed by a player.
A rigid part is drawn once, independently of the number of stations using it."""
from pathlib import Path
import math, json, struct, sys, hashlib
from contextlib import contextmanager
from math import cos,sin,pi,tau,sqrt,atan2,ceil,hypot,radians,tan,acos
from functools import lru_cache
from array import array
O=(0.,0.,0.); X=(1.,0.,0.);Y=(0.,1.,0.);Z=(0.,0.,1.);N=(0.,0.,-1.);D=(0.,-1.,0.)
I=(X,Y,Z);UP=(X,N,Y);DOWN=(X,Z,D)
def scl(a,f):return a[0]*f,a[1]*f,a[2]*f
def plus(a,b):return a[0]+b[0],a[1]+b[1],a[2]+b[2]
def sub(a,b):return a[0]-b[0],a[1]-b[1],a[2]-b[2]
def move(a,v,f):return a[0]+f*v[0],a[1]+f*v[1],a[2]+f*v[2]
def dot(a,b):return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
def cross(a,b):return a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]
def unit(a):return scl(a,1./sqrt(dot(a,a)))
def tr(B,p):
    a,b,c=B;x,y,z=p
    return (a[0]*x+b[0]*y+c[0]*z,a[1]*x+b[1]*y+c[1]*z,a[2]*x+b[2]*y+c[2]*z)
def mult(B,C):return tuple(tr(B,v) for v in C)
def rz(a):return (cos(a),sin(a),0),(-sin(a),cos(a),0),Z
def yaw(a):return (cos(a),0,sin(a)),Y,(-sin(a),0,cos(a))
def inward(a):return (-sin(a),0,cos(a)),Y,(-cos(a),0,-sin(a))
def polar(a,r,h=0.):return (cos(a)*r,h,sin(a)*r)
def xy(a,r,z=0.):return (cos(a)*r,sin(a)*r,z)
def axis(z,up=Y):
    n=unit(z)
    if abs(dot(n,up))>.999:up=Z
    u=unit(cross(up,n))
    return u,cross(n,u),n

# Oxidised pigments, sRGB. Surface codes: stone, grey casting, bronze,
# porcelain tube, opal, enamel, paving. 8..9 are the moving chain irons.
INK='1919181';BLACK='2524231';IRON='4d4b471';SLAG='3534331';STEEL='7673701'
LEAD='57544f1';CUT='998e801';TARNISH='5248412';DARK='48352b2'
BRONZE='80604b2';COPPER='906b552';WORN='a48b702';BRASS='a891712';OIL='332a251'
NIGHT='2623200';SCHIST='423d390';SLATE='59534e0';NEUTRAL='6f67600';BONE='8d81720'
GROUT='2a26236';PAVER='71685e6';BASALT='4944416';DUSK='2423236'
WINE='5c31295';IVORY='d5c7a95';PAINT='3e39365';RUBBER='211d1d5'
TUBE='fff1dc3';PEARL='fff6e93';MOON='e9eef13';WARM='ffe2c03'
@lru_cache(maxsize=256)
def rgb(c):return int(c[:2],16),int(c[2:4],16),int(c[4:6],16),int(c[6:],16)
@lru_cache(maxsize=512)
def dye(c,f):
    return ''.join('%02x'%min(255,int(x*f)) for x in rgb(c)[:3])+c[6:]
def arc(n,start=0.,sweep=tau):return [start+sweep*i/n for i in range(n+1)]
@lru_cache(maxsize=256)
def circle(n):return tuple((cos(a),sin(a)) for a in arc(n))

vertex=struct.Struct('<6f4B2f').pack
class Pattern:
    def __init__(self):
        self.v=bytearray()
        self.idx=array('I')
        self.orig=O;self.b=I
        self.light=[];self.link=0
    def wick(self,p,c,d,gain):
        self.light.append(dict(p=list(self.p(p)),tone=list(rgb(c)[:3]),reach=d,gain=gain))
    def p(self,p):return plus(self.orig,tr(self.b,p))
    @contextmanager
    def at(self,p=O,B=I):
        o,b=self.orig,self.b
        self.orig,self.b=self.p(p),mult(b,B)
        try:yield self
        finally:self.orig,self.b=o,b
    def panel(self,ps,c,shade=1.,edge=0.,normal=None):
        if len(ps)<3:return
        o=self.orig;b=self.b
        n=normal or cross(sub(ps[1],ps[0]),sub(ps[2],ps[0]))
        if dot(n,n)<1.e-19:return
        nx,ny,nz=tr(b,unit(n))
        base=len(self.v)//36
        r,g,k,m=rgb(c)
        shades=shade if isinstance(shade,(list,tuple)) else (shade,)*len(ps)
        for p,w in zip(ps,shades):
            x,y,z=plus(o,tr(b,p))
            self.v.extend(vertex(x,y,-z,nx,ny,-nz,r,g,k,m,w,self.link or edge))
        # Reflection of the metre survey in Unity Z flips winding. Keep
        # outward faces visible and the upper side of the contact mesh solid.
        for i in range(2,len(ps)):
            self.idx.extend((base,base+i,base+i-1))
    # Rectangular solid. Trim is placed on faces as separate geometry, so
    # every box supplies usable surfaces when seen from the maintenance path.
    def box(self,p,sz,c,k=1.,B=None):
        if B is not None:
            with self.at(p,B):self.box(O,sz,c,k)
            return
        x,y,z=p;a,b,h=scl(sz,.5)
        if min(a,b,h)<1.e-6:raise ValueError((p,sz))
        l=x-a;r=x+a;d=y-b;u=y+b;f=z+h;j=z-h
        v=[(l,d,j),(r,d,j),(r,u,j),(l,u,j),(l,d,f),(r,d,f),(r,u,f),(l,u,f)]
        for quad,m in (((0,3,2,1),1),((4,5,6,7),1),((0,4,7,3),.96),((2,6,5,1),.96),((0,1,5,4),.88),((7,6,2,3),1)):
            self.panel([v[i] for i in quad],c,k*m)
    def block(self,x1,x2,y1,y2,z1,z2,c,k=1.):
        self.box(((x1+x2)*.5,(y1+y2)*.5,(z1+z2)*.5),(abs(x2-x1),abs(y2-y1),abs(z2-z1)),c,k)
    def beam(self,a,b,w,h,c,k=1.,up=Y):
        v=sub(b,a)
        self.box(scl(plus(a,b),.5),(w,h,sqrt(dot(v,v))+.001),c,k,axis(v,up))
    def rod(self,a,b,r,c,n=8,end=None,k=1.):
        v=sub(b,a)
        with self.at(a,axis(v)):
            self.ring(O,0,r,sqrt(dot(v,v)),c,n,k,shift=True,rtop=end)
    def prism(self,ps,z0,z1,c,face=None,k=1.,back=True):
        # Simple convex XY profile (or star-shaped sectors). Winding is CCW.
        if sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(ps,ps[1:]+ps[:1]))<0:ps=ps[::-1]
        lo=[(p[0],p[1],z0) for p in ps];hi=[(p[0],p[1],z1) for p in ps]
        self.panel(hi,face or c,k)
        if back:self.panel(lo[::-1],c,k)
        if z1-z0<.00001:return
        for i in range(len(ps)):
            self.panel((lo[i-1],lo[i],hi[i],hi[i-1]),c,(.67*k,.67*k,k,k))
    def ring(self,p,r,R,d,c,n=48,k=1.,shift=False,rtop=None,face=None):
        if r<0 or R<=r or d<0:raise ValueError((p,r,R,d))
        x,y,z=p; a=z if shift else z-d*.5;b=a+d
        top=R if rtop is None else rtop
        points=circle(n)
        def rim(q,t):return [(x+q*u,y+q*v,t) for u,v in points]
        u=rim(R,a);v=rim(top,b)
        if r>.00001:
            f=rim(r,a);g=rim(r,b)
            for i in range(n):
                self.panel((v[i],v[i+1],g[i+1],g[i]),face or c,k)
                if d>0:
                    self.panel((u[i+1],u[i],f[i],f[i+1]),c,k)
                    self.panel((f[i+1],f[i],g[i],g[i+1]),c,(k*.69,k*.69,k,k))
        else:
            if top>0:self.panel(v[:n],face or c,k)
            if d>0:self.panel(u[n-1::-1],c,k)
        if d>0:
            for i in range(n):
                self.panel((u[i],u[i+1],v[i+1],v[i]) if top else (u[i],u[i+1],v[i]),c,(k*.77,k*.77,k,k))
    def cornice(self,p,r0,r1,y0,y1,c,n=36,k=1.):
        with self.at((p[0],y0,p[2]),UP):
            self.ring(O,0,r0,y1-y0,c,n,k,True,r1)
    def rail(self,points,w,h,c,**kw):
        for a,b in zip(points,points[1:]):self.beam(a,b,w,h,c,**kw)
    def sector(self,a,b,r0,r1,z,d,c,n=6,k=1.):
        angles=arc(n,a,b-a)
        for u,v in zip(angles,angles[1:]):
            self.prism([xy(u,r0),xy(u,r1),xy(v,r1),xy(v,r0)],z,z+d,c,k=k)

def rot(B):
    assert abs(dot(cross(B[0],B[1]),B[2])-1.)<.0001
    return [*B[1],*B[2]]
class Drawing:
    def __init__(self):
        self.art={};self.parts=[];self.hits=[];self.gears=[]
    def shape(self,name,make=None):
        if name in self.art:
            if make:return self.art[name]
            raise ValueError(name)
        g=self.art[name]=Pattern()
        if make:make(g)
        return g
    def put(self,model,pos=O,B=I,zone=9,parent='',name='',drive=-1,rate=0.,phase=0.,slide=0.,pitch=0.,group=-1):
        # Signed metres. 0 closed chain, 1 common pull, 2 arm travel,
        # 3 jack extension, 4 shutter. -1 is fixed to the parent.
        assert model in self.art
        assert not self.art[model].light or not parent and drive<0
        self.parts.append(dict(model=model,name=name or model,p=list(pos),axis=rot(B),zone=zone,parent=parent,
                        drive=drive,rate=rate,phase=phase,slide=slide,pitch=pitch,group=group))
    def body(self,name,pos,size,B=I):
        assert min(size)>.0001
        self.hits.append(dict(name=name,p=list(pos),size=list(size),axis=rot(B)))
    def model(self,name,p=O,B=I,**args):
        g=self.shape(name)
        self.put(name,p,B,**args)
        return g
    def save(self,out,rows):
        out.mkdir(exist_ok=True,parents=True)
        ids=sorted(self.art)
        assert set(ids)==set(r['model'] for r in self.parts)
        nv=ni=0
        with (out/'Orrery.bytes').open('wb') as stream:
            stream.write(b'WIOR7\0')
            stream.write(struct.pack('<i',len(ids)))
            for name in ids:
                g=self.art[name];n=len(g.v)//36
                assert n*36==len(g.v) and n and len(g.idx)%3==0 and max(g.idx)<n
                stream.write(struct.pack('<ii',n,len(g.idx)))
                stream.write(g.v)
                g.idx.tofile(stream)
                ni+=len(g.idx);nv+=n
        print(len(ids),'patterns,',len(self.parts),'parts,',len(self.hits),'static contacts,',len(self.gears),'gear pairs,',nv,'vertices,',ni//3,'triangles')
        lamps=[dict(model=name,**lamp) for name in ids for lamp in self.art[name].light]
        print('Fixed source prototypes',len(lamps))
        meta=dict(lamps=lamps,version=7,models=ids,parts=self.parts,contacts=self.hits,register=[dict(key=d['id'],home=d['home'],turn=d['turn'],bay=d['bay']) for d in rows],pairs=self.gears)
        (out/'Orrery.json').write_text(json.dumps(meta,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8')
