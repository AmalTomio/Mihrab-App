import CoreLocation
import Flutter
import UIKit

// Pure mapping, unit tested. The interface (screen) and device orientations are mirrored
// in landscape: a landscape-left UI means the device is held landscape-right.
enum HeadingOrientation {
  static func device(forInterface orientation: UIInterfaceOrientation) -> CLDeviceOrientation {
    switch orientation {
    case .portraitUpsideDown: return .portraitUpsideDown
    case .landscapeLeft: return .landscapeRight
    case .landscapeRight: return .landscapeLeft
    default: return .portrait
    }
  }
}

// Pure, unit tested. Only TRUE heading is ever reported; magneticHeading is never used.
// Invalid (trueHeading < 0 or accuracy < 0) is sent with accuracy -1 so Dart reports it as invalid (no live heading).
enum HeadingPayload {
  static func make(trueHeading: Double, accuracy: Double) -> [String: Double] {
    let valid = trueHeading >= 0 && accuracy >= 0
    return ["true_heading": trueHeading, "accuracy": valid ? accuracy : -1.0]
  }
}

// EventChannel 'mihrab/heading'. Emits {'true_heading', 'accuracy'}.
// It never requests permission: geolocator already does that for the app.
final class HeadingStreamHandler: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  static let channelName = "mihrab/heading"

  private var manager: CLLocationManager?
  private var sink: FlutterEventSink?
  private var orientationObserver: NSObjectProtocol?

  // Keeps the compass heading correct when the screen is rotated.
  private func applyInterfaceOrientation() {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    manager?.headingOrientation = HeadingOrientation.device(
      forInterface: scene?.interfaceOrientation ?? .portrait)
  }

  static func register(with messenger: FlutterBinaryMessenger) {
    FlutterEventChannel(name: channelName, binaryMessenger: messenger)
      .setStreamHandler(HeadingStreamHandler())
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "heading_unavailable", message: "Heading is not available on this device.", details: nil)
    }
    let manager = CLLocationManager()
    switch manager.authorizationStatus {
    case .authorizedWhenInUse, .authorizedAlways: break
    default:
      return FlutterError(code: "permission_denied", message: "Location permission is required for true heading.", details: nil)
    }
    sink = events
    self.manager = manager
    manager.delegate = self
    manager.headingFilter = 1
    applyInterfaceOrientation()
    UIDevice.current.beginGeneratingDeviceOrientationNotifications()
    orientationObserver = NotificationCenter.default.addObserver(
      forName: UIDevice.orientationDidChangeNotification, object: nil, queue: .main
    ) { [weak self] _ in
      // The scene updates its interface orientation just after the device rotates.
      DispatchQueue.main.async { self?.applyInterfaceOrientation() }
    }
    // iOS only computes trueHeading while location updates run; keep them coarse and cheap.
    manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
    manager.distanceFilter = 10_000
    manager.startUpdatingLocation()
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager?.stopUpdatingHeading()
    manager?.stopUpdatingLocation()
    manager?.delegate = nil
    if let observer = orientationObserver {
      NotificationCenter.default.removeObserver(observer)
      UIDevice.current.endGeneratingDeviceOrientationNotifications()
      orientationObserver = nil
    }
    manager = nil
    sink = nil
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    // A negative trueHeading means iOS has no true north yet: report it as invalid, never guess.
    sink?(HeadingPayload.make(trueHeading: newHeading.trueHeading, accuracy: newHeading.headingAccuracy))
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {}

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    let code = (error as? CLError)?.code
    if code == .locationUnknown { return }  // temporary: iOS keeps trying
    sink?(FlutterError(
      code: code == .denied ? "permission_denied" : "heading_unavailable",
      message: error.localizedDescription, details: nil))
  }

  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool { true }
}
