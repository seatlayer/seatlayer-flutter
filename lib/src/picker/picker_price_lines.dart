/// What the prices say, line by line: the chips over the phone's map and the
/// list beside the wide one are drawn from the same lines, so they cannot
/// disagree.
library;

import 'package:flutter/widgets.dart';

import '../payloads.dart';
import 'picker_category.dart';
import 'picker_money.dart';
import 'picker_strings.dart';
import 'seat_layer_picker_scope.dart';

/// One line of the prices: a category, or the whole suites of one.
@immutable
final class PickerPriceLine {
  const PickerPriceLine({
    required this.category,
    required this.label,
    this.lowest,
    this.highest,
    this.words,
    this.offer,
    this.before,
    this.soldOut = false,
  });

  /// The category it filters the map to.
  final SeatLayerPickerCategory category;

  final String label;

  /// The lowest price, written out; null where there is none to print.
  final String? lowest;

  /// The highest price, where it is another one.
  final String? highest;

  /// What stands in the place of a price: "On request".
  final String? words;

  /// The ticket offer that sets the price.
  final SeatLayerPriceOffer? offer;

  /// The price before that offer.
  final String? before;

  final bool soldOut;

  /// The whole price, for a line with room: "€30–€40".
  String? get range => words ?? (highest == null ? lowest : '$lowest–$highest');

  /// The price on a chip. A spread does not fit one, so it is its floor: "€30+".
  String? get floor => words ?? (highest == null ? lowest : '$lowest+');

  /// What a screen reader says, with the price as it is drawn.
  String spoken(String? amount, SeatLayerPickerStrings strings) => <String>[
        amount == null ? label : '$label — $amount',
        if (offer?.name case final name?) name,
        if (soldOut) strings.soldOutTitle,
      ].join(', ');
}

/// Whether nothing on sale costs anything: the prices then name the categories
/// only, never "Free" five times over.
bool pickerAllFree(Iterable<SeatLayerPickerCategory> categories) =>
    categories.every((category) =>
        category.wholeSuites == null &&
        (!category.hasPrice || category.priceMax == 0));

/// The lines for every category on sale. One that sells single seats and whole
/// suites has a line for each.
List<PickerPriceLine> pickerPriceLines(BuildContext context) {
  final controller = SeatLayerPickerScope.controllerOf(context);
  final state = controller.state;
  final currency = state.snapshot?.currency ?? 'USD';
  // A zero is believed only from a runtime that says it counts: without
  // `category-availability-v1` an absent or zero figure means "not known
  // yet", and striking a price the buyer can still book would lie.
  final countsSeats = controller.mapController.bundleInfo
          ?.supportsCapability('category-availability-v1') ==
      true;
  String money(double amount) => pickerMoney(context, amount, currency);

  final categories = state.categories.where((one) => !one.notForSale);
  final free = pickerAllFree(categories);
  final lines = <PickerPriceLine>[];
  for (final category in categories) {
    final soldOut = countsSeats && category.free == 0;
    final suites = category.wholeSuites;
    if (suites == null || suites.beside) {
      final priced = category.hasPrice && !free;
      final offer = free ? null : category.onOffer;
      final before = offer?.previousPrice;
      lines.add(PickerPriceLine(
        category: category,
        label: category.label,
        lowest: priced ? money(category.priceMin) : null,
        highest: priced && category.priceMax != category.priceMin
            ? money(category.priceMax)
            : null,
        offer: offer,
        before: before == null || !priced ? null : money(before),
        soldOut: soldOut,
      ));
    }
    if (suites == null) continue;
    final lowest = suites.priceMin;
    final highest = suites.priceMax;
    lines.add(PickerPriceLine(
      category: category,
      label: suites.beside ? suites.label : category.label,
      lowest: lowest == null ? null : money(lowest),
      highest: lowest == null || highest == null || highest == lowest
          ? null
          : money(highest),
      words: lowest == null ? suites.priceText : null,
      soldOut: soldOut,
    ));
  }
  return lines;
}
