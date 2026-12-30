#pragma once
// One private D3D11 context, one producer of NVAPI rate state. No changes to
// rasterizer, sample order, shaders, render targets or ordinary resource slots.
// The only valid starting state is the D3D11 default (VRS off, null rate view).
namespace wi {
struct RateBinding {
    bool attached=false;
    bool enabled=false;
    int nativeError=0;
    bool live() const noexcept { return attached || enabled; }

    template<class Driver>
    bool disable(Driver& driver) noexcept {
        // Always attempt both halves. A rejected operation may be retried by
        // End, the queued release event and finally a graphics-device reset.
        if(enabled) {
            int code=driver.viewport(false);
            if(!code) enabled=false;
            else if(!nativeError) nativeError=code;
        }
        if(attached) {
            int code=driver.view(false);
            if(!code) attached=false;
            else if(!nativeError) nativeError=code;
        }
        return !live();
    }
    template<class Driver>
    int enable(Driver& driver) noexcept {
        if(live()) {
            disable(driver);
            return -21;
        }
        nativeError=driver.view(true);
        if(nativeError) return -18;
        attached=true;
        nativeError=driver.viewport(true);
        if(nativeError) {
            // No viewport shading was enabled. Remove the view immediately.
            disable(driver);
            return -19;
        }
        enabled=true;
        return 2;
    }
};
}
