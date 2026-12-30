import ActivityKit
import Flutter
import Foundation
import UIKit

// MethodChannel 'mihrab/live_activity'. All ActivityKit use is guarded by
// @available so the app still runs on iOS 15 (the Runner deployment target).
final class LiveActivityBridge {
  static let channelName = "mihrab/live_activity"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "capabilities":
        result(capabilities())
      case "schedule":
        guard #available(iOS 16.2, *) else { return result("unsupported") }
        guard let args = call.arguments as? [String: Any],
          let key = args["prayer_key"] as? String,
          let name = args["prayer_name"] as? String,
          let label = args["location_label"] as? String,
          let ms = (args["prayer_time_epoch_ms"] as? NSNumber)?.int64Value
        else {
          return result(FlutterError(code: "bad_args", message: "Invalid schedule arguments", details: nil))
        }
        let alertTitle = (args["alert_title"] as? String) ?? name
        let alertBody = (args["alert_body"] as? String) ?? label
        let staleLabel = args["stale_label"] as? String
        Task { @MainActor in
          do {
            result(try await PrayerActivityManager.serialized {
              try await PrayerActivityManager.schedule(
                identity: LiveActivityIdentity(prayerKey: key, locationLabel: label, prayerTimeEpochMs: ms),
                prayerName: name, alertTitle: alertTitle, alertBody: alertBody,
                staleLabel: staleLabel)
            })
          } catch {
            result(FlutterError(code: "activity_failed", message: error.localizedDescription, details: nil))
          }
        }
      case "cancelAll":
        guard #available(iOS 16.2, *) else { return result(nil) }
        Task { @MainActor in
          try? await PrayerActivityManager.serialized { await PrayerActivityManager.cancelAll() }
          result(nil)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func capabilities() -> [String: Bool] {
    guard #available(iOS 16.2, *) else {
      return ["supported": false, "enabled": false, "scheduled_start": false]
    }
    return [
      "supported": true,
      "enabled": ActivityAuthorizationInfo().areActivitiesEnabled,
      "scheduled_start": scheduledStartSupported,
    ]
  }

  static var scheduledStartSupported: Bool {
    if #available(iOS 26.0, *) { return true }
    return false
  }
}

@available(iOS 16.2, *)
enum PrayerActivityManager {
  // schedule() and cancelAll() run one after another, never overlapping, so two
  // quick calls cannot both see "no activity" and create two.
  @MainActor private static var tail: Task<Void, Never> = Task {}

  @MainActor
  static func serialized<T>(_ operation: @escaping @MainActor () async throws -> T) async throws -> T {
    let previous = tail
    let task = Task { @MainActor () -> Result<T, Error> in
      await previous.value
      do { return .success(try await operation()) } catch { return .failure(error) }
    }
    tail = Task { _ = await task.value }
    return try await task.value.get()
  }

  // Tasks that end an activity at its prayer time, by activity id.
  @MainActor private static var endTasks: [String: Task<Void, Never>] = [:]

  // Matches only activities that can still show (not ended/dismissed).
  private static func current() -> [Activity<PrayerActivityAttributes>] {
    Activity<PrayerActivityAttributes>.activities.filter {
      $0.activityState != .ended && $0.activityState != .dismissed
    }
  }

  private static func identity(of a: Activity<PrayerActivityAttributes>) -> LiveActivityIdentity {
    LiveActivityIdentity(
      prayerKey: a.attributes.prayerKey,
      locationLabel: a.attributes.locationLabel,
      prayerTimeEpochMs: Int64((a.content.state.prayerTime.timeIntervalSince1970 * 1000).rounded()))
  }

  // Returns: scheduled | started | unchanged | too_early | disabled | expired.
  @MainActor
  static func schedule(
    identity requested: LiveActivityIdentity, prayerName: String, alertTitle: String, alertBody: String,
    staleLabel: String? = nil
  ) async throws -> String {
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return "disabled" }
    let prayerTime = Date(timeIntervalSince1970: Double(requested.prayerTimeEpochMs) / 1000)
    let plan = LiveActivityLogic.plan(
      now: Date(), prayerTime: prayerTime, supportsScheduledStart: LiveActivityBridge.scheduledStartSupported)

    // Enforce one activity: drop different/expired ones, keep an identical one.
    let existing = current().map { (id: $0.id, identity: identity(of: $0)) }
    #if DEBUG
    NSLog("[LAReconcile] schedule existing=%d plan=%@", existing.count, String(describing: plan))
    // Privacy-safe: only equality flags and the time delta, never label text.
    for e in existing {
      NSLog("[LAReconcile] key=%@ label=%@ timeDeltaMs=%lld", e.identity.prayerKey == requested.prayerKey ? "eq" : "diff",
        e.identity.locationLabel == requested.locationLabel ? "eq" : "diff", e.identity.prayerTimeEpochMs - requested.prayerTimeEpochMs)
    }
    #endif
    let decision = LiveActivityLogic.reconcile(existing: plan == .expired ? [] : existing, requested: requested)
    for activity in current() where plan == .expired || decision.idsToEnd.contains(activity.id) {
      endTasks.removeValue(forKey: activity.id)?.cancel()
      await activity.end(nil, dismissalPolicy: .immediate)
    }
    if plan == .expired { return "expired" }
    if decision.keepExisting {
      // The ending task lives in this process only, so re-arm it after a relaunch.
      if let kept = current().first(where: { identity(of: $0) == requested }) {
        endAtPrayerTime(kept, prayerTime: prayerTime)
      }
      return "unchanged"
    }
    if plan == .tooEarly { return "too_early" }

    let attributes = PrayerActivityAttributes(
      prayerKey: requested.prayerKey, prayerName: prayerName, locationLabel: requested.locationLabel,
      staleLabel: staleLabel)
    // staleDate = prayer time: iOS marks the activity stale then and the widget shows
    // "<Prayer> time". Without push, removal at prayer time only happens while this
    // process is alive (endAtPrayerTime); otherwise the activity stays until the next
    // schedule()/cancelAll() call or the system's own limit.
    let content = ActivityContent(state: PrayerActivityAttributes.ContentState(prayerTime: prayerTime), staleDate: prayerTime)
    let activity: Activity<PrayerActivityAttributes>
    switch plan {
    case .scheduleStart(let start):
      guard #available(iOS 26.0, *) else { return "too_early" }
      // The API requires an alert. The sound is a bundled silent file (silent.caf), because
      // an empty or default sound is not reliably silent and would double the prayer notification.
      let alert = AlertConfiguration(
        title: LocalizedStringResource(stringLiteral: alertTitle),
        body: LocalizedStringResource(stringLiteral: alertBody),
        sound: .named("silent.caf"))
      activity = try Activity.request(
        attributes: attributes, content: content, pushType: nil, style: .standard,
        alertConfiguration: alert, start: start)
    default:
      activity = try Activity.request(attributes: attributes, content: content, pushType: nil)
    }
    endAtPrayerTime(activity, prayerTime: prayerTime)
    if case .scheduleStart = plan { return "scheduled" }
    return "started"
  }

  // While the app is alive: show "time" for 2 minutes after the prayer, then remove the activity.
  @MainActor
  private static func endAtPrayerTime(_ activity: Activity<PrayerActivityAttributes>, prayerTime: Date) {
    guard endTasks[activity.id] == nil else { return }
    endTasks[activity.id] = Task {
      let wait = prayerTime.timeIntervalSinceNow
      if wait > 0 { try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
      if Task.isCancelled { return }
      await activity.end(nil, dismissalPolicy: .after(prayerTime.addingTimeInterval(120)))
    }
  }

  @MainActor
  static func cancelAll() async {
    #if DEBUG
    NSLog("[LAReconcile] cancelAll called, active=%d", current().count)
    #endif
    for task in endTasks.values { task.cancel() }
    endTasks.removeAll()
    for activity in current() { await activity.end(nil, dismissalPolicy: .immediate) }
  }
}
