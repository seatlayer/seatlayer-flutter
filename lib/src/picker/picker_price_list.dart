/// The wide panel's prices: one row per ticket type, its colour, its name and
/// its price.
///
/// Not exported. The phone keeps the chip rail (`SeatLayerPriceLegend`); a
/// panel beside the map has the room to name every price, so it lists them.

library;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_header.dart' show seatLayerAccentText;
import 'picker_internal.dart';
import 'picker_offer_banner.dart';
import 'picker_price_lines.dart';
import 'picker_seat_card_parts.dart' show pickerTextWidth;
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The ticket types as a list, each row a filter toggle.
///
/// A row is the same toggle a chip is on the phone: pressed, the map shows
/// only that price's seats; pressed again, everything. A price with nothing
/// left is struck through and quieter, and stays a toggle, so a buyer who
/// pinned it can switch the filter off from the row they switched it on with.
/// A long list scrolls inside a bound, so the buyer's seats stay in view.
class SeatLayerWidePriceList extends StatelessWidget {
  /// Creates the wide price list.
  const SeatLayerWidePriceList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final lines = pickerPriceLines(context);
    if (lines.isEmpty) return const SizedBox.shrink();
    final active = state.snapshot?.map.categoryFilter ?? const <String>{};
    final rows = <Widget>[
      for (final line in lines)
        _PriceRow(
          theme: theme,
          line: line,
          spoken: line.spoken(line.range, strings),
          color: pickerColor(line.category.color) ?? theme.accent,
          selected: active.contains(line.category.key),
          onPressed: () => ignorePickerAction(
            controller.setCategoryFilter(
              active.contains(line.category.key)
                  ? const <String>{}
                  : <String>{line.category.key},
              focus: true,
            ),
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SeatLayerSizeTokens.widePanelPadX -
            SeatLayerSizeTokens.widePriceRowPadX,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxHeight: SeatLayerSizeTokens.widePriceListMaxHeight,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
  }
}

/// What a name and its colour keep of the row before the price goes under them:
/// a price says nothing without its name.
const double _nameLeastShare = .4;

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.theme,
    required this.line,
    required this.spoken,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final SeatLayerResolvedPickerTheme theme;
  final PickerPriceLine line;
  final String spoken;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final amount = line.range;
    final offer = line.offer;
    final soldOut = line.soldOut;
    final before = soldOut ? null : line.before;
    final ink = soldOut
        ? theme.mutedText
        : selected
            ? seatLayerAccentText(theme)
            : theme.text;
    final style = TextStyle(
      color: ink,
      fontSize: SeatLayerSizeTokens.widePriceFontSize,
      fontFamily: theme.fontFamily,
    );
    final priceStyle = style.copyWith(
      fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
      decoration: soldOut ? TextDecoration.lineThrough : null,
      decorationColor: ink,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final beforeStyle = style.copyWith(
      color: theme.mutedText,
      fontSize: 11,
      decoration: TextDecoration.lineThrough,
      decorationColor: theme.mutedText,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final name = Row(
      children: <Widget>[
        Opacity(
          opacity: soldOut ? SeatLayerOpacityTokens.legendSoldOut : 1,
          child: Container(
            width: SeatLayerSizeTokens.widePriceDotSize,
            height: SeatLayerSizeTokens.widePriceDotSize,
            decoration: BoxDecoration(
              color: soldOut ? theme.mutedText : color,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: SeatLayerSizeTokens.widePriceDotGap),
        Flexible(
          child: Text(
            line.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
            ),
          ),
        ),
        if (offer?.name != null && !soldOut) ...<Widget>[
          const SizedBox(width: 5),
          SeatLayerOfferMark(
            earlyBird: offer!.earlyBird,
            color: seatLayerAccentText(theme),
          ),
        ],
      ],
    );
    final price = amount == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (before != null) ...<Widget>[
                Text(before, maxLines: 1, style: beforeStyle),
                const SizedBox(width: SeatLayerSizeTokens.widePriceDotGap),
              ],
              Flexible(
                child: Text(
                  amount,
                  textAlign: TextAlign.end,
                  style: priceStyle,
                ),
              ),
            ],
          );
    return Semantics(
      button: true,
      selected: selected,
      label: spoken,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.control),
            child: Ink(
              decoration: BoxDecoration(
                color: selected
                    ? pickerAlpha(theme.accent, .09)
                    : const Color(0x00000000),
                borderRadius:
                    BorderRadius.circular(SeatLayerRadiusTokens.control),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SeatLayerSizeTokens.widePriceRowHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SeatLayerSizeTokens.widePriceRowPadX,
                  ),
                  child: price == null
                      ? name
                      : LayoutBuilder(
                          builder: (context, box) {
                            final rest = box.maxWidth -
                                SeatLayerSizeTokens.widePriceDotGap -
                                <double>[
                                  if (before != null)
                                    pickerTextWidth(
                                            context, before, beforeStyle) +
                                        SeatLayerSizeTokens.widePriceDotGap,
                                  pickerTextWidth(context, amount!, priceStyle),
                                ].fold<double>(0, (sum, one) => sum + one);
                            if (rest < box.maxWidth * _nameLeastShare) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  name,
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: price,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: <Widget>[
                                Expanded(child: name),
                                const SizedBox(
                                  width: SeatLayerSizeTokens.widePriceDotGap,
                                ),
                                price,
                              ],
                            );
                          },
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
