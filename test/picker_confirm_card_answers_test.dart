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
    // 310 of row: 52 for the square that closes the card and its gap, 44 for
    // a square of the same size, and an action 113 wide with its words.
    ({bool stacked, bool words}) layout(double primary, {double? action}) =>
        seatLayerAnswerLayout(
          available: 310,
          squares: 52,
          square: 44,
          action: action,
          primary: primary,
        );

    test('the way into 3D keeps its words beside a primary at full size', () {
      // 310 less 52 and 121 leaves 137: 47 and a word of 90.
      expect(layout(90, action: 113), (stacked: false, words: true));
      expect(layout(91, action: 113), (stacked: false, words: false));
    });

    test('the primary answer shrinks to 70% before the answers stack', () {
      // Beside two squares 206 is left: 47 and 159, or 227 at 70%.
      expect(layout(227, action: 113), (stacked: false, words: false));
      expect(layout(228, action: 113), (stacked: true, words: true));
      // Beside one square 258: 47 and 211, or 301 at 70%.
      expect(layout(301), (stacked: false, words: false));
      expect(layout(302), (stacked: true, words: false));
    });

    // Every language the picker speaks, at text 2.0, on the narrowest
    // phones: no action beside the primary answer is cut, and the primary
    // answer never shrinks below 70%.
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
              if (find.byTooltip(entry.value.cancel).evaluate().isEmpty) {
                cut.add('$name: no Cancel');
              }
              for (final venue
                  in find.text(entry.value.seeItIn3D).evaluate()) {
                if ((venue.renderObject! as RenderParagraph)
                    .didExceedMaxLines) {
                  cut.add('$name: "${entry.value.seeItIn3D}" cut');
                }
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
      const long = SeatLayerPickerStrings(addSeat: 'Put this seat in my cart');

      await tester.pumpWidget(pickerHarness(
        map,
        const SeatLayerConfirmCard(),
        options: const SeatLayerPickerOptions(strings: long),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      final cancel = tester.getRect(find.byTooltip(long.cancel));
      final primary = tester.getRect(find.text(long.addSeat));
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
      const long = SeatLayerPickerStrings(addSeat: 'Put this seat in my cart');

      await tester.pumpWidget(pickerHarness(
        map,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SeatLayerConfirmCard(),
        ),
        options: const SeatLayerPickerOptions(strings: long),
      ));
      map.emit(_with3D(pickerSnapshot()));
      await pumpToRest(tester);

      final cancel = tester.getRect(find.byTooltip(long.cancel));
      final square = tester.getRect(find.byTooltip(long.seeItIn3D));
      final primary = tester.getRect(find.text(long.addSeat));
      expect(primary.bottom, lessThan(cancel.top));
      // Cancel comes first, which in a right-to-left card is on the right.
      expect(cancel.left, greaterThan(square.right));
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
