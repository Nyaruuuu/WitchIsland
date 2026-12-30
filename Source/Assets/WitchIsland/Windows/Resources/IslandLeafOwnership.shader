Shader "Hidden/Island/Leaf ownership"
{
    SubShader
    {
        Pass
        {
            Cull Off ZWrite Off ZTest Always
            Blend One One
            BlendOp Max
            CGPROGRAM
            #pragma target 5.0
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            Texture2D<float> _TurnDepth;
            Texture2D<float4> _TurnHistory;
            float4x4 _TurnEye;
            float4 _TurnLens;
            float _TurnId;
            struct Coverage { float4 pos:SV_POSITION; float metres:TEXCOORD0; };
            Coverage vert(float4 v:POSITION)
            {
                float3 p=mul(_TurnEye,v).xyz;
                Coverage o;
                // Match IslandTemporal in raw texture texel order on D3D.
                float2 ndc=p.xy*_TurnLens.xy+p.z*_TurnLens.zw;
                o.pos=float4(ndc.x,-ndc.y,p.z-.001,p.z);
                o.metres=p.z;
                return o;
            }
            float2 frag(Coverage i):SV_Target
            {
                int3 texel=int3(i.pos.xy,0);
                if(_TurnId>0.){
                    float z=_TurnDepth.Load(texel);
                    clip(.00055+.00012*z-abs(z-i.metres));
                    return float2(_TurnId,0.);
                }
                float before=abs(_TurnHistory.Load(texel).a);
                // Last depth is half precision and may carry line flags.
                clip(.004+before*.008-abs(before-i.metres));
                return float2(0.,1.);
            }
            ENDCG
        }
    }
}
