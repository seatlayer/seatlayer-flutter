/// The buyer's tickets, one card each — the SAME card on every width.
///
/// The phone used to draw a second cart: a bordered plate of 44 pt
/// hairline-divided lines, with consecutive seats folded into runs behind a
/// `+N more`. It saved real pixels and it cost the sheet its coherence — a
/// bordered list on its own surface between a chrome band and a shadowed
/// footer reads as three blocks stacked in a panel rather than as one panel —
/// and it was a second rendering of one cart to keep in step with the first.
///
/// So there is one card now, the same design as desktop, in two lines. The
/// first is a colour dot and the place's whole name. The second is where in it
/// the ticket is, then the price and the two actions. Whatever the organizer
/// has said about the seat stands under them. The open sheet caps the list at
/// three cards and scrolls (see `picker_cart_sheet.dart`), which is the same
/// answer folding gave without a second design.
///
/// Gone with the fold: the run model, the `+N more` tail and the plate.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_buyer_asset_loader.dart';
import 'picker_cart_facts.dart';
import 'picker_cart_parts.dart';
import 'picker_cart_places.dart';
import 'picker_cart_rows.dart';
import 'picker_internal.dart';
import 'picker_money.dart';
import 'picker_models.dart';
import 'picker_seat_card_parts.dart' show PickerFirstLine, pickerTextWidth;
import 'picker_seat_identity.dart';
import 'picker_seat_lift.dart';
import 'picker_seat_notes.dart';
import 'picker_standing_tickets.dart';
import 'picker_cart_removal.dart';
import 'picker_suites.dart';
import 'picker_table_party.dart';
import 'picker_haptics.dart';
import 'picker_motion.dart';

import 'picker_sheet_drag.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';
import 'picker_strings.dart';

/// One ticket, resolved for the cart card.
///
/// The strings arrive already looked up, so everything below is pure data and
/// can be tested without a widget tree.
@immutable
class SeatLayerTicketLine {
  /// Creates one resolved ticket line.
  const SeatLayerTicketLine({
    required this.item,
    required this.section,
    required this.rowLabel,
    required this.seatLabel,
    required this.categoryLabel,
    required this.categoryColor,
    required this.amountText,
    required this.amount,
    required this.held,
    this.unheld = false,
    this.seat,
    this.suite,
    this.offer,
    this.tierName,
  });

  /// The ticket offer that sets the price of the ticket, or null. The card has
  /// its mark after the name.
  final SeatLayerPriceOffer? offer;

  /// The ticket type, where the buyer had one to choose and [seat] does not
  /// know it: a standing ticket has no seat behind it.
  final String? tierName;

  /// The cart line this stands for; [SeatLayerCheckoutLineItem.label] is the
  /// inventory identity used for removal. Standing tickets that are the same
  /// have the line of the first, with the number of them all.
  final SeatLayerCheckoutLineItem item;

  /// The whole suite this stands for, or null for a ticket of its own. [item]
  /// is then the first of the suite's lines: removing it gives back them all.
  final SeatLayerPickerSuite? suite;

  /// The selected seat behind the line, when the runtime reported one.
  final SelectedSeat? seat;

  /// Buyer-facing place name.
  final String section;

  /// Buyer-facing row name; empty when the object has no row.
  final String rowLabel;

  /// Buyer-facing seat name.
  final String seatLabel;

  /// The category's name. The card shows the category by its colour and reads
  /// the name out.
  final String categoryLabel;

  /// The category's display colour.
  final Color categoryColor;

  /// Rendered price for this line.
  final String amountText;

  /// Numeric total for this line.
  final double amount;

  /// Whether the line is on a hold that has been handed to the host.
  final bool held;

  /// Whether the picker keeps other tickets of the cart and not this one: the
  /// buyer chose it after the hold. It has a dashed outline.
  final bool unheld;
}

/// The buyer's tickets, one card each.
///
/// Reads everything from the scope, so it works standalone inside a
/// [SeatLayerPickerScope].
class SeatLayerCartList extends StatefulWidget {
  /// Creates the cart list.
  const SeatLayerCartList({
    super.key,
    this.compact = true,
    this.changesGuests = false,
  });

  /// Kept for source compatibility with the widths that used to draw a denser
  /// list; the card is the same card either way.
  final bool compact;

  /// Puts "Change" on a table that a party of another size could have.
  ///
  /// It makes the table [SeatLayerPickerController.seatAwaitingRemoval], as a
  /// second press on it does, so it is for a layout that shows
  /// [SeatLayerConfirmCard] about that seat.
  final bool changesGuests;

  @override
  State<SeatLayerCartList> createState() => _SeatLayerCartListState();
}

class _SeatLayerCartListState extends State<SeatLayerCartList> {
  final Set<Object> _seenKeys = <Object>{};
  final PickerCartPlaces _places = PickerCartPlaces();

  /// The session whose tickets [_places] has.
  String? _session;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final theme = seatLayerPickerThemeOf(context);
    final removals = seatLayerCartRemovalsOf(controller);
    // The mark is answered by the snapshot, not by the reply: a line the cart
    // no longer carries has finished leaving however the runtime said so.
    removals.settle(<String>{for (final item in state.cartLines) item.label});
    final lines = _resolveLines(context, state);
    // What leaves with the list, or with its event, has no place to close.
    if (lines.isEmpty || _session != state.sessionId) _places.clear();
    _session = state.sessionId;
    if (lines.isEmpty) {
      _seenKeys.clear();
      return const SizedBox.shrink();
    }

    final arrivals = <Object>[
      for (final line in lines)
        if (!_seenKeys.contains(seatLayerCartLineKey(line.item)))
          seatLayerCartLineKey(line.item),
    ];
    _seenKeys
      ..clear()
      ..addAll(lines.map((line) => seatLayerCartLineKey(line.item)));

    // The × stays on a card even while the host owns the hold:
    // hiding it left a buyer back from checkout with a washed
    // card and no way to change anything. The runtime refuses the removal, and
    // that refusal is drawn as a state with a way out by the action bar.
    final removable = !SeatLayerPickerScope.optionsOf(context).readOnly;
    final locate = _seatViewOpener(context, controller);
    VoidCallback? tap(SeatLayerTicketLine line) =>
        line.seat == null ? null : () => _showSeat(controller, line.seat!);
    VoidCallback? change(SeatLayerTicketLine line) => widget.changesGuests &&
            removable &&
            controller.partyOf(line.seat) != null
        ? () => controller.askAgain(controller.seatNow(line.seat!))
        : null;
    final still = SeatLayerPickerMotion.reduced(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final cards = _places.of(
      pickerCartCards(lines, strings),
      strings: strings,
      still: still,
    );
    void closed(String key, [SeatLayerTicketLine? line]) =>
        setState(() => _places.closed(key, line));
    // The first card that stays has no gap over it, also while the one that
    // stood over it goes.
    final top = cards.indexWhere((card) => !card.isGone);

    // The cards are rebuilt on the removals as well as on the snapshot: the
    // press that starts a removal changes how a card is drawn a second or more
    // before the snapshot that finishes it arrives.
    return ListenableBuilder(
      listenable: removals,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (index, card) in cards.indexed)
            PickerCartPlace(
              key: ValueKey<String>(card.key),
              gone: card.isGone,
              onClosed: () => closed(card.key),
              child: Padding(
                padding: EdgeInsets.only(
                  top: index > top ? theme.layout.cartCardGap : 0,
                  bottom: index < top ? theme.layout.cartCardGap : 0,
                ),
                child: _Resized(
                  still: still,
                  child: card.lines.length > 1
                      ? PickerCartRowCard(
                          lines: card.lines,
                          removable: removable,
                          isRemoving: (line) =>
                              card.hasGone(line) ||
                              removals.isRemoving(line.item.label),
                          hasGone: (line) => !card.isGone && card.hasGone(line),
                          onClosed: (line) => closed(card.key, line),
                          onRemove: (line) => _remove(controller, line),
                          onLocate: locate,
                          onTap: tap,
                          arriving: (line, child) => _ArrivalPop(
                            index: arrivals
                                .indexOf(seatLayerCartLineKey(line.item)),
                            child: child,
                          ),
                        )
                      : _ArrivalPop(
                          index: arrivals.indexOf(
                            seatLayerCartLineKey(card.lines.single.item),
                          ),
                          child: SeatLayerCartCard(
                            line: card.lines.single,
                            removable: removable,
                            removing: card.isGone ||
                                removals
                                    .isRemoving(card.lines.single.item.label),
                            onRemove: () =>
                                _remove(controller, card.lines.single),
                            onLocate: locate(card.lines.single),
                            onTap: tap(card.lines.single),
                            onChange: change(card.lines.single),
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Remove immediately.
  ///
  /// A confirmation dialog for one ticket costs every buyer a tap to protect
  /// against a mistake that is one tap to reverse: re-picking the seat is the
  /// same gesture that chose it.
  ///
  /// "Immediately" is the card, not the server. `picker.removeCartLine`
  /// re-holds the rest of the cart before it answers — close to two seconds on
  /// a real event — so the card is marked, faded and made inert in the same
  /// frame as the press, against a decision that has already been taken. The
  /// mark is dropped by the snapshot that no longer carries the line, or
  /// restored here if the mutation fails.
  /// The map frames the seat at its resting place. The sheet STAYS where the
  /// buyer put it: it used to step down to peek on
  /// every card tap, so checking three or four seats meant opening the sheet
  /// three or four times. The phone map sits above the sheet in the same
  /// column, so the seat lands in the room the open sheet leaves it.
  void _showSeat(SeatLayerPickerController controller, SelectedSeat seat) {
    unawaited(
      controller.frameSeat(seat.id, fraction: seatLayerSheetRestoreFraction),
    );
  }

  Future<void> _remove(
    SeatLayerPickerController controller,
    SeatLayerTicketLine line,
  ) async {
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    final removals = seatLayerCartRemovalsOf(controller);
    final label = line.item.label;
    // Standing tickets of one line leave together, and so do seats that are
    // sold only together.
    final standing =
        seatLayerStandingLabels(line.item, controller.value.cartLines);
    final leaving = <String>[
      ...standing,
      if (line.seat case final seat?)
        for (final one
            in seatLayerSoldTogether(controller.value.selection, seat))
          if (one.label != label) one.label,
    ];
    leaving.forEach(removals.mark);
    // Felt, not just seen: the card is on its way out from under the finger,
    // and nothing else will say so.
    controller.emitHaptic(PickerHapticCue.ticketRemoved);
    // NOTHING IS SAID. The buyer pressed ✕ on a specific card and that card is
    // now gone from the tray, the total has moved and the checkout action has
    // recounted — announcing it as well is telling someone what they just did.
    //
    // The FAILURE path below keeps its telling: a removal that did not happen
    // is the one case the tray cannot show by itself.
    try {
      if (standing.length > 1) {
        await controller.removeCartLines(standing);
      } else {
        await controller.removeObject(label);
      }
    } catch (_) {
      // The controller has already published the typed failure, which the
      // sheet's inline action error draws. What is owed here is the card: it
      // was faded in the same frame as the press, and it comes back.
      leaving.forEach(removals.restore);
      // Standing tickets that a page takes off one by one may have gone in part.
      if (standing.length > 1) {
        final left = <String>{
          for (final item in controller.value.cartLines) item.label,
        };
        standing
            .where((gone) => !left.contains(gone))
            .forEach((gone) => callbacks.onSeatRemoved?.call(gone));
      }
      return;
    }
    // A reply that left the line standing is not a removal, however it was
    // reported; the card comes back rather than staying faded for good.
    leaving.forEach(removals.restore);
    for (final gone in leaving) {
      callbacks.onSeatRemoved?.call(gone);
    }
  }
}

/// What a line's eye does, or null for a line that has no eye.
///
/// The same gate the confirm card's strip uses: the host has to allow it, the
/// runtime has to advertise `seatView`, and — because a stand-in the runtime
/// could draw for any seat is never offered — the seat has to carry an
/// authored photograph. A whole suite has no seat to look from.
VoidCallback? Function(SeatLayerTicketLine line) _seatViewOpener(
  BuildContext context,
  SeatLayerPickerController controller,
) {
  final options = SeatLayerPickerScope.optionsOf(context);
  final capabilities =
      controller.state.snapshot?.capabilities ?? const <String>{};
  final offered = options.enableSeatView &&
      capabilities.contains('seatView') &&
      controller.supportsSeatViewThumbnails;
  return (line) {
    final seat = line.seat;
    if (!offered || line.suite != null || seat?.seatViewThumb == null) {
      return null;
    }
    return () {
      ignorePickerAction(controller.openSeatView(seat!));
      SeatLayerPickerScope.callbacksOf(context).onSeatViewOpened?.call(seat);
    };
  };
}

/// Resolve the cart into display lines.
List<SeatLayerTicketLine> _resolveLines(
  BuildContext context,
  SeatLayerPickerState state,
) {
  final theme = seatLayerPickerThemeOf(context);
  // A seat the card is still asking about is not in the cart yet: it is in
  // the runtime's selection, and listing it here before the buyer has said
  // yes shows them a ticket they have not taken.
  final confirmed =
      SeatLayerPickerScope.controllerOf(context).confirmedCartLines;
  // The lines of one suite are one card, where the first of them stood. So are
  // the standing tickets that are the same.
  final suites = <String>{};
  return <SeatLayerTicketLine>[
    for (final item in seatLayerStandingTogether(
      confirmed.where(
        (item) => item.suiteId == null || suites.add(item.suiteId!),
      ),
    ))
      _resolveLine(context, state, item, theme),
  ];
}

SeatLayerTicketLine _resolveLine(
  BuildContext context,
  SeatLayerPickerState state,
  SeatLayerCheckoutLineItem item,
  SeatLayerResolvedPickerTheme theme,
) {
  final seat = _seatBehind(state.selection, item);
  SeatLayerPickerCategory? category;
  for (final candidate in state.categories) {
    if (candidate.key == item.categoryKey) {
      category = candidate;
      break;
    }
  }
  if (state.suiteOfLine(item) case final suite?) {
    final strings = SeatLayerPickerScope.stringsOf(context);
    final price = suite.price;
    return SeatLayerTicketLine(
      item: item,
      seat: seat,
      suite: suite,
      section: suite.name,
      // A suite the page has not described yet says its seats as a table
      // booked as one does.
      rowLabel: suite.guestsText.isEmpty
          ? '${strings.guestsWord} ${suite.guests}'
          : suite.guestsText,
      seatLabel: '',
      categoryLabel: suite.kindText,
      categoryColor: pickerColor(category?.color) ?? theme.accent,
      amountText:
          price == null ? '' : pickerMoney(context, price, suite.currency),
      amount: price ?? 0,
      held: _isHeld(state, item),
      unheld: _isUnheld(state, item),
    );
  }
  // The line's own address first, the selected seat's second. A line the buyer
  // never tapped — a Best Available result, a resumed hold — is in no renderer
  // selection at all, so the join finds nothing and only the line knows where
  // the seat is.
  //
  // Where the chart has no sections the ticket type names the line instead:
  // `Row D · Seat 1` on its own names nothing a buyer can find in a venue.
  final section = _first(item.sectionLabel, seat?.sectionLabel);
  final row = _first(item.rowLabel, seat?.rowLabel);
  final number = _first(item.seatNumber, seat?.seatNumber);
  final table = _isWholeTable(item, seat);
  final strings = SeatLayerPickerScope.stringsOf(context);
  return SeatLayerTicketLine(
    item: item,
    seat: seat,
    offer: state.priceOfferOf(item.categoryKey, tierId: item.tierId),
    tierName: (category?.tiers.length ?? 0) < 2
        ? null
        : category!.tiers
            .where((tier) => tier.id == item.tierId)
            .firstOrNull
            ?.name,
    section: table
        ? _tableName(item, seat, strings)
        // A standing area is a place of its own, and the line names it.
        : item.objectType == ObjectType.ga
            ? item.buyerFacingLabel
            : section ?? category?.label ?? item.buyerFacingLabel,
    rowLabel: table
        ? strings.guestCount(item.quantity)
        : pickerRowLabel(
            row,
            section,
            sectionCode: pickerSectionCode(state, section),
          ),
    seatLabel: table ? '' : number ?? item.buyerFacingLabel,
    categoryLabel: category?.label ?? item.categoryKey,
    categoryColor: pickerColor(category?.color) ?? theme.accent,
    amountText: pickerMoney(context, item.total, item.currency),
    amount: item.total,
    held: _isHeld(state, item),
    unheld: _isUnheld(state, item),
  );
}

bool _isHeld(SeatLayerPickerState state, SeatLayerCheckoutLineItem item) =>
    state.holdOwner == SeatLayerHoldOwner.host && item.held != false;

/// With a hold of the host's the lock says which tickets are on it, and the
/// others need no mark.
bool _isUnheld(SeatLayerPickerState state, SeatLayerCheckoutLineItem item) =>
    state.holdOwner != SeatLayerHoldOwner.host && item.held == false;

/// What the cart holds, in one phrase: the page's own words where it has a
/// whole suite ("1 suite · 12 guests"), else the number of tickets.
String seatLayerCartCountWords(
  SeatLayerPickerController controller,
  SeatLayerPickerStrings strings,
) {
  final count = controller.confirmedTicketCount;
  if (count == 0) return strings.noSeatsSelected;
  return controller.confirmedCountText ?? strings.ticketCount(count);
}

/// Whether [item] is a table booked as one. It has no row and no seat, only a
/// name.
bool _isWholeTable(SeatLayerCheckoutLineItem item, SelectedSeat? seat) =>
    item.objectType == ObjectType.table &&
    (seat?.bookingMode?.trim() ?? '').isNotEmpty;

/// "Table T2", for a table booked as one.
String _tableName(
  SeatLayerCheckoutLineItem item,
  SelectedSeat? seat,
  SeatLayerPickerStrings strings,
) =>
    pickerTableName(
      _first(item.rowLabel, seat?.rowLabel) ??
          _first(item.displayLabel, seat?.displayLabel) ??
          item.buyerFacingLabel,
      strings,
    );

/// The seats under the count, as the hosted map writes them: the section once
/// when every ticket shares it, then each seat as row-seat ("Dress Circle ·
/// C-6, C-7"). Seats that share their row too say it once as well ("Dress
/// Circle · Row C · 6, 7"). A table booked as one, a booth or a standing area
/// is its own name, and the same place stands once.
String seatLayerCartSeatsLine(
  List<SeatLayerCheckoutLineItem> lines,
  SeatLayerPickerState state,
  SeatLayerPickerStrings strings,
) {
  final places = <_CartPlace>[
    for (final line in lines) _placeOf(line, state, strings),
  ];
  final sections = <String>{for (final place in places) place.section};
  final one = sections.length == 1 ? sections.first : '';
  final rows = <String>{for (final place in places) place.rowText};
  if (places.length > 1 &&
      sections.length == 1 &&
      rows.length == 1 &&
      rows.first.isNotEmpty &&
      places.every((place) => place.seat.isNotEmpty)) {
    final seats = <String>[for (final place in places) place.seat]
      ..sort(pickerCompareSeats);
    return <String>[if (one.isNotEmpty) one, rows.first, seats.join(', ')]
        .join(' · ');
  }
  final names = <String>{
    for (final place in places)
      if (place.name.isNotEmpty)
        one.isNotEmpty || place.section.isEmpty
            ? place.name
            : '${place.section} ${place.name}',
  };
  if (names.isEmpty) return '';
  return '${one.isEmpty ? '' : '$one · '}${names.join(', ')}';
}

/// Where a ticket is: its section, its row with its word, its seat, and its
/// place in the section as one name.
typedef _CartPlace = ({
  String section,
  String rowText,
  String seat,
  String name,
});

/// Where [item] is. A whole suite is its own name, once for all of its seats.
_CartPlace _placeOf(
  SeatLayerCheckoutLineItem item,
  SeatLayerPickerState state,
  SeatLayerPickerStrings strings,
) {
  if (state.suiteOfLine(item) case final suite?) {
    return (section: '', rowText: '', seat: '', name: suite.name);
  }
  final seat = _seatBehind(state.selection, item);
  final section = _first(item.sectionLabel, seat?.sectionLabel);
  final row = pickerRowLabel(
    _first(item.rowLabel, seat?.rowLabel),
    section,
    sectionCode: pickerSectionCode(state, section),
  );
  if (_isWholeTable(item, seat)) {
    return (
      section: section ?? '',
      rowText: '',
      seat: '',
      name: _tableName(item, seat, strings),
    );
  }
  final number = _first(item.seatNumber, seat?.seatNumber) ?? '';
  final word = seatLayerSpokenWord(
    seat == null ? strings.rowWord : pickerRowWord(seat, strings),
  );
  final place = <String>[
    if (row.isNotEmpty) row,
    if (number.isNotEmpty) number,
  ].join('-');
  return (
    section: section ?? '',
    rowText: row.isEmpty ? '' : '$word $row',
    seat: number,
    name:
        place.isNotEmpty ? place : _first(item.displayLabel, item.label) ?? '',
  );
}

/// One ticket, as the desktop panel and the phone sheet both draw it.
///
/// Two lines. The name has the first to itself, so a long one wraps instead of
/// being cut. The second starts under the name and ends in the price and the
/// actions, so the seat's own number is whole too. The organizer's notes are a
/// footnote UNDER those lines — the card is already a bordered ticket, and a
/// tinted band inside one reads as a card inside a card.
class SeatLayerCartCard extends StatelessWidget {
  /// Creates one cart card.
  const SeatLayerCartCard({
    super.key,
    required this.line,
    required this.removable,
    required this.removing,
    required this.onRemove,
    this.onLocate,
    this.onTap,
    this.onChange,
  });

  /// The ticket this card stands for.
  final SeatLayerTicketLine line;

  /// Takes the buyer to the seat on the map: a press on the card's own face,
  /// not on its × or eye.
  final VoidCallback? onTap;

  /// Whether this session may remove tickets at all.
  final bool removable;

  /// Whether the buyer has asked for this line and the server has not answered
  /// yet. The card is drawn at `opacity.removing` and its × is inert.
  final bool removing;

  /// Takes the ticket out of the cart.
  final VoidCallback onRemove;

  /// Opens the view from this seat, or null where there is none to open.
  final VoidCallback? onLocate;

  /// Asks again how many guests come to a table; null for a card without
  /// "Change".
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final layout = theme.layout;
    final strings = SeatLayerPickerScope.stringsOf(context);
    final facts = pickerCartFacts(line, strings);
    // The type is read out only when it is not already the name of the card;
    // on a chart with no sections the two are the same string, and hearing
    // "Standard, Standard · Row D · Seat 1" is the spoken form of a stutter.
    final typeIsName =
        line.categoryLabel.toLowerCase() == line.section.toLowerCase();
    final suite = line.suite;
    // A suite says what it is among its facts.
    final kind = suite == null && !typeIsName && line.categoryLabel.isNotEmpty;
    // What the organizer said about one seat of a suite is not about the suite.
    final notes = suite == null
        ? seatLayerCartNoteLines(line.seat, strings)
        : const <SeatLayerCartNoteLine>[];
    final together = line.seat?.resale?.seatIds.length ?? 0;
    final removeWords = switch (suite?.removeText ?? '') {
      '' when together > 1 => strings.removeSeats(together),
      '' when line.item.objectType == ObjectType.ga =>
        '${strings.removeTickets(line.item.quantity)} ${line.section}',
      '' => '${strings.removeSeat} ${line.section} ${line.seatLabel}',
      final words => '$words ${line.section} ${line.seatLabel}',
    };

    return Semantics(
      container: true,
      label: <String>[
        if (kind) line.categoryLabel,
        strings.seatIdentity(<String>[
          line.section,
          ...facts.map(pickerCartFactText),
        ]),
        if (suite?.placeText case final String place) place,
        if (line.offer?.name case final name?) name,
        if (line.amountText.isNotEmpty) line.amountText,
        for (final note in notes) note.spoken,
      ].join(', '),
      child: _SwipeToRemove(
        enabled: removable && !line.held,
        removing: removing,
        onRemove: onRemove,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          child: _Asked(
            removing: removing,
            child: Container(
              constraints: BoxConstraints(
                minHeight: seatLayerScaledExtent(
                  context,
                  layout.cartCardMinHeight,
                  max: SeatLayerTypeScaleTokens.sheet,
                ),
              ),
              decoration: pickerCartCardBox(
                theme,
                held: line.held,
                dashed: line.unheld,
              ),
              // At least the minimum, with the lines in the middle of it.
              child: Align(
                heightFactor: 1,
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _CardLine(
                      line: line,
                      facts: facts,
                      change: onChange == null
                          ? null
                          : PickerCartChange(
                              label: '${strings.changeWord}: ${<String>[
                                line.section,
                                ...facts.map(pickerCartFactText),
                              ].join(', ')}',
                              onPressed: removing ? null : onChange,
                            ),
                      actions: <Widget>[
                        if (onLocate != null)
                          PickerCartAction(
                            icon: Icons.visibility_outlined,
                            label: strings.viewFromHere,
                            onPressed: onLocate,
                          ),
                        if (removable)
                          PickerCartAction(
                            icon: Icons.close_rounded,
                            label: removeWords.trimRight(),
                            // Inert, not gone: a target that disappears under
                            // the thumb takes the card's shape with it, and the
                            // press it was answering has already been accepted.
                            onPressed: removing ? null : onRemove,
                          ),
                      ],
                    ),
                    if (notes.isNotEmpty)
                      ExcludeSemantics(
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            SeatLayerSizeTokens.cartCardPadX +
                                PickerCartMark.widthOf(line) +
                                SeatLayerSizeTokens.cartCardMarkGap,
                            0,
                            SeatLayerSizeTokens.cartCardPadX,
                            SeatLayerSizeTokens.cartCardPadY,
                          ),
                          child: PickerCartNotes(notes: notes),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a card of one ticket says, with the price and the actions at the end.
///
/// The actions are whole touch targets, and they set the card's height.
class _CardLine extends StatelessWidget {
  const _CardLine({
    required this.line,
    required this.facts,
    required this.actions,
    this.change,
  });

  final SeatLayerTicketLine line;
  final List<PickerCartFact> facts;
  final List<Widget> actions;

  /// Stands right behind the words, or null.
  final PickerCartChange? change;

  /// Whether [change] fits behind the words without cutting one of them in
  /// two.
  bool _fitsBehind(BuildContext context, double room) {
    final style = pickerCartTextStyle(context, seatLayerPickerThemeOf(context))
        .copyWith(fontWeight: FontWeight.w700);
    final widest = <String>[line.section, ...facts.map(pickerCartFactText)]
        .expand((text) => text.split(' '))
        .fold<double>(
          0,
          (widest, word) =>
              math.max(widest, pickerTextWidth(context, word, style)),
        );
    return SeatLayerSizeTokens.cartCardPadX +
            PickerCartMark.widthOf(line) +
            SeatLayerSizeTokens.cartCardMarkGap +
            widest +
            PickerCartChange.widthIn(context) <=
        room;
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final place = line.suite?.placeText;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PickerCartText(
          name: line.section,
          offer: line.offer,
          facts: facts,
        ),
        if (place != null)
          PickerCartText(
            facts: <PickerCartFact>[(word: place, value: '')],
          ),
      ],
    );
    Widget said({required bool fills}) => ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              SeatLayerSizeTokens.cartCardPadX,
              SeatLayerSizeTokens.cartCardPadY,
              fills ? SeatLayerSizeTokens.cartCardMarkGap : 0,
              SeatLayerSizeTokens.cartCardPadY,
            ),
            child: Row(
              mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PickerFirstLine(
                  style: pickerCartTextStyle(context, theme),
                  child: PickerCartMark(line: line),
                ),
                const SizedBox(width: SeatLayerSizeTokens.cartCardMarkGap),
                if (fills) Expanded(child: words) else Flexible(child: words),
              ],
            ),
          ),
        );
    return Row(
      children: <Widget>[
        Expanded(
          child: switch (change) {
            null => said(fills: true),
            final change => LayoutBuilder(
                builder: (context, constraints) =>
                    _fitsBehind(context, constraints.maxWidth)
                        ? Row(
                            children: <Widget>[
                              Flexible(child: said(fills: false)),
                              change,
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              said(fills: false),
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: SeatLayerSizeTokens.cartCardPadX +
                                      PickerCartMark.widthOf(line) +
                                      SeatLayerSizeTokens.cartCardMarkGap -
                                      PickerCartChange.sidePad,
                                ),
                                child: change,
                              ),
                            ],
                          ),
              ),
          },
        ),
        ExcludeSemantics(child: PickerCartAmount(text: line.amountText)),
        if (actions.isEmpty)
          const SizedBox(width: SeatLayerSizeTokens.cartCardPadX),
        ...actions,
      ],
    );
  }
}

/// One line of what the organizer has said about a seat.
@immutable
class SeatLayerCartNoteLine {
  /// Creates one resolved note line.
  const SeatLayerCartNoteLine({required this.title, this.note});

  /// The attribute's buyer-facing name.
  final String title;

  /// The organizer's own sentence, where it belongs to this line.
  final String? note;

  /// The whole line as it is read out.
  String get spoken => note == null ? title : '$title: $note';
}

/// Every note a cart card owes, in reading order.
///
/// The cart says all of this ONCE, in WORDS: the same rows the seat card
/// draws as bands ([seatLayerSeatNotesFor]), read here as title and sentence
/// and nothing else. One row model, two readings — the card used to carry
/// icon markers as well, and since both drew the same set the line read as
/// the same fact printed twice.
List<SeatLayerCartNoteLine> seatLayerCartNoteLines(
  SelectedSeat? seat,
  SeatLayerPickerStrings strings,
) {
  if (seat == null) return const <SeatLayerCartNoteLine>[];
  final together = seat.resale?.seatIds.length ?? 0;
  return List<SeatLayerCartNoteLine>.unmodifiable(<SeatLayerCartNoteLine>[
    if (seat.resale != null)
      SeatLayerCartNoteLine(
        title: strings.resale,
        note: together > 1 ? strings.soldTogether(together) : null,
      ),
    for (final row in seatLayerSeatNotesFor(seat, strings))
      SeatLayerCartNoteLine(title: row.title, note: row.note),
  ]);
}

/// A ticket the buyer can push out of the list.
///
/// The native way out, beside the × rather than instead of it: the card follows
/// the finger toward the leading edge, uncovers a red plate as it goes, and
/// leaves once it has travelled far enough — or once it has been thrown, which
/// is the same instruction given faster. Everything the × does afterwards, a
/// swipe does too.
///
/// It is deliberately not a [Dismissible]: that widget owns the removal; here
/// the cart is the source of truth. The card stays out of sight until the
/// snapshot no longer has it, and comes back if the ticket stays in the cart.
class _SwipeToRemove extends StatefulWidget {
  const _SwipeToRemove({
    required this.enabled,
    required this.removing,
    required this.onRemove,
    required this.child,
  });

  /// Whether this card may be swiped at all. A held card never is: those seats
  /// belong to a hold the host owns, and the card says so with a lock.
  final bool enabled;

  /// Whether the buyer has asked for this ticket to go, by a swipe or by its ×.
  final bool removing;

  /// Called once the swipe has committed — the same callback the × uses.
  final VoidCallback onRemove;

  final Widget child;

  @override
  State<_SwipeToRemove> createState() => _SwipeToRemoveState();
}

class _SwipeToRemoveState extends State<_SwipeToRemove>
    with SingleTickerProviderStateMixin {
  /// How far the card has travelled toward the remove edge, in points. Always
  /// positive; which way that is on screen is [Directionality]'s business.
  late final AnimationController _slide;

  double _raw = 0;
  double _width = 0;

  /// Where the finger let go of the card it threw out, or null for a card that
  /// is here.
  double? _thrownFrom;

  @override
  void initState() {
    super.initState();
    // Eagerly, not lazily: a card that is never swiped is still disposed, and a
    // ticker created during dispose looks up an ancestor that is already gone.
    _slide = AnimationController.unbounded(vsync: this)
      ..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(_SwipeToRemove old) {
    super.didUpdateWidget(old);
    if (old.removing && !widget.removing) _comeBack();
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  bool get _reversed => Directionality.of(context) == TextDirection.rtl;

  bool get _still => widget.removing || _thrownFrom != null;

  void _onStart(DragStartDetails details) {
    if (_still) return;
    _slide.stop();
    _raw = _slide.value;
  }

  void _onUpdate(DragUpdateDetails details) {
    if (_still) return;
    _raw += _reversed ? details.delta.dx : -details.delta.dx;
    _slide.value = pickerRubberBand(_raw, 0, _width);
  }

  void _onEnd(DragEndDetails details) {
    if (_still) return;
    final velocity = _reversed
        ? details.velocity.pixelsPerSecond.dx
        : -details.velocity.pixelsPerSecond.dx;
    final committed =
        _slide.value >= _width * SeatLayerPhysicsTokens.swipeCommitFraction ||
            velocity >= SeatLayerPhysicsTokens.swipeFlingVelocity;
    if (!committed) {
      _returnHome(velocity);
      return;
    }
    _commit(velocity);
  }

  void _returnHome(double velocity) {
    _raw = 0;
    if (SeatLayerPickerMotion.reduced(context)) {
      _slide.value = 0;
      return;
    }
    _slide.animateWith(
      SpringSimulation(pickerSheetSpring, _slide.value, 0, velocity),
    );
  }

  void _commit(double velocity) {
    _raw = 0;
    // Out first, then its place closes: a card that vanishes under the finger
    // leaves the buyer unsure which ticket they removed.
    if (SeatLayerPickerMotion.reduced(context)) {
      _slide.value = 0;
    } else {
      _thrownFrom = math.min(_slide.value, _width - 1);
      _slide.animateWith(
        SpringSimulation(pickerSheetSpring, _slide.value, _width, velocity),
      );
    }
    widget.onRemove();
    // Nobody took it out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.removing) _comeBack();
    });
  }

  /// Back the way it went, and there again once it is home.
  void _comeBack() {
    if (_thrownFrom == null) return;
    _slide.removeStatusListener(_home);
    if (SeatLayerPickerMotion.reduced(context)) {
      _thrownFrom = null;
    } else {
      _slide.addStatusListener(_home);
    }
    _returnHome(0);
  }

  void _home(AnimationStatus status) {
    if (status.isAnimating) return;
    _slide.removeStatusListener(_home);
    if (mounted && !widget.removing) setState(() => _thrownFrom = null);
  }

  /// The card and the red under it fade out while the card leaves.
  double get _seen => switch (_thrownFrom) {
        null => 1,
        final from => 1 - ((_slide.value - from) / (_width - from)).clamp(0, 1),
      };

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final theme = seatLayerPickerThemeOf(context);
    final travelled = _slide.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          excludeFromSemantics: true,
          onHorizontalDragStart: _onStart,
          onHorizontalDragUpdate: _onUpdate,
          onHorizontalDragEnd: _onEnd,
          child: Opacity(
            opacity: _seen,
            child: Stack(
              children: [
                // The plate is only drawn while there is something to see, so a
                // list at rest is the same list it has always been.
                if (travelled > 0)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        SeatLayerSizeTokens.cartCardRadius,
                      ),
                      child: ColoredBox(
                        // The one place in the picker that is never the accent: a
                        // brand colour that happens to be red would make every
                        // other swipe look like a warning, and a brand colour that
                        // happens to be green would make this one look safe.
                        color: theme.error,
                        child: const Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(end: 14),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              // The same ink the inline error bar puts on this
                              // same red.
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(_reversed ? travelled : -travelled, 0),
                  child: _SwipedAway(
                    out: _thrownFrom != null,
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A card whose ticket has been asked for, by its × or by a swipe.
///
/// The one beat that says the press landed. It is not a departure, the card is
/// still there, so it fades to a state rather than out. A card swiped away keeps
/// its ink: the red under it would show through.
class _Asked extends StatelessWidget {
  const _Asked({required this.removing, required this.child});

  final bool removing;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: removing && !_SwipedAway.of(context)
            ? SeatLayerOpacityTokens.removing
            : 1,
        duration: SeatLayerPickerMotion.of(
          context,
          SeatLayerPickerMotion.crossfade,
        ),
        child: child,
      );
}

/// Tells the card in it whether a swipe has thrown it out.
class _SwipedAway extends InheritedWidget {
  const _SwipedAway({required this.out, required super.child});

  final bool out;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SwipedAway>()?.out ?? false;

  @override
  bool updateShouldNotify(_SwipedAway old) => old.out != out;
}

/// A card whose height goes with the number of its tickets.
class _Resized extends StatelessWidget {
  const _Resized({required this.still, required this.child});

  final bool still;
  final Widget child;

  @override
  Widget build(BuildContext context) => still
      ? child
      : AnimatedSize(
          duration: SeatLayerPickerMotion.sheet,
          curve: SeatLayerPickerMotion.easeEnter,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// A newly arrived card settling in, one after the next.
///
/// Best-available drops several seats into the cart at once; landing them
/// together reads as a page redraw, landing them in sequence reads as seats
/// being found. The whole set is bounded, so a large result never turns the
/// arrival into a wait.
class _ArrivalPop extends StatefulWidget {
  const _ArrivalPop({required this.index, required this.child});

  /// Its turn among the cards that arrive with it, or -1 for one that was here.
  final int index;

  final Widget child;

  @override
  State<_ArrivalPop> createState() => _ArrivalPopState();
}

class _ArrivalPopState extends State<_ArrivalPop> {
  /// Kept from the first frame: a card that has arrived stays the same card.
  late final int _index = widget.index;

  @override
  Widget build(BuildContext context) {
    if (_index < 0 || SeatLayerPickerMotion.reduced(context)) {
      return widget.child;
    }
    final delay = SeatLayerPickerMotion.stagger * _index;
    final total = SeatLayerPickerMotion.pop + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration:
          total > SeatLayerPickerMotion.fly ? SeatLayerPickerMotion.fly : total,
      curve: Interval(
        total.inMilliseconds == 0
            ? 0
            : (delay.inMilliseconds / total.inMilliseconds).clamp(0, .9),
        1,
        curve: SeatLayerPickerMotion.easeEnter,
      ),
      builder: (context, value, inner) => Opacity(
        opacity: value,
        child: Transform.scale(
          scale: .94 + (.06 * value),
          alignment: AlignmentDirectional.centerStart,
          child: inner,
        ),
      ),
      child: widget.child,
    );
  }
}

/// The selected seat a cart line stands for.
///
/// The inventory label is the primary key, but it is not the only identifier
/// the contract carries and it is not always the one a line arrives with — a
/// Best Available result, for instance, is a line the buyer never tapped. The
/// object id and the seat's own id are checked next, so an identity the
/// runtime did send is used rather than falling back to the category name and
/// a raw inventory label.
SelectedSeat? _seatBehind(
  List<SelectedSeat> selection,
  SeatLayerCheckoutLineItem item,
) {
  final seatId = item.seatId;
  if (seatId != null) {
    for (final candidate in selection) {
      if (candidate.id == seatId) return candidate;
    }
  }
  for (final candidate in selection) {
    if (candidate.label == item.label) return candidate;
  }
  for (final candidate in selection) {
    if (candidate.objectId != null && candidate.objectId == item.objectId) {
      return candidate;
    }
  }
  for (final candidate in selection) {
    if (candidate.id == item.objectId) return candidate;
  }
  return null;
}

/// [primary] if it carries something to print, else [fallback].
String? _first(String? primary, String? fallback) {
  final first = primary?.trim() ?? '';
  if (first.isNotEmpty) return first;
  final second = fallback?.trim() ?? '';
  return second.isEmpty ? null : second;
}
