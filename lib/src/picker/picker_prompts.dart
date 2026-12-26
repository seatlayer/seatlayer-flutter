/// Quantity prompts: a table's guests, and the tickets of a standing area.
///
/// Both are the seat card with one number on it: they ask the buyer the same
/// question. The plus and the minus are the whole interface: a keyboard for a
/// number between two and eight is a keyboard nobody needed.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_builders.dart';
import 'picker_internal.dart';
import 'picker_places_card.dart';
import 'picker_seat_card_parts.dart';
import 'picker_standing_amounts.dart';
import 'picker_table_party.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// How many guests will sit at one table.
///
/// The seat card asks this itself, with the view from the table. This prompt is
/// for a layout without it, and for one with a seat card of its own. While it
/// is up, the seat card leaves the table to it.
class SeatLayerPickerTablePrompt extends StatefulWidget {
  /// Creates the table prompt.
  const SeatLayerPickerTablePrompt({
    super.key,
    required this.table,
    this.onConfirm,
    this.onCancel,
    this.onKeep,
  });

  /// The table the buyer tapped.
  final SelectedSeat table;

  /// Called once the number of guests is committed.
  final FutureOr<void> Function(SelectedSeat table)? onConfirm;

  /// Replaces the default "give the table back" action.
  final FutureOr<void> Function(SelectedSeat table)? onCancel;

  /// Called when the buyer closes the prompt about a table that is in the cart,
  /// which stays there as it was.
  final FutureOr<void> Function(SelectedSeat table)? onKeep;

  @override
  State<SeatLayerPickerTablePrompt> createState() =>
      _SeatLayerPickerTablePromptState();
}

class _SeatLayerPickerTablePromptState
    extends State<SeatLayerPickerTablePrompt> {
  /// The number the buyer has set, which may not be drawn yet.
  int? _chosen;

  /// Whether the table has been taken or given back.
  bool _answered = false;

  SeatLayerPickerController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _askInPlaceOfCard(SeatLayerPickerScope.controllerOf(context));
  }

  @override
  void didUpdateWidget(SeatLayerPickerTablePrompt old) {
    super.didUpdateWidget(old);
    if (old.table.label == widget.table.label) return;
    _controller?.tablePromptGone(this);
    _controller = null;
    _chosen = null;
    _answered = false;
    _askInPlaceOfCard(SeatLayerPickerScope.controllerOf(context));
  }

  @override
  void dispose() {
    _controller?.tablePromptGone(this);
    super.dispose();
  }

  void _askInPlaceOfCard(SeatLayerPickerController controller) {
    if (identical(_controller, controller)) return;
    _controller?.tablePromptGone(this);
    _controller = controller..tablePromptUp(this, widget.table.label);
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (SeatLayerPickerScope.optionsOf(context).readOnly) {
      return const SizedBox.shrink();
    }
    final state = controller.state;
    final table = controller.seatNow(widget.table);
    final range = pickerPartyRange(state.snapshot, table);
    int guests() => (_chosen ?? table.quantity ?? range.least)
        .clamp(range.least, range.most);
    final inCart = controller.isInCart(table);
    final count = guests();
    Future<void> remove() async {
      if (widget.onCancel case final cancel?) {
        await cancel(widget.table);
      } else {
        await controller.removeObject(widget.table.label);
      }
      _finish();
    }

    return PickerPlacesCard(
      key: ValueKey<String>(widget.table.label),
      words: pickerTableWords(
        context,
        table,
        guests: count,
        range: range,
        inCart: inCart,
      ),
      color: pickerPlacesColor(context, table.categoryKey),
      guests: true,
      count: count,
      least: range.least,
      most: range.most,
      steps: range.least < range.chairs,
      answered: _answered,
      onStep: (by) => setState(
        () => _chosen = (guests() + by).clamp(range.least, range.most),
      ),
      onAnswer: () async {
        final wanted = guests();
        if (!inCart || wanted != table.quantity) {
          await controller.setTableQuantity(
            label: widget.table.label,
            quantity: wanted,
          );
        }
        await widget.onConfirm?.call(widget.table);
        _finish();
      },
      onClose: !inCart
          ? remove
          : () async {
              await widget.onKeep?.call(widget.table);
              controller.dismissSeatRemoval();
              _finish();
            },
      onRemove: inCart ? remove : null,
    );
  }

  /// The ready-made layout takes an answered card away in its own time, as it
  /// was.
  void _finish() {
    if (mounted && pickerIsReadyMade(context)) setState(() => _answered = true);
  }
}

/// How many places to take in one standing area.
///
/// It is the seat card with another question on it, over the whole room it is
/// given: at the foot of a phone, and in the middle of a larger screen.
class SeatLayerPickerGeneralAdmissionPrompt extends StatefulWidget {
  /// Creates the standing-area prompt.
  const SeatLayerPickerGeneralAdmissionPrompt({
    super.key,
    this.area,
    this.onConfirmed,
    this.onCancel,
  });

  /// The area to ask about, or null to read the controller's candidate.
  final GAArea? area;

  /// Called once the quantity is committed.
  final FutureOr<void> Function(GAArea area)? onConfirmed;

  /// Called when the buyer backs out.
  final VoidCallback? onCancel;

  @override
  State<SeatLayerPickerGeneralAdmissionPrompt> createState() =>
      _SeatLayerPickerGeneralAdmissionPromptState();
}

class _SeatLayerPickerGeneralAdmissionPromptState
    extends State<SeatLayerPickerGeneralAdmissionPrompt> {
  /// The number the buyer has set, which may not be drawn yet.
  int _quantity = 1;
  String? _tierId;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    if (options.readOnly) return const SizedBox.shrink();
    final state = controller.state;
    final area = widget.area ?? state.generalAdmissionCandidate;
    if (area == null) return const SizedBox.shrink();
    final strings = SeatLayerPickerScope.stringsOf(context);
    final tiers = area.tiers ?? const <CategoryTier>[];
    final tier = tiers.where((one) => one.id == _tierId).firstOrNull ??
        tiers.firstOrNull;
    final snapshot = state.snapshot;
    final live = seatLayerLiveStandingArea(area, snapshot);
    final amounts = seatLayerStandingAmounts(live, snapshot);
    int quantity() =>
        amounts == null ? 0 : _quantity.clamp(amounts.minimum, amounts.maximum);
    final hasTiers =
        tiers.length > 1 || PickerCardTiers.loneNote(tiers, strings) != null;
    return PickerPlacesCard(
      key: ValueKey<String>(area.id),
      words: pickerAreaWords(
        context,
        live,
        tier: tier,
        quantity: quantity(),
        maximum: amounts?.maximum ?? 0,
        available: seatLayerStandingPlacesFree(live, snapshot),
      ),
      color: pickerPlacesColor(context, area.categoryKey),
      guests: live.bookingMode == 'whole' || live.bookingMode == 'variable',
      tiers: !hasTiers
          ? null
          : PickerCardTiers(
              categoryKey: area.categoryKey,
              tiers: tiers,
              currency: area.currency ?? snapshot?.currency ?? 'USD',
              selectedId: tier?.id,
              showPrice: options.seatCard.showPrice,
              onSelected: state.isBusy
                  ? null
                  : (tierId) => setState(() => _tierId = tierId),
            ),
      count: quantity(),
      least: amounts?.minimum ?? 0,
      most: amounts?.maximum ?? 0,
      // The layout takes the card away once the question is over, and the card
      // is what it was until then.
      answered: widget.area != null &&
          state.generalAdmissionCandidate == null &&
          pickerIsReadyMade(context),
      onStep: (by) => setState(() {
        if (amounts == null) return;
        _quantity = (quantity() + by).clamp(amounts.minimum, amounts.maximum);
      }),
      onAnswer: amounts == null || !state.canMutateInventory
          ? null
          : () async {
              await controller.setGeneralAdmissionQuantity(
                areaId: area.id,
                quantitiesByTier: <String?, int>{tier?.id: quantity()},
              );
              await widget.onConfirmed?.call(area);
            },
      onClose: () {
        controller.dismissGeneralAdmissionCandidate();
        widget.onCancel?.call();
      },
    );
  }
}

/// The colour of the category [key], or null where the seat card leaves it out.
Color? pickerPlacesColor(BuildContext context, String? key) {
  if (!SeatLayerPickerScope.optionsOf(context).seatCard.showCategory) {
    return null;
  }
  final category = SeatLayerPickerScope.stateOf(context)
      .categories
      .where((item) => item.key == key)
      .firstOrNull;
  return pickerColor(category?.color) ?? seatLayerPickerThemeOf(context).accent;
}
