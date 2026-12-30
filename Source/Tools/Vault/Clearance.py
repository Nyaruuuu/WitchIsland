"""Desktop engine room. Independent gauge for the guide line, structure,
contacts and meshing pairs. Requires NumPy (Blender Python is sufficient).
Measures the populated floor, the curved indexing sweep, common draw and
duplex transfer. Supplements loaded/rejected route tests in the player."""
from pathlib import Path
import json,struct,math,sys,itertools
import numpy as np
p=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(p/'Tools/Machinery'))
from OrreryPlan import *
root=p/'Assets/WitchIsland/Windows/Orrery'
d=json.loads((root/'Orrery.json').read_bytes())
m=json.loads((p/'Inputs/Machinery/Motion.json').read_bytes())
if not __debug__:raise SystemExit("Run with asserts enabled")
assert d['version']==7 and len(d['register'])==14
assert sorted(x['bay'] for x in d['register'])==list(range(-1,13))
assert all(reg['key']==x['id'] for reg,x in zip(d['register'],m['dockets']))
assert len({t['model'] for t in d['parts']})==len(d['models'])
for pair in d['pairs']:
    a,b=(d['parts'][pair[j]]for j in ('driver','follower'))
    i,j=pair['z1'],pair['z2'];line=pair['line']
    assert a['drive']==b['drive'] and abs(i*a['rate']+j*b['rate'])<.00001
    assert abs(math.dist(a['p'],b['p'])-(i+j)*.5*pair['module'])<.000001
    assert cos((i+j)*line+j*pi-i*a['phase']-j*b['phase'])<-.99999
print('gear meshes:',len(d['pairs']))
RIM=4.147057
pts={}
with (root/'Orrery.bytes').open('rb') as f:
    assert f.read(6)==b'WIOR7\0' and struct.unpack('<i',f.read(4))[0]==len(d['models'])
    for k in d['models']:
        n,i=struct.unpack('<ii',f.read(8))
        pos=np.frombuffer(f.read(36*n),'<f4').reshape(-1,9)[:,:3].copy()
        assert np.isfinite(pos).all()
        idx=np.frombuffer(f.read(i*4),'<u4')
        assert idx.max()<len(pos)
        # Include the interiors of long spans, not only member ends.
        tri=pos[idx.reshape(-1,3)]
        tri=tri[np.ptp(tri,axis=1).max(axis=1)>.614]
        mid=np.mean(tri,axis=1)
        half=(tri+np.roll(tri,1,axis=1))*.5
        pts[k]=np.vstack([pos,mid,half.reshape(-1,3)])
    assert not f.read(1)
def shapes():
    for part in d['parts']:
        if part['parent']:continue
        up,front=np.reshape(part['axis'],(2,3))
        a=part['phase']
        q=pts[part['model']]@np.array([[cos(a),sin(a),0],[-sin(a),cos(a),0],[0,0,1.]])
        c=q@np.array([np.cross(up,front),up,-front])+part['p']
        yield part['name'],c
    for part in d['contacts']:
        up,front=np.reshape(part['axis'],(2,3))
        s=part['size']
        g=[np.linspace(-t*.5,t*.5,int(np.ceil(t/.37))+1)for t in s]
        c=np.array(list(itertools.product(*g)))
        c=c[np.max(np.abs(c)/(np.array(s)*.5),axis=1)>.998]
        yield 'box:'+part['name'],c@np.array([np.cross(up,front),up,front])+part['p']
# Exact point to arc distances; both ends participate whenever the
# perpendicular to that arc falls outside its tangent bounds.
def dist(x,z):
    x=np.abs(x)
    def circ(u,v,r,lo,hi):
        f=np.clip(np.arctan2(z-v,x-u),lo,hi)
        return np.hypot((x-u)-r*np.cos(f),(z-v)-r*np.sin(f))
    return np.minimum.reduce([circ(0,N,R,-pi/2,0),
        np.hypot(x-R,z-np.clip(z,N,A)),
        circ(2*R,A,R,2*pi/3,pi),circ(R,B,R,-pi/3,0),
        np.hypot(x-2*R,z-np.clip(z,B,S)),circ(0,S,2*R,0,pi/2)])
def clearance(x,z):
    return (dist(x,z),np.hypot(x,z-np.clip(z,FRONT,FAR)),np.abs(np.hypot(x,z-TABLE)-SWING),np.hypot(x,z))
# The skirt/plate have the widest envelope. The hourglass is tallest.
# A 3.33 m swept crown radius conservatively covers the upper apparatus.
gauges=[(DECK-1.65,DECK-.916,3.668),(DECK-.93,DECK+1.646,RIM),(DECK+1.646,DECK+6.063,3.86),(DECK+6.063,DECK+14.44,3.33)]
best={};issues=[]
for name,points in shapes():
    for lo,hi,r in gauges:
        c=points[(points[:,1]>lo)&(points[:,1]<hi)]
        if len(c)==0:continue
        for label,v in zip(('index','pull','turn','thrust'),clearance(c[:,0],c[:,2])):
            k=v.argmin();gap=v[k]-r
            if gap<best.get(label,[100])[0]:best[label]=(float(gap),name,c[k].round(3).tolist())
            if gap<-.002:issues.append((label,round(float(gap),4),name,c[k].round(3).tolist(),r))
# Above the floor the ram passes the half-open court drum. Only new work.
    c=points[(points[:,1]>DECK+1.62)&(points[:,1]<0)]
    if len(c):
        v=np.hypot(c[:,0],c[:,2]);k=v.argmin()
        if v[k]<RIM-.001:issues.append(('shaft',round(float(v[k]-RIM),4),name,c[k].round(3).tolist(),RIM))
for k,v in best.items():print(k,round(v[0],4),*v[1:])
for x in sorted(issues,key=lambda a:a[1])[:24]:print(x)
g=[track(j*PITCH)[:2]for j in range(1,13)]
near=min(math.dist(track(t)[:2],track(t+PITCH)[:2])for t in np.linspace(0,LENGTH,1821))
straight=min(hypot(x,z-max(FRONT,min(FAR,z))) for x,z in g)
duplex=min(hypot(x,z-TABLE)-SWING for x,z in g)
gaps=[round(h-2*RIM,4)for h in (near,straight,duplex,SWING*2)]
print('two load clearances (index/pull/turn/beam)',*gaps)
assert not issues and min(gaps)>0
