// A table that is sold as one, in the ready-made picker: the seat card asks how
// many come and says what they cost together, and the cart lets the buyer
// change their number.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_buyer_prompt.dart';
import 'package:seatlayer/src/picker/picker_cart_facts.dart';
import 'package:seatlayer/src/picker/picker_cart_parts.dart';
import 'package:seatlayer/src/picker/picker_pending_seat.dart';
import 'package:seatlayer/src/picker/picker_seat_card_primary.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';

import 'fake_webview_platform.dart';
import 'picker_places_fixture.dart';
import 'picker_widget_harness.dart';

const Size _tablet = Size(1180, 820);

/// Table V6 with its six chairs, for two to six guests.
Map<String, Object?> _table({
  int? quantity = 2,
  String mode = 'variable',
  Map<String, Object?> more = const <String, Object?>{},
}) =>
    <String, Object?>{
      'id': 'table-v6',
      'label': 'V6',
      'displayLabel': 'V6',
      'rowLabel': 'V6',
      'sectionLabel': 'Garden',
      'objectType': 'table',
      'bookingMode': mode,
      'capacity': 6,
      if (mode == 'variable') ...<String, Object?>{
        'minOccupancy': 2,
        'maxOccupancy': 6,
      },
      if (quantity != null) 'quantity': quantity,
      'categoryKey': 'standard',
      'price': 25.0,
      'currency': 'EUR',
      'status': 'free',
      'screenPoint': <String, Object?>{'x': 200, 'y': 300},
      ...more,
    };

Map<String, Object?> _ticket(int quantity) => <String, Object?>{
      'lineKey': 'table:V6',
      'label': 'V6',
      'displayLabel': 'V6',
      'objectId': 'table-v6',
      'objectType': 'table',
      'categoryKey': 'standard',
      'unitPrice': 25.0,
      'currency': 'EUR',
      'quantity': quantity,
    };

/// A picker whose page keeps the table for the guests it is told.
final class _Picker {
  _Picker({
    this.mode = 'variable',
    this.maxSelection = 10,
    this.others = const <Map<String, Object?>>[],
    this.knowsParties = true,
  });

  final String mode;
  final int maxSelection;
  final List<Map<String, Object?>> others;
  final bool knowsParties;

  /// The guests the page has the table for; null once it is given back.
  int? guests = 2;

  /// Who has the hold there is, and whether the table is on it.
  String? owner;
  bool held = false;
  Object? refuse;
  Completer<void>? wait;
  final List<String> told = <String>[];

  late final FakePickerMap map = FakePickerMap(
    bundle: placesBundle(tableQuantity: knowsParties, marksAsked: true),
    handler: (command, payload) async {
      switch (command) {
        case 'picker.setTableQuantity':
          await wait?.future;
          if (refuse case final Object error?) throw error;
          guests = (payload! as Map<String, Object?>)['quantity']! as int;
        case 'picker.removeCartLine' || 'picker.deselectObjects':
          if (held && owner == 'host') {
            throw const SeatLayerError.bridge(
              BridgeErrorPayload(
                code: 'hold_owned_by_host',
                message: 'the active hold belongs to the host',
              ),
            );
          }
          guests = null;
      }
      map.current = snapshot(map.revision + 1);
      return <String, Object?>{
        'revision': map.revision,
        'snapshot': map.current,
      };
    },
  );

  late final SeatLayerPickerController controller =
      SeatLayerPickerController(mapController: map);

  int get _count => guests ?? 0;

  Map<String, Object?> get seat => _table(
        mode: mode,
        quantity: mode == 'whole' ? null : guests,
        more: <String, Object?>{if (held) 'status': 'held'},
      );

  Map<String, Object?> snapshot(int revision) => <String, Object?>{
        ...placesSnapshot(
          revision: revision,
          maxSelection: maxSelection,
          seats: <Map<String, Object?>>[if (guests != null) seat],
          items: <Map<String, Object?>>[
            ...others,
            if (guests != null)
              <String, Object?>{
                ..._ticket(mode == 'whole' ? 6 : _count),
                if (owner != null) 'held': held,
              },
          ],
        ),
        if (owner != null)
          'hold': <String, Object?>{
            'active': true,
            'expiresAt': 1999999999000.0,
            'ownership': owner,
          },
      };

  Iterable<Object?> get asked => map
      .callsTo('picker.setTableQuantity')
      .map((call) => (call.$2! as Map<String, Object?>)['quantity']);

  /// The chairs the page was asked to mark, by how many guests come; null for
  /// the word that no card is up.
  Iterable<Object?> get marked => map
      .callsTo('picker.setSelectionFocus')
      .map((call) => call.$2! as Map<String, Object?>)
      .map((sent) => sent['seatId'] == null ? null : sent['count']);

  Future<void> open(
    WidgetTester tester, {
    Size size = phoneSize,
    SeatLayerPickerBuilders builders = const SeatLayerPickerBuilders(),
    SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
    Brightness brightness = Brightness.light,
    Widget? own,
  }) async {
    useFakeWebViewPlatform();
    addTearDown(map.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      pickerHarness(
        map,
        own ??
            SeatLayerPickerAdaptiveLayout(
              onCheckout: (_) async {},
              builders: builders,
            ),
        controller: controller,
        options: options,
        platformBrightness: brightness,
        callbacks: SeatLayerPickerCallbacks(
          onSeatSelected: (seat) =>
              told.add('selected ${seat.label} for ${seat.quantity}'),
          onSeatRemoved: (label) => told.add('removed $label'),
        ),
      ),
    );
    map.emit(snapshot(1));
    await pumpToRest(tester);
  }

  /// The table in the cart for [count] guests, with no card up.
  Future<void> buy(WidgetTester tester, int count,
      {Size size = phoneSize}) async {
    await open(tester, size: size);
    for (var now = 2; now < count; now++) {
      await _press(tester, _more);
    }
    await _press(tester, _button);
    expect(_card, findsNothing);
    told.clear();
    map.calls.clear();
  }

  /// A second press on the table on the map.
  Future<void> pressAgain(WidgetTester tester) async {
    map.emitEvent('seat.retap', <String, Object?>{'seat': seat});
    await pumpToRest(tester);
  }

  /// Opens the phone's cart and presses "Change" there.
  Future<void> change(WidgetTester tester, {bool phone = true}) async {
    if (phone) {
      await _press(
        tester,
        find.bySemanticsLabel(const SeatLayerPickerStrings().expandCart).first,
      );
    }
    await _press(tester, _change);
  }
}

final Finder _card = find.byKey(
  const ValueKey<String>('seatlayer.confirm-card.surface'),
);
final Finder _button = find.byType(PickerSeatCardPrimary);
const Key _close = ValueKey<String>('seatlayer.confirm-card.close');

/// A place on the phone's map with no card over it.
const Offset _beside = Offset(195, 150);

/// A button that takes a press.
final Matcher _enabled = isSemantics(isEnabled: true);

final Finder _change = find.byType(PickerCartChange);
final Finder _more = find.bySemanticsLabel('More guests');
final Finder _fewer = find.bySemanticsLabel('Fewer guests');

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await pumpToRest(tester);
}

Finder _said(String words) =>
    find.descendant(of: _card, matching: find.text(words));

String _answer(WidgetTester tester) =>
    tester.widget<PickerSeatCardPrimary>(_button).label;

void main() {
  group('a table that asks how many come', () {
    for (final (width, size) in <(String, Size)>[
      ('phone', phoneSize),
      ('tablet', _tablet),
    ]) {
      testWidgets('counts them, and says what they cost together on a $width',
          (tester) async {
        final picker = _Picker();
        await picker.open(tester, size: size);

        expect(find.byType(SeatLayerPickerTablePrompt), findsNothing);
        expect(_said('Table V6'), findsOneWidget);
        expect(_said('€50'), findsOneWidget);
        expect(_said('€25 each'), findsOneWidget);
        expect(_said('Guests'), findsOneWidget);
        expect(_said('2 to 6 at this table'), findsOneWidget);
        expect(_answer(tester), 'Add table for 2');
        // The place says where the table is, and not how many it takes.
        expect(find.textContaining('Guests 2'), findsNothing);

        await _press(tester, _more);
        expect(_said('€75'), findsOneWidget);
        expect(_answer(tester), 'Add table for 3');
        expect(picker.asked, isEmpty);

        await _press(tester, _button);
        expect(picker.asked, <int>[3]);
        expect(picker.told, <String>['selected V6 for 3']);
        expect(_card, findsNothing);
        expect(picker.controller.confirmedTicketCount, 3);
      });
    }

    testWidgets('and never asks for fewer than it takes, or more',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester);
      expect(tester.getSemantics(_fewer), isNot(_enabled));
      for (var now = 2; now < 6; now++) {
        await _press(tester, _more);
      }
      expect(_answer(tester), 'Add table for 6');
      expect(tester.getSemantics(_more), isNot(_enabled));
      expect(tester.getSemantics(_fewer), _enabled);
    });

    testWidgets('and says why it stops at the most tickets of one order',
        (tester) async {
      final picker = _Picker(
        maxSelection: 5,
        others: <Map<String, Object?>>[
          for (final number in <int>[1, 2])
            standingTicket(number, more: <String, Object?>{'unitPrice': 25.0}),
        ],
      );
      await picker.open(tester);
      expect(_said('2 to 6 at this table'), findsOneWidget);
      await _press(tester, _more);
      expect(_answer(tester), 'Add table for 3');
      expect(
        _said('You can select up to 5 tickets for this order.'),
        findsOneWidget,
      );
      expect(tester.getSemantics(_more), isNot(_enabled));
    });

    testWidgets('and goes back when the card is closed', (tester) async {
      final picker = _Picker();
      await picker.open(tester);
      await _press(tester, find.byKey(_close));
      expect(_card, findsNothing);
      expect(picker.guests, isNull);
      expect(picker.asked, isEmpty);
      expect(picker.told, isEmpty);
    });

    testWidgets('and keeps the number when the page refuses it',
        (tester) async {
      final picker = _Picker()..refuse = StateError('no');
      await picker.open(tester);
      await _press(tester, _more);
      await _press(tester, _button);
      expect(_answer(tester), 'Add table for 3');
      expect(picker.told, isEmpty);

      picker.refuse = null;
      await _press(tester, _button);
      expect(picker.asked, <int>[3, 3]);
      expect(picker.told, <String>['selected V6 for 3']);
    });

    testWidgets('and is asked for once by two presses', (tester) async {
      final picker = _Picker()..wait = Completer<void>();
      await picker.open(tester);
      await tester.tap(_button);
      await tester.tap(_button, warnIfMissed: false);
      await tester.pump();
      await tester.tap(_more, warnIfMissed: false);
      await tester.pump();
      picker.wait!.complete();
      await pumpToRest(tester);
      expect(picker.asked, <int>[2]);
      expect(picker.told, <String>['selected V6 for 2']);
    });

    for (final (name, leave)
        in <(String, Future<void> Function(WidgetTester, _Picker))>[
      ('a press beside the card', (tester, _) => tester.tapAt(_beside)),
      ('Back', (tester, _) => tester.binding.handlePopRoute()),
      (
        'another surface',
        (_, it) async => unawaited(it.controller.cancelPendingSeat()),
      ),
    ]) {
      testWidgets('and is not given back by $name once it is asked for',
          (tester) async {
        final picker = _Picker()..wait = Completer<void>();
        await picker.open(tester);
        await tester.tap(_button);
        await tester.pump();
        // What else happens on the map says nothing about the answer.
        picker.map.emit(picker.snapshot(picker.map.revision + 1));
        await tester.pump();
        await leave(tester, picker);
        await tester.pump();
        picker.wait!.complete();
        await pumpToRest(tester);
        expect(picker.guests, 2);
        expect(picker.map.callsTo('picker.removeCartLine'), isEmpty);
        expect(picker.told, <String>['selected V6 for 2']);
        expect(picker.controller.confirmedTicketCount, 2);
        expect(_card, findsNothing);
      });
    }

    testWidgets('and is not given back beside a card that says "Added"',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester);
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(_answer(tester), 'Added');
      await tester.tapAt(_beside);
      await pumpToRest(tester);
      expect(picker.guests, 2);
      expect(picker.told, <String>['selected V6 for 2']);
      expect(_card, findsNothing);
    });

    testWidgets('without confirmation too, with the prompt for it',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        options: const SeatLayerPickerOptions(confirmSelection: false),
      );
      expect(find.byType(SeatLayerPickerTablePrompt), findsOneWidget);
      await _press(tester, _more);
      await _press(tester, _button);
      expect(picker.asked, <int>[3]);
      expect(_card, findsNothing);
    });
  });

  group('a table in the cart', () {
    testWidgets('is kept, or has other guests, after a second press on it',
        (tester) async {
      final picker = _Picker();
      await picker.buy(tester, 3);
      await picker.pressAgain(tester);
      expect(_said('€75'), findsOneWidget);
      expect(_answer(tester), 'Keep 3 guests');
      await _press(tester, _button);
      expect(_card, findsNothing);
      expect(picker.asked, isEmpty);

      await picker.pressAgain(tester);
      await _press(tester, _more);
      expect(_answer(tester), 'Change to 4 guests');
      await _press(tester, _button);
      expect(picker.asked, <int>[4]);
      expect(_card, findsNothing);
      expect(picker.controller.confirmedTicketCount, 4);
      // It neither came nor went.
      expect(picker.told, isEmpty);
    });

    testWidgets('has as many chairs marked as guests come', (tester) async {
      final picker = _Picker();
      await picker.open(tester);
      await _press(tester, _more);
      await _press(tester, _more);
      expect(picker.marked, <int>[2, 3, 4]);
      await _press(tester, _button);
      expect(picker.marked, <int?>[2, 3, 4, null]);

      picker.map.calls.clear();
      await picker.pressAgain(tester);
      await _press(tester, _fewer);
      expect(picker.marked.last, 3);
      await _press(tester, find.byKey(_close));
      expect(picker.marked.last, isNull);
      // The next card starts with what the cart has.
      picker.map.calls.clear();
      await picker.pressAgain(tester);
      expect(picker.marked, isNot(contains(3)));
      expect(picker.marked.last, 4);
    });

    testWidgets('says "Change" until the card is gone', (tester) async {
      final picker = _Picker();
      await picker.buy(tester, 3);
      await picker.pressAgain(tester);
      await _press(tester, _more);
      picker.wait = Completer<void>();
      await tester.tap(_button);
      await tester.pump();
      // The page has the new number before it has answered.
      picker.guests = 4;
      picker.map.emit(picker.snapshot(picker.map.revision + 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_answer(tester), 'Change to 4 guests');
      picker.wait!.complete();
      await pumpToRest(tester);
      expect(_card, findsNothing);
    });

    testWidgets('is asked about its guests where the order is full',
        (tester) async {
      final picker = _Picker(
        others: <Map<String, Object?>>[
          for (var number = 1; number <= 8; number++) standingTicket(number),
        ],
      );
      await picker.buy(tester, 2);
      await picker.change(tester);
      expect(_said('Guests'), findsOneWidget);
      expect(_said('The whole table'), findsNothing);
      expect(
        _said('You can select up to 10 tickets for this order.'),
        findsOneWidget,
      );
      expect(tester.getSemantics(_more), isNot(_enabled));
      expect(tester.getSemantics(_fewer), isNot(_enabled));
      expect(_said('Remove table'), findsOneWidget);
      expect(_answer(tester), 'Keep 2 guests');
      await _press(tester, _button);
      expect(picker.guests, 2);
      expect(_card, findsNothing);
    });

    testWidgets('goes with the second answer', (tester) async {
      final picker = _Picker();
      await picker.buy(tester, 3);
      await picker.pressAgain(tester);
      await _press(tester, _said('Remove table'));
      expect(picker.guests, isNull);
      expect(picker.asked, isEmpty);
      expect(picker.told, <String>['removed V6']);
      expect(_card, findsNothing);
    });

    testWidgets('stays as it was when the card is closed', (tester) async {
      final picker = _Picker();
      await picker.buy(tester, 3);
      await picker.pressAgain(tester);
      await _press(tester, _more);
      await _press(tester, find.byKey(_close));
      expect(_card, findsNothing);
      expect(picker.guests, 3);
      expect(picker.asked, isEmpty);
      expect(picker.told, isEmpty);
    });

    for (final (width, size) in <(String, Size)>[
      ('phone', phoneSize),
      ('tablet', _tablet),
    ]) {
      testWidgets('is changed from its line in the cart on a $width',
          (tester) async {
        final semantics = tester.ensureSemantics();
        final picker = _Picker();
        await picker.buy(tester, 3, size: size);
        await picker.change(tester, phone: size == phoneSize);
        expect(_answer(tester), 'Keep 3 guests');
        await _press(tester, _fewer);
        await _press(tester, _button);
        expect(picker.asked, <int>[2]);
        expect(_card, findsNothing);
        if (size != phoneSize) {
          expect(
            tester.getSemantics(_change),
            matchesSemantics(
              label: 'Change: Table V6, 2 guests',
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
            ),
          );
        }
        semantics.dispose();
      });
    }

    testWidgets('has a whole target for "Change" behind its words',
        (tester) async {
      final picker = _Picker();
      await picker.buy(tester, 3, size: _tablet);
      final change = tester.getRect(_change);
      final line = tester.getRect(find.byType(SeatLayerCartCard));
      final amount = tester.getRect(find.byType(PickerCartAmount));
      expect(
        change.height,
        greaterThanOrEqualTo(SeatLayerSizeTokens.minimumHitTarget),
      );
      expect(
        change.width,
        greaterThanOrEqualTo(SeatLayerSizeTokens.minimumHitTarget),
      );
      expect(change.right, lessThan(amount.left));
      expect(amount.right, lessThan(line.right));
    });

    testWidgets('has "Change" before the amount from right to left',
        (tester) async {
      final picker = _Picker()..guests = 3;
      await picker.open(
        tester,
        own: const Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SeatLayerCartList(changesGuests: true),
          ),
        ),
      );
      final change = tester.getRect(_change);
      expect(
        change.right,
        lessThan(tester.getRect(find.byType(PickerCartMark)).left),
      );
      expect(
        change.left,
        greaterThan(tester.getRect(find.byType(PickerCartAmount)).right),
      );
    });

    testWidgets('has "Change" under its words where they need the room',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final picker = _Picker()..guests = 3;
      await picker.open(
        tester,
        size: const Size(320, 700),
        own: const SingleChildScrollView(
          child: SeatLayerCartList(changesGuests: true),
        ),
      );
      expect(
        tester.getRect(_change).top,
        greaterThanOrEqualTo(
            tester.getRect(find.byType(PickerCartText)).bottom),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('cannot be changed in a cart for reading', (tester) async {
      final picker = _Picker()..guests = 3;
      await picker.open(
        tester,
        size: _tablet,
        options: const SeatLayerPickerOptions(readOnly: true),
      );
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_change, findsNothing);
    });

    testWidgets('has no "Change" with a page that cannot be told',
        (tester) async {
      final picker = _Picker(knowsParties: false);
      await picker.open(tester, size: _tablet);
      expect(_answer(tester), 'Add table');
      await _press(tester, _button);
      expect(picker.asked, isEmpty);
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_change, findsNothing);
    });
  });

  group('a table and the hold of the app', () {
    final others = <Map<String, Object?>>[
      <String, Object?>{...standingTicket(1), 'held': true},
    ];

    /// A picker whose table is chosen after the app took over the hold.
    Future<_Picker> chosenSince(WidgetTester tester) async {
      final picker = _Picker(others: others)
        ..owner = 'host'
        ..guests = null;
      await picker.open(tester);
      picker
        ..guests = 2
        ..map.emit(picker.snapshot(2));
      await pumpToRest(tester);
      await _press(tester, _more);
      await _press(tester, _button);
      expect(picker.controller.confirmedTicketCount, 4);
      picker.told.clear();
      picker.map.calls.clear();
      return picker;
    }

    testWidgets('is changed, and goes, where it was chosen since',
        (tester) async {
      final picker = await chosenSince(tester);
      await picker.change(tester);
      await _press(tester, _more);
      await _press(tester, _button);
      expect(picker.asked, <int>[4]);
      expect(picker.guests, 4);

      await picker.pressAgain(tester);
      await _press(tester, find.text('Remove table'));
      expect(picker.guests, isNull);
      expect(picker.told, <String>['removed V6']);
      expect(picker.controller.confirmedTicketCount, 1);
    });

    testWidgets('goes by its cross where it was chosen since', (tester) async {
      final picker = await chosenSince(tester);
      await _press(
        tester,
        find.bySemanticsLabel(const SeatLayerPickerStrings().expandCart).first,
      );
      await _press(
        tester,
        find.descendant(
          of: find.ancestor(
              of: _change, matching: find.byType(SeatLayerCartCard)),
          matching: find.widgetWithIcon(IconButton, Icons.close_rounded),
        ),
      );
      expect(picker.guests, isNull);
    });

    testWidgets('stays where it is on the hold, and the notice says why',
        (tester) async {
      final picker = _Picker(others: others)
        ..owner = 'host'
        ..held = true;
      await picker.open(tester);
      expect(_card, findsNothing);
      await picker.pressAgain(tester);
      await _press(tester, find.text('Remove table'));
      expect(picker.guests, 2);
      expect(
        find.text(const SeatLayerPickerStrings().holdInCheckoutTitle),
        findsOneWidget,
      );
      await _press(tester, find.byKey(_close));
      expect(picker.controller.confirmedTicketCount, 3);
    });
  });

  testWidgets('a step leaves the two answers of a wide card where they are',
      (tester) async {
    final picker = _Picker();
    await picker.buy(tester, 3, size: _tablet);
    await picker.pressAgain(tester);
    final before = tester.getRect(_more);
    await _press(tester, _more);
    expect(_answer(tester), 'Change to 4 guests');
    expect(tester.getRect(_more), before);
  });

  for (final locale in <String>['de', 'el', 'ar']) {
    testWidgets('its two answers are in reach at the largest text in $locale',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final picker = _Picker()..guests = 4;
      const small = Size(320, 568);
      await picker.open(
        tester,
        size: small,
        options: SeatLayerPickerOptions(
          strings: SeatLayerPickerStrings.forLocale(Locale(locale)),
        ),
      );
      await _press(tester, _button);
      picker.told.clear();
      await picker.pressAgain(tester);
      final remove = find.text(
        SeatLayerPickerStrings.forLocale(Locale(locale)).removeTable,
      );
      expect(
        tester.getRect(_button).bottom,
        lessThanOrEqualTo(small.height),
      );
      expect(tester.takeException(), isNull);
      await _press(tester, remove);
      expect(picker.told, <String>['removed V6']);
    });
  }

  group('a table that is sold whole', () {
    testWidgets('says that nobody else sits there, and counts nothing',
        (tester) async {
      final picker = _Picker(mode: 'whole');
      await picker.open(tester);
      expect(_said('Table V6'), findsOneWidget);
      expect(_said('€150'), findsOneWidget);
      expect(_said('The whole table'), findsOneWidget);
      expect(_said('6 guests. Nobody else sits here.'), findsOneWidget);
      expect(_more, findsNothing);
      expect(_answer(tester), 'Add table');
      await _press(tester, _button);
      expect(picker.asked, isEmpty);
      expect(picker.told, hasLength(1));

      await picker.pressAgain(tester);
      expect(_answer(tester), 'Remove table');
      expect(_said('Remove table'), findsOneWidget);
      await _press(tester, _button);
      expect(picker.told.last, 'removed V6');
    });

    testWidgets('has no "Change" in the cart', (tester) async {
      final picker = _Picker(mode: 'whole');
      await picker.buy(tester, 2, size: _tablet);
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_change, findsNothing);
    });
  });

  group('the light on the map', () {
    testWidgets('takes in the chairs of a table that is sold as one',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester);
      SelectedSeat table(String mode) =>
          SelectedSeat.fromJson(_table(mode: mode))!;
      for (final mode in <String>['variable', 'whole']) {
        expect(
          pickerCardReach(picker.controller, table(mode), removing: false),
          (offset: Offset.zero, spread: SeatLayerSizeTokens.confirmTableLight),
        );
      }
      expect(
        pickerCardReach(picker.controller, table(''), removing: false).spread,
        0,
      );
    });
  });

  group('a layout of the host\'s own', () {
    testWidgets('has the prompt where it replaces the seat card',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        builders: SeatLayerPickerBuilders(
          confirmCard: (context, part) => const SizedBox.shrink(),
        ),
      );
      expect(find.byType(SeatLayerPickerTablePrompt), findsOneWidget);
      expect(_answer(tester), 'Add table for 2');
      await _press(tester, _more);
      await _press(tester, _button);
      expect(picker.asked, <int>[3]);
      // Its own card knows nothing of guests, so the cart does not offer it.
      await _press(
        tester,
        find.bySemanticsLabel(const SeatLayerPickerStrings().expandCart).first,
      );
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_change, findsNothing);
    });

    testWidgets('asks for the guests in a part of its own, and that is it',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        builders: SeatLayerPickerBuilders(
          // It fills the room over the map, as a sheet with a list does.
          tablePrompt: (context, part) => Column(
            children: <Widget>[
              const Spacer(),
              TextButton(
                onPressed: () => part.controller.setTableQuantity(
                  label: 'V6',
                  quantity: 4,
                ),
                child: const Text('Four of us'),
              ),
            ],
          ),
        ),
      );
      expect(find.byType(SeatLayerPickerTablePrompt), findsNothing);
      expect(_card, findsNothing);
      await _press(tester, find.text('Four of us'));
      expect(find.text('Four of us'), findsNothing);
      expect(picker.controller.confirmedTicketCount, 4);
      expect(picker.controller.canCheckout, isTrue);

      // The seat card does not ask for the guests of a table in the cart either.
      await _press(
        tester,
        find.bySemanticsLabel(const SeatLayerPickerStrings().expandCart).first,
      );
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_change, findsNothing);
      await picker.pressAgain(tester);
      expect(_said('Guests'), findsNothing);
      expect(_answer(tester), 'Remove table');
      await _press(tester, _button);
      expect(picker.guests, isNull);
    });

    testWidgets('tells the seat card that it asks for the guests itself',
        (tester) async {
      for (final card in const <Widget>[
        SeatLayerConfirmCard(asksForGuests: false),
        SeatLayerPickerSeatConfirmation(asksForGuests: false),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final picker = _Picker();
        await picker.open(tester, own: card);
        expect(_said('Guests'), findsNothing);
        expect(_said('The whole table'), findsNothing);
        expect(_answer(tester), 'Add table');
        await _press(tester, _button);
        expect(picker.asked, isEmpty);
        expect(picker.told, <String>['selected V6 for 2']);
      }
    });

    testWidgets('has the prompt where the seat card is switched off',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        options: const SeatLayerPickerOptions(
          chrome: SeatLayerPickerChromeOptions(showConfirmCard: false),
        ),
      );
      expect(find.byType(SeatLayerPickerTablePrompt), findsOneWidget);
    });

    testWidgets('asks once with a prompt and a seat card', (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        own: Builder(
          builder: (context) {
            final table =
                SeatLayerPickerScope.stateOf(context).selection.firstOrNull;
            return Stack(
              children: <Widget>[
                const Align(
                  alignment: Alignment.bottomCenter,
                  child: SeatLayerConfirmCard(),
                ),
                if (table != null) SeatLayerPickerTablePrompt(table: table),
              ],
            );
          },
        ),
      );
      expect(_card, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SeatLayerPickerTablePrompt),
          matching: _card,
        ),
        findsOneWidget,
      );
    });

    testWidgets('needs no prompt beside the seat card', (tester) async {
      final picker = _Picker();
      await picker.open(tester, own: const SeatLayerConfirmCard());
      await _press(tester, _more);
      await _press(tester, _button);
      expect(picker.asked, <int>[3]);
      expect(picker.told, <String>['selected V6 for 3']);
    });

    testWidgets('puts "Change" in its cart when it says so', (tester) async {
      for (final changes in <bool>[false, true]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final own = _Picker()..guests = 4;
        await own.open(
          tester,
          own: SingleChildScrollView(
            child: SeatLayerCartList(changesGuests: changes),
          ),
        );
        expect(_change, changes ? findsOneWidget : findsNothing);
        if (!changes) continue;
        await _press(tester, _change);
        expect(own.controller.seatAwaitingRemoval?.label, 'V6');
      }
    });
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      final name = brightness.name;

      testWidgets('a table for three — $name', (tester) async {
        final picker = _Picker();
        await picker.open(
          tester,
          own: goldenSubject(const SeatLayerConfirmCard()),
          brightness: brightness,
        );
        await _press(tester, _more);
        await expectGolden(tester, 'table_card_$name');
      }, tags: goldenTag);

      testWidgets('a whole table — $name', (tester) async {
        final picker = _Picker(mode: 'whole');
        await picker.open(
          tester,
          own: goldenSubject(const SeatLayerConfirmCard()),
          brightness: brightness,
        );
        await expectGolden(tester, 'table_card_whole_$name');
      }, tags: goldenTag);

      testWidgets('a table in the cart, for one guest more — $name',
          (tester) async {
        final picker = _Picker()..guests = 4;
        await picker.open(
          tester,
          own: goldenSubject(
            const SeatLayerConfirmCard(mode: SeatLayerConfirmCardMode.remove),
          ),
          brightness: brightness,
        );
        await _press(tester, _more);
        await expectGolden(tester, 'table_card_change_$name');
      }, tags: goldenTag);

      testWidgets('its line in the cart — $name', (tester) async {
        final picker = _Picker()..guests = 4;
        await picker.open(
          tester,
          own: goldenSubject(const SeatLayerCartList(changesGuests: true)),
          brightness: brightness,
        );
        await expectGolden(tester, 'cart_table_$name');
      }, tags: goldenTag);
    }
  }, skip: goldenSkip);
}
