import Foundation

// Pure rules for the next-prayer Live Activity. No ActivityKit here, so the
// rules can be unit tested without a device.

// What makes one activity "the same" as another.
struct LiveActivityIdentity: Equatable {
  let prayerKey: String
  let locationLabel: String
  let prayerTimeEpochMs: Int64
}

enum LiveActivityPlan: Equatable {
  case expired            // the prayer time has already passed
  case startNow           // inside the final 60 minutes
  case scheduleStart(Date) // later; ask iOS 26+ to start it at this date
  case tooEarly           // later, and this iOS cannot schedule a start
}

struct LiveActivityLogic {
  // Live Activities are only eligible in the final hour before a prayer (FR-07).
  static let window: TimeInterval = 3600

  static func plan(now: Date, prayerTime: Date, supportsScheduledStart: Bool) -> LiveActivityPlan {
    let remaining = prayerTime.timeIntervalSince(now)
    if remaining <= 0 { return .expired }
    if remaining <= window { return .startNow }  // 60:00 is inside the window
    return supportsScheduledStart ? .scheduleStart(prayerTime.addingTimeInterval(-window)) : .tooEarly
  }

  // Keeps the "at most one activity" rule: keep an identical activity (no-op),
  // end every other one.
  static func reconcile(
    existing: [(id: String, identity: LiveActivityIdentity)],
    requested: LiveActivityIdentity
  ) -> (keepExisting: Bool, idsToEnd: [String]) {
    var keep = false
    var toEnd: [String] = []
    for item in existing {
      if item.identity == requested && !keep {
        keep = true
      } else {
        toEnd.append(item.id)
      }
    }
    return (keep, toEnd)
  }
}
