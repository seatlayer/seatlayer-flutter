// A venue stacked three levels deep drawn all at once is a picture of a
// building, not a plan of one: stalls, circle and gallery overlap and the
// buyer cannot tell which seats are where. The strip is how they pick a level.
//
// Everything here is gated on the runtime's own word. A runtime that reports
// no floors, or one floor, must produce no chrome at all, and the "All levels"
// chip needs BOTH halves — the `floor-stack-v1` capability and a reported
// `floorMode`. The SDK never invents a control the runtime cannot honour.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_builders.dart';
import 'package:seatlayer/src/picker/picker_floor_strip.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_level_button.dart';
import 'package:seatlayer/src/picker/picker_map_controls.dart';
import 'package:seatlayer/src/picker/picker_status_views.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// A runtime that stacks floors, which is what the all-floors chip needs.
BundleInfo _stackingBundle() => nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'floor-stack-v1',
      ],
    );

/// The fixture venue with [floors] and, optionally, a reported floor mode.
Map<String, Object?> _venue({
  List<Object?>? floors,
  String? activeFloorId = 'stalls',
  String? floorMode = 'single',
  bool withSelection = true,
}) {
  final snapshot = pickerSnapshot(
    withSelection: withSelection,
    sections: pickerSections(),
  );
  final map = snapshot['map']! as Map<String, Object?>;
  // Stage upward, which is the order the runtime reports and the order the
  // strip must draw. No `level`: the runtime does not send one.
  map['floors'] = floors ??
      <Object?>[
        <String, Object?>{'id': 'stalls', 'name': 'Stalls'},
        <String, Object?>{'id': 'circle', 'name': 'Dress circle'},
        <String, Object?>{'id': 'gallery', 'name': 'Gallery'},
      ];
  map['activeFloorId'] = activeFloorId;
  if (floorMode == null) {
    map.remove('floorMode');
  } else {
    map['floorMode'] = floorMode;
  }
  return snapshot;
}

Future<FakePickerMap> _pumpStrip(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  Brightness brightness = Brightness.light,
  bool golden = false,
  BundleInfo? bundle,
}) async {
  final map = FakePickerMap(bundle: bundle ?? _stackingBundle());
  addTearDown(map.dispose);
  usePhoneSurface(tester);
  const strip = SeatLayerFloorStrip();
  await tester.pumpWidget(
    pickerHarness(
      map,
      Align(
        alignment: Alignment.topCenter,
        child: golden ? goldenSubject(const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: strip,
        )) : strip,
      ),
      platformBrightness: brightness,
    ),
  );
  map.emit(snapshot);
  await tester.pumpAndSettle();
  return map;
}

void main() {
  testWidgets('a multi-floor venue names every floor and the all-floors view',
      (tester) async {
    await _pumpStrip(tester, _venue());

    expect(find.text('All levels'), findsOneWidget);
    expect(find.text('Stalls'), findsOneWidget);
    expect(find.text('Dress circle'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('the floors keep the order the snapshot gave them',
      (tester) async {
    await _pumpStrip(tester, _venue());

    // The snapshot's order is the venue's order, stage upward. The runtime
    // reports no level, so there is nothing to sort by and re-sorting on a key
    // that is always null is a sort that only ever runs by accident.
    final order = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .toList();
    expect(
      order,
      <String>['All levels', 'Stalls', 'Dress circle', 'Gallery'],
    );
  });

  testWidgets('a level the SDK is handed anyway reorders nothing',
      (tester) async {
    await _pumpStrip(
      tester,
      _venue(
        floors: <Object?>[
          <String, Object?>{'id': 'a', 'name': 'Lower', 'level': 0},
          <String, Object?>{'id': 'b', 'name': 'Upper', 'level': 1},
        ],
        activeFloorId: 'a',
      ),
    );

    final order = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .toList();
    expect(order, <String>['All levels', 'Lower', 'Upper']);
  });

  testWidgets('choosing a floor sends setFloor', (tester) async {
    final map = await _pumpStrip(tester, _venue());

    await tester.tap(find.text('Gallery'));
    await tester.pump();

    expect(
      map.callsTo('picker.setFloor').single.$2,
      <String, Object?>{'floorId': 'gallery'},
    );
  });

  testWidgets('choosing All levels sends the runtime its own sentinel',
      (tester) async {
    final map = await _pumpStrip(tester, _venue());

    await tester.tap(find.text('All levels'));
    await tester.pump();

    expect(
      map.callsTo('picker.setFloor').single.$2,
      <String, Object?>{'floorId': seatLayerAllFloors},
    );
  });

  testWidgets('the active floor is the selected chip and is inert',
      (tester) async {
    final map = await _pumpStrip(tester, _venue(activeFloorId: 'circle'));

    await tester.tap(find.text('Dress circle'));
    await tester.pump();

    // Re-choosing the floor already drawn is a command with nothing to do.
    expect(map.callsTo('picker.setFloor'), isEmpty);
  });

  testWidgets('showing all floors selects the all chip instead', (tester) async {
    final map = await _pumpStrip(
      tester,
      _venue(activeFloorId: 'stalls', floorMode: 'all'),
    );

    await tester.tap(find.text('All levels'));
    await tester.pump();
    expect(map.callsTo('picker.setFloor'), isEmpty);

    await tester.tap(find.text('Stalls'));
    await tester.pump();
    expect(map.callsTo('picker.setFloor'), hasLength(1));
  });

  group('it renders nothing it was not told about', () {
    testWidgets('a runtime reporting no floorMode offers no all-floors chip',
        (tester) async {
      await _pumpStrip(tester, _venue(floorMode: null));

      expect(find.text('All levels'), findsNothing);
      expect(find.text('Stalls'), findsOneWidget);
    });

    testWidgets('and neither does one that never advertised floor-stack-v1',
        (tester) async {
      // A mode string on the snapshot is not the runtime's word that it has
      // modes. Both halves, or no chip.
      await _pumpStrip(tester, _venue(), bundle: nativeChromeBundle());

      expect(find.text('All levels'), findsNothing);
      expect(find.text('Stalls'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);
    });

    testWidgets('nor does a runtime that never handshook at all',
        (tester) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(map, const SeatLayerFloorStrip()),
      );
      map.emit(_venue());
      await tester.pumpAndSettle();

      expect(find.text('All levels'), findsNothing);
      expect(find.text('Stalls'), findsOneWidget);
    });

    testWidgets('one floor is not a choice', (tester) async {
      await _pumpStrip(
        tester,
        _venue(
          floors: <Object?>[
            <String, Object?>{'id': 'ground', 'name': 'Ground floor'},
          ],
          activeFloorId: 'ground',
        ),
      );

      expect(find.byType(Text), findsNothing);
      expect(tester.getSize(find.byType(SeatLayerFloorStrip)), Size.zero);
    });

    testWidgets('and neither is a chart with no floors at all', (tester) async {
      await _pumpStrip(
        tester,
        _venue(floors: <Object?>[], activeFloorId: null, floorMode: null),
      );

      expect(tester.getSize(find.byType(SeatLayerFloorStrip)), Size.zero);
    });
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      testWidgets('floor strip golden — ${brightness.name}', (tester) async {
        await _pumpStrip(
          tester,
          _venue(),
          brightness: brightness,
          golden: true,
        );

        await expectGolden(tester, 'floor_strip_${brightness.name}');
      }, tags: goldenTag);
    }
  }, skip: goldenSkip);

  group('one level selector', () {
    for (final (name, size) in const <(String, Size)>[
      ('phone', Size(393, 852)),
      ('wide', Size(1024, 768)),
    ]) {
      final phone = name == 'phone';
      const chips = SeatLayerPickerChromeOptions(showFloorStrip: true);

      testWidgets('$name: one level selector by default', (tester) async {
        await _pumpPicker(tester, size, const SeatLayerPickerChromeOptions());
        expect(
          find.byType(SeatLayerFloorStrip),
          phone ? findsNothing : findsOneWidget,
        );
        expect(
          find.byType(SeatLayerPickerFloorSelector),
          phone ? findsOneWidget : findsNothing,
        );
      });

      testWidgets('$name: a strip asked for is the only level selector',
          (tester) async {
        await _pumpPicker(tester, size, chips);
        expect(find.byType(SeatLayerFloorStrip), findsOneWidget);
        expect(find.byType(SeatLayerPickerFloorSelector), findsNothing);
        // One selector, one name per level.
        expect(find.text('Dress circle'), findsOneWidget);
      });

      testWidgets('$name: a host that names the default has one selector too',
          (tester) async {
        await _pumpPicker(
          tester,
          size,
          const SeatLayerPickerChromeOptions(
            showFloorSelector: true,
            showFloorStrip: true,
          ),
        );
        expect(find.byType(SeatLayerFloorStrip), findsOneWidget);
        expect(find.byType(SeatLayerPickerFloorSelector), findsNothing);
      });

      testWidgets('$name: the list stays beside a strip of the host\'s own',
          (tester) async {
        await _pumpPicker(
          tester,
          size,
          const SeatLayerPickerChromeOptions(),
          floorStrip: (context, part) => const SizedBox.shrink(),
        );
        expect(_levelList.hitTestable(), findsOneWidget);
      });

      testWidgets('$name: without the button the strip is there by itself',
          (tester) async {
        await _pumpPicker(
          tester,
          size,
          const SeatLayerPickerChromeOptions(showFloorSelector: false),
        );
        expect(find.byType(SeatLayerFloorStrip), findsOneWidget);
        expect(find.byType(SeatLayerPickerFloorSelector), findsNothing);
      });

      testWidgets('$name: showFloorSelector false never draws the list',
          (tester) async {
        await _pumpPicker(
          tester,
          size,
          const SeatLayerPickerChromeOptions(
            showFloorSelector: false,
            showFloorStrip: false,
          ),
        );
        expect(find.byType(SeatLayerPickerFloorSelector), findsNothing);
      });

      testWidgets('$name: without the strip the list still changes level',
          (tester) async {
        final map = await _pumpPicker(
          tester,
          size,
          const SeatLayerPickerChromeOptions(showFloorStrip: false),
        );
        expect(find.byType(SeatLayerFloorStrip), findsNothing);
        await tester.tap(_levelList);
        await pumpToRest(tester);
        await tester.tap(find.text('Dress circle').last);
        await pumpToRest(tester);
        expect(
          map.callsTo('picker.setFloor').single.$2,
          <String, Object?>{'floorId': 'circle'},
        );
      });
    }

    for (final (name, size, up, down) in const <(String, Size, double, double)>[
      ('phone', Size(393, 852), 21.5, 21.5),
      // In the panel the room is all above: the next line follows at once.
      ('wide', Size(1024, 768), 23.5, 19.5),
    ]) {
      for (final dy in <double>[-up, 0, down]) {
        testWidgets('$name: a chip takes a tap ${dy}pt from its middle',
            (tester) async {
          final map = await _pumpPicker(
            tester,
            size,
            const SeatLayerPickerChromeOptions(showFloorStrip: true),
          );
          expect(up + down, greaterThanOrEqualTo(43));
          final chip = find.text('Dress circle');
          await tester.tapAt(tester.getCenter(chip) + Offset(0, dy));
          await pumpToRest(tester);
          expect(
            map.callsTo('picker.setFloor').single.$2,
            <String, Object?>{'floorId': 'circle'},
          );
        });
      }

      testWidgets('$name: the room around a chip does not move it',
          (tester) async {
        Future<Rect> chip({bool own = false}) async {
          await _pumpPicker(
            tester,
            size,
            const SeatLayerPickerChromeOptions(showFloorStrip: true),
            // A host's strip gets no room, so this is where the chip was.
            floorStrip: own ? (context, part) => part.defaultChild : null,
          );
          return tester.getRect(find.text('Dress circle'));
        }

        expect(await chip(), await chip(own: true));
      });
    }

    testWidgets('a drag that starts in the room still scrolls the strip',
        (tester) async {
      // Larger text, so the levels are wider than the phone.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = await _pumpPicker(
        tester,
        const Size(320, 568),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
      );
      final strip = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(SeatLayerFloorStrip),
          matching: find.byType(Scrollable),
        ),
      );
      final before = strip.position.pixels;
      await tester.dragFrom(
        tester.getRect(find.byType(SeatLayerFloorStrip)).centerLeft +
            const Offset(60, 20),
        const Offset(-120, 0),
      );
      await pumpToRest(tester);
      expect(strip.position.pixels, greaterThan(before + 1));
      expect(map.callsTo('picker.setFloor'), isEmpty);
    });

    testWidgets('phone, 3D: the list stands in only without the 3D controls',
        (tester) async {
      await _pumpPicker(
        tester,
        const Size(393, 852),
        const SeatLayerPickerChromeOptions(),
        venue3D: true,
      );
      expect(find.byType(SeatLayerPickerFloorSelector), findsNothing);

      await _pumpPicker(
        tester,
        const Size(393, 852),
        const SeatLayerPickerChromeOptions(showVenue3DChrome: false),
        venue3D: true,
      );
      expect(_levelList.hitTestable(), findsOneWidget);
    });
  });

  group('the levels over a phone map', () {
    final many = <Object?>[
      for (final name in <String>[
        'Stalls',
        'Dress circle',
        'Upper circle',
        'Grand tier',
        'Balcony',
        'Gallery',
      ])
        <String, Object?>{'id': name.toLowerCase(), 'name': name},
    ];
    Rect pill(WidgetTester tester) => tester.getRect(
          find
              .descendant(
                of: find.byType(SeatLayerFloorStrip),
                matching: find.byType(Material),
              )
              .first,
        );
    Rect control(WidgetTester tester) =>
        tester.getRect(find.byType(SeatLayerPickerViewModeControl));
    Rect badge(WidgetTester tester) =>
        tester.getRect(find.byType(SeatLayerPickerTestModeIndicator));

    testWidgets("keep the map's margin on both sides", (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpPicker(
        tester,
        const Size(320, 568),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
        floors: many,
      );
      expect(
        pill(tester).left,
        closeTo(SeatLayerSizeTokens.mapAnchorInset, .5),
      );
      expect(
        pill(tester).right,
        closeTo(320 - SeatLayerSizeTokens.mapAnchorInset, .5),
      );
    });

    testWidgets('bring the chosen level into view, and each new choice',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = await _pumpPicker(
        tester,
        const Size(320, 568),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
        floors: many,
        activeFloorId: 'gallery',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      bool inView(String name) {
        final chip = find.text(name);
        if (chip.evaluate().isEmpty) return false;
        final rect = tester.getRect(chip);
        return rect.left >= pill(tester).left - .5 &&
            rect.right <= pill(tester).right + .5;
      }

      expect(inView('Gallery'), isTrue);
      expect(inView('Stalls'), isFalse);
      map.emit(
        _venue(withSelection: false, floors: many, activeFloorId: 'stalls')
          ..['revision'] = 2,
      );
      await pumpToRest(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(inView('Stalls'), isTrue);
    });

    testWidgets('held sideways, stand on the top line where they fit',
        (tester) async {
      await _pumpPicker(
        tester,
        const Size(844, 390),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
      );
      expect(pill(tester).center.dy, closeTo(control(tester).center.dy, 1));
      expect(badge(tester).top, closeTo(control(tester).top, 1));
      expect(pill(tester).left, greaterThan(badge(tester).right));
      expect(pill(tester).right, lessThan(control(tester).left));
    });

    testWidgets('held sideways, stand under the top line where they do not',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpPicker(
        tester,
        const Size(667, 375),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
        floors: many,
      );
      expect(pill(tester).top, greaterThan(control(tester).bottom));
      expect(badge(tester).top, greaterThan(pill(tester).bottom));
    });

    testWidgets('upright, stand under the top line', (tester) async {
      await _pumpPicker(
        tester,
        const Size(393, 852),
        const SeatLayerPickerChromeOptions(showFloorStrip: true),
      );
      expect(pill(tester).top, greaterThan(control(tester).bottom));
    });
  });
}

final Finder _levelList = find.descendant(
  of: find.byType(SeatLayerPickerFloorSelector),
  matching: find.byType(InkWell),
);

Future<FakePickerMap> _pumpPicker(
  WidgetTester tester,
  Size size,
  SeatLayerPickerChromeOptions chrome, {
  bool venue3D = false,
  SeatLayerPickerPartBuilder? floorStrip,
  List<Object?>? floors,
  String activeFloorId = 'stalls',
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final map = FakePickerMap(
    bundle: nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'floor-stack-v1',
        'venue-3d-controls-v1',
      ],
    ),
  );
  addTearDown(map.dispose);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(
        key: UniqueKey(),
        onCheckout: (_) async {},
        builders: SeatLayerPickerBuilders(
          map: (context, part) => const SizedBox.expand(),
          floorStrip: floorStrip,
        ),
      ),
      options: SeatLayerPickerOptions(chrome: chrome),
    ),
  );
  // No seat picked, so no seat card stands over the map.
  final snapshot = _venue(
    withSelection: false,
    floors: floors,
    activeFloorId: activeFloorId,
  );
  if (venue3D) {
    (snapshot['map']! as Map<String, Object?>)['buyerView'] = 'venue3d';
  }
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}
