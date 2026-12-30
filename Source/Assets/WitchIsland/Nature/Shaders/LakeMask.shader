// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
Shader "WitchIsland/Nature/LakeMask"
{
    Properties
    {
        [HideInInspector] _WI_PoolClip ("Lake depth clipping", Float) = 1
    }
    SubShader
    {
        Tags { "Queue"="Geometry+460" "RenderType"="Opaque" "DisableBatching"="True" "IgnoreProjector"="True" }
        Cull Off
        ZClip [_WI_PoolClip]
        Pass
        {
            Stencil { Ref 4 ReadMask 4 WriteMask 4 Comp Always Pass Replace }
            ZWrite Off
            ZTest LEqual
            ColorMask 0
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureFrag
            #pragma multi_compile_instancing
            #include "LakeMask.cginc"
            ENDCG
        }
        Pass
        {
            Stencil { Ref 4 ReadMask 4 WriteMask 0 Comp Equal Pass Keep }
            ZWrite On
            ZTest Always
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureClear
            #pragma multi_compile_instancing
            #include "LakeMask.cginc"
            ENDCG
        }
    }
    Fallback Off
}
