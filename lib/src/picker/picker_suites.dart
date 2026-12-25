/// Whole suites: a section an event sells as one, all its seats to one buyer.
///
/// The page keeps the seats of a suite together and writes its words. The
/// picker draws those seats as one thing: one card, one cart line, one price.
library;

import 'package:flutter/foundation.dart' show immutable, internal, listEquals;

import '../json.dart';
import '../payloads.dart';
import 'picker_internal.dart';
import 'picker_models.dart';

/// Advertised by a page that sells whole suites and reports them in
/// [SeatLayerPickerSnapshot.suites].
const String seatLayerWholeSuitesCapability = 'whole-suites-v1';

/// One suite the buyer has chosen or holds, in the page's own words.
///
/// The words arrive in the buyer's language, ready to print.
@immutable
class SeatLayerPickerSuite {
  /// Creates a suite.
  const SeatLayerPickerSuite({
    required this.id,
    required this.name,
    required this.guests,
    this.guestsText = '',
    this.kindText = '',
    this.placeText,
    this.includedText,
    this.addText = '',
    this.removeText = '',
    this.price,
    this.currency = 'USD',
    this.labels = const <String>[],
    this.seatIds = const <String>[],
  });

  /// What [SeatSuite.id] and [SeatLayerCheckoutLineItem.suiteId] name.
  final String id;

  /// "Suite 4".
  final String name;

  /// How many guests it is for.
  final int guests;

  /// "12 guests".
  final String guestsText;

  /// What it is, in the place of a ticket type: "Whole suite".
  final String kindText;

  /// Where its seats are, "Rows A–B, seats 1–6"; null on a plan without rows.
  final String? placeText;

  /// What comes with it, "Private bar and parking"; null when the organizer
  /// wrote nothing.
  final String? includedText;

  /// The answer that takes it: "Add suite".
  final String addText;

  /// The answer that gives it back: "Remove suite".
  final String removeText;

  /// The price of the whole suite, in major currency units. Null when the page
  /// did not say; the unit prices of its lines are not a price to show.
  final double? price;

  /// The currency of [price].
  final String currency;

  /// The inventory labels of its seats.
  final List<String> labels;

  /// The renderer's ids of its seats.
  final List<String> seatIds;

  /// Decodes one entry of `snapshot.suites`; null without an id and a name.
  static SeatLayerPickerSuite? fromJson(Object? value) {
    final id = _words(value, 'id');
    final name = _words(value, 'name');
    if (id == null || name == null) return null;
    final labels = List<String>.unmodifiable(
      jListOf(jGet(value, 'labels'), (item) => jStr(item)),
    );
    return SeatLayerPickerSuite(
      id: id,
      name: name,
      guests: jInt(jGet(value, 'guests')) ?? labels.length,
      guestsText: _words(value, 'guestsText') ?? '',
      kindText: _words(value, 'kindText') ?? '',
      placeText: _words(value, 'placeText'),
      includedText: _words(value, 'includedText'),
      addText: _words(value, 'addText') ?? '',
      removeText: _words(value, 'removeText') ?? '',
      price: jDouble(jGet(value, 'price')),
      currency: jStr(jGet(value, 'currency')) ?? 'USD',
      labels: labels,
      seatIds: List<String>.unmodifiable(
        jListOf(jGet(value, 'seatIds'), (item) => jStr(item)),
      ),
    );
  }

  static String? _words(Object? value, String key) {
    final words = jStr(jGet(value, key))?.trim() ?? '';
    return words.isEmpty ? null : words;
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerPickerSuite &&
      other.id == id &&
      other.name == name &&
      other.guests == guests &&
      other.guestsText == guestsText &&
      other.kindText == kindText &&
      other.placeText == placeText &&
      other.includedText == includedText &&
      other.addText == addText &&
      other.removeText == removeText &&
      other.price == price &&
      other.currency == currency &&
      listEquals(other.labels, labels) &&
      listEquals(other.seatIds, seatIds);

  @override
  int get hashCode => Object.hash(id, name, guests, price, currency);
}

/// Whether two seats are one thing to the buyer: the same seat, two seats of
/// one suite, or two that are sold only together.
@internal
bool seatLayerSameTicket(SelectedSeat? a, SelectedSeat? b) {
  if (a == null || b == null) return false;
  final suite = a.suite;
  return a.label == b.label ||
      (suite != null && suite.id == b.suite?.id) ||
      (a.resale?.seatIds.contains(b.id) ?? false);
}

/// [seat] as it is in [selection], and after it the others there that are sold
/// only with it.
@internal
List<SelectedSeat> seatLayerSoldTogether(
  List<SelectedSeat> selection,
  SelectedSeat seat,
) {
  final now = pickerSeatNow(selection, seat);
  final ids = now.resale?.seatIds ?? const <String>[];
  return <SelectedSeat>[
    now,
    for (final one in selection)
      if (one.id != seat.id && ids.contains(one.id)) one,
  ];
}

/// What the picker prints for the suite a seat or a cart line names.
@internal
extension SeatLayerPickerSuiteState on SeatLayerPickerState {
  /// The suite [id] names, or null while the page has not described it yet.
  SeatLayerPickerSuite? suiteOf(String? id) {
    if (id == null) return null;
    for (final suite in suites) {
      if (suite.id == id) return suite;
    }
    return null;
  }

  /// The suite a seat names. Until the page has described it, only its name
  /// and its number of seats are known.
  SeatLayerPickerSuite? suiteBehind(SeatSuite? suite) => suite == null
      ? null
      : suiteOf(suite.id) ??
          SeatLayerPickerSuite(
            id: suite.id,
            name: suite.name,
            guests: suite.seats,
          );

  /// The suite [line] is one seat of, or null for a seat sold on its own.
  SeatLayerPickerSuite? suiteOfLine(SeatLayerCheckoutLineItem line) {
    final id = line.suiteId;
    if (id == null) return null;
    return suiteOf(id) ??
        suiteBehind(line.suite) ??
        SeatLayerPickerSuite(
          id: id,
          name: line.sectionLabel ?? line.buyerFacingLabel,
          guests: cartLines.where((other) => other.suiteId == id).length,
        );
  }
}

/// How many tickets of the order's limit [snapshot]'s cart takes: a suite is
/// one, whatever number of seats it has.
@internal
int seatLayerTicketsOfLimit(SeatLayerPickerSnapshot? snapshot) {
  if (snapshot == null) return 0;
  final suites = <String>{};
  var suiteSeats = 0;
  for (final line in snapshot.cartLines) {
    final id = line.suiteId;
    if (id == null) continue;
    suites.add(id);
    suiteSeats += line.quantity;
  }
  return snapshot.ticketCount - suiteSeats + suites.length;
}
