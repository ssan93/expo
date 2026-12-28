---
"expo-maps": patch
---

[iOS] Fix `AppleMaps.View` showing a lower zoom level than `cameraPosition.zoom`. The camera spanned the requested longitude only at the equator in a portrait view, so `onCameraMove` reported a different zoom, for example 10.4 for zoom 12 at latitude 60.
