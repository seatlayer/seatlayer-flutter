/// The phone's seat card.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../payloads.dart';
import 'picker_seat_card.dart';
import 'picker_seat_card_options.dart';
import 'picker_styles.dart';
import 'seat_layer_picker_scope.dart';

export 'picker_seat_card_options.dart' show SeatLayerConfirmCardMode;

/// The card that asks whether to take the seat a buyer has pressed.
///
/// The view from the seat, its name and its price, what there is to know about
/// it, its ticket types, how many seats together, and one button. In the
/// picker's own layout it is a sheet across the foot of the phone. In a layout
/// of your own it is a card, wherever you put it inside a
/// [SeatLayerPickerScope].
///
/// What it shows, and your own words on it, are in
/// `SeatLayerPickerOptions.seatCard`.
class SeatLayerConfirmCard extends StatelessWidget {
  /// Creates a card for [seat], or for the latest selected seat.
  const SeatLayerConfirmCard({
    super.key,
    this.seat,
    this.onConfirm,
    this.onCancel,
    this.onViewFromSeat,
    this.onShow3D,
    this.showSeatView = true,
    this.show3D = true,
    this.mode = SeatLayerConfirmCardMode.add,
    this.style,
    this.maxHeight,
    this.asksForGuests = true,
  });

  /// The seat being decided on; defaults to the most recent selection.
  final SelectedSeat? seat;

  /// Called after the buyer accepts: once for each seat, where they take
  /// several together, [seat] first.
  final FutureOr<void> Function(SelectedSeat seat)? onConfirm;

  /// Called instead of removing the seat when the buyer closes the card.
  final FutureOr<void> Function(SelectedSeat seat)? onCancel;

  /// Replaces the SDK's view-from-seat action.
  final FutureOr<void> Function(SelectedSeat seat)? onViewFromSeat;

  /// Replaces the SDK's venue-3D action.
  final FutureOr<void> Function(SelectedSeat seat)? onShow3D;

  /// Whether the card offers the view from the seat, where the event has one.
  final bool showSeatView;

  /// Whether the card offers 3D, where the event has it.
  final bool show3D;

  /// Which of the card's two questions this one asks.
  final SeatLayerConfirmCardMode mode;

  /// Overrides `SeatLayerPickerStyles.confirmCardStyle` for this card.
  final SeatLayerSurfaceStyle? style;

  /// The room a layout of your own gives the card, in logical pixels. Without
  /// it the card takes at most 72% of the screen. Past the room it goes
  /// without the view, and then its words scroll.
  final double? maxHeight;

  /// Whether the card asks how many guests come to a table that is sold as one
  /// to a party of any size. Switch it off where your layout asks that itself.
  final bool asksForGuests;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final seat = this.seat ?? controller.state.selection.lastOrNull;
    // No card over a seat nobody can take: a question with no true answer.
    // None either where a table prompt asks about the same table.
    if (options.readOnly ||
        seat == null ||
        !controller.mayAskAboutSeat(seat) ||
        controller.hasTablePrompt(seat)) {
      return const SizedBox.shrink();
    }
    final capabilities =
        controller.state.snapshot?.capabilities ?? const <String>{};
    return PickerSeatCard(
      key: PickerSeatCard.keyFor(controller, seat, mode),
      seat: seat,
      mode: mode,
      // The view from the seat answers what this card asks. 3D does not: the
      // buyer still looks at the seat from outside.
      hidden: controller.seatView?.hasContent == true,
      onConfirm: onConfirm,
      onCancel: onCancel,
      onViewFromSeat: showSeatView &&
              options.enableSeatView &&
              capabilities.contains('seatView')
          ? onViewFromSeat ?? controller.openSeatView
          : null,
      onShow3D: show3D && options.enable3D && capabilities.contains('venue3d')
          ? onShow3D ?? controller.showSeatIn3D
          : null,
      style: style,
      maxHeight: maxHeight,
      asksForGuests: asksForGuests,
    );
  }
}
