// A tablet's 3D view with a seat as its target: the way back, the seat's name
// and the seats beside it, as on a phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const Size _tablet = Size(1024, 768);
const SeatLayerPickerStrings _words = SeatLayerPickerStrings();

/// Three seats of one row, with the scene at the middle one; without [seated]
/// it shows the whole venue.
Map<String, Object?> _scene({bool seated = true}) {
  final snapshot = snapshotWithTicketCount(3);
  final map = snapshot['map']! as Map<String, Object?>;
  final seats = ((snapshot['selection']! as Map<String, Object?>)['seats']!
          as List<Object?>)
      .cast<Map<String, Object?>>();
  map['buyerView'] = 'venue3d';
  map['categoryFilter'] = <Object?>[];
  if (seated) {
    map['view3dTargetSeatId'] = seats[1]['id'];
    map['view3dTargetSeat'] = seats[1];
    map['view3dPreviousSeatId'] = seats[0]['id'];
    map['view3dNextSeatId'] = seats[2]['id'];
    map['view3dFocusedSectionId'] = 'section-a';
  }
  return snapshot;
}

Future<FakePickerMap> _mount(
  WidgetTester tester, {
  bool seated = true,
  Size size = _tablet,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  SeatLayerPickerStrings strings = _words,
  SeatLayerPickerChromeOptions chrome = const SeatLayerPickerChromeOptions(),
  SeatLayer3DTouchNavigation? gestures,
}) async {
  final map = FakePickerMap(
    bundle: nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'venue-3d-controls-v1',
        'seat-view-v1',
      ],
      commands: const <String>[
        'picker.setViewportInsets',
        'picker.setBuyerView',
        'picker.setVenue3DNavigationMode',
        'picker.openSeatView',
        'picker.zoomIn',
        'picker.zoomOut',
        'picker.zoomToFit',
      ],
    ),
  );
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: SeatLayerPickerAdaptiveLayout(
          onCheckout: (_) async {},
          builders: SeatLayerPickerBuilders(
            map: (context, part) => const ColoredBox(
                color: Color(0xFF0E1422), child: SizedBox.expand()),
          ),
        ),
      ),
      options: SeatLayerPickerOptions(
        strings: strings,
        chrome: chrome,
        // The seats are in the cart: no card asks about one.
        confirmSelection: false,
        touchNavigation3D: gestures,
      ),
      theme: const SeatLayerPickerThemeData(fontFamily: 'Roboto'),
      platformBrightness: brightness,
    ),
  );
  map.emit(_scene(seated: seated));
  await pumpToRest(tester);
  return map;
}

final Finder _back = find.text(_words.backToVenue);
final Finder _next = find.byIcon(Icons.chevron_right_rounded);
final Finder _badge = find.byType(SeatLayerPickerTestModeIndicator);
final Finder _switch = find.byType(SeatLayerPickerViewModeButton);

void main() {
  testWidgets('a seat in 3D has its way back, its name and its neighbours',
      (tester) async {
    final map = await _mount(tester);

    expect(find.textContaining(_words.viewFromYourSeat), findsOneWidget);
    // One way back, not a second one in the column beside it.
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    await tester.tap(_next);
    await pumpToRest(tester);
    await tester.tap(_back);
    await pumpToRest(tester);
    expect(map.callsTo('picker.setBuyerView'), hasLength(2));
  });

  for (final direction in TextDirection.values) {
    for (final size in <Size>[_tablet, const Size(840, 600)]) {
      testWidgets(
          'nothing stands on anything else — ${direction.name}, '
          '${size.width.round()} wide', (tester) async {
        await _mount(tester, size: size, direction: direction);

        final caption =
            tester.getRect(find.textContaining(_words.viewFromYourSeat));
        final column = tester
            .getRect(find.byType(SeatLayerPickerMapControls))
            .inflate(1);
        final next = tester.getRect(_next);
        final back = tester.getRect(_back);
        final badge = tester.getRect(_badge);
        expect(badge.top, greaterThan(back.bottom));
        expect(column.overlaps(next), isFalse);
        expect(column.overlaps(caption), isFalse);
        // The page draws its small plan at the left of the foot, 104 high.
        if (direction == TextDirection.rtl) {
          expect(column.bottom, lessThanOrEqualTo(size.height - 12 - 104));
        }
      });
    }
  }

  testWidgets('the whole venue keeps its zoom row, and the badge its corner',
      (tester) async {
    final map = await _mount(tester, seated: false);

    expect(_back, findsNothing);
    expect(tester.getTopLeft(_badge).dy, lessThan(100));
    await tester.tap(find.byIcon(Icons.fit_screen_rounded));
    await pumpToRest(tester);
    expect(map.callsTo('picker.zoomToFit'), hasLength(1));
    expect(
      tester.getRect(_switch).bottom,
      lessThan(tester.getRect(find.byIcon(Icons.fit_screen_rounded)).top),
    );
  });

  testWidgets('the older gestures have one rotate and move pair',
      (tester) async {
    await _mount(tester, gestures: SeatLayer3DTouchNavigation.classic);

    expect(find.byType(SeatLayerPicker3DNavigationModeButton), findsOneWidget);
  });

  testWidgets('an app that switches it off has the pair in the column',
      (tester) async {
    await _mount(
      tester,
      chrome: const SeatLayerPickerChromeOptions(showVenue3DChrome: false),
      gestures: SeatLayer3DTouchNavigation.classic,
    );

    expect(_back, findsNothing);
    expect(find.byType(SeatLayerPicker3DNavigationModeButton), findsOneWidget);
  });

  group('pictures', () {
    final arabic = SeatLayerPickerStrings.forLocale(const Locale('ar'));
    for (final (name, brightness, rtl) in <(String, Brightness, bool)>[
      ('light', Brightness.light, false),
      ('dark_ar', Brightness.dark, true),
    ]) {
      testWidgets('wide_3d_seat_$name', tags: goldenTag, (tester) async {
        await _mount(
          tester,
          brightness: brightness,
          direction: rtl ? TextDirection.rtl : TextDirection.ltr,
          strings: rtl ? arabic : _words,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/wide_3d_seat_$name.png'),
        );
      });
    }
  }, skip: goldenSkip);
}
