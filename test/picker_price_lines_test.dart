// What the prices say on the phone's chips and in the wide list: the prices of
// the places on sale, whole suites as one, and "Free".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Map<String, Object?> _category(
  String key,
  String label, {
  double price = 0,
  double? from,
  double? to,
  Object? suites,
  Object? onOffer,
  List<Object?> tiers = const <Object?>[],
}) =>
    <String, Object?>{
      'key': key,
      'label': label,
      'color': '#635BFF',
      'price': price,
      if (from != null) 'priceMin': from,
      if (to != null) 'priceMax': to,
      if (suites != null) 'wholeSuites': suites,
      if (onOffer != null) 'onOffer': onOffer,
      'available': 40,
      'notForSale': false,
      'tiers': tiers,
    };

Map<String, Object?> _suites({
  bool beside = false,
  double? from,
  double? to,
  String? text,
}) =>
    <String, Object?>{
      'label': 'Whole suite',
      'beside': beside,
      'priceMin': from,
      'priceMax': to,
      'priceText': text,
    };

Map<String, Object?> _snapshot(List<Object?> categories) {
  final raw = pickerSnapshot(withSelection: false);
  return <String, Object?>{
    ...raw,
    'catalog': <String, Object?>{
      ...raw['catalog']! as Map<String, Object?>,
      'categories': categories,
    },
    'map': <String, Object?>{
      ...raw['map']! as Map<String, Object?>,
      'categoryFilter': <Object?>[],
    },
  };
}

const Size _tablet = Size(1024, 768);

Future<FakePickerMap> _mount(
  WidgetTester tester,
  List<Object?> categories, {
  Size size = phoneSize,
  SeatLayerPickerPricing? pricing,
}) async {
  final map = FakePickerMap();
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(
        onCheckout: (_) async {},
        builders: SeatLayerPickerBuilders(
          map: (context, part) => const SizedBox.expand(),
        ),
      ),
      options: SeatLayerPickerOptions(pricing: pricing),
    ),
  );
  map.emit(_snapshot(categories));
  await pumpToRest(tester);
  return map;
}

final List<Object?> _hall = <Object?>[
  _category('stalls', 'Stalls', price: 30, from: 30, to: 40),
  _category('balcony', 'Balcony', price: 0, from: 0, to: 0),
  _category(
    'suites',
    'Suites',
    price: 600,
    from: 600,
    to: 600,
    suites: _suites(beside: true, from: 9000, to: 12000),
  ),
  _category(
    'loge',
    'Loges',
    price: 600,
    suites: _suites(text: 'On request'),
  ),
  _category('press', 'Terrace'),
];

void main() {
  group('a category', () {
    SeatLayerPickerCategory read(Object? raw) =>
        SeatLayerPickerCategory.fromJson(raw)!;

    test('has the prices the page counted, before its own', () {
      final one = read(_category('a', 'A', price: 30, from: 12, to: 90));
      expect((one.priceMin, one.priceMax, one.hasPrice), (12, 90, true));
      expect(one.wholeSuites, isNull);
    });

    test('has its own on an older page, and those of its ticket types', () {
      final own = read(_category('a', 'A', price: 30));
      expect((own.priceMin, own.priceMax, own.hasPrice), (30, 30, true));
      final types = read(_category('a', 'A', price: 30, tiers: <Object?>[
        <String, Object?>{'id': 'x', 'name': 'X', 'price': 30.0},
        <String, Object?>{'id': 'y', 'name': 'Y', 'price': 20.0},
      ]));
      expect((types.priceMin, types.priceMax), (20, 30));
    });

    test('at 0 is free only where the page counted it', () {
      expect(read(_category('a', 'A', from: 0, to: 0)).hasPrice, isTrue);
      expect(read(_category('a', 'A')).hasPrice, isFalse);
    });

    test('says what its whole suites cost, or that buyers ask', () {
      final beside = read(_hall[2]).wholeSuites!;
      expect(
        (beside.label, beside.beside, beside.priceMin, beside.priceMax),
        ('Whole suite', true, 9000, 12000),
      );
      final asked = read(_hall[3]).wholeSuites!;
      expect((asked.beside, asked.priceMin), (false, null));
      expect(asked.priceText, 'On request');
      expect(SeatLayerCategorySuites.fromJson('yes'), isNull);
      expect(
        SeatLayerCategorySuites.fromJson(<String, Object?>{'label': 'Suite'}),
        isNull,
      );
    });
  });

  testWidgets('the wide list prints both ends, and a line for whole suites',
      (tester) async {
    final map = await _mount(tester, _hall, size: _tablet);
    expect(find.text('Ticket prices'), findsOneWidget);
    for (final line in <String>[
      'Stalls — €30–€40',
      'Balcony — Free',
      'Suites — €600',
      'Whole suite — €9,000–€12,000',
      'Loges — On request',
      'Terrace',
    ]) {
      expect(find.bySemanticsLabel(line), findsOneWidget, reason: line);
    }
    expect(
      tester.getTopLeft(find.text('Whole suite')).dy,
      greaterThan(tester.getTopLeft(find.text('Suites')).dy),
    );

    // Either line of a category filters the map by it.
    await tester.tap(find.text('Whole suite'));
    await pumpToRest(tester);
    expect(
      '${map.callsTo('picker.setCategoryFilter').single.$2}',
      contains('suites'),
    );
  });

  testWidgets('a long price in large text goes under its name', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _mount(
      tester,
      _hall,
      size: _tablet,
      pricing: SeatLayerPickerPricing(
        formatter: (amount, currency) => 'CHF ${amount.toStringAsFixed(2)}',
      ),
    );
    final name = tester.getRect(find.text('Stalls'));
    final price = tester.getRect(find.text('CHF 30.00–CHF 40.00'));
    expect(price.top, greaterThanOrEqualTo(name.bottom));
    expect(price.right, greaterThan(name.right));
    // A short one stays on the line.
    expect(
      tester.getCenter(find.text('CHF 600.00')).dy,
      closeTo(tester.getCenter(find.text('Suites')).dy, 1),
    );
  });

  testWidgets('a chip prints the floor', (tester) async {
    await _mount(tester, _hall);
    for (final chip in <String>['€30+', 'Free', '€600', '€9,000+']) {
      expect(find.text(chip, skipOffstage: false), findsOneWidget,
          reason: chip);
    }
    expect(find.bySemanticsLabel('Stalls — €30+'), findsOneWidget);
    await tester.drag(find.text('€600'), const Offset(-400, 0));
    await pumpToRest(tester);
    expect(find.text('On request'), findsOneWidget);
    expect(find.text('Terrace'), findsOneWidget);
  });

  testWidgets('where everything is free the list names categories only',
      (tester) async {
    await _mount(
      tester,
      <Object?>[
        _category('a', 'Stalls', from: 0, to: 0),
        _category('b', 'Balcony', from: 0, to: 0),
      ],
      size: _tablet,
    );
    expect(find.text('Seat categories'), findsOneWidget);
    expect(find.text('Ticket prices'), findsNothing);
    expect(find.text('Free'), findsNothing);
    expect(find.bySemanticsLabel('Stalls'), findsOneWidget);
  });

  testWidgets('an app that formats amounts writes 0 itself', (tester) async {
    await _mount(
      tester,
      _hall,
      size: _tablet,
      pricing: SeatLayerPickerPricing(
        formatter: (amount, currency) => '${amount.round()} pts',
      ),
    );
    expect(find.bySemanticsLabel('Balcony — 0 pts'), findsOneWidget);
    expect(find.bySemanticsLabel('Stalls — 30 pts–40 pts'), findsOneWidget);
  });
}
