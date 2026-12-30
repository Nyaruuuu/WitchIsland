"""Validate the external profile list and optionally bind it into Catalogue.json.
This command only edits 'people'. Other chapters retain their existing values.
"""
import argparse
import json
from pathlib import Path, PurePosixPath
import re
root=Path(__file__).resolve().parents[2]
inputs=root/'Inputs/Folio'
resources=root/'Assets/WitchIsland/Windows/Resources/Folio'
target=resources/'Catalogue.json'

def validate(people,folder=resources):
    if not isinstance(people,list):raise ValueError('Profiles.json must be an array')
    used=set()
    for i,e in enumerate(people,1):
        if not isinstance(e,dict) or not all(isinstance(e.get(k),str) for k in ('id','title','body','portrait','colour')):
            raise ValueError(f'Entry {i} needs id, title, body, portrait and colour strings')
        key=e['id']
        if not key.strip() or key in used or not e['title'].strip():
            raise ValueError(f'Entry {i} needs a distinct id and a title')
        used.add(key)
        if e['colour'] and not re.fullmatch(r'[a-fA-F0-9]{6}([a-fA-F0-9]{2})?',e['colour']):
            raise ValueError(f'Entry {i}: use RRGGBB or RRGGBBAA without #')
        if e['portrait']:
            name=e['portrait']
            if '\\' in name or ':' in name or name.startswith('/') or any(t in ('','.','..') for t in name.split('/')):
                raise ValueError(f'Entry {i}: invalid resource name')
            stem=folder/PurePosixPath(name)
            if not stem.resolve().is_relative_to(folder.resolve()):raise ValueError('Resource outside Folio')
            if not stem.parent.is_dir() or not any(t.is_file() and t.stem==stem.name and t.suffix.lower() in ('.png','.jpg','.jpeg','.tga','.psd','.tif','.tiff','.bmp') for t in stem.parent.iterdir()):
                raise ValueError(f'Entry {i}: an imported image is required for {name}')
    return people

def bind(catalogue,people):
    if not all(isinstance(catalogue.get(section),list) for section in ('rules','notes','evidence','people')):
        raise ValueError('Check the four lists in Catalogue.json')
    return {**catalogue,'people':people}

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write',action='store_true',help='Apply Profiles.json to the people array')
    args=parser.parse_args()
    entries=validate(json.loads((inputs/'Profiles.json').read_bytes()))
    catalogue=json.loads(target.read_bytes())
    merged=bind(catalogue,entries)
    if merged!=catalogue:
        if not args.write:raise SystemExit('Profiles differ. Pass --write to apply the source list.')
        target.write_text(json.dumps(merged,indent=2,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')
    print('Profiles OK:',len(entries))
