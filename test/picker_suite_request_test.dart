// A suite without a price: the card a press raises, the form its button opens
// and what becomes of the request.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_seat_card_face.dart';
import 'package:seatlayer/src/picker/picker_still_size.dart';

import 'fake_webview_platform.dart';
import 'page_fixture.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const _askText = 'Ask for this suite';
const _sent = 'Your request is sent. The organizer answers by email.';

/// `evt suite.ask`, as a page sends it.
Map<String, Object?> _ask({
  String id = 'sec4',
  String name = 'Suite 4',
  String seatId = 's4-2',
}) =>
    <String, Object?>{
      'suite': <String, Object?>{
        'id': id,
        'name': name,
        'guests': 12,
        'guestsText': '12 guests',
        'kindText': 'Whole suite',
        'placeText': 'Rows A–B, seats 1–6',
        'includedText': 'Private bar and parking',
        'priceText': 'Price on request',
        'askText': _askText,
        'categoryKey': 'standard',
        'seatId': seatId,
        'seatIds': <Object?>['s4-1', 's4-2'],
        'form': <String, Object?>{
          'title': 'Ask for $name',
          'about': '12 guests · Suite level',
          'name': 'Name',
          'email': 'Email',
          'phone': 'Phone (optional)',
          'message': 'Message (optional)',
          'back': 'Back',
          'send': 'Send request',
          'sent': _sent,
          'done': 'Done',
          'limits': <String, Object?>{'name': 12, 'email': 254, 'phone': 40},
        },
      },
    };

/// A page that answers a request with what [answer] says.
FakePickerMap _page(
    [FutureOr<Object?> Function(Map<Object?, Object?> typed)? answer]) {
  late final FakePickerMap map;
  map = FakePickerMap(
    bundle: nativeChromeBundle(
      commands: const <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.frameSeat',
      ],
    ),
    handler: (command, payload) async {
      if (command == 'picker.requestSuite') {
        return await answer?.call(payload! as Map<Object?, Object?>) ??
            const <String, Object?>{'sent': true};
      }
      if (command == 'picker.frameSeat') {
        return const <String, Object?>{'dy': 0, 'gestures': 0};
      }
      return <String, Object?>{
        'revision': map.revision,
        'snapshot': map.current,
      };
    },
  );
  return map;
}

/// The card's invitation never settles, so these are frames enough for it.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The whole picker over [map] with the card of a suite up.
Future<SeatLayerPickerController> _open(
  WidgetTester tester,
  FakePickerMap map, {
  Size size = phoneSize,
  SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
}) async {
  final picker =
      await pumpPagePicker(tester, map, size: size, options: options);
  map.emit(pickerSnapshot(withSelection: false));
  await _settle(tester);
  map.emitEvent('suite.ask', _ask());
  await _settle(tester);
  return picker;
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await _settle(tester);
}

/// The field under [label].
Finder _field(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(MergeSemantics))
          .first,
      matching: find.byType(TextField),
    );

/// What the page was told to give back.
List<Object?> _givenBack(FakePickerMap map) => <Object?>[
      for (final (_, payload) in map.callsTo('picker.deselectObjects'))
        ...(payload! as Map)['objects'] as List,
    ];

void main() {
  group('decoding', () {
    test('reads every word of the card and the form', () {
      final asked = SeatLayerPickerSuiteRequest.fromJson(_ask())!;
      expect(asked.id, 'sec4');
      expect(asked.name, 'Suite 4');
      expect(asked.guests, 12);
      expect(asked.guestsText, '12 guests');
      expect(asked.kindText, 'Whole suite');
      expect(asked.placeText, 'Rows A–B, seats 1–6');
      expect(asked.includedText, 'Private bar and parking');
      expect(asked.priceText, 'Price on request');
      expect(asked.askText, _askText);
      expect(asked.categoryKey, 'standard');
      expect(asked.seatId, 's4-2');
      expect(asked.seatIds, <String>['s4-1', 's4-2']);
      expect(asked.form.title, 'Ask for Suite 4');
      expect(asked.form.sent, _sent);
      expect(asked.form.nameLimit, 12);
      expect(asked.form.messageLimit, 1000);
      expect(asked, SeatLayerPickerSuiteRequest.fromJson(_ask()));
    });

    test('is nothing without what a card and a form need', () {
      expect(SeatLayerPickerSuiteRequest.fromJson(null), isNull);
      for (final key in <String>['id', 'name', 'seatId', 'form']) {
        final payload = _ask();
        (payload['suite']! as Map).remove(key);
        expect(SeatLayerPickerSuiteRequest.fromJson(payload), isNull);
      }
    });

    test('reads an answer, and one it does not know as not sent', () {
      expect(
        SeatLayerSuiteRequestAnswer.fromJson(
            const <String, Object?>{'sent': true}).sent,
        isTrue,
      );
      final refused =
          SeatLayerSuiteRequestAnswer.fromJson(const <String, Object?>{
        'sent': false,
        'fields': <String, Object?>{'email': 'Enter a valid email address.'},
        'messageText': 'Too many.',
      });
      expect(refused.sent, isFalse);
      expect(refused.nameText, isNull);
      expect(refused.emailText, 'Enter a valid email address.');
      expect(refused.messageText, 'Too many.');
      expect(SeatLayerSuiteRequestAnswer.fromJson(null).sent, isFalse);
    });
  });

  group('who is asked', () {
    test('the ready-made layout by itself, a layout of your own on request',
        () {
      const plain = SeatLayerPickerOptions();
      expect(plain.suiteRequestsFor(readyMadeLayout: true), isTrue);
      expect(plain.suiteRequestsFor(readyMadeLayout: false), isFalse);
      const own = SeatLayerPickerOptions(suiteRequests: true);
      expect(own.suiteRequestsFor(readyMadeLayout: false), isTrue);
      const off = SeatLayerPickerOptions(suiteRequests: false);
      expect(off.suiteRequestsFor(readyMadeLayout: true), isFalse);
      const looking = SeatLayerPickerOptions(
        readOnly: true,
        suiteRequests: true,
      );
      expect(looking.suiteRequestsFor(readyMadeLayout: true), isFalse);
      const cardless = SeatLayerPickerOptions(
        chrome: SeatLayerPickerChromeOptions(showConfirmCard: false),
      );
      expect(cardless.suiteRequestsFor(readyMadeLayout: true), isFalse);
    });

    Future<Object?> told(WidgetTester tester, Widget layout) async {
      useFakeWebViewPlatform();
      final map = _page();
      addTearDown(map.dispose);
      await tester.pumpWidget(pickerHarness(map, layout));
      final profile = tester
          .widget<SeatLayerView>(find.byType(SeatLayerView))
          .bridgeProfile;
      return profile.config['askForSuites'];
    }

    testWidgets('the page hears it from the map', (tester) async {
      expect(
        await told(
          tester,
          SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        ),
        isTrue,
      );
      expect(await told(tester, const SeatLayerPickerMap()), isNull);
    });
  });

  group('the card', () {
    testWidgets('says the suite in the page\'s words, and no price',
        (tester) async {
      final map = _page();
      final picker = await _open(tester, map);
      expect(picker.suiteRequest?.name, 'Suite 4');
      expect(find.text('Suite 4 · 12 guests'), findsOneWidget);
      expect(
        find.textContaining('Whole suite · Price on request'),
        findsOneWidget,
      );
      expect(find.text('Rows A–B, seats 1–6'), findsOneWidget);
      expect(find.text('Private bar and parking'), findsOneWidget);
      expect(find.text(_askText), findsOneWidget);
      // Nothing joined the cart.
      expect(picker.confirmedTicketCount, 0);
      expect(picker.seatAwaitingConfirmation, isNull);
    });

    testWidgets('leaves by ×, by a press beside it and by Back',
        (tester) async {
      final map = _page();
      final picker = await _open(tester, map);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await _settle(tester);
      expect(picker.suiteRequest, isNull);
      expect(find.text(_askText), findsNothing);
      expect(_givenBack(map), <String>['s4-2']);

      map.emitEvent('suite.ask', _ask(seatId: 's4-1'));
      await _settle(tester);
      await tester.tapAt(const Offset(195, 220));
      await _settle(tester);
      expect(find.text(_askText), findsNothing);
      expect(_givenBack(map), <String>['s4-2', 's4-1']);

      map.emitEvent('suite.ask', _ask());
      await _settle(tester);
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(picker.suiteRequest, isNull);
      expect(_givenBack(map), <String>['s4-2', 's4-1', 's4-2']);
    });

    testWidgets('looks at the suite in 3D, and in 3D from its seat',
        (tester) async {
      final map = _page();
      await _open(tester, map);
      await tester.tap(find.byIcon(Icons.view_in_ar_outlined));
      await _settle(tester);
      final flown = map.callsTo('picker.setBuyerView').single.$2! as Map;
      expect(flown['flyToSeatId'], 's4-2');

      final snapshot = pickerSnapshot(revision: 5, withSelection: false);
      map.emit(<String, Object?>{
        ...snapshot,
        'map': <String, Object?>{
          ...snapshot['map']! as Map<String, Object?>,
          'buyerView': 'venue3d',
        },
      });
      await _settle(tester);
      expect(find.text(_askText), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_outlined).last);
      await _settle(tester);
      expect(
        map.callsTo('picker.openSeatView').single.$2,
        <String, Object?>{'seatId': 's4-2'},
      );
    });

    testWidgets('makes room for another place, and gives its seats back',
        (tester) async {
      final map = _page();
      final picker = await _open(tester, map);
      map.emit(pickerSnapshot(revision: 5, withSelection: true));
      await _settle(tester);
      expect(picker.suiteRequest, isNull);
      expect(_givenBack(map), <String>['s4-2']);
      expect(picker.seatAwaitingConfirmation, isNotNull);
    });

    testWidgets('another suite takes its place without a word to the page',
        (tester) async {
      final map = _page();
      await _open(tester, map);
      map.emitEvent('suite.ask', _ask(id: 'sec5', name: 'Suite 5'));
      await _settle(tester);
      expect(find.text('Suite 5 · 12 guests'), findsOneWidget);
      expect(find.text('Suite 4 · 12 guests'), findsNothing);
      expect(_givenBack(map), isEmpty);
    });

    testWidgets('a picker to look at only has none', (tester) async {
      final map = _page();
      final picker = await _open(
        tester,
        map,
        options: const SeatLayerPickerOptions(readOnly: true),
      );
      expect(picker.suiteRequest, isNull);
      expect(find.text(_askText), findsNothing);
    });

    testWidgets('stands at the foot of the map on a tablet, clear of the seat',
        (tester) async {
      useFakeWebViewPlatform();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1100, 800);
      addTearDown(tester.view.reset);
      final map = _page();
      addTearDown(map.dispose);
      await tester.pumpWidget(
        pickerHarness(
          map,
          SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        ),
      );
      map.emit(pickerSnapshot(withSelection: false));
      await _settle(tester);
      map.emitEvent('suite.ask', _ask());
      await _settle(tester);
      final card = tester.getRect(find.byType(PickerSeatCardSurface));
      expect(card.bottom, closeTo(800 - 14, 1));
      expect(card.width, lessThanOrEqualTo(330));
      final framed = map.callsTo('picker.frameSeat').first.$2! as Map;
      expect(framed['seatId'], 's4-2');
    });
  });

  group('the form', () {
    testWidgets('keeps what was typed when the buyer looks at the card again',
        (tester) async {
      final map = _page();
      final picker = await _open(tester, map);
      await _press(tester, _askText);
      expect(find.text('Ask for Suite 4'), findsOneWidget);
      expect(find.text('12 guests · Suite level'), findsOneWidget);
      await tester.enterText(_field('Name'), 'Dana Cole');
      await _press(tester, 'Back');
      expect(find.text('Ask for Suite 4'), findsNothing);
      expect(picker.suiteRequest, isNotNull);
      expect(_givenBack(map), isEmpty);

      await _press(tester, _askText);
      expect(find.text('Dana Cole'), findsOneWidget);
      // The system's Back closes the form, not the card.
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('Ask for Suite 4'), findsNothing);
      expect(find.text(_askText), findsOneWidget);
    });

    testWidgets('says what is wrong beside each field, and is sent once right',
        (tester) async {
      final map = _page(
        (typed) => typed['email'] == 'dana@example.com'
            ? <String, Object?>{'sent': true}
            : <String, Object?>{
                'sent': false,
                'fields': <String, Object?>{
                  if (typed['name'] == '') 'name': 'This is required.',
                  'email': 'Enter a valid email address.',
                },
              },
      );
      final picker = await _open(tester, map);
      await _press(tester, _askText);
      await _press(tester, 'Send request');
      expect(find.text('This is required.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field('Name')).focusNode!.hasFocus,
        isTrue,
      );

      // Mending a field takes its line away, and only its own.
      await tester.enterText(_field('Name'), ' Dana Cole and more');
      await tester.pump();
      expect(find.text('This is required.'), findsNothing);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      await tester.enterText(_field('Email'), 'dana@example.com');
      await tester.enterText(_field('Message (optional)'), 'We are 14.');
      await _press(tester, 'Send request');
      expect(map.callsTo('picker.requestSuite').last.$2, <String, Object?>{
        'suiteId': 'sec4',
        // No longer than the page said it takes.
        'name': 'Dana Cole a',
        'email': 'dana@example.com',
        'phone': '',
        'message': 'We are 14.',
      });

      expect(find.text(_sent), findsOneWidget);
      expect(find.text('Send request'), findsNothing);
      // Until "Done" the suite stays lit.
      expect(_givenBack(map), isEmpty);
      await _press(tester, 'Done');
      expect(picker.suiteRequest, isNull);
      expect(find.text(_askText), findsNothing);
      expect(_givenBack(map), <String>['s4-2']);
    });

    testWidgets('waits for the answer once, and tells it even after Back',
        (tester) async {
      final answer = Completer<Object?>();
      final map = _page((_) => answer.future);
      await _open(tester, map);
      await _press(tester, _askText);
      await _press(tester, 'Send request');
      await _press(tester, 'Send request');
      expect(map.callsTo('picker.requestSuite'), hasLength(1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await _press(tester, 'Back');
      expect(find.text(_sent), findsNothing);
      answer.complete(<String, Object?>{'sent': true});
      await _settle(tester);
      expect(find.text(_sent), findsOneWidget);
    });

    testWidgets('says why a request was refused, and that a line was lost',
        (tester) async {
      var tries = 0;
      final map = _page((_) {
        if (tries++ > 0) {
          throw const SeatLayerError.timeout(
            'picker.requestSuite',
            Duration(seconds: 15),
          );
        }
        return <String, Object?>{
          'sent': false,
          'fields': <String, Object?>{},
          'messageText': 'Suite 4 is no longer available.',
        };
      });
      final picker = await _open(tester, map);
      await _press(tester, _askText);
      await _press(tester, 'Send request');
      expect(find.text('Suite 4 is no longer available.'), findsOneWidget);
      await _press(tester, 'Send request');
      expect(
        find.text(const SeatLayerPickerStrings().checkConnection),
        findsOneWidget,
      );
      // The form says it: no second bar stands over the picker.
      expect(picker.value.error, isNull);
    });

    testWidgets('goes with the page it was for', (tester) async {
      final map = _page();
      final picker = await _open(tester, map);
      await _press(tester, _askText);
      map.emitReady(
        const ReadyInfo(
          protocolRevision: 2,
          mode: EventMode.live,
          transport: TransportName.flutter,
        ),
      );
      await _settle(tester);
      expect(picker.suiteRequest, isNull);
      expect(find.text('Ask for Suite 4'), findsNothing);
      expect(find.text(_askText), findsNothing);
    });

    testWidgets('the picker keeps its size behind the keyboard',
        (tester) async {
      final map = _page();
      await _open(tester, map);
      final map0 = tester.getRect(find.byType(SeatLayerPickerHeader));
      Size size() => tester.getSize(find
          .descendant(
            of: find.byType(PickerStillSize),
            matching: find.byType(SafeArea),
          )
          .first);
      final before = size();
      await _press(tester, _askText);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await _settle(tester);
      expect(size(), before);
      expect(tester.getRect(find.byType(SeatLayerPickerHeader)), map0);
      // Both buttons stand over the keyboard.
      expect(
        tester.getRect(find.text('Send request')).bottom,
        lessThan(844 - 300),
      );
      await _press(tester, 'Back');
      tester.view.viewInsets = FakeViewPadding.zero;
      await _settle(tester);
      expect(size(), before);
      // With no form up the keyboard of another field moves it as before.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await _settle(tester);
      expect(size().height, lessThan(before.height));
    });

    testWidgets('a field keeps its focus on a phone turned on its side',
        (tester) async {
      final map = _page();
      await _open(tester, map, size: const Size(844, 390));
      await _press(tester, _askText);
      await tester.ensureVisible(_field('Phone (optional)'));
      await tester.tap(_field('Phone (optional)'));
      await _settle(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 190);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.findAncestorWidgetOfExactType<TextField>()!.keyboardType,
        TextInputType.phone,
      );
      await tester.ensureVisible(find.text('Send request'));
      await _press(tester, 'Send request');
      expect(find.text(_sent), findsOneWidget);
    });

    testWidgets('stands in the middle of a tablet', (tester) async {
      final map = _page();
      await _open(tester, map, size: const Size(1100, 800));
      await _press(tester, _askText);
      final form = tester.getRect(
        find.ancestor(
          of: find.text('Ask for Suite 4'),
          matching: find.byType(Dialog),
        ),
      );
      expect(form.center.dx, 550);
      expect(
        tester.getRect(_field('Name')).width,
        440 - 2 * 18,
      );
    });

    testWidgets('fits large text, and names each field to a reader',
        (tester) async {
      final semantics = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = _page();
      await _open(tester, map);
      expect(tester.takeException(), isNull);
      await _press(tester, _askText);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(_field('Email')),
        isSemantics(label: 'Email', isTextField: true),
      );
      semantics.dispose();
    });
  });
}
