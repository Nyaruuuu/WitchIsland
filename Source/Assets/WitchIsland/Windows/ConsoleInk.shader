Shader "WitchIsland/Windows/ConsoleEnamel"
{
    Properties {
        _MainTex("Docket strips", 2D) = "black" {}
        [PerRendererData] _Supply("Charge", Range(0, 1)) = 0
        [PerRendererData] _Docket("Docket", Float) = 0
    }
    SubShader {
        Tags { "Queue"="AlphaTest" "RenderType"="TransparentCutout" }
        Pass {
            Cull Off ZWrite Off ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha
            CGPROGRAM
            #pragma target 3.0
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            sampler2D _MainTex;
            float _Supply, _Docket;
            struct mark { float4 vertex:POSITION; float2 uv:TEXCOORD0; };
            struct sampleIn { float4 vertex:SV_POSITION; float2 uv:TEXCOORD0; };
            sampleIn vert(mark v) {
                sampleIn o;
                o.vertex=UnityObjectToClipPos(v.vertex);
                o.uv=v.uv;
                return o;
            }
            // The same phosphor illuminates the field and the lettering.
            // A little light is scattered through the smoked face glass.
            float sampleStrip(float2 p) {
                float mask=saturate((.5-abs(p.y))*36.0);
                float2 atlas=float2(.5+p.x,1.0-(_Docket+.5-clamp(p.y,-.48,.48))/16.0);
                return mask*tex2D(_MainTex,atlas).r;
            }
            fixed4 frag(sampleIn i):SV_Target {
                float2 q=i.uv-.5;
                float2 p=q*float2(158.0/202.0,69.0/25.0);
                float glyph=sampleStrip(p);
                float2 dx=float2(2.4/512.0,0), dy=float2(0,2.4/64.0);
                float scatter=.25*(sampleStrip(p-dx)+sampleStrip(p+dx)+sampleStrip(p-dy)+sampleStrip(p+dy));
                float spread=saturate(1.0-dot(q*float2(1.36,1.52),q*float2(1.36,1.52)));
                float gain=smoothstep(.12,.88,_Supply);
                float3 phosphor=lerp(float3(.047,.117,.192),float3(.159,.387,.593),spread*spread);
                float3 field=phosphor*(.66+.34*_Supply);
                float glaze=saturate((q.y-.35*q.x-.06)*2.6);
                field+=float3(.044,.046,.049)*glaze*glaze;

                // Local blue monochrome raster. Resolve the scan lines
                // only while the glass projects to enough screen pixels.
                float rows=q.y*48.0;
                float raster=cos(6.2831853*rows)*(1.0-smoothstep(.19,.49,fwidth(rows)));
                float seconds=_Time.y;
                float supply=.022*sin(39.1*seconds)+.011*sin(71.7*seconds+.82);
                float sweep=frac(seconds*.221+.35)*1.8-.9;
                float band=exp2(-63.0*(q.y-sweep)*(q.y-sweep));
                float drive=.082*raster+supply+.067*band;
                float3 light=field+float3(.083,.198,.253)*scatter*gain;
                light=lerp(light,float3(.854,.959,1.0),glyph*gain);
                light*=1.0+drive*(1.0-.61*glyph*gain);
                #ifndef UNITY_COLORSPACE_GAMMA
                light=GammaToLinearSpace(saturate(light));
                #endif
                return fixed4(light,.967*_Supply);
            }
            ENDCG
        }
    }
}
