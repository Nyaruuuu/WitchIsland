using UnityEngine;
using UnityEngine.Rendering;
using System.Collections.Generic;
using System;

// A selective prepass for locations with expensive per-pixel gallery lighting.
// It is never installed in the SDK scene or any reflection/inspection camera.
[DisallowMultipleComponent,RequireComponent(typeof(Camera))]
public sealed class IslandCoverage:MonoBehaviour {
    public int Draws {get;private set;}
    public int Surfaces {get;private set;}
    public bool Off,Force;
    Camera view;
    Material shade;
    CommandBuffer buf;
    readonly Plane[] planes=new Plane[6];
    struct Tile{
        public Renderer r;
        public int slot,pass;
    }
    // Architecture layers are assigned at assembly. Only the lens mask and
    // the renderers within it change as doors, machinery and the player move.
    readonly List<Tile>[] layers=new List<Tile>[32];
    // Do not prefill upstairs merely because its layer is visible through
    // an open door in the hall. Use the bank matching the actual lens.
    readonly List<Tile>[] upperLayers=new List<Tile>[32];
    const int Lodge=4,UpperOpaque=5,Wall=6,TwoSidedWall=7;
    // Only prefill the nearby facade. Distant charts are cheaper to draw
    // normally and must never disappear as a result of this range test.
    const float WallReachSq=40f*40f;
    List<Tile>[] lodgeLayers;
    float lodgeDistance;
    bool extra;
    bool pairLights;
    // Resource companions use the original material objects, bindings and
    // keyword names. The unchanged shader is also the paired study control.
    readonly Dictionary<Material,(Shader source,Shader fast)> surfaces=new Dictionary<Material,(Shader,Shader)>();
    Shader inn,original;
    readonly HashSet<Material> rooms=new HashSet<Material>();
    readonly HashSet<Material> leaves=new HashSet<Material>();
    public void ReferenceMaterials(bool compare){
        foreach(var m in leaves){
            if(compare)m.DisableKeyword("WI_EARLY_LEAVES");
            else m.EnableKeyword("WI_EARLY_LEAVES");
        }
        foreach(var pair in surfaces){
            Material m=pair.Key;
            var program=compare?pair.Value.source:pair.Value.fast;
            if(m.shader==program)continue;
            var keywords=m.shaderKeywords;
            int queue=m.renderQueue;
            m.shader=program;
            if(keywords.Length!=0)m.shaderKeywords=keywords;
            if(m.renderQueue!=queue)m.renderQueue=queue;
        }
        // Use the same material instance for both passes. The door,
        // hatch and shelf drivers keep all their existing bindings.
        if(inn&&original)foreach(var m in rooms){
            if(m.IsKeywordEnabled("WI_INN_PAIR"))m.DisableKeyword("WI_INN_PAIR");
            int queue=m.renderQueue;
            m.shader=compare?original:inn;
            if(m.renderQueue!=queue)m.renderQueue=queue;
            if(pairLights&&!compare)m.EnableKeyword("WI_INN_PAIR");
        }
    }
    static int Style(string shader,bool extra){
        const string root="WitchIsland/Architecture/";
        if(!shader.StartsWith(root,StringComparison.Ordinal))return -1;
        var id=shader.Substring(root.Length);
        if(extra){
            // Only opaque passes with an unmodified vertex position. Preserve
            // the exact culling mode, including the two-sided W and G passes.
            if(id=="Arcade_ground_s62"||id=="Arcade_glass_s63"||id=="Arcade_depot_s66"||
               id=="Arcade_mercury_s65"||id=="W_pigments_s58"||id=="G_basin_s37")return 0;
            if(id.StartsWith("G_weathering_",StringComparison.Ordinal)||id.StartsWith("M_room_",StringComparison.Ordinal)||
               id=="W_glaze_group_id0_s52"||id=="W_glaze_group_id1_s55"||
               id=="W_pigments_group_id0_s53"||id=="W_pigments_s56"||
               id=="D_glass_s19"||id=="D_patina_s17")return 1;
        }
        if(id=="Depths_pine_area0_s116"||id=="Depths_pine_area1_s119"||
           id=="Depths_pine_s118")return Lodge;
        // The glass in this group is the opaque s83 pass. Do not claim
        // the translucent panes, lettered surfaces or cut-out foliage.
        if(id.StartsWith("U_Bays_ground_stock",StringComparison.Ordinal)||
           id.Equals("U_Bays_glass_s83",StringComparison.Ordinal))return UpperOpaque;
        if(id.StartsWith("A_woodlight")||id.StartsWith("A_rose"))return 1;
        if(id.StartsWith("H_varnish")||id.StartsWith("H_porcelain"))return 0;
        if(id.StartsWith("Depths_works")||id.StartsWith("Depths_depository")||id.StartsWith("Depths_drum")
           ||id.StartsWith("Depths_frost")||id.StartsWith("Depths_moss"))return 2;
        if(id.StartsWith("Depths_ice"))return 0;
        return -1;
    }
    public static IslandCoverage Prepare(Camera lens){
        var old=lens.GetComponent<IslandCoverage>();if(old)return old;
        // The tribunal has its own child named Architecture. Only the scene root contains all wings.
        GameObject source=null;
        foreach(var root in lens.gameObject.scene.GetRootGameObjects()){
            if(root.name=="Architecture"){source=root;break;}
        }
        if(!source)return null;
        var s=Resources.Load<Shader>("StoneDepth");
        if(!s||!s.isSupported){Debug.LogWarning("Optional gallery depth unavailable.");return null;}
        var x=lens.gameObject.AddComponent<IslandCoverage>();
        x.Off=IslandJourney.Flag("wi-nofill");
        x.Force=IslandJourney.Flag("wi-forcefill");
        bool floors=!(IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-no-upperfill"));
        bool proof=IslandJourney.Flag("wi-study");
        if(!proof||!IslandJourney.Flag("wi-no-pinefill")){
            x.lodgeLayers=new List<Tile>[32];
            x.lodgeDistance=proof&&IslandJourney.Flag("wi-pinefar")?float.PositiveInfinity:26f*26f;
        }
        x.extra=!proof||!IslandJourney.Flag("wi-no-roomfill");
        // Metal 2 and lodge 4 assume triangle-wide tags in the packed
        // meshes. Check them with Tools/Optics/ProbeCoverage.py after a
        // geometry rebuild. Passes 3 and 5 are per-pixel fallbacks.
        bool vertexMetal=Application.platform==RuntimePlatform.WindowsPlayer&&
            SystemInfo.graphicsDeviceType==GraphicsDeviceType.Direct3D11&&
            SystemInfo.graphicsShaderLevel>=45&&
            !(IslandJourney.Flag("wi-study")&&IslandJourney.Flag("wi-oldmetal"));
        bool vertexLodge=vertexMetal&&!(proof&&IslandJourney.Flag("wi-pine-pixel"));
        bool earlyLeaves=!(proof&&IslandJourney.Flag("wi-slow-leaves"));
        Shader leafProgram=null;
        bool exterior=vertexMetal&&x.lodgeLayers!=null&&!(proof&&IslandJourney.Flag("wi-no-wall-depth"));
        bool quick=!(proof&&IslandJourney.Flag("wi-original-surfaces"));
        bool splitMetal=quick&&vertexMetal&&!(proof&&IslandJourney.Flag("wi-gallery-parallel"));
        bool splitPine=quick&&vertexLodge;
        // Keep the original guest-only study and its six-lamp control.
        if(proof&&IslandJourney.Flag("wi-guest"))splitPine=splitMetal=false;
        var alternates=new Dictionary<Shader,Shader>();
        if(vertexLodge&&quick){
            var guest=Resources.Load<Shader>("GuestRoom");
            if(guest&&guest.isSupported&&guest.passCount==2){
                x.inn=guest;
                x.pairLights=proof&&IslandJourney.Flag("wi-guest")&&!IslandJourney.Flag("wi-all-inns");
            }else Debug.LogWarning("Optional guest shader unavailable.");
        }
        x.view=lens;
        x.shade=new Material(s){name="First visible wall",hideFlags=HideFlags.HideAndDontSave};
        var kinds=new Dictionary<Shader,int>();
        var materials=new List<Material>();
        foreach(var r in source.GetComponentsInChildren<MeshRenderer>(true)){
            if(r.shadowCastingMode==ShadowCastingMode.ShadowsOnly)continue;
            int layer=r.gameObject.layer;
            r.GetSharedMaterials(materials);
            for(int i=0;i<materials.Count;i++){
                var m=materials[i];if(!m||!m.shader)continue;
                if(!kinds.TryGetValue(m.shader,out int k)){
                    var label=m.shader.name;
                    if(label=="WitchIsland/Architecture/G_foliage_s31")leafProgram=m.shader;
                    if(label=="WitchIsland/Architecture/Depths_pine_area1_s119")x.original=m.shader;
                    k=Style(label,x.extra);
                    if(exterior&&label.StartsWith("WitchIsland/Architecture/Exterior_alabaster",StringComparison.Ordinal))
                        k=label.EndsWith("_s114",StringComparison.Ordinal)?TwoSidedWall:Wall;
                    if((k==2&&splitMetal)||(k==Lodge&&m.shader!=x.original&&splitPine)){
                        string key="Solid_"+label.Substring(label.LastIndexOf('/')+1);
                        var alt=Resources.Load<Shader>(key);
                        if(alt&&alt.isSupported&&alt.passCount==2)alternates.Add(m.shader,alt);
                        else Debug.LogWarning("Optional solid surface unavailable: "+key);
                    }
                    if(k==UpperOpaque&&!floors)k=-1;
                    if(k==Lodge&&x.lodgeLayers==null)k=-1;
                    if(k==2&&!vertexMetal)k=3;
                    kinds.Add(m.shader,k);
                }
                if(earlyLeaves&&m.shader==leafProgram)x.leaves.Add(m);
                if(x.inn&&m.shader==x.original)x.rooms.Add(m);
                if(alternates.TryGetValue(m.shader,out var replacement))x.surfaces[m]=(m.shader,replacement);
                if(k<0||m.renderQueue>=2450)continue;
                var bank=k==UpperOpaque?x.upperLayers:(k==Lodge||k==Wall||k==TwoSidedWall)?x.lodgeLayers:x.layers;
                int pass=k==UpperOpaque?0:k==Lodge&&!vertexLodge?5:k;
                (bank[layer]??=new List<Tile>()).Add(new Tile{r=r,slot=i,pass=pass});
                x.Surfaces++;
            }
        }
        x.ReferenceMaterials(false);
        if(proof)Debug.Log("[Surface] leaves="+x.leaves.Count+" guest="+x.rooms.Count+" pairs="+x.pairLights+" split="+x.surfaces.Count);
        x.buf=new CommandBuffer {name="Witch Island | gallery depth"};
        lens.AddCommandBuffer(CameraEvent.BeforeForwardOpaque,x.buf);
        return x;
    }
    // Build the command list after the final mesh/visibility callbacks and
    // Unity cull. A missed prefill only leaves work to the colour pass.
    void OnPreRender(){
        if(buf==null)return;
        buf.Clear();Draws=0;
        if(Off||!shade)return;
        Vector3 eye=view.transform.position;
        string area=IslandSpace.Region(eye);
        bool lodge=area=="X"&&lodgeLayers!=null;
        var bank=area=="U"?upperLayers:lodge?lodgeLayers:layers;
        bool rooms=extra&&area is "W" or "E" or "L" or "G" or "S" or "D" or "K" or "P" or "R" or "M";
        if(!rooms&&!lodge&&!Force&&area!="U"&&area!="A"&&area!="H"&&area!="E"&&area!="Y")return;
        GeometryUtility.CalculateFrustumPlanes(view,planes);
        int mask=view.cullingMask;
        bool occlusion=view.useOcclusionCulling;
        for(int layer=0;layer<bank.Length;layer++){
            var pieces=bank[layer];
            if(pieces==null||(mask&(1<<layer))==0)continue;
            Renderer checkedRenderer=null;
            bool draw=false,wasWall=false;
            for(int i=0;i<pieces.Count;i++){
                var item=pieces[i];
                var r=item.r;
                // Prepare appends every material slot of a renderer in
                // sequence. Test its current bounds and state just once
                // per draw list, never cache visibility across frames.
                bool wall=item.pass==Wall||item.pass==TwoSidedWall;
                if(wall!=wasWall||!object.ReferenceEquals(r,checkedRenderer)){
                    wasWall=wall;
                    checkedRenderer=r;
                    // isVisible covers any camera. Use only as a negative
                    // hint, keeping the main lens and explicit room mask.
                    draw=r&&!r.forceRenderingOff&&r.enabled&&(!occlusion||r.isVisible)&&
                        r.gameObject.activeInHierarchy;
                    if(draw){
                        var box=r.bounds;
                        draw=(!lodge||box.SqrDistance(eye)<=(wall?WallReachSq:lodgeDistance))&&
                            GeometryUtility.TestPlanesAABB(planes,box);
                    }
                }
                if(!draw)continue;
                buf.DrawRenderer(r,shade,item.slot,item.pass);
                Draws++;
            }
        }
    }
    void OnDisable(){if(buf!=null)buf.Clear();}
    void OnDestroy(){
        if(buf!=null){
            if(view)view.RemoveCommandBuffer(CameraEvent.BeforeForwardOpaque,buf);
            buf.Release();buf=null;
        }
        if(shade)Destroy(shade);
    }
}
