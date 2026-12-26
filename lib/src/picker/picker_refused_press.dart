/// Why a press on the map is given back. Not exported.
library;

import '../payloads.dart';
import 'picker_models.dart';
import 'picker_places_card.dart' show pickerOrderLimitWords;
import 'picker_sales_closed.dart';
import 'picker_standing_amounts.dart';
import 'picker_strings.dart';
import 'picker_waiting_line.dart';

/// What stands in the way of a press on a seat, a table or a standing area.
enum PickerRefusedPress {
  /// Sales are closed.
  salesClosed,

  /// The standing area has nothing free, or less than it is sold for.
  soldOut,

  /// The app has the hold: standing places could only join it.
  inCheckout,

  /// The order has no room for what the standing area is sold for.
  orderLimit;

  /// What the buyer is told.
  String words(SeatLayerPickerState state, SeatLayerPickerStrings strings) =>
      switch (this) {
        salesClosed => PickerSalesClosedWords.of(state, strings).toast,
        soldOut => strings.soldOutTitle,
        inCheckout => strings.holdInCheckoutTitle,
        orderLimit => pickerOrderLimitWords(
            state.snapshot?.maxSelection ?? 10,
            strings,
          ),
      };
}

/// Why nothing of [area] can be had now, or null where something can.
PickerRefusedPress? pickerAreaRefusal(GAArea area, SeatLayerPickerState state) {
  if (state.saysSalesClosed) return PickerRefusedPress.salesClosed;
  final snapshot = state.snapshot;
  final live = seatLayerLiveStandingArea(area, snapshot);
  if (seatLayerStandingAmounts(live, snapshot, inOrder: false) == null) {
    return PickerRefusedPress.soldOut;
  }
  if (!state.canMutateInventory) return PickerRefusedPress.inCheckout;
  return seatLayerStandingAmounts(live, snapshot) == null
      ? PickerRefusedPress.orderLimit
      : null;
}
