// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
Shader "WitchIsland/Nature/Sky"
{
    Properties
    {
        [NoScaleOffset] _WI_clouds ("clouds", 2D) = "white" {}
        [NoScaleOffset] _WI_wash ("wash", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "Queue"="Background" "RenderType"="Background" "DisableBatching"="True" "IgnoreProjector"="True" }
        Cull Off
        ZWrite Off
        Pass
        {
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureFrag
            #pragma multi_compile_instancing
            #include "Sky.cginc"
            ENDCG
        }
    }
    Fallback Off
}
