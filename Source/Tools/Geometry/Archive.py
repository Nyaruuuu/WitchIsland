"""Round-trip the architecture and collision archives used by the Unity importers.
Run in a separate directory outside Assets. Uses only Python 3.11+ standard library.
"""
import argparse
from array import array
import json
from math import isfinite
from pathlib import Path
import struct
import sys
import zlib

ARCHIVE={b'ROSE0061':'.rosemesh',b'WIRANGE1':'.wispan',b'WIPAGE01':'.wipage'}
MAX_BLOCK=256*1024*1024

def check(ok,message):
    if not ok:raise ValueError(message)

def layout(magic,header):
    check(magic in ARCHIVE,'Unknown archive version')
    if magic==b'WIPAGE01':
        if not header['rows']:
            check(header['width']==2048 and 0<header['height']<=4096,'Invalid endpoint texture')
            return [(header['width']*header['height']*16,)]
        blocks=[]
        for row in header['rows']:
            n,q,ends=row['nv'],row['offsets'],row['ends']
            check(1<=n<=65534 and 2<=len(ends)<=4 and ends[-1]==0 and len(q)==len(ends)+1,row['path'])
            check(q[0]==0 and all(0<=a<b and b%3==0 for a,b in zip(q,q[1:])) and 2*q[-1]<=MAX_BLOCK,row['path'])
            check(all(0<=a<b for a,b in zip([0]+ends,ends[:-1])),row['path'])
            check(len(row['bounds'])==6 and all(isfinite(v) for v in row['bounds']),row['path'])
            blocks.append((n*36,2*q[-1]))
        return blocks
    seen=set()
    blocks=[]
    for e in header['rows']:
        label=e['label']
        check(label and label not in seen,'Repeated or missing mesh label')
        seen.add(label)
        n,k,s,f=e['nv'],e['ni'],e['stride'],e['flags']
        check(all(type(v) is int for v in (n,k,s,f)) and 0<=f<=31 and k>0 and k%3==0 and n>0,label)
        expected=12 if f&16 else (32 if f&1 else 28)+(4 if f&2 else 0)+(12 if f&4 else 0)+(8 if f&8 else 0)
        check(s==expected,'Incorrect stride for '+label)
        b=e['bounds']
        check(len(b)==6 and all(isfinite(t) for t in b) and all(x<=y for x,y in zip(b[:3],b[3:])),label)
        parts=e['submeshes']
        check(sum(parts)==k and all(type(i) is int and i>=0 and i%3==0 for i in parts),label)
        if magic==b'WIRANGE1':check(f==1 and len(parts)==2 and parts[0]>0,label)
        size=(n*s,k*(4 if n>65534 else 2))
        check(max(size)<=MAX_BLOCK,'Block too large')
        blocks.append(size)
    return blocks

def parse(f):
    with f.open('rb') as stream:
        magic,size=struct.unpack('<8sI',stream.read(12))
        check(magic in ARCHIVE and 0<size<=8*1024*1024,'Invalid header')
        header=json.loads(stream.read(size))
        layout(magic,header)
        return magic,header

def unpack(src,dst):
    magic,head=parse(src)
    lengths=layout(magic,head)
    dst.mkdir(parents=True,exist_ok=False)
    (dst/'header.json').write_text(json.dumps(dict(magic=magic.decode(),**head),indent=2,ensure_ascii=False)+'\n','utf8')
    with src.open('rb') as f:
        f.seek(8)
        f.seek(struct.unpack('<I',f.read(4))[0],1)
        dec=zlib.decompressobj(-15)
        for i,pair in enumerate(lengths):
            for name,n in zip(('vertices','indices'),pair):
                with (dst/f'{i:05}.{name}').open('xb') as out:
                    while n:
                        b=dec.unconsumed_tail or f.read(65536)
                        raw=dec.decompress(b,min(n,1048576))
                        check(raw or b,'Truncated archive')
                        out.write(raw)
                        n-=len(raw)
        check(not dec.decompress(dec.unconsumed_tail+f.read()) and dec.eof and not dec.unused_data,'Trailing or missing data')
    print(f'{len(lengths)} meshes written to {dst}')

def folder(src):
    head=json.loads((src/'header.json').read_bytes())
    magic=head.pop('magic').encode()
    return magic,head,layout(magic,head)

def getblock(path,n):
    check(not path.is_symlink() and path.stat().st_size==n,'Invalid block '+path.name)
    return path.read_bytes()

def indices(data,n):
    v=array('I' if n>65534 else 'H')
    v.frombytes(data)
    if sys.byteorder!='little': v.byteswap()
    check(max(v)<n,'Index out of range')
    return v

def pack(src,dst):
    magic,head,lengths=folder(src)
    check(dst.suffix.lower()==ARCHIVE[magic],'Use the original file type')
    meta=json.dumps(head,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
    check(len(meta)<=(1 if magic==b'WIPAGE01' else 8)*1024*1024,'Header too large')
    with dst.open('xb') as f:
        f.write(struct.pack('<8sI',magic,len(meta))+meta)
        c=zlib.compressobj(6,zlib.DEFLATED,-15)
        for i,pair in enumerate(lengths):
            nv=pair[0]
            f.write(c.compress(getblock(src/f'{i:05}.vertices',nv)))
            if len(pair)==1:continue
            data=getblock(src/f'{i:05}.indices',pair[1])
            indices(data,head['rows'][i]['nv'])
            f.write(c.compress(data))
        f.write(c.flush())
    print(f'{len(lengths)} meshes packed in {dst}')

def obj(src,i,dst,update):
    magic,head,parts=folder(src)
    check(0<=i<len(head['rows']),'Unknown mesh number')
    row=head['rows'][i]
    nv,ni=parts[i]
    vf=src/f'{i:05}.vertices'
    vertices=bytearray(getblock(vf,nv))
    triangles=indices(getblock(src/f'{i:05}.indices',ni),row['nv'])
    stride=36 if magic==b'WIPAGE01' else row['stride']
    if not update:
        with dst.open('x',encoding='utf8',newline='\n') as f:
            f.write('# Local XYZ, meters. Preserve vertex order, faces and winding.\n')
            for offset in range(0,nv,stride):
                f.write('v %.9g %.9g %.9g\n'%struct.unpack_from('<fff',vertices,offset))
            for j in range(0,len(triangles),3):
                f.write('f %d %d %d\n'%tuple(k+1 for k in triangles[j:j+3]))
        return
    lower=[float('inf')]*3
    upper=[-float('inf')]*3
    count=faces=0
    for line in dst.read_text('utf8').splitlines():
        fields=line.split('#')[0].split()
        if not fields:continue
        if fields[0]=='v':
            xyz=[float(k) for k in fields[1:4]]
            check(len(xyz)==3 and all(isfinite(k) for k in xyz),'Invalid coordinate')
            struct.pack_into('<fff',vertices,count*stride,*xyz)
            lower=list(map(min,lower,xyz))
            upper=list(map(max,upper,xyz))
            count+=1
        elif fields[0]=='f':
            check(len(fields)==4 and [int(k.split('/')[0])-1 for k in fields[1:]]==list(triangles[faces:faces+3]),'Topology or vertex order changed')
            faces+=3
    check(count==row['nv'] and faces==len(triangles),'Missing positions or triangles')
    if vertices==vf.read_bytes():
        print('Positions unchanged')
        return
    row['bounds']=lower+upper
    vf.write_bytes(vertices)
    (src/'header.json').write_text(json.dumps(dict(magic=magic.decode(),**head),ensure_ascii=False,indent=2)+'\n','utf8')
    print('Updated XYZ and local bounds in the unpacked files. Normals and other channels are unchanged.')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    sub=parser.add_subparsers(dest='action',required=True)
    for op in ('list','unpack','pack','obj','apply'):
        q=sub.add_parser(op)
        q.add_argument('source',type=Path)
        if op in ('obj','apply'):q.add_argument('number',type=int)
        if op!='list':q.add_argument('target',type=Path)
    args=parser.parse_args()
    if args.action=='list':
        _,header=parse(args.source)
        if not header['rows']:print('Endpoints RGBAFloat',header['width'],header['height'])
        for i,row in enumerate(header['rows']):
            count=row['offsets'][-1] if 'offsets' in row else row['ni']
            print(i,row['label'],row['nv'],count//3)
    elif args.action=='unpack':unpack(args.source,args.target)
    elif args.action=='pack':pack(args.source,args.target)
    else:obj(args.source,args.number,args.target,args.action=='apply')
