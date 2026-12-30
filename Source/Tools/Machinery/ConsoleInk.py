"""Draw the replacement control bank's smoked glass readout (Windows only).
Run with Pillow after a docket name edit. Use --write to update all fourteen labels.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import json
import struct
root=Path(__file__).resolve().parents[2]
out=root/'Assets/WitchIsland/Windows'
font=out/'Resources/Folio/NotoSerifSC-SemiBold.otf'
names=[t['name'] for t in json.loads((root/'Inputs/Machinery/Motion.json').read_text(encoding='utf-8'))['dockets']]
assert len(names)==14
# The glass is the only lettered surface. One R8 strip for each name.
image=Image.new('L',(512,1024))
ink=ImageDraw.Draw(image)
face=ImageFont.truetype(str(font),48)
for i,title in enumerate(names):
    a,b,c,d=ink.textbbox((0,0),title,font=face)
    assert d-b<60 and c-a<378
    ink.text((round(256-(c+a)/2),round(i*64+32-(b+d)/2)),title,255,font=face)
titles='\n'.join(names).encode('utf-8')
payload=image.transpose(Image.Transpose.FLIP_TOP_BOTTOM).tobytes()
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('--write',action='store_true')
args=parser.parse_args()
target=out/'ConsoleInk.bytes'
encoded=struct.pack('<i',len(titles))+titles+payload
if args.write:target.write_bytes(encoded)
if target.read_bytes()!=encoded:raise SystemExit('ConsoleInk differs. Check font rasterization and titles first.')
print('ConsoleInk OK')
