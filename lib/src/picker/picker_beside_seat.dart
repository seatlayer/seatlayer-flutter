/// Where the wide layout's seat card stands: beside the seat it asks about.
/// Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'picker_tokens.g.dart';

/// Where a seat is drawn on the map, and how much of the map it takes round
/// that point where it is a table that is sold as one, its chairs included.
typedef PickerSeatPlace = ({Offset at, Size? table});

/// Places the wide layout's seat card over the seat at a point of the map,
/// under it where the map has no room above, and at its side on a map too
/// short for both. A card a little too tall gets the height there is and
/// scrolls inside.
///
/// The card never covers the seat it asks about, nor the chairs of a table
/// where the map has the room for that. Without a point, or on a map with no
/// room for it anywhere, it stands in the middle of the map.
class PickerBesideSeat extends StatelessWidget {
  /// Places [child] beside the seat at [at].
  const PickerBesideSeat({
    super.key,
    required this.at,
    this.table,
    required this.child,
  });

  /// The seat's centre on the map, in this widget's own coordinates.
  final Offset at;

  /// What a table takes of the map round [at].
  final Size? table;

  /// The card.
  final Widget child;

  /// Whether the card in [context] is placed beside its seat, and so has to
  /// take only the room it needs.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BesideSeat>() != null;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
        delegate: _BesideSeatLayout(at, table),
        child: _BesideSeat(child: child),
      );
}

class _BesideSeat extends InheritedWidget {
  const _BesideSeat({required super.child});

  @override
  bool updateShouldNotify(_BesideSeat oldWidget) => false;
}

const double _edge = SeatLayerSizeTokens.confirmCardTopInset;

/// How near a card comes to the chairs of a table, and to the edge of the map,
/// where that has no more room.
const double _near = _edge / 3;

/// How far from the middle of a seat, or of a [table], its card stands: [clear]
/// from the chairs.
Offset _gap(Size? table, [double clear = _edge]) => Offset(
      math.max(
        SeatLayerSizeTokens.confirmCardWideSeatGap,
        (table?.width ?? 0) / 2 + clear,
      ),
      math.max(
        SeatLayerSizeTokens.confirmCardWideSeatGap,
        (table?.height ?? 0) / 2 + clear,
      ),
    );

/// Where a card of [card]'s size belongs on a [map] beside the seat [at], or
/// beside a [table] of that size round it.
Offset pickerBesideSeat({
  required Size card,
  required Size map,
  required Offset at,
  Size? table,
}) =>
    _free(card, map, at, _gap(table)) ??
    // A table that fills the map: the card comes nearer to its chairs and to
    // the map's edge, and then only its middle is kept free.
    (table == null
        ? null
        : _free(card, map, at, _gap(table, _near), _near) ??
            _free(card, map, at, _gap(null))) ??
    Offset(
      (map.width - card.width) / 2,
      math.max(0, (map.height - card.height) / 2),
    );

/// The place of [card] that leaves [gap] round [at] and [edge] at the map's own
/// edges free, or null where the map has none.
Offset? _free(
  Size card,
  Size map,
  Offset at,
  Offset gap, [
  double edge = _edge,
]) {
  final left = math.max<double>(
    edge,
    math.min(at.dx - card.width / 2, map.width - edge - card.width),
  );
  final above = at.dy - gap.dy - card.height;
  if (above >= edge) return Offset(left, above);
  final below = at.dy + gap.dy;
  if (below + card.height <= map.height - edge) return Offset(left, below);
  // At the side with more room, level with the seat as far as the map lets it.
  final level = math.max<double>(
    edge,
    math.min(at.dy - card.height / 2, map.height - edge - card.height),
  );
  final side =
      at.dx <= map.width / 2 ? at.dx + gap.dx : at.dx - gap.dx - card.width;
  if (side >= edge && side + card.width <= map.width - edge) {
    return Offset(side, level);
  }
  return null;
}

/// The most height a card beside the seat [at] may take, so that it fits over
/// or under it, or null where neither side has room worth scrolling in. At the
/// side of a [table] the whole height of the map is free.
double? pickerRoomBesideSeat({
  required Size map,
  required Offset at,
  Size? table,
}) {
  final gap = _gap(table);
  if (table != null &&
      math.max(at.dx, map.width - at.dx) - gap.dx - _edge >=
          SeatLayerSizeTokens.confirmCardWideMaxWidth) {
    return map.height - _edge * 2;
  }
  final room = math.max(at.dy, map.height - at.dy) - gap.dy - _edge;
  if (room >= SeatLayerSizeTokens.confirmCardWideMinHeight) return room;
  return table == null ? null : pickerRoomBesideSeat(map: map, at: at);
}

class _BesideSeatLayout extends SingleChildLayoutDelegate {
  const _BesideSeatLayout(this.at, this.table);

  final Offset at;
  final Size? table;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // A card taller than its room scrolls inside rather than cover the seat, as
    // long as that room is enough to be useful.
    final room =
        pickerRoomBesideSeat(map: constraints.biggest, at: at, table: table);
    final loose = constraints.loosen();
    return room == null
        ? loose
        : loose.copyWith(maxHeight: math.min(room, loose.maxHeight));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      pickerBesideSeat(card: childSize, map: size, at: at, table: table);

  @override
  bool shouldRelayout(_BesideSeatLayout oldDelegate) =>
      oldDelegate.at != at || oldDelegate.table != table;
}
