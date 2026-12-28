import MapKit
import SwiftUI
import Testing

@testable import ExpoMaps

// `onCameraMove` reports `log2(360 / longitudeDelta)` as the zoom level, so the camera that a zoom
// level asks for has to span exactly `360 / 2^zoom` degrees of longitude, at any latitude, for the
// reported zoom to match the one that was set.
@Suite("Camera zoom")
struct CameraZoomTests {
  private func rect(latitude: Double, longitude: Double = 10, zoom: Double) throws -> MKMapRect {
    guard #available(iOS 17.0, *) else {
      throw CameraUnavailable()
    }
    let position = convertToMapCameraPosition(
      coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
      zoom: zoom
    )
    return try #require(position.rect)
  }

  private func longitudeSpan(of rect: MKMapRect) -> Double {
    let west = MKMapPoint(x: rect.minX, y: rect.midY).coordinate.longitude
    let east = MKMapPoint(x: rect.maxX, y: rect.midY).coordinate.longitude
    return east - west
  }

  @Test(arguments: [0.0, 48.86, 59.91, 70.0, -45.0])
  func `the camera spans the zoom level's longitude at any latitude`(latitude: Double) throws {
    let span = longitudeSpan(of: try rect(latitude: latitude, zoom: 12))

    #expect(abs(log2(360 / span) - 12) < 1e-9)
  }

  @Test
  func `the camera is centred on the coordinate`() throws {
    let rect = try rect(latitude: 59.91, zoom: 14)
    let center = MKMapPoint(x: rect.midX, y: rect.midY).coordinate

    #expect(abs(center.latitude - 59.91) < 1e-9)
    #expect(abs(center.longitude - 10) < 1e-9)
  }

  // A rect with a height of its own could be fitted to the view by height, which would show more
  // than the requested longitude span in views wider than tall and away from the equator.
  @Test
  func `the camera is framed by width alone`() throws {
    let rect = try rect(latitude: 70, zoom: 12)

    #expect(rect.height < rect.width / 100)
  }
}

/// `MapCameraPosition` needs iOS 17, the oldest version the map views run on.
private struct CameraUnavailable: Error {}
