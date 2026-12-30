using System.Threading;
using UnityEngine;

// A single linked-channel ceiling at -1.35 dB, downstream of spatialization.
// The user-owned listener gain and the system mixer remain untouched.
[DisallowMultipleComponent]
public sealed class IslandLimiter : MonoBehaviour
{
    const float MaxValue=.856052f;
    float gain=1f;
    volatile float release;
    // The study reads only completed blocks. A fresh counter per segment
    // keeps late callbacks from the previous segment out of the next one.
    // There is no audio storage, allocation, logging or wait on the DSP thread.
    internal sealed class Counter
    {
        internal struct Result
        {
            internal long frames,samples,invalid,leading,gap,gapAt;
            internal long quiet=>leading>gap?leading:gap;
            internal int blocks;
            internal float peak;
            internal double energy,left,right;
        }
        readonly Result[] slots=new Result[2];
        long run;
        int published;
        internal void Measure(float[] data,int channels)
        {
            int current=published;
            var next=slots[current&1];
            next.blocks++;
            for(int j=0;j+channels<=data.Length;j+=channels)
            {
                float top=0;
                for(int side=0;side<channels;side++)
                {
                    float x=data[j+side];
                    if(float.IsNaN(x)||float.IsInfinity(x)){next.invalid++;continue;}
                    double energy=(double)x*x;
                    next.energy+=energy;
                    if(side==0)next.left+=energy;
                    else if(side==1)next.right+=energy;
                    if(x<0)x=-x;
                    if(x>top)top=x;
                }
                if(top>next.peak)next.peak=top;
                run=top<1e-6f?run+1:0;
                if(run>0)
                {
                    if(next.leading==next.frames)next.leading++;
                    else if(run>next.gap)
                    {
                        next.gap=run;
                        next.gapAt=next.frames+1-run;
                    }
                }
                next.frames++;
                next.samples+=channels;
            }
            slots[(current+1)&1]=next;
            Volatile.Write(ref published,current+1);
        }
        internal Result Read()
        {
            while(true)
            {
                int version=Volatile.Read(ref published);
                var result=slots[version&1];
                Thread.MemoryBarrier();
                if(version==Volatile.Read(ref published))return result;
            }
        }
    }
    internal volatile Counter study,continuous;
    void Awake()=>Configure(AudioSettings.outputSampleRate);
    internal void Configure(int rate)=>release=Mathf.Exp(-1f/(.173f*Mathf.Max(8000,rate)));
    void OnAudioFilterRead(float[] data,int channels)
    {
        if(channels<1)return;
        var counter=study;
        var all=continuous;
        float tail=release;
        for(int j=0;j+channels<=data.Length;j+=channels)
        {
            float peak=0;
            for(int i=0;i<channels;i++)
            {
                float value=data[j+i];if(value<0)value=-value;
                if(value>peak)peak=value;
            }
            float target=peak>MaxValue?MaxValue/peak:1f;
            float rise=1f+(gain-1f)*tail;
            gain=target<rise?target:rise;
            for(int i=0;i<channels;i++)data[j+i]*=gain;
        }
        counter?.Measure(data,channels);
        all?.Measure(data,channels);
    }
}
