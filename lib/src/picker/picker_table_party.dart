/// The guests of a table that is sold as one to a party of any size it has
/// room for. Not exported.
library;

import 'dart:math' as math;

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_models.dart';
import 'picker_suites.dart';
import 'seat_layer_picker_controller.dart';

/// The capability of a map page that takes another number of guests for a
/// table.
const String seatLayerTableQuantityCapability = 'table-quantity-v1';

/// Whether [seat] is a table for a party of any size it has room for.
bool pickerIsPartyTable(SelectedSeat? seat) =>
    seat != null &&
    seat.objectType == ObjectType.table &&
    seat.suite == null &&
    seat.bookingMode?.trim() == 'variable';

/// Whether [seat] is a table that is sold as one, whatever its party.
bool pickerIsWholeTable(SelectedSeat? seat) =>
    seat != null &&
    seat.objectType == ObjectType.table &&
    seat.suite == null &&
    (seat.bookingMode?.trim() ?? '').isNotEmpty;

/// The fewest and the most guests a table may have beside the rest of the
/// order, and how many it has room for.
typedef PickerPartyRange = ({int least, int most, int chairs});

/// The guests [seat] may have, beside the rest of the order in [snapshot].
///
/// Those it is counted for already make room for themselves. A table whose
/// fewest guests are more than the order still takes keeps that number: the
/// page then says why it can't be had.
PickerPartyRange pickerPartyRange(
  SeatLayerPickerSnapshot? snapshot,
  SelectedSeat seat,
) {
  final least = _count(seat.minOccupancy) ?? 1;
  final chairs = math.max(
    least,
    _count(seat.maxOccupancy) ?? _count(seat.capacity) ?? least,
  );
  if (snapshot == null) return (least: least, most: chairs, chairs: chairs);
  final own = snapshot.cartLines
      .where((line) => line.label == seat.label)
      .fold<int>(0, (sum, line) => sum + line.quantity);
  final others = math.max(0, seatLayerTicketsOfLimit(snapshot) - own);
  return (
    least: least,
    most: math.max(least, math.min(chairs, snapshot.maxSelection - others)),
    chairs: chairs,
  );
}

int? _count(int? value) => value == null || value < 1 ? null : value;

/// Asking a table's guests.
extension PickerTableParty on SeatLayerPickerController {
  /// Whether the buyer says how many come to [seat], and the page can be told.
  bool asksForParty(SelectedSeat? seat) {
    if (!pickerIsPartyTable(seat)) return false;
    final bundle = mapController.bundleInfo;
    return (bundle?.supportsCapability(seatLayerTableQuantityCapability) ??
            false) &&
        (bundle?.supportsCommand('picker.setTableQuantity') ?? false);
  }

  /// The guests to choose between at [seat], or null where there is nothing to
  /// choose: it is no such table, or only one number fits it.
  ///
  /// The table itself decides, not what the rest of the order leaves of it: at
  /// the order's limit its fewest guests are asked for all the same.
  PickerPartyRange? partyOf(SelectedSeat? seat) {
    if (seat == null || !asksForParty(seat)) return null;
    final range = pickerPartyRange(value.snapshot, seat);
    return range.least < range.chairs ? range : null;
  }
}
