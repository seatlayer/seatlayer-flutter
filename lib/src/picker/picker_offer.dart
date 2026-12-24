/// An event's ticket offer, as the page reports it.
///
/// The page reads the offer, counts it down and says it in the buyer's
/// language. The picker prints those words as they are.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';
import '../payloads.dart';
import 'picker_models.dart';

/// The capability under which a page reports its ticket offers.
const String seatLayerTicketOfferCapability = 'ticket-offer-v1';

/// The ticket offer that runs, or the next one.
@immutable
class SeatLayerTicketOffer {
  /// Creates an offer's words.
  const SeatLayerTicketOffer({
    required this.name,
    this.running = true,
    this.earlyBird = false,
    this.kicker,
    this.line = '',
    this.detail,
    this.detailLabel,
  });

  /// Whether the offer runs now. False for one that starts later.
  final bool running;

  /// Whether the organizer calls it an early bird: its own mark and colour.
  final bool earlyBird;

  /// The offer's name, "Early bird".
  final String name;

  /// What stands over the name, "Current ticket offer". Null for an offer on
  /// some ticket types only, which says its name and its end.
  final String? kicker;

  /// Its facts in one line, "€60 · 12 available · 2d 5h left"; empty without
  /// any. While it counts down, a new snapshot comes with each minute.
  final String line;

  /// How the offer works, for a press on the "i"; null where [kicker] is.
  final String? detail;

  /// The name of that "i" for a screen reader; null where [detail] is.
  final String? detailLabel;

  /// Decode `snapshot.offer`; null for no offer and for one without a name.
  static SeatLayerTicketOffer? fromJson(Object? value) {
    String? words(String key) {
      final text = jStr(jGet(value, key))?.trim() ?? '';
      return text.isEmpty ? null : text;
    }

    final name = words('name');
    if (name == null) return null;
    return SeatLayerTicketOffer(
      name: name,
      running: jBool(jGet(value, 'running')) ?? true,
      earlyBird: jBool(jGet(value, 'earlyBird')) ?? false,
      kicker: words('kicker'),
      line: words('line') ?? '',
      detail: words('detail'),
      detailLabel: words('detailLabel'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerTicketOffer &&
      other.running == running &&
      other.earlyBird == earlyBird &&
      other.name == name &&
      other.kicker == kicker &&
      other.line == line &&
      other.detail == detail &&
      other.detailLabel == detailLabel;

  @override
  int get hashCode =>
      Object.hash(running, earlyBird, name, kicker, line, detail, detailLabel);

  @override
  String toString() => 'SeatLayerTicketOffer($name, $line)';
}

/// Which prices of the event an offer sets.
extension SeatLayerPickerPriceOffers on SeatLayerPickerState {
  /// The offer that sets the price of a category, or of its ticket type
  /// [tierId]; null where the price is not on offer.
  SeatLayerPriceOffer? priceOfferOf(String? categoryKey, {String? tierId}) {
    for (final category in categories) {
      if (category.key != categoryKey) continue;
      for (final tier in category.tiers) {
        if (tier.id == tierId) return tier.onOffer;
      }
      return category.onOffer;
    }
    return null;
  }
}
