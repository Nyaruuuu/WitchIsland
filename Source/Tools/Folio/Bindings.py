"""Render the folio cues. Python 3 + numpy, no DAW or network at build time.
All cuts, grains and resonances below use the 48 kHz Sound recordings.
"""
import sys
import numpy as np
import wave
from pathlib import Path
p=Path(__file__).resolve().parents[2]
src=p/'Inputs/Audio/Folio'
# --paper only updates the six book sounds. It can be called without the
# older sources when working in an isolated copy of the art tools.
out=p/'Assets/WitchIsland/Windows/Resources/Folio'
if '--preview' in sys.argv:out=p/'Logs/Paper'
out.mkdir(parents=True,exist_ok=True)
rate=48000
def read(name):
    with wave.open(str(src/(name+'.wav'))) as f:
        assert f.getframerate()==rate and f.getsampwidth()==2 and f.getnchannels()==2
        return np.frombuffer(f.readframes(f.getnframes()),'<i2').astype(float).reshape(-1,2)/32768

def cut(x,ms,end):
    a=x[ms*48:end*48].copy()
    a-=a.mean(axis=0)
    a[:52]*=np.linspace(0,1,52)[:,None]
    a[-770:]*=np.linspace(1,0,770)[:,None]**2
    return a/np.max(abs(a))
def layer(s,ms,level,speed=1,pan=0,damp=0,rev=False):
    if rev:s=s[::-1]
    samples=np.arange(len(s))
    t=np.arange(0,len(s)-1,speed)
    sound=np.array([np.interp(t,samples,c) for c in s.T]).T
    # Light crossfeed and soft damping on the leather and speed-shifted layers.
    sound=.84*sound+.16*sound.mean(axis=1)[:,None]
    for _ in range(damp):sound[1:]=.44*sound[1:]+.56*sound[:-1]
    return ms*48,sound*level*np.sqrt([1-pan,1+pan])
def cue(name,seconds,peak,*pairs):
    a=np.zeros((round(rate*seconds),2))
    for start,layer in pairs:
        length=min(len(a)-start,len(layer))
        a[start:start+length]+=layer[:length]
    a[:72]*=np.linspace(0,1,72)[:,None]
    n=min(len(a)//4,9800)
    a[-n:]*=(.5+.5*np.cos(np.linspace(0,np.pi,n)))[:,None]
    a=np.tanh(a*1.12)
    a*=peak/np.max(abs(a))
    print(name,len(a),round(20*np.log10(np.max(abs(a))),2),round(10*np.log10(np.mean(a*a)),2))
    with wave.open(str(out/('Ui'+name+'.wav')),'wb') as f:
        f.setparams((2,2,rate,0,'NONE','NONE'))
        f.writeframes(np.round(a*32767).astype('<i2').tobytes())
L=layer
# Use only original close-mic book recordings for all six animation events.
# The two covers, the paper fan and the resting block must not ring like UI
# buttons. Transients from old Key, Vessel and Bindings stay on other actions.
spine,leaf,boards=map(read,('Spine','Leaf','Boards'))
def book(x,lo,hi,compression=1.0,fade=11):
    a=x[48*lo:48*hi].copy()
    a-=a.mean(axis=0)
    # A narrow pop at a paper edge must not swallow the surrounding rustle.
    # Soft round it before mixing; leave contact weight on the boards.
    a/=np.max(abs(a))
    if compression>1:
        a=np.tanh(a*compression)/np.tanh(compression)
    a[:240]*=np.sin(np.linspace(0,np.pi/2,240))[:,None]**2
    a[-fade*48:]*=np.cos(np.linspace(0,np.pi/2,fade*48))[:,None]**2
    return a
def sound(name,ms,level,*pairs):
    x=np.zeros((48*ms,2))
    for start,a in pairs:
        assert start+len(a)<=len(x), (name,start/48,len(a)/48)
        x[start:start+len(a)]+=a
    smooth=np.hanning(11);smooth/=smooth.sum()
    # Tame only the very sharpest high frequencies of dry paper.
    x=.67*x+.33*np.column_stack([np.convolve(v,smooth,'same') for v in x.T])
    x=np.tanh(1.32*x)
    x*=level/np.max(abs(x))
    x[:72]*=np.linspace(0,1,72)[:,None]
    with wave.open(str(out/('Ui'+name+'.wav')),'wb') as f:
        f.setparams((2,2,rate,0,'NONE','NONE'))
        f.writeframes(np.round(x*32767).astype('<i2').tobytes())
    print(name,ms,"ms peak %.1f dBFS rms %.1f dBFS at %.1f ms"%(
       20*np.log10(np.max(abs(x))),10*np.log10(np.mean(x*x)),np.argmax(np.max(abs(x),axis=1))/48))

# Book rises at t=0. At 22.6% the leaves start to separate. At 85.2%
# they come to rest. These are independent samples so Tab can reverse.
sound('Open',211,.332,L(book(spine,452,646,2.1,19),0,.44,1.05,-.07),
      L(book(leaf,238,346,1.3),7,.31,.92,.08,1))
sound('Unfold',454,.54,L(book(spine,621,1040,3.9,34),0,.72,.96,.035,1),
      L(book(leaf,2432,2680,2.1,21),104,.24,1.03,-.15),
      L(book(leaf,587,798,5.7,17),237,.23,1.08,.19,1))
sound('Settle',208,.385,L(book(spine,1100,1283,1.1,36),0,.41,.93,-.025),
      L(book(spine,907,1039,1.6),20,.11,.95,.14))
# A single sheet. The corner catches, the leaf passes vertical, and the
# edge brushes the stack. Only the soft tail outlasts the 287 ms gesture.
def sweep():
    a=book(leaf,564,819,3.6,26)
    # The very edge of this thin sheet snaps against the microphone.
    # Pull down that 8 ms impulse, keep the broad sound of paper moving.
    t=np.arange(len(a))/48+564
    a*=np.interp(t,[564,590,660,688,692,699,703,719,819],
                 [.56,.99,.93,.63,.095,.095,.5,1.13,1.18])[:,None]
    a/=np.max(abs(a))
    pan=np.linspace(.21,-.21,len(a))
    return a*np.sqrt(np.stack((1-pan,1+pan),axis=1))
sound('Leaf',333,.45,L(sweep(),5,.48,.79,.02,1),
      L(book(leaf,2407,2554,1.9),0,.18,1.16,.19),
      L(book(leaf,2698,2787,2.46,9),42,.17,.83,.07,1),
      L(book(leaf,2802,2899,1.5),214,.23,.88,-.19,1))
# Closing the two covers compresses air through the text block. The final
# contact is the actual sustained board-to-paper hit, with no fake latch.
sound('Close',363,.317,L(book(leaf,2421,2667,2.3,16),0,.245,1.027,.035),
      L(book(boards,510,707,1.24,4),98,.392,.765,-.05),
      L(book(spine,578,712,3.3,12),97,.19,.885,.09,1))
sound('Latch',267,.492,L(book(boards,695,940,1.08,32),0,.76,1.00),
      L(book(leaf,696,822,1.3),6,.105,.902,-.055))

if "--paper" in sys.argv:raise SystemExit(0)

# Dialogs, arrival, focus and sliders use the established six cues.
b,k=read('Bindings'),read('Key')
v=read('Vessel')
rim=cut(v,98,1880)
airway=cut(v,2380,2970)
bell=cut(v,3610,5200)
paper=cut(b,1317,1530)
fan=cut(b,2723,3408)
short=cut(b,2907,3198)
leather=cut(b,5053,5360)
weight=cut(b,6843,7011)
tick=cut(k,120,242)
glass=cut(k,1258,1384)
lock=cut(k,2590,2800)
air=cut(k,4195,4548)
knock=cut(k,6028,6218)
cue('Focus',.092,.27,L(tick,1,.55,1.27,0,2),L(knock,0,.54,1.62),L(glass,10,.24,1.14))
cue('Adjust',.069,.205,L(knock,0,.7,2.16),L(tick,0,.5,.99,0,3))
cue('Select',.421,.49,L(bell,13,.195,1.1),L(weight,0,.56,1.06),L(paper,10,.41,1.11,-.25),
    L(lock,18,.46,.98,.16),L(glass,75,.17,.75),L(leather,0,.51,1.17,0,3))
cue('Back',.26,.41,L(airway,0,.205,1.7,.01,2,True),L(paper,0,.46,1.23,.14),L(knock,5,.58,1.12),L(tick,37,.21,.68,-.11,3))
cue('Stamp',.461,.53,L(rim,24,.164,1.11),L(leather,0,.74,1.25),L(weight,8,.78,.89),L(lock,20,.24,.95),L(knock,0,.33,.87))
cue('Travel',1.092,.554,L(bell,161,.237,.813),L(airway,2,.21,1.47,-.21),L(lock,0,.65,.81),L(short,1,.47,1.24,-.24,2),L(air,12,.3,.86,.15),
    L(leather,129,.68,.76,0,2),L(glass,226,.09,.56,-.25),L(air,70,.22,.67,-.23,3))
