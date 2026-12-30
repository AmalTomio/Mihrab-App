import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications show notifications while the app is open.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Native bridges: Live Activity (module 11) and Qibla heading.
    let messenger = engineBridge.applicationRegistrar.messenger()
    LiveActivityBridge.register(with: messenger)
    HeadingStreamHandler.register(with: messenger)
    #if DEBUG
    startDebugActivityIfRequested()
    #endif
  }

  #if DEBUG
  // Debug builds only: launch with `-mihrabDebugMinutes 59` to start a test activity
  // for a prayer that many minutes ahead. Used for simulator checks; absent in release.
  private func startDebugActivityIfRequested() {
    guard #available(iOS 16.2, *),
      let minutes = UserDefaults.standard.string(forKey: "mihrabDebugMinutes").flatMap(Int.init)
    else { return }
    // Wait so the Dart controller's first sync (which may cancel) has finished.
    DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
      Task { @MainActor in
        let time = Date().addingTimeInterval(Double(minutes) * 60)
        let id = LiveActivityIdentity(
          prayerKey: "asr", locationLabel: "Debug location",
          prayerTimeEpochMs: Int64((time.timeIntervalSince1970 * 1000).rounded()))
        let result = try? await PrayerActivityManager.schedule(
          identity: id, prayerName: "Asr", alertTitle: "Asr in 1 hour", alertBody: "Debug location")
        NSLog("MIHRAB_DEBUG_ACTIVITY result=%@", result ?? "error")
      }
    }
  }
  #endif
}
