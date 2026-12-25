/// The view from a seat as a still picture, drawn by the open 3D venue.
library;

import 'dart:typed_data';

import '../json.dart';
import 'seat_layer_picker_controller.dart';

/// Asking the 3D venue what a seat sees, without going there.
extension SeatLayerPickerSeatStill on SeatLayerPickerController {
  /// Whether the page can draw one. A page without the capability cannot, and
  /// [seatStill] answers null for it.
  bool get supportsSeatStill =>
      mapController.bundleInfo?.supportsCapability('seat-still-3d-v1') == true;

  /// The view from the seat [seatId] as a 16:9 JPEG, up to [width] pixels
  /// wide.
  ///
  /// For a card of your own over the 3D venue. Null on the map, where the event
  /// shows no views from its seats, and where nothing can be drawn. It can take
  /// up to three seconds, while the camera flies back from another seat. The
  /// camera does not move, and neither the selection nor the hold changes.
  ///
  /// [width] is between 160 and 960; 720 without it.
  Future<Uint8List?> seatStill(String seatId, {int? width}) async {
    if (!supportsSeatStill) return null;
    try {
      // Not one of the serialized commands: no tap has to wait for a picture.
      final answer = await mapController.runBridgeCommand(
        'picker.seatStill',
        <String, Object?>{'seatId': seatId, if (width != null) 'width': width},
      );
      final image = jStr(jGet(answer, 'image'));
      if (image == null || !image.startsWith('data:image/')) return null;
      final bytes = UriData.parse(image).contentAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      // A card without its picture is still a card: no picture, no error.
      return null;
    }
  }
}
