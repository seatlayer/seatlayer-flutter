/// Several seats on one seat card.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';

/// The seats a seat card asks about together: the one the buyer has pressed,
/// and free ones beside it.
///
/// They are chosen on the map while the card asks, and in nobody's cart until
/// the buyer adds them. They can change meanwhile: a seat that another buyer
/// takes leaves them, and the next free one may come in.
@immutable
class SeatLayerSeatsTogether {
  /// Seats that are asked about together.
  const SeatLayerSeatsTogether({
    required this.seatId,
    required this.seatIds,
    required this.most,
  });

  /// The seat the buyer has pressed.
  final String seatId;

  /// All of them, the pressed seat too, in the order of their row.
  final List<String> seatIds;

  /// How many there can be: what is free beside the seat at its price, and
  /// what the buyer's limit leaves.
  final int most;

  /// Reads the page's own report, or null where it reports none.
  static SeatLayerSeatsTogether? fromJson(Object? value) {
    final seatId = jStr(jGet(value, 'seatId'));
    if (seatId == null) return null;
    final seatIds = jListOf(jGet(value, 'seatIds'), (item) => jStr(item));
    if (!seatIds.contains(seatId)) return null;
    return SeatLayerSeatsTogether(
      seatId: seatId,
      seatIds: List<String>.unmodifiable(seatIds),
      most: jInt(jGet(value, 'most')) ?? seatIds.length,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerSeatsTogether &&
      other.seatId == seatId &&
      other.most == most &&
      listEquals(other.seatIds, seatIds);

  @override
  int get hashCode => Object.hash(seatId, most, Object.hashAll(seatIds));
}
