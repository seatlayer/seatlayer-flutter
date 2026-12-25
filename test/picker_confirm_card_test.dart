import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_buyer_asset_loader.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_haptics.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_seat_card_placement.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// A category with almost nothing left in it.
Map<String, Object?> _almostSoldOut(int available) {
  final snapshot = pickerSnapshot();
  final catalog = Map<String, Object?>.from(
    snapshot['catalog']! as Map<String, Object?>,
  );
  final categories = (catalog['categories']! as List<Object?>)
      .map((item) => Map<String, Object?>.from(item! as Map<String, Object?>))
      .toList();
  categories.first['available'] = available;
  catalog['categories'] = categories;
  return <String, Object?>{...snapshot, 'catalog': catalog};
}

/// The card's own surface, which is what a swipe grabs.
Finder get _surface =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));

/// The round button that closes the card: a glyph whose name is Cancel.
Finder get _close => find.byTooltip('Cancel');

/// The view on top of the card.
Finder get _view =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.view'));

Map<String, Object?> _withoutImmersiveFeatures() {
  final snapshot = pickerSnapshot();
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{'bestAvailable': true},
  };
}

/// An event with the 3D venue but no seat photograph.
Map<String, Object?> _only3D() {
  final snapshot = pickerSnapshot();
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{'bestAvailable': true, 'venue3d': true},
  };
}

/// The same event, with the buyer inside the 3D venue.
///
/// [targeted] is what the runtime reports once the camera has finished diving
/// to the tapped seat; before that the scene is still travelling.
Map<String, Object?> _inVenue3D({bool targeted = true, int revision = 1}) {
  final snapshot = pickerSnapshot(revision: revision);
  final map =
      Map<String, Object?>.from(snapshot['map']! as Map<String, Object?>)
        ..['buyerView'] = 'venue3d'
        ..['view3dTargetSeatId'] = targeted ? 'seat-a-1' : null;
  return <String, Object?>{...snapshot, 'map': map};
}

/// The 3D card for a seat the runtime is willing to explain.
Map<String, Object?> _inVenue3DWithConfidence({int revision = 1}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    seatViewConfidence: const <String, Object?>{
      'headline': 'Modelled from a survey',
      'model': 'Photogrammetry',
      'reality': 'Matched to the room',
      'coverage': 'Whole bowl',
      'provenance': 'Venue survey',
      'freshness': 'This season',
      'limitations': <Object?>['Lighting differs'],
    },
  );
  final map =
      Map<String, Object?>.from(snapshot['map']! as Map<String, Object?>)
        ..['buyerView'] = 'venue3d'
        ..['view3dTargetSeatId'] = 'seat-a-1';
  return <String, Object?>{...snapshot, 'map': map};
}

/// A selection that is a booth rather than a seat.
Map<String, Object?> _booth() {
  final snapshot = pickerSnapshot();
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  final seats = (selection['seats']! as List<Object?>)
      .map((item) => Map<String, Object?>.from(item! as Map<String, Object?>))
      .toList();
  for (final seat in seats) {
    seat['objectType'] = 'booth';
  }
  selection['seats'] = seats;
  return <String, Object?>{...snapshot, 'selection': selection};
}

/// A snapshot whose catalogue never mentions the selected seat's category.
Map<String, Object?> _withoutCategory() {
  final snapshot = pickerSnapshot();
  final catalog = Map<String, Object?>.from(
    snapshot['catalog']! as Map<String, Object?>,
  )..['categories'] = <Object?>[];
  return <String, Object?>{...snapshot, 'catalog': catalog};
}

/// The card with animations turned off for this subtree only.
Widget _reducedMotion(Widget child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    );

/// The [Material] one labelled action is painted on.
Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Material)).first;

/// What the card is, on a map that is up already.
Future<FakePickerMap> _card(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  BundleInfo? bundle,
  SeatLayerBuyerAssetLoader? assetLoader,
  SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
  SeatLayerConfirmCard card = const SeatLayerConfirmCard(),
}) async {
  final map = bundle == null ? FakePickerMap() : FakePickerMap(bundle: bundle);
  addTearDown(map.dispose);
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(map, card, assetLoader: assetLoader, options: options),
  );
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}

/// The photograph the fake loader answers with.
///
/// Painted once, OUTSIDE a widget test: `toImage` needs the real event loop,
/// and inside `testWidgets` the fake clock never advances to its completion.
late final Uint8List photoBytes;

void main() {
  setUpAll(() async => photoBytes = await tinyPng());

  testWidgets('the seat and its price are one line, over the answer',
      (tester) async {
    await _card(tester, pickerSnapshot());

    // Where the seat is, in small, and under it what it is called.
    expect(find.text('Gallery · Standard'), findsOneWidget);
    final name = tester.getRect(find.text('Row A, seat 1'));
    final price = tester.getRect(find.text('€25'));
    expect(price.bottom, name.bottom);
    expect(tester.getRect(_surface).right - price.right, 16);
    expect(
      name.top,
      greaterThan(tester.getRect(find.text('Gallery · Standard')).bottom),
    );

    // The price is said once, and never on the button.
    expect(name.bottom, lessThan(tester.getRect(_button('Add seat')).top));
    expect(
      find.descendant(of: _button('Add seat'), matching: find.text('€25')),
      findsNothing,
    );
    // How many are left is no help in choosing this one.
    expect(find.textContaining('left'), findsNothing);
  });

  testWidgets('an uncatalogued category leaves only the section',
      (tester) async {
    await _card(tester, _withoutCategory());

    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Row A, seat 1'), findsOneWidget);
    expect(find.textContaining('Standard'), findsNothing);
  });

  testWidgets('a booth is selected, never "added" as a seat', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(_booth());
    await pumpToRest(tester);

    expect(find.text('Select'), findsOneWidget);
    expect(find.text('Add seat'), findsNothing);
  });

  testWidgets('the card asks the same question inside the 3D venue',
      (tester) async {
    await _card(tester, _inVenue3D());

    // The name, the price and the two answers are the card's own, whatever is
    // behind it.
    expect(find.text('Gallery · Standard'), findsOneWidget);
    expect(find.text('Row A, seat 1'), findsOneWidget);
    expect(find.text('€25'), findsOneWidget);
    expect(_close, findsOneWidget);
    expect(find.text('Add seat'), findsOneWidget);
    // The buyer is at the seat already, so there is no way left to go there,
    // and the one view they have not had takes its place: short words on the
    // button, and the whole sentence for a screen reader.
    expect(find.text('Look around'), findsNothing);
    expect(find.text('View from here'), findsOneWidget);
    expect(find.bySemanticsLabel('View from this seat'), findsOneWidget);
    expect(
      tester.getCenter(find.text('View from here')).dy,
      closeTo(tester.getCenter(find.text('Add seat')).dy, .5),
    );
    // Nothing is claimed about a seat the snapshot says nothing about.
    expect(find.textContaining('compare'), findsNothing);
    expect(find.textContaining('unverified'), findsNothing);
  }, semanticsEnabled: true);

  testWidgets(
      'the card comes up on the tap in the scene, and stands down in the '
      'panorama', (tester) async {
    final map = FakePickerMap(
      bundle: nativeChromeBundle(
        capabilities: const <String>[
          'native-chrome-contract-v1',
          'native-seat-view-chrome-v1',
        ],
      ),
    );
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    // The camera is still travelling: a card here asks about a seat the buyer
    // cannot see yet.
    map.emit(_inVenue3D(targeted: false));
    await pumpToRest(tester);
    expect(find.text('Add seat'), findsOneWidget);

    map.emit(_inVenue3D(revision: 3));
    await pumpToRest(tester);
    expect(find.text('Add seat'), findsOneWidget);

    // The panorama answers the same question the card asks — this seat, from
    // this seat — so the card stands down for it.
    map.emitEvent('seatView.changed', <String, Object?>{
      'seatView': <String, Object?>{
        'seatId': 'seat-a-1',
        'title': 'View from Gallery · A-1',
        'generated': true,
      },
    });
    await pumpToRest(tester);
    expect(find.text('Add seat'), findsNothing);
  });

  testWidgets('in the 3D venue the card opens the seat view', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(_inVenue3D());
    await pumpToRest(tester);

    await tester.tap(find.text('View from here'));
    await pumpToRest(tester);

    expect(map.callsTo('picker.openSeatView').single.$2, <String, Object?>{
      'seatId': 'seat-a-1',
    });
    // The card stays until the runtime has actually mounted the panorama.
    expect(find.text('Add seat'), findsOneWidget);
  });

  testWidgets(
      "each ticket type says its price, and the first line the chosen one's",
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(tieredSeatSnapshot());
    await pumpToRest(tester);

    expect(find.text('Adult'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    expect(find.text('For children aged 12 and under.'), findsOneWidget);
    expect(find.text('€100'), findsNWidgets(2));
    expect(find.text('€60'), findsOneWidget);

    await tester.tap(find.text('Child'));
    await tester.pump();

    expect(find.text('€100'), findsOneWidget);
    expect(find.text('€60'), findsNWidgets(2));

    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    expect(
      map.callsTo('picker.setSeatTier').single.$2,
      <String, Object?>{'seatId': 'seat-a-1', 'tierId': 'child'},
    );
  });

  testWidgets('the photograph opens the view, and the button on it goes to 3D',
      (tester) async {
    final map = await _card(
      tester,
      pickerSnapshot(),
      bundle: thumbnailBundle(),
      assetLoader: pendingAssetLoader(),
    );

    // One button stands on the photograph, and none is left for the row under
    // it.
    final frame = tester.getRect(_view);
    expect(find.text('Look around'), findsOneWidget);
    expect(
      frame.contains(tester.getCenter(find.text('Look around'))),
      isTrue,
    );
    expect(find.text('View from here'), findsNothing);
    final answer = tester.getRect(_button('Add seat'));
    expect(answer.width, tester.getSize(_surface).width - 32);

    await tester.tapAt(frame.topLeft + const Offset(40, 40));
    await pumpToRest(tester);
    expect(map.callsTo('picker.openSeatView').single.$2, <String, Object?>{
      'seatId': 'seat-a-1',
    });

    await tester.tap(find.text('Look around'));
    await pumpToRest(tester);
    expect(
      map.calls.map((call) => call.$1),
      contains(startsWith('picker.')),
    );
  }, semanticsEnabled: true);

  testWidgets('a seat without a real photograph is not offered a view from it',
      (tester) async {
    final snapshot = pickerSnapshot(seatViewThumb: null);
    final seat = (snapshot['selection']! as Map<String, Object?>)['seats'];
    ((seat! as List<Object?>).first as Map<String, Object?>)['seatViewKind'] =
        'generated';
    await _card(tester, snapshot);

    // The stand-in the page can draw for any seat is never offered from the
    // card; only the way into 3D stays, beside the answer.
    expect(find.text('View from here'), findsNothing);
    expect(find.text('Look around'), findsOneWidget);
  });

  testWidgets('the photograph goes from edge to edge', (tester) async {
    await _card(
      tester,
      pickerSnapshot(),
      bundle: thumbnailBundle(),
      assetLoader: pendingAssetLoader(),
    );

    final card = tester.getRect(_surface);
    final view = tester.getRect(_view);
    expect(view.left, card.left);
    expect(view.right, card.right);
    expect(view.top, card.top);
    expect(view.height, 168);
    // The way out stands on it, in its corner.
    expect(view.contains(tester.getCenter(_close)), isTrue);
  });

  testWidgets('3D costs the card no row of its own', (tester) async {
    await _card(tester, _withoutImmersiveFeatures());
    expect(find.text('Look around'), findsNothing);
    final height = tester.getSize(_surface).height;
    await tester.pumpWidget(const SizedBox());

    await _card(tester, _only3D());
    expect(find.text('View from here'), findsNothing);
    final look = tester.getRect(_button('Look around'));
    final add = tester.getRect(_button('Add seat'));
    expect(look.center.dy, add.center.dy);
    expect(look.right, lessThan(add.left));
    expect(tester.getSize(_surface).height, height);
  });

  testWidgets('the way out keeps its room beside the first line',
      (tester) async {
    await _card(tester, _withoutImmersiveFeatures());

    final card = tester.getRect(_surface);
    final close = tester.getRect(_close);
    expect(close.size, const Size(44, 44));
    // The circle the buyer sees is smaller than what they press.
    expect(card.right - close.right, 4);
    expect(close.top - card.top, 4);
    expect(
      tester.getRect(find.text('Gallery · Standard')).right,
      lessThanOrEqualTo(close.left),
    );
  });

  testWidgets("in a layout of the app's own the card is no wider than 330",
      (tester) async {
    await _card(tester, pickerSnapshot());
    expect(tester.getSize(_surface).width, 330);

    tester.view.physicalSize = const Size(320, 700);
    await tester.pump();
    expect(tester.getSize(_surface).width, 296);
  });

  testWidgets('Add seat tells the host of the seat', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    var selected = 0;

    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerConfirmCard(onConfirm: (_) async => selected++),
        callbacks: SeatLayerPickerCallbacks(onSeatSelected: (_) => selected++),
      ),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);
    expect(selected, 2);
  });

  testWidgets('the ticket is counted before the button says so',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final order = <String>[];

    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerConfirmCard(onConfirm: (_) async => order.add('committed')),
      ),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    await tester.tap(find.text('Add seat'));
    await tester.pump();
    await tester.pump();

    // The word changes only after the commit the buyer is being told about.
    order.add('said "${(tester.widget(find.descendant(
      of: _button('Added'),
      matching: find.byType(Text),
    )) as Text).data}"');
    expect(order, <String>['committed', 'said "Added"']);

    await pumpToRest(tester);
    expect(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
      findsNothing,
    );
  });

  testWidgets('reduced motion commits with no animation to wait through',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _reducedMotion(const SeatLayerConfirmCard())),
    );
    map.emit(pickerSnapshot());
    await tester.pump();

    await tester.tap(find.text('Add seat'));
    await tester.pump();
    await tester.pump();

    // No sweep, no flying dot, no "Added" the buyer has to sit through: the
    // card is simply gone, and nothing is left ticking.
    expect(find.text('Added'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
      findsNothing,
    );
  });

  testWidgets('Cancel gives the seat back', (tester) async {
    final map = await _card(tester, pickerSnapshot());

    await tester.tap(_close);
    await pumpToRest(tester);

    expect(
      map.callsTo('picker.removeCartLine').single.$2,
      <String, Object?>{'label': 'A-1'},
    );
  });

  testWidgets('read-only sessions never offer a decision', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerConfirmCard(),
        options: const SeatLayerPickerOptions(readOnly: true),
      ),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    expect(find.text('Add seat'), findsNothing);
  });

  testWidgets('the card never prints a remaining count', (tester) async {
    // However few are left, and also while the page has not said yet.
    for (final left in <int>[8, 0]) {
      await _card(tester, _almostSoldOut(left));
      expect(find.textContaining('left'), findsNothing);
      expect(find.text('Gallery · Standard'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('pushing the card down gives the seat back, once', (
    tester,
  ) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    await tester.drag(_surface, const Offset(0, 120));
    await pumpToRest(tester);

    expect(
      map.callsTo('picker.removeCartLine').map((call) => call.$2),
      <Object?>[
        <String, Object?>{'label': 'A-1'},
      ],
    );
    expect(_surface, findsNothing);
  });

  testWidgets('a push the card springs back from keeps the seat', (
    tester,
  ) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);
    final resting = tester.getTopLeft(_surface);

    // Short of the threshold: the card follows the finger and then returns.
    await tester.drag(_surface, const Offset(0, 40));
    await pumpToRest(tester);

    expect(map.callsTo('picker.removeCartLine'), isEmpty);
    expect(_surface, findsOneWidget);
    expect(tester.getTopLeft(_surface), resting);
  });

  testWidgets('each answer is felt at its own weight', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    final felt = <PickerHapticCue>[];
    picker.playHaptic = felt.add;
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, const SeatLayerConfirmCard(), controller: picker),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    // Arriving over the seat is the lightest thing the card does.
    expect(felt, <PickerHapticCue>[PickerHapticCue.cardArrived]);
    expect(pickerHapticStrength(PickerHapticCue.cardArrived), 'light');

    await tester.tap(_close);
    await pumpToRest(tester);

    expect(felt.last, PickerHapticCue.cardCancelled);
    expect(pickerHapticStrength(PickerHapticCue.cardCancelled), 'selection');
  });

  testWidgets('Add seat is the firmest cue in the picking loop', (
    tester,
  ) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    final felt = <PickerHapticCue>[];
    picker.playHaptic = felt.add;
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, const SeatLayerConfirmCard(), controller: picker),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    expect(felt.last, PickerHapticCue.seatConfirmed);
    expect(pickerHapticStrength(PickerHapticCue.seatConfirmed), 'medium');
  });

  testWidgets('a host that turned haptics off feels none of it', (
    tester,
  ) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    final felt = <PickerHapticCue>[];
    picker.playHaptic = felt.add;
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerConfirmCard(),
        controller: picker,
        options: const SeatLayerPickerOptions(haptics: false),
      ),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);
    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    expect(felt, isEmpty);
  });

  testWidgets('reduced motion leaves nothing ticking behind the card', (
    tester,
  ) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _reducedMotion(const SeatLayerConfirmCard())),
    );
    map.emit(pickerSnapshot());
    await tester.pump();
    await tester.pump();

    expect(_surface, findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('the receipt', () {
    testWidgets(
        'the seat is in the cart on the press, and then the button says so',
        (tester) async {
      final order = <String>[];
      await _card(
        tester,
        pickerSnapshot(),
        card: SeatLayerConfirmCard(
          onConfirm: (_) async => order.add('committed'),
        ),
      );

      await tester.tap(find.text('Add seat'));
      await tester.pump();
      await tester.pump();
      expect(order, <String>['committed']);
      expect(find.text('Added'), findsOneWidget);

      // The receipt is played out over the sweep, and only then does the card
      // leave: a frame before the end of it the card is still on screen.
      await tester.pump(const Duration(milliseconds: 300));
      expect(_surface, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump();
      expect(_surface, findsNothing);
    });

    testWidgets('a card that waits for an answer keeps nothing moving',
        (tester) async {
      await _card(tester, pickerSnapshot());
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a plain tap on Add seat is not stolen by the card swipe',
        (tester) async {
      // The whole card is a vertical-drag target — pushing it down is the
      // third answer — and `Add seat` sits inside that target. A tap with no
      // movement in it has to reach the button rather than open a drag the
      // buyer never made.
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);
      var confirmed = 0;

      await tester.pumpWidget(
        pickerHarness(
          map,
          SeatLayerConfirmCard(onConfirm: (_) async => confirmed++),
        ),
      );
      map.emit(pickerSnapshot());
      await pumpToRest(tester);

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('Add seat')));
      await tester.pump(const Duration(milliseconds: 40));
      await gesture.up();
      await tester.pump();

      expect(confirmed, 1);
      expect(find.text('Added'), findsOneWidget);

      // Let the receipt play out rather than leaving its timer behind.
      await pumpToRest(tester);
      expect(_surface, findsNothing);
    });
  });

  group('placement', () {
    const area = Size(390, 600);
    const card = Size(366, 140);

    test('the card rests at the foot of the map, whatever was tapped', () {
      // The card has one home, and the map is framed above it.
      expect(seatLayerConfirmCardTop(card: card, area: area), 600 - 14 - 140);
      expect(
        seatLayerConfirmCardTop(card: card, area: area, restInset: 0),
        600 - 140,
      );
    });

    test('the chrome under the card is not somewhere it may rest', () {
      expect(
        seatLayerConfirmCardTop(card: card, area: area, bottomInset: 52),
        600 - 52 - 14 - 140,
      );
    });

    test('a tall card rises over the chrome at the top, and not off the map',
        () {
      double top(double height) => seatLayerConfirmCardTop(
            card: Size(366, height),
            area: area,
            topInset: 40,
            bottomInset: 80,
          );
      expect(top(480), 600 - 80 - 14 - 480);
      expect(top(700), 12);
    });

    test('the map is told of the card and the daylight over it', () {
      expect(
        seatLayerConfirmSheetBand(cardTop: 446, mapHeight: 600),
        600 - 446 + 12,
      );
      // A card that stands on a cart under the map covers less of the map.
      expect(
        seatLayerConfirmSheetBand(cardTop: 446, mapHeight: 500),
        500 - 446 + 12,
      );
      // One that stands below the map covers none of it.
      expect(seatLayerConfirmSheetBand(cardTop: 460, mapHeight: 400), 0);
      // The card stands on the cart alone, a little under the map's foot.
      expect(seatLayerConfirmSheetBand(cardTop: 402, mapHeight: 400), 0);
    });

    test('a map with no band left to frame into is left alone', () {
      expect(
        seatLayerConfirmSheetBand(cardTop: 52, mapHeight: 600, topInset: 560),
        0,
      );
    });

    test('words may stand over the idle chrome, a view may not', () {
      final room = seatLayerConfirmCardRoom(
        height: 661,
        topInset: 90,
        bottomInset: 56,
      )!;
      expect(room.words, 661 - 56 - 14 - 72);
      expect(room.withView, 661 - 56 - 14 - 90 - 88);
      // A map not measured yet gives no room, and the card keeps its share of
      // the screen.
      expect(seatLayerConfirmCardRoom(height: 0), isNull);
      expect(
        seatLayerConfirmCardRoom(height: 60, topInset: 90),
        (words: 0.0, withView: 0.0),
      );
    });
  });

  group('seat-view thumbnail', () {
    testWidgets('a runtime that does not advertise it changes nothing',
        (tester) async {
      // Every field present, and no capability: the card is the card it was
      // before this existed.
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      final asked = <Uri>[];
      await tester.pumpWidget(
        pickerHarness(
          map,
          const SeatLayerConfirmCard(),
          assetLoader: photoAssetLoader(
            photoBytes,
            requested: asked,
          ),
        ),
      );
      map.emit(pickerSnapshot(sightlineMetres: 7));
      await pumpToRest(tester);

      expect(_view, findsNothing);
      expect(find.textContaining('to stage'), findsNothing);
      expect(asked, isEmpty);
      // The way into 3D is still offered, beside the answer.
      expect(find.text('Look around'), findsOneWidget);
    });

    testWidgets('the photograph is fetched once and drawn', (tester) async {
      final map = FakePickerMap(bundle: thumbnailBundle());
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      final asked = <Uri>[];
      await tester.pumpWidget(
        pickerHarness(
          map,
          const SeatLayerConfirmCard(),
          assetLoader: photoAssetLoader(photoBytes, requested: asked),
        ),
      );
      map.emit(pickerSnapshot());
      await pumpToRest(tester);

      expect(asked, hasLength(1));
      expect(
        asked.single.path,
        '/pub/events/ev_test/assets/seat-a-1.jpg',
      );
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('a photograph that never arrives takes its frame with it',
        (tester) async {
      await _card(
        tester,
        pickerSnapshot(),
        bundle: thumbnailBundle(),
        assetLoader: missingAssetLoader(),
      );
      await pumpToRest(tester);

      expect(_view, findsNothing);
      // The way into 3D lands beside the answer.
      expect(
        tester.getRect(_button('Look around')).center.dy,
        tester.getRect(_button('Add seat')).center.dy,
      );
    });

    testWidgets('the sight line stands on the photograph', (tester) async {
      await _card(
        tester,
        pickerSnapshot(sightlineMetres: 7),
        bundle: thumbnailBundle(),
        assetLoader: photoAssetLoader(photoBytes),
      );

      final words = find.text('≈ 7 m to stage');
      expect(words, findsOneWidget);
      expect(tester.widget<Text>(words).style!.color, const Color(0xFFFFFFFF));
      expect(
        tester.getRect(_view).contains(tester.getCenter(words)),
        isTrue,
      );
    });

    testWidgets('with no photograph the sight line has nothing to stand on',
        (tester) async {
      await _card(
        tester,
        pickerSnapshot(seatViewThumb: null, sightlineMetres: 7.4),
        bundle: thumbnailBundle(),
      );

      expect(find.text('≈ 7.4 m to stage'), findsNothing);
      expect(_view, findsNothing);
      expect(find.text('Look around'), findsOneWidget);
    });

    testWidgets('the passport is a sentence where no host can open it',
        (tester) async {
      await _card(
        tester,
        _inVenue3DWithConfidence(),
        bundle: thumbnailBundle(),
      );

      expect(find.text('Modelled from a survey'), findsOneWidget);
      expect(find.text('Matched to the room'), findsOneWidget);
      expect(find.text('Passport'), findsNothing);
      expect(
        find.ancestor(
          of: find.text('Modelled from a survey'),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
    });

    testWidgets('over the flat map there is no model to say it about',
        (tester) async {
      final inScene = _inVenue3DWithConfidence();
      final map = Map<String, Object?>.from(
        inScene['map']! as Map<String, Object?>,
      )
        ..['buyerView'] = 'map'
        ..['view3dTargetSeatId'] = null;
      await _card(
        tester,
        <String, Object?>{...inScene, 'map': map},
        bundle: thumbnailBundle(),
      );

      expect(find.text('Add seat'), findsOneWidget);
      expect(find.text('Modelled from a survey'), findsNothing);
    });

    testWidgets('a host that can open the passport gets a button',
        (tester) async {
      final map = FakePickerMap(bundle: thumbnailBundle());
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      SelectedSeat? seat;
      SeatConfidenceDisclosure? disclosure;
      await tester.pumpWidget(
        pickerHarness(
          map,
          const SeatLayerConfirmCard(),
          callbacks: SeatLayerPickerCallbacks(
            onSeatConfidence: (value, shown) {
              seat = value;
              disclosure = shown;
            },
          ),
        ),
      );
      map.emit(_inVenue3DWithConfidence());
      await pumpToRest(tester);

      expect(find.text('Modelled from a survey'), findsOneWidget);
      await tester.tap(find.text('Passport'));
      await pumpToRest(tester);
      expect(seat!.label, 'A-1');
      expect(disclosure!.headline, 'Modelled from a survey');
    });
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      testWidgets('confirm card golden with strip — ${brightness.name}',
          (tester) async {
        final map = FakePickerMap(bundle: thumbnailBundle());
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
            assetLoader: pendingAssetLoader(),
          ),
        );
        map.emit(pickerSnapshot());
        await pumpToRest(tester);

        await expectGolden(tester, 'confirm_card_strip_${brightness.name}');
      }, tags: goldenTag);

      testWidgets('confirm card golden with 3D only — ${brightness.name}',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
          ),
        );
        map.emit(_only3D());
        await pumpToRest(tester);

        await expectGolden(tester, 'confirm_card_action_${brightness.name}');
      }, tags: goldenTag);

      testWidgets('confirm card golden in the 3D venue — ${brightness.name}',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
          ),
        );
        map.emit(_inVenue3D());
        await pumpToRest(tester);

        await expectGolden(tester, 'confirm_card_3d_${brightness.name}');
      }, tags: goldenTag);

      testWidgets('confirm card golden without strip — ${brightness.name}',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
          ),
        );
        map.emit(_withoutImmersiveFeatures());
        await pumpToRest(tester);

        await expectGolden(tester, 'confirm_card_plain_${brightness.name}');
      }, tags: goldenTag);

      testWidgets('confirm card golden with a photograph — ${brightness.name}',
          (tester) async {
        final map = FakePickerMap(bundle: thumbnailBundle());
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            goldenSubject(const SeatLayerConfirmCard()),
            platformBrightness: brightness,
            // Painted in the test rather than checked in: a repository is not
            // a photograph archive.
            assetLoader: photoAssetLoader(photoBytes),
          ),
        );
        map.emit(pickerSnapshot(sightlineMetres: 7));
        await pumpToRest(tester);
        // Decoding is real work on a real event loop. Without this the first
        // golden of a run captures the gradient and the second captures the
        // photograph, because the second one hits the image cache.
        await tester.runAsync(
          () => precacheImage(
            MemoryImage(photoBytes),
            tester.element(find.byType(SeatLayerConfirmCard)),
          ),
        );
        await tester.pump();

        await expectGolden(tester, 'confirm_card_photo_${brightness.name}');
      }, tags: goldenTag);
    }
  }, skip: goldenSkip);
}
