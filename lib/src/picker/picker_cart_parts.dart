/// The parts that a ticket has on a card of its own and on the card of its row:
/// the colour, the price, the two buttons and what the organizer said.
library;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_cart_list.dart';
import 'picker_dashed_outline.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';

/// The box of a cart card.
///
/// A held card is inventory the server has already set aside. A wash of the
/// accent and a warmer border say so without spending a column on a word. A
/// [dashed] one is a ticket that nobody keeps for the buyer yet.
Decoration pickerCartCardBox(
  SeatLayerResolvedPickerTheme theme, {
  required bool held,
  bool dashed = false,
}) {
  if (dashed) {
    return ShapeDecoration(
      color: theme.surface,
      shape: PickerDashedOutline(
        color: theme.mutedText,
        radius: SeatLayerSizeTokens.cartCardRadius,
      ),
    );
  }
  return BoxDecoration(
    color: held
        ? Color.alphaBlend(pickerAlpha(theme.accent, .07), theme.surface)
        : theme.surface,
    border: Border.all(
      color: held
          ? Color.alphaBlend(pickerAlpha(theme.accent, .45), theme.divider)
          : theme.divider,
    ),
    borderRadius: BorderRadius.circular(SeatLayerSizeTokens.cartCardRadius),
  );
}

/// The price at the end of a line. It is never cut: what stands before the
/// amount wraps above it.
class PickerCartAmount extends StatelessWidget {
  /// Draws [text], after [lead] where the price has more to say.
  const PickerCartAmount({super.key, required this.text, this.lead = ''});

  /// The price in words.
  final String text;

  /// The ticket type of the seats that cost it.
  final String lead;

  String get _words {
    final amount = text.replaceAll(' ', '\u00a0');
    return lead.isEmpty ? amount : '$lead\u00a0· $amount';
  }

  // design/tokens.json › type.cartAmount.
  TextStyle _style(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return TextStyle(
      color: theme.text,
      fontSize: 14,
      height: SeatLayerSizeTokens.cartLineHeight / 14,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
      fontFamily: theme.fontFamily,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  /// How wide it is on one line.
  double widthIn(BuildContext context) => TextPainter.computeWidth(
        text: TextSpan(
          text: _words,
          style: DefaultTextStyle.of(context).style.merge(_style(context)),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      ).ceilToDouble();

  @override
  Widget build(BuildContext context) => SeatLayerCrossFade(
        token: '$lead $text',
        child: Text(
          _words,
          softWrap: lead.isNotEmpty,
          textAlign: TextAlign.end,
          style: _style(context),
        ),
      );
}

/// What stands at the head of a card: the category colour, or the lock of a
/// seat the server has already set aside.
///
/// A lock is not a colour: a held seat gets a mark that survives being read in
/// greyscale, because it is the one state with consequences.
class PickerCartMark extends StatelessWidget {
  /// Draws the mark of [line].
  const PickerCartMark({super.key, required this.line});

  /// The ticket.
  final SeatLayerTicketLine line;

  static const double _dot = 9;
  static const double _lock = 17;

  /// How wide the mark of [line] is.
  static double widthOf(SeatLayerTicketLine line) => line.held ? _lock : _dot;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    if (line.held) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            pickerAlpha(theme.accent, .18),
            theme.surface,
          ),
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: _lock,
          child: Icon(Icons.lock_rounded, size: 10, color: theme.accent),
        ),
      );
    }
    // The same hairline the confirm card's band dot carries, for the same
    // reason: a pale category on the panel's own surface is otherwise a disc
    // you cannot find.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: line.categoryColor,
        shape: BoxShape.circle,
        border: Border.all(color: pickerAlpha(theme.text, .22)),
      ),
      child: const SizedBox.square(dimension: _dot),
    );
  }
}

/// One of a ticket's two buttons: the glyph stays small, the target does not.
class PickerCartAction extends StatelessWidget {
  /// Draws [icon] as a button that says [label].
  const PickerCartAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconSize = SeatLayerSizeTokens.cartActionIconSize,
    this.round = false,
  });

  /// The glyph.
  final IconData icon;

  /// What the button does, for a screen reader.
  final String label;

  /// The press, or null while it does nothing.
  final VoidCallback? onPressed;

  /// The drawn size of [icon].
  final double iconSize;

  /// Whether the pressed look is a circle, as the end of a chip is.
  final bool round;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    // A TIGHT BOX, not a minimum. Material pads an icon button out to its own
    // 48-point tap target whatever the style asks for, and the two targets
    // stand side by side: the box is the touch floor exactly.
    return SizedBox.square(
      dimension: SeatLayerSizeTokens.minimumHitTarget,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: SeatLayerSizeTokens.minimumHitTarget,
          height: SeatLayerSizeTokens.minimumHitTarget,
        ),
        color: theme.mutedText,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(SeatLayerSizeTokens.minimumHitTarget),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: round
              ? const CircleBorder()
              : RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: Icon(icon, size: iconSize),
      ),
    );
  }
}

/// The notes, as a footnote under the line they belong to.
class PickerCartNotes extends StatelessWidget {
  /// Draws [notes].
  const PickerCartNotes({
    super.key,
    required this.notes,
    this.divided = true,
  });

  /// What the organizer said, in reading order.
  final List<SeatLayerCartNoteLine> notes;

  /// Whether a hairline parts them from the line above.
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var index = 0; index < notes.length; index++) ...<Widget>[
          if (index > 0)
            const SizedBox(height: SeatLayerSizeTokens.cartNoteGap),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: notes[index].title,
                  // design/tokens.json › type.cartNoteTitle.
                  style: TextStyle(
                    color: theme.text,
                    fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                  ),
                ),
                if (notes[index].note case final String note)
                  TextSpan(
                    text: ' $note',
                    style: TextStyle(color: theme.mutedText),
                  ),
              ],
            ),
            // design/tokens.json › type.cartNoteText.
            style: TextStyle(
              color: theme.mutedText,
              fontSize: 10,
              height: 1.35,
              fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
              fontFamily: theme.fontFamily,
            ),
          ),
        ],
      ],
    );
    if (!divided) return words;
    return Padding(
      padding: const EdgeInsets.only(top: SeatLayerSizeTokens.cartNotePadTop),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: pickerAlpha(theme.divider, .72)),
          ),
        ),
        child: Padding(
          padding:
              const EdgeInsets.only(top: SeatLayerSizeTokens.cartNotePadTop),
          child: words,
        ),
      ),
    );
  }
}
