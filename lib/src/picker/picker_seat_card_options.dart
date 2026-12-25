/// What a host sets about the seat card.
library;

import 'package:flutter/foundation.dart';

import '../payloads.dart';

/// The two questions the seat card asks.
///
/// [add] is about a seat the buyer has pressed and not taken yet. [remove] is
/// the same card about a seat that is in the cart already, after a second
/// press on it: only its button changes, and closing the card keeps the seat.
enum SeatLayerConfirmCardMode {
  /// Asking whether to put the seat in the cart.
  add,

  /// Asking whether to take the seat back out of it.
  remove,
}

/// Your own words for the seat card about [seat]: one line or two, or null for
/// none. The first is the one read at a glance.
typedef SeatLayerSeatCardText = List<String>? Function(
  SelectedSeat seat,
  SeatLayerConfirmCardMode mode,
);

/// What the seat card shows, and your own words on it.
@immutable
class SeatLayerSeatCardOptions {
  /// Creates the options; the card shows everything it knows by default.
  const SeatLayerSeatCardOptions({
    this.showPrice = true,
    this.showCategory = true,
    this.showView = true,
    this.showSeatsTogether = true,
    this.showEntrance = true,
    this.text,
  });

  /// Whether the card says what the seat costs.
  final bool showPrice;

  /// Whether the card names the seat's category, with its colour.
  final bool showCategory;

  /// Whether the card opens with the view from the seat.
  final bool showView;

  /// Whether the buyer can take the free seats beside this one with it.
  final bool showSeatsTogether;

  /// Whether the card names the way in to the seat.
  final bool showEntrance;

  /// Your own words, in a box of their own.
  ///
  /// Two lines are drawn, each of at most 160 letters. The card goes without
  /// them where this throws.
  final SeatLayerSeatCardText? text;

  @override
  bool operator ==(Object other) =>
      other is SeatLayerSeatCardOptions &&
      other.showPrice == showPrice &&
      other.showCategory == showCategory &&
      other.showView == showView &&
      other.showSeatsTogether == showSeatsTogether &&
      other.showEntrance == showEntrance &&
      other.text == text;

  @override
  int get hashCode => Object.hash(
        showPrice,
        showCategory,
        showView,
        showSeatsTogether,
        showEntrance,
        text,
      );
}
