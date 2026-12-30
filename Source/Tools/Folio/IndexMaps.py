"""Bind the desktop survey to the map. Python 3.11 or newer.
The survey is read from Logs/Folio inside the project.
--prepare only writes in.tsv to feed FolioSurvey.Check.
--relabel transfers label anchors only, using the existing Atlas.json.
"""
import csv,json,struct,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2]
out=root/'Assets/WitchIsland/Windows/Resources/Folio'
gr=root/'Logs/Folio'
gr.mkdir(parents=True,exist_ok=True)
def lines(name):
    for row in (root/'Inputs/Folio'/name).read_text(encoding='utf8').splitlines():
        if row.strip() and not row.startswith('#'):yield row.split()
places=list(lines('Locations.txt'))
if '--relabel' in sys.argv:
    target=out/'Atlas.json'
    atlas=json.loads(target.read_bytes())
    pins={pin['id']:pin for page in atlas['pages'] for pin in page['places']}
    for k,i,title,x,z,yaw,y,r,lx,ly in places:
        pin=pins.pop(k+'.'+i)
        if (pin['name'],pin['plan'],pin['yaw'])!=(title,k,float(yaw)):
            raise ValueError('Landing definitions changed. Run the survey for '+k+'.'+i)
        pin.update(lx=int(lx),ly=int(ly))
    if pins:raise ValueError('Missing destinations: '+str(sorted(pins)))
    target.write_bytes((json.dumps(atlas,ensure_ascii=False,indent=2)+'\n').encode('utf8'))
    print('Relabelled',len(places),'locations. The survey data is unchanged.')
    sys.exit(0)
if '--prepare' in sys.argv:
    with (gr/'in.tsv').open('w',encoding='utf-8',newline='') as t:
        put=csv.writer(t,delimiter='\t',lineterminator='\n').writerow
        for k,i,title,x,z,yaw,y,r,lx,ly in places:
            put((k+'.'+i,x,y,z,r,'1.95' if k=='Isle' else 1,5 if k in ('Isle','Gardens') else 1.4))
    sys.exit(0)
with (gr/'out.tsv').open(encoding='utf-8-sig')as f:found={e['id']:e for e in csv.DictReader(f,delimiter='\t')}
pages=[]
parts={}
def project(p,x,z):
    return p['left']+(x-p['west'])*p['scale'],p['top']+(p['north']-z)*p['scale']
for key,n,title,l,t,scale,west,north,width,height in lines('Sheets.txt'):
    n=int(n)
    if n==len(pages):pages.append(dict(title=title,plans=[],places=[]))
    part=dict(key=key,left=float(l),top=float(t),scale=float(scale),west=float(west),north=float(north),width=float(width),depth=float(height))
    parts[key]=(n,part)
    pages[n]['plans'].append(part)
    assert pages[n]['title']==title
    if key not in ('Isle','Gardens'):
        with (gr/(key+'.grid')).open('rb')as file:gx,gy,x,z,y,r=struct.unpack('<iiffff',file.read(24))
        assert abs(x-float(west))<.01 and abs(z-float(north))<.01 and abs(gx*r-float(width))<.07 and abs(gy*r-float(height))<.07,key
for k,i,title,x,z,yaw,y,r,lx,ly in places:
    n,p=parts[k]
    dest=found[k+'.'+i]
    assert dest['clear']=='1',dest
    x,y,z=[float(dest[v]) for v in 'xyz']
    tx,ty=project(p,x,z)
    assert 50<=tx<1868 and 110<=ty<=830,(title,tx,ty)
    pages[n]['places'].append(dict(id=dest['id'],name=title,plan=k,x=x,y=y,z=z,yaw=float(yaw),lx=int(lx),ly=int(ly)))
print('Locations by sheet:',[len(p['places'])for p in pages])
out.mkdir(parents=True,exist_ok=True)
(out/'Atlas.json').write_bytes((json.dumps(dict(pages=pages),ensure_ascii=False,indent=2)+'\n').encode('utf8'))
