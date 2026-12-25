import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/golden_comparator.dart';

/// A grey 40 by 30 picture with its first [count] pixels lighter by [step].
Future<Uint8List> _picture(
    {int count = 0, int step = 0, int width = 40}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xff808080), BlendMode.src);
  final paint = Paint()
    ..isAntiAlias = false
    ..color = Color.fromARGB(255, 128 + step, 128, 128);
  for (var i = 0; i < count; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % width).toDouble(), (i ~/ width).toDouble(), 1, 1),
      paint,
    );
  }
  final image = await recorder.endRecording().toImage(width, 30);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

void main() {
  testWidgets('a golden allows what two Macs draw differently, and no more',
      (tester) async {
    await tester.runAsync(() async {
      final recorded = await _picture();
      Future<bool> same(Uint8List drawn) =>
          GoldenComparator.sameToTheEye(drawn, recorded);

      expect(await same(await _picture()), isTrue);
      expect(await same(await _picture(count: 42, step: 8)), isTrue);
      // A line of one pixel moved, or a surface took a slightly other colour.
      expect(await same(await _picture(count: 40, step: 40)), isFalse);
      expect(await same(await _picture(count: 1200, step: 1)), isFalse);
      expect(await same(await _picture(width: 41)), isFalse);
    });
  });

  test('every test of this package compares its goldens with it', () {
    expect(goldenFileComparator, isA<GoldenComparator>());
  });
}
