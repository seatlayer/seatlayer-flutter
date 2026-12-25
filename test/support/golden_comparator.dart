import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Compares goldens as [LocalFileComparator] does, but for what two Macs draw
/// differently.
///
/// The same widget drawn on macOS 15 and on macOS 26 differs in up to 42 pixels
/// of a picture, each by at most 8 of 255: the edge of a rounded corner, never
/// a thing one can see. A real change is far above both limits.
class GoldenComparator extends LocalFileComparator {
  /// Compares the goldens beside [testFile].
  GoldenComparator(super.testFile);

  /// The most pixels that may differ.
  static const int maxPixels = 100;

  /// The most any channel of such a pixel may differ, of 255.
  static const int maxStep = 10;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final recorded = Uint8List.fromList(await getGoldenBytes(golden));
    if (await sameToTheEye(imageBytes, recorded)) return true;
    return super.compare(imageBytes, golden);
  }

  /// Whether two PNG files show the same within [maxPixels] and [maxStep].
  static Future<bool> sameToTheEye(Uint8List a, Uint8List b) async {
    final one = await _pixels(a);
    final other = await _pixels(b);
    if (one.width != other.width || one.height != other.height) return false;
    var differ = 0;
    for (var pixel = 0; pixel < one.bytes.length; pixel += 4) {
      var step = 0;
      for (var channel = pixel; channel < pixel + 4; channel++) {
        final by = (one.bytes[channel] - other.bytes[channel]).abs();
        if (by > step) step = by;
      }
      if (step > maxStep) return false;
      if (step > 0 && ++differ > maxPixels) return false;
    }
    return true;
  }

  static Future<({int width, int height, Uint8List bytes})> _pixels(
    Uint8List png,
  ) async {
    final codec = await ui.instantiateImageCodec(png);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData();
    final pixels = (
      width: image.width,
      height: image.height,
      bytes: data!.buffer.asUint8List(),
    );
    image.dispose();
    codec.dispose();
    return pixels;
  }
}
