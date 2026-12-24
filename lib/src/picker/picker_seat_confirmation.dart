/// The wide layout's seat confirmation, and the two ways to look at a seat.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_beside_seat.dart';
import 'picker_card_scroll.dart';
import 'picker_confirm_card.dart' show PickerSeatCardPrimary;
import 'picker_internal.dart';
import 'picker_offer.dart';
import 'picker_seat_card_face.dart';
import 'picker_seat_identity.dart';
import 'picker_seat_notes.dart';
import 'picker_styles.dart';
import 'picker_suites.dart';
import 'picker_ticket_tiers.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';

class SeatLayerPickerSeatConfirmation extends StatefulWidget {
  const SeatLayerPickerSeatConfirmation({
    super.key,
    this.seat,
    this.onConfirm,
    this.onCancel,
    this.onViewFromSeat,
    this.onShow3D,
    this.showSeatView = true,
    this.show3D = true,
  });

  final SelectedSeat? seat;
  final FutureOr<void> Function(SelectedSeat seat)? onConfirm;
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

  @override
  State<SeatLayerPickerSeatConfirmation> createState() =>
      _SeatLayerPickerSeatConfirmationState();
}

class _SeatLayerPickerSeatConfirmationState
    extends State<SeatLayerPickerSeatConfirmation> {
  String? _tierId;

  /// Whether the notes and the ticket types are taller than their room.
  bool _bodyOverflows = false;

  /// The seat, and which question about it, that was answered here.
  (String, int)? _answered;

  @override
  void didUpdateWidget(covariant SeatLayerPickerSeatConfirmation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seat?.label != widget.seat?.label) {
      _tierId = widget.seat?.tierId;
      _answered = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (SeatLayerPickerScope.optionsOf(context).readOnly) {
      return const SizedBox.shrink();
    }
    final seat = widget.seat ?? controller.state.selection.lastOrNull;
    final immersiveUp = controller.seatView?.hasContent == true ||
        (controller.state.snapshot?.map.isVenue3D ?? false);
    if (seat == null || immersiveUp) return const SizedBox.shrink();
    final question = (seat.label, controller.seatQuestion(seat.label));
    if (question == _answered) return const SizedBox.shrink();
    // No card over a seat the buyer cannot take, whichever runtime reported it.
    if (!controller.mayAskAboutSeat(seat)) return const SizedBox.shrink();
    // A seat of a whole suite stands for all of it; see SeatLayerConfirmCard.
    final suite = controller.state.suiteBehind(seat.suite);
    final tiers = suite == null
        ? seat.tiers ?? const <CategoryTier>[]
        : const <CategoryTier>[];
    _tierId ??= seat.tierId ?? tiers.firstOrNull?.id;
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final category = controller.state.categories
        .where((item) => item.key == seat.categoryKey)
        .firstOrNull;
    final categoryColor = pickerColor(category?.color) ?? theme.accent;
    final categoryLabel = pickerBandName(suite, category?.label) ??
        seat.categoryKey ??
        strings.ticketWord;
    // The same rows the phone's card draws, in the same order.
    final notes = suite == null
        ? seatLayerSeatNotesFor(seat, strings)
        : seatLayerSuiteNotes(suite);
    final selectedPrice = suite == null
        ? seatLayerPickerSelectedPrice(seat, _tierId)
        : suite.price;
    final selectedCurrency =
        suite?.currency ?? seatLayerPickerSelectedCurrency(seat, _tierId);
    final maxHeight = MediaQuery.sizeOf(context).height * .72;
    final capabilities =
        controller.state.snapshot?.capabilities ?? const <String>{};
    final viewFromSeat = widget.showSeatView
        ? widget.onViewFromSeat ??
            (capabilities.contains('seatView') ? controller.openSeatView : null)
        : null;
    final show3D = widget.show3D
        ? widget.onShow3D ??
            (capabilities.contains('venue3d') ? controller.showSeatIn3D : null)
        : null;
    final busy = controller.state.isBusy;
    final hasTiers =
        tiers.length > 1 || tiers.firstOrNull?.buyerMessage != null;
    PickerCardLook look(
      IconData icon,
      String label,
      FutureOr<void> Function(SelectedSeat seat) action,
    ) =>
        (
          icon: icon,
          label: label,
          name: label,
          onPressed: busy ? null : () => _inspect(seat, action),
        );
    final view = viewFromSeat == null
        ? null
        : look(Icons.visibility_outlined, strings.viewFromHere, viewFromSeat);
    final venue = show3D == null
        ? null
        : look(Icons.view_in_ar_outlined, strings.seeItIn3D, show3D);

    final shrink = PickerBesideSeat.of(context) ? 1.0 : null;
    return Align(
      alignment: Alignment.center,
      widthFactor: shrink,
      heightFactor: shrink,
      child: Padding(
        padding: EdgeInsets.all(shrink == null ? 12 : 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SeatLayerSizeTokens.confirmCardWideMaxWidth,
            maxHeight: maxHeight,
          ),
          child: SeatLayerTypeScale.card(
            child: PickerSeatCardSurface(
              style: theme.styles.confirmCardStyle ??
                  const SeatLayerSurfaceStyle(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PickerSeatCardHead(
                    seat: seat,
                    suite: suite,
                    color: categoryColor,
                    categoryName: categoryLabel,
                    price: tiers.length > 1 && !_bodyOverflows
                        ? null
                        : selectedPrice,
                    currency: selectedCurrency,
                  ),
                  if (notes.isNotEmpty || hasTiers)
                    Flexible(
                      child: PickerCardScroll(
                        ground: theme.styles.confirmCardStyle?.color ??
                            theme.surface,
                        onOverflow: (overflows) =>
                            setState(() => _bodyOverflows = overflows),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (notes.isNotEmpty) ...[
                              const SizedBox(
                                height: SeatLayerSizeTokens.confirmHeadGapBelow,
                              ),
                              SeatLayerSeatNotes(rows: notes, compact: true),
                            ],
                            if (hasTiers)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  SeatLayerSizeTokens.confirmHeadGapBelow,
                                  10,
                                  0,
                                ),
                                child: tiers.length > 1
                                    ? Semantics(
                                        container: true,
                                        explicitChildNodes: true,
                                        label: strings.ticketType,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            for (final (index, tier)
                                                in tiers.indexed)
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top: index == 0
                                                      ? 0
                                                      : SeatLayerSizeTokens
                                                          .confirmTierGap,
                                                ),
                                                child:
                                                    SeatLayerPickerSeatTierChoice(
                                                  tier: tier,
                                                  offer: controller.state
                                                      .priceOfferOf(
                                                    seat.categoryKey,
                                                    tierId: tier.id,
                                                  ),
                                                  currency:
                                                      seat.currency ?? 'USD',
                                                  selected: _tierId == tier.id,
                                                  enabled: !busy,
                                                  onTap: () => setState(
                                                    () => _tierId = tier.id,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      )
                                    : Text(
                                        tiers.first.buyerMessage!,
                                        style: TextStyle(
                                          color: theme.mutedText,
                                          fontSize: 11,
                                          height: 1.4,
                                          fontFamily: theme.fontFamily,
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: PickerCardAnswers(
                        closeName: strings.cancel,
                        onClose: busy ? null : () => _cancel(controller, seat),
                        closeStyle: theme.styles.secondaryButtonStyle,
                        // The venue in 3D has its words; the view from the
                        // seat is the square beside it where both exist.
                        look: venue ?? view,
                        extra: venue == null ? null : view,
                        primaryStyle: theme.styles.primaryButtonStyle,
                        primaryLabels: <String>[
                          pickerConfirmLabel(seat, suite, strings),
                        ],
                        primary: PickerSeatCardPrimary(
                          label: pickerConfirmLabel(seat, suite, strings),
                          style: theme.styles.primaryButtonStyle,
                          onPressed:
                              busy ? null : () => _confirm(controller, seat),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) async {
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    final question = (seat.label, controller.seatQuestion(seat.label));
    try {
      var taken = seat;
      if (seat.suite == null && _tierId != null && _tierId != seat.tierId) {
        await controller.setSeatTier(seat.id, _tierId);
        taken = pickerSeatNow(controller.value.selection, seat);
      }
      await widget.onConfirm?.call(taken);
      callbacks.onSeatSelected?.call(taken);
      if (mounted) setState(() => _answered = question);
    } catch (_) {
      // The controller keeps the typed failure in picker state for native UI.
    }
  }

  Future<void> _cancel(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) async {
    final question = (seat.label, controller.seatQuestion(seat.label));
    try {
      if (widget.onCancel != null) {
        await widget.onCancel!(seat);
      } else {
        await controller.removeObject(seat.label);
      }
      if (mounted) setState(() => _answered = question);
    } catch (_) {
      // The controller keeps the typed failure in picker state for native UI.
    }
  }

  Future<void> _inspect(
    SelectedSeat seat,
    FutureOr<void> Function(SelectedSeat seat) action,
  ) async {
    try {
      await action(seat);
    } catch (_) {
      // Controller-backed actions already publish a typed picker error. A
      // custom action can render its own failure while this card stays put.
    }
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

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? get lastOrNull => isEmpty ? null : last;
}
