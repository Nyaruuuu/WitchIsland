// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
Shader "WitchIsland/Nature/Petal"
{
    Properties
    {
        [NoScaleOffset] _WI_rose_sheet ("rose_sheet", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_rooms ("rose_rooms", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_sources ("rose_sources", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_depths ("rose_depths", 2DArray) = "white" {}
        [NoScaleOffset] _WI_rose_canopy ("rose_canopy", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_wicks ("rose_wicks", 2D) = "white" {}
        [NoScaleOffset] _WI_rose_roots ("rose_roots", 2D) = "white" {}
        [NoScaleOffset] _WI_relief ("relief", 2D) = "white" {}
        [NoScaleOffset] _WI_ways ("ways", 2D) = "white" {}
        [NoScaleOffset] _WI_grove ("grove", 2D) = "white" {}
        [NoScaleOffset] _WI_shade ("shade", 2D) = "white" {}
        [NoScaleOffset] _WI_paper ("paper", 2D) = "white" {}
        [NoScaleOffset] _WI_brush_map ("brush_map", 2D) = "white" {}
        [NoScaleOffset] _WI_wash_rank ("wash_rank", 2D) = "white" {}
        [NoScaleOffset] _WI_leaf ("leaf", 2D) = "white" {}
        _WI_bed ("bed", Float) = 0
        _WI_rewoven ("rewoven", Float) = 0
        _WI_falling ("falling", Float) = 0
        _WI_vertex_lock ("vertex_lock", Float) = 0
        _WI_radius ("radius", Float) = 82.0
        [NoScaleOffset] _WI_Sols ("Sunlight depth", 2D) = "white" {}
        [NoScaleOffset] _WI_Scumble ("Leaf stipple", 2D) = "white" {}
        [NoScaleOffset] _WI_Roots ("Planted transforms", 2D) = "black" {}
        _WI_Seeded ("Planted", Float) = 0
        _WI_Periodic ("Periodic", Float) = 0
        [HideInInspector] _WI_Compare ("Stencil", Float) = 8
        [HideInInspector] _WI_FrondReach ("Brush range", Float) = 0
        [HideInInspector] _WI_FrondFold ("Chart blend", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="AlphaTest" "RenderType"="TransparentCutout" "DisableBatching"="True" "IgnoreProjector"="True" }
        Cull Off
        ZWrite On
        Stencil { Ref 4 ReadMask 4 WriteMask 0 Comp [_WI_Compare] Pass Keep }
        Pass
        {
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureFrag
            #pragma multi_compile_instancing
            #pragma shader_feature_local _ WI_WATER_RETURN
            #pragma shader_feature_local _ WI_FROND WI_FROND_FAR
            #pragma multi_compile _ LOD_FADE_CROSSFADE
            #include "Petal.cginc"
            ENDCG
        }
    }
    Fallback Off
}
