/// Where a card at the foot of the map stands, how tall it may be, and what it
/// covers. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'picker_tokens.g.dart';

/// The gap between the card and the nearest seat the map should keep clear of
/// it.
const double seatLayerConfirmCardSeatGap =
    SeatLayerSizeTokens.confirmCardSeatGap;

/// The daylight under a card that floats, and does not stand on the foot of
/// the screen.
const double seatLayerConfirmCardRestInset =
    SeatLayerSizeTokens.confirmCardRestInset;

/// The closest a card that floats may come to the top of the map.
const double seatLayerConfirmCardTopInset =
    SeatLayerSizeTokens.confirmCardTopInset;

/// What a card with much to say leaves of the map above it.
const double seatLayerConfirmCardMapStrip = 72;

/// The strip a card with a view leaves free above itself, under the map's top
/// chrome: two hit targets, where `picker.frameSeat` puts the seat it asks
/// about.
const double seatLayerConfirmCardSeatStrip =
    SeatLayerSizeTokens.minimumHitTarget * 2;

/// The share of the screen a card may take where no map gives it a room.
const double seatLayerConfirmCardMaxHeightShare = .72;

/// How tall a card may be: with its words alone, and with a view over them.
typedef SeatLayerConfirmCardRoom = ({double words, double withView});

/// How tall a card may be in an area [height] tall, over the chrome at its
/// foot and the daylight under a card that floats. Null for an area not
/// measured yet.
///
/// The chrome at the top is idle while a card asks, so words may stand over
/// it. A picture is no reason to hide the seat: with one the card stops under
/// that chrome and the strip for the seat.
SeatLayerConfirmCardRoom? seatLayerConfirmCardRoom({
  required double height,
  double topInset = 0,
  double bottomInset = 0,
  double restInset = seatLayerConfirmCardRestInset,
}) {
  if (!(height > 0)) return null;
  final over = height - math.max(0, bottomInset) - restInset;
  return (
    words: math.max(0, over - seatLayerConfirmCardMapStrip),
    withView: math.max(
      0,
      over - math.max(0, topInset) - seatLayerConfirmCardSeatStrip,
    ),
  );
}

/// Where the top edge of a [card] belongs in [area].
///
/// The card has one home, at the foot, so its buttons are under the same thumb
/// every time. It is the map that moves, to keep the seat above it: see
/// [seatLayerConfirmSheetBand].
///
/// A card taller than the room under the chrome at the top keeps its resting
/// place and rises over that chrome, which is idle while it asks.
double seatLayerConfirmCardTop({
  required Size card,
  required Size area,
  double topInset = 0,
  double bottomInset = 0,
  double restInset = seatLayerConfirmCardRestInset,
  double headroom = seatLayerConfirmCardTopInset,
}) {
  final top = area.height - bottomInset - restInset - card.height;
  return top < topInset + headroom ? math.max(headroom, top) : top;
}

/// What a card whose top edge is at [cardTop] covers of a map [mapHeight]
/// tall, as a bottom inset, with [seatGap] of daylight above it.
///
/// 0 where the card covers none of the map, and where it leaves no band of it at
/// all: an inset taller than the map would ask the page to frame into nothing.
double seatLayerConfirmSheetBand({
  required double cardTop,
  required double mapHeight,
  double topInset = 0,
  double seatGap = seatLayerConfirmCardSeatGap,
}) {
  if (cardTop >= mapHeight) return 0;
  final band = mapHeight - cardTop + seatGap;
  return mapHeight - topInset - band <= 0 ? 0 : math.max(0, band);
}

/// Tells the card below it how much room it has, and whether it is the sheet
/// at the foot of the screen. Not exported.
class SeatLayerConfirmCardRoomScope extends InheritedWidget {
  /// Gives the card below [room].
  const SeatLayerConfirmCardRoomScope({
    super.key,
    required this.room,
    this.docked = false,
    required super.child,
  });

  /// The room, or null before the map has a height.
  final SeatLayerConfirmCardRoom? room;

  /// Whether the card stands on the foot of the screen, from side to side.
  final bool docked;

  /// The scope above [context], if any.
  static SeatLayerConfirmCardRoomScope? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SeatLayerConfirmCardRoomScope>();

  @override
  bool updateShouldNotify(SeatLayerConfirmCardRoomScope oldWidget) =>
      oldWidget.room != room || oldWidget.docked != docked;
}
