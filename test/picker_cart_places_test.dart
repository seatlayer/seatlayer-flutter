// A ticket that leaves the cart leaves its place behind for a moment, and the
// place closes: the cards under it move up instead of jumping.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_cart_list.dart';
import 'package:seatlayer/src/picker/picker_cart_places.dart';
import 'package:seatlayer/src/picker/picker_cart_rows.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// A cart of [seats], each a row and a number: "A 1".
Map<String, Object?> _cart(List<String> seats, {int revision = 2}) {
  final snapshot = snapshotWithTicketCount(seats.length, revision: revision);
  final cart = snapshot['cart']! as Map<String, Object?>;
  final selection = snapshot['selection']! as Map<String, Object?>;
  final items = (cart['items']! as List<Object?>).cast<Map<String, Object?>>();
  final picked =
      (selection['seats']! as List<Object?>).cast<Map<String, Object?>>();
  Map<String, Object?> place(String seat) => <String, Object?>{
        'label': seat,
        'objectId': 'object $seat',
        'sectionLabel': 'Stalls',
        'rowLabel': seat.split(' ').first,
        'seatNumber': seat.split(' ').last,
      };
  cart['items'] = <Object?>[
    for (final (index, seat) in seats.indexed)
      <String, Object?>{...items[index], ...place(seat), 'lineKey': seat},
  ];
  selection['seats'] = <Object?>[
    for (final (index, seat) in seats.indexed)
      <String, Object?>{...picked[index], ...place(seat), 'id': 'id $seat'},
  ];
  return snapshot;
}

/// The list over a mark that shows how high it is.
Future<FakePickerMap> _pump(
  WidgetTester tester,
  List<String> seats, {
  bool still = false,
}) async {
  final map = FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(
      map,
      MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: const Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 362,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[SeatLayerCartList(), SizedBox(key: _under)],
            ),
          ),
        ),
      ),
    ),
  );
  map.emit(_cart(seats));
  await tester.pumpAndSettle();
  return map;
}

/// The page's new cart, and the first frame that draws it.
Future<void> _change(
  WidgetTester tester,
  FakePickerMap map,
  Map<String, Object?> cart,
) async {
  map.emit(cart);
  await tester.idle();
  await tester.pump();
}

const Key _under = ValueKey<String>('under the list');

double _height(WidgetTester tester) => tester.getTopLeft(find.byKey(_under)).dy;

/// The tops of what is under the list, frame by frame, until nothing moves.
Future<List<double>> _film(WidgetTester tester, double Function() at) async {
  final film = <double>[at()];
  for (var frame = 0; frame < 30; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    film.add(at());
  }
  return film;
}

/// Goes from its first to its last value without a step longer than three
/// tenths of the way, and never back.
Matcher get _smooth => predicate<List<double>>((film) {
      final way = film.first - film.last;
      if (way.abs() < 1) return false;
      for (var index = 1; index < film.length; index++) {
        final step = (film[index - 1] - film[index]) / way;
        if (step < -.001 || step > .3) return false;
      }
      return true;
    }, 'moves without a jump');

Finder _cross(String seat) => find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is PickerCartPlace && widget.key == ValueKey(seat),
      ),
      matching: find.widgetWithIcon(IconButton, Icons.close_rounded),
    );

void main() {
  testWidgets('the place of a card closes, and the ones under it move up',
      (tester) async {
    final map = await _pump(tester, <String>['A 1', 'B 1', 'C 1']);
    final before = _height(tester);

    await _change(tester, map, _cart(<String>['A 1', 'C 1'], revision: 3));
    expect(_height(tester), before, reason: 'nothing jumps in the first frame');
    final film = await _film(tester, () => _height(tester));

    expect(film, _smooth);
    expect(find.byType(SeatLayerCartCard), findsNWidgets(2));
    // As high as a cart that never had the third one.
    await _pump(tester, <String>['A 1', 'C 1']);
    expect(film.last, _height(tester));
  });

  testWidgets('the first card takes the gap under it along', (tester) async {
    final map = await _pump(tester, <String>['A 1', 'B 1']);

    await _change(tester, map, _cart(<String>['B 1'], revision: 3));
    final film = await _film(tester, () => _height(tester));

    expect(film, _smooth);
    expect(film.last, tester.getSize(find.byType(SeatLayerCartCard)).height);
  });

  testWidgets('a seat of a row leaves its place, and the next ones close up',
      (tester) async {
    final map = await _pump(tester, <String>['A 1', 'A 2', 'A 3']);
    double third() => tester.getTopLeft(_cross('A 3')).dx;
    final high = _height(tester);

    await _change(tester, map, _cart(<String>['A 1', 'A 3'], revision: 3));
    // The heading counts at once.
    expect(
        find.textContaining(RegExp('2.×'), findRichText: true), findsOneWidget);
    final film = await _film(tester, third);

    expect(film, _smooth);
    expect(_height(tester), high);
    expect(_cross('A 2'), findsNothing);
  });

  testWidgets('a row of two gets smaller when one seat is left',
      (tester) async {
    final map = await _pump(tester, <String>['A 1', 'A 2', 'B 1']);

    await _change(tester, map, _cart(<String>['A 1', 'B 1'], revision: 3));
    final film = await _film(tester, () => _height(tester));

    expect(film, _smooth);
    expect(find.byType(PickerCartRowCard), findsNothing);
  });

  testWidgets('a place that is closing is nothing to press or to read',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final map = await _pump(tester, <String>['A 1', 'B 1']);

    await _change(tester, map, _cart(<String>['B 1'], revision: 3));
    await tester.pump(const Duration(milliseconds: 16));

    expect(find.byType(SeatLayerCartCard), findsNWidgets(2));
    expect(find.semantics.byLabel(RegExp('Row A')), findsNothing);
    expect(find.semantics.byLabel(RegExp('Row B')), findsOne);
    await tester.tap(
      find.widgetWithIcon(IconButton, Icons.close_rounded).first,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(map.callsTo('picker.removeCartLine'), isEmpty);
    semantics.dispose();
  });

  testWidgets('a ticket that is back before its place has closed opens it',
      (tester) async {
    final map = await _pump(tester, <String>['A 1', 'B 1']);
    final before = _height(tester);

    await _change(tester, map, _cart(<String>['B 1'], revision: 3));
    await tester.pump(const Duration(milliseconds: 64));
    expect(_height(tester), lessThan(before));
    await _change(tester, map, _cart(<String>['A 1', 'B 1'], revision: 4));
    await tester.pumpAndSettle();

    expect(_height(tester), before);
    expect(find.bySemanticsLabel(RegExp('Row A')), findsOneWidget);
  });

  testWidgets('the last ticket leaves with the list', (tester) async {
    final map = await _pump(tester, <String>['A 1']);

    await _change(tester, map, _cart(<String>[], revision: 3));

    expect(_height(tester), 0);
  });

  testWidgets('a ticket from before the list was empty does not come back',
      (tester) async {
    final map = await _pump(tester, <String>['A 1']);
    await _change(tester, map, _cart(<String>[], revision: 3));
    await tester.pumpAndSettle();
    await _change(tester, map, _cart(<String>['B 1'], revision: 4));
    expect(find.byType(SeatLayerCartCard), findsOneWidget);
  });

  testWidgets('a ticket of another event does not close beside the new ones',
      (tester) async {
    final map = await _pump(tester, <String>['A 1', 'B 1']);
    await _change(
      tester,
      map,
      _cart(<String>['C 1'], revision: 1)..['sessionId'] = 'session-2',
    );
    expect(find.byType(SeatLayerCartCard), findsOneWidget);
  });

  testWidgets('with less movement the place is closed at once', (tester) async {
    final map = await _pump(tester, <String>['A 1', 'B 1'], still: true);

    await _change(tester, map, _cart(<String>['B 1'], revision: 3));

    expect(
      _height(tester),
      tester.getSize(find.byType(SeatLayerCartCard)).height,
    );
  });

  group('a card swiped away', () {
    double seen(WidgetTester tester) => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byType(SeatLayerCartCard).first,
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    testWidgets('stays out until its ticket has gone', (tester) async {
      final map = await _pump(tester, <String>['A 1', 'B 1']);
      final before = _height(tester);
      final answer = Completer<void>();
      map.gate('picker.removeCartLine', answer);

      await tester.drag(
        find.byType(SeatLayerCartCard).first,
        const Offset(-260, 0),
      );
      await tester.pump();
      // Asked for with the release, not at the end of the way out.
      expect(map.callsTo('picker.removeCartLine'), hasLength(1));
      // As one picture with the red under it, which does not show through.
      final ink = <double>[];
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        ink.add(
          tester
              .widget<FadeTransition>(
                find
                    .descendant(
                      of: find.byType(SeatLayerCartCard).first,
                      matching: find.byType(FadeTransition),
                    )
                    .first,
              )
              .opacity
              .value,
        );
      }
      expect(ink, everyElement(1));
      await tester.pumpAndSettle();
      expect(seen(tester), closeTo(0, .001));
      expect(_height(tester), before);

      map.current = _cart(<String>['B 1'], revision: map.revision);
      answer.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(_height(tester), lessThan(before));
    });

    testWidgets('comes back when its ticket stays', (tester) async {
      final map = await _pump(tester, <String>['A 1', 'B 1']);
      final home = tester.getRect(find.byType(SeatLayerCartCard).first);
      map.failing.add('picker.removeCartLine');

      await tester.drag(
        find.byType(SeatLayerCartCard).first,
        const Offset(-260, 0),
      );
      final film = <double>[];
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        film.add(seen(tester));
      }
      await tester.pumpAndSettle();

      expect(map.callsTo('picker.removeCartLine'), hasLength(1));
      // The way it went, and not there again in one frame.
      for (var index = 1; index < film.length; index++) {
        expect((film[index] - film[index - 1]).abs(), lessThan(.3));
      }
      expect(seen(tester), 1);
      expect(tester.getRect(find.byType(SeatLayerCartCard).first), home);
      // And it can be taken out again.
      map.failing.clear();
      await tester.drag(
        find.byType(SeatLayerCartCard).first,
        const Offset(-260, 0),
      );
      await tester.pumpAndSettle();
      expect(map.callsTo('picker.removeCartLine'), hasLength(2));
    });
  });
}
