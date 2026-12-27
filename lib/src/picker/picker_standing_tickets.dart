/// Standing tickets of one area that are the same ticket: one kind, one price.
///
/// Nothing tells one from another, so the buyer sees them as one line with
/// their number, and they leave the cart together.
library;

import 'package:flutter/foundation.dart';

import '../open_enums.dart';
import 'picker_models.dart';

/// The capability of a map page whose `picker.removeCartLine` takes several
/// lines off the cart at once.
@internal
const String seatLayerCartLinesRemoveCapability = 'cart-lines-remove-v1';

/// The page numbers the places of an area behind the area's own id.
final RegExp _place = RegExp(r'^__sl_ga__(.+)__[^_]*$');

/// What tells the standing tickets of a cart apart.
typedef SeatLayerStandingKey = ({
  String area,
  String categoryKey,
  String? tierId,
  double unitPrice,
  String currency,
  bool? held,
});

/// What [item] has in common with the tickets that are the same as it; null
/// for every ticket with a place of its own.
SeatLayerStandingKey? seatLayerStandingKey(SeatLayerCheckoutLineItem item) {
  if (item.objectType != ObjectType.ga) return null;
  return (
    area: _place.firstMatch(item.label)?.group(1) ?? item.objectId,
    categoryKey: item.categoryKey,
    tierId: item.tierId,
    unitPrice: item.unitPrice,
    currency: item.currency,
    held: item.held,
  );
}

/// What names the line of [item] in a list. It stays the same while the number
/// of a line's standing tickets changes.
Object seatLayerCartLineKey(SeatLayerCheckoutLineItem item) =>
    seatLayerStandingKey(item) ?? item.lineKey;

/// [items] with the first of the same standing tickets standing for all of
/// them, and for their number.
List<SeatLayerCheckoutLineItem> seatLayerStandingTogether(
  Iterable<SeatLayerCheckoutLineItem> items,
) {
  final at = <SeatLayerStandingKey, int>{};
  final together = <SeatLayerCheckoutLineItem>[];
  for (final item in items) {
    final key = seatLayerStandingKey(item);
    final first = key == null ? null : at[key];
    if (first == null) {
      if (key != null) at[key] = together.length;
      together.add(item);
    } else {
      final before = together[first];
      together[first] = _withQuantity(before, before.quantity + item.quantity);
    }
  }
  return together;
}

/// The labels of all [items] that are the same standing ticket as [item]; its
/// own alone for every other ticket.
List<String> seatLayerStandingLabels(
  SeatLayerCheckoutLineItem item,
  Iterable<SeatLayerCheckoutLineItem> items,
) {
  final key = seatLayerStandingKey(item);
  if (key == null) return <String>[item.label];
  final labels = <String>[
    for (final other in items)
      if (seatLayerStandingKey(other) == key) other.label,
  ];
  return labels.isEmpty ? <String>[item.label] : labels;
}

SeatLayerCheckoutLineItem _withQuantity(
  SeatLayerCheckoutLineItem item,
  int quantity,
) =>
    SeatLayerCheckoutLineItem(
      lineKey: item.lineKey,
      label: item.label,
      displayLabel: item.displayLabel,
      displayType: item.displayType,
      objectId: item.objectId,
      objectType: item.objectType,
      categoryKey: item.categoryKey,
      tierId: item.tierId,
      unitPrice: item.unitPrice,
      currency: item.currency,
      quantity: quantity,
      seatId: item.seatId,
      sectionLabel: item.sectionLabel,
      rowLabel: item.rowLabel,
      seatNumber: item.seatNumber,
      suite: item.suite,
      held: item.held,
      suiteId: item.suiteId,
    );
