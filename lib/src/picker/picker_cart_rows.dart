/// The seats of one row on one card.
///
///     215 · Row 28                         4 × €80
///     ( • 5 × ) ( • 6 × ) ( • 10 × ) ( • 11 × )
///
///     215 · Row 28 · 3 seats
///     ( • 5 × ) ( • 6 × )                  2 × €80
///     ( • 12 × )                               €60
///
/// The heading says the section and the row once, and each seat is its number
/// with a × of its own. Where a seat has more to say, a note or a view to open,
/// the row lists its seats one under the other instead, each with its price. A
/// place that is alone in its row keeps the card of one ticket, and so do a
/// table booked as one, a standing area and a whole suite.
///
/// Not exported.
library;

import 'package:flutter/material.dart';

import '../open_enums.dart';
import 'picker_cart_facts.dart';
import 'picker_cart_list.dart';
import 'picker_cart_parts.dart';
import 'picker_cart_places.dart';
import 'picker_dashed_outline.dart';
import 'picker_header.dart' show seatLayerAccentText;
import 'picker_motion.dart';
import 'picker_offer_banner.dart';
import 'picker_seat_card_parts.dart' show PickerFirstLine;
import 'picker_strings.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The cards of [lines]: the tickets of one row together, where the first of
/// them stood, and every other ticket on its own.
List<List<SeatLayerTicketLine>> pickerCartCards(
  List<SeatLayerTicketLine> lines,
  SeatLayerPickerStrings strings,
) {
  final rows = <(String, bool), List<SeatLayerTicketLine>>{};
  final cards = <List<SeatLayerTicketLine>>[];
  for (final line in lines) {
    final key = pickerCartHasRow(line)
        ? (pickerCartRowName(line, strings), line.held)
        : null;
    if (rows[key] case final row? when key != null) {
      row.add(line);
      continue;
    }
    final card = <SeatLayerTicketLine>[line];
    if (key != null) rows[key] = card;
    cards.add(card);
  }
  for (final row in rows.values) {
    row.sort((a, b) => pickerCompareSeats(a.seatLabel, b.seatLabel));
  }
  return cards;
}

/// Which row [line] is in. Row 5 and table 5 of one section are two.
String pickerCartRowName(
  SeatLayerTicketLine line,
  SeatLayerPickerStrings strings,
) =>
    '${line.section}\n${pickerCartFactText(pickerCartFacts(line, strings).first)}';

/// Whether [line] is one numbered seat of a row or of a table.
bool pickerCartHasRow(SeatLayerTicketLine line) =>
    line.suite == null &&
    line.item.objectType != ObjectType.ga &&
    line.rowLabel.isNotEmpty &&
    <String?>[line.item.seatNumber, line.seat?.seatNumber]
        .any((number) => number?.trim().isNotEmpty ?? false) &&
    line.seatLabel.isNotEmpty;

/// Seat 6 before seat 10, and 10 before 10A.
int pickerCompareSeats(String a, String b) {
  final parts = RegExp(r'\d+|\D+');
  final left = parts.allMatches(a).map((match) => match[0]!).toList();
  final right = parts.allMatches(b).map((match) => match[0]!).toList();
  for (var index = 0; index < left.length && index < right.length; index++) {
    final one = int.tryParse(left[index]);
    final other = int.tryParse(right[index]);
    final order = one != null && other != null
        ? one.compareTo(other)
        : left[index].compareTo(right[index]);
    if (order != 0) return order;
  }
  return left.length.compareTo(right.length);
}

/// One row's seats, as the desktop panel and the phone sheet both draw them.
class PickerCartRowCard extends StatelessWidget {
  /// Draws the card of [lines], the seats of one row in their order.
  const PickerCartRowCard({
    super.key,
    required this.lines,
    required this.removable,
    required this.isRemoving,
    required this.hasGone,
    required this.onClosed,
    required this.onRemove,
    required this.onLocate,
    required this.onTap,
    required this.arriving,
  });

  /// The seats.
  final List<SeatLayerTicketLine> lines;

  /// Whether this session may remove tickets at all.
  final bool removable;

  /// Whether the buyer has asked for a seat to go and the server has not
  /// answered yet.
  final bool Function(SeatLayerTicketLine line) isRemoving;

  /// Whether a seat has gone from the cart, and only its place is left.
  final bool Function(SeatLayerTicketLine line) hasGone;

  /// The place of a seat that has gone has closed.
  final void Function(SeatLayerTicketLine line) onClosed;

  /// Takes one seat out of the cart.
  final void Function(SeatLayerTicketLine line) onRemove;

  /// What a seat's eye does, or null where there is no view to open.
  final VoidCallback? Function(SeatLayerTicketLine line) onLocate;

  /// Takes the buyer to a seat on the map, or null where it has none.
  final VoidCallback? Function(SeatLayerTicketLine line) onTap;

  /// Puts the arrival of a new seat around what is drawn of it.
  final Widget Function(SeatLayerTicketLine line, Widget child) arriving;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final first = lines.first;
    // What all of them share: the section and the row, or the table.
    final row = pickerCartFacts(first, strings).first;
    final here = <SeatLayerTicketLine>[
      for (final line in lines)
        if (!hasGone(line)) line,
    ];
    final count = strings.seatsFree(here.length);
    final notes = <List<SeatLayerCartNoteLine>>[
      for (final line in lines) seatLayerCartNoteLines(line.seat, strings),
    ];
    final listed = here.any(
      (line) =>
          onLocate(line) != null ||
          seatLayerCartNoteLines(line.seat, strings).isNotEmpty,
    );
    final sets = listed
        ? null
        : <List<SeatLayerTicketLine>>[
            for (final set in _byPrice(lines, strings))
              if (set.any(here.contains)) set,
          ];
    List<SeatLayerTicketLine> paid(List<SeatLayerTicketLine> set) =>
        set.where(here.contains).toList(growable: false);
    Widget placed(SeatLayerTicketLine line, Axis axis, Widget child) =>
        PickerCartPlace(
          key: ValueKey<String>(line.item.label),
          axis: axis,
          gone: hasGone(line),
          onClosed: () => onClosed(line),
          child: arriving(line, child),
        );
    // "4 × €80" beside the row has counted its seats already.
    final counted = sets?.length == 1 && first.amountText.isNotEmpty;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: <String>[
        strings.seatIdentity(<String>[first.section, pickerCartFactText(row)]),
        count,
      ].join(', '),
      child: Container(
        decoration: pickerCartCardBox(theme, held: first.held),
        padding: const EdgeInsetsDirectional.only(
          start: SeatLayerSizeTokens.cartCardPadX,
          top: SeatLayerSizeTokens.cartRowPadY,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ExcludeSemantics(
              child: _Ended(
                end: counted ? _SetPrice(lines: paid(sets!.single)) : null,
                alignment: CrossAxisAlignment.start,
                child: PickerCartText(
                  name: first.section,
                  facts: <PickerCartFact>[
                    row,
                    if (!counted) (word: count, value: ''),
                  ],
                  plain: true,
                ),
              ),
            ),
            const SizedBox(height: SeatLayerSizeTokens.cartRowGap),
            if (sets != null) ...<Widget>[
              for (final set in sets)
                _Ended(
                  end: sets.length > 1 ? _SetPrice(lines: paid(set)) : null,
                  child: Wrap(
                    spacing: SeatLayerSizeTokens.cartChipGap - _overhang,
                    children: <Widget>[
                      for (final line in set)
                        placed(
                          line,
                          Axis.horizontal,
                          _SeatChip(
                            line: line,
                            removing: isRemoving(line),
                            onRemove: removable ? () => onRemove(line) : null,
                            onTap: onTap(line),
                          ),
                        ),
                    ],
                  ),
                ),
              // The row of targets is taller than the chips by this much on
              // each side, and the card ends as far under the chips as it
              // starts above its heading.
              const SizedBox(
                height: SeatLayerSizeTokens.cartRowPadY - _overhang,
              ),
            ] else
              for (final (index, line) in lines.indexed)
                placed(
                  line,
                  Axis.vertical,
                  _SeatLine(
                    line: line,
                    notes: notes[index],
                    removing: isRemoving(line),
                    onRemove: removable ? () => onRemove(line) : null,
                    onLocate: onLocate(line),
                    onTap: onTap(line),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// How far a chip's touch target reaches past the chip, on every side.
const double _overhang = (SeatLayerSizeTokens.minimumHitTarget -
        SeatLayerSizeTokens.cartChipHeight) /
    2;

/// The seats that cost the same, together: one price, one ticket type and one
/// offer, in the order their first seats stand in the row.
List<List<SeatLayerTicketLine>> _byPrice(
  List<SeatLayerTicketLine> lines,
  SeatLayerPickerStrings strings,
) {
  final sets = <(String, String, String?), List<SeatLayerTicketLine>>{};
  for (final line in lines) {
    final key = (line.amountText, _typeOf(line, strings), line.offer?.name);
    (sets[key] ??= <SeatLayerTicketLine>[]).add(line);
  }
  return sets.values.toList(growable: false);
}

/// The ticket type of [line], where the buyer had one to choose.
String _typeOf(SeatLayerTicketLine line, SeatLayerPickerStrings strings) =>
    pickerCartFacts(line, strings).skip(2).map(pickerCartFactText).join(' ');

/// "4 × €80", with the ticket type before it and the offer's mark behind.
class _SetPrice extends StatelessWidget {
  const _SetPrice({required this.lines});

  final List<SeatLayerTicketLine> lines;

  static const double _markGap = 4;

  PickerCartAmount _price(BuildContext context) {
    final first = lines.first;
    final amount = first.amountText;
    return PickerCartAmount(
      text: lines.length > 1 && first.amount > 0 && amount.isNotEmpty
          ? '${lines.length} × $amount'
          : amount,
      lead: _typeOf(first, SeatLayerPickerScope.stringsOf(context)),
    );
  }

  /// How wide it is on one line.
  double widthIn(BuildContext context) =>
      _price(context).widthIn(context) +
      (lines.first.offer?.name == null
          ? 0
          : _markGap + SeatLayerSizeTokens.offerMarkSize);

  @override
  Widget build(BuildContext context) {
    final price = _price(context);
    final offer = lines.first.offer;
    if (offer?.name == null) return price;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: price),
        const SizedBox(width: _markGap),
        SeatLayerOfferMark(
          earlyBird: offer!.earlyBird,
          color: seatLayerAccentText(seatLayerPickerThemeOf(context)),
        ),
      ],
    );
  }
}

/// [child], with [end] at the end of its line. One longer than half of the line
/// stands under [child], at the end of a line of its own.
class _Ended extends StatelessWidget {
  const _Ended({
    required this.child,
    this.end,
    this.alignment = CrossAxisAlignment.center,
  });

  final Widget child;
  final _SetPrice? end;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(
          end: SeatLayerSizeTokens.cartCardPadX,
        ),
        child: switch (end) {
          null => child,
          final end => LayoutBuilder(
              builder: (context, constraints) =>
                  end.widthIn(context) > constraints.maxWidth / 2
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            child,
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              heightFactor: 1,
                              child: end,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: alignment,
                          children: <Widget>[
                            Expanded(child: child),
                            const SizedBox(
                              width: SeatLayerSizeTokens.cartCardMarkGap,
                            ),
                            end,
                          ],
                        ),
            ),
        },
      );
}

/// What a screen reader says for one seat of a row's card, and the press that
/// takes the map to it.
class _Seat extends StatelessWidget {
  const _Seat({
    required this.line,
    required this.removing,
    required this.onTap,
    required this.child,
    this.notes = const <SeatLayerCartNoteLine>[],
  });

  final SeatLayerTicketLine line;
  final List<SeatLayerCartNoteLine> notes;
  final bool removing;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strings = SeatLayerPickerScope.stringsOf(context);
    final facts = pickerCartFacts(line, strings);
    return Semantics(
      container: true,
      label: <String>[
        strings.seatIdentity(facts.map(pickerCartFactText).toList()),
        if (line.offer?.name case final name?) name,
        if (line.amountText.isNotEmpty) line.amountText,
        for (final note in notes) note.spoken,
      ].join(', '),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: removing ? SeatLayerOpacityTokens.removing : 1,
          duration: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.crossfade,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The words of a seat's ×.
String _removeWords(SeatLayerTicketLine line, SeatLayerPickerStrings strings) {
  final together = line.seat?.resale?.seatIds.length ?? 0;
  return together > 1
      ? strings.removeSeats(together)
      : '${strings.removeSeat} ${line.section} ${line.seatLabel}'.trimRight();
}

/// One seat as a chip: its colour, its number and its ×.
///
/// The chip is lower than a touch target, and the target reaches past it on
/// every side. The number's half is wide enough for a finger as well, so that
/// a press meant for the number does not land on the ×.
class _SeatChip extends StatelessWidget {
  const _SeatChip({
    required this.line,
    required this.removing,
    required this.onRemove,
    required this.onTap,
  });

  final SeatLayerTicketLine line;
  final bool removing;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    return _Seat(
      line: line,
      removing: removing,
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            end: _overhang,
            child: Center(
              child: Container(
                height: SeatLayerSizeTokens.cartChipHeight,
                decoration: line.unheld
                    ? ShapeDecoration(
                        color: theme.surface,
                        shape: PickerDashedOutline(
                          color: theme.mutedText,
                          radius: SeatLayerSizeTokens.cartChipHeight / 2,
                        ),
                      )
                    : BoxDecoration(
                        color: theme.surface,
                        border: Border.all(color: theme.divider),
                        borderRadius: BorderRadius.circular(
                          SeatLayerSizeTokens.cartChipHeight / 2,
                        ),
                      ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: SeatLayerSizeTokens.cartChipMinWidth + _overhang,
              minHeight: SeatLayerSizeTokens.minimumHitTarget,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 11),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        PickerCartMark(line: line),
                        const SizedBox(width: 6),
                        PickerCartText(name: line.seatLabel),
                      ],
                    ),
                  ),
                ),
                if (onRemove == null)
                  const SizedBox(width: 11 + _overhang)
                else
                  PickerCartAction(
                    icon: Icons.close_rounded,
                    iconSize: SeatLayerSizeTokens.cartChipIconSize,
                    round: true,
                    label: _removeWords(line, strings),
                    onPressed: removing ? null : onRemove,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One seat as a line of its row's card, under a hairline: its number, its
/// price and its actions, and what the organizer said about it.
class _SeatLine extends StatelessWidget {
  const _SeatLine({
    required this.line,
    required this.notes,
    required this.removing,
    required this.onRemove,
    required this.onLocate,
    required this.onTap,
  });

  final SeatLayerTicketLine line;
  final List<SeatLayerCartNoteLine> notes;
  final bool removing;
  final VoidCallback? onRemove;
  final VoidCallback? onLocate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final words = pickerCartTextStyle(context, theme);
    final strings = SeatLayerPickerScope.stringsOf(context);
    return _Seat(
      line: line,
      notes: notes,
      removing: removing,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: SeatLayerSizeTokens.cartCardPadX,
            ),
            child: line.unheld
                ? PickerDashedLine(color: theme.mutedText)
                : SizedBox(
                    height: 1,
                    child: ColoredBox(color: theme.divider),
                  ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: _linePadY),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        PickerFirstLine(
                          style: words,
                          child: PickerCartMark(line: line),
                        ),
                        const SizedBox(
                          width: SeatLayerSizeTokens.cartCardMarkGap,
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              PickerCartText(
                                facts: pickerCartFacts(line, strings)
                                    .skip(1)
                                    .toList(growable: false),
                                offer: line.offer,
                              ),
                              if (notes.isNotEmpty) ...<Widget>[
                                const SizedBox(
                                  height: SeatLayerSizeTokens.cartNoteGap,
                                ),
                                PickerCartNotes(notes: notes, divided: false),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SeatLayerSizeTokens.cartCardMarkGap),
              // Beside the seat's number, whatever stands under it.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.textScalerOf(context).scale(words.fontSize!) *
                              words.height! +
                          2 * _linePadY,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: PickerCartAmount(text: line.amountText),
                    ),
                    if (onRemove == null && onLocate == null)
                      const SizedBox(width: SeatLayerSizeTokens.cartCardPadX),
                    if (onLocate != null)
                      PickerCartAction(
                        icon: Icons.visibility_outlined,
                        label: strings.viewFromHere,
                        onPressed: onLocate,
                      ),
                    if (onRemove != null)
                      PickerCartAction(
                        icon: Icons.close_rounded,
                        label: _removeWords(line, strings),
                        onPressed: removing ? null : onRemove,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Over and under the words of one seat's line: with a line of them it is as
/// high as a touch target.
const double _linePadY = (SeatLayerSizeTokens.minimumHitTarget -
        SeatLayerSizeTokens.cartLineHeight) /
    2;
