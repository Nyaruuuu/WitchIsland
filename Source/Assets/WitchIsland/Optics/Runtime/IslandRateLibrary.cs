using System;
using System.Runtime.InteropServices;
using UnityEngine;
using UnityEngine.Experimental.Rendering;
using UnityEngine.Rendering;

// Only the Windows player host includes the DLL. The authoring project and
// VR scene have no native load path. One owner brackets the opaque camera.
public sealed class IslandRateLibrary : IDisposable
{
    const string Name = IslandRateEntry.Name;
    [DllImport(Name, CallingConvention=CallingConvention.StdCall, ExactSpelling=true)]
    static extern IntPtr WI_RateCallback();
    [DllImport(Name, CallingConvention=CallingConvention.StdCall, ExactSpelling=true)]
    static extern int WI_RateOpen(IntPtr texture,int width,int height,out int firstCode);
    [DllImport(Name, CallingConvention=CallingConvention.StdCall, ExactSpelling=true)]
    static extern int WI_RateRead(int ticket,out int nativeError,out int completed,
                                  out int targetWidth,out int targetHeight,out int samples);
    [DllImport(Name, CallingConvention=CallingConvention.StdCall, ExactSpelling=true)]
    static extern void WI_RateClose(int ticket);

    IntPtr callback;
    int id, first, status, error, frames, observedWidth, observedHeight, samples;
    bool unavailable;
    RenderTexture source;
    int width, height;

    // NVAPI capability checks run on Unity's render thread during the first
    // Begin. A successful Setup queues a candidate, not a completed frame.
    static bool Platform => !Application.isEditor && Application.isPlaying &&
        Application.platform==RuntimePlatform.WindowsPlayer && IntPtr.Size==8 &&
        SystemInfo.graphicsDeviceType==GraphicsDeviceType.Direct3D11 &&
        SystemInfo.graphicsDeviceVendorID==0x10de && SystemInfo.supportsComputeShaders &&
        SystemInfo.IsFormatSupported(GraphicsFormat.R8_UInt,GraphicsFormatUsage.LoadStore);
    public bool Available => !unavailable && Platform && (id<=0 || Read()>=0);
    public int Status => Read();
    public int LastError { get { Read(); return error; } }
    public int Frames { get { Read(); return frames; } }
    public int TargetWidth { get { Read(); return observedWidth; } }
    public int TargetHeight { get { Read(); return observedHeight; } }
    public int Samples { get { Read(); return samples; } }
    public string StatusText => Read() switch {
        0=>"closed", 1=>"awaiting first opaque pass", 2=>"shading opaque pass", 3=>"opaque pass complete",
        -1=>"Unity D3D11 interface unavailable", -2=>"invalid native texture or dimensions",
        -3=>"release queue busy", -4=>"device reset or expired ticket", -5=>"another rate owner is active",
        -6=>"invalid D3D11 texture", -7=>"unexpected tile layout", -8=>"texture belongs to another device",
        -9=>"no immediate context", -10=>"NVAPI unavailable", -11=>"NVAPI capabilities unavailable",
        -12=>"variable pixel shading unsupported", -13=>"rate grid allocation failed",
        -14=>"rate view creation failed", -15=>"no camera colour target",
        -16=>"camera colour target mismatch", -17=>"requires a single full-size viewport",
        -18=>"could not bind the rate view", -19=>"could not enable viewport rates",
        -20=>"could not reset rate state", -21=>"overlapping rate commands",
        -22=>"unsupported sample count", -23=>"not an NVIDIA adapter",
        -24=>"unsupported runtime or R8_UInt storage", -25=>"invalid rate texture",
        -26=>"native module or entry point unavailable", _=>"unknown rate state"
    };

    int Read()
    {
        if(id>0)
        {
            status=WI_RateRead(id,out error,out frames,out observedWidth,out observedHeight,out samples);
            if(status==-10 || status==-11 || status==-12 || status==-23) unavailable=true;
        }
        return status;
    }

    public bool Setup(RenderTexture previousRates,int width,int height)
    {
        if(id>0 && source && source==previousRates && source.IsCreated() &&
           this.width==width && this.height==height) return Read()>0;
        Close();
        frames=error=observedWidth=observedHeight=samples=0;
        if(unavailable || !Platform) { status=-24; return false; }
        if(!previousRates || !previousRates.IsCreated() || width<=0 || height<=0 ||
            width>16384 || height>16384 || previousRates.graphicsFormat!=GraphicsFormat.R8_UInt ||
            previousRates.dimension!=TextureDimension.Tex2D || previousRates.volumeDepth!=1 ||
            previousRates.antiAliasing!=1 || !previousRates.enableRandomWrite || previousRates.useMipMap ||
            previousRates.width!=(width+15)/16 || previousRates.height!=(height+15)/16)
        { status=-25; return false; }

        try
        {
            callback=WI_RateCallback();
            if(callback==IntPtr.Zero) { unavailable=true; status=-26; return false; }
            int token=WI_RateOpen(previousRates.GetNativeTexturePtr(),width,height,out first);
            if(token<=0) { status=token; return false; }
            id=token;
            source=previousRates;
            this.width=width;
            this.height=height;
            status=1;
            return true;
        }
        catch(Exception e) when(e is DllNotFoundException || e is EntryPointNotFoundException ||
                                e is BadImageFormatException)
        {
            status=-26;
            unavailable=true;
            Debug.LogWarning($"[Witch Island] {Name} unavailable ({e.GetType().Name}), retaining per-pixel shading.");
            return false;
        }
    }

    // The generation is passed by value. Neither the render texture nor a
    // managed address is embedded into an asynchronously replayable buffer.
    public void Begin(CommandBuffer cmd)
    {
        if(id>0) cmd.IssuePluginEventAndData(callback,first,new IntPtr(id));
    }
    public void End(CommandBuffer cmd)
    {
        if(id>0) cmd.IssuePluginEventAndData(callback,first+1,new IntPtr(id));
    }

    void Retire(int ticket)
    {
        WI_RateClose(ticket);
        using var cmd=new CommandBuffer { name="Island | release opaque shading rates" };
        cmd.IssuePluginEventAndData(callback,first+2,new IntPtr(ticket));
        Graphics.ExecuteCommandBuffer(cmd);
    }
    // The resize study has drained both receipt slots and unhooked the
    // camera. Retire the native generation but deliberately keep the old
    // managed ticket, just as after a BeforeReset device callback.
    internal void StudyExpire()
    {
        if(id>0 && IslandJourney.Flag("wi-study")) Retire(id);
    }

    // Remove the two command buffers before closing. A queued End remains
    // valid while retiring. The release event is also a final reset fence.
    public void Close()
    {
        if(id<=0) return;
        int ticket=id;
        Read();
        id=0;
        source=null;
        if(status>0) status=0;
        // -4 uniquely means the native owner no longer has this ticket.
        if(status!=-4) Retire(ticket);
    }
    public void Dispose() => Close();
}
