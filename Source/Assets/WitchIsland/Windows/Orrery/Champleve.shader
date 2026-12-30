Shader "WitchIsland/Windows/Champleve"
{
    Properties
    {
        [NoScaleOffset] _Votive ("Tube irradiance and occlusion", 3D) = "black" {}
        [NoScaleOffset] _WI_grain ("Cast surface", 2D) = "gray" {}
        [NoScaleOffset] _WI_wash ("Pigment", 2D) = "gray" {}
    }
    SubShader
    {
        Tags { "Queue"="Geometry" "RenderType"="Opaque" "DisableBatching"="True" }
        Pass
        {
            Name "IRONWORK"
            Cull Back ZWrite On ZTest LEqual
            CGPROGRAM
            #pragma target 4.5
            #pragma vertex Tray
            #pragma fragment Paint
            #include "../../Art/Shaders/ArtCore.cginc"

            Texture3D _Votive;
            Texture2D _WI_grain, _WI_wash;
            float4 _Power, _Weight[14], _WI_Feet;
            // The same 364-tooth pitch line as WIMachinery.Raceline. Units
            // are fractional pitches. Use one short rigid transform per
            // shoe in the vertex stream, with no per-link renderer updates.
            float3 ways(float j)
            {
                float side=j>182?-1.:1.;
                float t=side<0?364-j:j;
                const float r=9.36, n=6.04, da=.04363323130, u=.408407044967;
                const float a=n+7.*u,b=a+r*1.73205080757;
                float x,z,d;
                if(t<=36){
                    d=t*da;x=r*sin(d);z=n-r*cos(d);
                }else if(t<=43){
                    x=r;z=n+(t-36.)*u;d=1.570796327;
                }else if(t<=67){
                    float v=(t-43.)*da;x=r*(2.-cos(v));z=a+r*sin(v);d=1.570796327-v;
                }else if(t<=91){
                    float v=(91.-t)*da;x=r*(1.+cos(v));z=b-r*sin(v);d=1.570796327-v;
                }else if(t<=110){
                    x=r*2.;z=b+(t-91.)*u;d=1.570796327;
                }else{
                    float v=(t-110.)*da*.5;x=r*2.*cos(v);z=b+19.*u+r*2.*sin(v);d=1.570796327+v;
                }
                return float3(x*side,-z,-d*side);
            }
            float2 turn(float2 q,float a)
            {
                float s,c;
                sincos(a,s,c);
                return float2(c*q.x-s*q.y,s*q.x+c*q.y);
            }
            struct Base
            {
                float4 p:POSITION;
                float3 n:NORMAL;
                float4 dye:COLOR;
                float2 shade:TEXCOORD0;
            };
            struct Tile
            {
                float4 clip:SV_POSITION;
                float3 p:TEXCOORD0;
                half3 n:TEXCOORD1;
                float2 uv:TEXCOORD2;
                half4 ink:TEXCOORD3;
                half ao:TEXCOORD4;
            };
            Tile Tray(Base x)
            {
                Tile o;
                if(x.shade.y>1.) {
                    float j=x.shade.y;
                    float3 a=ways(j),b=ways(j+_Power.x);
                    x.p.xz=b.xy+turn(x.p.xz-a.xy,b.z-a.z);
                    x.n.xz=turn(x.n.xz,b.z-a.z);
                }
                o.clip=UnityObjectToClipPos(x.p);
                o.p=mul(unity_ObjectToWorld,x.p).xyz;
                o.n=UnityObjectToWorldNormal(x.n);
                // Surface marks must follow rotating teeth, not world position.
                float3 a=abs(x.n);
                o.uv=a.y>max(a.x,a.z)?x.p.xz:a.x>a.z?x.p.zy:x.p.xy;
                o.ink=half4(GammaToLinearSpace(x.dye.rgb),round(x.dye.a*255.0));
                o.ao=x.shade.x;
                return o;
            }
            float sq(float2 p){return dot(p,p);}
            float weight(float3 p,float2 center,float height)
            {
                float h=height-p.y;
                float w=saturate(1.0-abs(h-1.66)*.411);
                return w*(1-smoothstep(12.2,22.0,sq(p.xz-center)));
            }
            float ground(float3 p)
            {
                float a=0.;
                if(p.y< -20.42&&p.y> -24.74){
                    [unroll]for(int t=0;t<14;t++)a=max(a,weight(p,_Weight[t].xy,_Weight[t].z));
                }
                return a;
            }
            float4 cell(float3 q,float mip)
            {
                return _Votive.SampleLevel(WI_trilinear_clamp_sampler,
                    (q+float3(34.56,39.12,60.48))/float3(69.12,40.32,69.12),mip);
            }
            float lobe(float3 n,float3 e,float3 l,float sharp)
            {
                return pow(saturate(dot(n,normalize(e+l))),sharp);
            }
            float4 Paint(Tile i) : SV_Target
            {
                float3 ray=_WorldSpaceCameraPos-i.p;
                float3 eye=normalize(ray);
                float3 n=normalize(i.n);
                float3 field=i.p-float3(41.94,0,8.99);
                float3 p=float3(field.xy,-field.z);
                float dist=length(ray);
                int m=(int)(i.ink.a+.5);
                float metal=m==1||m==2||m>7?1:0;
                float bronze=m==2||m==9?1:0;
                float stone=m==0||m==6?1:0;
                float gloss=metal+(m==5?.65:0)+(m==6?.31:0);
                float3 al=i.ink.rgb;
                float2 q=i.uv;
                float3 wash=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*float2(.256,.149)).rgb;
                float3 patina=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*.391+wash.xy*.019).rgb;
                float3 scratch=_WI_grain.Sample(WI_trilinear_repeat_aniso4_sampler,q*float2(2.951,5.739)+.216).rgb;
                float grain=dot(patina-.5,float3(.434,.631,.288));
                float scour=dot(scratch-.5,float3(.48,.42,.36));
                float dirt=dot(wash-.5,float3(.47,.29,.23));
                float streak=_WI_wash.Sample(WI_trilinear_repeat_sampler,q*float2(3.173,.256)).r-.5;
                float oxide=saturate((patina.b-.411)+.67*dirt+streak*.581);
                al*=max(.41,1.+.678*dirt+.51*grain+(.209+.311*metal)*scour+.404*streak);
                al=lerp(al,al*float3(.604,.884,.957),saturate(bronze*oxide*1.24));
                al*=lerp(1.,float3(1.,.764,.541),saturate(metal*oxide*(1.-bronze)*.66));
                if(m==6){
                    // Broad scuffed rectangular flags, sparse recessed joins.
                    float2 t=q/float2(2.43,1.89);
                    float2 a=.5-abs(frac(t)-.5);
                    float2 w=max(fwidth(t),.0001);
                    float2 edge=smoothstep(-.26*w,.0043+.31*w,a);
                    float joint=1.-min(edge.x,edge.y);
                    float2 mark=floor(t);
                    al*=.943+.067*frac(dot(mark,float2(.371,.283)))-.572*joint;
                    al*=1.-.147*exp2(-min(a.x,a.y)*43.);
                }
                float4 local=cell(field+n*.541,.367),wide=cell(field+n*.714,1.69);
                float4 hall=cell(field+n*1.626,2.775);
                float3 glow=3.964*(.523*local.rgb*local.rgb+.334*wide.rgb*wide.rgb+.143*hall.rgb*hall.rgb);
                float brick=saturate(wide.a*.812+hall.a*.49+local.a*.322);
                float ao=max(.168,1.-brick*.938);
                float upper=smoothstep(-29.041,-21.16,p.y);
                float rise=saturate(n.y*.71+.29);
                // Upper white strips and copper return light. The oblique
                // blue bounce belongs only to the entrance and court bore.
                float3 key=normalize(float3(-.48,.822,.483));
                float3 side=normalize(float3(.925,.306,-.45));
                float3 north=normalize(float3(-.11,.347,.877));
                float3 white=float3(1.,.874,.741),iron=float3(.673,.751,.794);
                float3 downlight=float3(.778,.825,.819)*(.073+.049*upper);
                float3 amb=lerp(float3(.069,.061,.054),float3(.079,.068,.063),upper)+downlight*rise;
                float gate=1./(1.+.09*p.x*p.x+.08*sq(p.yz-float2(-18.47,-7.8)));
                float court=(.224+_Power.w*.19)/(1.+.126*sq(p.xz));
                float3 spill=float3(.409,.604,.791)*(gate*saturate(.381+n.z)+court*saturate(.5+.6*n.y));
                float3 diffuse=amb+white*(.227*saturate(dot(n,key))+.102*saturate(dot(n,side)))+
                    iron*(.081*saturate(dot(n,north)))+spill;
                float3 lit=al*(diffuse*ao+glow*.824)*float3(.738,.678,.627);
                float vis=pow(1.-saturate(dot(n,eye)),3.6);
                float roughness=saturate(.777-.317*metal+.22*grain+.393*oxide);
                float sharp=lerp(56.,10.,roughness);
                float3 polish=lerp(iron,white,bronze);
                float3 sheen=(white*lobe(n,eye,key,sharp)+polish*lobe(n,eye,side,sharp)*.72);
                float3 ref=reflect(-eye,n);
                float3 back=cell(field+ref*3.551+n*.49,1.927).rgb;
                float3 reflectedTube=back*back*4.11;
                float damp=(.017+.22*gloss)*max(.13,.834+1.14*scour)*(1.-.47*oxide);
                lit+=(sheen*.174*ao+reflectedTube*.161+glow*.015+
                    vis*(.327*glow+.316*diffuse)*ao)*polish*damp;
                float nearFloor=min(abs(p.y+36.45),min(abs(p.y+23.65),abs(p.y+21.6)));
                lit*=1.-.313*exp2(-nearFloor*2.754)*saturate(1.13-n.y*1.441);
                if(n.y>.19){
                    float occ=ground(i.p);
                    float3 delta=i.p-_WI_Feet.xyz;
                    float foot=_WI_Feet.w*exp2(-sq(delta.xz)*7.49-abs(delta.y)*7.27);
                    lit*=1.-saturate(n.y*1.41)*max(.778*occ,.638*foot);
                }
                lit*=saturate(i.ao);
                if(m==3)lit+=al*.934;
                if(m==5)lit+=al*.038;
                float fog=1.-exp2(-.00143*dist*sqrt(dist));
                float3 veil=lerp(float3(.019,.017,.016),float3(.031,.028,.026),upper);
                return float4(WI_Film(lerp(lit,veil,fog)),1);
            }
            ENDCG
        }
    }
}
