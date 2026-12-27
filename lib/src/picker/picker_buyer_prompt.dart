/// Which question the picker asks over the map, and where it stands.
///
/// Split out of `picker_adaptive_layout.dart`: the layout places the prompt,
/// and this decides which one is up.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../payloads.dart';
import 'picker_builders.dart';
import 'picker_confirm_card.dart';
import 'picker_options.dart';
import 'picker_prompts.dart';
import 'picker_seat_confirmation.dart';
import 'picker_spotlight_reach.dart';
import 'picker_suite_request_card.dart';
import 'picker_table_party.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';

/// How far the light on the map reaches past [seat], over the others the card
/// asks about.
PickerSpotlightReach pickerCardReach(
  SeatLayerPickerController controller,
  SelectedSeat? seat, {
  required bool removing,
}) {
  if (seat == null) return pickerSpotlightOneSeat;
  // A table that is sold as one stands round its point, with its chairs.
  if (pickerIsWholeTable(seat)) {
    return const (
      offset: Offset.zero,
      spread: SeatLayerSizeTokens.confirmTableLight,
    );
  }
  final asked = controller.askedAbout(seat, removing: removing);
  return pickerSpotlightReach(
    pressed: asked.first.screenPoint,
    asked: asked.map((one) => one.screenPoint),
  );
}

/// Whether [seat] stays out of the cart until its card is answered.
///
/// Not where no card asks about it, and not where a table prompt of the host's
/// does: the cart beside that one has the table already.
bool pickerAsksFirst(
  SeatLayerPickerOptions options,
  SeatLayerPickerBuilders builders,
  SelectedSeat? seat,
) =>
    pickerIsPartyTable(seat)
        ? builders.tablePrompt == null
        : options.chrome.showConfirmCard;

/// What stands over the map now, waiting for the buyer's answer.
class PickerBuyerPrompt {
  const PickerBuyerPrompt._(
    this.child, {
    this.cardAtFoot = false,
    this.cardBesideSeat = false,
    this.area = false,
  });

  static const PickerBuyerPrompt _none = PickerBuyerPrompt._(null);

  /// The prompt, or null while nothing is asked.
  final Widget? child;

  /// Whether [child] is a card at the foot of the map. Any other stands in the
  /// middle of a wide map, or beside its seat.
  final bool cardAtFoot;

  /// Whether [child] is the wide layout's card, which stands beside its seat.
  final bool cardBesideSeat;

  /// Whether [child] asks about a standing area, which has no one place on the
  /// map to leave clear.
  final bool area;

  /// What to ask in the picker above [context].
  ///
  /// [onConfirm] and [onRemove] are the layout's answers for the seat card.
  static PickerBuyerPrompt of(
    BuildContext context, {
    required SeatLayerPickerController controller,
    required SeatLayerPickerBuilders builders,
    required bool wide,
    required bool venue3DUp,
    required bool panoramaUp,
    required FutureOr<void> Function(SelectedSeat seat) onConfirm,
    required FutureOr<void> Function(SelectedSeat seat) onRemove,
  }) {
    final options = SeatLayerPickerScope.optionsOf(context);
    final state = controller.state;
    // The panorama shows one seat's own view: nothing is asked over it, and
    // it stays the buyer's to turn. The question waits under it.
    if (panoramaUp) return _none;
    if (state.generalAdmissionCandidate case final area?
        when !options.readOnly) {
      return PickerBuyerPrompt._(
        area: true,
        // A part of the host's has the whole room over the map, and places
        // itself in it.
        cardAtFoot: !wide && builders.generalAdmissionPrompt == null,
        pickerPart(
          context,
          builders.generalAdmissionPrompt,
          SeatLayerPickerGeneralAdmissionPrompt(
            key: ValueKey<String>('area:${area.id}'),
            area: area,
          ),
        ),
      );
    }
    // Always the phone's card: the page reports no place on the map for a
    // suite that is in no selection.
    if (controller.suiteRequest case final asked? when !options.readOnly) {
      return PickerBuyerPrompt._(
        cardAtFoot: true,
        pickerPart(
          context,
          builders.suiteRequest,
          SeatLayerSuiteRequestCard(
            key: ValueKey<String>('suite:${asked.id}'),
            request: asked,
          ),
        ),
      );
    }
    final pendingSeat = controller.unansweredSeat;
    // The seat card asks for the guests at a table as well. A card of the
    // host's own knows nothing of that, and a table cannot be bought without a
    // number: it keeps its own card there, where there is no seat card, and
    // where the host draws it.
    if (pendingSeat != null &&
        pickerIsPartyTable(pendingSeat) &&
        (!options.confirmSelection ||
            !pickerSeatCardIsReadyMade(options, builders))) {
      return PickerBuyerPrompt._(
        cardAtFoot: !wide && builders.tablePrompt == null,
        pickerPart(
          context,
          builders.tablePrompt,
          SeatLayerPickerTablePrompt(
            key: ValueKey<String>(_question(controller, pendingSeat)),
            table: pendingSeat,
            onConfirm: onConfirm,
            onCancel: onRemove,
          ),
        ),
      );
    }
    final removalSeat =
        pendingSeat == null ? controller.seatAwaitingRemoval : null;
    // An answered card says "Added" before it goes.
    final seat = pendingSeat ?? removalSeat ?? controller.addedSeat;
    if (seat == null || !options.chrome.showConfirmCard) return _none;
    final removing = removalSeat != null;
    final capabilities = state.snapshot?.capabilities ?? const <String>{};
    final onViewFromSeat =
        options.enableSeatView && capabilities.contains('seatView')
            ? (SelectedSeat seat) =>
                _inspect(context, () => controller.openSeatView(seat))
            : null;
    final onShow3D = options.enable3D && capabilities.contains('venue3d')
        ? (SelectedSeat seat) =>
            _inspect(context, () => controller.showSeatIn3D(seat))
        : null;
    // The primary answer is whichever answer the card is asking for, and
    // Cancel is always "leave it as it was": for an add that drops the
    // candidate, for a remove that keeps the seat.
    final onPrimary = removing ? onRemove : onConfirm;
    final onSecondary = removing
        ? (SelectedSeat seat) => controller.dismissSeatRemoval()
        : onRemove;
    // The phone gets the card at the foot of the map, the wide layout beside
    // the seat. Over the 3D scene, which reports no such place, the wide
    // layout has the phone's card too. Only the phone's card carries the
    // second question, so a retap raises that card in either width.
    final atFoot = !wide || venue3DUp;
    return PickerBuyerPrompt._(
      cardAtFoot: atFoot,
      cardBesideSeat: !atFoot,
      !atFoot && !removing
          ? pickerPart(
              context,
              builders.seatConfirmation,
              SeatLayerPickerSeatConfirmation(
                key: ValueKey<String>(_question(controller, seat)),
                seat: seat,
                onConfirm: onPrimary,
                onCancel: onSecondary,
                onViewFromSeat: onViewFromSeat,
                onShow3D: onShow3D,
                asksForGuests: builders.tablePrompt == null,
              ),
            )
          : pickerPart(
              context,
              builders.confirmCard ?? builders.seatConfirmation,
              SeatLayerConfirmCard(
                // An add and a remove about the same seat are two different
                // questions, so they are two different cards.
                key: ValueKey<String>(
                  '${removing ? 'remove' : 'add'}:'
                  '${_question(controller, seat)}',
                ),
                seat: seat,
                mode: removing
                    ? SeatLayerConfirmCardMode.remove
                    : SeatLayerConfirmCardMode.add,
                onConfirm: onPrimary,
                onCancel: onSecondary,
                onViewFromSeat: onViewFromSeat,
                onShow3D: onShow3D,
                asksForGuests: builders.tablePrompt == null,
              ),
            ),
    );
  }

  /// What a prompt about [seat] is keyed by: the seat, and which question
  /// about it this is, so a seat tapped again gets a card of its own.
  static String _question(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) =>
      '${seat.label}#${controller.seatQuestion(seat.label)}';

  /// The controller only completes after the command is accepted. The page's
  /// panorama or 3D state then hides the card without answering it, so
  /// returning to the map restores the same decision.
  static Future<void> _inspect(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    if (context.mounted) await action();
  }
}
