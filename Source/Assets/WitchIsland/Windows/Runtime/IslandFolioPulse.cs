using UnityEngine;

// One unscaled animation clock for the whole book, including overlays. No
// independent coroutines can survive a reversal, quick tab switch or close.
public sealed class IslandFolioPulse:MonoBehaviour {
    internal IslandFolio book;
    void LateUpdate()=>book?.Tick(Mathf.Min(Time.unscaledDeltaTime,.1f));
}