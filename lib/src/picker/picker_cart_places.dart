/// The places the cart's cards and seats stand in.
///
/// A ticket that has gone from the cart leaves its place behind for a moment,
/// and the place closes. Without it the cards under it jumped up in one frame,
/// which on a phone is under the finger that pressed the ×.
library;

import 'package:flutter/widgets.dart';

import 'picker_cart_list.dart';
import 'picker_cart_rows.dart';
import 'picker_motion.dart';
import 'picker_standing_tickets.dart';
import 'picker_strings.dart';

/// One card of the list: its tickets, and which of them have gone.
class PickerCartPlaceCard {
  const PickerCartPlaceCard._(this.key, this.lines, this._gone);

  /// Stays with the card while the tickets on it change, so that a row of two
  /// seats is the same card when one is left.
  final String key;

  /// The tickets the card draws, the ones that have gone among them.
  final List<SeatLayerTicketLine> lines;

  final Set<String> _gone;

  /// Whether [line] has gone from the cart and only its place is left.
  bool hasGone(SeatLayerTicketLine line) => _gone.contains(line.item.label);

  /// Whether all of it has gone.
  bool get isGone => _gone.length == lines.length;
}

/// What the list draws: the cards of the cart, and what has just left them.
class PickerCartPlaces {
  List<PickerCartPlaceCard> _drawn = const <PickerCartPlaceCard>[];

  /// The cards to draw for a cart of [cards].
  ///
  /// [still] draws no place behind a ticket that has gone: the buyer asked for
  /// less movement.
  List<PickerCartPlaceCard> of(
    List<List<SeatLayerTicketLine>> cards, {
    required SeatLayerPickerStrings strings,
    required bool still,
  }) {
    final before = <String, PickerCartPlaceCard>{
      if (!still && cards.isNotEmpty)
        for (final card in _drawn) card.key: card,
    };
    final keys = <String>{};
    final drawn = <PickerCartPlaceCard>[
      for (final lines in cards)
        _card(_keyOf(lines, strings, keys), lines, before),
    ];
    var at = 0;
    for (final card in before.values) {
      final now = drawn.indexWhere((one) => one.key == card.key);
      if (now >= 0) {
        at = now + 1;
        continue;
      }
      drawn.insert(
        at++,
        PickerCartPlaceCard._(card.key, card.lines, <String>{
          for (final line in card.lines) line.item.label,
        }),
      );
    }
    return _drawn = drawn;
  }

  /// Nothing is left to close: the list is empty, or another cart's.
  void clear() => _drawn = const <PickerCartPlaceCard>[];

  /// The place of [line] has closed, or with no [line] that of the whole card.
  void closed(String key, [SeatLayerTicketLine? line]) {
    _drawn = <PickerCartPlaceCard>[
      for (final card in _drawn)
        if (card.key != key)
          card
        else if (line != null)
          PickerCartPlaceCard._(
            key,
            <SeatLayerTicketLine>[
              for (final one in card.lines)
                if (one.item.label != line.item.label || !card.hasGone(one))
                  one,
            ],
            card._gone.difference(<String>{line.item.label}),
          ),
    ];
  }

  static String _keyOf(
    List<SeatLayerTicketLine> lines,
    SeatLayerPickerStrings strings,
    Set<String> taken,
  ) {
    final first = lines.first;
    final key = pickerCartHasRow(first)
        ? 'row ${pickerCartRowName(first, strings)}'
        : 'line ${seatLayerStandingKey(first.item) ?? first.item.label}';
    // Two cards of one row, one of them held.
    var own = key;
    for (var again = 2; !taken.add(own); again++) {
      own = '$key\n$again';
    }
    return own;
  }

  static PickerCartPlaceCard _card(
    String key,
    List<SeatLayerTicketLine> lines,
    Map<String, PickerCartPlaceCard> before,
  ) {
    final labels = <String>{for (final line in lines) line.item.label};
    final gone = <SeatLayerTicketLine>[
      // One seat is a card of another shape, with no place for a second.
      if (lines.length > 1)
        for (final line in before[key]?.lines ?? const <SeatLayerTicketLine>[])
          if (!labels.contains(line.item.label)) line,
    ];
    if (gone.isEmpty) return PickerCartPlaceCard._(key, lines, const {});
    return PickerCartPlaceCard._(
      key,
      <SeatLayerTicketLine>[...lines, ...gone]
        ..sort((a, b) => pickerCompareSeats(a.seatLabel, b.seatLabel)),
      <String>{for (final line in gone) line.item.label},
    );
  }
}

/// The place one card or one seat stands in. It closes when [gone] becomes
/// true, says so by [onClosed], and opens again if the ticket is back first.
class PickerCartPlace extends StatefulWidget {
  /// Puts [child] in its place.
  const PickerCartPlace({
    super.key,
    required this.gone,
    required this.onClosed,
    required this.child,
    this.axis = Axis.vertical,
  });

  /// Whether the ticket has gone.
  final bool gone;

  /// Called when the place has closed.
  final VoidCallback onClosed;

  /// The way it closes.
  final Axis axis;

  /// The card, or the seat.
  final Widget child;

  @override
  State<PickerCartPlace> createState() => _PickerCartPlaceState();
}

class _PickerCartPlaceState extends State<PickerCartPlace>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: SeatLayerPickerMotion.sheet,
    value: 1,
  )..addStatusListener((status) {
      if (status == AnimationStatus.dismissed && widget.gone) widget.onClosed();
    });

  late final Animation<double> _room = CurvedAnimation(
    parent: _open,
    curve: SeatLayerPickerMotion.easeEnter,
    reverseCurve: SeatLayerPickerMotion.easeEnter.flipped,
  );

  @override
  void initState() {
    super.initState();
    if (widget.gone) _open.reverse();
  }

  @override
  void didUpdateWidget(PickerCartPlace old) {
    super.didUpdateWidget(old);
    if (old.gone == widget.gone) return;
    widget.gone ? _open.reverse() : _open.forward();
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: widget.gone,
        child: ExcludeSemantics(
          excluding: widget.gone,
          child: AnimatedBuilder(
            animation: _room,
            builder: (context, child) => ClipRect(
              // A card under the finger reaches past its place.
              clipBehavior: _open.isCompleted ? Clip.none : Clip.hardEdge,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: widget.axis == Axis.vertical ? _room.value : null,
                widthFactor:
                    widget.axis == Axis.horizontal ? _room.value : null,
                child: Opacity(opacity: _room.value, child: child),
              ),
            ),
            child: widget.child,
          ),
        ),
      );
}
