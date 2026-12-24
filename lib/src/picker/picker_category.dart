/// A category of the chart as the map's page tells it: its name, its colour,
/// how many places are left, and what they cost.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';
import '../payloads.dart';

@immutable
class SeatLayerPickerCategory {
  const SeatLayerPickerCategory({
    required this.key,
    required this.label,
    required this.color,
    required this.priceMin,
    required this.priceMax,
    required this.available,
    required this.notForSale,
    required this.tiers,
    this.free,
    this.onOffer,
    bool? hasPrice,
    this.wholeSuites,
  }) : hasPrice = hasPrice ?? (priceMin > 0 || priceMax > 0);

  final String key;
  final String label;
  final String color;

  /// The lowest price of the places a buyer can take now, every ticket type of
  /// them.
  ///
  /// A page that names `category-prices-v1` counts seats with a price of their
  /// own, private channels and whole suites. An older one gives the category's
  /// own price here.
  final double priceMin;

  /// The highest price of those places.
  final double priceMax;

  /// Whether the category has a price at all. One at 0 is free; one without a
  /// price has nothing to print.
  final bool hasPrice;

  /// What a price list says of the whole suites of this category, where
  /// [priceMin] and [priceMax] are not the whole answer; null otherwise.
  final SeatLayerCategorySuites? wholeSuites;

  final int available;
  final bool notForSale;
  final List<CategoryTier> tiers;

  /// Seats still free in this category on live inventory, or null when the
  /// runtime has not said.
  ///
  /// Sent by a runtime that advertises `category-availability-v1`, and
  /// refreshed on every availability push. Unlike [available], which reads
  /// zero before counts arrive, an absent value here means unknown and a
  /// zero means sold out — so this is the number to print.
  final int? free;

  /// The ticket offer that sets this price, or one of its ticket types' prices;
  /// null without one.
  final SeatLayerPriceOffer? onOffer;

  static SeatLayerPickerCategory? fromJson(Object? value) {
    final key = jStr(jGet(value, 'key'));
    if (key == null) return null;
    final tiers = List<CategoryTier>.unmodifiable(
      jListOf(jGet(value, 'tiers'), CategoryTier.fromJson),
    );
    final prices = tiers.isEmpty
        ? <double>[jDouble(jGet(value, 'price')) ?? 0]
        : tiers.map((tier) => tier.price);
    final lowest = jDouble(jGet(value, 'priceMin'));
    return SeatLayerPickerCategory(
      key: key,
      label: jStr(jGet(value, 'label')) ?? key,
      color: jStr(jGet(value, 'color')) ?? '#6e7bff',
      priceMin: lowest ?? prices.reduce((a, b) => a < b ? a : b),
      priceMax: jDouble(jGet(value, 'priceMax')) ??
          prices.reduce((a, b) => a > b ? a : b),
      // An older page writes 0 for a category without a price.
      hasPrice: lowest == null ? null : true,
      available: jInt(jGet(value, 'available')) ?? 0,
      notForSale: jBool(jGet(value, 'notForSale')) ?? false,
      tiers: tiers,
      free: jInt(jGet(value, 'free')),
      onOffer: SeatLayerPriceOffer.fromJson(jGet(value, 'onOffer')),
      wholeSuites: SeatLayerCategorySuites.fromJson(jGet(value, 'wholeSuites')),
    );
  }
}

/// What a price list says of a category's whole suites: suites that are sold
/// to one buyer, all seats together.
@immutable
class SeatLayerCategorySuites {
  /// Creates the suites' line.
  const SeatLayerCategorySuites({
    required this.label,
    this.beside = false,
    this.priceMin,
    this.priceMax,
    this.priceText,
  });

  /// What they are, for a line of their own: "Whole suite".
  final String label;

  /// Single seats of the category sell too, so the suites have a line of their
  /// own under the category's. Otherwise this stands in the place of the
  /// category's price.
  final bool beside;

  /// The lowest price of a suite; null while buyers ask for all of them.
  final double? priceMin;

  /// The highest price of a suite; null while buyers ask for all of them.
  final double? priceMax;

  /// What stands in the place of a price while buyers ask for all of them:
  /// "On request", in the page's language.
  final String? priceText;

  static SeatLayerCategorySuites? fromJson(Object? value) {
    final label = jStr(jGet(value, 'label'));
    if (label == null) return null;
    final lowest = jDouble(jGet(value, 'priceMin'));
    final text = jStr(jGet(value, 'priceText'));
    if (lowest == null && text == null) return null;
    return SeatLayerCategorySuites(
      label: label,
      beside: jBool(jGet(value, 'beside')) ?? false,
      priceMin: lowest,
      priceMax: jDouble(jGet(value, 'priceMax')) ?? lowest,
      priceText: text,
    );
  }
}
