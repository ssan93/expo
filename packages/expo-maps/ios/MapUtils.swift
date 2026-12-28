import SwiftUI
import MapKit

@available(iOS 17.0, *)
func convertToMapCamera(position: CameraPosition) -> MapCameraPosition {
  let coordinate = CLLocationCoordinate2D(
    latitude: position.coordinates.latitude,
    longitude: position.coordinates.longitude
  )
  return convertToMapCameraPosition(coordinate: coordinate, zoom: position.zoom)
}

/// Zoom level `zoom` shows `360 / 2^zoom` degrees of longitude across the map, which is also how
/// `onCameraMove` turns the visible region back into a zoom level.
///
/// The camera is framed by width alone: a rect that wide and (almost) no height is fitted into the
/// view, so the requested span always lands on the view's width. Giving the region a latitude span
/// as well would let it be fitted by height instead, which happens away from the equator (a degree
/// of longitude gets shorter there) and in views wider than they are tall, and shows the map more
/// zoomed out than was asked for.
@available(iOS 17.0, *)
func convertToMapCameraPosition(coordinate: CLLocationCoordinate2D, zoom: Double) -> MapCameraPosition {
  let center = MKMapPoint(coordinate)
  let width = MKMapSize.world.width / pow(2, zoom)
  let height = width / 1000

  return MapCameraPosition.rect(
    MKMapRect(
      x: center.x - width / 2,
      y: center.y - height / 2,
      width: width,
      height: height
    )
  )
}

@available(iOS 17.0, *)
func getLookAroundScene(from coordinate: CLLocationCoordinate2D) async throws -> MKLookAroundScene? {
  do {
    return try await MKLookAroundSceneRequest(coordinate: coordinate).scene
  } catch {
    throw SceneUnavailableAtLocationException()
  }
}

@available(iOS 17.0, *)
extension View {
  func renderCircle(_ circle: Circle) -> some MapContent {
    let mapCircle = MapCircle(center: circle.clLocationCoordinate2D, radius: circle.radius)
    return mapCircle
      .stroke(circle.lineColor ?? .clear, lineWidth: circle.lineWidth ?? 0)
      .foregroundStyle(circle.color)
  }

  func renderPolygon(_ polygon: Polygon) -> some MapContent {
    let mapPolygon = MapPolygon(coordinates: polygon.clLocationCoordinates2D)
    return mapPolygon
      .stroke(polygon.lineColor ?? .clear, lineWidth: polygon.lineWidth ?? 0)
      .foregroundStyle(polygon.color)
  }
}
