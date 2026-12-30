import ActivityKit
import Foundation

// Shared by the Runner app and the MihrabLiveActivity extension.
// Static data never changes during an activity; the prayer time is the only
// dynamic value, and the system counts down to it by itself (no updates needed).
@available(iOS 16.1, *)
struct PrayerActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var prayerTime: Date
  }

  var prayerKey: String
  var prayerName: String
  var locationLabel: String
  // Localized "<Prayer> time" shown once the activity is stale. Optional so
  // activities started by an older build still decode.
  var staleLabel: String? = nil
}
