// Derived from Exterior/mantle.gd, U/Bays, U/Joinery and the twelve measured floor plans.
using UnityEngine;
internal static class IslandPlans {
    internal static readonly Vector2[] BASE={new(-50.16f,-15.8f),new(-50.16f,-17.61f),new(-35.35f,-17.61f),new(-35.35f,-15.84f),new(-16.29f,-15.84f),new(-16.29f,-9.233f),new(-7.36f,-9.233f),new(-7.36f,-16.209f),new(1.95f,-16.209f),new(1.95f,-5.065f),new(6.818f,-5.065f),new(6.818f,-6.494f),new(11.56f,-6.494f),new(11.56f,-9.917f),new(15.052f,-9.917f),new(15.052f,-16.557f),new(25.668f,-16.557f),new(31.44f,-21.687f),new(36.25f,-24.51f),new(41.95f,-25.354f),new(58.348f,-25.354f),new(58.348f,7.394f),new(6.607f,7.394f),new(6.607f,7.234f),new(-13.667f,7.234f),new(-13.667f,18.69f),new(-42.479f,18.69f),new(-42.479f,6.548f),new(-51.936f,6.548f),new(-51.936f,-9.263f),new(-50.16f,-9.263f)};
    internal static readonly Vector2[] SECOND={new(-54.181f,-14.87f),new(-13.627f,-14.87f),new(-13.627f,-10.853f),new(-2.423f,-10.853f),new(-2.423f,-5.132f),new(6.881f,-5.132f),new(6.881f,2.371f),new(7.077f,2.371f),new(7.077f,3.83f),new(22.346f,3.83f),new(22.346f,7.38f),new(-13.646f,7.38f),new(-13.646f,19.014f),new(-18.621f,19.014f),new(-18.621f,26.302f),new(-34.979f,26.302f),new(-34.979f,18.782f),new(-42.724f,18.782f),new(-42.724f,6.528f),new(-52.23f,6.528f),new(-52.23f,-5.138f),new(-54.186f,-5.138f)};
    internal static readonly Vector2[] STORE={new(-50.04f,-17.602f),new(-50.04f,-28.629f),new(-35.448f,-28.629f),new(-35.448f,-17.48f)};
    internal static readonly Vector2[] CONS={new(-32.935f,-15.86f),new(-32.935f,-22.421f),new(-30.914f,-24.617f),new(-25.514f,-24.617f),new(-23.479f,-22.419f),new(-23.479f,-15.86f)};
    static readonly Vector4[] Rugs_H={new(-2.71f,-10.85f,2.492f,2.856f)};
    static readonly Vector4[] Rugs_D={new(19.2f,-6.272f,4.152f,2.943f)};
    static readonly Vector4[] Rugs_M={new(-48.22f,-11.133f,1.839f,1.364f),new(-49.615f,-15.549f,0.5125f,0.942f)};
    static readonly Vector4[] Rugs_W={new(-42.75f,-4.949f,0.67f,0.46f)};
    static readonly Vector4[] Rugs_E={new(18.91f,4.948f,12.4f,2.1845f),new(9.346f,-1.6015f,1.603f,4.3525f)};
    static readonly Vector4[] Rugs_L={new(-46.2235f,-7.448f,1.6845f,0.913f),new(-35.604f,-7.448f,5.462f,0.913f),new(-17.0405f,-7.448f,9.2505f,0.913f),new(-28.22f,-12.3595f,2.807f,1.832f)};
    static readonly Vector4[] Rugs_R={new(-10.396f,2.2215f,1.932f,1.7055f),new(-10.303f,5.947f,4.385f,0.734f)};
    static readonly Vector4[] Rugs_P={new(-50.361f,-1.235f,0.851f,4.303f),new(-45.5255f,4.848f,3.0555f,0.851f),new(-40.69f,10.986f,0.851f,4.358f),new(-28.007f,17.124f,10.903f,0.851f),new(-15.324f,11.562f,0.851f,3.782f)};
    static readonly Vector4[] Rugs_U={new(-8.2275f,-7.8285f,3.848f,1.4285f),new(-16.1045f,-8.5795f,1.64f,1.3f),new(2.13f,5.615f,4.78f,0.8945f),new(14.366f,5.615f,7.456f,0.8945f),new(-15.529f,4.956f,0.8945f,10.624f),new(-23.942f,-13.021f,9.68f,0.8945f),new(-42.2135f,-13.021f,8.5915f,0.8945f),new(-52.416f,-11.295f,0.8945f,2.509f),new(-51.0505f,-7.0375f,1.7605f,1.228f),new(-50.4465f,0.3995f,0.8945f,5.6885f),new(-44.2125f,4.7205f,4.6415f,0.8945f),new(-40.8975f,12.271f,0.8945f,5.923f),new(-37.027f,17.009f,2.243f,0.8945f),new(-33.122f,20.849f,0.8945f,4.904f),new(-26.905f,24.515f,4.555f,0.8945f),new(-20.567f,20.819f,0.8945f,4.977f),new(-16.6225f,17.2095f,2.1615f,0.8945f)};
    static readonly Vector4[] Rugs_salon={new(-44.18f,-2.692f,2.9105f,2.516f),new(-34.538f,-7.79f,2.217f,1.6825f),new(-28.22f,-7.79f,1.9105f,1.806f),new(-21.901f,-7.79f,2.362f,1.67f)};
    static readonly Vector4[] Rugs_studio={new(-29.25f,19.039f,0.977f,2.2855f)};
    static readonly Vector4[] Rugs_library={new(14.702f,-0.946f,2.2435f,1.8295f),new(22.008f,-0.946f,2.2435f,1.8295f),new(14.702f,-8.365f,2.2435f,1.8295f),new(22.008f,-8.365f,2.2435f,1.8295f),new(13.478f,-20.063f,1.3715f,1.3465f),new(23.232f,-20.063f,1.3715f,1.3465f)};
    internal static bool Carpet(string area,float x,float z){
        Vector4[] rugs=area switch {
            "H"=>Rugs_H,
            "D"=>Rugs_D,
            "M"=>Rugs_M,
            "W"=>Rugs_W,
            "E"=>Rugs_E,
            "L"=>Rugs_L,
            "R"=>Rugs_R,
            "P"=>Rugs_P,
            "U"=>Rugs_U,
            "salon"=>Rugs_salon,
            "studio"=>Rugs_studio,
            "library"=>Rugs_library,
            _=>null
        };
        if(rugs==null)return false;
        foreach(var r in rugs)if(Mathf.Abs(x-r.x)<r.z && Mathf.Abs(z-r.y)<r.w)return true;
        return false;
    }
}
