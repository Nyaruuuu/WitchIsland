using System.IO;
using System.Threading;
using UnityEngine;

// Optional in-player listening proof. Created ONLY by the dial audio study.
// This is the game's own listener chain, never a microphone or system audio.
[RequireComponent(typeof(AudioListener))]
public sealed class IslandDialPrint:MonoBehaviour
{
    short[] pcm;
    volatile bool ready;
    int count,rate;
    public void Begin(){
        rate=AudioSettings.outputSampleRate;
        if(rate<=0||rate>192000)throw new InvalidDataException("Unexpected mixer");
        pcm=new short[rate*2*150];
        ready=true;
    }
    void OnAudioFilterRead(float[] data,int channels)
    {
        if(!ready||channels<1)return;
        int n=count;
        for(int i=0;i+channels<=data.Length&&n<pcm.Length;i+=channels){
            float l=data[i],r=channels>1?data[i+1]:l;
            pcm[n++]=(short)(32767*(l< -1?-1:l>1?1:l));
            pcm[n++]=(short)(32767*(r< -1?-1:r>1?1:r));
        }
        Volatile.Write(ref count,n);
    }
    public void Save(string path){
        ready=false;
        int n=Volatile.Read(ref count);
        if(n>=pcm.Length)throw new InvalidDataException("Diagnostic recording truncated");
        if(n<rate*2)throw new InvalidDataException("Missing mixer audio");
        using var f=new BinaryWriter(new FileStream(path,FileMode.CreateNew,FileAccess.Write));
        f.Write(0x46464952);f.Write(36+n*2);f.Write(0x45564157);f.Write(0x20746d66);
        f.Write(16);f.Write((short)1);f.Write((short)2);f.Write(rate);f.Write(rate*4);
        f.Write((short)4);f.Write((short)16);f.Write(0x61746164);f.Write(n*2);
        var bytes=new byte[32768];
        for(int k=0;k<n*2;k+=bytes.Length){
            int size=System.Math.Min(n*2-k,bytes.Length);
            System.Buffer.BlockCopy(pcm,k,bytes,0,size);f.Write(bytes,0,size);
        }
    }
}
