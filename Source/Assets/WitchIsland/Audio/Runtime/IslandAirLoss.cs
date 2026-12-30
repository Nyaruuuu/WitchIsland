using System;
using System.Threading;
using UnityEngine;
using Stopwatch=System.Diagnostics.Stopwatch;

// The original 3D sources apply a high shelf before room sends. A plain
// low pass would also remove the residual treble from close metal latches.
// Only active distance-filtered voices need this stage. The source, mixer,
// spatialization, occlusion, duct filters and reverb stay native to Unity.
[DisallowMultipleComponent]
public sealed class IslandAirLoss : MonoBehaviour
{
    // Bilinear high shelf at Q=1, in terms of k=tan(pi*Hz/sampleRate).
    // Godot 4.8 uses its linear attenuation directly as the shelf midpoint
    // gain A. At Nyquist the amplitude therefore approaches A squared.
    internal struct Shelf
    {
        internal float b0,b1,b2,a1,a2;
        internal static Shelf Create(double k,double db)
        {
            double a=Math.Pow(10,-db*.05),k2=k*k,t=k*Math.Sqrt(a);
            double norm=1/(1+a*k2+t);
            return new Shelf {
                b0=(float)(a*(a+k2+t)*norm),
                b1=(float)(2*a*(k2-a)*norm),
                b2=(float)(a*(a+k2-t)*norm),
                a1=(float)(2*(a*k2-1)*norm),
                a2=(float)((1+a*k2-t)*norm)
            };
        }
        internal Shelf Delta(Shelf goal,float amount)=>new Shelf {
            b0=(goal.b0-b0)*amount,b1=(goal.b1-b1)*amount,b2=(goal.b2-b2)*amount,
            a1=(goal.a1-a1)*amount,a2=(goal.a2-a2)*amount
        };
    }

    // Timing is attached only by the internal study. Do not allocate,
    // call the engine, lock or log inside OnAudioFilterRead.
    internal sealed class Cost
    {
        internal long ticks,samples,blocks;
    }
    internal static volatile Cost study;
    readonly float[] z1=new float[8],z2=new float[8];
    double roomK,doorK;
    volatile int requestedRate=48000;
    int rate;
    volatile float amount;
    volatile int start;
    int active,layout;
    float prior;
    Shelf current;

    void Awake()=>Configure(AudioSettings.outputSampleRate);
    internal void Configure(int sampleRate)
    {
        requestedRate=Math.Max(8000,sampleRate);
        start++;
    }
    internal void Set(float gain,bool door,bool onset)
    {
        // One atomic float carries both the shape and the attenuation.
        amount=(door?-9:24)*(1-Mathf.Clamp01(gain));
        if(onset)start++;
    }
    void OnAudioFilterRead(float[] data,int channels)
    {
        if(channels<1||channels>8||data.Length<channels)return;
        var probe=study;
        long begin=probe==null?0:Stopwatch.GetTimestamp();
        int command=start;
        float loss=amount;
        int output=requestedRate;
        bool reset=command!=active||layout!=channels||rate!=output;
        if(rate!=output)
        {
            // Only this thread owns the double coefficients and history.
            rate=output;
            roomK=Math.Tan(Math.PI*Math.Min(.45,5000.0/rate));
            doorK=Math.Tan(Math.PI*Math.Min(.45,7460.0/rate));
        }
        bool steady=!reset&&Math.Abs(loss-prior)<.002f;
        if(steady)loss=prior;
        var goal=steady?current:Shelf.Create(loss<0?doorK:roomK,Math.Abs(loss));
        if(reset)
        {
            layout=channels;active=command;current=goal;
            for(int c=0;c<channels;c++)z1[c]=z2[c]=0;
        }
        // Smooth distance changes over one hardware block. A reused
        // source starts from its own target with a fresh filter history.
        var step=current.Delta(goal,(float)channels/data.Length);
        for(int c=0;c<channels;c++)
        {
            float h1=z1[c],h2=z2[c];
            var s=current;
            if(reset||steady)
            {
                for(int j=c;j<data.Length;j+=channels)
                {
                    float x=data[j],y=s.b0*x+h1;
                    h1=s.b1*x+h2-s.a1*y;
                    h2=s.b2*x-s.a2*y;
                    data[j]=y;
                }
            }
            else
            {
                for(int j=c;j<data.Length;j+=channels)
                {
                    float x=data[j],y=s.b0*x+h1;
                    h1=s.b1*x+h2-s.a1*y;
                    h2=s.b2*x-s.a2*y;
                    data[j]=y;
                    s.b0+=step.b0;s.b1+=step.b1;s.b2+=step.b2;
                    s.a1+=step.a1;s.a2+=step.a2;
                }
            }
            z1[c]=Math.Abs(h1)<1e-20f?0:h1;
            z2[c]=Math.Abs(h2)<1e-20f?0:h2;
        }
        current=goal;prior=loss;
        if(probe!=null)
        {
            Interlocked.Add(ref probe.ticks,Stopwatch.GetTimestamp()-begin);
            Interlocked.Add(ref probe.samples,data.Length);
            Interlocked.Increment(ref probe.blocks);
        }
    }
}
