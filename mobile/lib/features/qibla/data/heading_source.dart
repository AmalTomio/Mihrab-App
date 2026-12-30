import 'dart:async';

import 'package:flutter/services.dart';

// One valid compass reading. [trueHeading] is degrees clockwise from TRUE
// north (the native side applies declination); [accuracyDegrees] is the
// estimated error (smaller is better).
class HeadingSample {
  const HeadingSample({
    required this.trueHeading,
    required this.accuracyDegrees,
  });

  final double trueHeading;
  final double accuracyDegrees;
}

// Why no heading is available.
// [invalid]: the sensor works but iOS has no true north yet (trueHeading < 0 or
// accuracy < 0). We never fall back to the magnetic heading.
enum HeadingFailure { unavailable, permissionDenied, invalid }

class HeadingException implements Exception {
  const HeadingException(this.failure);

  final HeadingFailure failure;
}

// A stream of valid heading samples. Invalid readings arrive as a
// HeadingException(invalid) error, never as made-up values.
abstract class HeadingSource {
  Stream<HeadingSample> watch();
}

// Reads the native iOS heading stream.
// Event: {'true_heading': double 0-360, 'accuracy': double degrees (negative =
// invalid)}. Errors: PlatformException 'heading_unavailable' / 'permission_denied'.
class EventChannelHeadingSource implements HeadingSource {
  EventChannelHeadingSource([EventChannel? channel])
    : _channel = channel ?? const EventChannel('mihrab/heading');

  final EventChannel _channel;

  @override
  Stream<HeadingSample> watch() {
    return _channel.receiveBroadcastStream().transform(
      StreamTransformer<dynamic, HeadingSample>.fromHandlers(
        handleData: (event, sink) {
          final sample = parseHeadingEvent(event);
          if (sample != null) {
            sink.add(sample);
          } else if (event is Map) {
            // A reading with no usable true heading must clear the live arrow.
            sink.addError(const HeadingException(HeadingFailure.invalid));
          }
        },
        handleError: (error, stack, sink) {
          if (error is PlatformException && error.code == 'permission_denied') {
            sink.addError(
              const HeadingException(HeadingFailure.permissionDenied),
            );
          } else {
            // 'heading_unavailable', a missing plugin (tests) or anything else.
            sink.addError(const HeadingException(HeadingFailure.unavailable));
          }
        },
      ),
    );
  }
}

// Turns a raw event into a sample, or null when it is malformed or invalid.
HeadingSample? parseHeadingEvent(Object? event) {
  if (event is! Map) return null;
  final heading = event['true_heading'];
  final accuracy = event['accuracy'];
  if (heading is! num || accuracy is! num) return null;
  final h = heading.toDouble(), a = accuracy.toDouble();
  if (!h.isFinite || !a.isFinite || a < 0 || h < 0 || h > 360) return null;
  return HeadingSample(trueHeading: h % 360, accuracyDegrees: a);
}
