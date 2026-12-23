// On a phone the levels of a building are one small button in the map's lower
// corner. It names the level the map shows and opens the list of them; the wide
// strip across the map's top is there where the app asks for it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_level_button.dart';
import 'package:seatlayer/src/picker/picker_map_controls.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/picker_styles.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_theme.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

final Finder _button = find.byType(SeatLayerPickerFloorSelector);
final Finder _press =
    find.descendant(of: _button, matching: find.byType(InkWell));

Future<FakePickerMap> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  String activeFloorId = 'stalls',
  String floorMode = 'single',
  bool stacks = true,
  bool withSelection = false,
  double text = 1,
  TextDirection direction = TextDirection.ltr,
  SeatLayerPickerChromeOptions chrome = const SeatLayerPickerChromeOptions(),
  SeatLayerPickerThemeData? theme,
  String circle = 'Dress circle',
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final map = FakePickerMap(
    bundle: nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (stacks) 'floor-stack-v1',
      ],
      commands: const <String>['picker.setBlockedRegions', 'picker.setFloor'],
    ),
  );
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: SeatLayerPickerAdaptiveLayout(
          key: UniqueKey(),
          onCheckout: (_) async {},
        ),
      ),
      options: SeatLayerPickerOptions(chrome: chrome),
      theme: theme,
    ),
  );
  final snapshot = pickerSnapshot(withSelection: withSelection);
  (snapshot['map']! as Map<String, Object?>)
    ..['floors'] = <Object?>[
      <String, Object?>{'id': 'stalls', 'name': 'Stalls'},
      <String, Object?>{'id': 'circle', 'name': circle},
    ]
    ..['activeFloorId'] = activeFloorId
    ..['floorMode'] = floorMode;
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}

String _spoken(WidgetTester tester) =>
    tester.getSemantics(_press).label.replaceAll('\n', ' ');

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
        'stands in the lower start corner, in line with the buttons, '
        '${direction.name}', (tester) async {
      await _pump(tester, direction: direction);
      final button = tester.getRect(_press);
      final venue =
          tester.getRect(find.byType(SeatLayerPickerShowWholeVenueButton));
      expect(button.center.dy, moreOrLessEquals(venue.center.dy, epsilon: .5));
      final start =
          direction == TextDirection.ltr ? button.left : 390 - button.right;
      expect(start, moreOrLessEquals(12, epsilon: .5));
      expect(button.overlaps(venue), isFalse);
      expect(button.width, lessThan(390 / 2));
    });
  }

  testWidgets('names the level the map shows', (tester) async {
    await _pump(tester);
    expect(find.descendant(of: _button, matching: find.text('Stalls')),
        findsOneWidget);
    expect(_spoken(tester), 'Floor, Stalls');
    await _pump(tester, floorMode: 'all');
    expect(find.descendant(of: _button, matching: find.text('All levels')),
        findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('opens the list over itself, and one press is one command',
      (tester) async {
    final map = await _pump(tester);
    final button = tester.getRect(_press);
    await tester.tap(_press);
    await pumpToRest(tester);
    final rows = find.byType(PopupMenuItem<String>);
    expect(rows, findsNWidgets(3));
    expect(
      find.descendant(of: rows, matching: find.text('All levels')),
      findsOneWidget,
    );
    for (final row in rows.evaluate()) {
      final box = tester.getRect(find.byWidget(row.widget));
      expect(box.height, greaterThanOrEqualTo(44));
      expect(box.bottom, lessThanOrEqualTo(button.top));
      expect(box.left, greaterThanOrEqualTo(12));
    }
    // The map takes no press while the list is open.
    expect(
      '${map.callsTo('picker.setBlockedRegions').last.$2}',
      contains('w: 390.0'),
    );
    await tester.tap(find.text('Dress circle'));
    await pumpToRest(tester);
    expect(rows, findsNothing);
    expect(
      map.callsTo('picker.setFloor').single.$2,
      <String, Object?>{'floorId': 'circle'},
    );
  });

  testWidgets('the level that is on, or a press beside the list, sends nothing',
      (tester) async {
    final map = await _pump(tester);
    await tester.tap(_press);
    await pumpToRest(tester);
    await tester.tap(find.descendant(
      of: find.byType(PopupMenuItem<String>),
      matching: find.text('Stalls'),
    ));
    await pumpToRest(tester);
    await tester.tap(_press);
    await pumpToRest(tester);
    await tester.tapAt(const Offset(300, 300));
    await pumpToRest(tester);
    expect(find.byType(PopupMenuItem<String>), findsNothing);
    expect(map.callsTo('picker.setFloor'), isEmpty);
  });

  testWidgets('a page that cannot stack the levels does not offer them all',
      (tester) async {
    await _pump(tester, stacks: false);
    await tester.tap(_press);
    await pumpToRest(tester);
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
    expect(find.text('All levels'), findsNothing);
  });

  testWidgets('goes with the map\'s controls while a seat card asks',
      (tester) async {
    await _pump(tester, withSelection: true);
    expect(find.text(const SeatLayerPickerStrings().addSeat), findsOneWidget);
    expect(_press.hitTestable(), findsNothing);
  });

  testWidgets('stands over a colour-blind toggle in the same corner',
      (tester) async {
    await _pump(
      tester,
      chrome: const SeatLayerPickerChromeOptions(showColorblindControl: true),
    );
    final toggle = tester.getRect(find.byType(SeatLayerPickerColorblindButton));
    expect(tester.getRect(_press).bottom, lessThan(toggle.top));
  });

  testWidgets('a long name in large text stays clear of the buttons',
      (tester) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      text: 2,
      activeFloorId: 'circle',
      circle: 'Upper dress circle and the balcony boxes',
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(_press).overlaps(
            tester.getRect(find.byType(SeatLayerPickerShowWholeVenueButton)),
          ),
      isFalse,
    );
    await tester.tap(_press);
    await pumpToRest(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('takes the strip\'s style from the app', (tester) async {
    await _pump(
      tester,
      theme: const SeatLayerPickerThemeData(
        styles: SeatLayerPickerStyles(
          floorStripStyle: SeatLayerSurfaceStyle(
            color: Color(0xFF123456),
            textStyle: TextStyle(color: Color(0xFFABCDEF), fontSize: 17),
          ),
        ),
      ),
    );
    final plate = tester
        .widget<DecoratedBox>(
          find
              .descendant(of: _button, matching: find.byType(DecoratedBox))
              .first,
        )
        .decoration as ShapeDecoration;
    expect(plate.color, const Color(0xFF123456));
    final name = tester.widget<Text>(
      find.descendant(of: _button, matching: find.text('Stalls')),
    );
    expect(name.style!.color, const Color(0xFFABCDEF));
    expect(name.style!.fontSize, 17);
  });
}
