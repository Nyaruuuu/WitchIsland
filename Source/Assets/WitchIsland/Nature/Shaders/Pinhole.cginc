#ifndef WI_PINHOLE_INCLUDED
#define WI_PINHOLE_INCLUDED
// The source tiles are packed top-to-bottom in linear RGB. Raw upload keeps
// the original row convention. All world inputs to rayed use Godot south +Z.
sampler2D _WI_Sols, _WI_Scumble;
float4 WI_SunSection(float2 q)
{
    if(q.y>-82. && q.y<80. && q.x>-81. && q.x<81.)return float4(-81.,-82.,162.,0.);
    if(q.x<-149. && q.y>-64. && q.x>-286. && q.y<73.)return float4(-286.,-64.,137.,2.);
    if(q.y<-142. && q.x>-24. && q.x<57. && q.y>-223.)return float4(-24.,-223.,81.,8.);
    if(q.x>148. && q.y<-83. && q.x<206. && q.y>-141.)return float4(148.,-141.,58.,9.);
    if(q.x>169. && q.x<239. && q.y>39. && q.y<109.)return float4(169.,39.,70.,10.);
    if(q.y<-88. && q.y>-129. && q.x>-148. && q.x<-107.)return float4(-148.,-129.,41.,11.);
    if(q.x>-95. && q.x<-51. && q.y>33. && q.y<77.)return float4(-95.,33.,44.,12.);
    if(q.x>-350. && q.x<-285. && q.y>-157. && q.y<-92.)return float4(-350.,-157.,65.,13.);
    if(q.x>-128. && q.x<-52. && q.y>74. && q.y<150.)return float4(-128.,74.,76.,14.);
    if(q.x>-65. && q.x<-4. && q.y>55. && q.y<116.)return float4(-65.,55.,61.,15.);
    return float4(1.,1.,1.,1.);
}
float3 WI_SunTexel(float2 px)
{
    return tex2Dlod(_WI_Sols,float4((px+.5)/4096.,0.,0.)).rgb;
}
float rayed(float3 pt,float3 normal,float initial,float leaf_glints)
{
    float dist = length(pt-_WorldSpaceCameraPos*float3(1.,1.,-1.));
    float lighting=initial;
    [branch] if(dist<166.)
    {
    float3 p=pt+normal*.035;
    float2 q=p.xz+p.y*float2(.59195,-.531);
    float4 page=WI_SunSection(q);
    [branch] if(page.z>=2.)
    {
    float2 st=(q-page.xy)/page.z;
    float2 size=min(st,1.-st);
    float side=smoothstep(.002,.052,min(size.x,size.y));
    [branch] if(side>=.0001)
    {
    float width=page.w<3.?2048.:1024.;
    float2 pix=st*width-.5;
    float2 base=floor(pix)+1024.*float2(fmod(page.w,4.),floor(page.w*.25));
    float2 f=frac(pix);
    float soft=0.,trees=0.;
    [unroll] for(int y=0;y<2;y++){
        [unroll] for(int x=0;x<2;x++){
            float2 ij=float2(x,y);
            float3 bits=WI_SunTexel(base+ij);
            float depth=dot(bits.rg,float2(204.,.796875))-96.;
            float2 w=1.-abs(f-ij);
            trees+=w.x*w.y*smoothstep(.65,2.08,bits.b*127.5-54.-p.y);
            soft+=w.x*w.y*lerp(1.,.037,smoothstep(.019,.089,depth-p.y));
        }
    }
    float2 o=base+f,r=float2(6.7,5.9);
    float4 reaches=float4(WI_SunTexel(o+r).b,WI_SunTexel(o-r).b,
                         WI_SunTexel(o+r*float2(1.,-1.)).b,WI_SunTexel(o+r*float2(-1.,1.)).b);
    float nearTree=dot(smoothstep(1.12,4.71,reaches*127.5-54.-pt.y),float4(.25,.25,.25,.25));
    float4 canopy=tex2Dlod(_WI_Scumble,float4(q*.261+float2(.218,-.572),0.,2.));
    float4 sparse=tex2Dlod(_WI_Scumble,float4(q*.697+canopy.bg*.153,0.,2.));
    float veins=smoothstep(.347,.668,.36*canopy.g+.29*sparse.a+.182*canopy.r+.168*sparse.g);
    float opening=lerp(leaf_glints,veins,.673);
    float letter=saturate(initial+.132*opening*(1.-initial));
    float penumbra=.083+.659*opening;
    letter*=1.-nearTree*(1.-trees)*(.584-.518*opening);
    letter=lerp(letter,min(.827,.382*letter+.618*penumbra),trees);
    letter=min(letter,lerp(1.,penumbra,trees*.891));
    lighting=lerp(initial,min(letter,soft),side*(1.-smoothstep(89.,166.,dist))*.981);
    }
    }
    }
    return lighting;
}
#endif
