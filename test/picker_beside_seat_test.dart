// The wide layout's seat card stands beside the seat it asks about and never
// covers it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_beside_seat.dart';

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

Future<Rect> _open(WidgetTester tester, {Offset? at}) async {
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
  map.emit(_seat(at: at));
  await pumpToRest(tester);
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
