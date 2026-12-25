// The venue's own blocks stand on the page while it builds the map. The page
// draws them and says so; what this file holds is what the app asks for, and
// that its own loading picture gives way to them and to nothing else.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_venue_sketch.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const String _shown = 'picker.venueShown';

/// A page that takes the chrome bands and does not answer until [gate].
FakePickerMap _page({Completer<Object?>? gate}) {
  late final FakePickerMap map;
  map = FakePickerMap(
    bundle: nativeChromeBundle(),
    handler: (command, payload) async {
      if (command == 'picker.setViewportInsets') await gate?.future;
      return <String, Object?>{
        'revision': map.current['revision'],
        'snapshot': map.current,
      };
    },
  );
  addTearDown(map.dispose);
  return map;
}

Widget _layout({SeatLayerPickerBuilders? builders}) =>
    SeatLayerPickerAdaptiveLayout(
      onCheckout: (_) async {},
      builders: builders ?? const SeatLayerPickerBuilders(),
    );

Object? _asked(WidgetTester tester) => tester
    .widget<SeatLayerView>(find.byType(SeatLayerView))
    .bridgeProfile
    .config['venueSketch'];

Finder _picture() => find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          '${widget.painter}'.contains('_VenueSilhouettePainter'),
    );

/// How much of the loading picture, and of the cover under it, can be seen.
List<double> _strengths(WidgetTester tester) => <double>[
      tester
          .widget<FadeTransition>(
            find
                .descendant(
                  of: find
                      .ancestor(
                        of: _picture(),
                        matching: find.byType(AnimatedOpacity),
                      )
                      .first,
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value,
      for (final cover in find.byType(PickerLoadingCover).evaluate())
        tester
            .widget<FadeTransition>(
              find
                  .descendant(
                    of: find.byWidget(cover.widget),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value,
    ];

void main() {
  group('what the app asks for', () {
    testWidgets('its colours, and the places of its controls on a phone',
        (tester) async {
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      await tester.pumpWidget(pickerHarness(_page(), _layout()));
      const corner = <String, Object?>{'width': 60.0, 'height': 152.0};
      expect(_asked(tester), <String, Object?>{
        'ground': '#e9edf4',
        'ink': '#172033',
        'insets': <String, Object?>{
          'top': 0.0,
          'right': 0.0,
          'bottom': 0.0,
          'left': 0.0,
          'corner': corner,
        },
        'insets3D': <String, Object?>{
          'top': 8 + SeatLayerPickerViewModeControl.height,
          'right': 0.0,
          'bottom': 0.0,
          'left': 0.0,
          'corner': corner,
        },
      });
    });

    testWidgets('no place for a control the wide map has beside it',
        (tester) async {
      useFakeWebViewPlatform();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1180, 820);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(pickerHarness(_page(), _layout()));
      expect((_asked(tester)! as Map).keys, <String>['ground', 'ink']);
    });

    testWidgets('the colours of the dark side', (tester) async {
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(
          _page(),
          _layout(),
          platformBrightness: Brightness.dark,
        ),
      );
      final dark = _asked(tester)! as Map;
      expect(dark['ground'], isNot('#e9edf4'));
      expect(dark['ink'], isNot('#172033'));
    });

    testWidgets('nothing under a loading picture of the host\'s own',
        (tester) async {
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(
          _page(),
          _layout(
            builders: SeatLayerPickerBuilders(
              loading: (_, __) => const Text('One moment'),
            ),
          ),
        ),
      );
      expect(_asked(tester), isNull);
    });

    testWidgets('nothing in a layout of the host\'s own, unless it says so',
        (tester) async {
      useFakeWebViewPlatform();
      await tester.pumpWidget(
        pickerHarness(_page(), const SeatLayerPickerMap()),
      );
      expect(_asked(tester), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        pickerHarness(
          _page(),
          const SeatLayerPickerMap(showVenueWhileLoading: true),
        ),
      );
      expect(_asked(tester), isA<Map<String, Object?>>());
      // The app's own picture shows through a ground like this one.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        pickerHarness(
          _page(),
          const SeatLayerPickerMap(
            showVenueWhileLoading: true,
            backgroundColor: Colors.transparent,
          ),
        ),
      );
      expect(_asked(tester), isNull);
    });

    testWidgets('the same for as long as the page lives', (tester) async {
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      final map = _page();
      final controller = SeatLayerPickerController(mapController: map);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        pickerHarness(map, _layout(), controller: controller),
      );
      final first = _asked(tester);
      await tester.pumpWidget(
        pickerHarness(
          map,
          _layout(),
          controller: controller,
          platformBrightness: Brightness.dark,
        ),
      );
      await tester.pump();
      expect(_asked(tester), first);
    });
  });

  testWidgets('the loading picture gives way to the venue, the words are said',
      (tester) async {
    final framed = Completer<Object?>();
    final map = _page(gate: framed);
    final controller = SeatLayerPickerController(mapController: map);
    addTearDown(controller.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: controller),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_strengths(tester), <double>[1, 1]);

    map.emitEvent(_shown, const <String, Object?>{});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(_strengths(tester), everyElement(inExclusiveRange(0, 1)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.venueShown.value, isTrue);
    expect(_strengths(tester), <double>[0, 0]);
    expect(find.bySemanticsLabel('Loading seat map…'), findsOneWidget);
    // There is no map to press yet.
    expect(find.byType(PickerLoadingCover).hitTestable(), findsOneWidget);

    // Ready, and the app has said what it covers: the map is the buyer's.
    map.emit(pickerSnapshot(sections: pickerSections(), rung: 'seats'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_strengths(tester), <double>[0, 0]);
    framed.complete(null);
    await pumpToRest(tester);
    expect(find.byType(PickerLoadingCover), findsNothing);
    semantics.dispose();
  });

  testWidgets('a load that takes long still says so', (tester) async {
    final map = _page();
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emitEvent(_shown, const <String, Object?>{});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    const slow = 'The seat map is taking longer to load. Please wait…';
    expect(find.text(slow), findsNothing);
    await tester.pump(SeatLayerPickerLoadingView.slowAfter);
    expect(find.text(slow), findsOneWidget);
    expect(_picture(), findsNothing);
  });

  testWidgets('no motion for a buyer who asked for none', (tester) async {
    final map = _page();
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) => pickerHarness(map, _layout()),
        ),
      ),
    );
    map.emitEvent(_shown, const <String, Object?>{});
    await tester.pump();
    await tester.pump();
    expect(_strengths(tester), <double>[0, 0]);
  });

  testWidgets('a page that takes another\'s place starts with the picture',
      (tester) async {
    final map = _page();
    final controller = SeatLayerPickerController(mapController: map);
    addTearDown(controller.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: controller),
    );
    map.emitEvent(_shown, const <String, Object?>{});
    await tester.pump();
    expect(controller.venueShown.value, isTrue);
    await controller.retry();
    await tester.pump();
    expect(controller.venueShown.value, isFalse);
  });
}
