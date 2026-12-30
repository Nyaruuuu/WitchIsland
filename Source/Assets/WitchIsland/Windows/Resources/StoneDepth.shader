// Optional first visible depth for opaque, non-deforming architecture only.
// Do not claim transparent decoration, sign cut-outs or window lettering.
Shader "Hidden/WitchIsland/StoneDepth"
{
    Properties
    {
        _WI_span_mix ("span_mix", Float) = 0
        _WI_span_stage ("span_stage", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "DisableBatching"="True" }
        ZWrite On
        ZTest LEqual
        ColorMask 0
        // Keep the exact same clipping planes and clip-space positions as
        // the colour pass. A vertex-space shift or additional clip plane
        // can change coverage at the edge of a near triangle. Only bias
        // the resulting depth in the rasterizer, after clipping.
        Offset 0.125, 1
        CGINCLUDE
        #include "UnityCG.cginc"
        struct In { float4 p:POSITION;float4 tint:COLOR; };
        struct Raster {
            float4 p:SV_POSITION;
            nointerpolation uint signature:TEXCOORD0;
        };
        Raster vs(In v){
            Raster o;
            // Match the operation order in Art/Shaders/Coordinates.cginc
            // and WI_Vert, including the authored Z conversion. Algebraic
            // simplification changes the vertex program on D3D11. Even the
            // last bit can change which side of a long edge owns a pixel.
            const float4x4 convertZ=float4x4(1,0,0,0, 0,1,0,0, 0,0,-1,0, 0,0,0,1);
            float4x4 model=transpose(mul(convertZ,mul(unity_ObjectToWorld,convertZ)));
            float4x4 eye=transpose(mul(UNITY_MATRIX_V,convertZ));
            float4x4 modelView=mul(model,eye);
            float3 viewP=mul(float4(v.p.xyz*float3(1,1,-1),1),modelView).xyz;
            o.p=mul(float4(viewP,1),transpose(UNITY_MATRIX_P));
            o.signature=(uint)round(saturate(v.tint.a)*255);
            return o;
        }
        // Match Exterior_alabaster vertex projection, including the live
        // renderer property block and chart target. Offline raster probes
        // already supply clip coordinates and do not load the Unity atlas.
        #if defined(UNITY_VERSION)
        float _WI_span_mix;
        static float4 CUSTOM0, CUSTOM1, CUSTOM2;
        #include "Assets/WitchIsland/Art/Shaders/Masonry.cginc"
        struct WallIn { float4 p:POSITION; float4 target:TEXCOORD2; };
        float4 stoneWall(WallIn v):SV_POSITION {
            float3 pos=v.p.xyz*float3(1,1,-1);
            CUSTOM0=v.target;
            WI_PageTargets(v.target.x);
            if(WI_SpanBlend>0.)pos=lerp(pos,CUSTOM0.xyz,WI_SpanBlend);
            In a;
            a.p=float4(pos*float3(1,1,-1),1);
            a.tint=0;
            return vs(a).p;
        }
        #endif
        // Stone and oak have no alpha cut-outs. Strip the COLOR stream
        // and signature varying from both of their depth-only passes.
        float4 stoneVertex(In v):SV_POSITION {return vs(v).p;}
        float4 metal(Raster v):SV_Target {
            if(v.signature==22)discard;
            return 0;
        }
        // The lodge shaders pass a flat integer from the source vertex.
        // The alpha-tested sign, wick and optional evening glow must
        // always leave the depth decision to the regular colour call.
        float4 pine(Raster v):SV_Target {
            if(v.signature==18u||v.signature==19u||v.signature==22u)discard;
            return 0;
        }
        // The D3D11 Windows player uses METAL. All other hosts and the
        // -wi-oldmetal study use METAL_SAFE with per-fragment rejection.
        // Signature 22 is assigned to complete sign triangles. Collapse
        // only those triangles beyond the clip volume; every other vertex
        // keeps exactly the colour pass projection. This lets the large
        // depth-only metal batches use early depth testing without discard.
        // ProbeCoverage.py checks this contract on both mesh levels.
        float4 metalVertex(In v):SV_POSITION {
            // The vertex colour is UNorm8. The half-step interval also
            // matches round-to-nearest-even at 21.5 and 22.5.
            bool signFace=abs(v.tint.a*255.-22.)<=.5;
            return signFace ? float4(2.,2.,2.,1.) : vs(v).p;
        }
        // The same contract holds for all three lodge signatures,
        // including both grades of the shelf and inner lining.
        float4 pineVertex(In v):SV_POSITION {
            Raster atlas=vs(v);
            uint key=atlas.signature;
            return (key==18u||key==19u||key==22u) ? float4(2.,2.,2.,1.) : atlas.p;
        }
        float4 depthOnly():SV_Target {return 0;}
        ENDCG
        Pass
        {
            Name "STONE"
            Cull Off
            CGPROGRAM
            #pragma vertex stoneVertex
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "OAK"
            Cull Back
            CGPROGRAM
            #pragma vertex stoneVertex
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "METAL"
            Cull Off
            CGPROGRAM
            #pragma vertex metalVertex
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "METAL_SAFE"
            Cull Off
            CGPROGRAM
            #pragma vertex vs
            #pragma fragment metal
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "LODGE"
            Cull Off
            CGPROGRAM
            #pragma vertex pineVertex
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "LODGE_SAFE"
            Cull Off
            CGPROGRAM
            #pragma vertex vs
            #pragma fragment pine
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "WALL_BACK"
            Cull Back
            CGPROGRAM
            #pragma vertex stoneWall
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
        Pass
        {
            Name "WALL_OFF"
            Cull Off
            CGPROGRAM
            #pragma vertex stoneWall
            #pragma fragment depthOnly
            #pragma target 4.5
            ENDCG
        }
    }
}
