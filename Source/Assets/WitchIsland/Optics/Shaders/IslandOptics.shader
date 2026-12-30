Shader "Hidden/WitchIsland/Optics"
{
    Properties { _MainTex ("Scene linear colour",2D)="black" {} }
    SubShader
    {
        Cull Off ZWrite Off ZTest Always Blend Off
        CGINCLUDE
        #include "UnityCG.cginc"
        Texture2D<float4> _MainTex;
        SamplerState sampler_MainTex;
        float4 _MainTex_TexelSize;
        float4 _WI_CameraZ, _WI_OpticalSize;
        float _WI_OpticalFlip, _WI_OpticalDebug;
        Texture2D<float> _WI_LinearDepth;
        float4 FullFrame(uint index:SV_VertexID):SV_POSITION
        {
            float2 uv=float2((index<<1)&2,index&2);
            return float4(uv*2.-1.,0.,1.);
        }
        float EyeMetres(float raw)
        {
            return rcp(max(.00002,raw*_WI_CameraZ.x+_WI_CameraZ.y));
        }
        int2 LimitPixel(int2 px)
        {
            return clamp(px,int2(0,0),int2(_WI_OpticalSize.xy)-1);
        }
        // Call only after the caller has bounded its lookup. Many contact
        // taps also fetch colour from the same already clamped position.
        float DepthInside(int2 px)
        {
            if (_WI_OpticalFlip>.5) px.y=int(_WI_OpticalSize.y)-1-px.y;
            return _WI_LinearDepth.Load(int3(px,0));
        }
        float DepthAt(int2 px) { return DepthInside(LimitPixel(px)); }
        float Luminance(float3 c) { return dot(c,float3(.213,.715,.072)); }
        float3 Filmic(float3 x)
        {
            x=clamp(x,0.,65000.);
            const float w=5.08;
            const float white=(w*(.88*w+.06)+.002)/(w*(.88*w+.6)+.06)-1./30.;
            return max(0.,((x*(.88*x+.06)+.002)/(x*(.88*x+.6)+.06)-1./30.)/white);
        }
        float4 Inspect(v2f_img i):SV_Target
        {
            int2 px=int2(i.uv*_WI_OpticalSize.xy);
            float z=DepthAt(px);
            if(z<=0.)return float4(1,0,1,1);
            if (_WI_OpticalDebug<1.5)
            {
                if(z>=_WI_CameraZ.w*.9999)return float4(.007,.014,.035,1);
                float t=1./(1.+.138*z);
                return float4(t,t,t,1);
            }
            float delta=max(abs(z-DepthAt(px+int2(1,0))),abs(z-DepthAt(px+int2(0,1))));
            float edge=smoothstep(.009,.063,delta/(.6+z));
            float3 src=Filmic(_MainTex.Sample(sampler_MainTex,i.uv).rgb*1.008);
            return float4(lerp(src,float3(0.,1.,.32),.84*edge),1);
        }
        ENDCG
        Pass
        {
            Name "DEPTH"
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex FullFrame
            #pragma fragment Depth1
            Texture2D<float> _WI_CameraDepth;
            float Depth1(float4 pixel:SV_POSITION):SV_Target
            {
                uint w,h;
                _WI_CameraDepth.GetDimensions(w,h);
                if (w<2 || h<2) return 0.;
                return EyeMetres(_WI_CameraDepth.Load(int3(int2(pixel.xy),0)));
            }
            ENDCG
        }
        Pass
        {
            Name "BIND_FORWARD_ATTACHMENT"
            // Force BIRP to bind the current camera and its real DSV before the
            // render event. A tiny corner triangle writes neither attachment.
            ColorMask 0
            ZTest LEqual
            ZWrite Off
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex BindAttachment
            #pragma fragment NoColour
            float4 BindAttachment(uint index:SV_VertexID):SV_POSITION
            {
                float2 uv=float2((index<<1)&2,index&2);
                return float4(uv*4.*_WI_OpticalSize.zw-1.,.5,1.);
            }
            float4 NoColour():SV_Target { return 0.; }
            ENDCG
        }
        Pass
        {
            Name "INSPECT"
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex vert_img
            #pragma fragment Inspect
            ENDCG
        }
        Pass
        {
            Name "FILM"
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex vert_img
            #pragma fragment Film
            Texture2D<float4> _WI_Halo0, _WI_Halo1, _WI_Halo2, _WI_Halo3, _WI_Halo4, _WI_Halo5;
            SamplerState WI_linear_clamp_sampler;
            float4 _WI_LevelsA, _WI_LevelsB;
            float _WI_MirrorDisplay;
            float3 BrightReturn(float2 uv)
            {
                if (_WI_LevelsB.z<=0.)return 0.;
                float3 g=_WI_Halo0.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsA.x;
                g+=_WI_Halo1.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsA.y;
                g+=_WI_Halo2.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsA.z;
                g+=_WI_Halo3.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsA.w;
                g+=_WI_Halo4.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsB.x;
                g+=_WI_Halo5.SampleLevel(WI_linear_clamp_sampler,uv,0.).rgb*_WI_LevelsB.y;
                return g*_WI_LevelsB.z;
            }
            float3 Encode(float3 x)
            {
                return lerp(x*12.92,1.055*pow(max(0.,x),1./2.4)-.055,step(.0031308,x));
            }
            float3 Decode(float3 x)
            {
                return lerp(x/12.92,pow(max(0.,(x+.055)/1.055),2.4),step(.04045,x));
            }
            float4 Film(v2f_img i):SV_Target
            {
                float4 value=_MainTex.Sample(sampler_MainTex,i.uv);
                float3 halo=BrightReturn(i.uv);
                if (_WI_OpticalDebug==5.)return float4(halo*3.,1.);
                float3 c=Encode(Filmic(value.rgb*1.008+halo));
                c=lerp(.5,c,1.008);
                c=lerp(dot(c,1./3.),c,1.002);
                // The washstand and bath pigments sample the original
                // viewport as display data without an sRGB texture decode.
                if (_WI_MirrorDisplay>.5) return float4(saturate(c),1.);
                float seed=dot(i.pos.xy,float2(171.,231.));
                c+=_WI_LevelsB.w*(frac(seed/float3(103.,71.,97.))-.5)/255.;
                // The temporal history may carry a private sign bit.
                return float4(Decode(max(c,0.)),abs(value.a));
            }
            ENDCG
        }
        Pass
        {
            Name "CONTACT"
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex vert_img
            #pragma fragment GatherTransfer
            #include "IslandTransfer.cginc"
            ENDCG
        }
        Pass
        {
            Name "RESOLVE"
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex vert_img
            #pragma fragment CompositeTransfer
            #include "IslandTransfer.cginc"
            ENDCG
        }
    }
    Fallback Off
}
