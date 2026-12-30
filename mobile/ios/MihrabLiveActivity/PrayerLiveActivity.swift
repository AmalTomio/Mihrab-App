import ActivityKit
import SwiftUI
import WidgetKit

// Mihrab's accent, matching mihrab_theme.dart: light 0xFF256149, dark 0xFF95D3AC.
private let mihrabGreen = Color(red: 0x25 / 255, green: 0x61 / 255, blue: 0x49 / 255)
private let mihrabMint = Color(red: 0x95 / 255, green: 0xD3 / 255, blue: 0xAC / 255)
// Dark card surface (accentSurface dark, 0xFF1E3128).
private let mihrabDarkSurface = Color(red: 0x1E / 255, green: 0x31 / 255, blue: 0x28 / 255)
private let mihrabGlyph = "moon.stars.fill"

// Counts down to the prayer. The system draws the timer from the timestamp, so
// it keeps running offline and while the app is suspended. The activity's staleDate
// is the prayer time: once it is stale (even if the app is suspended) the timer is
// replaced by "<Prayer> time". The activity itself is only removed by the app
// (while running) or on the next schedule/cancel call; there is no push to end it.
private struct CountdownText: View {
  let prayerTime: Date
  let prayerName: String
  let staleLabel: String?
  let isStale: Bool

  // On a dimmed (Always-On) Lock Screen iOS draws this timer as "58:--": minutes keep
  // ticking and only the seconds are hidden. That is system behaviour, kept on purpose;
  // a TimelineView would not tick inside a Live Activity and would show a frozen value.
  var body: some View {
    if isStale {
      Text(staleLabel ?? "\(prayerName) time").multilineTextAlignment(.trailing)
    } else {
      // The activity is only shown in the final hour, so the window starts 60 min before.
      let start = prayerTime.addingTimeInterval(-3600)
      Text(timerInterval: start...prayerTime, countsDown: true)
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
    }
  }
}

// Lock Screen card: identity row, prayer name + time, system countdown.
private struct LockScreenView: View {
  let context: ActivityViewContext<PrayerActivityAttributes>
  @Environment(\.colorScheme) private var scheme

  // Light: white text on the deep green accent. Dark: mint text on the dark surface.
  private var tint: Color { scheme == .dark ? mihrabDarkSurface : mihrabGreen }
  private var ink: Color { scheme == .dark ? mihrabMint : .white }

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(spacing: 6) {
        Image(systemName: mihrabGlyph).font(.caption.weight(.semibold))
        Text("Mihrab").font(.caption.weight(.semibold)).fixedSize()
        Spacer(minLength: 8)
        Text(context.attributes.locationLabel)
          .font(.caption)
          .opacity(0.8)
          .lineLimit(1)
          .truncationMode(.tail)
          .minimumScaleFactor(0.8)
      }
      .opacity(0.9)
      HStack(alignment: .lastTextBaseline) {
        VStack(alignment: .leading, spacing: 0) {
          Text(context.attributes.prayerName)
            .font(.title2.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
          // Device time format; the app's 12/24-hour setting is not passed to the extension.
          Text(context.state.prayerTime, style: .time)
            .font(.subheadline)
            .opacity(0.8)
        }
        Spacer(minLength: 8)
        CountdownText(
          prayerTime: context.state.prayerTime, prayerName: context.attributes.prayerName,
          staleLabel: context.attributes.staleLabel, isStale: context.isStale)
          .font(.system(size: 34, weight: .semibold))
          .minimumScaleFactor(0.5)
          .lineLimit(1)
          .frame(maxWidth: 160, alignment: .trailing)
      }
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 14)
    .foregroundStyle(ink)
    .activityBackgroundTint(tint)
    .activitySystemActionForegroundColor(ink)
  }
}

struct PrayerLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
      LockScreenView(context: context)
    } dynamicIsland: { context in
      let countdown = CountdownText(
        prayerTime: context.state.prayerTime, prayerName: context.attributes.prayerName,
        staleLabel: context.attributes.staleLabel, isStale: context.isStale)
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          VStack(alignment: .leading, spacing: 0) {
            Text(context.attributes.prayerName)
              .font(.headline)
              .lineLimit(1)
              .minimumScaleFactor(0.7)
            Text(context.state.prayerTime, style: .time)
              .font(.caption)
              .foregroundStyle(.secondary)
          }
        }
        DynamicIslandExpandedRegion(.trailing) {
          countdown
            .font(.title2.weight(.semibold))
            .foregroundStyle(mihrabMint)
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .frame(maxWidth: 110, alignment: .trailing)
        }
        DynamicIslandExpandedRegion(.bottom) {
          Label(context.attributes.locationLabel, systemImage: "location.fill")
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .truncationMode(.tail)
            .minimumScaleFactor(0.8)
        }
      } compactLeading: {
        Image(systemName: mihrabGlyph).foregroundStyle(mihrabMint)
      } compactTrailing: {
        countdown
          .font(.caption2.weight(.semibold))
          .foregroundStyle(mihrabMint)
          .minimumScaleFactor(0.6)
          .lineLimit(1)
          .frame(maxWidth: 52)
      } minimal: {
        Image(systemName: mihrabGlyph).foregroundStyle(mihrabMint)
      }
      .keylineTint(mihrabGreen)
    }
  }
}

#if DEBUG
@available(iOS 17.0, *)
private let previewAttributes = PrayerActivityAttributes(
  prayerKey: "maghrib", prayerName: "Maghrib",
  locationLabel: "Kampung Baru Sungai Chua, Selangor", staleLabel: "Maghrib time")
@available(iOS 17.0, *)
private let previewState = PrayerActivityAttributes.ContentState(
  prayerTime: Date().addingTimeInterval(54 * 60))

@available(iOS 17.0, *)
#Preview("Lock Screen", as: .content, using: previewAttributes) {
  PrayerLiveActivity()
} contentStates: {
  previewState
}

@available(iOS 17.0, *)
#Preview("Island compact", as: .dynamicIsland(.compact), using: previewAttributes) {
  PrayerLiveActivity()
} contentStates: {
  previewState
}

@available(iOS 17.0, *)
#Preview("Island expanded", as: .dynamicIsland(.expanded), using: previewAttributes) {
  PrayerLiveActivity()
} contentStates: {
  previewState
}

@available(iOS 17.0, *)
#Preview("Island minimal", as: .dynamicIsland(.minimal), using: previewAttributes) {
  PrayerLiveActivity()
} contentStates: {
  previewState
}
#endif
