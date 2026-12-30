// Windows x64 standalone player only. Uses the current Unity D3D11 render
// event, its active DSV, and an explicitly supplied Unity R32 output texture.
// Nothing here locates a window, swap chain, process, or graphics device.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <d3d11_1.h>
#include "IUnityGraphics.h"
#include "IUnityGraphicsD3D11.h"
#include "DepthKernel.inc"

namespace {
template<class T> void drop(T*& p) {
    if (p) p->Release();
    p=nullptr;
}
template<class T> struct Hold {
    T* p=nullptr;
    ~Hold(){ drop(p); }
    T* operator->() const { return p; }
};

// A ticket is a generation number, never an address stored in a command
// buffer. A queued event can harmlessly miss a closed camera or a device reset.
static SRWLOCK gate=SRWLOCK_INIT;
struct Guard {
    Guard(){ AcquireSRWLockExclusive(&gate); }
    ~Guard(){ ReleaseSRWLockExclusive(&gate); }
};
static IUnityGraphics* graphics=nullptr;
static IUnityGraphicsD3D11* d3d=nullptr;
static int nextTicket=1;

struct Outputs {
    ID3D11RenderTargetView* rtv[D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT]{};
    ID3D11DepthStencilView* dsv=nullptr;
    UINT count=0;
    explicit Outputs(ID3D11DeviceContext* ctx){
        ctx->OMGetRenderTargets(D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT,rtv,&dsv);
        for(UINT i=0;i<D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT;++i)
            if(rtv[i]) count=i+1;
    }
    ~Outputs(){ drop(dsv); for(auto& v:rtv) drop(v); }
    void copy(ID3D11DeviceContext* ctx,ID3D11Texture2D* to,ID3D11Texture2D* from){
        // Temporarily remove all writable OM bindings from the source.
        ctx->OMSetRenderTargets(0,nullptr,nullptr);
        ctx->CopyResource(to,from);
        ctx->OMSetRenderTargets(count,rtv,dsv);
    }
};

struct Compute {
    ID3D11DeviceContext* ctx;
    ID3D11ComputeShader* shader=nullptr;
    ID3D11ClassInstance* classes[D3D11_SHADER_MAX_INTERFACES]{};
    UINT numClasses=D3D11_SHADER_MAX_INTERFACES;
    ID3D11UnorderedAccessView* dst=nullptr;
    ID3D11ShaderResourceView* src=nullptr;
    ID3D11Buffer* constants=nullptr;
    Hold<ID3D11DeviceContext1> newer;
    UINT first=0, size=0;
    explicit Compute(ID3D11DeviceContext* context):ctx(context){
        ctx->CSGetShader(&shader,classes,&numClasses);
        ctx->CSGetUnorderedAccessViews(0,1,&dst);
        ctx->CSGetShaderResources(0,1,&src);
        if(SUCCEEDED(ctx->QueryInterface(__uuidof(ID3D11DeviceContext1),(void**)&newer.p)))
            newer->CSGetConstantBuffers1(0,1,&constants,&first,&size);
        else ctx->CSGetConstantBuffers(0,1,&constants);
    }
    ~Compute(){
        ctx->CSSetUnorderedAccessViews(0,1,&dst,nullptr);
        ctx->CSSetShaderResources(0,1,&src);
        if(newer.p && constants && size)
            newer->CSSetConstantBuffers1(0,1,&constants,&first,&size);
        else ctx->CSSetConstantBuffers(0,1,&constants);
        ctx->CSSetShader(shader,numClasses?classes:nullptr,numClasses);
        for(UINT i=0;i<numClasses && i<D3D11_SHADER_MAX_INTERFACES;++i) drop(classes[i]);
        drop(shader); drop(dst); drop(src); drop(constants);
    }
};

struct Stream {
    int id=0, status=0, format=0;
    float projection[4]{};
    ID3D11Texture2D* output=nullptr;
    ID3D11UnorderedAccessView* writer=nullptr;
    ID3D11Buffer* constants=nullptr;
    ID3D11Texture2D* clone=nullptr;
    ID3D11ShaderResourceView* reader=nullptr;
    ID3D11ComputeShader* compute=nullptr;
    D3D11_TEXTURE2D_DESC scratch{};
    void freeSource(){ drop(reader); drop(clone); drop(compute); scratch={}; }
    void close(){
        freeSource(); drop(writer); drop(constants); drop(output);
        id=0; status=0; format=0;
    }
    int prepare(ID3D11Device* device,const D3D11_TEXTURE2D_DESC& desc,DXGI_FORMAT typed) {
        DXGI_FORMAT storage, read;
        switch(typed){
        case DXGI_FORMAT_D32_FLOAT_S8X24_UINT:
            storage=DXGI_FORMAT_R32G8X24_TYPELESS; read=DXGI_FORMAT_R32_FLOAT_X8X24_TYPELESS; break;
        case DXGI_FORMAT_D24_UNORM_S8_UINT:
            storage=DXGI_FORMAT_R24G8_TYPELESS; read=DXGI_FORMAT_R24_UNORM_X8_TYPELESS; break;
        case DXGI_FORMAT_D32_FLOAT:
            storage=DXGI_FORMAT_R32_TYPELESS; read=DXGI_FORMAT_R32_FLOAT; break;
        case DXGI_FORMAT_D16_UNORM:
            storage=DXGI_FORMAT_R16_TYPELESS; read=DXGI_FORMAT_R16_UNORM; break;
        default: return -17;
        }
        if(desc.Format!=typed && desc.Format!=storage) return -18;
        if(reader && compute && scratch.Format==storage && scratch.Width==desc.Width &&
           scratch.Height==desc.Height && scratch.SampleDesc.Count==desc.SampleDesc.Count &&
           scratch.SampleDesc.Quality==desc.SampleDesc.Quality) return 0;
        freeSource();
        scratch.Width=desc.Width; scratch.Height=desc.Height;
        scratch.MipLevels=1; scratch.ArraySize=1; scratch.Format=storage;
        scratch.SampleDesc=desc.SampleDesc; scratch.Usage=D3D11_USAGE_DEFAULT;
        scratch.BindFlags=D3D11_BIND_SHADER_RESOURCE;
        if(FAILED(device->CreateTexture2D(&scratch,nullptr,&clone))) return -19;
        bool ms=desc.SampleDesc.Count>1;
        D3D11_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format=read;
        srv.ViewDimension=ms ? D3D11_SRV_DIMENSION_TEXTURE2DMS : D3D11_SRV_DIMENSION_TEXTURE2D;
        if(!ms) srv.Texture2D.MipLevels=1;
        if(FAILED(device->CreateShaderResourceView(clone,&srv,&reader))) return -20;
        if(FAILED(device->CreateComputeShader(ms ? depthMS : depth1,
              ms ? sizeof(depthMS):sizeof(depth1),nullptr,&compute))) return -21;
        return 0;
    }
    int run(){
        if(!d3d || !graphics || graphics->GetRenderer()!=kUnityGfxRendererD3D11) return -10;
        auto* device=d3d->GetDevice();
        if(!device || !output) return -11;
        Hold<ID3D11Device> owner;
        output->GetDevice(&owner.p);
        if(owner.p!=device) return -12;
        Hold<ID3D11DeviceContext> ctx;
        device->GetImmediateContext(&ctx.p);
        if(!ctx.p) return -13;
        Outputs bound(ctx.p);
        if(!bound.dsv) return -14;
        D3D11_DEPTH_STENCIL_VIEW_DESC view{};
        bound.dsv->GetDesc(&view);
        format=(int)view.Format;
        Hold<ID3D11Resource> source;
        bound.dsv->GetResource(&source.p);
        Hold<ID3D11Texture2D> tex;
        if(!source.p || FAILED(source->QueryInterface(__uuidof(ID3D11Texture2D),(void**)&tex.p))) return -15;
        D3D11_TEXTURE2D_DESC desc{},dest{};
        tex->GetDesc(&desc); output->GetDesc(&dest);
        if(desc.Width!=dest.Width || desc.Height!=dest.Height || desc.ArraySize!=1 ||
           desc.MipLevels!=1 || !desc.SampleDesc.Count || desc.SampleDesc.Count>16) return -16;
        if(!writer){
            D3D11_UNORDERED_ACCESS_VIEW_DESC uav{};
            uav.ViewDimension=D3D11_UAV_DIMENSION_TEXTURE2D;
            uav.Format=DXGI_FORMAT_R32_FLOAT;
            if(FAILED(device->CreateUnorderedAccessView(output,&uav,&writer))) return -22;
        }
        if(!constants){
            D3D11_BUFFER_DESC c{};
            c.ByteWidth=sizeof(projection); c.Usage=D3D11_USAGE_IMMUTABLE;
            c.BindFlags=D3D11_BIND_CONSTANT_BUFFER;
            D3D11_SUBRESOURCE_DATA initial{};
            initial.pSysMem=projection;
            if(FAILED(device->CreateBuffer(&c,&initial,&constants))) return -23;
        }
        int code=prepare(device,desc,view.Format);
        if(code<0) return code;
        bound.copy(ctx.p,clone,tex.p);
        Compute save(ctx.p);
        ctx->CSSetShader(compute,nullptr,0);
        ctx->CSSetConstantBuffers(0,1,&constants);
        ctx->CSSetShaderResources(0,1,&reader);
        ctx->CSSetUnorderedAccessViews(0,1,&writer,nullptr);
        ctx->Dispatch((desc.Width+7)/8,(desc.Height+7)/8,1);
        return (int)desc.SampleDesc.Count;
    }
};
static Stream streams[8];
Stream* find(int ticket) {
    if(ticket>0) for(auto& s:streams) if(s.id==ticket) return &s;
    return nullptr;
}
void UNITY_INTERFACE_API render(int ticket) {
    Guard lock;
    if(auto* s=find(ticket)) s->status=s->run();
}
void UNITY_INTERFACE_API deviceEvent(UnityGfxDeviceEventType event) {
    if(event==kUnityGfxDeviceEventShutdown || event==kUnityGfxDeviceEventBeforeReset) {
        Guard lock;
        for(auto& stream:streams) stream.close();
    }
}
}

extern "C" {
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API UnityPluginLoad(IUnityInterfaces* api) {
    graphics=api->Get<IUnityGraphics>();
    d3d=api->Get<IUnityGraphicsD3D11>();
    if(graphics) graphics->RegisterDeviceEventCallback(deviceEvent);
}
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API UnityPluginUnload() {
    if(graphics) graphics->UnregisterDeviceEventCallback(deviceEvent);
    deviceEvent(kUnityGfxDeviceEventShutdown);
    d3d=nullptr; graphics=nullptr;
}
UnityRenderingEvent UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_DepthCallback() { return render; }
int UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_DepthOpen(ID3D11Resource* target,float scale,float offset) {
    Guard lock;
    if(!graphics || !d3d || graphics->GetRenderer()!=kUnityGfxRendererD3D11) return -1;
    if(!target || scale==0 || offset<=0) return -2;
    for(auto& stream:streams) if(!stream.id){
        if(FAILED(target->QueryInterface(__uuidof(ID3D11Texture2D),(void**)&stream.output))) return -3;
        D3D11_TEXTURE2D_DESC desc{};
        stream.output->GetDesc(&desc);
        if((desc.Format!=DXGI_FORMAT_R32_FLOAT && desc.Format!=DXGI_FORMAT_R32_TYPELESS) ||
           !(desc.BindFlags&D3D11_BIND_UNORDERED_ACCESS) || desc.SampleDesc.Count!=1 ||
           desc.ArraySize!=1 || desc.MipLevels!=1){
            stream.close(); return -4;
        }
        stream.projection[0]=scale; stream.projection[1]=offset;
        if(nextTicket==0x7fffffff) nextTicket=1;
        stream.id=nextTicket++;
        return stream.id;
    }
    return -5;
}
int UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_DepthStatus(int ticket,int* format) {
    Guard lock;
    if(auto* s=find(ticket)){ if(format) *format=s->format; return s->status; }
    if(format) *format=0;
    return -6;
}
void UNITY_INTERFACE_EXPORT UNITY_INTERFACE_API WI_DepthClose(int ticket) {
    Guard lock;
    if(auto* s=find(ticket)) s->close();
}
}

