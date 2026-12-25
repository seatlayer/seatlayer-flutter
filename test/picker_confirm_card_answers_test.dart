import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_seat_confirmation.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/picker_strings_locales.g.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// The event with the 3D venue but no seat photograph: the way there stands
/// beside the answer.
Map<String, Object?> _with3D(Map<String, Object?> snapshot) =>
    <String, Object?>{
      ...snapshot,
      'features': <String, Object?>{'bestAvailable': true, 'venue3d': true},
    };

/// A selection that is a booth rather than a seat: the answer is `Select`.
Map<String, Object?> _booth() {
  final snapshot = pickerSnapshot();
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  selection['seats'] = (selection['seats']! as List<Object?>)
      .map((item) => <String, Object?>{
            ...item! as Map<String, Object?>,
            'objectType': 'booth',
          })
      .toList();
  return <String, Object?>{...snapshot, 'selection': selection};
}

void main() {
  group('the answers', () {
    void narrow(WidgetTester tester, double width) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    // Every language the picker speaks, at text 2.0, on the narrowest phones.
    for (final width in <double>[320, 390]) {
      testWidgets('no word is cut in any language at ${width.toInt()}',
          (tester) async {
        narrow(tester, width);
        final cut = <String>[];
        for (final entry in <MapEntry<String, SeatLayerPickerStrings>>[
          const MapEntry('en', SeatLayerPickerStrings()),
          ...seatLayerPickerStringsByLocale.entries,
        ]) {
          for (final question in <String>['add', 'select', 'remove']) {
            final name = '${entry.key} $question';
            final map = FakePickerMap();
            await tester.pumpWidget(pickerHarness(
              map,
              SeatLayerConfirmCard(
                key: ValueKey(name),
                mode: question == 'remove'
                    ? SeatLayerConfirmCardMode.remove
                    : SeatLayerConfirmCardMode.add,
              ),
              options: SeatLayerPickerOptions(strings: entry.value),
            ));
            map.emit(
              _with3D(question == 'select' ? _booth() : pickerSnapshot()),
            );
            await pumpToRest(tester);
            if (find.byTooltip(entry.value.cancel).evaluate().isEmpty) {
              cut.add('$name: no way out');
            }
            for (final words in find.byType(RichText).evaluate()) {
              final text = words.renderObject! as RenderParagraph;
              if (text.didExceedMaxLines) {
                cut.add('$name: "${text.text.toPlainText()}" cut');
              }
            }
            if (tester.takeException() case final error?) {
              cut.add('$name: $error');
            }
            map.dispose();
          }
        }
        expect(cut, isEmpty);
      });
    }

    testWidgets('answers that do not fit beside each other stack',
        (tester) async {
      narrow(tester, 320);
      final map = FakePickerMap();
      addTearDown(map.dispose);
      const long = SeatLayerPickerStrings(addSeat: 'Put this seat in my cart');

      await tester.pumpWidget(pickerHarness(
        map,
        const SeatLayerConfirmCard(),
        options: const SeatLayerPickerOptions(strings: long),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      // The answer keeps its place at the foot, under the thumb.
      final look = tester.getRect(find.text(long.lookAround));
      final primary = tester.getRect(find.text(long.addSeat));
      expect(look.bottom, lessThan(primary.top));
    });

    testWidgets('a right-to-left card reads from the right', (tester) async {
      usePhoneSurface(tester);
      final map = FakePickerMap();
      addTearDown(map.dispose);

      await tester.pumpWidget(pickerHarness(
        map,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SeatLayerConfirmCard(),
        ),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      final name = tester.getRect(find.text('Row A, seat 1'));
      expect(tester.getRect(find.text('€25')).right, lessThan(name.left + 1));
      expect(
        tester.getRect(find.byTooltip('Cancel')).center.dx,
        lessThan(name.center.dx),
      );
      expect(
        tester.getRect(find.text('Look around')).left,
        greaterThan(tester.getRect(find.text('Add seat')).right),
      );
    });
  });

  /// Answers a new ticket type as the page does: with the seat in it.
  Future<Object?> Function(String, Object?) childTaken() {
    final adult = tieredSeatSnapshot();
    final selection = adult['selection']! as Map<String, Object?>;
    final seat =
        (selection['seats']! as List<Object?>).single! as Map<String, Object?>;
    return (command, payload) async => command == 'picker.setSeatTier'
        ? <String, Object?>{
            'revision': 99,
            'snapshot': <String, Object?>{
              ...adult,
              'revision': 99,
              'selection': <String, Object?>{
                ...selection,
                'seats': <Object?>[
                  <String, Object?>{...seat, 'tierId': 'child', 'price': 60.0},
                ],
              },
            },
          }
        : null;
  }

  for (final (layout, card) in <(String, Widget)>[
    ('phone', const SeatLayerConfirmCard()),
    ('wide', const SeatLayerPickerSeatConfirmation()),
  ]) {
    testWidgets('the $layout card hands over the seat in the chosen type',
        (tester) async {
      final map = FakePickerMap(handler: childTaken());
      addTearDown(map.dispose);
      usePhoneSurface(tester);
      final selected = <SelectedSeat>[];

      await tester.pumpWidget(
        pickerHarness(
          map,
          card,
          callbacks: SeatLayerPickerCallbacks(onSeatSelected: selected.add),
        ),
      );
      map.emit(tieredSeatSnapshot());
      await pumpToRest(tester);

      await tester.tap(find.text('Child'));
      await tester.pump();
      await tester.tap(find.text('Add seat'));
      await pumpToRest(tester);

      expect(selected.single.id, 'seat-a-1');
      expect(selected.single.tierId, 'child');
      expect(selected.single.price, 60);
    });
  }
}
