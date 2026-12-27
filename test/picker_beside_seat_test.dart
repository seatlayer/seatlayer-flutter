// The wide layout's seat card stands beside the seat it asks about and never
// covers it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_beside_seat.dart';
import 'package:seatlayer/src/picker/picker_spotlight_glass.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const _card = Size(372, 112);
const _map = Size(820, 700);

Rect _place(Offset at, {Size map = _map}) =>
    pickerBesideSeat(card: _card, map: map, at: at) & _card;

/// One selected seat, drawn at [at], or with no word of where it is.
Map<String, Object?> _seat({Offset? at, int revision = 1}) {
  final snapshot = pickerSnapshot(revision: revision);
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  selection['seats'] = <Object?>[
    <String, Object?>{
      ...(selection['seats']! as List<Object?>).first! as Map<String, Object?>,
      if (at != null) 'screenPoint': <String, Object?>{'x': at.dx, 'y': at.dy},
    },
  ];
  return <String, Object?>{...snapshot, 'selection': selection};
}

Future<FakePickerMap> _layout(WidgetTester tester) async {
  final map = FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1180, 820);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
    ),
  );
  return map;
}

Future<Rect> _open(WidgetTester tester, {Offset? at}) async {
  final map = await _layout(tester);
  map.emit(_seat(at: at));
  await pumpToRest(tester);
  return _cardOnMap(tester);
}

/// The card, in the map's own coordinates.
Rect _cardOnMap(WidgetTester tester) {
  final origin = tester.getTopLeft(
    find.byKey(const ValueKey<String>('seatlayer-picker-prompt-transition')),
  );
  return tester
      .getRect(
        find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
      )
      .shift(-origin);
}

void main() {
  test('over the seat where the map has room, centred on it', () {
    final card = _place(const Offset(400, 400));
    expect(card.bottom, 400 - 56);
    expect(card.center.dx, 400);
  });

  test('under a seat near the top of the map', () {
    expect(_place(const Offset(400, 120)).top, 120 + 56);
  });

  test('kept on the map at either side', () {
    expect(_place(const Offset(20, 400)).left, 12);
    expect(_place(const Offset(810, 400)).right, _map.width - 12);
  });

  test('in the middle of a map with no room above or below', () {
    const map = Size(820, 240);
    expect(
      _place(const Offset(400, 120), map: map).center,
      const Offset(410, 120),
    );
  });

  test('at the side of a seat with no room above or below', () {
    const map = Size(820, 360);
    const card = Size(300, 320);
    Rect place(Offset at) =>
        pickerBesideSeat(card: card, map: map, at: at) & card;
    expect(place(const Offset(200, 180)).left, 200 + 56);
    expect(place(const Offset(600, 180)).right, 600 - 56);
    // Level with the seat as far as the map lets it.
    expect(place(const Offset(200, 20)).top, 12);
    expect(place(const Offset(200, 340)).bottom, map.height - 12);
  });

  test('clear of the chairs of a table', () {
    const map = Size(820, 700);
    const table = Size(214, 214);
    const at = Offset(300, 350);
    Rect place(Size card, {Size table = table}) =>
        pickerBesideSeat(card: card, map: map, at: at, table: table) & card;
    // Over it, by half of the table and a little more.
    expect(place(const Size(330, 200)).bottom, 350 - 107 - 12);
    // At its side, where a high card has no room over or under it.
    expect(place(const Size(330, 420)).left, 300 + 107 + 12);
    expect(pickerRoomBesideSeat(map: map, at: at, table: table), 700 - 24);
    // A little nearer where the map has no more room, to the map's edge too.
    final near = place(const Size(330, 200), table: const Size(620, 284));
    expect(near.bottom, 350 - 142 - 4);
    expect(near.top, 4);
    // A table that fills the map leaves its middle free.
    const all = Size(800, 680);
    expect(
      place(const Size(330, 200), table: all),
      pickerBesideSeat(card: const Size(330, 200), map: map, at: at) &
          const Size(330, 200),
    );
    expect(
      pickerRoomBesideSeat(map: map, at: at, table: all),
      pickerRoomBesideSeat(map: map, at: at),
    );
  });

  testWidgets('the picker keeps the chairs of its table free', (tester) async {
    final map = await _layout(tester);
    final seat = _seat(at: const Offset(300, 380));
    final selection = seat['selection']! as Map<String, Object?>;
    final drawn =
        (selection['seats']! as List<Object?>).first! as Map<String, Object?>;
    drawn['screenSize'] = <String, Object?>{'w': 214, 'h': 214};
    map.emit(seat);
    await pumpToRest(tester);
    final card = _cardOnMap(tester);
    final table = Rect.fromCenter(
      center: const Offset(300, 380),
      width: 214,
      height: 214,
    );
    expect(card.overlaps(table), isFalse);
  });

  testWidgets('a card too tall for its room scrolls and leaves its seat',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1180, 820);
    addTearDown(tester.view.reset);
    const map = Size(760, 700);
    const at = Offset(380, 340);
    Future<Rect> place(Size map, Offset at) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox.fromSize(
              size: map,
              child: PickerBesideSeat(
                at: at,
                child: const SizedBox(
                    key: ValueKey<int>(1), width: 372, height: 400),
              ),
            ),
          ),
        ),
      );
      return tester.getRect(find.byKey(const ValueKey<int>(1)));
    }

    final card = await place(map, at);
    expect(card.contains(at), isFalse);
    expect(card.top, 340 + 56);
    expect(card.bottom, map.height - 12);
    // Under 240 there is too little room to read a card in.
    expect((await place(const Size(760, 420), const Offset(200, 210))).left,
        200 + 56);
  });

  testWidgets('the card that asks to remove a seat leaves it in view too',
      (tester) async {
    const at = Offset(400, 420);
    final map = await _layout(tester);
    final snapshot = _seat(at: at);
    map.emit(snapshot);
    await pumpToRest(tester);
    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);
    final seats = (snapshot['selection']! as Map<String, Object?>)['seats']!
        as List<Object?>;
    map.emitEvent('seat.retap', <String, Object?>{'seat': seats.first});
    await pumpToRest(tester);
    expect(find.text('Remove seat'), findsOneWidget);
    final card = _cardOnMap(tester);
    expect(card.contains(at), isFalse);
    expect(card.bottom, closeTo(at.dy - 56, .5));
    expect(card.center.dx, closeTo(at.dx, .5));
    // Beside its seat the map keeps its colours: no wash, no blur.
    expect(find.byType(PickerSpotlightGlass), findsNothing);
  });

  testWidgets('the wide card leaves its seat in view', (tester) async {
    const at = Offset(400, 420);
    final card = await _open(tester, at: at);
    expect(card.contains(at), isFalse);
    expect(card.bottom, closeTo(at.dy - 56, .5));
    expect(card.center.dx, closeTo(at.dx, .5));
  });

  testWidgets('a page that says no place gets the card in the middle',
      (tester) async {
    final card = await _open(tester);
    expect(card.center.dx, closeTo((1180 - 380) / 2, 40));
    expect(card.center.dy, closeTo(380, 60));
  });
}
