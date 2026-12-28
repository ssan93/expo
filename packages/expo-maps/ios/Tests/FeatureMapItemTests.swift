import MapKit
import Testing

@testable import ExpoMaps

// Features are tagged with a map item for selection, and the tapped item is matched back to the
// feature by equality. `MKMapItem` instances with the same placemark compare equal, so items for
// features drawn at the same coordinate must still differ.
@Suite("Feature map items")
struct FeatureMapItemTests {
  private let coordinate = CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522)

  @Test
  func `features at the same coordinate get distinct items`() {
    let a = featureMapItem(kind: "marker", id: "a", coordinate: coordinate)
    let b = featureMapItem(kind: "marker", id: "b", coordinate: coordinate)

    #expect(a != b)
  }

  @Test
  func `a marker and an annotation with the same id get distinct items`() {
    let marker = featureMapItem(kind: "marker", id: "a", coordinate: coordinate)
    let annotation = featureMapItem(kind: "annotation", id: "a", coordinate: coordinate)

    #expect(marker != annotation)
  }

  @Test
  func `the same feature gets an equal item every time`() {
    let first = featureMapItem(kind: "marker", id: "a", coordinate: coordinate)
    let second = featureMapItem(kind: "marker", id: "a", coordinate: coordinate)

    #expect(first == second)
  }
}
