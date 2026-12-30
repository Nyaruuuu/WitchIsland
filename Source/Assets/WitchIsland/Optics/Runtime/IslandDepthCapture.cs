using System;
using System.Runtime.InteropServices;
using UnityEngine;
using UnityEngine.Rendering;

// Windows standalone only. This stays out of the editor, SDK scene and all
// auxiliary cameras. Nothing is loaded during import or shader compilation.
internal sealed class IslandDepthCapture
{
    const string Name=IslandDepthLibrary.Name;
    [DllImport(Name,CallingConvention=CallingConvention.StdCall)]
    static extern IntPtr WI_DepthCallback();
    [DllImport(Name,CallingConvention=CallingConvention.StdCall)]
    static extern int WI_DepthOpen(IntPtr target,float scale,float offset);
    [DllImport(Name,CallingConvention=CallingConvention.StdCall)]
    static extern int WI_DepthStatus(int ticket,out int format);
    [DllImport(Name,CallingConvention=CallingConvention.StdCall)]
    static extern void WI_DepthClose(int ticket);

    IntPtr callback;
    int ticket, reported, reportedFormat;
    bool failed;
    public int Status { get; private set; }
    public bool Available => !failed && !Application.isEditor &&
        Application.platform==RuntimePlatform.WindowsPlayer && IntPtr.Size==8 &&
        SystemInfo.graphicsDeviceType==GraphicsDeviceType.Direct3D11 &&
        SystemInfo.supportsComputeShaders &&
        SystemInfo.SupportsRandomWriteOnRenderTextureFormat(RenderTextureFormat.RFloat);

    public bool Open(RenderTexture metres,Vector4 z)
    {
        Close();
        if (!Available) return false;
        try
        {
            callback=WI_DepthCallback();
            int id=callback==IntPtr.Zero ? -7 : WI_DepthOpen(metres.GetNativeTexturePtr(),z.x,z.y);
            if (id>0)
            {
                ticket=id;
                Status=0;
                return true;
            }
            Status=id;
            Debug.LogWarning($"[Witch Island] D3D11 depth unavailable ({Name}, {id}). Preserving colour and glow.");
        }
        catch (Exception e) when (e is DllNotFoundException || e is EntryPointNotFoundException || e is BadImageFormatException)
        {
            Status=-8;
            Debug.LogWarning($"[Witch Island] D3D11 depth unavailable ({Name}, {e.GetType().Name}). Preserving colour and glow.");
        }
        failed=true;
        return false;
    }
    public void Record(CommandBuffer capture)
    {
        capture.IssuePluginEvent(callback,ticket);
    }
    public void Poll()
    {
        if (ticket<=0 || Status>0) return;
        Status=WI_DepthStatus(ticket,out int format);
        if (Status==0 || (reported==Status && reportedFormat==format)) return;
        reported=Status;
        reportedFormat=format;
        if (Status>0)
            Debug.Log($"[Witch Island] Opaque D3D11 depth {Name} DXGI={format} samples={Status}.");
        else
            Debug.LogWarning($"[Witch Island] D3D11 depth skipped ({Name}, status={Status}, DXGI={format}).");
    }
    public void Close()
    {
        if (ticket<=0) return;
        Poll();
        WI_DepthClose(ticket);
        ticket=0;
    }
}
