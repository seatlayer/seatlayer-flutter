// A second tap on a seat already in the cart asks before it takes it back.
//
// It used to drop the seat in silence: the ring went, the cart emptied, the
// total moved, and nothing said so or offered the seat back.
// A buyer checking which seat they had picked lost it by looking at it.
//
// The runtime now KEEPS the seat and reports the tap as `seat.retap` instead,
// and the native chrome raises the same confirm card over it with Remove where
// Add seat was. Cancel, Back, Escape and the tap outside all keep the seat;
// only the primary button takes it, and it takes it down the same path the
// cart's own ✕ uses.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_cart_list.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_prompt_presentation.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _strings = SeatLayerPickerStrings();

Widget _layout() => SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {});

/// The seat as the runtime reports it back on a retap.
///
/// Lifted out of the fixture's own selection rather than written again here:
/// the payload the runtime sends is one `selection[]` entry, and a test that
/// hand-rolled a second shape would stop testing the one that arrives.
Map<String, Object?> _retapPayload() {
  final selection = pickerSnapshot()['selection']! as Map<String, Object?>;
  final seat = (selection['seats']! as List<Object?>).first!;
  return <String, Object?>{'seat': seat};
}

/// A picker with A-1 in the cart and answered for, and no card up.
Future<SeatLayerPickerController> _cartWithSeat(
  WidgetTester tester,
  FakePickerMap map, {
  SeatLayerPickerCallbacks callbacks = const SeatLayerPickerCallbacks(),
}) async {
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(map, _layout(), controller: picker, callbacks: callbacks),
  );
  map.emit(pickerSnapshot(sections: pickerSections()));
  await pumpToRest(tester);

  // The buyer answers the ADD card, which is what puts the seat in the cart
  // for good; everything below is about the tap after that.
  await tester.tap(find.text(_strings.addSeat));
  await pumpToRest(tester);
  expect(find.byType(SeatLayerConfirmCard), findsNothing);
  expect(picker.confirmedTicketCount, 1);
  map.calls.clear();
  return picker;
}

/// Every command except the sheet's own viewport-inset reporting.
Iterable<(String, Object?)> _inventoryCalls(FakePickerMap map) =>
    map.calls.where((call) => call.$1 != 'picker.setViewportInsets');

/// Long enough for a card to come in, while the page has not answered.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 8; frame++) {
    await tester.idle();
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  testWidgets('a retap raises the card asking to remove, and keeps the seat',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = await _cartWithSeat(tester, map);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);

    expect(picker.seatAwaitingRemoval?.label, 'A-1');
    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
    expect(find.text(_strings.removeSeat), findsOneWidget);
    expect(find.text(_strings.addSeat), findsNothing);
    // Still in the cart while the card asks. It is not a candidate — the
    // buyer already owns it — so it keeps its ticket and its money until the
    // question is actually answered.
    expect(picker.state.selection.single.label, 'A-1');
    expect(picker.confirmedTicketCount, 1);
    expect(picker.confirmedCartLines, hasLength(1));
    expect(picker.confirmedCartTotal, 25.0);
    // Asking is not doing: nothing has been sent to the runtime.
    // Inventory must be untouched. Inset reporting is not inventory: the fixed
    // sheet tells the runtime its band on open and takes it back on close.
    expect(_inventoryCalls(map), isEmpty);
  });

  testWidgets('Cancel keeps the seat and sends nothing', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = await _cartWithSeat(tester, map);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    await tester.tap(find.byTooltip(_strings.cancel));
    await pumpToRest(tester);

    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    expect(picker.seatAwaitingRemoval, isNull);
    expect(picker.state.selection.single.label, 'A-1');
    expect(picker.confirmedTicketCount, 1);
    // Inventory must be untouched. Inset reporting is not inventory: the fixed
    // sheet tells the runtime its band on open and takes it back on close.
    expect(_inventoryCalls(map), isEmpty);
  });

  testWidgets('the tap outside keeps the seat too', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = await _cartWithSeat(tester, map);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    // The scrim's press and Escape are one seam, and it is the seam that is
    // interesting here rather than where on the map the finger landed: a stray
    // press must never be the thing that empties someone's cart.
    tester
        .widget<PickerPromptTransition>(find.byType(PickerPromptTransition))
        .onDismiss!();
    await pumpToRest(tester);

    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    expect(picker.seatAwaitingRemoval, isNull);
    expect(picker.state.selection.single.label, 'A-1');
    // Inventory must be untouched. Inset reporting is not inventory: the fixed
    // sheet tells the runtime its band on open and takes it back on close.
    expect(_inventoryCalls(map), isEmpty);
  });

  testWidgets('Remove takes the seat back out, the way the cart ✕ does',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final told = <String>[];
    final picker = await _cartWithSeat(
      tester,
      map,
      callbacks: SeatLayerPickerCallbacks(
        onSeatSelected: (seat) => told.add('selected ${seat.label}'),
        onSeatRemoved: (label) => told.add('removed $label'),
      ),
    );

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    await tester.tap(find.text(_strings.removeSeat));
    await pumpToRest(tester);

    expect(
      map.callsTo('picker.removeCartLine').single.$2,
      <String, Object?>{'label': 'A-1'},
    );
    expect(picker.seatAwaitingRemoval, isNull);
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    expect(told, <String>['selected A-1', 'removed A-1']);
  });

  testWidgets('a cancelled question can be asked again', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = await _cartWithSeat(tester, map);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    await tester.tap(find.byTooltip(_strings.cancel));
    await pumpToRest(tester);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    expect(picker.seatAwaitingRemoval?.label, 'A-1');
    expect(find.text(_strings.removeSeat), findsOneWidget);
  });

  testWidgets('a seat that leaves the selection takes its question with it',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = await _cartWithSeat(tester, map);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    expect(picker.seatAwaitingRemoval, isNotNull);

    // Another device took it, or the buyer removed it from the tray.
    map.emit(pickerSnapshot(
      sections: pickerSections(),
      revision: 2,
      withSelection: false,
    ));
    await pumpToRest(tester);
    expect(picker.seatAwaitingRemoval, isNull);
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
  });

  group('two tickets taken out right after each other', () {
    /// A picker with A-1, A-2 and A-3 in the cart, whose page lets a ticket go
    /// only once it is told to.
    Future<(FakePickerMap, List<Completer<void>>)> threeInTheCart(
      WidgetTester tester,
    ) async {
      final left = <int>[1, 2, 3];
      final waits = <Completer<void>>[];
      late final FakePickerMap map;
      Map<String, Object?> now() {
        final snapshot = snapshotWithTicketCount(3, revision: map.revision + 1);
        bool stays(Object? one) =>
            left.any((number) => jsonEncode(one).contains('"A-$number"'));
        for (final (part, list) in <(String, String)>[
          ('cart', 'items'),
          ('selection', 'seats'),
        ]) {
          final fields = snapshot[part]! as Map<String, Object?>;
          fields[list] = (fields[list]! as List<Object?>).where(stays).toList();
        }
        return map.current = snapshot;
      }

      map = FakePickerMap(
        bundle: nativeChromeBundle(),
        handler: (command, payload) async {
          if (command == 'picker.removeCartLine') {
            final wait = Completer<void>();
            waits.add(wait);
            await wait.future;
            final label = (payload! as Map<String, Object?>)['label']!;
            left.removeWhere((number) => label == 'A-$number');
          }
          final snapshot = now();
          return <String, Object?>{
            'revision': map.revision,
            'snapshot': snapshot,
          };
        },
      );
      addTearDown(map.dispose);
      final picker = SeatLayerPickerController(mapController: map);
      addTearDown(picker.dispose);
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(
          map,
          _layout(),
          controller: picker,
          options: const SeatLayerPickerOptions(confirmSelection: false),
        ),
      );
      map.emit(now());
      await pumpToRest(tester);
      return (map, waits);
    }

    Future<void> pressAgain(
      WidgetTester tester,
      FakePickerMap map,
      int number,
    ) async {
      final seats = (snapshotWithTicketCount(3)['selection']!
          as Map<String, Object?>)['seats']! as List<Object?>;
      map.emitEvent(
        'seat.retap',
        <String, Object?>{'seat': seats[number - 1]},
      );
      await _settle(tester);
    }

    Iterable<Object?> sent(FakePickerMap map) => map
        .callsTo('picker.removeCartLine')
        .map((call) => (call.$2! as Map<String, Object?>)['label']);

    List<String> inCart(FakePickerMap map) => <String>[
          for (final line
              in SeatLayerPickerSnapshot.fromJson(map.current)!.cartLines)
            line.label,
        ];

    testWidgets('both go, by their crosses in the cart', (tester) async {
      final (map, waits) = await threeInTheCart(tester);
      await tester.tap(find.bySemanticsLabel(_strings.expandCart).first);
      await pumpToRest(tester);
      final crosses = find.descendant(
        of: find.byType(SeatLayerCartList),
        matching: find.widgetWithIcon(IconButton, Icons.close_rounded),
      );
      await tester.tap(crosses.at(0));
      await tester.tap(crosses.at(2));
      await _settle(tester);
      expect(sent(map), <String>['A-1']);
      waits.first.complete();
      await _settle(tester);
      expect(sent(map), <String>['A-1', 'A-3']);
      waits.last.complete();
      await pumpToRest(tester);
      expect(inCart(map), <String>['A-2']);
    });

    testWidgets('both go, by their cards', (tester) async {
      final (map, waits) = await threeInTheCart(tester);
      await pressAgain(tester, map, 1);
      await tester.tap(find.text(_strings.removeSeat));
      await _settle(tester);
      await pressAgain(tester, map, 2);
      await tester.tap(find.text(_strings.removeSeat).last);
      await _settle(tester);
      waits.first.complete();
      await _settle(tester);
      expect(sent(map), <String>['A-1', 'A-2']);
      waits.last.complete();
      await pumpToRest(tester);
      expect(inCart(map), <String>['A-3']);
      expect(find.byType(SeatLayerConfirmCard), findsNothing);
    });

    testWidgets('the card of the second stays when the first has gone',
        (tester) async {
      final (map, waits) = await threeInTheCart(tester);
      await pressAgain(tester, map, 1);
      await tester.tap(find.text(_strings.removeSeat));
      await _settle(tester);
      await pressAgain(tester, map, 2);
      waits.first.complete();
      await pumpToRest(tester);
      expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
      expect(inCart(map), <String>['A-2', 'A-3']);
    });
  });

  testWidgets('a read-only picker is never asked the question', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(
        map,
        _layout(),
        controller: picker,
        options: const SeatLayerPickerOptions(readOnly: true),
      ),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    map.emitEvent('seat.retap', _retapPayload());
    await pumpToRest(tester);
    expect(picker.seatAwaitingRemoval, isNull);
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
  });
}
