/// What the seat card says: the seat's name and where it is, and the numbers
/// of several seats. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_internal.dart';
import 'picker_seat_identity.dart';
import 'picker_strings.dart';
import 'picker_suites.dart';
import 'seat_layer_picker_scope.dart';

/// Joins the facts of one place: "Stalls D · Standard".
const String pickerFactSeparator = ' · ';

/// How many lines of a host's own words the card draws, and how many letters
/// of each.
const int _ownLines = 2;
const int _ownLetters = 160;

/// Where a seat's number stands in a count: 7 for "7", 3 for "C"; null for one
/// that counts nothing.
int? _rank(String number) {
  if (RegExp(r'^\d+$').hasMatch(number)) return int.tryParse(number);
  return RegExp(r'^[A-Za-z]$').hasMatch(number)
      ? number.toUpperCase().codeUnitAt(0)
      : null;
}

/// "3", "3 and 4", "3 to 5", and "1, 3, and 5" where the row counts in twos.
String pickerSeatNumbers(List<String> numbers, SeatLayerPickerStrings strings) {
  final ranks = <int?>[for (final number in numbers) _rank(number)];
  final counts = !ranks.contains(null);
  final sorted = List<String>.of(numbers);
  if (counts) sorted.sort((a, b) => _rank(a)!.compareTo(_rank(b)!));
  if (sorted.length < 2) return sorted.firstOrNull ?? '';
  if (sorted.length == 2) return strings.listPair(sorted[0], sorted[1]);
  final order = <int>[
    if (counts)
      for (final number in sorted) _rank(number)!,
  ];
  final unbroken = counts &&
      <int>[for (var i = 1; i < order.length; i++) order[i] - order[i - 1]]
          .every((step) => step == 1);
  if (unbroken) return strings.seatRange(sorted.first, sorted.last);
  var list = sorted.first;
  for (final number in sorted.sublist(1, sorted.length - 1)) {
    list = strings.listMiddle(list, number);
  }
  return strings.listLast(list, sorted.last);
}

/// What a seat card is about, in two lines and in one sentence.
typedef PickerSeatCardNames = ({
  /// Where it is: "Stalls D · Standard". May be empty.
  String place,

  /// What it is: "Row D, seats 3 to 5".
  String title,
});

/// The names on the card about [seats], the first of which was pressed.
///
/// [category] is the category's name, or null where the card leaves it out. A
/// seat that is [inCart] has its ticket type, where there was one to choose.
PickerSeatCardNames pickerSeatCardNames(
  BuildContext context,
  List<SelectedSeat> seats, {
  SeatLayerPickerSuite? suite,
  String? category,
  bool inCart = false,
}) {
  final strings = SeatLayerPickerScope.stringsOf(context);
  final seat = seats.first;
  final kind = category?.trim() ?? '';
  if (suite != null) {
    final name = suite.name.trim();
    return (
      place: <String>[
        if (kind.isNotEmpty) kind,
        if (suite.guestsText.isNotEmpty)
          suite.guestsText
        else
          '${strings.guestsWord} ${suite.guests}',
      ].join(pickerFactSeparator),
      title: name.isEmpty ? seat.buyerFacingLabel : name,
    );
  }
  final section = seat.sectionLabel?.trim() ?? '';
  final facts = <String>[
    if (section.isNotEmpty) section,
    if (kind.isNotEmpty && !_sameName(kind, section)) kind,
    if (inCart && (seat.tiers?.length ?? 0) > 1)
      for (final tier in seat.tiers!)
        if (tier.id == seat.tierId && tier.name.trim().isNotEmpty)
          tier.name.trim(),
  ];
  if (pickerTableIdentity(seat, strings, inCart: inCart) case final table?) {
    final (word, name) = table.last;
    return (
      place: <String>[
        ...facts,
        for (final (word, value) in table.take(table.length - 1))
          '$word $value',
      ].join(pickerFactSeparator),
      title: '$word $name',
    );
  }
  return (
    place: facts.join(pickerFactSeparator),
    title: _seatTitle(context, seats, strings),
  );
}

bool _sameName(String a, String b) =>
    a.trim().toLowerCase() == b.trim().toLowerCase();

String _seatTitle(
  BuildContext context,
  List<SelectedSeat> seats,
  SeatLayerPickerStrings strings,
) {
  final seat = seats.first;
  final number = seat.seatNumber?.trim() ?? '';
  if (seat.objectType == ObjectType.booth || number.isEmpty) {
    return seat.displayLabel ?? seat.rowLabel ?? seat.label;
  }
  final row = pickerRowLabel(
    seat.rowLabel,
    seat.sectionLabel,
    sectionCode: pickerSectionCode(
      SeatLayerPickerScope.stateOf(context),
      seat.sectionLabel,
    ),
  );
  final several = seats.length > 1;
  final numbers = several
      ? pickerSeatNumbers(
          <String>[
            for (final one in seats)
              if (one.seatNumber?.trim() case final number?
                  when number.isNotEmpty)
                number
              else
                one.buyerFacingLabel,
          ],
          strings,
        )
      : number;
  if (row.isEmpty) {
    return several ? strings.seatsAlone(numbers) : strings.seatAlone(numbers);
  }
  // The sentence has the word for a row in it. A box, a bench or a chart's own
  // word stands in its place.
  final word = pickerRowWord(seat, strings);
  final sentence =
      several ? strings.rowSeats(row, numbers) : strings.rowSeat(row, numbers);
  if (_sameName(word, strings.rowWord) ||
      sentence.toLowerCase().contains(word.toLowerCase())) {
    return sentence;
  }
  final place = '$word $row';
  return several
      ? strings.placeSeats(place, numbers)
      : strings.placeSeat(place, numbers);
}

/// A host's own [said] for the card: two lines at most, cut where they are
/// longer than the card has room for.
List<String> pickerOwnWords(List<String>? said) => <String>[
      for (final line in said ?? const <String>[])
        if (line.trim().isNotEmpty) _cut(line.trim()),
    ].take(_ownLines).toList();

String _cut(String line) {
  final letters = line.characters;
  return letters.length <= _ownLetters
      ? line
      : '${letters.take(_ownLetters - 1).toString().trimRight()}…';
}
