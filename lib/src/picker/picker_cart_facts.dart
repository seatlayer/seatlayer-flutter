/// The words of a cart card: the place, and where in it a ticket is.
/// Not exported.
library;

import 'package:flutter/widgets.dart';

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_cart_list.dart';
import 'picker_header.dart' show seatLayerAccentText;
import 'picker_motion.dart';
import 'picker_offer_banner.dart';
import 'picker_seat_card_words.dart' show pickerFactSeparator;
import 'picker_seat_identity.dart';
import 'picker_strings.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';

/// One fact about a ticket: the word that says what it is, and its value.
/// Either may be empty: "2 tickets" is all word, a bare label all value.
typedef PickerCartFact = ({String word, String value});

/// How [fact] is written and read out: "Row D".
String pickerCartFactText(PickerCartFact fact) => <String>[
      if (fact.word.isNotEmpty) fact.word,
      if (fact.value.isNotEmpty) fact.value,
    ].join(' ');

/// What the card of [line] says under its name.
///
/// A seat says its row and its number, a table its guests, a whole suite the
/// page's own words, a standing area how many tickets it holds. The ticket
/// type follows where the buyer had one to choose. The category is left out:
/// its colour leads the card.
List<PickerCartFact> pickerCartFacts(
  SeatLayerTicketLine line,
  SeatLayerPickerStrings strings,
) {
  final item = line.item;
  final seat = line.seat;
  if (line.suite case final suite?) {
    return <PickerCartFact>[
      if (line.rowLabel.isNotEmpty) (word: line.rowLabel, value: ''),
      if (suite.kindText.isNotEmpty) (word: suite.kindText, value: ''),
    ];
  }
  final tiers = seat?.tiers;
  final tier = (tiers == null
          ? line.tierName
          : tiers.length < 2
              ? null
              : tiers
                  .where((tier) => tier.id == (item.tierId ?? seat!.tierId))
                  .firstOrNull
                  ?.name)
      ?.trim();
  final List<PickerCartFact> place;
  if (item.objectType == ObjectType.ga) {
    place = <PickerCartFact>[
      (word: strings.ticketCount(item.quantity), value: ''),
    ];
  } else if (item.objectType == ObjectType.table &&
      (seat?.bookingMode?.trim() ?? '').isNotEmpty) {
    place = <PickerCartFact>[
      (
        word: seatLayerSpokenWord(strings.guestsWord),
        value: '${item.quantity}'
      ),
    ];
  } else {
    final numbered = <String?>[item.seatNumber, seat?.seatNumber]
        .any((value) => value?.trim().isNotEmpty ?? false);
    final rowWord =
        seat == null ? strings.rowWord : pickerRowWord(seat, strings);
    final seatWord =
        seat == null ? strings.seatWord : pickerSeatWord(seat, strings);
    place = <PickerCartFact>[
      if (line.rowLabel.isNotEmpty)
        (word: seatLayerSpokenWord(rowWord), value: line.rowLabel),
      // A label that is not a seat number stands without the word for a seat,
      // and not at all where the card is named after it.
      if (line.seatLabel.isNotEmpty &&
          (numbered || line.seatLabel != line.section))
        (
          word: numbered ? seatLayerSpokenWord(seatWord) : '',
          value: line.seatLabel,
        ),
    ];
  }
  return <PickerCartFact>[
    ...place,
    if (tier != null && tier.isNotEmpty) (word: tier, value: ''),
  ];
}

/// What a card says, as one run of text: "**Stalls B** · Row **D** · Seat **4**".
///
/// The words are quiet, and the place and the values are in the ink. A text too
/// long for its card wraps between two facts, and nothing is cut.
class PickerCartText extends StatelessWidget {
  /// Draws [name] and then [facts].
  const PickerCartText({
    super.key,
    this.name = '',
    this.offer,
    this.facts = const <PickerCartFact>[],
    this.plain = false,
  });

  /// The place, or nothing for a seat whose card has named it already.
  final String name;

  /// The offer that sets the price: its mark stands after the name, or after
  /// the facts where there is none.
  final SeatLayerPriceOffer? offer;

  /// Where in the place.
  final List<PickerCartFact> facts;

  /// Whether the words are in the ink too, as the heading of a row's card.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty && facts.isEmpty) return const SizedBox.shrink();
    final theme = seatLayerPickerThemeOf(context);
    final ink = TextStyle(
      color: theme.text,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
    );
    final mark = <InlineSpan>[
      if (offer?.name != null) ...<InlineSpan>[
        const TextSpan(text: '\u00a0'),
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: SeatLayerOfferMark(
            earlyBird: offer!.earlyBird,
            color: seatLayerAccentText(theme),
          ),
        ),
      ],
    ];
    // A word and a short value stay on one line together.
    String kept(String text) => text.replaceAll(' ', '\u00a0');
    return SeatLayerCrossFade(
      token: <String>[name, ...facts.map(pickerCartFactText)]
          .join(pickerFactSeparator),
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            if (name.isNotEmpty) TextSpan(text: name, style: ink),
            if (name.isNotEmpty) ...mark,
            for (final (index, fact) in facts.indexed) ...<InlineSpan>[
              if (index > 0 || name.isNotEmpty)
                const TextSpan(text: '\u00a0· '),
              if (fact.value.isEmpty)
                TextSpan(text: fact.word, style: plain ? ink : null)
              else ...<InlineSpan>[
                if (fact.word.isNotEmpty)
                  TextSpan(
                    text: '${kept(fact.word)}\u00a0',
                    style: plain ? ink : null,
                  ),
                TextSpan(text: fact.value, style: ink),
              ],
            ],
            if (name.isEmpty) ...mark,
          ],
        ),
        style: pickerCartTextStyle(context, theme),
      ),
    );
  }
}

/// The style of the words on a cart card: design/tokens.json › type.cartText.
TextStyle pickerCartTextStyle(
  BuildContext context,
  SeatLayerResolvedPickerTheme theme,
) =>
    TextStyle(
      color: theme.mutedText,
      fontSize: 14,
      height: SeatLayerSizeTokens.cartLineHeight / 14,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w500),
      fontFamily: theme.fontFamily,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
