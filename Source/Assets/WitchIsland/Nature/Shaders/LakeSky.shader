// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
Shader "WitchIsland/Nature/LakeSky"
{
    Properties
    {
        [NoScaleOffset] _WI_clouds ("clouds", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
        [NoScaleOffset] _WI_relief ("relief", 2D) = "black" {}
    }
    SubShader
    {
        Tags { "Queue"="Geometry+479" "RenderType"="Opaque" "DisableBatching"="True" "IgnoreProjector"="True" }
        Cull Off
        ZWrite Off
        ZTest Equal
        Stencil { Ref 4 ReadMask 4 WriteMask 0 Comp Equal Pass Keep }
        Pass
        {
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureFrag
            #define WI_SKY_RETURN 1
            #include "Sky.cginc"
            ENDCG
        }
    }
    Fallback Off
}
