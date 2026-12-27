// The seats of one row share a card: the section and the row once, and each
// seat as its number with a × of its own. A place alone in its row, a table
// booked as one and a standing area keep the card of one ticket.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_cart_facts.dart';
import 'package:seatlayer/src/picker/picker_cart_list.dart';
import 'package:seatlayer/src/picker/picker_cart_rows.dart';
import 'package:seatlayer/src/picker/picker_seat_lift.dart'
    show seatLayerFrameSeatCommand;
import 'package:seatlayer/src/picker/picker_tokens.g.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// One ticket of the cart: where it is, what it costs, and what else the page
/// says about its seat.
typedef _Ticket = ({
  String section,
  String row,
  String number,
  double price,
  Map<String, Object?> seat,
});

_Ticket _seat(
  String row,
  String number, {
  String section = 'Stalls',
  double price = 40,
  Map<String, Object?> seat = const <String, Object?>{},
}) =>
    (section: section, row: row, number: number, price: price, seat: seat);

Map<String, Object?> _cart(List<_Ticket> tickets) {
  final snapshot = snapshotWithTicketCount(tickets.length);
  final cart = snapshot['cart']! as Map<String, Object?>;
  final selection = snapshot['selection']! as Map<String, Object?>;
  final items = (cart['items']! as List<Object?>).cast<Map<String, Object?>>();
  final seats =
      (selection['seats']! as List<Object?>).cast<Map<String, Object?>>();
  Map<String, Object?> place(_Ticket ticket) => <String, Object?>{
        'sectionLabel': ticket.section,
        'rowLabel': ticket.row,
        'seatNumber': ticket.number,
      };
  cart['items'] = <Object?>[
    for (final (index, ticket) in tickets.indexed)
      <String, Object?>{
        ...items[index],
        ...place(ticket),
        'unitPrice': ticket.price,
        'total': ticket.price,
        if (ticket.seat['tierId'] case final tier?) 'tierId': tier,
      },
  ];
  selection['seats'] = <Object?>[
    for (final (index, ticket) in tickets.indexed)
      <String, Object?>{
        ...seats[index],
        ...place(ticket),
        ...ticket.seat,
      },
  ];
  return snapshot;
}

Future<FakePickerMap> _pump(
  WidgetTester tester,
  List<_Ticket> tickets, {
  double width = 362,
  double text = 1,
  bool views = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  final map = views
      ? FakePickerMap(bundle: thumbnailBundle())
      : FakePickerMap(
          bundle: nativeChromeBundle(
            commands: const <String>[seatLayerFrameSeatCommand],
          ),
        );
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(
      map,
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: const SingleChildScrollView(child: SeatLayerCartList()),
            ),
          ),
        ),
      ),
    ),
  );
  map.emit(_cart(tickets));
  await tester.pumpAndSettle();
  return map;
}

/// Every run of words on the cards, in the order they are drawn.
List<String> _words(WidgetTester tester) => <String>[
      for (final element in find
          .descendant(
            of: find.byType(SeatLayerCartList),
            matching: find.byType(RichText),
          )
          .evaluate())
        if ((element.widget as RichText)
                .text
                .toPlainText()
                .replaceAll('\u00a0', ' ')
            case final String words
            // An icon is a run of one private character.
            when words.isNotEmpty && words.runes.first < 0xe000)
          words,
    ];

final Finder _crosses = find.widgetWithIcon(IconButton, Icons.close_rounded);

void main() {
  test('seat 6 stands before seat 10, and 10 before 10A', () {
    final seats = <String>['10A', '10', '6', 'B2', 'B11', 'A3']
      ..sort(pickerCompareSeats);
    expect(seats, <String>['6', '10', '10A', 'A3', 'B2', 'B11']);
  });

  testWidgets('seats of one row share a card, in their order', (tester) async {
    await _pump(tester, <_Ticket>[
      _seat('A', '10'),
      _seat('C', '9'),
      _seat('A', '5'),
      _seat('A', '6'),
    ]);
    expect(find.byType(PickerCartRowCard), findsOneWidget);
    expect(find.byType(SeatLayerCartCard), findsOneWidget);
    expect(_words(tester), <String>[
      'Stalls · Row A',
      '3 × €40',
      '5',
      '6',
      '10',
      'Stalls · Row C · Seat 9',
      '€40',
    ]);
    // The row's card stands where its first seat was chosen.
    expect(
      tester.getTopLeft(find.byType(PickerCartRowCard)).dy,
      lessThan(tester.getTopLeft(find.byType(SeatLayerCartCard)).dy),
    );
  });

  testWidgets('a seat number like the name of its section is said too',
      (tester) async {
    await _pump(tester, <_Ticket>[_seat('A', '6', section: '6')]);
    expect(_words(tester), <String>['6 · Row A · Seat 6', '€40']);
  });

  testWidgets('the same row in another section is another card',
      (tester) async {
    await _pump(tester, <_Ticket>[
      _seat('A', '1'),
      _seat('A', '2', section: 'Balcony'),
    ]);
    expect(find.byType(PickerCartRowCard), findsNothing);
    expect(find.byType(SeatLayerCartCard), findsNWidgets(2));
  });

  testWidgets('a table with the number of a row is another card',
      (tester) async {
    const chair = <String, Object?>{'displayType': 'Table'};
    await _pump(tester, <_Ticket>[
      _seat('5', '1'),
      _seat('5', '1', seat: chair),
      _seat('5', '2', seat: chair),
    ]);

    expect(find.byType(SeatLayerCartCard), findsOneWidget);
    final row = find.byType(PickerCartRowCard);
    expect(row, findsOneWidget);
    expect(tester.widget<PickerCartRowCard>(row).lines, hasLength(2));
    expect(
      find.descendant(
        of: row,
        matching: find.textContaining('Table', findRichText: true),
      ),
      findsWidgets,
    );
  });

  testWidgets('each price is said once, beside the seats that cost it',
      (tester) async {
    const tiers = <Object?>[
      <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 40.0},
      <String, Object?>{'id': 'child', 'name': 'Child', 'price': 20.0},
    ];
    Map<String, Object?> type(String id) =>
        <String, Object?>{'tiers': tiers, 'tierId': id};
    await _pump(tester, <_Ticket>[
      _seat('A', '1', seat: type('adult')),
      _seat('A', '2', price: 20, seat: type('child')),
      _seat('A', '3', seat: type('adult')),
    ]);
    expect(_words(tester), <String>[
      'Stalls · Row A · 3 seats',
      '1',
      '3',
      'Adult · 2 × €40',
      '2',
      'Child · €20',
    ]);
  });

  testWidgets('a seat with a note makes the row a list, with every price',
      (tester) async {
    await _pump(tester, <_Ticket>[
      _seat(
        'A',
        '1',
        seat: const <String, Object?>{
          'commercial': <String, Object?>{
            'restrictedView': true,
            'note': 'A pillar on the left',
          },
        },
      ),
      _seat('A', '2'),
    ]);
    expect(_words(tester), <String>[
      'Stalls · Row A · 2 seats',
      'Seat 1',
      'Restricted view A pillar on the left',
      '€40',
      'Seat 2',
      '€40',
    ]);
  });

  testWidgets('a view to open makes the row a list with an eye',
      (tester) async {
    final map = await _pump(
      tester,
      <_Ticket>[_seat('A', '1'), _seat('A', '2')],
      views: true,
    );
    final eyes = find.widgetWithIcon(IconButton, Icons.visibility_outlined);
    expect(eyes, findsNWidgets(2));
    await tester.tap(eyes.last);
    await tester.pumpAndSettle();
    expect(map.callsTo('picker.openSeatView'), hasLength(1));
  });

  testWidgets('a × takes its own seat out, and no other', (tester) async {
    final map = await _pump(tester, <_Ticket>[
      _seat('A', '10'),
      _seat('A', '5'),
      _seat('A', '6'),
    ]);
    // Seat 5 was chosen second and stands first.
    await tester.tap(_crosses.first);
    await tester.pump();
    expect(
      map.callsTo('picker.removeCartLine').single.toString(),
      contains('A-2'),
    );
  });

  testWidgets('a press on a number takes the map to the seat', (tester) async {
    final map =
        await _pump(tester, <_Ticket>[_seat('A', '5'), _seat('A', '6')]);
    final chip = tester.getRect(find.text('6'));
    await tester.tapAt(chip.center);
    await tester.pumpAndSettle();
    expect(map.callsTo('picker.removeCartLine'), isEmpty);
    expect(map.callsTo(seatLayerFrameSeatCommand), hasLength(1));
  });

  for (final direction in TextDirection.values) {
    testWidgets('four seats and their × stand side by side, $direction',
        (tester) async {
      await _pump(
        tester,
        <_Ticket>[
          for (var seat = 1; seat < 5; seat++) _seat('A', '$seat'),
        ],
        direction: direction,
      );
      final targets = <Rect>[
        for (final cross in tester.widgetList(_crosses))
          tester.getRect(find.byWidget(cross)),
      ];
      expect(targets, hasLength(4));
      final card = tester.getRect(find.byType(PickerCartRowCard));
      for (final (index, target) in targets.indexed) {
        expect(
          target.size,
          const Size.square(SeatLayerSizeTokens.minimumHitTarget),
        );
        expect(card.expandToInclude(target), card);
        expect(target.top, targets.first.top);
        if (index > 0) expect(target.overlaps(targets[index - 1]), isFalse);
      }
    });
  }

  for (final (text, width) in <(double, double)>[(1, 292), (2, 292)]) {
    testWidgets('nothing on the card is cut at $width wide, text $text',
        (tester) async {
      await _pump(
        tester,
        <_Ticket>[
          for (final (number, price) in <(String, double)>[
            ('101', 1180),
            ('102', 1180),
            ('103A', 940),
          ])
            _seat(
              'AA',
              number,
              section: 'Upper Grand Circle Balcony Left Wing',
              price: price,
            ),
        ],
        width: width,
        text: text,
      );
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(PickerCartRowCard));
      for (final words in tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(PickerCartRowCard),
          matching: find.byType(RichText),
        ),
      )) {
        expect(words.overflow, isNot(TextOverflow.ellipsis));
        final box = words.localToGlobal(Offset.zero) & words.size;
        expect(card.expandToInclude(box), card);
      }
    });
  }

  testWidgets('a price longer than half of the line has a line of its own',
      (tester) async {
    Future<(Rect, Rect)> places(double text) async {
      await _pump(
        tester,
        <_Ticket>[
          for (final number in <String>['6', '7'])
            _seat('C', number, price: 12075.75),
        ],
        width: 292,
        text: text,
      );
      return (
        tester.getRect(find.textContaining('Row', findRichText: true).first),
        tester.getRect(find.textContaining('×', findRichText: true).first),
      );
    }

    final (heading, price) = await places(1);
    expect(price.top, heading.top);
    final (tallHeading, longPrice) = await places(1.6);
    expect(longPrice.top, greaterThanOrEqualTo(tallHeading.bottom));
    expect(longPrice.right, closeTo(price.right, 1));
    final words = tester.renderObject<RenderParagraph>(
      find.textContaining('×', findRichText: true).first,
    );
    expect(words.size.width,
        greaterThanOrEqualTo(words.getMaxIntrinsicWidth(double.infinity)));
  });

  testWidgets('a screen reader hears the row, then each seat with its price',
      (tester) async {
    await _pump(tester, <_Ticket>[_seat('A', '5'), _seat('A', '6')]);
    expect(find.bySemanticsLabel('Stalls · Row A, 2 seats'), findsOneWidget);
    expect(find.bySemanticsLabel('Row A · Seat 5, €40'), findsOneWidget);
    expect(find.bySemanticsLabel('Row A · Seat 6, €40'), findsOneWidget);
    expect(find.byTooltip('Remove seat Stalls 6'), findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('what the words of a chip say is only the number',
      (tester) async {
    await _pump(tester, <_Ticket>[_seat('A', '5'), _seat('A', '6')]);
    expect(
      tester
          .widgetList<PickerCartText>(find.byType(PickerCartText))
          .map((words) => words.name),
      <String>['Stalls', '5', '6'],
    );
  });
}
