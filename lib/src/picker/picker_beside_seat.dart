/// Where the wide layout's seat card stands: beside the seat it asks about.
/// Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'picker_tokens.g.dart';

/// Places the wide layout's seat card over the seat at a point of the map,
/// or under it where the map has no room above.
///
/// The card never covers the seat it asks about. Without a point, or on a map
/// with room neither above nor below, it stands in the middle of the map.
class PickerBesideSeat extends StatelessWidget {
  /// Places [child] beside the seat at [at].
  const PickerBesideSeat({super.key, required this.at, required this.child});

  /// The seat's centre on the map, in this widget's own coordinates.
  final Offset at;

  /// The card.
  final Widget child;

  /// Whether the card in [context] is placed beside its seat, and so has to
  /// take only the room it needs.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BesideSeat>() != null;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
        delegate: _BesideSeatLayout(at),
        child: _BesideSeat(child: child),
      );
}

class _BesideSeat extends InheritedWidget {
  const _BesideSeat({required super.child});

  @override
  bool updateShouldNotify(_BesideSeat oldWidget) => false;
}

/// Where a card of [card]'s size belongs on a [map] beside the seat [at].
Offset pickerBesideSeat({
  required Size card,
  required Size map,
  required Offset at,
}) {
  const gap = SeatLayerSizeTokens.confirmCardWideSeatGap;
  const edge = SeatLayerSizeTokens.confirmCardTopInset;
  final left = math.max<double>(
    edge,
    math.min(at.dx - card.width / 2, map.width - edge - card.width),
  );
  final above = at.dy - gap - card.height;
  if (above >= edge) return Offset(left, above);
  final below = at.dy + gap;
  if (below + card.height <= map.height - edge) return Offset(left, below);
  return Offset(
    (map.width - card.width) / 2,
    math.max(0, (map.height - card.height) / 2),
  );
}

class _BesideSeatLayout extends SingleChildLayoutDelegate {
  const _BesideSeatLayout(this.at);

  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      pickerBesideSeat(card: childSize, map: size, at: at);

  @override
  bool shouldRelayout(_BesideSeatLayout oldDelegate) => oldDelegate.at != at;
}
