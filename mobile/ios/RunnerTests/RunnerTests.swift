import CoreLocation
import Foundation
import UIKit
import Testing

@testable import Runner

// Tests for the pure Live Activity rules (no ActivityKit needed).
struct LiveActivityLogicTests {
  let now = Date(timeIntervalSince1970: 1_800_000_000)

  private func plan(secondsAhead: TimeInterval, scheduled: Bool) -> LiveActivityPlan {
    LiveActivityLogic.plan(
      now: now, prayerTime: now.addingTimeInterval(secondsAhead), supportsScheduledStart: scheduled)
  }

  @Test func boundariesInsideAndOutsideTheFinalHour() {
    #expect(plan(secondsAhead: 0, scheduled: true) == .expired)
    #expect(plan(secondsAhead: -5, scheduled: true) == .expired)
    #expect(plan(secondsAhead: 1, scheduled: false) == .startNow)
    #expect(plan(secondsAhead: 3599, scheduled: false) == .startNow)  // 59:59
    #expect(plan(secondsAhead: 3600, scheduled: false) == .startNow)  // 60:00 inclusive
    #expect(plan(secondsAhead: 3601, scheduled: false) == .tooEarly)  // 60:01, old iOS
  }

  @Test func laterPrayerIsScheduledOneHourBefore() {
    let prayer = now.addingTimeInterval(7200)
    #expect(
      LiveActivityLogic.plan(now: now, prayerTime: prayer, supportsScheduledStart: true)
        == .scheduleStart(prayer.addingTimeInterval(-3600)))
  }

  @Test func identicalActivityIsKeptAndOthersEnded() {
    let a = LiveActivityIdentity(prayerKey: "asr", locationLabel: "KL", prayerTimeEpochMs: 1000)
    let b = LiveActivityIdentity(prayerKey: "asr", locationLabel: "Johor", prayerTimeEpochMs: 1000)
    let c = LiveActivityIdentity(prayerKey: "asr", locationLabel: "KL", prayerTimeEpochMs: 2000)

    var result = LiveActivityLogic.reconcile(existing: [("1", a)], requested: a)
    #expect(result.keepExisting && result.idsToEnd.isEmpty)  // idempotent

    result = LiveActivityLogic.reconcile(existing: [("1", b), ("2", c)], requested: a)
    #expect(!result.keepExisting && result.idsToEnd == ["1", "2"])  // location / time changed

    result = LiveActivityLogic.reconcile(existing: [("1", a), ("2", a)], requested: a)
    #expect(result.keepExisting && result.idsToEnd == ["2"])  // duplicates collapse to one
  }
}

struct HeadingOrientationTests {
  @Test func interfaceOrientationMapsToMirroredDeviceOrientation() {
    #expect(HeadingOrientation.device(forInterface: .portrait) == .portrait)
    #expect(HeadingOrientation.device(forInterface: .portraitUpsideDown) == .portraitUpsideDown)
    #expect(HeadingOrientation.device(forInterface: .landscapeLeft) == .landscapeRight)
    #expect(HeadingOrientation.device(forInterface: .landscapeRight) == .landscapeLeft)
    #expect(HeadingOrientation.device(forInterface: .unknown) == .portrait)
  }
}

struct HeadingPayloadTests {
  @Test func validTrueHeadingPassesThrough() {
    let p = HeadingPayload.make(trueHeading: 123.5, accuracy: 10)
    #expect(p["true_heading"] == 123.5)
    #expect(p["accuracy"] == 10)
  }

  @Test func invalidTrueHeadingOrAccuracyIsMarkedInvalid() {
    #expect(HeadingPayload.make(trueHeading: -1, accuracy: 10)["accuracy"] == -1)
    #expect(HeadingPayload.make(trueHeading: 90, accuracy: -1)["accuracy"] == -1)
  }
}
