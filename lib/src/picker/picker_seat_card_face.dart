/// What the phone's and the tablet's seat card share: the line that names the
/// seat and its price, the card's surface, and the buttons beside its answer.
/// Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_money.dart';
import 'picker_seat_identity.dart';
import 'picker_seat_notes.dart' show SeatLayerHeightReporter;
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_suites.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// Joins the facts of one place: "Stalls D · Row D · Seat 6".
const String pickerFactSeparator = ' · ';

/// A place in the two halves it is read in: the section, or the suite's name,
/// and where in it.
///
/// `spoken` is the same place for a screen reader, fact by fact.
({String section, String place, List<String> spoken}) pickerSeatPlace(
  BuildContext context,
  SelectedSeat seat, {
  SeatLayerPickerSuite? suite,
  bool inCart = false,
}) {
  final strings = SeatLayerPickerScope.stringsOf(context);
  final section = suite?.name ?? seat.sectionLabel?.trim() ?? '';
  final whole = pickerWholeIdentity(seat, suite, strings, inCart: inCart);
  final List<String> facts;
  if (whole != null) {
    facts = <String>[
      if (suite != null && suite.guestsText.isNotEmpty)
        suite.guestsText
      else
        for (final (word, value) in whole) '$word $value',
    ];
  } else {
    final row = pickerRowLabel(
      seat.rowLabel,
      seat.sectionLabel,
      sectionCode: pickerSectionCode(
        SeatLayerPickerScope.stateOf(context),
        seat.sectionLabel,
      ),
    );
    final number = seat.seatNumber?.trim().isNotEmpty ?? false
        ? seat.seatNumber!.trim()
        : seat.buyerFacingLabel;
    facts = <String>[
      if (row.isNotEmpty) '${pickerRowWord(seat, strings)} $row',
      // Some languages write the word for a place in capitals, for a heading.
      // In a sentence it takes its normal case.
      '${seatLayerSpokenWord(pickerSeatWord(seat, strings))} $number',
    ];
  }
  return (
    section: section,
    place: facts.join(pickerFactSeparator),
    spoken: <String>[if (section.isNotEmpty) section, ...facts],
  );
}

/// How wide [text] draws on one line, at the text size in force here.
double pickerTextWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The category's colour as a dot, with the thin ring that keeps a pale
/// colour visible on the card.
class PickerCategoryDot extends StatelessWidget {
  /// A dot in [color].
  const PickerCategoryDot({
    super.key,
    required this.color,
    this.size = SeatLayerSizeTokens.confirmDot,
  });

  /// The category's own colour.
  final Color color;

  /// The dot's diameter, without its ring.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: pickerAlpha(theme.divider, theme.divider.a * .8),
            spreadRadius: 3,
          ),
          BoxShadow(color: theme.surface, spreadRadius: 2),
        ],
      ),
      child: SizedBox.square(dimension: size),
    );
  }
}

/// The card's first two lines: which seat this is and what it costs, then the
/// category's name.
///
/// The seat is named in one sentence. Where the sentence does not fit, the
/// section keeps the first line and "Row D · Seat 6" moves to the next one
/// whole, so the row and the seat are always read together. Nothing here is
/// ever cut: a longer name takes another line.
class PickerSeatCardHead extends StatelessWidget {
  /// Names [seat] on a card.
  const PickerSeatCardHead({
    super.key,
    required this.seat,
    required this.color,
    this.suite,
    this.categoryName,
    this.price,
    this.currency = 'USD',
    this.inCart = false,
  });

  /// The seat the card asks about.
  final SelectedSeat seat;

  /// The category's own colour.
  final Color color;

  /// The whole suite [seat] stands for, which the card then names.
  final SeatLayerPickerSuite? suite;

  /// The category, or what kind of suite it is.
  final String? categoryName;

  /// What the page says the seat costs. Null draws no price: the page sent
  /// none, or the ticket types under this line each carry their own.
  final double? price;

  /// The currency of [price].
  final String currency;

  /// Whether the seat is in the cart already.
  final bool inCart;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final place = pickerSeatPlace(context, seat, suite: suite, inCart: inCart);
    final name = TextStyle(
      color: theme.text,
      fontSize: SeatLayerSizeTokens.confirmNameFontSize,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
      fontFamily: theme.fontFamily,
    );
    return ConstrainedBox(
      constraints:
          BoxConstraints(minHeight: theme.layout.confirmIdentityHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SeatLayerSizeTokens.confirmHeadPadX,
          SeatLayerSizeTokens.confirmHeadPadTop,
          SeatLayerSizeTokens.confirmHeadPadX,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PickerFirstLine(
              style: name,
              child: PickerCategoryDot(color: color),
            ),
            const SizedBox(width: SeatLayerSizeTokens.confirmHeadGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Semantics(
                    container: true,
                    label: strings.seatIdentity(place.spoken),
                    child: ExcludeSemantics(
                      child: PickerPlaceText(
                        section: place.section,
                        place: place.place,
                        style: name,
                      ),
                    ),
                  ),
                  if (categoryName case final category?)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: SeatLayerSizeTokens.confirmMetaGap,
                      ),
                      // A node of its own, so it is read after the seat and
                      // its price rather than before them.
                      child: Semantics(
                        container: true,
                        child: Text(
                          category,
                          style: TextStyle(
                            color: theme.mutedText,
                            fontSize: SeatLayerSizeTokens.confirmMetaFontSize,
                            height: 1.3,
                            letterSpacing: 0,
                            fontWeight:
                                seatLayerBoldWeight(context, FontWeight.w600),
                            fontFamily: theme.fontFamily,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (price case final amount?) ...[
              const SizedBox(width: 10),
              Semantics(
                container: true,
                child: Text(
                  pickerMoney(context, amount, currency),
                  softWrap: false,
                  style: name.copyWith(
                    fontSize: SeatLayerSizeTokens.confirmPriceFontSize,
                    fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Centres [child] on the first line of text drawn in [style], at any text
/// size.
class PickerFirstLine extends StatelessWidget {
  /// Centres [child] on a line of [style].
  const PickerFirstLine({super.key, required this.style, required this.child});

  /// The text's style. It names a size and a height.
  final TextStyle style;

  /// What stands beside the first line.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            style.height!,
        child: Center(widthFactor: 1, child: child),
      );
}

/// A section and the place in it: one sentence where it fits, else the
/// section with the place whole under it.
class PickerPlaceText extends StatelessWidget {
  /// Draws [section] and [place] in [style].
  const PickerPlaceText({
    super.key,
    required this.section,
    required this.place,
    required this.style,
  });

  /// The section's or the suite's name; may be empty.
  final String section;

  /// Where in it, such as "Row D · Seat 6"; may be empty.
  final String place;

  /// How both are drawn.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (section.isEmpty || place.isEmpty) {
      return Text(section.isEmpty ? place : section, style: style);
    }
    final sentence = '$section$pickerFactSeparator$place';
    return LayoutBuilder(
      builder: (context, constraints) {
        if (pickerTextWidth(context, sentence, style).ceilToDouble() <=
            constraints.maxWidth) {
          return Text(sentence, style: style);
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(section, style: style),
            Text(_unbroken(context, constraints.maxWidth), style: style),
          ],
        );
      },
    );
  }

  /// [place], which breaks only between two facts where it needs a second
  /// line: "Seat" at the end of one line and its number on the next read as
  /// two things.
  String _unbroken(BuildContext context, double width) {
    bool fits(String text) =>
        pickerTextWidth(context, text, style).ceilToDouble() <= width;
    final facts = place.split(pickerFactSeparator);
    if (fits(place) || !facts.every(fits)) return place;
    return facts
        .map((fact) => fact.replaceAll(' ', '\u00A0'))
        .join(pickerFactSeparator);
  }
}

/// The card's own box: the surface, a hairline and a soft, deep shadow.
///
/// The shadow is a real `BoxShadow` rather than a Material elevation, which
/// cannot spread inwards. A host that names its own elevation gets Material's
/// shadow instead, because that is what it asked for.
class PickerSeatCardSurface extends StatelessWidget {
  /// Draws the surface of a seat card around [child].
  const PickerSeatCardSurface({
    super.key,
    required this.style,
    required this.child,
    this.onHeight,
  });

  /// The host's own surface, laid over the picker's.
  final SeatLayerSurfaceStyle style;

  /// What the card says.
  final Widget child;

  /// Told the card's height each time it changes, for the card's room.
  final ValueChanged<double>? onHeight;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final radius = BorderRadius.circular(SeatLayerRadiusTokens.confirmCard);
    final surface = Material(
      key: const ValueKey<String>('seatlayer.confirm-card.surface'),
      color: style.color ?? theme.surface,
      elevation: style.elevation ?? 0,
      shadowColor: pickerAlpha(const Color(0xFF000000), .72),
      shape: style.shape ??
          RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: theme.divider),
          ),
      clipBehavior: Clip.antiAlias,
      child: onHeight == null
          ? child
          : SeatLayerHeightReporter(onHeight: onHeight!, child: child),
    );
    if (style.elevation != null) return surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 48,
            spreadRadius: -16,
            offset: Offset(0, 18),
          ),
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: surface,
    );
  }
}

/// How every button beside the card's answer draws its words.
TextStyle pickerCardActionStyle(
  BuildContext context,
  ButtonStyle? style, {
  double fontSize = SeatLayerSizeTokens.confirm3dFontSize,
}) =>
    TextStyle(
      fontSize: fontSize,
      height: 1.15,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
      fontFamily: seatLayerPickerThemeOf(context).fontFamily,
    ).merge(seatLayerStyleRole(style?.textStyle));

/// The side of the card's square buttons, at the text size in force here.
double pickerCardSquareSide(BuildContext context) => seatLayerScaledExtent(
      context,
      SeatLayerSizeTokens.minimumHitTarget,
      max: SeatLayerTypeScaleTokens.card,
    );

/// The side of a quiet button's glyph, at the text size in force here.
double _glyphSide(BuildContext context) => seatLayerScaledExtent(
      context,
      SeatLayerSizeTokens.confirmActionIconSize,
      max: SeatLayerTypeScaleTokens.card,
    );

/// How wide a quiet button is with its words: its padding, its glyph, the gap
/// and [label].
double _actionWidth(BuildContext context, String label) =>
    2 * SeatLayerSizeTokens.confirm3dPadX +
    _glyphSide(context) +
    SeatLayerSizeTokens.confirm3dGap +
    pickerTextWidth(context, label, pickerCardActionStyle(context, null))
        .ceilToDouble();

/// One of the quiet buttons in the card's answer row: a glyph, and its words
/// where the row has room for them.
///
/// Without [label] the button is a square and [name] is only spoken, and
/// shown by a long press or a pointer resting on it.
class PickerCardAction extends StatelessWidget {
  /// A quiet button named [name].
  const PickerCardAction({
    super.key,
    required this.icon,
    required this.name,
    required this.onPressed,
    this.label,
    this.filled = false,
    this.style,
  });

  /// The glyph.
  final IconData icon;

  /// What a screen reader calls the button.
  final String name;

  /// The words drawn beside the glyph, or null for the glyph alone.
  final String? label;

  /// Whether the button has a faint ground of its own.
  final bool filled;

  /// The host's own button, laid over the picker's.
  final ButtonStyle? style;

  /// What a press does; null while the picker is busy.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final disabled = onPressed == null;
    final resting = filled ? theme.mutedText : theme.text;
    final ink =
        seatLayerStyleRole(style?.foregroundColor, disabled: disabled) ??
            (disabled ? pickerAlpha(resting, .5) : resting);
    final words = label;
    final glyph = Icon(
      icon,
      size: _glyphSide(context),
      color: ink,
    );
    final button = Material(
      color: seatLayerStyleRole(style?.backgroundColor, disabled: disabled) ??
          (filled
              // The divider's own colour at less than half strength: enough
              // of a ground to read as a button, never enough to compete.
              ? pickerAlpha(theme.divider, theme.divider.a * .44)
              : Colors.transparent),
      shape: seatLayerStyleRole(style?.shape) ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.button),
            side: BorderSide(color: theme.divider),
          ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: words == null
              ? glyph
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SeatLayerSizeTokens.confirm3dPadX,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      glyph,
                      const SizedBox(width: SeatLayerSizeTokens.confirm3dGap),
                      Flexible(
                        child: Text(
                          words,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: ink)
                              .merge(pickerCardActionStyle(context, style)),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: !disabled,
        label: name,
        onTap: onPressed,
        excludeSemantics: true,
        child: button,
      ),
    );
  }
}

/// The gap between two buttons in the card's answer row.
const double seatLayerAnswerGap = 8;

/// What the primary answer adds to its word: 12 either side, and the
/// 16-point tick with 7 before the word.
const double seatLayerPrimaryChrome = 47;

/// How far the primary answer's word may shrink before the answers stack.
const double seatLayerPrimaryMinimumScale = .7;

/// How the seat card lays out its answer row in [available] points.
///
/// The primary answer takes what the others leave. The middle action ("See it
/// in 3D", [action] wide with its words, null for none) keeps its words while
/// the primary answer still draws at full size beside them; then it is the
/// glyph alone, and the primary answer's word may shrink to 70%. Where even
/// that does not fit, the answers stack: the primary answer on top, the
/// others under it. [squares] is what the square buttons and their gaps take,
/// and [square] one more of them. Widths are at the size the card draws them.
({bool stacked, bool words}) seatLayerAnswerLayout({
  required double available,
  required double squares,
  required double square,
  required double? action,
  required double primary,
}) {
  final word = primary.ceilToDouble();
  final room = available - squares;
  final least = word * seatLayerPrimaryMinimumScale + seatLayerPrimaryChrome;
  if (action == null) return (stacked: room < least, words: false);
  if (room - action - seatLayerAnswerGap >= word + seatLayerPrimaryChrome) {
    return (stacked: false, words: true);
  }
  if (room - square - seatLayerAnswerGap >= least) {
    return (stacked: false, words: false);
  }
  return (stacked: true, words: room >= action);
}

/// The middle action of the answer row: a way to look at the seat first.
typedef PickerCardLook = ({
  IconData icon,
  String label,
  String name,
  VoidCallback? onPressed,
});

/// The card's one row of answers: a square to close the card, the way to look
/// at the seat, and the primary answer in what is left.
///
/// The focus lands on the primary answer first, though it is drawn last.
class PickerCardAnswers extends StatelessWidget {
  /// Lays the answers out in one row, or in two where one is too narrow.
  const PickerCardAnswers({
    super.key,
    required this.closeName,
    required this.onClose,
    required this.primary,
    required this.primaryLabels,
    this.look,
    this.extra,
    this.closeStyle,
    this.primaryStyle,
  });

  /// What the close button is called.
  final String closeName;

  /// Closes the card; null while the picker is busy.
  final VoidCallback? onClose;

  /// The way to look at the seat, with its words where they fit.
  final PickerCardLook? look;

  /// A second way to look, always a square.
  final PickerCardLook? extra;

  /// The primary answer.
  final Widget primary;

  /// Every word [primary] may show, so the row does not change shape when
  /// one replaces another.
  final List<String> primaryLabels;

  /// The host's own secondary button.
  final ButtonStyle? closeStyle;

  /// The host's own primary button.
  final ButtonStyle? primaryStyle;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final side = pickerCardSquareSide(context);
    // A height rather than a least height: the primary button paints its
    // highlight in a stack, which has no height of its own.
    final height = seatLayerScaledExtent(
      context,
      theme.layout.confirmActionHeight,
      max: SeatLayerTypeScaleTokens.card,
    );
    final first = FocusTraversalOrder(
      order: const NumericFocusOrder(1),
      child: primary,
    );
    final close = FocusTraversalOrder(
      order: const NumericFocusOrder(2),
      child: PickerCardAction(
        icon: Icons.close_rounded,
        name: closeName,
        filled: true,
        style: closeStyle,
        onPressed: onClose,
      ),
    );
    Widget action(PickerCardLook look, double order, {required bool words}) =>
        FocusTraversalOrder(
          order: NumericFocusOrder(order),
          child: PickerCardAction(
            icon: look.icon,
            name: look.name,
            label: words ? look.label : null,
            onPressed: look.onPressed,
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        final middle = look;
        final second = extra;
        final actionWidth =
            middle == null ? null : _actionWidth(context, middle.label);
        final answers = seatLayerAnswerLayout(
          available: constraints.maxWidth,
          squares: (second == null ? 1 : 2) * (side + seatLayerAnswerGap),
          square: side,
          action: actionWidth,
          primary: <double>[
            for (final label in primaryLabels)
              pickerTextWidth(
                context,
                label,
                pickerCardActionStyle(
                  context,
                  primaryStyle,
                  fontSize: SeatLayerSizeTokens.confirmPrimaryFontSize,
                ),
              ),
          ].fold(0, math.max),
        );
        final square = SizedBox(width: side, child: close);
        final others = <Widget>[
          if (answers.stacked && middle == null && second == null)
            Expanded(child: close)
          else
            square,
          if (second != null) ...[
            const SizedBox(width: seatLayerAnswerGap),
            if (answers.stacked && middle == null)
              Expanded(child: action(second, 4, words: false))
            else
              SizedBox(width: side, child: action(second, 4, words: false)),
          ],
          if (middle != null) ...[
            const SizedBox(width: seatLayerAnswerGap),
            if (answers.stacked)
              Expanded(child: action(middle, 3, words: answers.words))
            else
              SizedBox(
                width: answers.words ? actionWidth : side,
                child: action(middle, 3, words: answers.words),
              ),
          ],
        ];
        if (answers.stacked) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: height, child: first),
              const SizedBox(height: seatLayerAnswerGap),
              SizedBox(
                height: height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: others,
                ),
              ),
            ],
          );
        }
        return SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...others,
              const SizedBox(width: seatLayerAnswerGap),
              Expanded(child: first),
            ],
          ),
        );
      },
    );
  }
}
