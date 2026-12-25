// Native chrome covers the map, and the runtime frames against the whole map.
//
// The picker reports the bands its own chrome is standing on so a focused
// section lands where the buyer can see it. The two things worth pinning are
// that the report follows a layout change, and that it is withheld entirely
// from a runtime that never advertised the capability — the hosted CDN build
// is one of those, and sending it a command it does not know would fail an
// action the buyer started.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Iterable<Object?> _insetPayloads(FakePickerMap map) =>
    map.callsTo('picker.setViewportInsets').map((call) => call.$2);

Widget _layout() => SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {});

/// The map's top line: the test badge in one corner and the Map/3D control
/// in the other, and the control is the taller of the two.
const double _badgeBand = 8 + SeatLayerPickerViewModeControl.height;

/// The badge once the scene's way back is drawn above it — and the way back
/// itself steps under the Map/3D control that shares the map's top line.
const double _seatedBadgeBand = (8 +
        SeatLayerPickerViewModeControl.height +
        SeatLayerVenue3D.captionGap) +
    SeatLayerVenue3D.backPillHeight +
    SeatLayerVenue3D.captionGap +
    SeatLayerPickerTestModeIndicator.compactHeight;

/// The picker with the immersive scene up, optionally sitting in a seat.
Map<String, Object?> _inVenue3D({int revision = 3, String? seatedOn}) {
  final snapshot =
      pickerSnapshot(revision: revision, sections: pickerSections());
  final map = snapshot['map']! as Map<String, Object?>;
  map['buyerView'] = 'venue3d';
  map['view3dTargetSeatId'] = seatedOn;
  return snapshot;
}

void main() {
  testWidgets('a focused section stands on nothing the phone has to clear',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final controller = SeatLayerPickerController(mapController: map);
    addTearDown(controller.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: controller),
    );
    map.emit(
      pickerSnapshot(
        sections: pickerSections(),
        rung: 'overview',
        // No seat under a card: this is about the chrome the picker itself
        // draws, and a raised seat card is a band of its own (§3.8.2).
        withSelection: false,
      ),
    );
    await pumpToRest(tester);

    final atOverview = _insetPayloads(map).last! as Map<String, Object?>;
    expect(
      atOverview['top'],
      _badgeBand,
      reason: 'the price rail is a row above the map, so only the test badge '
          'stands on it',
    );
    expect(atOverview['bottom'], 0.0);

    map.emit(
      pickerSnapshot(
        revision: controller.state.revision + 1,
        sections: pickerSections(),
        rung: 'seats',
        withSelection: false,
      ),
    );
    await pumpToRest(tester);

    expect(controller.state.snapshot?.map.rung, 'seats');
    expect(controller.state.snapshot?.map.focusedSectionId, 'section-a');
    final focused = _insetPayloads(map).last! as Map<String, Object?>;
    expect(
      focused['bottom'],
      0.0,
      reason: 'the phone mounts no dock, so the map keeps its own bottom edge',
    );
    expect(focused['top'], _badgeBand);
  });

  testWidgets('a dock the host asked for is reported as covering the map',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final controller = SeatLayerPickerController(mapController: map);
    addTearDown(controller.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        _layout(),
        controller: controller,
        options: const SeatLayerPickerOptions(
          chrome: SeatLayerPickerChromeOptions(showDockBar: true),
        ),
      ),
    );
    map.emit(
      pickerSnapshot(
        sections: pickerSections(),
        rung: 'overview',
        // No seat under a card: this is about the chrome the picker itself
        // draws, and a raised seat card is a band of its own (§3.8.2).
        withSelection: false,
      ),
    );
    await pumpToRest(tester);
    expect((_insetPayloads(map).last! as Map<String, Object?>)['bottom'], 0.0);

    map.emit(
      pickerSnapshot(
        revision: controller.state.revision + 1,
        sections: pickerSections(),
        rung: 'seats',
        withSelection: false,
      ),
    );
    await pumpToRest(tester);

    final focused = _insetPayloads(map).last! as Map<String, Object?>;
    expect(
      focused['bottom'],
      greaterThan(0),
      reason: 'the dock now stands on the bottom of the map',
    );
  });

  testWidgets('a settled layout stops reporting', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);
    final settled = _insetPayloads(map).length;

    // Several rebuilds carrying the same chrome. Each would otherwise mint its
    // own command and its own map revision.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(_insetPayloads(map).length, settled);
  });

  testWidgets('a runtime that never advertised the capability is left alone',
      (tester) async {
    final map = FakePickerMap(
      bundle: nativeChromeBundle(
        capabilities: const <String>['native-chrome-contract-v1'],
        commands: const <String>['picker.setThemeMode'],
      ),
    );
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    expect(map.callsTo('picker.setViewportInsets'), isEmpty);
  });

  testWidgets('a runtime that never handshook is left alone', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    expect(map.callsTo('picker.setViewportInsets'), isEmpty);
  });

  testWidgets('chrome the host turned off is not reported as covering the map',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        _layout(),
        options: const SeatLayerPickerOptions(
          chrome: SeatLayerPickerChromeOptions(
            showPriceRail: false,
            showMapControls: false,
            showDockBar: false,
          ),
        ),
      ),
    );
    // A live event, so nothing at all is drawn over the map: the test badge
    // is not one of the chrome switches and would still stand on it.
    map.emit(
      pickerSnapshot(
        sections: pickerSections(),
        testEvent: false,
        withSelection: false,
      ),
    );
    await pumpToRest(tester);

    expect(
      _insetPayloads(map).last,
      <String, Object?>{'top': 0.0, 'right': 0.0, 'bottom': 0.0, 'left': 0.0},
    );
  });

  testWidgets('the chrome going away hands the whole surface back',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);
    expect(_insetPayloads(map), isNotEmpty);

    await tester.pumpWidget(pickerHarness(map, const SizedBox.shrink()));
    await pumpToRest(tester);

    expect(_insetPayloads(map).last, <String, Object?>{'insets': null});
  });

  test('the wire form never carries a side the runtime would refuse', () {
    // A mis-measured piece of chrome is a bad number, not a reason to fail the
    // buyer's next action: the runtime answers `bad_payload` for a negative or
    // non-finite side.
    const insets = SeatLayerViewportInsets(
      top: -12,
      right: double.nan,
      bottom: double.infinity,
      left: 8,
    );
    expect(
      insets.toBridgePayload(),
      <String, Object?>{'top': 0.0, 'right': 0.0, 'bottom': 0.0, 'left': 8.0},
    );
  });

  test('what the runtime is framing against is read back off the snapshot', () {
    final snapshot = pickerSnapshot();
    (snapshot['map']! as Map<String, Object?>)['viewportInsets'] =
        <String, Object?>{'top': 46, 'bottom': 268};
    final decoded = SeatLayerPickerSnapshot.fromJson(snapshot)!;

    expect(
      decoded.map.viewportInsets,
      const SeatLayerViewportInsets(top: 46, bottom: 268),
    );
  });

  test('a runtime that reports no insets frames against the whole surface', () {
    expect(
      SeatLayerPickerSnapshot.fromJson(pickerSnapshot())!.map.viewportInsets,
      isNull,
    );
  });

  testWidgets('the immersive scene reports its own chrome, not the map rail',
      (tester) async {
    // In 3D the scene's own furniture takes over: `‹ Back to venue` at the
    // top once a seat is targeted, the seat deck at the bottom. Reporting a
    // band for chrome that is not drawn would crop the venue for nothing.
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(
      pickerSnapshot(sections: pickerSections(), withSelection: false),
    );
    await pumpToRest(tester);
    final onMap = _insetPayloads(map).last! as Map<String, Object?>;

    map.emit(_inVenue3D(revision: 4));
    await pumpToRest(tester);
    final inScene = _insetPayloads(map).last! as Map<String, Object?>;

    expect(inScene, isNot(onMap));
    // Looking around the venue, nothing is drawn in the badge's corner: the
    // way back appears only once the scene is aimed at a seat.
    expect(inScene['top'], _badgeBand);
    // 10 + the dock + the seat deck, which has a caption once the buyer is
    // sitting somewhere.
    expect(
      inScene['bottom'],
      greaterThan(onMap['bottom']! as double),
      reason: 'the seat deck stands on more of the map than the dock alone',
    );
  });

  testWidgets('the seat deck grows a caption and reports the taller band',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final controller = SeatLayerPickerController(mapController: map);
    addTearDown(controller.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: controller),
    );
    map.emit(
      _inVenue3D(revision: controller.state.revision + 1),
    );
    await pumpToRest(tester);
    final looking = _insetPayloads(map).last! as Map<String, Object?>;

    map.emit(
      _inVenue3D(
        revision: controller.state.revision + 1,
        seatedOn: 'seat-a-1',
      ),
    );
    await pumpToRest(tester);
    expect(controller.state.snapshot?.map.view3DTargetSeatId, 'seat-a-1');
    final seated = _insetPayloads(map).last! as Map<String, Object?>;

    expect(
      looking['top'],
      _badgeBand,
      reason: 'nothing is drawn above the badge while looking around',
    );
    expect(
      seated['top'],
      _seatedBadgeBand,
      reason: 'the badge steps below `Back to venue` once it is drawn',
    );
    expect(
      seated['bottom']! as double,
      (looking['bottom']! as double) +
          SeatLayerVenue3D.captionChipHeight +
          SeatLayerVenue3D.captionGap,
      reason: 'the caption chip plus its gap',
    );
  });

  group('the buttons in the corner of the map', () {
    // Every page that reads this has colours for a colour-blind buyer, and with
    // them the disc at the head of the column.
    BundleInfo page() => nativeChromeBundle(
          capabilities: const <String>[
            'native-chrome-contract-v1',
            'viewport-insets-v1',
            'colorblind-safe',
          ],
          commands: const <String>[
            'picker.setViewportInsets',
            'picker.setColorblindSafe',
          ],
        );

    Future<Map<String, Object?>> report(
      WidgetTester tester, {
      SeatLayerPickerOptions? options,
      SeatLayerPickerBuilders? builders,
      TextDirection direction = TextDirection.ltr,
    }) async {
      final map = FakePickerMap(bundle: page());
      addTearDown(map.dispose);
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(
          map,
          Directionality(
            textDirection: direction,
            child: SeatLayerPickerAdaptiveLayout(
              onCheckout: (_) async {},
              builders: builders ?? const SeatLayerPickerBuilders(),
            ),
          ),
          options: options ?? const SeatLayerPickerOptions(),
        ),
      );
      map.emit(pickerSnapshot(withSelection: false));
      await pumpToRest(tester);
      return _insetPayloads(map).last! as Map<String, Object?>;
    }

    testWidgets('are named as they are drawn, with the air around them',
        (tester) async {
      final corner = (await report(tester))['corner']! as Map<String, Object?>;
      final map = tester.getRect(find.byType(SeatLayerPickerMap));
      final head =
          tester.getRect(find.byType(SeatLayerPickerAccessibilityFilters));
      expect(corner['width'], map.right - head.left + 8);
      expect(corner['height'], map.bottom - head.top + 8);
    });

    testWidgets('count one disc less where the host leaves one out',
        (tester) async {
      final all = (await report(tester))['corner']! as Map<String, Object?>;
      await tester.pumpWidget(const SizedBox());
      final fewer = (await report(
        tester,
        options: const SeatLayerPickerOptions(
          chrome: SeatLayerPickerChromeOptions(showZoomControls: false),
        ),
      ))['corner']! as Map<String, Object?>;
      expect(fewer['width'], all['width']);
      expect(fewer['height'], (all['height']! as double) - 46);
    });

    testWidgets('stand on the other side from right to left', (tester) async {
      final insets = await report(tester, direction: TextDirection.rtl);
      expect(insets['corner'], <String, Object?>{'width': 0.0, 'height': 152.0});
    });

    testWidgets('are not named where the host draws its own, or has none',
        (tester) async {
      expect(
        await report(
          tester,
          builders: SeatLayerPickerBuilders(
            mapControls: (_, __) => const SizedBox(),
          ),
        ),
        isNot(contains('corner')),
      );
      await tester.pumpWidget(const SizedBox());
      expect(
        await report(
          tester,
          options: const SeatLayerPickerOptions(
            chrome: SeatLayerPickerChromeOptions(showMapControls: false),
          ),
        ),
        isNot(contains('corner')),
      );
    });
  });
}
