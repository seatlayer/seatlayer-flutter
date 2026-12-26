/// The wide layout's seat confirmation, and the two ways to look at a seat.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_confirm_card.dart' show SeatLayerConfirmCard;
import 'picker_internal.dart';
import 'picker_seat_card.dart';
import 'picker_seat_card_options.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The wide layout's seat card, which stands beside the seat it asks about.
///
/// It says what [SeatLayerConfirmCard] says on the phone, and
/// `SeatLayerPickerOptions.seatCard` sets both.
class SeatLayerPickerSeatConfirmation extends StatelessWidget {
  /// Creates a card for [seat], or for the latest selected seat.
  const SeatLayerPickerSeatConfirmation({
    super.key,
    this.seat,
    this.onConfirm,
    this.onCancel,
    this.onViewFromSeat,
    this.onShow3D,
    this.showSeatView = true,
    this.show3D = true,
    this.asksForGuests = true,
  });

  /// The seat being decided on; defaults to the most recent selection.
  final SelectedSeat? seat;

  /// Called after the buyer accepts: once for each seat, where they take
  /// several together, [seat] first.
  final FutureOr<void> Function(SelectedSeat seat)? onConfirm;

  /// Called instead of removing the seat when the buyer closes the card.
  final FutureOr<void> Function(SelectedSeat seat)? onCancel;

  /// Optional replacement for the SDK seat-view action.
  ///
  /// When omitted, the component opens SeatLayer's authored/chart-derived
  /// seat-view surface whenever the negotiated runtime supports it.
  final FutureOr<void> Function(SelectedSeat seat)? onViewFromSeat;

  /// Optional replacement for the SDK's real venue-3D action.
  ///
  /// When omitted, the component enters the negotiated venue scene and flies
  /// to the candidate seat. Unsupported actions remain absent.
  final FutureOr<void> Function(SelectedSeat seat)? onShow3D;

  /// Whether the capability-gated view-from-seat action may be shown.
  final bool showSeatView;

  /// Whether the capability-gated real venue-3D action may be shown.
  final bool show3D;

  /// Whether the card asks how many guests come to a table that is sold as one
  /// to a party of any size. Switch it off where your layout asks that itself.
  final bool asksForGuests;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final seat = this.seat ?? controller.state.selection.lastOrNull;
    final map = controller.state.snapshot?.map;
    // No card over a seat nobody can take, and none over the seat's own view
    // or the venue in 3D, where the phone's card asks. A table prompt asks
    // about its own table.
    if (seat == null ||
        SeatLayerPickerScope.optionsOf(context).readOnly ||
        !controller.mayAskAboutSeat(seat) ||
        controller.hasTablePrompt(seat)) {
      return const SizedBox.shrink();
    }
    final capabilities =
        controller.state.snapshot?.capabilities ?? const <String>{};
    return PickerSeatCard(
      key: PickerSeatCard.keyFor(
        controller,
        seat,
        SeatLayerConfirmCardMode.add,
      ),
      seat: seat,
      wide: true,
      hidden:
          controller.seatView?.hasContent == true || (map?.isVenue3D ?? false),
      onConfirm: onConfirm,
      onCancel: onCancel,
      onViewFromSeat: !showSeatView
          ? null
          : onViewFromSeat ??
              (capabilities.contains('seatView')
                  ? controller.openSeatView
                  : null),
      onShow3D: !show3D
          ? null
          : onShow3D ??
              (capabilities.contains('venue3d')
                  ? controller.showSeatIn3D
                  : null),
      asksForGuests: asksForGuests,
    );
  }
}

/// A reusable view-from-seat action.
///
/// Without [onPressed], it calls the SDK controller and hides itself unless the
/// runtime advertises an authored or honest chart-derived seat view.
class SeatLayerPickerSeatViewButton extends StatelessWidget {
  const SeatLayerPickerSeatViewButton({
    super.key,
    required this.seat,
    this.onPressed,
  });

  final SelectedSeat seat;
  final FutureOr<void> Function(SelectedSeat seat)? onPressed;

  @override
  Widget build(BuildContext context) {
    final state = SeatLayerPickerScope.stateOf(context);
    final theme = seatLayerPickerThemeOf(context);
    final controller = SeatLayerPickerScope.controllerOf(context);
    final action = onPressed ??
        (state.snapshot?.capabilities.contains('seatView') == true
            ? controller.openSeatView
            : null);
    if (action == null) return const SizedBox.shrink();
    return OutlinedButton.icon(
      style: _seatInspectionButtonStyle(context, theme),
      onPressed: state.isBusy ? null : () => action(seat),
      icon: const Icon(Icons.visibility_outlined),
      label: Text(SeatLayerPickerScope.stringsOf(context).viewFromHere),
    );
  }
}

/// A reusable venue-3D action.
///
/// Without [onPressed], it flies to [seat] through the SDK controller and hides
/// itself when the negotiated runtime cannot render real venue 3D.
class SeatLayerPickerSeat3DButton extends StatelessWidget {
  const SeatLayerPickerSeat3DButton({
    super.key,
    required this.seat,
    this.onPressed,
  });

  final SelectedSeat seat;
  final FutureOr<void> Function(SelectedSeat seat)? onPressed;

  @override
  Widget build(BuildContext context) {
    final state = SeatLayerPickerScope.stateOf(context);
    final theme = seatLayerPickerThemeOf(context);
    final controller = SeatLayerPickerScope.controllerOf(context);
    final action = onPressed ??
        (state.snapshot?.capabilities.contains('venue3d') == true
            ? controller.showSeatIn3D
            : null);
    if (action == null) return const SizedBox.shrink();
    final alreadyIn3D = state.snapshot?.map.isVenue3D ?? false;
    return OutlinedButton.icon(
      style: _seatInspectionButtonStyle(context, theme),
      onPressed: state.isBusy ? null : () => action(seat),
      icon: Icon(
        alreadyIn3D
            ? Icons.airline_seat_recline_normal_rounded
            : Icons.view_in_ar_outlined,
      ),
      label: Text(
        alreadyIn3D
            ? SeatLayerPickerScope.stringsOf(context).viewFromThisSeat
            : SeatLayerPickerScope.stringsOf(context).seeItIn3D,
      ),
    );
  }
}

ButtonStyle _seatInspectionButtonStyle(
  BuildContext context,
  SeatLayerResolvedPickerTheme theme,
) =>
    OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(50),
      foregroundColor: theme.text,
      disabledForegroundColor: pickerAlpha(theme.mutedText, .5),
      backgroundColor: Color.alphaBlend(
        pickerAlpha(theme.accent, .055),
        theme.surface,
      ),
      overlayColor: pickerAlpha(theme.accent, .08),
      side: BorderSide(color: pickerAlpha(theme.accent, .18)),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      textStyle: TextStyle(
        fontSize: 13,
        fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.buttonRadius),
      ),
    );
