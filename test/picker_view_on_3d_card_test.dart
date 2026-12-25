// Over the 3D venue a seat's card opens with what that seat sees.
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
  matching: find.text('View from here'),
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

BundleInfo _page({bool still = true, bool photos = false}) =>
    nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (still) 'seat-still-3d-v1',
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
  }) {
    late final FakePickerMap map;
    map = FakePickerMap(
      bundle: _page(still: still, photos: photos),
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
    expect(picture.height, closeTo(844 * .22, .5));
    expect(
      picture.bottom,
      lessThan(tester.getRect(find.text('Gallery · Row A · Seat 1')).top),
    );
    // One way to look: the picture's.
    expect(find.text('View from here'), findsOneWidget);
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

    expect(_picture, findsNothing);
    expect(find.text('View from here'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a page that draws none is asked for none', (tester) async {
    final map = page(tester, image: url, still: false);
    await show(tester, map, _in3D());

    expect(map.callsTo('picker.seatStill'), isEmpty);
    expect(_picture, findsNothing);
    expect(find.text('View from here'), findsOneWidget);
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

  testWidgets('it is lower beside ticket types and on a short map',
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
    expect(tester.getSize(_picture).height, 84);

    await show(tester, map, _in3D(revision: 8), room: 240);
    expect(tester.getSize(_picture).height, 84);
  });

  testWidgets('a screen reader hears one button for it', (tester) async {
    final handle = tester.ensureSemantics();
    final map = page(tester, image: url);
    await show(tester, map, _in3D());

    expect(
      tester.getSemantics(find.bySemanticsLabel('View from this seat')),
      matchesSemantics(
        label: 'View from this seat',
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
        // below, which ends where the card's button has not begun to breathe.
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
