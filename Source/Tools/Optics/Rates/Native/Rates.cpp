// Standalone game, D3D11, exclusive ownership of the optional rate state.
// No driver installation, device creation, render hooks, readback or overlays.
// Use only from the two paired events of the game's opaque camera commands.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <d3d11.h>
#include <nvapi.h>
#include "IUnityGraphics.h"
#include "IUnityGraphicsD3D11.h"
#include "RateBinding.h"

namespace {
constexpr UINT tileX=NV_VARIABLE_PIXEL_SHADING_TILE_WIDTH;
constexpr UINT tileY=NV_VARIABLE_PIXEL_SHADING_TILE_HEIGHT;
static_assert(tileX==16 && tileY==16 && NV_MAX_PIXEL_SHADING_RATES>=4,"Rate texture contract");
constexpr int startEvent=0, finishEvent=1, releaseEvent=2, eventCount=3;
static IUnityGraphics* gfx=nullptr;
static IUnityGraphicsD3D11* api=nullptr;
static int eventBase=-1, generation=1;
static bool nvLoaded=false;
static SRWLOCK gate=SRWLOCK_INIT;
struct Guard {
    Guard() noexcept { AcquireSRWLockExclusive(&gate); }
    ~Guard(){ ReleaseSRWLockExclusive(&gate); }
};
template<class T> void drop(T*& p) noexcept {
    if(p) p->Release();
    p=nullptr;
}
template<class T> struct Hold {
    T* p=nullptr;
    ~Hold(){ drop(p); }
    Hold()=default;
    Hold(const Hold&)=delete;
    Hold& operator=(const Hold&)=delete;
    T* operator->() const noexcept { return p; }
};

// Private vendor rate surfaces are device resources, not camera resources.
// A new Unity texture or MSAA mode can reuse the same exact tile extent.
// Transfer ownership instead of retaining a Unity texture in this pool.
struct Grid {
    UINT w=0,h=0;
    ID3D11Texture2D* pixels=nullptr;
    ID3D11NvShadingRateResourceView* view=nullptr;
};
constexpr unsigned gridCount=12;
static Grid grids[gridCount];
static unsigned recent=0;
static bool recover(ID3D11Device* device,UINT width,UINT height,ID3D11Texture2D*& pixels,
                    ID3D11NvShadingRateResourceView*& view) noexcept {
    for(auto& grid:grids) if(grid.pixels && grid.w==width && grid.h==height) {
        Hold<ID3D11Device> owner;
        grid.pixels->GetDevice(&owner.p);
        if(owner.p!=device)continue;
        pixels=grid.pixels;view=grid.view;grid=Grid{};
        return true;
    }
    return false;
}
static void park(UINT width,UINT height,ID3D11Texture2D*& pixels,
                 ID3D11NvShadingRateResourceView*& view) noexcept {
    Grid* save=nullptr;
    for(auto& grid:grids) if(!grid.pixels) {save=&grid;break;}
    if(!save) {
        save=&grids[recent++%gridCount];
        drop(save->view);
        drop(save->pixels);
    }
    *save=Grid{width,height,pixels,view};
    pixels=nullptr;view=nullptr;
}
static void releasePool() noexcept {
    for(auto& grid:grids) if(grid.pixels) {
        drop(grid.view);
        drop(grid.pixels);
        grid=Grid{};
    }
    recent=0;
}

struct Stream {
    int id=0, status=0, nativeError=0, frames=0;
    UINT width=0, height=0, observedW=0, observedH=0, samples=0;
    bool closing=false;
    ID3D11Resource* texture=nullptr;
    ID3D11Texture2D* isolated=nullptr;
    ID3D11NvShadingRateResourceView* rateView=nullptr;
    ID3D11DeviceContext* context=nullptr;
    wi::RateBinding binding;

    int view(bool on) const noexcept {
        return static_cast<int>(NvAPI_D3D11_RSSetShadingRateResourceView(context,on ? rateView : nullptr));
    }
    int viewport(bool on) const noexcept {
        NV_D3D11_VIEWPORT_SHADING_RATE_DESC item{};
        NV_D3D11_VIEWPORTS_SHADING_RATE_DESC table{};
        table.version=NV_D3D11_VIEWPORTS_SHADING_RATE_DESC_VER;
        // The documented zero count disables variable shading globally.
        // Never use the all-zero rate table: index 0 in the NV enum culls.
        if(on) {
            item.enableVariablePixelShadingRate=true;
            for(auto& entry:item.shadingRateTable) entry=NV_PIXEL_X1_PER_RASTER_PIXEL;
            item.shadingRateTable[1]=NV_PIXEL_X1_PER_2X1_RASTER_PIXELS;
            item.shadingRateTable[2]=NV_PIXEL_X1_PER_1X2_RASTER_PIXELS;
            item.shadingRateTable[3]=NV_PIXEL_X1_PER_2X2_RASTER_PIXELS;
            table.numViewports=1;
            table.pViewports=&item;
        }
        return static_cast<int>(NvAPI_D3D11_RSSetViewportsPixelShadingRates(context,&table));
    }

    bool unbind() noexcept {
        if(binding.live()) {
            if(!context || !binding.disable(*this)) {
                nativeError=binding.nativeError;
                status=-20;
                return false;
            }
        }
        drop(context);
        return true;
    }
    void dispose(bool shutdown=false,bool onRenderThread=true) noexcept {
        // Render events own the immediate context. The final process-unload
        // fallback releases references only; Unity may have stopped graphics.
        if(onRenderThread && !unbind() && !shutdown) return;
        drop(context);
        Hold<ID3D11Device> retiring;
        Hold<ID3D11DeviceContext> immediate;
        if(onRenderThread && isolated) {
            isolated->GetDevice(&retiring.p);
            if(retiring.p && SUCCEEDED(retiring->GetDeviceRemovedReason()))
                retiring->GetImmediateContext(&immediate.p);
        }
        bool completed=false;
        if(immediate.p) {
            // Close/reset only. Flush submits queued work but is asynchronous.
            // Retain the vendor view until the last opaque pass is complete.
            // Never clear Unity's pipeline or spin indefinitely on device loss.
            D3D11_QUERY_DESC desc{D3D11_QUERY_EVENT,0};
            Hold<ID3D11Query> fence;
            if(SUCCEEDED(retiring->CreateQuery(&desc,&fence.p)) && fence.p) {
                immediate->End(fence.p);
                immediate->Flush();
                const ULONGLONG start=GetTickCount64();
                BOOL done=FALSE;
                for(;;) {
                    HRESULT hr=immediate->GetData(fence.p,&done,sizeof(done),D3D11_ASYNC_GETDATA_DONOTFLUSH);
                    if(FAILED(hr) || (hr==S_OK && done) || GetTickCount64()-start>=250) {
                        completed=hr==S_OK && done;
                        break;
                    }
                    Sleep(1);
                }
            }
        }
        if(!shutdown && completed && status>0 && isolated && rateView)
            park(width,height,isolated,rateView);
        drop(rateView);
        drop(isolated);
        drop(texture);
        if(immediate.p) immediate->Flush(); // retire deferred D3D11 deletions
        drop(immediate.p);
        drop(retiring.p);
        *this=Stream{};
    }

    int prepare(ID3D11Device* device) noexcept {
        if(rateView) return 0;
        Hold<ID3D11Device> owner;
        texture->GetDevice(&owner.p);
        if(owner.p!=device) return -8;
        Hold<ID3D11Texture2D> tex;
        if(FAILED(texture->QueryInterface(__uuidof(ID3D11Texture2D),reinterpret_cast<void**>(&tex.p)))) return -6;
        D3D11_TEXTURE2D_DESC d{};
        tex->GetDesc(&d);
        constexpr UINT bind=D3D11_BIND_SHADER_RESOURCE | D3D11_BIND_UNORDERED_ACCESS;
        if(d.Width!=(width+tileX-1)/tileX || d.Height!=(height+tileY-1)/tileY ||
           d.ArraySize!=1 || d.MipLevels!=1 || d.SampleDesc.Count!=1 ||
           (d.BindFlags&bind)!=bind || d.Usage!=D3D11_USAGE_DEFAULT ||
           (d.Format!=DXGI_FORMAT_R8_UINT && d.Format!=DXGI_FORMAT_R8_TYPELESS)) return -7;

        Hold<IDXGIDevice> dxgi;
        Hold<IDXGIAdapter> adapter;
        DXGI_ADAPTER_DESC desc{};
        if(FAILED(device->QueryInterface(__uuidof(IDXGIDevice),reinterpret_cast<void**>(&dxgi.p))) ||
           FAILED(dxgi->GetAdapter(&adapter.p)) || FAILED(adapter->GetDesc(&desc)) ||
           desc.VendorId!=0x10de) return -23;
        if(!nvLoaded) {
            nativeError=static_cast<int>(NvAPI_Initialize());
            if(nativeError!=0) return -10;
            nvLoaded=true;
        }
        NV_D3D1x_GRAPHICS_CAPS caps{};
        nativeError=static_cast<int>(NvAPI_D3D1x_GetGraphicsCapabilities(device,NV_D3D1x_GRAPHICS_CAPS_VER,&caps));
        if(nativeError!=0) return -11;
        if(!caps.bVariablePixelRateShadingSupported) return -12;

        if(recover(device,width,height,isolated,rateView))return 0;
        // Isolate the application's compute UAV from the NVAPI resource view.
        // This copies only a one-byte tile grid (5,700 bytes at 1600x900).
        // No Unity SRV, UAV or render-target binding has to be removed.
        D3D11_TEXTURE2D_DESC isolatedDesc{};
        isolatedDesc.Width=d.Width;
        isolatedDesc.Height=d.Height;
        isolatedDesc.MipLevels=1;
        isolatedDesc.ArraySize=1;
        isolatedDesc.Format=DXGI_FORMAT_R8_UINT;
        isolatedDesc.SampleDesc.Count=1;
        isolatedDesc.Usage=D3D11_USAGE_DEFAULT;
        isolatedDesc.BindFlags=D3D11_BIND_SHADER_RESOURCE;
        HRESULT created=device->CreateTexture2D(&isolatedDesc,nullptr,&isolated);
        if(FAILED(created)){ nativeError=static_cast<int>(created); return -13; }
        NV_D3D11_SHADING_RATE_RESOURCE_VIEW_DESC viewDesc{};
        viewDesc.version=NV_D3D11_SHADING_RATE_RESOURCE_VIEW_DESC_VER;
        viewDesc.Format=DXGI_FORMAT_R8_UINT;
        viewDesc.ViewDimension=NV_SRRV_DIMENSION_TEXTURE2D;
        viewDesc.Texture2D.MipSlice=0;
        nativeError=static_cast<int>(NvAPI_D3D11_CreateShadingRateResourceView(device,isolated,&viewDesc,&rateView));
        if(nativeError!=0 || !rateView) return -14;
        return 0;
    }

    int checkTarget(ID3D11DeviceContext* ctx) noexcept {
        Hold<ID3D11RenderTargetView> color;
        ctx->OMGetRenderTargets(1,&color.p,nullptr);
        if(!color.p) return -15;
        Hold<ID3D11Resource> resource;
        color->GetResource(&resource.p);
        Hold<ID3D11Texture2D> target;
        if(!resource.p || FAILED(resource->QueryInterface(__uuidof(ID3D11Texture2D),reinterpret_cast<void**>(&target.p)))) return -15;
        D3D11_TEXTURE2D_DESC d{};
        target->GetDesc(&d);
        observedW=d.Width; observedH=d.Height; samples=d.SampleDesc.Count;
        D3D11_RENDER_TARGET_VIEW_DESC viewDesc{};
        color->GetDesc(&viewDesc);
        if(observedW!=width || observedH!=height || d.ArraySize!=1 ||
           !((viewDesc.ViewDimension==D3D11_RTV_DIMENSION_TEXTURE2D && viewDesc.Texture2D.MipSlice==0) ||
             viewDesc.ViewDimension==D3D11_RTV_DIMENSION_TEXTURE2DMS)) return -16;
        if(samples!=1 && samples!=2 && samples!=4) return -22;
        D3D11_VIEWPORT vp[D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE]{};
        UINT count=D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE;
        ctx->RSGetViewports(&count,vp);
        if(count!=1 || vp[0].TopLeftX!=0.f || vp[0].TopLeftY!=0.f ||
            vp[0].Width!=static_cast<float>(width) || vp[0].Height!=static_cast<float>(height)) return -17;
        return 0;
    }

    void begin() noexcept {
        if(binding.live()){ unbind(); status=-21; return; }
        if(closing || status<0) return;
        if(!gfx || !api || gfx->GetRenderer()!=kUnityGfxRendererD3D11 || !texture) { status=-1; return; }
        auto* device=api->GetDevice(); // Unity graphics interface: rendering thread only.
        if(!device) { status=-9; return; }
        device->GetImmediateContext(&context);
        if(!context){ status=-9; return; }
        int err=checkTarget(context);
        if(!err) err=prepare(device);
        if(err<0){ drop(context); status=err; return; }
        context->CopyResource(isolated,texture);
        status=binding.enable(*this);
        nativeError=binding.nativeError;
        if(status<0) unbind();
    }
    void finish() noexcept {
        if(!binding.live()) return;
        if(unbind() && status==2) {
            status=3;
            if(frames<0x7fffffff) ++frames;
        }
    }
};
static Stream streams[8];

static Stream* find(int id) noexcept {
    if(id>0) for(auto& s:streams) if(s.id==id) return &s;
    return nullptr;
}
static void unloadIdle() noexcept {
    if(!nvLoaded) return;
    for(auto& s:streams) if(s.id!=0) return;
    if(NvAPI_Unload()==NVAPI_OK) nvLoaded=false;
}
void UNITY_INTERFACE_API callback(int code,void* value) {
    Guard lock;
    // An integer generation, never a pointer. Old command buffers cannot
    // bind a newly allocated stream or access a destroyed C# object.
    int ticket=static_cast<int>(reinterpret_cast<INT_PTR>(value));
    Stream* s=find(ticket);
    if(!s) return;
    if(code==eventBase+startEvent) {
        if(s->closing) return;
        for(auto& earlier:streams) if(&earlier!=s && earlier.binding.live()) {
            s->status=-21; return;
        }
        s->begin();
    } else if(code==eventBase+finishEvent) {
        s->finish();
    } else if(code==eventBase+releaseEvent && s->closing) {
        s->dispose();
    }
}
void UNITY_INTERFACE_API onDevice(UnityGfxDeviceEventType type) {
    if(type==kUnityGfxDeviceEventBeforeReset || type==kUnityGfxDeviceEventShutdown) {
        Guard lock;
        for(auto& s:streams) if(s.id) s.dispose(true);
        // Player shutdown can end with this device event. No private D3D
        // references may depend on a subsequent UnityPluginUnload callback.
        releasePool();
    }
}
}

extern "C" {
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API UnityPluginLoad(IUnityInterfaces* interfaces) {
    gfx=interfaces->Get<IUnityGraphics>();
    api=interfaces->Get<IUnityGraphicsD3D11>();
    if(gfx && api) {
        eventBase=gfx->ReserveEventIDRange(eventCount);
        gfx->RegisterDeviceEventCallback(onDevice);
    }
}
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API UnityPluginUnload() {
    if(gfx && api) gfx->UnregisterDeviceEventCallback(onDevice);
    // Balance NVAPI initialization only when Unity unloads the plugin.
    // Never cycle the API while a camera, graphics device or reset is active.
    Guard lock;
    for(auto& s:streams) if(s.id) s.dispose(true,false);
    releasePool();
    unloadIdle();
    eventBase=-1; gfx=nullptr; api=nullptr;
}
UnityRenderingEventAndData UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_RateCallback() {
    return callback;
}
int UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_RateOpen(ID3D11Resource* texture,int width,int height,int* code) {
    Guard lock;
    if(!gfx || !api || eventBase<0 || gfx->GetRenderer()!=kUnityGfxRendererD3D11) return -1;
    if(!texture || !code || width<=0 || height<=0 || width>16384 || height>16384) return -2;
    for(auto& s:streams) if(s.id && !s.closing) return -5;
    for(auto& s:streams) if(!s.id) {
        if(generation==0x7fffffff) generation=1;
        s.id=generation++;
        s.status=1;
        s.width=static_cast<UINT>(width);
        s.height=static_cast<UINT>(height);
        s.texture=texture;
        s.texture->AddRef(); // Retain the Unity-owned resource until the queued release.
        *code=eventBase;
        return s.id;
    }
    return -3;
}
int UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_RateRead(int ticket,int* nativeCode,int* frames,
                                                           int* observedW,int* observedH,int* samples) {
    Guard lock;
    auto* s=find(ticket);
    if(!s) return -4;
    *nativeCode=s->nativeError;
    *frames=s->frames;
    *observedW=static_cast<int>(s->observedW);
    *observedH=static_cast<int>(s->observedH);
    *samples=static_cast<int>(s->samples);
    return s->status;
}
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_RateClose(int ticket) {
    Guard lock;
    if(auto* s=find(ticket)){
        s->closing=true;
    }
}
}
