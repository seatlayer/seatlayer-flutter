/// How far the light on the map reaches past the pressed seat, for a card that
/// asks about several seats. Not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, lerpDouble;

import 'package:flutter/animation.dart' show Tween;

/// Where the light stands and how large it is, measured from one seat's light.
///
/// `offset` goes from the pressed seat to the centre of the light, and
/// `spread` is added to its radius.
typedef PickerSpotlightReach = ({Offset offset, double spread});

/// The light over the pressed seat alone.
const PickerSpotlightReach pickerSpotlightOneSeat =
    (offset: Offset.zero, spread: 0);

/// The light over all the [asked] seats, of which one was [pressed].
///
/// All of these are points of one snapshot. A pan moves every seat by the same
/// way, so what is measured between them holds while the map moves under the
/// card. A seat without a point is left out, and without a point for the
/// pressed seat, or for a second one, the light stays over the pressed seat.
PickerSpotlightReach pickerSpotlightReach({
  required Offset? pressed,
  required Iterable<Offset?> asked,
}) {
  final points = asked.nonNulls.toList();
  if (pressed == null || points.length < 2) return pickerSpotlightOneSeat;
  var left = points.first.dx, right = left;
  var top = points.first.dy, bottom = top;
  for (final point in points) {
    left = math.min(left, point.dx);
    right = math.max(right, point.dx);
    top = math.min(top, point.dy);
    bottom = math.max(bottom, point.dy);
  }
  final centre = Offset((left + right) / 2, (top + bottom) / 2);
  var spread = 0.0;
  for (final point in points) {
    spread = math.max(spread, (point - centre).distance);
  }
  return (offset: centre - pressed, spread: spread);
}

/// Moves and widens the light from one number of seats to another.
class PickerSpotlightReachTween extends Tween<PickerSpotlightReach> {
  /// Goes to [end], from wherever the light is.
  PickerSpotlightReachTween({super.end});

  @override
  PickerSpotlightReach lerp(double t) => (
        offset: Offset.lerp(begin!.offset, end!.offset, t)!,
        spread: lerpDouble(begin!.spread, end!.spread, t)!,
      );
}
