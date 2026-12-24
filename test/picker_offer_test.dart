// An event with a ticket offer: the banner in the page's words, the mark and
// the price before the offer beside each price it sets, and what the picker
// opens on.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_offer_banner.dart';
import 'package:seatlayer/src/picker/picker_price_list.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const _line = '€60 · 12 available · 2d 5h left';
const _detail = 'Seats at this price are limited.';

/// The offer as a page writes it.
Map<String, Object?> _early({String line = _line}) => <String, Object?>{
      'running': true,
      'earlyBird': true,
      'name': 'Early bird',
      'kicker': 'Current ticket offer',
      'line': line,
      'detail': _detail,
      'detailLabel': 'How the Early bird offer works',
    };

/// An offer on some ticket types only.
const Map<String, Object?> _types = <String, Object?>{
  'running': true,
  'earlyBird': false,
  'name': 'Members week',
  'kicker': null,
  'line': '2d 5h left',
  'detail': null,
  'detailLabel': null,
};

Map<String, Object?> _onOffer(
  double? before, {
  String name = 'Early bird',
  bool earlyBird = true,
}) =>
    <String, Object?>{
      'name': name,
      'earlyBird': earlyBird,
      'previousPrice': before,
    };

/// A venue with three prices, the first of them on offer.
Map<String, Object?> _snapshot({
  Object? offer,
  bool withSelection = false,
  bool onTypes = false,
  int revision = 1,
}) {
  final raw = pickerSnapshot(
    withSelection: withSelection,
    revision: revision,
    cartItems: !withSelection
        ? null
        : <Object?>[
            <String, Object?>{
              'lineKey': 'seat:A-1:adult',
              'label': 'A-1',
              'objectId': 'seat-a-1',
              'objectType': 'seat',
              'categoryKey': 'standard',
              'tierId': 'adult',
              'unitPrice': 60.0,
              'currency': 'EUR',
              'quantity': 1,
            },
          ],
    cartTotal: withSelection ? 60 : null,
  );
  Map<String, Object?> category(
    String key,
    String label,
    String color,
    double price, {
    Object? onOffer,
    List<Object?> tiers = const <Object?>[],
  }) =>
      <String, Object?>{
        'key': key,
        'label': label,
        'color': color,
        'priceMin': price,
        'priceMax': price,
        'available': 40,
        'notForSale': false,
        'tiers': tiers,
        if (onOffer != null) 'onOffer': onOffer,
      };
  final set = offer != null;
  return <String, Object?>{
    ...raw,
    'offer': offer,
    'catalog': <String, Object?>{
      ...raw['catalog']! as Map<String, Object?>,
      'categories': <Object?>[
        category(
          'standard',
          'Standard',
          '#635BFF',
          60,
          onOffer: !set
              ? null
              : onTypes
                  ? _onOffer(null, name: 'Members week', earlyBird: false)
                  : _onOffer(75),
          tiers: <Object?>[
            <String, Object?>{
              'id': 'adult',
              'name': 'Adult',
              'price': 60.0,
              if (set)
                'onOffer': onTypes
                    ? _onOffer(75, name: 'Members week', earlyBird: false)
                    : _onOffer(75),
            },
            <String, Object?>{'id': 'child', 'name': 'Child', 'price': 30.0},
          ],
        ),
        category('balcony', 'Balcony', '#27AE60', 40),
        category('boxes', 'Boxes', '#F2994A', 120),
      ],
    },
    'map': <String, Object?>{
      ...raw['map']! as Map<String, Object?>,
      'categoryFilter': <Object?>[],
    },
    if (withSelection)
      'selection': <String, Object?>{
        'seats': <Object?>[
          <String, Object?>{
            'id': 'seat-a-1',
            'label': 'A-1',
            'sectionLabel': 'Stalls',
            'rowLabel': 'A',
            'seatNumber': '1',
            'categoryKey': 'standard',
            'price': 60.0,
            'currency': 'EUR',
            'tierId': 'adult',
            'tiers': <Object?>[
              <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 60.0},
              <String, Object?>{'id': 'child', 'name': 'Child', 'price': 30.0},
            ],
          },
        ],
        'maxSelection': 10,
      },
  };
}

Future<FakePickerMap> _mount(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  Size size = phoneSize,
  Brightness brightness = Brightness.light,
  bool confirmSelection = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  final map = FakePickerMap();
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: goldenSubject(
          SeatLayerPickerAdaptiveLayout(
            onCheckout: (_) async {},
            builders: SeatLayerPickerBuilders(
              map: (context, part) => const SizedBox.expand(),
            ),
          ),
        ),
      ),
      options: SeatLayerPickerOptions(confirmSelection: confirmSelection),
      theme: const SeatLayerPickerThemeData(fontFamily: 'Roboto'),
      platformBrightness: brightness,
    ),
  );
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}

const Size _tablet = Size(1024, 768);

Finder get _banner => find.byType(SeatLayerPickerOfferBanner);

/// Opens the phone's cart as a buyer does.
Future<void> _openCart(WidgetTester tester) async {
  await tester.tap(
    find.bySemanticsLabel(const SeatLayerPickerStrings().expandCart).first,
  );
  await pumpToRest(tester);
}

void main() {
  group('what the page says', () {
    test('is read with its words, its marks and its prices', () {
      final snapshot =
          SeatLayerPickerSnapshot.fromJson(_snapshot(offer: _early()))!;
      expect(
        snapshot.offer,
        const SeatLayerTicketOffer(
          name: 'Early bird',
          earlyBird: true,
          kicker: 'Current ticket offer',
          line: _line,
          detail: _detail,
          detailLabel: 'How the Early bird offer works',
        ),
      );
      final standard = snapshot.categories.first;
      expect(standard.onOffer!.name, 'Early bird');
      expect(standard.onOffer!.earlyBird, isTrue);
      expect(standard.onOffer!.previousPrice, 75);
      expect(standard.tiers.first.onOffer!.previousPrice, 75);
      expect(standard.tiers.last.onOffer, isNull);
      expect(snapshot.categories.last.onOffer, isNull);
    });

    test('is nothing on an older page and where it makes no sense', () {
      expect(SeatLayerPickerSnapshot.fromJson(pickerSnapshot())!.offer, isNull);
      expect(SeatLayerTicketOffer.fromJson('soon'), isNull);
      expect(
        SeatLayerTicketOffer.fromJson(<String, Object?>{'line': 'x'}),
        isNull,
      );
      expect(SeatLayerPriceOffer.fromJson('Early bird'), isNull);
      final offer = SeatLayerTicketOffer.fromJson(
        <String, Object?>{'name': 'Spring', 'running': 'yes', 'line': 4},
      )!;
      expect(offer.line, isEmpty);
      expect(offer.kicker, isNull);
      expect(offer.earlyBird, isFalse);
    });

    test('names the offer of a price, by category and by ticket type', () {
      final state = const SeatLayerPickerState.initializing().applying(
        SeatLayerPickerSnapshot.fromJson(
          _snapshot(offer: _types, onTypes: true),
        )!,
      );
      expect(state.priceOfferOf('standard')!.previousPrice, isNull);
      expect(
        state.priceOfferOf('standard', tierId: 'adult')!.previousPrice,
        75,
      );
      expect(state.priceOfferOf('standard', tierId: 'child'), isNull);
      expect(state.priceOfferOf('balcony'), isNull);
      expect(state.priceOfferOf(null), isNull);
    });
  });

  group('on a phone', () {
    testWidgets('a price chip strikes the price before', (tester) async {
      await _mount(tester, _snapshot(offer: _early()));
      final before = tester.widget<Text>(find.text('€75'));
      expect(before.style!.decoration, TextDecoration.lineThrough);
      expect(
        tester.getRect(find.text('€75')).right,
        lessThan(tester.getRect(find.text('€60')).left),
      );
      expect(find.bySemanticsLabel('Standard — €60, Early bird'), findsWidgets);
      expect(find.bySemanticsLabel('Balcony — €40'), findsWidgets);
    });

    testWidgets('the open cart has the banner, and "i" says how it works',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = await _mount(tester, _snapshot(offer: _early()));
      // Behind the collapsed row: the map keeps its room.
      expect(find.text('Early bird').hitTestable(), findsNothing);

      await _openCart(tester);
      expect(find.text('Early bird').hitTestable(), findsOneWidget);
      expect(find.text('Current ticket offer'), findsOneWidget);
      expect(find.text(_line), findsOneWidget);
      expect(
        find.bySemanticsLabel('Current ticket offer, Early bird, $_line'),
        findsOneWidget,
      );
      expect(find.text(_detail), findsNothing);
      final info = find.bySemanticsLabel('How the Early bird offer works');
      expect(tester.getSize(info).height, 44);
      await tester.tap(info);
      await pumpToRest(tester);
      expect(find.text(_detail).hitTestable(), findsOneWidget);

      // The next minute keeps it open, and the offer's end takes it all away.
      map.emit(_snapshot(offer: _early(line: '€60 · 1m left'), revision: 2));
      await pumpToRest(tester);
      expect(find.text('€60 · 1m left'), findsOneWidget);
      expect(find.text(_detail), findsOneWidget);
      map.emit(_snapshot(revision: 3));
      await pumpToRest(tester);
      expect(find.text('Early bird'), findsNothing);
      expect(find.text('€75'), findsNothing);
      expect(tester.getSize(_banner).height, 0);
      handle.dispose();
    });

    testWidgets('an offer on ticket types says its name and its end only',
        (tester) async {
      await _mount(tester, _snapshot(offer: _types, onTypes: true));
      await _openCart(tester);
      expect(find.text('Members week').hitTestable(), findsOneWidget);
      expect(find.text('2d 5h left').hitTestable(), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsWidgets);
      expect(
        find.descendant(
          of: _banner,
          matching: find.byIcon(Icons.info_outline_rounded),
        ),
        findsNothing,
      );
      // The category alone names no price before; its type does.
      expect(find.text('€75'), findsNothing);
    });

    testWidgets('a ticket in the cart has the mark, and says the offer',
        (tester) async {
      await _mount(tester, _snapshot(offer: _early(), withSelection: true));
      await _openCart(tester);
      final card = find.byType(SeatLayerCartCard);
      expect(
        find.descendant(of: card, matching: find.byType(SeatLayerOfferMark)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'Seat 1.*, Early bird, €')),
        findsOneWidget,
      );
    });

    testWidgets('the seat card names the offer on its ticket type',
        (tester) async {
      await _mount(
        tester,
        _snapshot(offer: _types, onTypes: true, withSelection: true),
        confirmSelection: true,
      );
      final card = find.byType(SeatLayerConfirmCard);
      expect(card, findsOneWidget);
      final badge =
          find.descendant(of: card, matching: find.byType(SeatLayerOfferBadge));
      expect(badge, findsOneWidget);
      expect(
        tester.getRect(badge).top,
        greaterThan(tester.getRect(find.text('Adult')).top),
      );
      expect(
        find.bySemanticsLabel(RegExp('Adult · Members week · €60')),
        findsOneWidget,
      );
    });

    testWidgets('large text keeps every word of the banner', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _mount(tester, _snapshot(offer: _early()),
          size: const Size(320, 640));
      await _openCart(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text(_line)).width, lessThanOrEqualTo(320));
    });
  });

  group('beside the map', () {
    testWidgets('the banner stands over the prices, and a row has the mark',
        (tester) async {
      await _mount(tester, _snapshot(offer: _early()), size: _tablet);
      final list = find.byType(SeatLayerWidePriceList);
      expect(
        tester.getRect(_banner).bottom,
        lessThan(tester.getRect(find.text('Ticket prices')).top),
      );
      expect(
        find.descendant(of: list, matching: find.byType(SeatLayerOfferMark)),
        findsOneWidget,
      );
      final before = tester.getRect(find.text('€75'));
      final now =
          tester.getRect(find.descendant(of: list, matching: find.text('€60')));
      expect(before.right, lessThan(now.left));
      expect(before.center.dy, closeTo(now.center.dy, 2));
    });

    testWidgets('an event without an offer looks as before', (tester) async {
      await _mount(tester, _snapshot(), size: _tablet);
      expect(tester.getSize(_banner).height, 0);
      expect(find.byType(SeatLayerOfferMark), findsNothing);
    });
  });

  group('what the picker opens on', () {
    test('is the chart\'s own choice, and an app can say another', () {
      expect(
        const SeatLayerPickerOptions().toBridgeConfig()['initialBuyerView'],
        'chart',
      );
      expect(
        const SeatLayerPickerOptions(
          initialBuyerView: SeatLayerInitialBuyerView.map,
        ).toBridgeConfig()['initialBuyerView'],
        'map',
      );
      expect(
        const SeatLayerPickerOptions(
          initialBuyerView: SeatLayerInitialBuyerView.venue3D,
        ).toBridgeConfig()['initialBuyerView'],
        'venue3d',
      );
    });

    test('is the map in an app that switched 3D off', () {
      expect(
        const SeatLayerPickerOptions(enable3D: false)
            .toBridgeConfig()
            .containsKey('initialBuyerView'),
        isFalse,
      );
    });
  });

  group('pictures', () {
    for (final brightness in Brightness.values) {
      testWidgets(
        'offer_cart_${brightness.name}',
        tags: goldenTag,
        (tester) async {
          await _mount(
            tester,
            _snapshot(offer: _early(), withSelection: true),
            brightness: brightness,
          );
          await _openCart(tester);
          await expectGolden(tester, 'offer_cart_${brightness.name}');
        },
      );
      testWidgets(
        'offer_wide_${brightness.name}',
        tags: goldenTag,
        (tester) async {
          await _mount(
            tester,
            _snapshot(offer: _early()),
            size: _tablet,
            brightness: brightness,
          );
          await expectGolden(tester, 'offer_wide_${brightness.name}');
        },
      );
    }
  }, skip: goldenSkip);
}
