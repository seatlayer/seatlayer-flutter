// The light on the map covers every seat the card asks about: one circle over
// all of them, which moves with the pressed seat and grows with their number.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_selection_focus.dart';
import 'package:seatlayer/src/picker/picker_spotlight_glass.dart';
import 'package:seatlayer/src/picker/picker_spotlight_reach.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const double _clear = SeatLayerSizeTokens.confirmScrimClearRadius;
const double _feather = SeatLayerSizeTokens.confirmScrimFeatherRadius;

/// [seats] of one row 30 points apart, the first of them pressed at (195, 300)
/// and asked about together with the others, or sold only with them.
Map<String, Object?> _asked(
  List<int> seats, {
  int revision = 1,
  bool resale = false,
  Set<int> unseen = const <int>{},
}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    sections: pickerSections(),
    seatViewThumb: null,
  );
  final ids = <String>[for (final number in seats) 's$number'];
  return <String, Object?>{
    ...snapshot,
    'selection': <String, Object?>{
      ...snapshot['selection']! as Map<String, Object?>,
      'seats': <Object?>[
        for (final number in seats)
          <String, Object?>{
            'id': 's$number',
            'label': 'D-$number',
            'seatNumber': '$number',
            'rowLabel': 'D',
            'categoryKey': 'standard',
            'price': 60.0,
            'currency': 'EUR',
            'objectType': 'seat',
            'status': 'free',
            if (!unseen.contains(number))
              'screenPoint': <String, Object?>{
                'x': 195 + 30 * (number - seats.first),
                'y': 300,
              },
            if (resale) 'resale': <String, Object?>{'seatIds': ids},
          },
      ],
      if (!resale)
        'together': <String, Object?>{
          'seatId': ids.first,
          'seatIds': ids,
          'most': 6,
        },
    },
  };
}

FakePickerMap _map() => FakePickerMap(
      bundle: nativeChromeBundle(
        capabilities: const <String>[
          'native-chrome-contract-v1',
          'viewport-insets-v1',
          seatLayerSeatsTogetherCapability,
          seatLayerSeatFocusPointCapability,
        ],
        commands: const <String>[
          'picker.setThemeMode',
          'picker.setViewportInsets',
          seatLayerSelectionFocusCommand,
        ],
      ),
      // The test alone says what is chosen.
      handler: (_, __) async => null,
    );

/// The phone's picker with the card up over [seats].
Future<FakePickerMap> _cardUp(
  WidgetTester tester,
  Map<String, Object?> seats, {
  bool still = false,
}) async {
  final map = _map();
  addTearDown(map.dispose);
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  if (still) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
  }
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
      controller: picker,
    ),
  );
  map.emit(seats);
  await pumpToRest(tester);
  await pumpToRest(tester);
  return map;
}

PickerSpotlightHole _hole(WidgetTester tester) =>
    tester.widget<PickerSpotlightHole>(find.byType(PickerSpotlightHole));

void main() {
  group('pickerSpotlightReach', () {
    const pressed = Offset(100, 200);

    test('is nothing for one seat, and without the points to measure', () {
      for (final (at, asked) in <(Offset?, List<Offset?>)>[
        (pressed, <Offset?>[pressed]),
        (pressed, const <Offset?>[]),
        (pressed, <Offset?>[pressed, null, null]),
        (null, <Offset?>[null, const Offset(130, 200)]),
        (null, <Offset?>[const Offset(100, 200), const Offset(130, 200)]),
      ]) {
        expect(
          pickerSpotlightReach(pressed: at, asked: asked),
          pickerSpotlightOneSeat,
          reason: '$at $asked',
        );
      }
    });

    test('goes to the middle of a row, and out to its ends', () {
      expect(
        pickerSpotlightReach(
          pressed: pressed,
          asked: const <Offset>[pressed, Offset(130, 200), Offset(160, 200)],
        ),
        (offset: const Offset(30, 0), spread: 30.0),
      );
      // Pressed in the middle of them.
      expect(
        pickerSpotlightReach(
          pressed: pressed,
          asked: const <Offset>[pressed, Offset(70, 200), Offset(130, 200)],
        ),
        (offset: Offset.zero, spread: 30.0),
      );
    });

    test('measures a bent row by its box, to the seat farthest away', () {
      const asked = <Offset>[pressed, Offset(140, 170), Offset(180, 200)];
      final (:offset, :spread) =
          pickerSpotlightReach(pressed: pressed, asked: asked);
      expect(offset, const Offset(40, -15));
      expect(spread, closeTo(math.sqrt(40 * 40 + 15 * 15), 1e-9));
    });

    test('leaves out a seat without a point', () {
      expect(
        pickerSpotlightReach(
          pressed: pressed,
          asked: const <Offset?>[pressed, null, Offset(120, 200)],
        ),
        (offset: const Offset(10, 0), spread: 10.0),
      );
    });
  });

  testWidgets('one seat has the circle it always had', (tester) async {
    await _cardUp(tester, _asked(<int>[3]));
    expect(_hole(tester).at, const Offset(195, 300));
    expect(_hole(tester).spread, 0);
  });

  testWidgets('the light goes over all the seats, and moves with the pressed',
      (tester) async {
    final map = await _cardUp(tester, _asked(<int>[3]));

    map.emit(_asked(<int>[3, 4, 5], revision: 2));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // On its way: smoothly, not at once.
    expect(_hole(tester).spread, inExclusiveRange(0, 30));
    expect(_hole(tester).at.dx, inExclusiveRange(195, 225));
    await pumpToRest(tester);
    expect(_hole(tester).at, const Offset(225, 300));
    expect(_hole(tester).spread, 30);

    // The page pans: only the pressed seat's place is told.
    map.emitEvent(
      seatLayerFocusPointEvent,
      <String, Object?>{'seatId': 's3', 'x': 180, 'y': 240},
    );
    await tester.pump();
    await tester.pump();
    expect(_hole(tester).at, const Offset(210, 240));
    expect(_hole(tester).spread, 30);

    map.emit(_asked(<int>[3], revision: 3));
    await pumpToRest(tester);
    expect(_hole(tester).at, const Offset(180, 240));
    expect(_hole(tester).spread, 0);
  });

  testWidgets('with reduced motion the light is there at once', (tester) async {
    final map = await _cardUp(tester, _asked(<int>[3]), still: true);
    map.emit(_asked(<int>[3, 4, 5], revision: 2));
    await tester.pump();
    await tester.pump();
    expect(_hole(tester).at, const Offset(225, 300));
    expect(_hole(tester).spread, 30);
  });

  testWidgets('seats that one holder sells together are all in the light',
      (tester) async {
    await _cardUp(tester, _asked(<int>[3, 4], resale: true));
    expect(_hole(tester).at, const Offset(210, 300));
    expect(_hole(tester).spread, 15);
  });

  testWidgets('without the points the light stays on the pressed seat',
      (tester) async {
    await _cardUp(tester, _asked(<int>[3, 4, 5], unseen: <int>{4, 5}));
    expect(_hole(tester).at, const Offset(195, 300));
    expect(_hole(tester).spread, 0);
  });

  testWidgets('the veil and the blur are clear to the wider circle',
      (tester) async {
    const spread = 60.0;
    const pressed = Offset(150, 200);
    const side = 400;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 400);
    addTearDown(tester.view.reset);
    final picture = GlobalKey();

    /// The red of every pixel along the row of the circle's centre.
    Future<List<int>> row(Widget glass) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: picture,
            child: Stack(
              children: <Widget>[
                const Positioned.fill(child: CustomPaint(painter: _Stripes())),
                Positioned.fill(child: glass),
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
      return <int>[
        for (var x = 0; x < side; x++)
          pixels.getUint8((pressed.dy.toInt() * side + x) * 4),
      ];
    }

    const reach = (offset: Offset(50, 0), spread: spread);
    for (final glass in const <Widget>[
      PickerSpotlightBlur(at: pressed, reach: reach),
      PickerSpotlightGlass(at: pressed, reach: reach),
    ]) {
      final reds = await row(glass);
      final centre = pressed.dx + 50;
      for (var x = 0; x < side; x++) {
        final away = (x + .5 - centre).abs();
        // The stripes are as they were inside the circle, and nowhere outside
        // the feather, which is as wide as one seat's.
        final untouched = reds[x] == (x.isEven ? 0 : 255);
        if (away < _clear + spread - 1) {
          expect(untouched, isTrue, reason: '$glass at $x');
        } else if (away > _feather + spread + 1 && x.isOdd) {
          expect(untouched, isFalse, reason: '$glass at $x');
        }
      }
    }
  });
}

/// Upright stripes one point wide: any blur or veil changes the white ones.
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
