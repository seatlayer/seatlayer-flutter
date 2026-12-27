// Why sales are closed, in the same words wherever the picker says it.
//
// "Ticket sales for this event have ended" is a claim a buyer acts on: said of
// an event that has not opened yet, it sends them away for good.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_checkout_cta.dart';
import 'package:seatlayer/src/picker/picker_toast.dart';
import 'package:seatlayer/src/picker/picker_sales_closed.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _english = SeatLayerPickerStrings();

Map<String, Object?> _closed(
  String? salesState, {
  bool venueSelling = false,
  bool held = false,
  int revision = 1,
}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: held,
    holdOwner: held ? 'picker' : null,
  );
  return <String, Object?>{
    ...snapshot,
    'event': <String, Object?>{
      ...snapshot['event']! as Map<String, Object?>,
      'salesClosed': true,
      'salesState': salesState,
      'venueSelling': venueSelling,
      'startsAtLabel': 'Sat 15 Aug · 15:00',
    },
  };
}

SeatLayerPickerState _state(Map<String, Object?> snapshot) =>
    const SeatLayerPickerState.initializing().applying(
      SeatLayerPickerSnapshot.fromJson(snapshot)!,
    );

SeatLayerCheckoutCtaState _button(SeatLayerPickerState state) =>
    seatLayerCheckoutCtaState(
      state: state,
      strings: _english,
      label: 'Continue',
      canCheckout: state.canCheckout,
      seatCardOpen: false,
    );

/// The header, the statement and the closed cart's row, as on a phone.
Widget _places() => SizedBox(
      width: 390,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SeatLayerPickerHeader(compact: true, onClose: () {}),
          const Padding(
            padding: EdgeInsets.all(14),
            child: SeatLayerPickerSalesClosedStatement(),
          ),
          SeatLayerCartSheet(
            expanded: false,
            onExpandedChanged: (_) {},
            onCheckout: (_) async {},
          ),
        ],
      ),
    );

void main() {
  Future<FakePickerMap> show(
    WidgetTester tester,
    Map<String, Object?> snapshot, {
    Widget? child,
    SeatLayerPickerStrings strings = _english,
    Brightness brightness = Brightness.light,
  }) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(
        map,
        child ?? _places(),
        options: SeatLayerPickerOptions(strings: strings),
        platformBrightness: brightness,
      ),
    );
    map.emit(snapshot);
    await tester.pumpAndSettle();
    return map;
  }

  for (final word in <String>['setup', 'testable']) {
    testWidgets('$word: not open yet, and never ended', (tester) async {
      await show(tester, _closed(word));
      // The header, the statement and the cart's row.
      expect(find.text('Sales haven’t opened yet'), findsNWidgets(3));
      expect(
        find.text('Tickets for this event aren’t on sale yet.'),
        findsOneWidget,
      );
      expect(find.text('Sat 15 Aug · 15:00'), findsNWidgets(2));
      expect(find.textContaining('ended'), findsNothing);
      expect(
        _button(_state(_closed(word))).label,
        'Sales haven’t opened yet',
      );
    });
  }

  for (final word in <String>['paused', 'live']) {
    testWidgets('$word: online sales have closed', (tester) async {
      await show(tester, _closed(word));
      expect(find.text('Online sales have closed'), findsNWidgets(2));
      expect(find.text('Sales are closed'), findsOneWidget);
      expect(find.text(_english.salesCloseVenue), findsNothing);
      expect(find.textContaining('ended'), findsNothing);
    });
  }

  testWidgets('says that the box office sells on', (tester) async {
    await show(tester, _closed('paused', venueSelling: true));
    expect(
      find.text('You can still buy tickets at the venue box office.'),
      findsOneWidget,
    );
  });

  testWidgets('tells a buyer who holds seats that they can still pay',
      (tester) async {
    final snapshot = _closed('paused', venueSelling: true, held: true);
    await show(
      tester,
      snapshot,
      child: const SeatLayerPickerSalesClosedStatement(),
    );
    expect(
      find.text('Your 1 seat is still held for you. Finish paying to keep it.'),
      findsOneWidget,
    );
    expect(find.text(_english.salesCloseVenue), findsNothing);
    final state = _state(snapshot);
    expect(state.closedForThisBuyer, isFalse);
    expect(state.canCheckout, isTrue);
  });

  testWidgets('ended: with the date it was on', (tester) async {
    await show(tester, _closed('ended'));
    expect(find.text('This event has ended'), findsNWidgets(3));
    expect(find.text('Sat 15 Aug · 15:00'), findsNWidgets(2));
    expect(find.text(_english.salesClosedCopy), findsNothing);
  });

  testWidgets('has no form for seats that can not be had', (tester) async {
    final map = await show(
      tester,
      pickerSnapshot(withSelection: false),
      child: const SeatLayerBestSeatsForm(),
    );
    expect(find.byType(FilledButton), findsOneWidget);
    map.emit(_closed('paused', revision: 2));
    await tester.pumpAndSettle();
    expect(find.byType(FilledButton), findsNothing);
  });

  test('nothing is paid for after the event', () {
    final state = _state(_closed('ended', held: true));
    expect(state.closedForThisBuyer, isTrue);
    expect(state.canCheckout, isFalse);
    final cta = _button(state);
    expect(cta.label, 'Sales closed');
    expect(cta.enabled, isFalse);
  });

  for (final word in <String?>[null, 'some later word']) {
    testWidgets('$word: the words for closed sales', (tester) async {
      await show(tester, _closed(word));
      expect(find.text('Sales are closed'), findsNWidgets(3));
      expect(find.text(_english.salesClosedCopy), findsOneWidget);
    });
  }

  for (final (word, said) in <(String?, String)>[
    ('paused', 'Online sales just closed. The seat map is now view-only.'),
    ('ended', 'This event has ended.'),
    (null, 'Sales are closed for this event.'),
  ]) {
    testWidgets('$word: said once when it happens', (tester) async {
      final map = await show(
        tester,
        pickerSnapshot(),
        child: const SizedBox.expand(
          child: Stack(
            children: <Widget>[
              Positioned.fill(child: SeatLayerPickerToastLayer()),
            ],
          ),
        ),
      );
      map.emit(_closed(word, revision: 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(said), findsOneWidget);
      await tester.pump(seatLayerToastDwell);
      await tester.pumpAndSettle();
      map.emit(_closed(word, revision: 3));
      await tester.pumpAndSettle();
      expect(find.text(said), findsNothing);
    });
  }

  testWidgets('long words leave the event its half of the header',
      (tester) async {
    await show(
      tester,
      _closed('testable'),
      strings: SeatLayerPickerStrings.forLocale(const Locale('el')),
    );
    final header = tester.getSize(find.byType(SeatLayerPickerHeader)).width;
    final pill = tester.getSize(find.byType(SeatLayerPickerSalesClosedPill));
    expect(pill.width, lessThanOrEqualTo(header / 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the cart row takes a second line and cuts nothing',
      (tester) async {
    const long = 'Der Online-Verkauf ist beendet, die Abendkasse ist geöffnet';
    await show(
      tester,
      _closed('paused'),
      strings: const SeatLayerPickerStrings(salesCloseTitle: long),
    );
    final row = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(SeatLayerCartSheet),
        matching: find.text(long),
      ),
    );
    expect(row.didExceedMaxLines, isFalse);
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      for (final (name, word) in <(String, String)>[
        ('not_open', 'testable'),
        ('online', 'paused'),
        ('ended', 'ended'),
      ]) {
        testWidgets('$name — ${brightness.name}', (tester) async {
          await show(
            tester,
            _closed(word, venueSelling: true),
            child: goldenSubject(
              ColoredBox(
                color: brightness == Brightness.dark
                    ? const Color(0xFF0E1420)
                    : const Color(0xFFFFFFFF),
                child: _places(),
              ),
            ),
            brightness: brightness,
          );
          await expectGolden(tester, 'sales_closed_${name}_${brightness.name}');
        }, tags: goldenTag);
      }
    }
  }, skip: goldenSkip);
}
