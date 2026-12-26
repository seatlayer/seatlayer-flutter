// On a phone the levels of a building are one small button in the map's lower
// corner. It names the level the map shows and opens the list of them; the wide
// strip across the map's top is there where the app asks for it.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_level_button.dart';
import 'package:seatlayer/src/picker/picker_map_controls.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/picker_styles.dart';
import 'package:seatlayer/src/picker/picker_toast.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_scope.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_theme.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

final Finder _button = find.byType(SeatLayerPickerFloorSelector);
final Finder _press =
    find.descendant(of: _button, matching: find.byType(InkWell));
final Finder _rows =
    find.byWidgetPredicate((widget) => widget is PopupMenuItem);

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
  Brightness brightness = Brightness.light,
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
      platformBrightness: brightness,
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
    expect(_rows, findsNWidgets(3));
    expect(
      find.descendant(of: _rows, matching: find.text('All levels')),
      findsOneWidget,
    );
    for (final row in _rows.evaluate()) {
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
    expect(_rows, findsNothing);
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
      of: _rows,
      matching: find.text('Stalls'),
    ));
    await pumpToRest(tester);
    await tester.tap(_press);
    await pumpToRest(tester);
    await tester.tapAt(const Offset(300, 300));
    await pumpToRest(tester);
    expect(_rows, findsNothing);
    expect(map.callsTo('picker.setFloor'), isEmpty);
  });

  testWidgets('a page that cannot stack the levels does not offer them all',
      (tester) async {
    await _pump(tester, stacks: false);
    await tester.tap(_press);
    await pumpToRest(tester);
    expect(_rows, findsNWidgets(2));
    expect(find.text('All levels'), findsNothing);
  });

  testWidgets('goes with the map\'s controls while a seat card asks',
      (tester) async {
    await _pump(tester, withSelection: true);
    expect(find.text(const SeatLayerPickerStrings().addSeat), findsOneWidget);
    expect(_press.hitTestable(), findsNothing);
  });

  testWidgets('a message stands over it, and at the foot without it',
      (tester) async {
    Future<Rect> message() async {
      seatLayerPickerToasts(
        SeatLayerPickerScope.controllerOf(
          tester.element(find.byType(SeatLayerPickerAdaptiveLayout)),
        ),
      ).show(
        const SeatLayerPickerToast('You can select up to 10 tickets for this.'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final card = tester.getRect(find.byType(SeatLayerPickerToastCard));
      await tester.pump(const Duration(seconds: 10));
      await pumpToRest(tester);
      return card;
    }

    await _pump(tester);
    final button = tester.getRect(_press);
    final over = await message();
    expect(over.left, lessThan(button.right));
    expect(over.bottom, lessThan(button.top));

    await _pump(
      tester,
      chrome: const SeatLayerPickerChromeOptions(showFloorSelector: false),
    );
    expect(_button, findsNothing);
    final low = await message();
    expect(low.bottom, greaterThan(over.bottom));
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

  testWidgets('the list writes a long name whole, over the button',
      (tester) async {
    const long = 'Upper dress circle with the balcony boxes and the lounge';
    for (final text in <double>[1, 2]) {
      await _pump(
        tester,
        size: const Size(320, 568),
        text: text,
        circle: long,
      );
      final button = tester.getRect(_press);
      await tester.tap(_press);
      await pumpToRest(tester);
      final name = find.descendant(of: _rows, matching: find.text(long));
      final words = tester.renderObject<RenderParagraph>(
        find.descendant(of: name, matching: find.byType(RichText)),
      );
      expect(words.didExceedMaxLines, isFalse);
      expect(words.size.height, greaterThan(20 * text));
      expect(tester.getRect(_rows.last).bottom, lessThanOrEqualTo(button.top));
      await tester.tapAt(const Offset(2, 2));
      await pumpToRest(tester);
    }
  });

  testWidgets('the list reads in the picker\'s own direction and text size',
      (tester) async {
    // The app is left to right; only the picker is not.
    await _pump(tester, direction: TextDirection.rtl);
    await tester.tap(_press);
    await pumpToRest(tester);
    final row = _rows.last;
    final name = tester.getRect(
      find.descendant(of: row, matching: find.text('Dress circle')),
    );
    final mark = tester.getRect(
      find.descendant(of: row, matching: find.byIcon(Icons.check_rounded)),
    );
    expect(mark.right, lessThan(name.right));
    expect(
      Directionality.of(
        tester.element(
            find.descendant(of: row, matching: find.text('Dress circle'))),
      ),
      TextDirection.rtl,
    );
  });

  testWidgets('the level that is on can be read in any brand colour',
      (tester) async {
    for (final accent in const <Color>[Color(0xFFFFD400), Color(0xFF14213D)]) {
      for (final brightness in Brightness.values) {
        await _pump(
          tester,
          theme: SeatLayerPickerThemeData(accent: accent),
          brightness: brightness,
        );
        await tester.tap(_press);
        await pumpToRest(tester);
        final ink = tester
            .widget<Text>(
              find.descendant(of: _rows, matching: find.text('Stalls')),
            )
            .style!
            .color!;
        final ground = tester
            .widget<Material>(
              find.ancestor(of: _rows, matching: find.byType(Material)).first,
            )
            .color!;
        final light = math.max(
          ink.computeLuminance(),
          ground.computeLuminance(),
        );
        final dark = math.min(
          ink.computeLuminance(),
          ground.computeLuminance(),
        );
        expect(
          (light + .05) / (dark + .05),
          greaterThanOrEqualTo(4.5),
          reason: '$accent on a $brightness list',
        );
        await tester.tapAt(const Offset(2, 2));
        await pumpToRest(tester);
      }
    }
  });

  testWidgets('the list opens at once where the buyer asked for less motion',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await _pump(tester);
    await tester.tap(_press);
    await tester.pump();
    await tester.pump();
    final opening = tester.getRect(_rows.last);
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.getRect(_rows.last),
      opening,
    );
  });

  testWidgets('on a wide layout too it goes while a seat card asks',
      (tester) async {
    for (final asking in <bool>[false, true]) {
      await _pump(
        tester,
        size: const Size(1180, 820),
        chrome: const SeatLayerPickerChromeOptions(showFloorStrip: false),
        withSelection: asking,
      );
      expect(_button, findsOneWidget);
      expect(
        _press.hitTestable(),
        asking ? findsNothing : findsOneWidget,
      );
    }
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
