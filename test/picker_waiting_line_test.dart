// An event with a waiting line: what the page says of it, on the checkout
// button, in the note above the cart and in the header's pill.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_checkout_cta.dart';
import 'package:seatlayer/src/picker/picker_header.dart';
import 'package:seatlayer/src/picker/picker_cart_bar.dart';

import 'page_fixture.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _english = SeatLayerPickerStrings();
const _opens = 'Tickets go on sale today at 5:15\u00a0PM';

/// `evt picker.line` with these parts.
Map<String, Object?> _line({
  String? words,
  Object? fill,
  bool joins = false,
  bool note = false,
  Object? turn,
}) =>
    <String, Object?>{
      'line': <String, Object?>{
        'button': words == null
            ? null
            : <String, Object?>{'words': words, 'fill': fill, 'joins': joins},
        'note': note
            ? <String, Object?>{'heading': 'It opens', 'sentence': 'Stay here.'}
            : null,
        'turn': turn,
      },
    };

final double _inFiveMinutes = seatLayerPickerNow()
    .add(const Duration(minutes: 5))
    .millisecondsSinceEpoch
    .toDouble();

Map<String, Object?> get _turn =>
    <String, Object?>{'words': 'Your turn', 'endsAt': _inFiveMinutes};

SeatLayerPickerState _state({
  SeatLayerWaitingLine? line,
  bool salesClosed = false,
  String? holdOwner,
  bool withSelection = true,
}) {
  final raw =
      pickerSnapshot(holdOwner: holdOwner, withSelection: withSelection);
  final snapshot = SeatLayerPickerSnapshot.fromJson(<String, Object?>{
    ...raw,
    'event': <String, Object?>{
      ...raw['event']! as Map<String, Object?>,
      'salesClosed': salesClosed,
    },
  })!;
  return const SeatLayerPickerState.initializing()
      .applying(snapshot)
      .withLine(line);
}

SeatLayerCheckoutCtaState _cta(
  SeatLayerPickerState state, {
  bool seatCardOpen = false,
  bool joiningLine = false,
}) =>
    seatLayerCheckoutCtaState(
      state: state,
      strings: _english,
      label: 'Hold',
      canCheckout: state.canCheckout,
      seatCardOpen: seatCardOpen,
      joiningLine: joiningLine,
      ticketCount: state.snapshot?.ticketCount,
      canOfferFind: true,
    );

/// The button in the phone's row or the wide panel's foot.
FilledButton _button(WidgetTester tester, String words) =>
    tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(words),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );

void main() {
  group('what the page says', () {
    test('is read as it was recorded', () {
      final page = pageFixture('page_waiting_line');
      final before = SeatLayerPickerSnapshot.fromJson(
        payloadOf(<String, Object?>{'p': page['snapshotBefore']}),
      )!;
      expect(before.event.salesClosed, isTrue);
      expect(before.line!.button!.words, 'Opens in 1:59:54');
      expect(before.line!.button!.fill, isNull);
      expect(before.line!.button!.joins, isFalse);
      expect(before.line!.note!.heading, _opens);
      expect(
        before.line!.note!.sentence,
        'Keep this page open. It opens by itself.',
      );
      expect(before.line!.turn, isNull);
      expect(before.line!.speaks, isTrue);

      final waiting = SeatLayerPickerSnapshot.fromJson(
        payloadOf(<String, Object?>{'p': page['snapshotWaiting']}),
      )!;
      expect(waiting.line!.button!.words, '320 ahead of you');
      expect(waiting.line!.button!.fill, 0);

      final turn = SeatLayerWaitingLine.fromJson(
        payloadOf(page['turn'])['line'],
      )!;
      expect(turn.speaks, isFalse);
      expect(turn.turn!.words, 'Your turn');
      expect(turn.turn!.endsAt, 1798039347811);
      expect(turn.turn!.endDate.millisecondsSinceEpoch, 1798039347811);
    });

    test('is ignored where it makes no sense', () {
      expect(SeatLayerWaitingLine.fromJson(null), isNull);
      expect(SeatLayerWaitingLine.fromJson('soon'), isNull);
      expect(
        SeatLayerWaitingLine.fromJson(<String, Object?>{
          'button': <String, Object?>{'fill': 20},
          'note': 'later',
          'turn': <String, Object?>{'words': 'Your turn', 'endsAt': 'soon'},
          'hologram': true,
        }),
        const SeatLayerWaitingLine(),
      );
      expect(
        SeatLayerWaitingLineTurn.fromJson(
          <String, Object?>{'words': 'Your turn', 'endsAt': 1e300},
        ),
        isNull,
      );
      double? fill(Object? value) => SeatLayerWaitingLineButton.fromJson(
            <String, Object?>{'words': 'x', 'fill': value},
          )!
              .fill;
      expect(fill(140), 100);
      expect(fill(-3), 0);
      expect(fill('half'), isNull);
      expect(fill(double.nan), isNull);
      expect(SeatLayerPickerSnapshot.fromJson(pickerSnapshot())!.line, isNull);
    });
  });

  group('the checkout button', () {
    const waits = SeatLayerWaitingLine(
      button: SeatLayerWaitingLineButton(words: '320 ahead of you', fill: 42),
    );
    const joins = SeatLayerWaitingLine(
      button: SeatLayerWaitingLineButton(words: 'Join again', joins: true),
    );

    test('says the line\'s words before anything else', () {
      for (final state in <SeatLayerPickerState>[
        _state(line: waits),
        _state(line: waits, salesClosed: true),
        _state(line: waits, withSelection: false),
        _state(line: waits).withBusy(SeatLayerPickerBusyAction.creatingHold),
      ]) {
        final cta = _cta(state);
        expect(cta.label, '320 ahead of you');
        expect(cta.enabled, isFalse);
        expect(cta.line, waits.button);
        expect(state.canCheckout, isFalse);
      }
    });

    test('is pressed only to join, and not while that is asked', () {
      expect(_cta(_state(line: joins)).enabled, isTrue);
      expect(_cta(_state(line: joins), joiningLine: true).enabled, isFalse);
      expect(_cta(_state(line: joins), seatCardOpen: true).enabled, isFalse);
    });

    test('is the buyer\'s own with seats held, and without a line', () {
      final held = _state(line: waits, holdOwner: 'picker');
      expect(_cta(held).label, _english.continueToCheckout);
      expect(_cta(held).enabled, isTrue);
      expect(_cta(held).line, isNull);
      expect(_cta(_state()).label, 'Hold');
      expect(_cta(_state()).enabled, isTrue);
      expect(_cta(_state(salesClosed: true)).label, _english.salesClosedCta);
      // A note alone: the sale has not opened, so it is not closed either.
      final note = _state(
        salesClosed: true,
        line: const SeatLayerWaitingLine(
          note: SeatLayerWaitingLineNote(heading: 'It opens', sentence: ''),
        ),
      );
      expect(_cta(note).label, isNot(_english.salesClosedCta));
      expect(_cta(note).enabled, isFalse);
    });
  });

  group('the controller', () {
    Future<(FakePickerMap, SeatLayerPickerController)> mount(
      WidgetTester tester, {
      bool line = true,
      Future<Object?> Function(String, Object?)? handler,
    }) async {
      final map =
          FakePickerMap(bundle: pageBundle(line: line), handler: handler);
      addTearDown(map.dispose);
      final picker = SeatLayerPickerController(mapController: map);
      addTearDown(picker.dispose);
      map.emit(pickerSnapshot());
      await tester.pump();
      return (map, picker);
    }

    testWidgets('takes a tick without waking its own listeners',
        (tester) async {
      final (map, picker) = await mount(tester);
      var woken = 0;
      var ticks = 0;
      picker.addListener(() => woken += 1);
      picker.waitingLine.addListener(() => ticks += 1);

      map.emitEvent('picker.line', _line(words: 'Opens in 0:12', note: true));
      await tester.pump();
      expect(woken, 1, reason: 'the button and the note came');
      expect(ticks, 1);
      for (final words in <String>['0:11', '0:10', '0:09']) {
        map.emitEvent(
          'picker.line',
          _line(words: 'Opens in $words', note: true),
        );
        await tester.pump();
        expect(picker.state.line!.button!.words, 'Opens in $words');
      }
      expect(woken, 1);
      expect(ticks, 4);
      // The same words again are no news.
      map.emitEvent('picker.line', _line(words: 'Opens in 0:09', note: true));
      await tester.pump();
      expect(ticks, 4);

      map.emitEvent('picker.line', <String, Object?>{'line': null});
      await tester.pump();
      expect(picker.state.line, isNull);
      expect(woken, 2);
    });

    testWidgets('believes the last of the event and the snapshot',
        (tester) async {
      final (map, picker) = await mount(tester);
      map.emit(<String, Object?>{
        ...pickerSnapshot(revision: 2),
        ..._line(words: '40 ahead of you'),
      });
      await tester.pump();
      expect(picker.state.line!.button!.words, '40 ahead of you');
      map.emitEvent('picker.line', _line(words: '39 ahead of you'));
      await tester.pump();
      expect(picker.state.line!.button!.words, '39 ahead of you');

      // An answer without a snapshot applies the one in hand again: its line
      // is older than the event's.
      final answered = FakePickerMap(
        bundle: pageBundle(),
        handler: (command, payload) async => null,
      );
      addTearDown(answered.dispose);
      final other = SeatLayerPickerController(mapController: answered);
      addTearDown(other.dispose);
      answered.emit(<String, Object?>{
        ...pickerSnapshot(revision: 2),
        ..._line(words: '40 ahead of you'),
      });
      await tester.pump();
      answered.emitEvent('picker.line', _line(words: '12 ahead of you'));
      await tester.pump();
      await other.setSeatTier('seat-a-1', null);
      expect(other.state.line!.button!.words, '12 ahead of you');

      map.emit(<String, Object?>{...pickerSnapshot(revision: 9), 'line': null});
      await tester.pump();
      expect(picker.state.line, isNull);
      expect(picker.waitingLine.value, isNull);
    });

    testWidgets('leaves what is no line alone', (tester) async {
      final (map, picker) = await mount(tester);
      map.emitEvent('picker.line', _line(words: '40 ahead of you'));
      await tester.pump();
      for (final payload in <Object?>[
        null,
        'soon',
        <String, Object?>{},
        <String, Object?>{'line': 'soon'},
      ]) {
        map.emitEvent('picker.line', payload);
        await tester.pump();
        expect(picker.state.line!.button!.words, '40 ahead of you');
      }
    });

    testWidgets('hears no line on a page that does not name one',
        (tester) async {
      final (map, picker) = await mount(tester, line: false);
      map
        ..emitEvent('picker.line', _line(words: '40 ahead of you'))
        ..emit(<String, Object?>{
          ...pickerSnapshot(revision: 2),
          ..._line(words: '40 ahead of you'),
        });
      await tester.pump();
      expect(picker.supportsWaitingLine, isFalse);
      expect(picker.state.line, isNull);
      expect(picker.state.canCheckout, isTrue);
      expect(await picker.joinLine(), isFalse);
      expect(map.callsTo('picker.joinLine'), isEmpty);
    });

    testWidgets('joins once per press', (tester) async {
      final (map, picker) = await mount(
        tester,
        handler: (command, payload) async => <String, Object?>{'joined': true},
      );
      final answer = Completer<void>();
      map.gate('picker.joinLine', answer);
      final first = picker.joinLine();
      final second = picker.joinLine();
      expect(picker.joiningLine, isTrue);
      await tester.pump();
      expect(map.callsTo('picker.joinLine'), hasLength(1));
      answer.complete();
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(picker.joiningLine, isFalse);
    });

    testWidgets('never asks again by itself', (tester) async {
      const refused = SeatLayerError.timeout('picker.joinLine', Duration.zero);
      final (map, picker) = await mount(
        tester,
        handler: (command, payload) async => throw refused,
      );
      await expectLater(picker.joinLine(), throwsA(refused));
      await tester.pump(const Duration(minutes: 1));
      expect(map.callsTo('picker.joinLine'), hasLength(1));
      expect(picker.joiningLine, isFalse);
      expect(picker.state.error, refused);
    });
  });

  group('the picker', () {
    for (final (name, size) in <(String, Size)>[
      ('phone', phoneSize),
      ('wide', const Size(1024, 768)),
    ]) {
      testWidgets('$name: says when the sale opens, never that it is closed',
          (tester) async {
        final page = pageFixture('page_waiting_line');
        final map = FakePickerMap(bundle: pageBundle());
        await pumpPagePicker(tester, map, size: size);
        map.emit(atRevision(page['snapshotBefore'], 1));
        await pumpToRest(tester);

        expect(find.text('Opens in 1:59:54'), findsOneWidget);
        expect(_button(tester, 'Opens in 1:59:54').onPressed, isNull);
        expect(find.text(_opens), findsOneWidget);
        expect(
          find.text('Keep this page open. It opens by itself.'),
          findsOneWidget,
        );
        expect(find.byType(SeatLayerPickerSalesClosedPill), findsNothing);
        for (final closed in <String>[
          _english.salesClosed,
          _english.salesClosedCopy,
          _english.salesClosedCta,
          _english.salesClosedToast,
        ]) {
          expect(find.text(closed), findsNothing, reason: closed);
        }

        // The note stands above the cart's own row or list.
        final note = tester.getRect(find.byType(SeatLayerPickerLineNote));
        final button = tester.getRect(find.text('Opens in 1:59:54'));
        expect(note.bottom, lessThan(button.top));

        // One tick later the words move on.
        map.emitEvent('picker.line', payloadOf(page['before']));
        await tester.pump();
        await tester.pump();
        expect(find.text('Opens in 1:59:55'), findsOneWidget);

        // Without a line the same event is closed, as today.
        map.emitEvent('picker.line', <String, Object?>{'line': null});
        await pumpToRest(tester);
        expect(find.text(_opens), findsNothing);
        expect(find.byType(SeatLayerPickerSalesClosedPill), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
      });

      testWidgets('$name: a press joins the line, once', (tester) async {
        final map = FakePickerMap(bundle: pageBundle());
        await pumpPagePicker(tester, map, size: size);
        map.emit(<String, Object?>{
          ...pickerSnapshot(withSelection: false),
          ..._line(words: 'Join again', joins: true),
        });
        await pumpToRest(tester);
        final answer = Completer<void>();
        map.gate('picker.joinLine', answer);
        await tester.tap(find.text('Join again'));
        await tester.pump();
        expect(_button(tester, 'Join again').onPressed, isNull);
        await tester.tap(find.text('Join again'), warnIfMissed: false);
        await tester.pump();
        expect(map.callsTo('picker.joinLine'), hasLength(1));
        expect(map.callsTo('picker.continue'), isEmpty);
        answer.complete();
        await tester.pump();
        await tester.pump();
        expect(_button(tester, 'Join again').onPressed, isNotNull);
      });
    }

    testWidgets('draws only the line again on a tick', (tester) async {
      final map = FakePickerMap(bundle: pageBundle());
      var builds = 0;
      await tester.pumpWidget(
        pickerHarness(
          map,
          Column(
            children: <Widget>[
              Builder(
                builder: (context) {
                  SeatLayerPickerScope.stateOf(context);
                  builds += 1;
                  return const SizedBox.shrink();
                },
              ),
              SeatLayerBookButton(onCheckout: (_) async {}),
            ],
          ),
        ),
      );
      addTearDown(map.dispose);
      map.emit(<String, Object?>{
        ...pickerSnapshot(),
        ..._line(words: 'Opens in 0:12'),
      });
      await tester.pump();
      final before = builds;
      map.emitEvent('picker.line', _line(words: 'Opens in 0:11'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Opens in 0:11'), findsOneWidget);
      expect(builds, before);
    });

    testWidgets('paints how far the buyer has come, from the reading start',
        (tester) async {
      for (final direction in TextDirection.values) {
        final map = FakePickerMap(bundle: pageBundle());
        await pumpPagePicker(tester, map, direction: direction);
        map.emit(<String, Object?>{
          ...pickerSnapshot(),
          ..._line(words: '320 ahead of you', fill: 25),
        });
        await pumpToRest(tester);
        final painted = find.descendant(
          of: find.byType(PickerCartBarButton),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                '${widget.painter.runtimeType}' == '_LineFillPainter',
          ),
        );
        final button = tester.getSize(
          find.descendant(
            of: find.byType(PickerCartBarButton),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );
        final width = button.width;
        expect(
          painted,
          paints
            ..rect(
              rect: Rect.fromLTWH(
                direction == TextDirection.rtl ? width * .75 : 0,
                0,
                width * .25,
                button.height,
              ),
            ),
        );
      }
    });

    testWidgets('never cuts long words', (tester) async {
      const words = 'Je bent bijna aan de beurt, nog 12.345 wachtenden voor je';
      for (final size in <Size>[
        const Size(320, 640),
        phoneSize,
        const Size(1024, 768),
      ]) {
        final map = FakePickerMap(bundle: pageBundle());
        await pumpPagePicker(tester, map, size: size);
        map.emit(<String, Object?>{
          ...pickerSnapshot(),
          ..._line(words: words, fill: 10),
        });
        await pumpToRest(tester);
        expect(tester.takeException(), isNull);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(words),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
      }
    });

    testWidgets('the turn takes the header\'s pill until seats are held',
        (tester) async {
      final semantics = tester.ensureSemantics();
      final map = FakePickerMap(bundle: pageBundle());
      await pumpPagePicker(tester, map);
      map.emit(<String, Object?>{
        ...pickerSnapshot(withSelection: false),
        ..._line(turn: _turn),
      });
      await pumpToRest(tester);
      expect(find.text('Your turn'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byType(SeatLayerPickerHoldCountdown))
            .getSemanticsData()
            .label,
        'Your turn, ${_english.holdMinutesLeft(5)}',
      );
      expect(find.text(_english.findBestSeatsCta), findsWidgets);

      map.emit(<String, Object?>{
        ...pickerSnapshot(revision: 2, holdOwner: 'picker'),
        ..._line(turn: _turn),
      });
      await pumpToRest(tester);
      expect(find.text('Your turn'), findsNothing);
      expect(find.byType(SeatLayerPickerHoldCountdown), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a turn that ran out stands at 0:00', (tester) async {
      final map = FakePickerMap(bundle: pageBundle());
      await pumpPagePicker(tester, map);
      map.emit(<String, Object?>{
        ...pickerSnapshot(),
        ..._line(
          turn: <String, Object?>{'words': 'Your turn', 'endsAt': 1000},
        ),
      });
      await pumpToRest(tester);
      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets('seats already held keep their own button', (tester) async {
      final map = FakePickerMap(bundle: pageBundle());
      await pumpPagePicker(tester, map);
      map.emit(<String, Object?>{
        ...pickerSnapshot(holdOwner: 'picker'),
        ..._line(words: '320 ahead of you', fill: 42),
      });
      await pumpToRest(tester);
      expect(find.text('320 ahead of you'), findsNothing);
      expect(
        _button(tester, _english.continueToCheckout).onPressed,
        isNotNull,
      );
    });

    testWidgets('the note is announced once', (tester) async {
      final said = <String>[];
      tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
        SystemChannels.accessibility,
        (message) async {
          final map = message! as Map<Object?, Object?>;
          if (map['type'] == 'announce') {
            said.add('${(map['data']! as Map<Object?, Object?>)['message']}');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
      );
      final map = FakePickerMap(bundle: pageBundle());
      await pumpPagePicker(tester, map);
      for (var second = 0; second < 4; second += 1) {
        map.emit(<String, Object?>{
          ...pickerSnapshot(revision: second + 1),
          ..._line(words: 'Opens in 0:0${9 - second}', note: true),
        });
        await tester.pump(const Duration(seconds: 1));
      }
      expect(said.where((words) => words.contains('It opens')), hasLength(1));
      expect(said.where((words) => words.contains('Opens in')), isEmpty);
    });
  });

  group('a message of the page', () {
    testWidgets('is one toast in its tone; good news is also felt',
        (tester) async {
      final map = FakePickerMap(bundle: pageBundle());
      final picker = await pumpPagePicker(tester, map);
      final felt = <PickerHapticCue>[];
      picker.playHaptic = felt.add;
      map.emit(pickerSnapshot(withSelection: false));
      await pumpToRest(tester);
      felt.clear();

      final page = pageFixture('page_waiting_line');
      map.emitEvent('picker.notice', payloadOf(page['notice']));
      await tester.pump();
      SeatLayerPickerToast? shown() => seatLayerPickerToasts(picker).current;
      expect(shown()!.message, 'It’s your turn');
      expect(shown()!.tone, SeatLayerPickerToastTone.success);
      expect(felt, <PickerHapticCue>[PickerHapticCue.holdCreated]);

      for (final (tone, drawn) in <(Object?, SeatLayerPickerToastTone)>[
        ('warning', SeatLayerPickerToastTone.warning),
        ('neutral', SeatLayerPickerToastTone.neutral),
        ('sparkling', SeatLayerPickerToastTone.neutral),
        (null, SeatLayerPickerToastTone.neutral),
      ]) {
        map.emitEvent('picker.notice', <String, Object?>{
          'message': 'Said as $tone',
          'tone': tone,
        });
        await tester.pump();
        expect(shown()!.message, 'Said as $tone');
        expect(shown()!.tone, drawn);
      }
      expect(felt, hasLength(1));

      final before = shown();
      map
        ..emitEvent('picker.notice', <String, Object?>{'tone': 'warning'})
        ..emitEvent('picker.notice', null);
      await tester.pump();
      expect(shown(), same(before));
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
