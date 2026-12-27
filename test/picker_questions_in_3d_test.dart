// Every question the picker asks over the map is asked over the 3D scene too,
// on a phone and on a tablet, and none of them washes the scene out.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/seat_layer_picker.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_prompt_presentation.dart';
import 'package:seatlayer/src/picker/picker_prompts.dart';
import 'package:seatlayer/src/picker/picker_seat_card_placement.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const Map<String, Object?> _standing = <String, Object?>{
  'id': 'floor',
  'label': 'Floor',
  'available': 40,
  'price': 30,
  'currency': 'EUR',
};

/// [snapshot] seen from inside the 3D venue.
Map<String, Object?> _in3D(Map<String, Object?> snapshot, {String? from}) =>
    <String, Object?>{
      ...snapshot,
      'map': <String, Object?>{
        ...snapshot['map']! as Map<String, Object?>,
        'buyerView': 'venue3d',
        if (from != null) 'view3dTargetSeatId': from,
      },
    };

Map<String, Object?> _table() {
  final snapshot = pickerSnapshot();
  final selection = <String, Object?>{
    ...snapshot['selection']! as Map<String, Object?>,
  };
  selection['seats'] = <Object?>[
    <String, Object?>{
      ...(selection['seats']! as List<Object?>).first! as Map<String, Object?>,
      'objectType': 'table',
      'bookingMode': 'variable',
      'minOccupancy': 2,
      'maxOccupancy': 6,
    },
  ];
  return <String, Object?>{...snapshot, 'selection': selection};
}

void main() {
  group('a seat pressed under its card', () {
    Future<FakePickerMap> asked(
      WidgetTester tester, {
      bool can = true,
      bool in3D = true,
      bool wide = false,
    }) async {
      final map = FakePickerMap(
        bundle: nativeChromeBundle(
          capabilities: <String>[
            'native-chrome-contract-v1',
            'viewport-insets-v1',
            if (can) 'seat-over-card-3d-v1',
          ],
          commands: const <String>[
            'picker.setThemeMode',
            'picker.setViewportInsets',
            'picker.frameSeat',
          ],
        ),
      );
      addTearDown(map.dispose);
      useFakeWebViewPlatform();
      usePhoneSurface(tester);
      if (wide) tester.view.physicalSize = const Size(1180, 820);
      await tester.pumpWidget(
        pickerHarness(
          map,
          SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
          options: SeatLayerPickerOptions(
            layout: wide
                ? SeatLayerPickerLayoutMode.wide
                : SeatLayerPickerLayoutMode.compact,
          ),
        ),
      );
      map.emit(in3D ? _in3D(pickerSnapshot()) : pickerSnapshot());
      await pumpToRest(tester);
      // It waits for the map to hold still across two frames.
      await tester.pump();
      await pumpToRest(tester);
      return map;
    }

    for (final wide in <bool>[false, true]) {
      testWidgets(
          'comes out over it: the page hears what the card covers, once, on a ${wide ? 'tablet' : 'phone'}',
          (tester) async {
        final map = await asked(tester, wide: wide);
        final scene = tester.getRect(find.byType(SeatLayerPickerMap));
        final card = tester.getRect(
          find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
        );

        final said = map.callsTo('picker.frameSeat').single.$2;
        expect(said, <String, Object?>{
          'seatId': 'seat-a-1',
          'covered': closeTo(
            scene.bottom - card.top + seatLayerConfirmCardSeatGap,
            1,
          ),
        });

        // Nothing new to say on a snapshot that changes nothing of it.
        map.emit(_in3D(pickerSnapshot(revision: 9)));
        await pumpToRest(tester);
        expect(map.callsTo('picker.frameSeat'), hasLength(1));

        // Again for the view from the seat, and when the buyer is back.
        map.emit(_in3D(pickerSnapshot(revision: 10), from: 'seat-a-1'));
        await pumpToRest(tester);
        await tester.pump();
        await pumpToRest(tester);
        final looking = map.callsTo('picker.frameSeat').last.$2! as Map;
        expect(looking['seatId'], 'seat-a-1');
        expect(looking['covered'], greaterThan(0));
        final heard = map.callsTo('picker.frameSeat').length;
        expect(heard, greaterThan(1));
        map.emit(_in3D(pickerSnapshot(revision: map.revision + 1)));
        await pumpToRest(tester);
        await tester.pump();
        await pumpToRest(tester);
        expect(map.callsTo('picker.frameSeat').last.$2, said);
        expect(map.callsTo('picker.frameSeat').length, greaterThan(heard));
      });
    }

    testWidgets('stays where it is on a page that cannot do it',
        (tester) async {
      final map = await asked(tester, can: false);
      expect(map.callsTo('picker.frameSeat'), isEmpty);
    });

    testWidgets('is lifted by the map on the map', (tester) async {
      final map = await asked(tester, in3D: false);
      final said = map.callsTo('picker.frameSeat');
      expect(said, isNotEmpty);
      expect(said.every((call) => !(call.$2! as Map).containsKey('covered')),
          isTrue);
    });
  });

  for (final wide in <bool>[false, true]) {
    group(wide ? 'on a tablet' : 'on a phone', () {
      late FakePickerMap map;
      late SeatLayerPickerController picker;

      Future<void> open(
        WidgetTester tester,
        Map<String, Object?> snapshot,
      ) async {
        map = FakePickerMap(bundle: nativeChromeBundle());
        addTearDown(map.dispose);
        picker = SeatLayerPickerController(mapController: map);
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
        map.emit(_in3D(snapshot));
        await pumpToRest(tester);
      }

      Color wash(WidgetTester tester) => tester
          .widget<PickerPromptTransition>(find.byType(PickerPromptTransition))
          .scrimColor;

      testWidgets('a seat is asked about at the foot of the scene',
          (tester) async {
        await open(tester, pickerSnapshot());

        expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
        expect(picker.confirmedTicketCount, 0);
        expect(wash(tester).a, 0);
        final scene = tester.getRect(
          find.byKey(
            const ValueKey<String>('seatlayer-picker-prompt-transition'),
          ),
        );
        final card = tester.getRect(
          find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
        );
        expect(card.top, greaterThan(scene.center.dy));
        expect(card.bottom, lessThanOrEqualTo(scene.bottom));

        await tester.tap(find.text('Add seat'));
        await pumpToRest(tester);
        expect(find.byType(SeatLayerConfirmCard), findsNothing);
        expect(picker.confirmedTicketCount, 1);
      });

      testWidgets('a tap beside the card gives the seat back', (tester) async {
        await open(tester, pickerSnapshot());
        final scene = tester.getRect(
          find.byKey(
            const ValueKey<String>('seatlayer-picker-prompt-transition'),
          ),
        );
        await tester.tapAt(scene.centerLeft + const Offset(20, 0));
        await pumpToRest(tester);
        expect(map.callsTo('picker.removeCartLine'), hasLength(1));
        expect(find.byType(SeatLayerConfirmCard), findsNothing);
      });

      testWidgets(
          'one press on "Back to venue" goes back and the question stays',
          (tester) async {
        final snapshot = _in3D(pickerSnapshot());
        (snapshot['map']! as Map<String, Object?>)['view3dTargetSeatId'] =
            'seat-a-1';
        await open(tester, snapshot);
        expect(find.byType(SeatLayerConfirmCard), findsOneWidget);

        await tester.tapAt(tester.getCenter(find.text('Back to venue')));
        await pumpToRest(tester);
        expect(
          map.callsTo('picker.setBuyerView').single.$2,
          <String, Object?>{'view': 'venue3d', 'resetView': true},
        );
        expect(map.callsTo('picker.removeCartLine'), isEmpty);
        expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
      });

      testWidgets('a seat of the cart gets its Remove question',
          (tester) async {
        await open(tester, pickerSnapshot());
        await tester.tap(find.text('Add seat'));
        await pumpToRest(tester);
        final seats = (pickerSnapshot()['selection']!
            as Map<String, Object?>)['seats']! as List<Object?>;
        map.emitEvent('seat.retap', <String, Object?>{'seat': seats.first});
        await pumpToRest(tester);

        expect(
          tester
              .widget<SeatLayerConfirmCard>(find.byType(SeatLayerConfirmCard))
              .mode,
          SeatLayerConfirmCardMode.remove,
        );
        expect(wash(tester).a, 0);
      });

      testWidgets('a standing area asks how many', (tester) async {
        await open(tester, pickerSnapshot(withSelection: false));
        map.emitStandingTap(GAArea.fromJson(_standing)!);
        await pumpToRest(tester);

        expect(
          find.byType(SeatLayerPickerGeneralAdmissionPrompt),
          findsOneWidget,
        );
        expect(wash(tester).a, 0);
      });

      testWidgets('a table asks for its guests', (tester) async {
        await open(tester, _table());

        // On the seat card, as over the map.
        expect(find.byType(SeatLayerPickerTablePrompt), findsNothing);
        expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
        expect(wash(tester).a, 0);
      });
    });
  }
}
