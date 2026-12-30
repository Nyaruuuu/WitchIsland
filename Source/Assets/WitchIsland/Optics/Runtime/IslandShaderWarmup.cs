using System;
using UnityEngine;
using UnityEngine.Rendering;
using Clock=System.Diagnostics.Stopwatch;

// Run once during the existing Windows load, before the first Spawn.
// The main door simultaneously admits the Hall, west corridor, high
// windows and the well. Their HOUSE passes have no shader keywords.
// Prewarm only loaded assets. Avoid a persistent collection or a new
// scene dependency, and never block entry if an asset is unavailable.
internal static class IslandShaderWarmup
{
    internal static void Stage()
    {
        if(Application.platform!=RuntimePlatform.WindowsPlayer ||
           SystemInfo.graphicsDeviceType!=GraphicsDeviceType.Direct3D11)return;
        bool study=IslandJourney.Flag("wi-study");
        if(study&&IslandJourney.Flag("wi-cold-gate")){
            Debug.Log("[PaintHeat] mode=cold variants=0 setupMs=0 heatMs=0 skipped=True");
            return;
        }
        long start=study?Clock.GetTimestamp():0;
        const string root="WitchIsland/Architecture/";
        var families=new[]{
            root+"H_",root+"Arcade_",root+"U_Bays_",root+"U_window_",
            root+"B_Gallery_",root+"B_bloom_",root+"B_Cells_afterglow_",
            root+"B_Cells_embers_",root+"B_Cells_tongue_",
            root+"B_Ward_motes_",root+"B_Ward_pigments_"
        };
        ShaderVariantCollection list=null;
        try{
            list=new ShaderVariantCollection {hideFlags=HideFlags.HideAndDontSave};
            var lightMode=new ShaderTagId("LightMode");
            foreach(var shader in Resources.FindObjectsOfTypeAll<Shader>()){
                if(!shader)continue;
                string name=shader.name;
                if(!name.StartsWith(root,StringComparison.Ordinal))continue;
                bool match=false;
                foreach(string family in families)
                    if(name.StartsWith(family,StringComparison.Ordinal)){match=true;break;}
                if(!match||!shader.isSupported||shader.passCount!=1)continue;
                var tag=shader.FindPassTagValue(0,lightMode);
                if(tag!=default(ShaderTagId)&&!string.IsNullOrEmpty(tag.name)&&tag.name!="Always")continue;
                list.Add(new ShaderVariantCollection.ShaderVariant(shader,PassType.Normal,Array.Empty<string>()));
            }
            int count=list.variantCount;
            long selected=study?Clock.GetTimestamp():0;
            if(count>0)list.WarmUp();
            if(study){
                long end=Clock.GetTimestamp();
                double ms=1000.0/Clock.Frequency;
                bool done=count>0&&list.isWarmedUp;
                Debug.Log(FormattableString.Invariant($"[PaintHeat] mode=gate variants={count} setupMs={(selected-start)*ms:F4} heatMs={(end-selected)*ms:F4} success={done}"));
            }
        }catch(Exception e){
            if(study)Debug.LogWarning("[PaintHeat] mode=gate success=False "+e.Message);
        }finally{
            if(list)UnityEngine.Object.Destroy(list);
        }
    }
}
