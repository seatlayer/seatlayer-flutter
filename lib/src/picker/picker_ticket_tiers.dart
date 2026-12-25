import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_money.dart';
import 'picker_offer_banner.dart';
import 'picker_seat_card_parts.dart' show pickerQuietGround;
import 'picker_strings.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';

CategoryTier? seatLayerPickerSelectedTier(
  SelectedSeat seat,
  String? tierId,
) {
  if (tierId == null) return null;
  for (final tier in seat.tiers ?? const <CategoryTier>[]) {
    if (tier.id == tierId) return tier;
  }
  return null;
}

double? seatLayerPickerSelectedPrice(SelectedSeat seat, String? tierId) =>
    seatLayerPickerSelectedTier(seat, tierId)?.price ?? seat.price;

String seatLayerPickerSelectedCurrency(SelectedSeat seat, String? tierId) =>
    seatLayerPickerSelectedTier(seat, tierId)?.currency ??
    seat.currency ??
    'USD';

/// What a ticket type has to say for itself: the organizer's own sentence, or
/// who a companion ticket is for.
String? seatLayerTierGuidance(
  CategoryTier tier,
  SeatLayerPickerStrings strings,
) {
  final own = tier.buyerMessage?.trim() ?? '';
  if (own.isNotEmpty) return own;
  return tier.restriction == 'companion' ? strings.tierCompanionGuidance : null;
}

/// One ticket type, as a row the buyer presses rather than a menu entry.
///
/// The chosen one carries a filled mark and a ring of the accent. An accent
/// too close to the card's colour draws both in its readable shade.
class SeatLayerPickerSeatTierChoice extends StatelessWidget {
  /// Creates one ticket-type row.
  const SeatLayerPickerSeatTierChoice({
    super.key,
    required this.tier,
    required this.currency,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.showPrice = true,
    this.offer,
  });

  /// The ticket offer that sets this type's price, or null.
  final SeatLayerPriceOffer? offer;

  /// The ticket type this row offers.
  final CategoryTier tier;

  /// The currency to price it in when the tier does not name its own.
  final String currency;

  /// Whether this is the type the seat is currently being bought as.
  final bool selected;

  /// Whether the row may be pressed.
  final bool enabled;

  /// Whether the row says what the type costs.
  final bool showPrice;

  /// Called when the buyer chooses this type.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final guidance = seatLayerTierGuidance(tier, strings);
    final price = showPrice
        ? pickerMoney(context, tier.price, tier.currency ?? currency)
        : null;
    final ground = pickerQuietGround(theme);
    final mark = seatLayerAccentTextFor(
      theme.accent,
      ground,
      ground,
      theme.text,
      floor: 3,
    );
    TextStyle words(double size, FontWeight weight, Color color) => TextStyle(
          color: color,
          fontSize: size,
          height: 1.3,
          letterSpacing: 0,
          fontWeight: seatLayerBoldWeight(context, weight),
          fontFamily: theme.fontFamily,
        );
    final name = words(
      SeatLayerSizeTokens.confirmTierFontSize,
      FontWeight.w600,
      theme.text,
    );
    return Semantics(
      label: <String>[
        tier.name,
        if (offer?.name case final name?) name,
        if (price != null) price,
        if (guidance != null) guidance,
      ].join(' · '),
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      child: Material(
        color: ground,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(SeatLayerRadiusTokens.confirmTier),
          side: selected ? BorderSide(color: mark, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.layout.confirmTierHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SeatLayerSizeTokens.confirmTierPadX,
                vertical: SeatLayerSizeTokens.confirmTierPadY,
              ),
              // The label above says these words already.
              child: ExcludeSemantics(
                child: Row(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? mark : theme.mutedText,
                          width: selected ? 6 : 2,
                        ),
                      ),
                      child: const SizedBox.square(
                        dimension: SeatLayerSizeTokens.confirmTierMark,
                      ),
                    ),
                    const SizedBox(
                      width: SeatLayerSizeTokens.confirmTierMarkGap,
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(tier.name, style: name),
                              if (offer case final offer?
                                  when offer.name != null)
                                SeatLayerOfferBadge(
                                  name: offer.name!,
                                  earlyBird: offer.earlyBird,
                                  color: seatLayerAccentTextFor(
                                    theme.accent,
                                    ground,
                                    ground,
                                    theme.text,
                                  ),
                                ),
                            ],
                          ),
                          if (guidance != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                guidance,
                                style: words(
                                  SeatLayerSizeTokens.confirmTierNoteFontSize,
                                  FontWeight.w400,
                                  seatLayerAccentTextFor(
                                    theme.mutedText,
                                    ground,
                                    ground,
                                    theme.text,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (price != null) ...<Widget>[
                      const SizedBox(
                        width: SeatLayerSizeTokens.confirmTierMarkGap,
                      ),
                      Text(
                        price,
                        softWrap: false,
                        style: name.copyWith(
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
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
