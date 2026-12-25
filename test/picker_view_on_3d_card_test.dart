// A seat's card opens with what that seat sees: over the 3D venue, and over the
// map where the page can draw it there.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

final Finder _picture = find.byKey(
  const ValueKey<String>('seatlayer.confirm-card.view'),
);
final Finder _inPicture = find.descendant(
  of: _picture,
  matching: find.text('Look around'),
);

/// The buyer over the 3D venue, at [target]'s own place when it is given.
Map<String, Object?> _in3D({
  String? target,
  int revision = 1,
  bool photo = false,
  List<Object?>? tiers,
}) {
  final snapshot = photo
      ? pickerSnapshot(revision: revision)
      : pickerSnapshot(revision: revision, seatViewThumb: null);
  final selection = <String, Object?>{
    ...snapshot['selection']! as Map<String, Object?>,
  };
  if (tiers != null) {
    selection['seats'] = <Object?>[
      <String, Object?>{
        ...(selection['seats']! as List<Object?>).first!
            as Map<String, Object?>,
        'tiers': tiers,
      },
    ];
  }
  return <String, Object?>{
    ...snapshot,
    'selection': selection,
    'map': <String, Object?>{
      ...snapshot['map']! as Map<String, Object?>,
      'buyerView': 'venue3d',
      'view3dTargetSeatId': target,
    },
  };
}

/// The buyer over the flat map; [draws] is whether a view is on offer there.
Map<String, Object?> _onMap({bool draws = true, bool photo = false}) {
  final snapshot =
      photo ? pickerSnapshot() : pickerSnapshot(seatViewThumb: null);
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{
      ...snapshot['features']! as Map<String, Object?>,
      'seatStillOnMap': draws,
    },
  };
}

BundleInfo _page({
  bool still = true,
  bool photos = false,
  bool onMap = false,
}) =>
    nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (still) 'seat-still-3d-v1',
        if (onMap) 'seat-still-map-v1',
        if (photos) 'seat-view-thumbnail-v1',
      ],
    );

void main() {
  late Uint8List drawn;
  setUpAll(() async => drawn = await tinyPng());

  /// A page that answers a still with [image], once [ready] is there.
  FakePickerMap page(
    WidgetTester tester, {
    required String? Function() image,
    Future<void>? ready,
    bool still = true,
    bool photos = false,
    bool onMap = false,
  }) {
    late final FakePickerMap map;
    map = FakePickerMap(
      bundle: _page(still: still, photos: photos, onMap: onMap),
      handler: (command, payload) async {
        if (command == 'picker.seatStill') {
          await ready;
          return <String, Object?>{'image': image()};
        }
        return map.current;
      },
    );
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    return map;
  }

  String url() => 'data:image/png;base64,${base64Encode(drawn)}';

  Future<void> show(
    WidgetTester tester,
    FakePickerMap map,
    Map<String, Object?> snapshot, {
    SeatLayerBuyerAssetLoader? assets,
    double? room,
  }) async {
    await tester.pumpWidget(
      pickerHarness(
        map,
        Center(child: SeatLayerConfirmCard(maxHeight: room)),
        assetLoader: assets,
      ),
    );
    map.emit(snapshot);
    await pumpToRest(tester);
  }

  testWidgets('the card opens with the view the page draws', (tester) async {
    final map = page(tester, image: url);
    await show(tester, map, _in3D());

    final asked = map.callsTo('picker.seatStill');
    expect(asked, hasLength(1));
    expect(asked.single.$2, <String, Object?>{'seatId': 'seat-a-1'});
    expect(find.descendant(of: _picture, matching: find.byType(Image)),
        findsOneWidget);
    final card = tester.getRect(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
    );
    final picture = tester.getRect(_picture);
    expect(picture.top, card.top);
    expect(picture.width, card.width);
    expect(picture.height, 168);
    expect(
      picture.bottom,
      lessThan(tester.getRect(find.text('Row A, seat 1')).top),
    );
    // One way to look: the picture's.
    expect(find.text('View from here'), findsNothing);
    expect(find.text('Look around'), findsOneWidget);
    expect(_inPicture, findsOneWidget);
  });

  testWidgets('a press on it goes to the seat, and the picture leaves',
      (tester) async {
    final map = page(tester, image: url);
    await show(tester, map, _in3D());

    await tester.tap(_picture);
    await tester.pump();
    expect(
      map.callsTo('picker.setBuyerView').single.$2,
      <String, Object?>{'view': 'venue3d', 'flyToSeatId': 'seat-a-1'},
    );

    map.emit(_in3D(target: 'seat-a-1', revision: 5));
    await pumpToRest(tester);
    expect(_picture, findsNothing);
    expect(find.text('View from here'), findsOneWidget);
    expect(find.text('Add seat'), findsOneWidget);

    // Back over the venue the picture is there again, and nobody draws it anew.
    map.emit(_in3D(revision: 6));
    await pumpToRest(tester);
    expect(_picture, findsOneWidget);
    expect(map.callsTo('picker.seatStill'), hasLength(1));
  });

  testWidgets('the frame keeps its height while the picture is drawn',
      (tester) async {
    final ready = Completer<void>();
    final map = page(tester, image: url, ready: ready.future);
    await show(tester, map, _in3D());

    final before = tester.getRect(_picture);
    expect(find.descendant(of: _picture, matching: find.byType(Image)),
        findsNothing);
    ready.complete();
    await pumpToRest(tester);
    expect(tester.getRect(_picture), before);
    expect(find.descendant(of: _picture, matching: find.byType(Image)),
        findsOneWidget);
  });

  testWidgets('a view that cannot be drawn leaves no empty frame',
      (tester) async {
    final map = page(tester, image: () => null);
    await show(tester, map, _in3D());
    // It folds away; the card does not jump.
    await pumpToRest(tester);

    expect(_picture, findsNothing);
    expect(find.text('Look around'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a page that draws none is asked for none', (tester) async {
    final map = page(tester, image: url, still: false);
    await show(tester, map, _in3D());

    expect(map.callsTo('picker.seatStill'), isEmpty);
    expect(_picture, findsNothing);
    expect(find.text('Look around'), findsOneWidget);
  });

  testWidgets('on the map the page draws the view too', (tester) async {
    final ready = Completer<void>();
    final map = page(tester, image: url, onMap: true, ready: ready.future);
    await show(tester, map, _onMap());

    // It has its place before it has its picture.
    final frame = tester.getRect(_picture);
    expect(frame.height, 168);
    expect(find.text('Add seat'), findsOneWidget);
    ready.complete();
    await pumpToRest(tester);
    expect(tester.getRect(_picture), frame);
    expect(find.descendant(of: _picture, matching: find.byType(Image)),
        findsOneWidget);

    await tester.tap(_picture);
    await tester.pump();
    expect(
      map.callsTo('picker.setBuyerView').single.$2,
      <String, Object?>{'view': 'venue3d', 'flyToSeatId': 'seat-a-1'},
    );
  });

  testWidgets('on the map a photograph is not drawn again', (tester) async {
    final map = page(tester, image: url, onMap: true, photos: true);
    await show(
      tester,
      map,
      _onMap(photo: true),
      assets: photoAssetLoader(drawn),
    );

    expect(_picture, findsOneWidget);
    expect(map.callsTo('picker.seatStill'), isEmpty);
  });

  testWidgets('a map that draws no view is not waited for', (tester) async {
    final map = page(tester, image: url, onMap: true);
    await show(tester, map, _onMap(draws: false));

    expect(map.callsTo('picker.seatStill'), isEmpty);
    expect(_picture, findsNothing);
    expect(find.text('Look around'), findsOneWidget);
  });

  testWidgets('a page that draws it in 3D alone is not asked on the map',
      (tester) async {
    final map = page(tester, image: url);
    await show(tester, map, _onMap());

    expect(map.callsTo('picker.seatStill'), isEmpty);
    expect(_picture, findsNothing);
  });

  testWidgets("the venue's own photograph comes first", (tester) async {
    final map = page(tester, image: url, photos: true);
    await show(
      tester,
      map,
      _in3D(photo: true),
      assets: photoAssetLoader(drawn),
    );

    expect(_picture, findsOneWidget);
    expect(map.callsTo('picker.seatStill'), isEmpty);
    await tester.tap(_picture);
    await tester.pump();
    expect(map.callsTo('picker.openSeatView'), hasLength(1));
  });

  testWidgets('without its photograph the drawn view takes the place',
      (tester) async {
    final map = page(tester, image: url, photos: true);
    await show(tester, map, _in3D(photo: true), assets: missingAssetLoader());

    expect(map.callsTo('picker.seatStill'), hasLength(1));
    expect(_picture, findsOneWidget);
  });

  testWidgets('it gives way to the words where the card is short of room',
      (tester) async {
    final map = page(tester, image: url);
    await show(
      tester,
      map,
      _in3D(
        tiers: <Object?>[
          <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 25},
          <String, Object?>{'id': 'child', 'name': 'Child', 'price': 12},
        ],
      ),
    );
    expect(tester.getSize(_picture).height, 168);

    // Lower first, and then none at all: half a picture says nothing.
    await show(tester, map, _in3D(revision: 8), room: 300);
    expect(tester.getSize(_picture).height, inExclusiveRange(107, 168));
    await show(tester, map, _in3D(revision: 9), room: 220);
    expect(_picture, findsNothing);
    expect(find.text('Look around'), findsOneWidget);
  });

  testWidgets('a screen reader hears one button for it', (tester) async {
    final handle = tester.ensureSemantics();
    final map = page(tester, image: url);
    await show(tester, map, _in3D());

    expect(
      tester.getSemantics(find.bySemanticsLabel('Look around')),
      matchesSemantics(
        label: 'Look around',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a layout of its own asks for the view itself', (tester) async {
    final map = page(tester, image: url);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    expect(picker.supportsSeatStill, isTrue);
    expect(await picker.seatStill('seat-b-2', width: 480), drawn);
    expect(
      map.callsTo('picker.seatStill').single.$2,
      <String, Object?>{'seatId': 'seat-b-2', 'width': 480},
    );
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      testWidgets('the view on the 3D card, ${brightness.name}',
          (tester) async {
        final map = page(tester, image: url);
        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
          ),
        );
        map.emit(_in3D());
        // The answer, then its picture. No time passes until the one rest
        // below.
        await tester.pump();
        await tester.pump();
        await tester.pump();
        // Decoding is real work, off the test's own clock.
        await tester.runAsync(
          () => precacheImage(
            tester.widget<Image>(find.byType(Image)).image,
            tester.element(find.byType(Image)),
          ),
        );
        await pumpToRest(tester);
        await expectGolden(tester, 'confirm_card_3d_view_${brightness.name}');
      }, tags: goldenTag);
    }
  }, skip: goldenSkip);
}
