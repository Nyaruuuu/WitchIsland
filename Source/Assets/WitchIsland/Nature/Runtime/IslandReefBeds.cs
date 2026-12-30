using UnityEngine;

// Packed Canopy contacts include trees and smaller decorative rocks. Only
// the tall reefs with an authored cylinder may move to the exact body pool.
// Keep original meshes intact for rollback and study runs.
[DisallowMultipleComponent]
public sealed class IslandReefBeds : MonoBehaviour
{
    [HideInInspector] public MeshCollider[] original, remainder;
    [HideInInspector] public int supplied;
    bool exact;

    static bool Ready(MeshCollider[] colliders)
    {
        if(colliders==null||colliders.Length==0)return false;
        foreach(var c in colliders)
            if(!c||!c.sharedMesh||c.convex||c.isTrigger)return false;
        return true;
    }

    // Call before the first movement or camera query. The pool owner
    // synchronizes this and its own colliders in one Physics.SyncTransforms.
    public bool UseReefs(bool enabled)
    {
        if(exact==enabled)return true;
        if(!Ready(original)||!Ready(remainder)||supplied<=0)return false;
        // Never leave an unprotected mixed group, even while switching.
        foreach(var c in enabled?remainder:original)c.enabled=true;
        foreach(var c in enabled?original:remainder)c.enabled=false;
        exact=enabled;
        return true;
    }
}
