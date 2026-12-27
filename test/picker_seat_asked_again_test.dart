// A seat that was given back and tapped again is a new question.
//
// The answer used to outlive the seat: Cancel took the seat out of the
// selection and then marked it answered, so the next tap on it put it in the
// cart with no card. The page also merges the snapshots of one frame, so a
// removal and the tap that follows it can arrive as a single snapshot that
// never shows the seat gone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_seat_confirmation.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// How the page answers a removal.
enum _Reply {
  /// The seat is gone in the snapshot the reply carries.
  gone,

  /// One snapshot, newer than the removal, already has the seat again.
  tappedAgain,

  /// A reply that names no revision and carries no snapshot.
  bare,

  /// The page refuses.
  refused,
}

FakePickerMap _page(_Reply reply) {
  late final FakePickerMap map;
  map = FakePickerMap(
    bundle: nativeChromeBundle(),
    handler: (command, payload) async {
      final revision = map.revision + 1;
      if (command != 'picker.removeCartLine') {
        map.current = <String, Object?>{...map.current, 'revision': revision};
        return <String, Object?>{'revision': revision, 'snapshot': map.current};
      }
      switch (reply) {
        case _Reply.gone:
          map.current =
              pickerSnapshot(withSelection: false, revision: revision);
          return <String, Object?>{
            'revision': revision,
            'snapshot': map.current,
          };
        case _Reply.tappedAgain:
          map.current = pickerSnapshot(revision: revision + 1);
          return <String, Object?>{
            'revision': revision,
            'snapshot': map.current,
          };
        case _Reply.bare:
          return const <String, Object?>{'removed': true};
        case _Reply.refused:
          throw StateError('refused');
      }
    },
  );
  return map;
}

final Finder _card = find.byWidgetPredicate(
  (widget) =>
      widget is SeatLayerConfirmCard ||
      widget is SeatLayerPickerSeatConfirmation,
);

void main() {
  for (final wide in <bool>[false, true]) {
    group(wide ? 'the wide layout' : 'the phone layout', () {
      Future<(FakePickerMap, SeatLayerPickerController)> open(
        WidgetTester tester,
        _Reply reply,
      ) async {
        final map = _page(reply);
        addTearDown(map.dispose);
        final picker = SeatLayerPickerController(mapController: map);
        addTearDown(picker.dispose);
        useFakeWebViewPlatform();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = wide ? const Size(1180, 820) : phoneSize;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pickerHarness(
            map,
            SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
            controller: picker,
            options: SeatLayerPickerOptions(
              layout: wide
                  ? SeatLayerPickerLayoutMode.wide
                  : SeatLayerPickerLayoutMode.compact,
            ),
          ),
        );
        map.emit(pickerSnapshot());
        await pumpToRest(tester);
        expect(_card, findsOneWidget);
        await _cancel(tester);
        return (map, picker);
      }

      testWidgets('asks again after Cancel and one snapshot', (tester) async {
        final (map, picker) = await open(tester, _Reply.gone);
        expect(_card, findsNothing);

        map.emit(pickerSnapshot(revision: map.revision + 1));
        await pumpToRest(tester);

        expect(_card, findsOneWidget);
        expect(find.text('Add seat'), findsOneWidget);
        expect(picker.confirmedTicketCount, 0,
            reason: 'nothing joins the cart before the buyer has answered');
      });

      testWidgets('asks again when no snapshot showed the seat gone',
          (tester) async {
        final (_, picker) = await open(tester, _Reply.tappedAgain);

        expect(_card, findsOneWidget);
        expect(find.text('Add seat'), findsOneWidget);
        expect(picker.confirmedTicketCount, 0);
        // It is a card that can be answered, not the one that was.
        await tester.tap(find.text('Add seat'));
        await pumpToRest(tester);
        // It has said "Added", and now it goes.
        await pumpToRest(tester);
        expect(_card, findsNothing);
        expect(picker.confirmedTicketCount, 1);
      });

      testWidgets('asks again after a reply that names no revision',
          (tester) async {
        final (map, picker) = await open(tester, _Reply.bare);
        expect(_card, findsNothing,
            reason: 'the selection in hand is from before the removal');

        map.emit(pickerSnapshot(revision: map.revision + 1));
        await pumpToRest(tester);

        expect(_card, findsOneWidget);
        expect(picker.confirmedTicketCount, 0);
      });

      testWidgets('keeps the card when the page refuses to take the seat back',
          (tester) async {
        final (_, picker) = await open(tester, _Reply.refused);
        expect(_card, findsOneWidget);
        expect(picker.confirmedTicketCount, 0,
            reason: 'a seat the buyer refused is not theirs to pay for');
      });
    });
  }

  testWidgets('a card placed by the app asks again too', (tester) async {
    final map = _page(_Reply.gone);
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);
    expect(find.text('Add seat'), findsOneWidget);
    await _cancel(tester);
    expect(find.text('Add seat'), findsNothing);

    map.emit(pickerSnapshot(revision: map.revision + 1));
    await pumpToRest(tester);

    expect(find.text('Add seat'), findsOneWidget);
  });

  testWidgets('a double tap on the seat adds nothing by itself',
      (tester) async {
    final map = _page(_Reply.gone);
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        controller: picker,
      ),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);
    await _cancel(tester);

    // The second tap of the pair overtakes the snapshot of the first one.
    final again = pickerSnapshot(revision: map.revision + 1);
    final seats = (again['selection']! as Map<String, Object?>)['seats']!;
    map
      ..emitEvent(
        'seat.retap',
        <String, Object?>{'seat': (seats as List<Object?>).first},
      )
      ..emit(again);
    await pumpToRest(tester);

    expect(_card, findsOneWidget);
    expect(find.text('Add seat'), findsOneWidget);
    expect(picker.confirmedTicketCount, 0);
  });
}

Future<void> _cancel(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Cancel'));
  await pumpToRest(tester);
}
