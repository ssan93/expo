---
"expo-maps": patch
---

[iOS] Fix `onMarkerClick` and `onAnnotationClick` reporting the wrong feature when several markers or annotations share a coordinate. They were matched by coordinate only, so the first one at that coordinate was always reported. `selectMarker` and `selectAnnotation` selected the wrong feature for the same reason.
