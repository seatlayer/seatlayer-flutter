// The blur behind the seat card stays on the map. A seat near the map's edge
// has rings of blur that reach past it, over the prices beside the map.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_spotlight_glass.dart';

/// Upright stripes one point wide: any blur turns them grey.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    for (var x = 0.0; x < size.width; x += 2) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 1, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes oldDelegate) => false;
}

void main() {
  testWidgets('no blur beside the map, for a seat at its edge', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(300, 300);
    addTearDown(tester.view.reset);
    final picture = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: picture,
          child: const Stack(
            children: <Widget>[
              Positioned.fill(child: CustomPaint(painter: _Stripes())),
              // The map, under a row 80 tall.
              Positioned(
                left: 0,
                right: 0,
                top: 80,
                bottom: 0,
                child: PickerSpotlightBlur(at: Offset(150, 10)),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final boundary =
        picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    }))!;
    int greys(int top, int bottom) {
      var count = 0;
      for (var y = top; y < bottom; y++) {
        for (var x = 0; x < 300; x++) {
          final red = pixels.getUint8((y * 300 + x) * 4);
          if (red != 0 && red != 255) count++;
        }
      }
      return count;
    }

    expect(greys(0, 80), 0);
    // The map itself is blurred away from the seat.
    expect(greys(200, 300), greaterThan(20000));
  });
}
