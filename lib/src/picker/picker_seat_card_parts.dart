/// The parts of the seat card: its surface, its two quiet buttons, the seat's
/// name and price, its boxes, its ticket types and the plus and minus. Not
/// exported.
library;

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_offer.dart';
import 'picker_seat_card_primary.dart';
import 'picker_seat_card_words.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_ticket_tiers.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The ground of everything on the card that is not its answer: the text's own
/// colour, barely there.
Color pickerQuietGround(SeatLayerResolvedPickerTheme theme) => Color.alphaBlend(
      pickerAlpha(theme.text, SeatLayerOpacityTokens.confirmQuiet),
      theme.surface,
    );

/// [ink] as it is drawn on [pickerQuietGround], which is a little darker than
/// the surface the theme chose it for: nearer to the text where it could not be
/// read there.
Color pickerInkOnQuiet(SeatLayerResolvedPickerTheme theme, Color ink) {
  final ground = pickerQuietGround(theme);
  return seatLayerAccentTextFor(ink, ground, ground, theme.text);
}

/// The plate under a button on a picture, dark in both themes: a photograph
/// can be any colour, and white on near black is read on all of them.
final Color pickerPicturePlate = pickerAlpha(
  const Color(0xFF0F1117),
  SeatLayerOpacityTokens.confirmPlate,
);

/// What stands on [pickerPicturePlate].
const Color pickerPlateInk = Color(0xFFFFFFFF);

/// How the words of a button on the card are drawn.
TextStyle pickerCardButtonStyle(
  BuildContext context,
  ButtonStyle? style, {
  required double fontSize,
  FontWeight weight = FontWeight.w600,
}) =>
    TextStyle(
      fontSize: fontSize,
      height: 1.2,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, weight),
      fontFamily: seatLayerPickerThemeOf(context).fontFamily,
    ).merge(seatLayerStyleRole(style?.textStyle));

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
  return width.ceilToDouble();
}

/// The category's own colour, as a dot.
class PickerCategoryDot extends StatelessWidget {
  /// A dot in [color].
  const PickerCategoryDot({
    super.key,
    required this.color,
    this.size = SeatLayerSizeTokens.confirmDot,
  });

  /// The category's own colour.
  final Color color;

  /// The dot's diameter.
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: SizedBox.square(dimension: size),
      );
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

/// The card's own box.
///
/// [docked] is the phone's sheet: it stands on the foot of the screen, so only
/// its top corners are round and only its top edge has a line. A shadow that
/// has to spread inwards cannot be a Material elevation; a host that names its
/// own elevation gets Material's.
class PickerSeatCardSurface extends StatelessWidget {
  /// Draws the surface of a seat card around [child].
  const PickerSeatCardSurface({
    super.key,
    required this.style,
    required this.child,
    this.docked = false,
  });

  /// The host's own surface, laid over the picker's.
  final SeatLayerSurfaceStyle style;

  /// Whether the card is the sheet at the foot of the screen.
  final bool docked;

  /// What the card says.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final radius = docked
        ? const BorderRadius.vertical(
            top: Radius.circular(SeatLayerRadiusTokens.confirmSheet),
          )
        : BorderRadius.circular(SeatLayerRadiusTokens.confirmCard);
    final surface = Material(
      key: const ValueKey<String>('seatlayer.confirm-card.surface'),
      color: style.color ?? theme.surface,
      elevation: style.elevation ?? 0,
      shadowColor: pickerAlpha(const Color(0xFF000000), .72),
      shape: style.shape ??
          RoundedRectangleBorder(
            borderRadius: radius,
            side: docked ? BorderSide.none : BorderSide(color: theme.divider),
          ),
      clipBehavior: Clip.antiAlias,
      child: !docked || style.shape != null
          ? child
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border(top: BorderSide(color: theme.divider)),
              ),
              child: child,
            ),
    );
    if (style.elevation != null) return surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0xBF000000),
            blurRadius: 70,
            spreadRadius: -20,
            offset: Offset(0, 28),
          ),
        ],
      ),
      child: surface,
    );
  }
}

/// The way out of the card: a round button in its top corner.
///
/// On a picture it carries a dark plate. Without one it is quiet, and a little
/// smaller to the eye than to the finger.
class PickerCardClose extends StatelessWidget {
  /// A button named [name].
  const PickerCardClose({
    super.key,
    required this.name,
    required this.onPicture,
    required this.onPressed,
    this.style,
  });

  /// What a screen reader calls it.
  final String name;

  /// Whether it stands on the view.
  final bool onPicture;

  /// Closes the card; null while the picker is busy.
  final VoidCallback? onPressed;

  /// The host's own secondary button, laid over the quiet one.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final disabled = onPressed == null;
    final ink = onPicture
        ? pickerPlateInk
        : seatLayerStyleRole(style?.foregroundColor, disabled: disabled) ??
            theme.text;
    const size = SeatLayerSizeTokens.confirmCloseSize;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        enabled: !disabled,
        label: name,
        onTap: onPressed,
        excludeSemantics: true,
        child: InkResponse(
          key: const ValueKey<String>('seatlayer.confirm-card.close'),
          onTap: onPressed,
          radius: size / 2,
          child: SizedBox.square(
            dimension: size,
            child: Padding(
              padding: EdgeInsets.all(onPicture ? 0 : 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onPicture
                      ? pickerPicturePlate
                      : seatLayerStyleRole(
                            style?.backgroundColor,
                            disabled: disabled,
                          ) ??
                          pickerQuietGround(theme),
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: SeatLayerSizeTokens.confirmCloseIconSize,
                  color: disabled ? pickerAlpha(ink, .5) : ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's second button: the way to look at the seat before deciding, or
/// the way to take a table out of the cart.
typedef PickerCardLook = ({
  IconData? icon,
  String label,

  /// What a screen reader hears, where that is more than [label].
  String name,
  VoidCallback? onPressed,
});

/// The button for [look]: a pill on the view, or a quiet button beside the
/// card's answer.
class PickerCardLookButton extends StatelessWidget {
  /// A button for [look].
  const PickerCardLookButton({
    super.key,
    required this.look,
    required this.onPicture,
  });

  /// What it does.
  final PickerCardLook look;

  /// Whether it stands on the view.
  final bool onPicture;

  /// How its words are drawn.
  static TextStyle wordsStyle(
    BuildContext context, {
    required bool onPicture,
  }) =>
      pickerCardButtonStyle(
        context,
        null,
        fontSize: onPicture
            ? SeatLayerSizeTokens.confirmLookFontSize
            : SeatLayerSizeTokens.confirmQuietFontSize,
      );

  /// How wide it is beside the card's answer, with its words on one line and
  /// nothing at their sides.
  static double wordsBeside(BuildContext context, PickerCardLook look) =>
      (look.icon == null
          ? 0
          : SeatLayerSizeTokens.confirmLookIconSize +
              SeatLayerSizeTokens.confirmLookGap) +
      pickerTextWidth(
        context,
        look.label,
        wordsStyle(context, onPicture: false),
      );

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final layout = theme.layout;
    final disabled = look.onPressed == null;
    final resting = onPicture ? pickerPlateInk : theme.text;
    final ink = disabled ? pickerAlpha(resting, .5) : resting;
    return Semantics(
      container: true,
      button: true,
      enabled: !disabled,
      label: look.name,
      onTap: look.onPressed,
      excludeSemantics: true,
      child: Material(
        color: onPicture ? pickerPicturePlate : pickerQuietGround(theme),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            onPicture
                ? SeatLayerRadiusTokens.pill
                : SeatLayerRadiusTokens.confirmPrimary,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: look.onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: onPicture
                  ? layout.confirmPillHeight
                  : layout.confirmActionHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: onPicture
                    ? SeatLayerSizeTokens.confirmLookPadX
                    : PickerCardButtonPad.of(context),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (look.icon case final icon?) ...<Widget>[
                    Icon(
                      icon,
                      size: SeatLayerSizeTokens.confirmLookIconSize,
                      color: ink,
                    ),
                    const SizedBox(width: SeatLayerSizeTokens.confirmLookGap),
                  ],
                  Flexible(
                    child: Text(
                      look.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: wordsStyle(context, onPicture: onPicture)
                          .copyWith(color: ink),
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
}

/// The least a button keeps free at each side of its words.
const double _tightPadX = 8;

/// What the buttons of the card's row keep free at each side of their words.
class PickerCardButtonPad extends InheritedWidget {
  /// Gives the buttons in [child] [side].
  const PickerCardButtonPad({
    super.key,
    required this.side,
    required super.child,
  });

  /// The room at each side.
  final double side;

  /// What a button at [context] keeps free.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PickerCardButtonPad>()?.side ??
      SeatLayerSizeTokens.confirmBodyPadX;

  @override
  bool updateShouldNotify(PickerCardButtonPad oldWidget) =>
      oldWidget.side != side;
}

/// The card's button row: [answer], and before it the way to look where the
/// card has no view for it to stand on.
///
/// The two share the row in proportion to their words, and stand closer round
/// them before they give up the row. Where they do not fit beside each other
/// each has a row of its own.
class PickerCardGo extends StatelessWidget {
  /// Lays the buttons out.
  const PickerCardGo({
    super.key,
    required this.answer,
    required this.answerLabels,
    this.answerStyle,
    this.look,
    this.bottom = 0,
  });

  /// The card's answer.
  final Widget answer;

  /// Every word [answer] may show, so that the row keeps its shape when one
  /// takes the place of another. Those after the first stand beside a tick.
  final List<String> answerLabels;

  /// The host's own primary button, which may set its words in another size.
  final ButtonStyle? answerStyle;

  /// The way to look, or null where it stands on the view or there is none.
  final PickerCardLook? look;

  /// What the screen keeps free at its foot, for a card that stands on it.
  final double bottom;

  @override
  Widget build(BuildContext context) {
    const gap = SeatLayerSizeTokens.confirmActionGap;
    final first = FocusTraversalOrder(
      order: const NumericFocusOrder(1),
      child: answer,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SeatLayerSizeTokens.confirmBodyPadX,
        SeatLayerSizeTokens.confirmActionPadTop,
        SeatLayerSizeTokens.confirmBodyPadX,
        bottom + 8 > SeatLayerSizeTokens.confirmActionPadBottom
            ? bottom + 8
            : SeatLayerSizeTokens.confirmActionPadBottom,
      ),
      child: switch (look) {
        null => first,
        final look => LayoutBuilder(
            builder: (context, constraints) {
              final style = pickerCardButtonStyle(
                context,
                answerStyle,
                fontSize: SeatLayerSizeTokens.confirmPrimaryFontSize,
                weight: FontWeight.w700,
              );
              final words = answerLabels.indexed.fold<double>(0, (widest, one) {
                final (at, label) = one;
                final width = pickerTextWidth(context, label, style) +
                    (at == 0 ? 0 : pickerPrimaryTickWidth);
                return width > widest ? width : widest;
              });
              final looks = PickerCardLookButton.wordsBeside(context, look);
              // What the words leave of the row: the four sides of the two
              // buttons share it.
              final free = constraints.maxWidth - gap - words - looks;
              const wide = SeatLayerSizeTokens.confirmBodyPadX;
              final side = free < 4 * wide ? _tightPadX : wide;
              final button = FocusTraversalOrder(
                order: const NumericFocusOrder(3),
                child: PickerCardLookButton(look: look, onPicture: false),
              );
              return free < 4 * _tightPadX
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        button,
                        const SizedBox(height: gap),
                        first,
                      ],
                    )
                  : PickerCardButtonPad(
                      side: side,
                      child: Row(
                        children: <Widget>[
                          SizedBox(width: looks + free / 2, child: button),
                          const SizedBox(width: gap),
                          Expanded(child: first),
                        ],
                      ),
                    );
            },
          ),
      },
    );
  }
}

/// The card's first two lines: where the seat is, then what it is called and
/// what it costs.
class PickerSeatCardHead extends StatelessWidget {
  /// Says [names] and [price].
  const PickerSeatCardHead({
    super.key,
    required this.names,
    this.color,
    this.price,
    this.each,
    this.priceQuiet = false,
    this.besideClose = false,
  });

  /// Where the seat is, and what it is called.
  final PickerSeatCardNames names;

  /// The category's own colour, or null for a card that leaves it out.
  final Color? color;

  /// What the page says the card's seats cost together, as money. Null where
  /// it says none.
  final String? price;

  /// What one of several costs, where they all cost the same.
  final String? each;

  /// Whether [price] is a sentence of its own ("Price on request") and stands
  /// in the small line.
  final bool priceQuiet;

  /// Whether the way out of the card stands at the end of the first line.
  final bool besideClose;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final small = TextStyle(
      color: theme.mutedText,
      fontSize: SeatLayerSizeTokens.confirmMetaFontSize,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w500),
      fontFamily: theme.fontFamily,
    );
    final figures = small.copyWith(
      fontWeight: seatLayerBoldWeight(context, FontWeight.w400),
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final trailing = priceQuiet ? null : each;
    final placed = names.place.isNotEmpty || trailing != null;
    // The way out stands at the end of whichever line is the first.
    final closeRoom = EdgeInsetsDirectional.only(
      end: besideClose
          ? SeatLayerSizeTokens.confirmCloseSize -
              SeatLayerSizeTokens.confirmViewInset
          : 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (placed)
          Padding(
            padding: closeRoom.add(
              const EdgeInsets.only(bottom: SeatLayerSizeTokens.confirmMetaGap),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: names.place.isEmpty
                      ? const SizedBox.shrink()
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (color case final color?) ...<Widget>[
                              PickerFirstLine(
                                style: small,
                                child: PickerCategoryDot(color: color),
                              ),
                              const SizedBox(
                                width: SeatLayerSizeTokens.confirmHeadGap,
                              ),
                            ],
                            Flexible(
                              child: Semantics(
                                container: true,
                                child: Text(names.place, style: small),
                              ),
                            ),
                          ],
                        ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: SeatLayerSizeTokens.confirmPriceGap),
                  Text(trailing, softWrap: false, style: figures),
                ],
              ],
            ),
          ),
        Padding(
          padding: placed ? EdgeInsets.zero : closeRoom,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final name = TextStyle(
                color: theme.text,
                fontSize: SeatLayerSizeTokens.confirmNameFontSize,
                height: 1.2,
                letterSpacing: -.015 * SeatLayerSizeTokens.confirmNameFontSize,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
                fontFamily: theme.fontFamily,
              );
              final money = name.copyWith(
                fontSize: SeatLayerSizeTokens.confirmPriceFontSize,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              );
              final amount = priceQuiet ? null : price;
              final room = constraints.maxWidth -
                  (amount == null
                      ? 0
                      : pickerTextWidth(context, amount, money) +
                          SeatLayerSizeTokens.confirmPriceGap);
              final long = pickerTextWidth(context, names.title, name) > room;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    // Said again when the buyer takes more seats or fewer.
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: Text(
                        names.title,
                        style: long
                            ? name.copyWith(
                                fontSize:
                                    SeatLayerSizeTokens.confirmNameLongFontSize,
                                height: 25 /
                                    SeatLayerSizeTokens.confirmNameLongFontSize,
                                letterSpacing: -.015 *
                                    SeatLayerSizeTokens.confirmNameLongFontSize,
                              )
                            : name,
                      ),
                    ),
                  ),
                  if (amount != null) ...<Widget>[
                    const SizedBox(width: SeatLayerSizeTokens.confirmPriceGap),
                    Semantics(
                      container: true,
                      child: Text(amount, softWrap: false, style: money),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        if (priceQuiet && price != null)
          Padding(
            padding:
                const EdgeInsets.only(top: SeatLayerSizeTokens.confirmMetaGap),
            child: Text(price!, style: small),
          ),
      ],
    );
  }
}

/// A quiet box on the card: a line in the text's own weight, and a softer one
/// under it. [leading] is an icon, [trailing] says that a press opens more.
class PickerCardBox extends StatelessWidget {
  /// Says [title], and [detail] under it.
  const PickerCardBox({
    super.key,
    required this.title,
    this.detail,
    this.leading,
    this.trailing,
    this.onPressed,
  });

  /// The line read at a glance.
  final String title;

  /// What there is to add.
  final String? detail;

  /// The drawing before the words.
  final Widget? leading;

  /// The word at the end.
  final String? trailing;

  /// Opens what [trailing] names.
  final VoidCallback? onPressed;

  /// How [title] is drawn.
  static TextStyle titleStyle(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return TextStyle(
      color: theme.text,
      fontSize: SeatLayerSizeTokens.confirmNoteFontSize,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
      fontFamily: theme.fontFamily,
    );
  }

  /// How [detail] is drawn.
  static TextStyle detailStyle(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return titleStyle(context).copyWith(
      color: pickerInkOnQuiet(theme, theme.mutedText),
      fontWeight: seatLayerBoldWeight(context, FontWeight.w400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final radius = BorderRadius.circular(SeatLayerRadiusTokens.confirmNote);
    final title = titleStyle(context);
    final words = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SeatLayerSizeTokens.confirmNotePadX,
        vertical: SeatLayerSizeTokens.confirmNotePadY,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (leading case final leading?) ...<Widget>[
            PickerFirstLine(style: title, child: leading),
            const SizedBox(width: SeatLayerSizeTokens.confirmNoteGap),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(this.title, style: title),
                if (detail case final detail? when detail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(detail, style: detailStyle(context)),
                  ),
              ],
            ),
          ),
          if (trailing case final trailing?) ...<Widget>[
            const SizedBox(width: SeatLayerSizeTokens.confirmNoteGap),
            Text(
              trailing,
              softWrap: false,
              style: title.copyWith(
                color: pickerInkOnQuiet(theme, theme.accentText),
              ),
            ),
          ],
        ],
      ),
    );
    return MergeSemantics(
      child: Material(
        color: pickerQuietGround(theme),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onPressed == null
            ? words
            : Semantics(
                button: true,
                child: InkWell(onTap: onPressed, child: words),
              ),
      ),
    );
  }
}

/// Which ticket the seat is bought as: one row a type, with its price, because
/// the prices are the point of the choice.
///
/// One type alone is no choice. Then only its note is said.
class PickerCardTiers extends StatelessWidget {
  /// Lists [tiers].
  const PickerCardTiers({
    super.key,
    required this.categoryKey,
    required this.tiers,
    required this.currency,
    required this.selectedId,
    required this.onSelected,
    this.showPrice = true,
  });

  /// The category the types belong to.
  final String? categoryKey;

  /// The types.
  final List<CategoryTier> tiers;

  /// The currency of a type that names none.
  final String currency;

  /// The chosen type.
  final String? selectedId;

  /// Chooses a type; null while the picker is busy.
  final ValueChanged<String>? onSelected;

  /// Whether the rows say what each type costs.
  final bool showPrice;

  /// What a lone type has to say for itself, or null.
  static String? loneNote(
    List<CategoryTier> tiers,
    SeatLayerPickerStrings strings,
  ) {
    if (tiers.length != 1) return null;
    final note = seatLayerTierGuidance(tiers.first, strings);
    return note == null || note.isEmpty ? null : note;
  }

  @override
  Widget build(BuildContext context) {
    final strings = SeatLayerPickerScope.stringsOf(context);
    if (loneNote(tiers, strings) case final note?) {
      return Text(note, style: PickerCardBox.detailStyle(context));
    }
    final state = SeatLayerPickerScope.stateOf(context);
    return Semantics(
      // The rows say what they are; the words over them are only spoken.
      container: true,
      explicitChildNodes: true,
      label: strings.ticketType,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (index, tier) in tiers.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: index == 0 ? 0 : SeatLayerSizeTokens.confirmTierGap,
              ),
              child: SeatLayerPickerSeatTierChoice(
                tier: tier,
                offer: state.priceOfferOf(categoryKey, tierId: tier.id),
                currency: currency,
                showPrice: showPrice,
                selected: selectedId == tier.id,
                enabled: onSelected != null,
                onTap: () => onSelected?.call(tier.id),
              ),
            ),
        ],
      ),
    );
  }
}

/// A number the buyer sets on the card: seats beside each other, tickets of a
/// standing area, guests at a table.
class PickerCardCountRow extends StatelessWidget {
  /// Counts [count], from [least] to [most].
  const PickerCardCountRow({
    super.key,
    required this.title,
    required this.fewer,
    required this.more,
    required this.count,
    required this.most,
    required this.onStep,
    this.least = 1,
    this.detail,
    this.steps,
  });

  /// What is counted.
  final String title;

  /// A small line under [title].
  final String? detail;

  /// What a screen reader calls the minus.
  final String fewer;

  /// What a screen reader calls the plus.
  final String more;

  /// The number now.
  final int count;

  /// The lowest number.
  final int least;

  /// The highest number.
  final int most;

  /// Whether the row has its buttons. Null leaves them out where [most] is
  /// [least] too, and there is nothing to choose.
  final bool? steps;

  /// Asks for one more (1) or one fewer (-1); null while the picker is busy.
  ///
  /// The step and not the number it leads to: [count] is what was last drawn,
  /// and a second press can come before the next frame.
  final ValueChanged<int>? onStep;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    TextStyle words(double size, FontWeight weight) => TextStyle(
          color: theme.text,
          fontSize: size,
          height: 1.2,
          letterSpacing: 0,
          fontWeight: seatLayerBoldWeight(context, weight),
          fontFamily: theme.fontFamily,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );
    Widget step(int by) {
      final next = count + by;
      return _Step(
        name: by > 0 ? more : fewer,
        icon: by > 0 ? Icons.add_rounded : Icons.remove_rounded,
        onPressed: onStep == null || next < least || next > most
            ? null
            : () => onStep!(by),
      );
    }

    const gap = SizedBox(width: SeatLayerSizeTokens.confirmStepGap);
    final chosen = steps ?? least < most;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Text(
                    title,
                    style: words(
                      SeatLayerSizeTokens.confirmTogetherFontSize,
                      FontWeight.w500,
                    ),
                  ),
                ),
                if (detail case final detail?)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      detail,
                      style: words(
                        SeatLayerSizeTokens.confirmMetaFontSize,
                        FontWeight.w400,
                      ).copyWith(color: theme.mutedText, height: 1.3),
                    ),
                  ),
              ],
            ),
          ),
          gap,
          if (chosen) ...<Widget>[step(-1), gap],
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: SeatLayerSizeTokens.confirmTogetherCountWidth,
            ),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                '$count',
                key: const ValueKey<String>('seatlayer.confirm-card.count'),
                textAlign: TextAlign.center,
                style: words(
                  SeatLayerSizeTokens.confirmTogetherCountFontSize,
                  FontWeight.w700,
                ),
              ),
            ),
          ),
          if (chosen) ...<Widget>[gap, step(1)],
        ],
      ),
    );
  }
}

/// The plus or the minus.
class _Step extends StatelessWidget {
  const _Step({
    required this.name,
    required this.icon,
    required this.onPressed,
  });

  final String name;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final ground = pickerQuietGround(theme);
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: name,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: ground,
        borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.confirmTier),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: SeatLayerSizeTokens.confirmStepSize,
            child: Icon(
              icon,
              size: SeatLayerSizeTokens.confirmStepFontSize,
              color: onPressed == null
                  ? Color.alphaBlend(pickerAlpha(theme.text, .45), ground)
                  : theme.text,
            ),
          ),
        ),
      ),
    );
  }
}
