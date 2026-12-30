"""Regenerate the Windows-only assembly from the current performance rig.
Use python -I -B Cast.py to check; --write to update generated .bytes and .json."""
from pathlib import Path
import sys,runpy,json,hashlib,re,argparse,shutil,tempfile
here=Path(__file__).resolve().parent
root=here.parents[1]
sys.path.insert(0,str(here))
from Tribune import *
def fingerprint(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def draw():
    src=json.loads((root/'Inputs/Machinery/Motion.json').read_bytes())
    book=runpy.run_path(str(here.parent/'Machinery/OrreryPlan.py'))
    rows=book['plan'](src['dockets'])
    assert sorted(r['bay'] for r in rows)==list(range(-1,13)) and len(src['sweeps'])==621
    d=Drawing()
    shell(d);lift_parts(d,src);exchange(d)
    return d,rows
def drainage(tmp):
    # Preserve the original procedural ironwork, reflections, splashes and
    # foot contacts in the moved culvert without changing the shared shaders.
    for file,out in [('Depths_moss_s127','Conduit'),('Depths_flow_s128','ReturnFlow')]:
        src=root/f'Assets/WitchIsland/Art/Shaders/Architecture/{file}.shader'
        txt=src.read_text(encoding='utf-8-sig')
        txt=txt.replace('WitchIsland/Architecture/'+file,'WitchIsland/Windows/'+out)
        txt=txt.replace('#include "../','#include "../../Art/Shaders/')
        assert txt.count('wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;')==1
        txt=txt.replace('wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz;','wig_at=(WI_Mul(MODEL_MATRIX,float4(VERTEX,1.))).xyz; wig_at.z-=51.;')
        txt=txt.replace('CAMERA_POSITION_WORLD-wig_at','CAMERA_POSITION_WORLD-float3(0,0,51.)-wig_at')
        txt=txt.replace('WI_FootValue=actor.w>.5?p:_WI_visitor;','WI_FootValue=actor.w>.5?p:_WI_visitor; WI_FootValue.z-=51.;')
        (tmp/(out+'.shader')).write_text('// Coordinate variant made by Tools/Vault/Cast.py\n'+txt,encoding='utf8',newline='\n')
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--write',action='store_true')
    args=ap.parse_args()
    target=root/'Assets/WitchIsland/Windows/Orrery'
    d,rows=draw()
    totals=[(len(d.art[x['model']].idx)//3,x['zone'],x['model']) for x in d.parts]
    print('Full instance totals',sum(i for i,z,n in totals),'triangles. Gallery',sum(i for i,z,n in totals if z==8),'Store',sum(i for i,z,n in totals if z==9))
    print('Most detailed',sorted(set(totals),reverse=True)[:4])
    # Keep source data outside the import scanner while checking completeness.
    with tempfile.TemporaryDirectory(dir=here,prefix="cast_") as work:
        tmp=Path(work);d.save(tmp,rows);drainage(tmp)
        if args.write:target.mkdir(parents=True,exist_ok=True)
        for x in sorted(tmp.iterdir()):
            dst=target/x.name
            if dst.is_symlink() or not dst.resolve().is_relative_to(root):raise ValueError(dst)
            if not dst.is_file() or fingerprint(x)!=fingerprint(dst):
                if not args.write:raise ValueError('Recast '+x.name)
                shutil.copyfile(x,dst)
            print(x.name,dst.stat().st_size,fingerprint(dst))
    for j,a in enumerate(rows):
        print(j,a['id'],a['bay'],[round(t,5) for t in a['home']],round(a['turn'],6))
if __name__=='__main__':main()
