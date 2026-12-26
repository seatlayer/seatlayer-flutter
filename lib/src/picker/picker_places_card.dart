/// The card that asks how many: tickets of a standing area, or guests at a
/// table. It is the seat card with another question on it. Not exported.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../payloads.dart';
import '../seat_layer_error.dart';
import 'picker_a11y.dart';
import 'picker_error_words.dart';
import 'picker_haptics.dart';
import 'picker_layout.dart';
import 'picker_models.dart' show SeatLayerPickerLayoutMode;
import 'picker_money.dart';
import 'picker_seat_card_parts.dart';
import 'picker_seat_card_placement.dart';
import 'picker_seat_card_primary.dart';
import 'picker_seat_card_shell.dart';
import 'picker_seat_card_words.dart';
import 'picker_seat_identity.dart';
import 'picker_seat_notes.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_table_party.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// What the card says about its places.
@immutable
class PickerPlacesWords {
  /// Creates the words.
  const PickerPlacesWords({
    required this.names,
    required this.notes,
    required this.ask,
    required this.answer,
    this.price,
    this.each,
    this.priceQuiet = false,
    this.detail,
  });

  /// What it is, and its name.
  final PickerSeatCardNames names;

  /// What it costs, or null where the card says no price.
  final String? price;

  /// What one of the guests costs, over the price for all of them.
  final String? each;

  /// Whether [price] says "per guest", and is a sentence.
  final bool priceQuiet;

  /// What there is to know about it.
  final List<SeatLayerSeatNote> notes;

  /// The question.
  final String ask;

  /// A small line under [ask].
  final String? detail;

  /// The button.
  final String answer;
}

String _joined(String first, String? second) =>
    second == null ? first : '$first$pickerFactSeparator$second';

/// What the card says about [quantity] tickets, or guests, of [area].
///
/// [maximum] is the most that can be asked for, and [available] how many are
/// left, before the order's own limit.
PickerPlacesWords pickerAreaWords(
  BuildContext context,
  GAArea area, {
  required CategoryTier? tier,
  required int quantity,
  required int maximum,
  required int? available,
}) {
  final strings = SeatLayerPickerScope.stringsOf(context);
  final shows = SeatLayerPickerScope.optionsOf(context).seatCard;
  final party = area.bookingMode == 'whole' || area.bookingMode == 'variable';
  final one = shows.showPrice ? tier?.price ?? area.price : null;
  final snapshot = SeatLayerPickerScope.stateOf(context).snapshot;
  final currency =
      tier?.currency ?? area.currency ?? snapshot?.currency ?? 'USD';
  String money(double amount) => pickerMoney(context, amount, currency);
  final total = one == null || quantity < 1 ? null : money(one * quantity);
  final kind = _words(area.displayType) ?? strings.generalAdmission;
  final title = _words(area.displayLabel) ?? _words(area.label);
  final names = (place: title == null ? '' : kind, title: title ?? kind);
  final notes = seatLayerAreaNotes(
    area,
    strings,
    showEntrance: shows.showEntrance,
  );
  if (party) {
    final whole = area.bookingMode == 'whole';
    return PickerPlacesWords(
      names: names,
      notes: notes,
      price: one == null
          ? null
          : one == 0
              ? money(one)
              : strings.perGuestPrice(money(one)),
      priceQuiet: true,
      ask: strings.numberOfGuests,
      detail: whole || area.minOccupancy == null || maximum < 1
          ? null
          : strings.chooseMinMaxGuests(area.minOccupancy!, maximum),
      answer: _joined(whole ? strings.bookWholeArea : strings.bookWord, total),
    );
  }
  // How many are left is said until the order's own limit is what stops the
  // buyer.
  final limited = quantity > 0 &&
      quantity == maximum &&
      (available == null || available > maximum);
  return PickerPlacesWords(
    names: names,
    notes: notes,
    price: one == null ? null : money(one),
    ask: strings.howManyTickets,
    detail: limited
        // The limit itself, and not what the rest of the cart leaves of it.
        ? pickerOrderLimitWords(snapshot?.maxSelection ?? maximum, strings)
        : available == null
            ? null
            : strings.seatsLeft(available),
    answer: total == null
        ? strings.addTickets
        : strings.addTicketsFor(quantity, total),
  );
}

/// What the card says about [guests] at [table]. A table [inCart] is kept or
/// changed, and is not added.
PickerPlacesWords pickerTableWords(
  BuildContext context,
  SelectedSeat table, {
  required int guests,
  required PickerPartyRange range,
  required bool inCart,
}) {
  final strings = SeatLayerPickerScope.stringsOf(context);
  final shows = SeatLayerPickerScope.optionsOf(context).seatCard;
  final category = SeatLayerPickerScope.stateOf(context)
      .categories
      .where((item) => item.key == table.categoryKey)
      .firstOrNull;
  final one = shows.showPrice ? table.price : null;
  String money(double amount) =>
      pickerMoney(context, amount, table.currency ?? 'USD');
  return PickerPlacesWords(
    names: (
      place: shows.showCategory ? category?.label.trim() ?? '' : '',
      title: pickerTableName(table.buyerFacingLabel, strings),
    ),
    notes: seatLayerSeatNotesFor(
      table,
      strings,
      showEntrance: shows.showEntrance,
    ),
    price: one == null ? null : money(one * guests),
    each: one == null || one == 0 || guests < 2
        ? null
        : strings.priceEach(money(one)),
    ask: strings.guestsWord,
    detail: pickerPartyDetail(
      guests,
      range,
      SeatLayerPickerScope.stateOf(context).snapshot?.maxSelection,
      strings,
    ),
    answer: inCart
        ? pickerPartyChangeWords(guests, table.quantity, strings)
        : strings.addTableFor(guests),
  );
}

/// The small line under the question for a table's guests: how many it has room
/// for, or that the order takes no more.
String pickerPartyDetail(
  int guests,
  PickerPartyRange range,
  int? orderLimit,
  SeatLayerPickerStrings strings,
) =>
    guests == range.most && range.most < range.chairs && orderLimit != null
        ? pickerOrderLimitWords(orderLimit, strings)
        : strings.atThisTable(range.least, range.chairs);

/// "Keep 4 guests", or "Change to 5 guests" for another number than the table
/// [had].
String pickerPartyChangeWords(
  int guests,
  int? had,
  SeatLayerPickerStrings strings,
) {
  final words = strings.guestCount(guests);
  return guests == had
      ? strings.keepGuests(words)
      : strings.changeGuests(words);
}

/// "You can select up to 10 tickets for this order."
String pickerOrderLimitWords(int limit, SeatLayerPickerStrings strings) =>
    limit == 1
        ? strings.maxOneTicketForOrder
        : strings.maxTicketsForOrder(limit);

String? _words(String? value) {
  final words = value?.trim() ?? '';
  return words.isEmpty ? null : words;
}

/// The card itself.
class PickerPlacesCard extends StatefulWidget {
  /// A card that says [words] about [count] places.
  const PickerPlacesCard({
    super.key,
    required this.words,
    required this.color,
    required this.count,
    required this.least,
    required this.most,
    required this.onStep,
    required this.onAnswer,
    required this.onClose,
    this.guests = false,
    this.steps,
    this.tiers,
    this.onRemove,
    this.answered = false,
  });

  /// What it says.
  final PickerPlacesWords words;

  /// The category's own colour, or null for a card that leaves it out.
  final Color? color;

  /// The number now, from [least] to [most].
  final int count;

  /// The lowest number.
  final int least;

  /// The highest number.
  final int most;

  /// Asks for one more (1) or one fewer (-1).
  final ValueChanged<int> onStep;

  /// Sends the answer; null where there is none to give.
  final Future<void> Function()? onAnswer;

  /// Leaves the card without an answer.
  final FutureOr<void> Function() onClose;

  /// Whether guests are counted, and not tickets.
  final bool guests;

  /// Whether the number has its buttons, see [PickerCardCountRow.steps].
  final bool? steps;

  /// The ticket types, or null where there is nothing to say about them.
  final Widget? tiers;

  /// Takes a table out of the cart; null where it is not there.
  final Future<void> Function()? onRemove;

  /// Whether the question is over. The card says what it said until it is gone.
  final bool answered;

  @override
  State<PickerPlacesCard> createState() => _PickerPlacesCardState();
}

class _PickerPlacesCardState extends State<PickerPlacesCard> {
  /// Whether an answer is on its way, so that a second one is ignored.
  bool _answering = false;

  /// Why the page refused the last answer.
  Object? _refused;

  /// The card as it was last drawn.
  Widget? _last;

  late SeatLayerPickerController _controller;

  @override
  void initState() {
    super.initState();
    // After the frame that shows the card: a phone that buzzes before it
    // answers a press whose result nobody can see yet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_wide(context)) {
        _controller.emitHaptic(PickerHapticCue.cardArrived);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = SeatLayerPickerScope.controllerOf(context);
  }

  /// Whether the card stands in the middle of a large screen. The phone's
  /// layout says so by the room it gives a card at its foot.
  static bool _wide(BuildContext context) {
    if (SeatLayerConfirmCardRoomScope.maybeOf(context) != null) return false;
    return switch (SeatLayerPickerScope.optionsOf(context).layout) {
      SeatLayerPickerLayoutMode.wide => true,
      SeatLayerPickerLayoutMode.adaptive => MediaQuery.sizeOf(context).width >=
              SeatLayerSizeTokens.wideBreakpoint &&
          seatLayerOnTablet(context),
      _ => false,
    };
  }

  /// Runs [act], one at a time. A refusal leaves the card up, with why.
  Future<bool> _run(FutureOr<void> Function() act, PickerHapticCue cue) async {
    if (_answering) return false;
    _answering = true;
    if (!_wide(context)) _controller.emitHaptic(cue);
    if (_refused != null) setState(() => _refused = null);
    try {
      await act();
      return true;
    } catch (error) {
      // Where the app has the hold, the message in the cart is the way out.
      if (mounted && !_controller.value.hasHostOwnedHold) {
        setState(() => _refused = error);
        _controller.saidOnCard(error);
      }
      return false;
    } finally {
      _answering = false;
    }
  }

  Future<bool> _close() {
    // Read before [_run], which clears it.
    final told = _refused;
    return _run(() async {
      await widget.onClose();
      // The sentence goes with the card that said it.
      if (told != null && identical(_controller.value.error, told)) {
        _controller.dismissError();
      }
    }, PickerHapticCue.cardCancelled);
  }

  /// What the page's refusal says, or null where a message over the map says
  /// it: a lost line, or a fault of the server.
  String? _refusal(SeatLayerPickerStrings strings) {
    final error = _refused;
    if (error == null || pickerFailureKind(error) != PickerFailureKind.other) {
      return null;
    }
    return pickerErrorWords(
      error,
      strings,
      failure: error is SeatLayerError ? _controller.failureFor(error) : null,
    ).message;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.answered) return _last ?? const SizedBox.shrink();
    final wide = _wide(context);
    final card = _last = _card(context, wide: wide);
    // The ready-made layout has placed it at the foot.
    if (SeatLayerConfirmCardRoomScope.maybeOf(context) != null) return card;
    return _last = Align(
      alignment: wide ? Alignment.center : Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(
          bottom: wide ? 0 : seatLayerConfirmCardRestInset,
        ),
        child: card,
      ),
    );
  }

  Widget _card(BuildContext context, {required bool wide}) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final words = widget.words;
    final busy = _controller.state.isBusy;
    final answer = widget.onAnswer;
    final remove = widget.onRemove;
    void answerIt() {
      if (answer != null) {
        unawaited(_run(answer, PickerHapticCue.seatConfirmed));
      }
    }

    final refusal = _refusal(strings);
    return PickerCardShell(
      wide: wide,
      overMap: false,
      style: theme.styles.confirmCardStyle ?? const SeatLayerSurfaceStyle(),
      spoken: strings.seatIdentity(<String>[
        words.names.title,
        if (words.names.place.isNotEmpty) words.names.place,
        if (words.price case final price?) price,
      ]),
      acts: <PickerCardAct>[
        if (answer != null) (label: words.answer, act: answerIt),
        (label: strings.cancel, act: () => unawaited(_close())),
      ],
      onClose: busy ? null : _close,
      head: (besideClose) => PickerSeatCardHead(
        names: words.names,
        color: widget.color,
        price: words.price,
        each: words.each,
        priceQuiet: words.priceQuiet,
        besideClose: besideClose,
      ),
      parts: <Widget>[
        if (words.notes.isNotEmpty) SeatLayerSeatNotes(rows: words.notes),
        if (widget.tiers case final tiers?) tiers,
        PickerCardCountRow(
          title: words.ask,
          detail: words.detail,
          fewer: widget.guests ? strings.fewerGuests : strings.fewerTickets,
          more: widget.guests ? strings.moreGuests : strings.moreTickets,
          count: widget.count,
          least: widget.least,
          most: widget.most,
          steps: widget.steps,
          onStep: busy ? null : widget.onStep,
        ),
        if (refusal != null)
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              refusal,
              key: const ValueKey<String>('seatlayer.places-card.refused'),
              style: TextStyle(
                color: theme.error,
                fontSize: SeatLayerSizeTokens.confirmNoteFontSize,
                height: 1.4,
                letterSpacing: 0,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w500),
                fontFamily: theme.fontFamily,
              ),
            ),
          ),
      ],
      look: remove == null
          ? null
          : (
              icon: null,
              label: strings.removeTable,
              name: strings.removeTable,
              onPressed: busy
                  ? null
                  : () => unawaited(
                        _run(remove, PickerHapticCue.ticketRemoved),
                      ),
            ),
      answerLabels: <String>[words.answer],
      answer: PickerSeatCardPrimary(
        label: words.answer,
        style: theme.styles.primaryButtonStyle,
        // The answer itself keeps the picker busy, and the button its look.
        onPressed: answer == null || (busy && !_answering) ? null : answerIt,
      ),
    );
  }
}
