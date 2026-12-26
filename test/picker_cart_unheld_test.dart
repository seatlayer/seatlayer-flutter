// A seat the buyer chooses while a hold is running is in the cart, but nobody
// keeps it for them yet: the button counts it and its outline is dashed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_cart_rows.dart';
import 'package:seatlayer/src/picker/picker_dashed_outline.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// Seats of row A and one of row B. [held] says for each whether it is on the
/// hold, which [owner] owns.
Map<String, Object?> _cart({
  required List<bool?> held,
  String? owner = 'picker',
  int revision = 2,
}) {
  final snapshot = snapshotWithTicketCount(held.length, revision: revision);
  final cart = snapshot['cart']! as Map<String, Object?>;
  final items = (cart['items']! as List<Object?>).cast<Map<String, Object?>>();
  cart['items'] = <Object?>[
    for (final (index, on) in held.indexed)
      <String, Object?>{
        ...items[index],
        'sectionLabel': 'Stalls',
        'rowLabel': index == held.length - 1 ? 'B' : 'A',
        'seatNumber': '${index + 1}',
        if (on != null) 'held': on,
      },
  ];
  snapshot['hold'] = <String, Object?>{
    'active': owner != null,
    'expiresAt': owner == null ? null : 1999999999000.0,
    'ownership': owner,
  };
  return snapshot;
}

Future<FakePickerMap> _pump(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  Widget child = const SeatLayerCartList(),
  SeatLayerPickerController? controller,
  FakePickerMap? on,
}) async {
  final map = on ?? FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Align(alignment: Alignment.bottomCenter, child: child),
      controller: controller,
    ),
  );
  map.emit(snapshot);
  await tester.pumpAndSettle();
  return map;
}

/// The numbers of the chips and the names of the cards with a dashed outline.
List<String> _dashed(WidgetTester tester) => <String>[
      for (final element in find
          .byWidgetPredicate(
            (widget) => switch (widget) {
              Container(decoration: ShapeDecoration(:final shape)) =>
                shape is PickerDashedOutline,
              _ => false,
            },
          )
          .evaluate())
        element.size!.width < 100 ? 'chip' : 'card',
    ];

void main() {
  testWidgets('a seat chosen after the picker held the others is dashed',
      (tester) async {
    final map =
        await _pump(tester, _cart(held: <bool?>[true, true, false, false]));
    expect(find.byType(PickerCartRowCard), findsOneWidget);
    expect(_dashed(tester), <String>['chip', 'card']);
    // The next hold keeps all of them.
    map.emit(_cart(held: <bool?>[true, true, true, true], revision: 3));
    await tester.pumpAndSettle();
    expect(_dashed(tester), isEmpty);
  });

  testWidgets('and in a row that lists its seats the line over it is',
      (tester) async {
    final snapshot = _cart(held: <bool?>[true, false, false, true]);
    final selection = snapshot['selection']! as Map<String, Object?>;
    final seats =
        (selection['seats']! as List<Object?>).cast<Map<String, Object?>>();
    seats.first['commercial'] = <String, Object?>{
      'note': 'A pillar on the left',
    };
    await _pump(tester, snapshot);
    expect(_dashed(tester), isEmpty);
    expect(find.byType(PickerDashedLine), findsNWidgets(2));
  });

  testWidgets('without a hold, and with a page that does not say, none is',
      (tester) async {
    final map = await _pump(
      tester,
      _cart(held: <bool?>[null, null, null], owner: null),
    );
    expect(_dashed(tester), isEmpty);
    map.emit(_cart(held: <bool?>[null, null, null], revision: 3));
    await tester.pumpAndSettle();
    expect(_dashed(tester), isEmpty);
  });

  testWidgets('with a hold of the app the lock is on the held seats only',
      (tester) async {
    await _pump(
      tester,
      _cart(held: <bool?>[true, true, false, false], owner: 'host'),
    );
    // Two held seats on one card, and the new one of their row beside it.
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
    expect(find.byType(PickerCartRowCard), findsOneWidget);
    expect(find.byType(SeatLayerCartCard), findsNWidgets(2));
    expect(_dashed(tester), isEmpty);
  });

  testWidgets('the button says how many are not on the hold yet',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    await _pump(
      tester,
      _cart(held: <bool?>[true, true, false, false]),
      on: map,
      controller: picker,
      child: SeatLayerCartSheet(
        expanded: false,
        onExpandedChanged: (_) {},
        onCheckout: (_) async {},
      ),
    );
    expect(picker.unheldTicketCount, 2);
    expect(find.textContaining('Secure 2 more'), findsOneWidget);
    map.emit(_cart(held: <bool?>[true, true, true, true], revision: 3));
    await tester.pumpAndSettle();
    expect(picker.unheldTicketCount, 0);
    expect(find.textContaining('Secure'), findsNothing);
    map.emit(
      _cart(held: <bool?>[null, null, null], owner: null, revision: 4),
    );
    await tester.pumpAndSettle();
    expect(picker.unheldTicketCount, 0);
  });
}
