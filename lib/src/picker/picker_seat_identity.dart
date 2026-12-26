/// What a seat, a table or a whole suite is called on the seat card, in the
/// 3D caption and in the cart. Not exported.
library;

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_strings.dart';
import 'picker_suites.dart';

/// What the chart calls [seat]'s row, where it called it anything, else the
/// buyer's word for a row.
String pickerRowWord(SelectedSeat seat, SeatLayerPickerStrings strings) =>
    seat.displayType?.trim().isNotEmpty ?? false
        ? seat.displayType!.trim()
        : seat.rowType?.trim().isNotEmpty ?? false
            ? seat.rowType!.trim()
            : strings.rowWord;

/// The buyer's word for [seat]: a place in a booth, else a seat.
String pickerSeatWord(SelectedSeat seat, SeatLayerPickerStrings strings) =>
    seat.objectType == ObjectType.booth ? strings.placeWord : strings.seatWord;

/// How many guests [seat] is paid for: a table booked as one has its price for
/// each of them, and everything else is one ticket.
int pickerGuestsOf(SelectedSeat seat) {
  final mode = seat.bookingMode?.trim() ?? '';
  if (seat.objectType != ObjectType.table || mode.isEmpty) return 1;
  final guests = seat.quantity ??
      (mode == 'variable' ? seat.minOccupancy : seat.capacity) ??
      1;
  return guests < 1 ? 1 : guests;
}

/// "Table 5" for a table named "5", and for one whose own [name] starts with
/// the word already.
String pickerTableName(String name, SeatLayerPickerStrings strings) {
  final word = strings.tableWord;
  return name.toLowerCase().startsWith('${word.toLowerCase()} ')
      ? name
      : '$word $name';
}

/// The cells a table booked as one names itself with, after the section:
/// its party size and its name, "Guests 4 · Table T2", or null for anything
/// else. A party table gives its range ("Guests 2–6"); in the cart
/// ([inCart]), the party it carries ("Guests 3"). Before the buyer chooses,
/// the runtime sends the least as the count, so only a line in the cart
/// names one.
///
/// The runtime sends such a table with its name as the row and no seat
/// number, so the row-and-seat cells would print the name twice. The name is
/// drawn with or without a section.
List<(String, String)>? pickerTableIdentity(
  SelectedSeat seat,
  SeatLayerPickerStrings strings, {
  bool inCart = false,
}) {
  final mode = seat.bookingMode?.trim() ?? '';
  if (seat.objectType != ObjectType.table || mode.isEmpty) return null;
  final min = seat.minOccupancy;
  final max = seat.maxOccupancy;
  final party = seat.quantity;
  final chosen = inCart &&
      party != null &&
      party > 0 &&
      (min == null || party >= min) &&
      (max == null || party <= max);
  final guests = mode == 'variable' && chosen
      ? '$party'
      : mode == 'variable' && min != null && max != null
          ? (min == max ? '$min' : '$min–$max')
          : seat.capacity?.toString();
  final name = <String?>[seat.rowLabel, seat.displayLabel]
          .map((value) => value?.trim() ?? '')
          .where((value) => value.isNotEmpty)
          .firstOrNull ??
      seat.buyerFacingLabel;
  return <(String, String)>[
    if (guests != null) (strings.guestsWord, guests),
    (strings.tableWord, name),
  ];
}

/// The cells of something booked as one, after its section: a whole suite's
/// guests, or a table's own cells. Null for a seat.
List<(String, String)>? pickerWholeIdentity(
  SelectedSeat seat,
  SeatLayerPickerSuite? suite,
  SeatLayerPickerStrings strings, {
  bool inCart = false,
}) =>
    suite == null
        ? pickerTableIdentity(seat, strings, inCart: inCart)
        : <(String, String)>[(strings.guestsWord, '${suite.guests}')];

/// What the band under the identity says: the ticket type, or what a suite is.
/// A suite the page has not described yet has only its category.
String? pickerBandName(SeatLayerPickerSuite? suite, String? categoryLabel) =>
    suite == null || suite.kindText.isEmpty ? categoryLabel : suite.kindText;

/// The seat card's primary answer, in the page's own words for a whole suite.
/// A booth, a table or a standing area is not a seat, and the button must not
/// call it one.
String pickerConfirmLabel(
  SelectedSeat seat,
  SeatLayerPickerSuite? suite,
  SeatLayerPickerStrings strings, {
  bool removing = false,
}) {
  final words = removing ? suite?.removeText : suite?.addText;
  if (words != null && words.isNotEmpty) return words;
  if (removing) return strings.removeSeat;
  final isSeat = seat.objectType == null || seat.objectType == ObjectType.seat;
  return isSeat && suite == null ? strings.addSeat : strings.select;
}
