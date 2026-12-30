// Generated from Godot/House by Tools/Nature/paint.py. Edits belong in that translator.
Shader "WitchIsland/Nature/Lake"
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
        _WI_basin ("basin", Float) = 1.0
        _WI_unveiled ("unveiled", Float) = 1.0
        [NoScaleOffset] _WI_shards ("shards", 2D) = "white" {}
        [NoScaleOffset] _WI_Sols ("Sunlight depth", 2D) = "white" {}
        [NoScaleOffset] _WI_Scumble ("Leaf stipple", 2D) = "white" {}
        [NoScaleOffset] _WI_Roots ("Planted transforms", 2D) = "black" {}
        _WI_Seeded ("Planted", Float) = 0
        _WI_Periodic ("Periodic", Float) = 0
        [HideInInspector] _WI_PoolClip ("Lake depth clipping", Float) = 1
        [HideInInspector] _WI_PoolTest ("Lake depth test", Float) = 8
        [HideInInspector] _WI_PoolStencil ("Lake stencil comparison", Float) = 3
        [HideInInspector] _WI_PoolWriteMask ("Lake stencil mask", Float) = 4
    }
    SubShader
    {
        Tags { "Queue"="Geometry+480" "RenderType"="Opaque" "DisableBatching"="True" "IgnoreProjector"="True" }
        Cull Off
        ZWrite On
        Stencil { Ref 4 ReadMask 4 WriteMask [_WI_PoolWriteMask] Comp [_WI_PoolStencil] Pass Zero }
        ZTest [_WI_PoolTest]
        ZClip [_WI_PoolClip]
        Blend SrcAlpha OneMinusSrcAlpha, Zero One
        Pass
        {
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex NatureVert
            #pragma fragment NatureFrag
            #pragma multi_compile_instancing
            #pragma multi_compile_local _ WI_LAKE_LIQUID WI_LAKE_SOLID
            #include "Lake.cginc"
            ENDCG
        }
    }
    Fallback Off
}
