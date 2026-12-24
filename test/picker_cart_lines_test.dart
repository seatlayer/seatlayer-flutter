// A cart card is two lines: the place's whole name, then where in it the
// ticket is, with the price and the actions at the end. Neither a long name nor
// large text cuts the seat's own number.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_cart_facts.dart';
import 'package:seatlayer/src/picker/picker_cart_list.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const String _long = 'Upper Grand Circle Balcony Left Wing Standing Terrace';

/// The fixture snapshot with [seat] over its one seat and [line] over its line.
Map<String, Object?> _snapshot({
  Map<String, Object?> seat = const <String, Object?>{},
  Map<String, Object?> line = const <String, Object?>{},
  bool seated = true,
}) {
  final base = pickerSnapshot();
  final cart = Map<String, Object?>.from(base['cart']! as Map<String, Object?>);
  cart['items'] = <Object?>[
    <String, Object?>{
      ...(cart['items']! as List<Object?>).single! as Map<String, Object?>,
      ...line,
    },
  ];
  final selection = Map<String, Object?>.from(
    base['selection']! as Map<String, Object?>,
  );
  selection['seats'] = <Object?>[
    if (seated)
      <String, Object?>{
        ...(selection['seats']! as List<Object?>).single!
            as Map<String, Object?>,
        ...seat,
      },
  ];
  return <String, Object?>{...base, 'cart': cart, 'selection': selection};
}

Future<void> _pump(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  double width = 340,
  double text = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  final map = FakePickerMap(bundle: thumbnailBundle());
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
  map.emit(snapshot);
  await tester.pumpAndSettle();
}

/// The words of the card's second line, with ordinary spaces.
String _facts(WidgetTester tester) => tester
    .widgetList<RichText>(
      find.descendant(
        of: find.byType(PickerCartFactsLine),
        matching: find.byType(RichText),
      ),
    )
    .map((text) => text.text.toPlainText().replaceAll('\u00a0', ' '))
    .join('\n');

void main() {
  testWidgets('the name, then the row and the seat with their words',
      (tester) async {
    await _pump(tester, _snapshot());
    expect(find.text('Gallery'), findsOneWidget);
    expect(_facts(tester), 'Row A · Seat 1');
    // The colour of the category leads the card, and the name is read out.
    expect(find.textContaining('Standard'), findsNothing);
    expect(
      tester.getSemantics(find.byType(SeatLayerCartCard)).label,
      allOf(contains('Standard'), contains('Gallery · Row A · Seat 1')),
    );
  }, semanticsEnabled: true);

  for (final (text, width) in <(double, double)>[(1, 340), (2, 292)]) {
    testWidgets('nothing on the card is cut at $width wide, text $text',
        (tester) async {
      await _pump(
        tester,
        _snapshot(
          seat: <String, Object?>{'sectionLabel': _long, 'seatNumber': '114'},
        ),
        width: width,
        text: text,
      );
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(SeatLayerCartCard));
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(SeatLayerCartCard),
          matching: find.byType(RichText),
        ),
      )) {
        expect(paragraph.maxLines, isNull);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
        final box = paragraph.localToGlobal(Offset.zero) & paragraph.size;
        expect(card.contains(box.topLeft), isTrue);
        expect(card.contains(box.bottomRight), isTrue);
      }
      expect(_facts(tester), endsWith('Seat 114'));
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('the price and the actions end the second line, $direction',
        (tester) async {
      await _pump(tester, _snapshot(), direction: direction);
      final facts = tester.getRect(find.byType(PickerCartFactsLine));
      final price = tester.getRect(find.text('€25'));
      final eye = tester.getRect(find.byIcon(Icons.visibility_outlined));
      final cross = tester.getRect(find.byIcon(Icons.close_rounded));
      for (final part in <Rect>[price, eye, cross]) {
        expect(part.center.dy, moreOrLessEquals(facts.center.dy, epsilon: 1));
      }
      final row = <double>[
        facts.center.dx,
        price.center.dx,
        eye.center.dx,
        cross.center.dx,
      ];
      final ordered = <double>[...row]..sort();
      expect(
        direction == TextDirection.ltr ? row : row.reversed.toList(),
        ordered,
      );
      final card = tester.getRect(find.byType(SeatLayerCartCard));
      for (final target in tester.widgetList(find.byType(IconButton))) {
        final box = tester.getRect(find.byWidget(target));
        expect(
            box.size, const Size.square(SeatLayerSizeTokens.minimumHitTarget));
        expect(card.expandToInclude(box), card);
      }
      // The name has a line of its own above them.
      expect(
        tester.getRect(find.text('Gallery')).bottom,
        lessThanOrEqualTo(price.top),
      );
    });
  }

  testWidgets('a standing area is named, and counts its tickets',
      (tester) async {
    await _pump(
      tester,
      _snapshot(
        seated: false,
        line: <String, Object?>{
          'label': 'floor',
          'displayLabel': 'Standing floor',
          'objectId': 'floor',
          'objectType': 'ga',
          'quantity': 2,
        },
      ),
    );
    expect(find.text('Standing floor'), findsOneWidget);
    expect(_facts(tester), '2 tickets');
  });

  testWidgets('a chosen ticket type ends the facts', (tester) async {
    const tiers = <Object?>[
      <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 25.0},
      <String, Object?>{'id': 'child', 'name': 'Child', 'price': 12.0},
    ];
    await _pump(
      tester,
      _snapshot(
        seat: <String, Object?>{'tiers': tiers, 'tierId': 'child'},
        line: <String, Object?>{'tierId': 'child'},
      ),
    );
    expect(_facts(tester), 'Row A · Seat 1 · Child');
  });

  testWidgets('one ticket type is no choice, and is not said', (tester) async {
    await _pump(
      tester,
      _snapshot(
        seat: const <String, Object?>{
          'tiers': <Object?>[
            <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 25.0},
          ],
          'tierId': 'adult',
        },
      ),
    );
    expect(_facts(tester), 'Row A · Seat 1');
  });
}
