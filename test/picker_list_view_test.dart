// The seats as a list instead of a map. The page draws the list; the picker
// has the way in and out of it, and puts away what belongs to the map.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/bridge/bridge_profile.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';
import 'package:seatlayer/src/picker/picker_wide_panel.dart'
    show SeatLayerWideMapSide;

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

BundleInfo _withList() => nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'seat-list-v1',
      ],
    );

/// [pickerSnapshot] of a venue with two levels, with [map] put over its map.
Map<String, Object?> _snapshot(
  Map<String, Object?> map, {
  int revision = 1,
  bool venue3D = true,
}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    rung: 'overview',
    sections: pickerSections(),
  );
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{'bestAvailable': true, 'venue3d': venue3D},
    'map': <String, Object?>{
      ...snapshot['map']! as Map<String, Object?>,
      'floors': <Object?>[
        <String, Object?>{'id': 'ground', 'name': 'Ground floor'},
        <String, Object?>{'id': 'upper', 'name': 'Upper floor'},
      ],
      'floorMode': 'all',
      ...map,
    },
  };
}

Future<FakePickerMap> _mount(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  BundleInfo? bundle,
  Size surface = phoneSize,
  TextDirection direction = TextDirection.ltr,
  SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
}) async {
  final map = FakePickerMap(bundle: bundle ?? _withList());
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = surface;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: SeatLayerPickerAdaptiveLayout(
          onCheckout: (_) async {},
          builders: SeatLayerPickerBuilders(
            map: (context, part) => const SizedBox.expand(),
          ),
        ),
      ),
      options: options,
    ),
  );
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}

/// What the phone's Back button does now; false where it leaves the picker.
Future<bool> _back(WidgetTester tester) async {
  final scope = tester
      .widgetList<PopScope<dynamic>>(
        find.byWidgetPredicate((widget) => widget is PopScope),
      )
      .last;
  if (scope.canPop) return false;
  scope.onPopInvokedWithResult!(false, null);
  await pumpToRest(tester);
  return true;
}

const Map<String, Object?> _list = <String, Object?>{'buyerView': 'list'};
const Size _tablet = Size(1180, 820);

/// What the page is told to open on.
Map<String, Object?> _asked(BundleInfo? page) => SeatLayerBridgeProfile.picker(
      config: <String, Object?>{
        ...const SeatLayerPickerOptions(
          enable3D: false,
          initialBuyerView: SeatLayerInitialBuyerView.list,
        ).toBridgeConfig(),
        'venueSketch': const <String, Object?>{'ground': '#ffffff'},
      },
    ).initPayload(
      SeatLayerConfiguration(event: 'ev_test'),
      bundle: page,
    )['config']! as Map<String, Object?>;

void main() {
  test('the list is asked for first only where the page opens in it', () {
    final current = _asked(
      nativeChromeBundle(
        capabilities: const <String>['seat-list-v1', 'first-view-list-v1'],
      ),
    );
    expect(current, containsPair('initialBuyerView', 'list'));
    expect(current, isNot(contains('venueSketch')));

    // An older page refuses to start with it. It has the list all the same.
    for (final older in <BundleInfo?>[null, _withList()]) {
      final asked = _asked(older);
      expect(asked, containsPair('initialBuyerView', 'map'));
      expect(asked, contains('venueSketch'));
    }
  });

  testWidgets('the control has a part for the list', (tester) async {
    final map = await _mount(tester, _snapshot(const <String, Object?>{}));
    for (final words in <String>['Map', '3D', 'List']) {
      expect(find.text(words), findsOneWidget);
    }
    await tester.tap(find.text('List'));
    await tester.pump();
    expect(
      map.callsTo('picker.setBuyerView').single.$2,
      <String, Object?>{'view': 'list'},
    );
  });

  testWidgets('a venue without 3D has the map and the list', (tester) async {
    await _mount(
      tester,
      _snapshot(const <String, Object?>{}, venue3D: false),
    );
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('List'), findsOneWidget);
    expect(find.text('3D'), findsNothing);
  });

  for (final surface in const <Size>[phoneSize, _tablet]) {
    testWidgets('an app can take the list out, ${surface.width}',
        (tester) async {
      final list = surface == _tablet
          ? find.byType(SeatLayerPickerListButton)
          : find.text('List');
      final map = await _mount(
        tester,
        _snapshot(const <String, Object?>{}),
        surface: surface,
        options: const SeatLayerPickerOptions(enableList: false),
      );
      expect(list, findsNothing);
      expect(
        surface == _tablet
            ? find.byType(SeatLayerPickerViewModeButton)
            : find.text('3D'),
        findsOneWidget,
      );

      // A list the app has opened all the same can be left.
      map.emit(_snapshot(_list, revision: map.revision + 1));
      await pumpToRest(tester);
      expect(list, findsOneWidget);
    });
  }

  testWidgets('there is no control with neither the list nor 3D',
      (tester) async {
    await _mount(
      tester,
      _snapshot(const <String, Object?>{}, venue3D: false),
      options: const SeatLayerPickerOptions(enableList: false),
    );
    expect(find.text('Map'), findsNothing);
    expect(find.text('List'), findsNothing);
  });

  test('the page hears that the list is out, and opens in the map', () {
    expect(
      const SeatLayerPickerOptions().toBridgeConfig(),
      isNot(contains('enableList')),
    );
    expect(
      const SeatLayerPickerOptions(enableList: false).toBridgeConfig(),
      allOf(
        containsPair('enableList', false),
        containsPair('initialBuyerView', 'chart'),
      ),
    );
    for (final enable3D in <bool>[true, false]) {
      expect(
        SeatLayerPickerOptions(
          enable3D: enable3D,
          enableList: false,
          initialBuyerView: SeatLayerInitialBuyerView.list,
        ).toBridgeConfig(),
        containsPair('initialBuyerView', 'map'),
      );
    }
  });

  testWidgets('a page without the list is offered none', (tester) async {
    await _mount(
      tester,
      _snapshot(const <String, Object?>{}),
      bundle: nativeChromeBundle(),
    );
    expect(find.text('3D'), findsOneWidget);
    expect(find.text('List'), findsNothing);
    expect(find.byIcon(Icons.view_list_rounded), findsNothing);
  });

  testWidgets("a tablet's column has no gap for a list the page has not",
      (tester) async {
    await _mount(
      tester,
      _snapshot(const <String, Object?>{}),
      bundle: nativeChromeBundle(),
      surface: _tablet,
    );
    expect(find.byType(SeatLayerPickerViewModeButton), findsOneWidget);
    expect(find.byType(SeatLayerPickerListButton), findsNothing);
  });

  testWidgets('over the list a phone has no zoom and no levels',
      (tester) async {
    final map = await _mount(tester, _snapshot(const <String, Object?>{}));
    expect(find.byType(SeatLayerPickerZoomInButton), findsOneWidget);
    expect(find.text('All levels'), findsWidgets);

    map.emit(_snapshot(_list, revision: map.revision + 1));
    await pumpToRest(tester);
    expect(find.byType(SeatLayerPickerZoomInButton), findsNothing);
    expect(find.byIcon(Icons.crop_free_rounded), findsNothing);
    expect(find.text('All levels'), findsNothing);
    expect(find.byType(SeatLayerPickerAccessibilityFilters), findsOneWidget);
    // The list starts under the control.
    final insets = map.callsTo('picker.setViewportInsets').last.$2;
    expect(insets, containsPair('top', 8 + 36.0));

    await tester.tap(find.text('Map'));
    await tester.pump();
    expect(
      map.callsTo('picker.setBuyerView').single.$2,
      <String, Object?>{'view': 'map'},
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('a tablet keeps the list clear of its column, $direction',
        (tester) async {
      final map = await _mount(
        tester,
        _snapshot(const <String, Object?>{}),
        surface: _tablet,
        direction: direction,
      );
      expect(find.byType(SeatLayerPickerZoomInButton), findsOneWidget);
      await tester.tap(find.byIcon(Icons.view_list_rounded));
      await tester.pump();
      expect(
        map.callsTo('picker.setBuyerView').single.$2,
        <String, Object?>{'view': 'list'},
      );

      map.emit(_snapshot(_list, revision: map.revision + 1));
      await pumpToRest(tester);
      expect(find.byType(SeatLayerPickerZoomInButton), findsNothing);
      final insets = map.callsTo('picker.setViewportInsets').last.$2!
          as Map<String, Object?>;
      final button = tester.getRect(find.byIcon(Icons.map_outlined));
      final mapRight = tester.getRect(find.byType(SeatLayerWideMapSide)).right;
      final mapLeft = tester.getRect(find.byType(SeatLayerWideMapSide)).left;
      if (direction == TextDirection.ltr) {
        expect(insets['left'], 0);
        expect(insets['right'], greaterThan(mapRight - button.left));
      } else {
        expect(insets['right'], 0);
        expect(insets['left'], greaterThan(button.right - mapLeft));
      }
    });
  }

  testWidgets('Back goes from the rows to the sections, and on to the map',
      (tester) async {
    final map = await _mount(
      tester,
      _snapshot(<String, Object?>{..._list, 'listSectionId': 'section-a'}),
    );
    expect(await _back(tester), isTrue);
    expect(map.callsTo('picker.overview'), hasLength(1));
    expect(map.callsTo('picker.setBuyerView'), isEmpty);

    map.emit(_snapshot(_list, revision: map.revision + 1));
    await pumpToRest(tester);
    expect(await _back(tester), isTrue);
    expect(
      map.callsTo('picker.setBuyerView').single.$2,
      <String, Object?>{'view': 'map'},
    );

    map.emit(_snapshot(const <String, Object?>{}, revision: map.revision + 1));
    await pumpToRest(tester);
    expect(await _back(tester), isFalse);
  });

  testWidgets('a look in 3D from the list leads back to it', (tester) async {
    final map = await _mount(
      tester,
      _snapshot(const <String, Object?>{
        'buyerView': 'venue3d',
        'view3dTargetSeatId': 'seat-a-1',
        'view3dReturnsTo': 'list',
      }),
    );
    expect(find.text('Back to venue'), findsNothing);
    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(await _back(tester), isTrue);
    expect(
      map.callsTo('picker.setBuyerView').map((call) => call.$2),
      <Object?>[
        <String, Object?>{'view': 'list'},
        <String, Object?>{'view': 'list'},
      ],
    );
  });

  testWidgets('the test badge goes under the control where both do not fit',
      (tester) async {
    Future<({Rect badge, Rect control, Object? top})> at(double width) async {
      final snapshot = _snapshot(_list);
      final event = snapshot['event']! as Map<String, Object?>;
      final map = await _mount(
        tester,
        <String, Object?>{
          ...snapshot,
          'event': <String, Object?>{...event, 'mode': 'test'},
        },
        surface: Size(width, 640),
      );
      await tester.pump();
      return (
        badge: tester.getRect(find.byType(SeatLayerPickerTestModeIndicator)),
        control: tester.getRect(find.byType(SeatLayerPickerViewModeControl)),
        top: (map.callsTo('picker.setViewportInsets').last.$2!
            as Map<String, Object?>)['top'],
      );
    }

    final wide = await at(430);
    expect(wide.badge.top, wide.control.top);
    expect(wide.badge.right, lessThan(wide.control.left));
    expect(wide.top, 8 + 36.0);

    // Large text, on the narrowest phone.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final narrow = await at(320);
    const gap = SeatLayerSizeTokens.mapAnchorGap;
    expect(narrow.badge.top, narrow.control.bottom + gap);
    expect(
      narrow.top,
      8 + 36 + gap + SeatLayerPickerTestModeIndicator.compactHeight,
    );
  });
}
