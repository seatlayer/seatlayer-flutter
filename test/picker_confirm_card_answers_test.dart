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

/// The event with the 3D venue but no seat photograph: the 3D square stands
/// in the answers' row.
Map<String, Object?> _with3D(Map<String, Object?> snapshot) =>
    <String, Object?>{
      ...snapshot,
      'features': <String, Object?>{'bestAvailable': true, 'venue3d': true},
      'seatViewThumb': null,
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
    test('Cancel keeps its 34% where its word fits', () {
      final answers = seatLayerAnswerLayout(
        available: 290,
        reservedFor3d: 0,
        cancelLabel: 44,
        primaryLabel: 58,
      );
      expect(answers.stacked, isFalse);
      expect(answers.cancelWidth, 290 * .34);
    });

    test('Cancel takes the width its word needs', () {
      // "Abbrechen" at 1.3: 92 of word and 24 of padding, over a share of
      // 98.6, with the 3D square in the row.
      final answers = seatLayerAnswerLayout(
        available: 290,
        reservedFor3d: 57.2 + 8,
        cancelLabel: 91.4,
        primaryLabel: 60,
      );
      expect(answers.stacked, isFalse);
      expect(answers.cancelWidth, 116);
    });

    test('the primary answer shrinks to 70% before the answers stack', () {
      // 290 less 98.6 for Cancel and 8 leaves 183.4: a 190-point word needs
      // 47 + 133 and fits; a 200-point one needs 47 + 140 and does not.
      expect(
        seatLayerAnswerLayout(
          available: 290,
          reservedFor3d: 0,
          cancelLabel: 44,
          primaryLabel: 190,
        ).stacked,
        isFalse,
      );
      expect(
        seatLayerAnswerLayout(
          available: 290,
          reservedFor3d: 0,
          cancelLabel: 44,
          primaryLabel: 200,
        ).stacked,
        isTrue,
      );
    });

    // Every language the picker speaks, at text 2.0, on the narrowest
    // phones: Cancel is never cut, and the primary answer never shrinks
    // below 70%.
    for (final width in <double>[320, 390]) {
      for (final threeD in <bool>[true, false]) {
        testWidgets(
            'no answer is cut in any language at ${width.toInt()} '
            '${threeD ? 'with' : 'without'} the 3D square', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 760);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final cut = <String>[];
          for (final entry in <MapEntry<String, SeatLayerPickerStrings>>[
            const MapEntry('en', SeatLayerPickerStrings()),
            ...seatLayerPickerStringsByLocale.entries,
          ]) {
            for (final question in <String>['add', 'select', 'remove']) {
              final map = FakePickerMap();
              await tester.pumpWidget(pickerHarness(
                map,
                SeatLayerConfirmCard(
                  key: ValueKey('${entry.key} $question'),
                  mode: question == 'remove'
                      ? SeatLayerConfirmCardMode.remove
                      : SeatLayerConfirmCardMode.add,
                ),
                options: SeatLayerPickerOptions(strings: entry.value),
              ));
              final snapshot =
                  question == 'select' ? _booth() : pickerSnapshot();
              map.emit(<String, Object?>{
                ...snapshot,
                'features': <String, Object?>{
                  'bestAvailable': true,
                  if (threeD) 'venue3d': true,
                },
                'seatViewThumb': null,
              });
              await pumpToRest(tester);
              final name = '${entry.key} $question';
              final cancel = find.text(entry.value.cancel);
              if (cancel.evaluate().isEmpty) {
                cut.add('$name: no Cancel');
              } else if (tester
                  .renderObject<RenderParagraph>(cancel.first)
                  .didExceedMaxLines) {
                cut.add('$name: "${entry.value.cancel}" cut');
              }
              final fitted = find.descendant(
                of: find.byType(FittedBox),
                matching: find.byType(Text),
              );
              for (final element in fitted.evaluate()) {
                final word = tester.getSize(find.byWidget(element.widget));
                final box = tester.getSize(find.ancestor(
                  of: find.byWidget(element.widget),
                  matching: find.byType(FittedBox),
                ).first);
                if (box.width < word.width * seatLayerPrimaryMinimumScale - .5) {
                  cut.add('$name: primary at ${box.width / word.width}');
                }
              }
              map.dispose();
            }
          }
          expect(cut, isEmpty);
        });
      }
    }

    testWidgets('long answers stack, the primary answer on top', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 760);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = FakePickerMap();
      addTearDown(map.dispose);
      final german = SeatLayerPickerStrings.forLocale(const Locale('de'));

      await tester.pumpWidget(pickerHarness(
        map,
        const SeatLayerConfirmCard(),
        options: SeatLayerPickerOptions(strings: german),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      final cancel = tester.getRect(find.text(german.cancel));
      final primary = tester.getRect(find.text(german.addSeat));
      expect(primary.bottom, lessThan(cancel.top));
    });

    testWidgets('a stacked row reads from the right in a right-to-left card',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 760);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = FakePickerMap();
      addTearDown(map.dispose);
      final german = SeatLayerPickerStrings.forLocale(const Locale('de'));

      await tester.pumpWidget(pickerHarness(
        map,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SeatLayerConfirmCard(),
        ),
        options: SeatLayerPickerOptions(strings: german),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      final cancel = tester.getRect(find.text(german.cancel));
      final square = tester.getRect(find.text(german.venue3D));
      final primary = tester.getRect(find.text(german.addSeat));
      expect(primary.bottom, lessThan(cancel.top));
      // The square stands in front of Cancel, which in a right-to-left card
      // is on its right.
      expect(square.left, greaterThan(cancel.right));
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
