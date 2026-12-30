using System.IO;
using System.IO.Compression;
using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class IslandAudio
{
    byte[] ways;
    void PrepareGround()
    {
        if(!footing)return;
        ways=new byte[2049*2049*3];
        using var file=new MemoryStream(footing.bytes,false);
        using var stream=new DeflateStream(file,CompressionMode.Decompress);
        int at=0;
        while(at<ways.Length)
        {
            int count=stream.Read(ways,at,ways.Length-at);
            if(count<1)throw new EndOfStreamException("Outdoor surface field");
            at+=count;
        }
    }
    Vector3 Tile(int at)=>new Vector3(ways[at],ways[at+1],ways[at+2])*(1f/255);
    Vector3 Mask(float x,float z)
    {
        float a=Clamp(x*2+1024,0,2047.999f),b=Clamp(z*2+1024,0,2047.999f);
        int p=3*((int)a+2049*(int)b);
        float u=a-(int)a,v=b-(int)b;
        const int row=2049*3;
        return Vector3.Lerp(Vector3.Lerp(Tile(p),Tile(p+3),u),Vector3.Lerp(Tile(p+row),Tile(p+row+3),u),v);
    }
    // Gallery and kiln overlays are in each room's original plan coordinates.
    static readonly Vector4[] grates={
        new(-2.122f,-1.86f,.154f,.402f),new(-6.65f,2.001f,.159f,.367f),
        new(-13.495f,2.001f,.159f,.367f),new(-17.69f,6.035f,.73f,.148f),
        new(-1.974f,22.319f,.187f,.355f),new(.379f,14.22f,.19f,.753f),new(15.804f,5.281f,.142f,.731f)
    };
    public string FloorAt(Vector3 p)
    {
        string kind=IslandSpace.Ground(p);
        float x=p.x,y=p.y,z=-p.z;
        switch(IslandSpace.Region(p))
        {
            case "X":
            {
                bool winter=IslandSpace.Frozen;
                if(winter&&Abs(y+18.6f)<.046f&&IslandSpace.InLake(p))return "ice";
                if(Abs(x+74)<1.46f&&Abs(z-48)<5.1f&&y>-5.87f)return "stone";
                if(Abs(z+171)<1.14f&&Abs(x)<24&&y>21)return "plank";
                float u=x-174,v=z+110;
                if(Abs(u)<4&&Abs(v)<3.2f&&y>5.2f)
                {
                    if(Abs(u+.118f)<.802f&&Abs(v+1.175f)<.526f)return "felt";
                    return v<.973f&&u>-1.64f&&u<3.46f&&v>-2.63f?"wood":"plank";
                }
                if(Abs(u)<.97f&&v>=3.2f&&v<10.48f&&y>1.27f)return "plank";
                if(x>27.2f&&x<55.62f&&z>-59.04f&&z< -50.66f)
                {
                    float dx=x-(31.59f+10.35f*IslandSpace.CabinIndex(p));
                    if(Abs(dx-1.38f)<.675f&&z>=-52.16f&&z< -50.705f)return "plank";
                    if(y>.28f&&dx>-4.25f&&dx<3.1f&&z< -52.1f)
                    {
                        if(Abs(dx+.018f)<.94f&&Abs(z+56.929f)<.654f)return "felt";
                        return IslandSpace.InCabin(p)?"wood":"plank";
                    }
                }
                if(y<=IslandSpace.Water(p)+.022f)return "shallow";
                if(winter&&new Vector2(x+220,(z+10)*1.32f).magnitude<92)return "snow";
                if(ways==null)return kind;
                Vector3 q=Mask(x,z);
                float paving=q.x*12-6;
                if(z> -52&&z< -47&&x>25&&x<59.5f)
                {
                    float axis=Abs(Repeat(x-32.97f+5.175f,10.35f)-5.175f);
                    paving=Min(Max(paving,-z-49.42f),Max(axis-.765f,-51.12f-z));
                }
                if(paving<.006f)return "stone";
                if(q.z<.5f)return "shallow";
                return q.y<.507f||y<-51.5f?"soil":"grass";
            }
            case "Y":
            {
                float u=-z-53.36f,v=x-41.94f;
                if(Abs(u)<1.8335f&&Abs(v+.598f)<2.004f&&Abs(y-IslandSpace.LiftY)<.08f)
                    return Abs(u)<1.275f&&Abs(v+.542f)<1.5615f?"leather":"iron";
                if(IslandSpace.InStore(p))return "stone";
                if(Abs(y+21.6f)<.12f)
                {
                    if(x>=28&&x<=55.88f&&z> -37.356f&&z< -17.719f ||
                       (x<27.94f||x>55.94f)&&z> -52.6f&&z< -2.4f)return "ice";
                    if(z< -37.77f&&z> -46.02f)return "tile";
                }
                if(z< -51.27f&&x>43.49f&&y< -2.53f)return "stone";
                return kind=="wood"?"plank":kind;
            }
            case "B":
            {
                if(Abs(y+5.76f)>.076f)return "stone";
                float u=x+23.621f,v=z+12.805f;
                foreach(var q in grates)if(Abs(u-q.x)<q.z&&Abs(v-q.y)<q.w)return "iron";
                u=-41.311f-x;v=1.458f-z;
                if(Abs(u)<4.369f&&v> -2.924f&&v<6.114f)
                {
                    if(Abs(u+3.988f)<.192f&&Abs(v-3.977f)<.791f||
                       Abs(u+1.967f)<.219f&&Abs(v+1.141f)<.119f||
                       Abs(u-3.059f)<.219f&&Abs(v-2.428f)<.119f)return "iron";
                    return "tile";
                }
                u=z+18.379f;v=-34.41f-x;
                if(Abs(u)<.223f)
                {
                    if(Abs(v+12.739f)<.382f||Abs(v+.832f)<.382f||Abs(v-12.135f)<.382f)return "iron";
                    if(Abs(u)<.162f&&v> -14.26f&&v<13.77f)return "tile";
                }
                int bay=RoundToInt((10.437f-v)/3.592f);
                if(Abs(u+1.611f)<.225f&&bay>=0&&bay<7&&Abs(v-10.437f+bay*3.592f)<.475f)return "tile";
                return "stone";
            }
            case "K":if(Abs(x+41.05f)<1.102f&&Abs(z+28.647f)<.157f)return "iron";break;
            case "W":return kind=="felt"?"plank":"tile";
            case "H":if(kind=="stone"&&(z< -5.245f||x>.09f&&z< -2.59f))return "wood";break;
            case "D":
                float dx0=z+3.86f,dz0=13.84f-x;
                if(Abs(dx0+6.016f)<.161f&&Abs(dz0+9.37f)<.684f)return "iron";
                if(kind=="stone")return dx0> -6.015f?"wood":"tile";
                break;
            case "M":if(kind=="stone")return "tile";break;
        }
        return kind;
    }
}
