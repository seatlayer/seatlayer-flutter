// The clear circle behind the seat card follows the runtime's own report of
// where the seat is.
//
// `selection[].screenPoint` is computed when a snapshot is built, and the page
// moves the map without building one: the card's own lift, a re-frame after a
// resize or new insets, a glide still under way. Counting the lift's pans on
// top of the snapshot's point missed every move the page made by itself. A
// runtime with `seat-focus-point-v1` sends `picker.focusPoint` on every camera
// frame while a seat is focused, and the hole is cut there.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_prompt_presentation.dart';
import 'package:seatlayer/src/picker/picker_seat_lift.dart';
import 'package:seatlayer/src/picker/picker_selection_focus.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _strings = SeatLayerPickerStrings();
const String _seatId = 'seat-a-1';

Widget _layout() => SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {});

BundleInfo _bundle({bool focusPoints = true}) => nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (focusPoints) seatLayerSeatFocusPointCapability,
      ],
      commands: const <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.frameSeat',
        'picker.setSelectionFocus',
      ],
    );

/// A runtime that pans the seat 120 px up once, then reports it settled.
FakePickerMap _map({bool focusPoints = true}) {
  var panned = false;
  return FakePickerMap(
    bundle: _bundle(focusPoints: focusPoints),
    handler: (command, payload) async {
      if (command != seatLayerFrameSeatCommand) return null;
      final answer = <String, Object?>{
        'dy': panned ? 0.0 : -120.0,
        'gestures': 2,
      };
      panned = true;
      return answer;
    },
  );
}

/// The fixture's snapshot, with the runtime reporting where it drew A-1.
Map<String, Object?> _seatDrawnAt(double x, double y) {
  final snapshot = pickerSnapshot(sections: pickerSections());
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  final seats = (selection['seats']! as List<Object?>)
      .map((seat) => Map<String, Object?>.from(seat! as Map<String, Object?>))
      .toList();
  seats.first['screenPoint'] = <String, Object?>{'x': x, 'y': y};
  selection['seats'] = seats;
  return <String, Object?>{...snapshot, 'selection': selection};
}

/// A mounted phone picker with the ADD card up over A-1, drawn at (195, 500)
/// and lifted 120 px.
Future<SeatLayerPickerController> _cardUp(
  WidgetTester tester,
  FakePickerMap map,
) async {
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
  map.emit(_seatDrawnAt(195, 500));
  await pumpToRest(tester);
  // The lift waits for the map to hold still across two frames.
  await tester.pump();
  await pumpToRest(tester);
  return picker;
}

/// The page reports a point, and the picker draws it: one turn to hear it, and
/// one frame.
Future<void> _point(
  WidgetTester tester,
  FakePickerMap map,
  double x,
  double y, {
  String seatId = _seatId,
}) async {
  map.emitEvent(
    seatLayerFocusPointEvent,
    <String, Object?>{'seatId': seatId, 'x': x, 'y': y},
  );
  await tester.pump();
  await tester.pump();
}

/// The centre of the clear hole the glass is drawing.
Offset _hole(WidgetTester tester) =>
    tester.widget<PickerSpotlightHole>(find.byType(PickerSpotlightHole)).at;

void main() {
  group('seatLayerFocusPointFor', () {
    test('reads the point for the seat it names', () {
      expect(
        seatLayerFocusPointFor(
          <String, Object?>{'seatId': 's1', 'x': 10, 'y': 20.5},
          's1',
        ),
        const Offset(10, 20.5),
      );
    });

    test('is null for another seat, or for anything but a whole point', () {
      for (final payload in <Object?>[
        <String, Object?>{'seatId': 's2', 'x': 10, 'y': 20},
        <String, Object?>{'x': 10, 'y': 20},
        <String, Object?>{'seatId': 's1', 'y': 20},
        <String, Object?>{'seatId': 's1', 'x': double.nan, 'y': 20},
        <String, Object?>{'seatId': 's1', 'x': 10, 'y': double.infinity},
        <String, Object?>{'seatId': 's1', 'x': '10', 'y': 20},
        null,
        'picker.focusPoint',
      ]) {
        expect(seatLayerFocusPointFor(payload, 's1'), isNull,
            reason: '$payload');
      }
    });
  });

  testWidgets(
      'a reported point moves the hole, with no snapshot and no frameSeat',
      (tester) async {
    final map = _map();
    addTearDown(map.dispose);
    await _cardUp(tester, map);
    // Before the first point: the snapshot's point plus the lift.
    expect(_hole(tester), const Offset(195, 380));
    final frames = map.callsTo(seatLayerFrameSeatCommand).length;

    // The page re-framed on its own: the seat is 80 px higher than the lift's
    // count says. Nothing but the point reports it.
    await _point(tester, map, 195, 300);
    expect(_hole(tester), const Offset(195, 300));

    await _point(tester, map, 190, 262.5);
    expect(_hole(tester), const Offset(190, 262.5));
    expect(map.callsTo(seatLayerFrameSeatCommand), hasLength(frames));
  });

  testWidgets('a point rebuilds the glass, not the layout', (tester) async {
    final map = _map();
    addTearDown(map.dispose);
    final picker = await _cardUp(tester, map);
    final transition = tester
        .widget<PickerPromptTransition>(find.byType(PickerPromptTransition));
    var notified = 0;
    picker.addListener(() => notified++);

    await _point(tester, map, 195, 300);

    expect(_hole(tester), const Offset(195, 300));
    expect(notified, 0);
    expect(
      tester.widget<PickerPromptTransition>(
        find.byType(PickerPromptTransition),
      ),
      same(transition),
    );
  });

  testWidgets("another seat's point is ignored", (tester) async {
    final map = _map();
    addTearDown(map.dispose);
    await _cardUp(tester, map);

    await _point(tester, map, 10, 10, seatId: 'seat-b-2');

    expect(_hole(tester), const Offset(195, 380));
  });

  testWidgets("an earlier card's point is not used for the next one",
      (tester) async {
    final map = _map();
    addTearDown(map.dispose);
    final picker = await _cardUp(tester, map);
    await _point(tester, map, 195, 300);
    expect(_hole(tester), const Offset(195, 300));

    await tester.tap(find.text(_strings.addSeat));
    await pumpToRest(tester);
    expect(find.byType(PickerSpotlightHole), findsNothing);

    // The same seat, asked about again after the map has moved: the old point
    // is where it was, not where it is.
    final selection = _seatDrawnAt(195, 500)['selection']! as Map;
    map.emitEvent(
      'seat.retap',
      <String, Object?>{'seat': (selection['seats']! as List).first},
    );
    await pumpToRest(tester);
    expect(picker.seatAwaitingRemoval?.id, _seatId);
    final anchor = tester
        .widget<PickerPromptTransition>(find.byType(PickerPromptTransition))
        .anchor;
    expect(anchor, isNotNull);
    expect(_hole(tester), anchor);
    expect(_hole(tester), isNot(const Offset(195, 300)));

    await _point(tester, map, 195, 410);
    expect(_hole(tester), const Offset(195, 410));
  });

  testWidgets('a runtime without the capability keeps the lift sum',
      (tester) async {
    final map = _map(focusPoints: false);
    addTearDown(map.dispose);
    await _cardUp(tester, map);

    await _point(tester, map, 195, 300);

    expect(_hole(tester), const Offset(195, 380));
  });

  group("the remove card's glass", () {
    /// Add A-1, then tap it again. The runtime reports the second tap with
    /// the seat and no `screenPoint`.
    Future<SeatLayerPickerController> retapped(
      WidgetTester tester,
      FakePickerMap map,
    ) async {
      final picker = await _cardUp(tester, map);
      await tester.tap(find.text(_strings.addSeat));
      await pumpToRest(tester);
      final selection = _seatDrawnAt(195, 500)['selection']! as Map;
      final seat = Map<String, Object?>.from(
        (selection['seats']! as List).first as Map<String, Object?>,
      )..remove('screenPoint');
      map.emitEvent('seat.retap', <String, Object?>{'seat': seat});
      await pumpToRest(tester);
      expect(picker.seatAwaitingRemoval?.id, _seatId);
      expect(picker.seatAwaitingRemoval?.screenPoint, isNull);
      return picker;
    }

    testWidgets('is cut where the selection drew the seat', (tester) async {
      final map = _map(focusPoints: false);
      addTearDown(map.dispose);
      await retapped(tester, map);

      final anchor = tester
          .widget<PickerPromptTransition>(find.byType(PickerPromptTransition))
          .anchor;
      expect(anchor?.dx, 195);
      expect(_hole(tester), anchor);
    });

    testWidgets("follows the runtime's point for its seat", (tester) async {
      final map = _map();
      addTearDown(map.dispose);
      await retapped(tester, map);

      await _point(tester, map, 195, 410);

      expect(_hole(tester), const Offset(195, 410));
    });
  });
}
