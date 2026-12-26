import 'dart:async';

import 'package:meta/meta.dart';

import '../seat_layer_error.dart';
import 'picker_models.dart';
import 'picker_seat_lift.dart';
import 'seat_layer_picker_controller.dart';

/// The page brings a seat of the 3D view out over the card that covers it.
const String _capability = 'seat-over-card-3d-v1';

/// A seat of the 3D view and the card that asks about it.
extension SeatLayerPickerSeatOverCard3D on SeatLayerPickerController {
  /// Whether the 3D view brings a seat out over a card; see [seatOverCard3D].
  bool get supportsSeatOverCard3D =>
      supportsSeatFraming &&
      mapController.bundleInfo?.supportsCapability(_capability) == true;

  /// Tells the 3D view that a card about [seatId] covers its lowest [covered]
  /// px; for a card of your own.
  ///
  /// A seat the buyer pressed there comes out over the card, and a seat in
  /// sight stays where it is. Call it once the card has its height, and again
  /// when the height changes: the view goes to a seat once for its press.
  /// Nothing happens without [supportsSeatOverCard3D].
  Future<void> seatOverCard3D(String seatId, {required double covered}) async {
    if (!supportsSeatOverCard3D) return;
    try {
      await runPickerMutation(
        seatLayerFrameSeatCommand,
        <String, Object?>{'seatId': seatId, 'covered': covered},
        SeatLayerPickerBusyAction.none,
      );
    } on SeatLayerError catch (error) {
      // A view that stays where it is takes nothing from the buyer.
      if (identical(value.error, error)) value = value.withoutError();
    }
  }
}

/// Tells the 3D view how much of it the seat's card covers, once map and card
/// hold still and again when the card's height changes.
@internal
class PickerSeatOver3D {
  /// Sends with [send].
  PickerSeatOver3D(this.send);

  /// See [SeatLayerPickerSeatOverCard3D.seatOverCard3D].
  final Future<void> Function(String seatId, double covered) send;

  static const Duration _settled = Duration(milliseconds: 50);

  (String, double, double)? _said;
  Timer? _timer;

  /// The card asks about [seatId] and covers the lowest [covered] px of a map
  /// [mapHeight] tall. Null once it is gone.
  void sync({
    required String? seatId,
    required double mapHeight,
    required double covered,
  }) {
    if (seatId == null) return forget();
    final saying = (seatId, mapHeight, covered);
    if (!(covered > 0) || saying == _said) return;
    _said = saying;
    _timer?.cancel();
    _timer = Timer(_settled, () => unawaited(send(seatId, covered)));
  }

  /// The card is gone, or the picker.
  void forget() {
    _timer?.cancel();
    _said = null;
  }
}
