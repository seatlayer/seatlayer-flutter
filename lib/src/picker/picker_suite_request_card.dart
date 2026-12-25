/// The card of a suite that shows no price: what it is, and the way to ask.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../open_enums.dart';
import 'picker_blocked_regions.dart';
import 'picker_haptics.dart';
import 'picker_internal.dart';
import 'picker_seat_card_parts.dart';
import 'picker_seat_card_primary.dart';
import 'picker_seat_card_shell.dart';
import 'picker_seat_card_words.dart';
import 'picker_seat_notes.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_suite_request.dart';
import 'picker_suite_request_form.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The suite the buyer has pressed, which the organizer sells on request.
///
/// It draws `SeatLayerPickerController.suiteRequest` and nothing without one.
/// Its button opens the form, over the whole picker, and the form sends the
/// request; × takes the card down. The ready-made layout places it at the foot
/// of the map. In a layout of your own, put it over the map and switch on
/// `SeatLayerPickerOptions.suiteRequests`.
class SeatLayerSuiteRequestCard extends StatefulWidget {
  /// Creates the card for [request], or for the suite that is asked for now.
  const SeatLayerSuiteRequestCard({super.key, this.request, this.style});

  /// The suite on the card; defaults to the controller's own.
  final SeatLayerPickerSuiteRequest? request;

  /// Overrides [SeatLayerPickerStyles.confirmCardStyle] for this card.
  final SeatLayerSurfaceStyle? style;

  @override
  State<SeatLayerSuiteRequestCard> createState() =>
      _SeatLayerSuiteRequestCardState();
}

class _SeatLayerSuiteRequestCardState extends State<SeatLayerSuiteRequestCard> {
  /// The suite this card was opened for, and what was typed for it.
  String? _id;
  PickerSuiteFormState? _typed;
  bool _formOpen = false;

  bool _leaving = false;

  @override
  void dispose() {
    _typed?.dispose();
    super.dispose();
  }

  /// Another suite: a card and a form of its own.
  void _start(SeatLayerPickerController controller, String id) {
    _id = id;
    _typed?.dispose();
    _typed = PickerSuiteFormState()..addListener(_heard);
    _leaving = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.emitHaptic(PickerHapticCue.cardArrived);
    });
  }

  /// Sent after the buyer had gone back to the card: they are told all the
  /// same.
  void _heard() {
    if (mounted && !_formOpen && _typed?.sent == true) unawaited(_openForm());
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final request = widget.request ?? controller.suiteRequest;
    final options = SeatLayerPickerScope.optionsOf(context);
    final state = controller.state;
    if (request == null ||
        options.readOnly ||
        controller.seatView?.hasContent == true) {
      return const SizedBox.shrink();
    }
    if (_id != request.id) _start(controller, request.id);

    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final shows = options.seatCard;
    final notes = seatLayerSuiteNotes(request.suite);
    final names = (
      place: <String>[
        if (shows.showCategory && request.kindText.isNotEmpty) request.kindText,
        if (request.guestsText.isNotEmpty) request.guestsText,
      ].join(pickerFactSeparator),
      title: request.name,
    );
    final price = shows.showPrice && request.priceText.isNotEmpty
        ? request.priceText
        : null;
    return PickerCardShell(
      style: (theme.styles.confirmCardStyle ?? const SeatLayerSurfaceStyle())
          .merge(widget.style),
      spoken: strings.seatIdentity(<String>[
        names.title,
        if (names.place.isNotEmpty) names.place,
        if (price != null) price,
      ]),
      acts: <PickerCardAct>[
        (label: request.askText, act: _openForm),
        (label: strings.cancel, act: () => unawaited(_close(controller))),
      ],
      onClose: () => _close(controller),
      head: (besideClose) => PickerSeatCardHead(
        names: names,
        color: !shows.showCategory
            ? null
            : pickerColor(
                  state.categories
                      .where((item) => item.key == request.categoryKey)
                      .firstOrNull
                      ?.color,
                ) ??
                theme.accent,
        price: price,
        // "Price on request" is a sentence, and no figure to line up.
        priceQuiet: true,
        besideClose: besideClose,
      ),
      parts: <Widget>[
        if (notes.isNotEmpty) SeatLayerSeatNotes(rows: notes),
      ],
      look: _look(controller, request, strings),
      answerLabels: <String>[request.askText],
      answer: PickerSeatCardPrimary(
        label: request.askText,
        style: theme.styles.primaryButtonStyle,
        onPressed: _openForm,
      ),
    );
  }

  /// One way to look first, as on a seat's card: around it in 3D, or inside
  /// the venue the view from the seat that was pressed.
  PickerCardLook? _look(
    SeatLayerPickerController controller,
    SeatLayerPickerSuiteRequest request,
    SeatLayerPickerStrings strings,
  ) {
    final options = SeatLayerPickerScope.optionsOf(context);
    final snapshot = controller.state.snapshot;
    final capabilities = snapshot?.capabilities ?? const <String>{};
    final busy = controller.state.isBusy;
    if (!(snapshot?.map.isVenue3D ?? false) &&
        options.enable3D &&
        capabilities.contains('venue3d')) {
      return (
        icon: Icons.view_in_ar_outlined,
        label: strings.lookAround,
        name: strings.lookAround,
        onPressed: busy
            ? null
            : () => ignorePickerAction(
                  controller.setBuyerView(
                    SeatLayerBuyerView.venue3D,
                    flyToSeatId: request.seatId,
                  ),
                ),
      );
    }
    if (!options.enableSeatView || !capabilities.contains('seatView')) {
      return null;
    }
    return (
      icon: Icons.visibility_outlined,
      label: strings.viewFromHere,
      name: strings.viewFromThisSeat,
      onPressed: busy
          ? null
          : () => ignorePickerAction(
                controller.openSeatViewById(request.seatId),
              ),
    );
  }

  /// The form over the picker, until the buyer comes back or it is sent.
  Future<void> _openForm() async {
    final typed = _typed;
    final controller = SeatLayerPickerScope.controllerOf(context);
    final request = widget.request ?? controller.suiteRequest;
    if (_formOpen || typed == null || request == null) return;
    _formOpen = true;
    controller.suiteFormOpen = true;
    try {
      await SeatLayerBlockedRegionScope.coverWhile(
        context,
        () => showPickerSuiteForm(context, request: request, typed: typed),
      );
    } finally {
      _formOpen = false;
      controller.suiteFormOpen = false;
    }
    // The organizer has it: the card would only ask again.
    if (typed.sent) ignorePickerAction(controller.dismissSuiteRequest());
  }

  Future<bool> _close(SeatLayerPickerController controller) async {
    if (_leaving) return true;
    _leaving = true;
    controller.emitHaptic(PickerHapticCue.cardCancelled);
    try {
      await controller.dismissSuiteRequest();
    } catch (_) {
      // Its light may stay on the map; the card has gone either way.
    }
    return true;
  }
}
