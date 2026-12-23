// What a screen reader says about the seat card, and in which order.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_venue_3d.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// Every node a screen reader stops at, in its order.
List<SemanticsNode> _spoken(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().toList();

List<String> _labels(WidgetTester tester) => <String>[
      for (final node in _spoken(tester))
        node.label.isEmpty ? node.tooltip : node.label,
    ];

Future<void> _open(
  WidgetTester tester,
  Size size, {
  Map<String, Object?>? snapshot,
}) async {
  final map = FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
    ),
  );
  map.emit(snapshot ?? pickerSnapshot());
  await pumpToRest(tester);
}

void main() {
  for (final (name, size) in <(String, Size)>[
    ('phone', const Size(390, 844)),
    ('tablet', const Size(1180, 820)),
  ]) {
    testWidgets('the $name card names its seat first and its answers last',
        (tester) async {
      await _open(tester, size);
      final labels = _labels(tester);
      printOnFailure(labels.join('\n'));
      final seat = labels.indexWhere((label) => label.contains('Seat 1'));
      final close = labels.indexOf('Cancel');
      final add = labels.indexOf('Add seat');
      expect(seat, isNonNegative);
      expect(close, greaterThan(seat));
      expect(add, greaterThan(close));
      // The category is read after the seat, never before it.
      expect(labels.indexOf('Standard'), inExclusiveRange(seat, close));
      // The answer is announced as a button.
      expect(
        _spoken(tester)[add],
        isSemantics(
          label: 'Add seat',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    }, semanticsEnabled: true);
  }

  testWidgets('the tablet reads the whole card before the panel',
      (tester) async {
    await _open(tester, const Size(1180, 820));
    final labels = _labels(tester);
    printOnFailure(labels.join('\n'));
    expect(
      labels.indexOf('Add seat'),
      lessThan(labels.indexOf('Ticket prices')),
    );
  }, semanticsEnabled: true);

  testWidgets('a ticket type is said once', (tester) async {
    await _open(tester, const Size(390, 844), snapshot: tieredSeatSnapshot());
    final labels = _labels(tester);
    printOnFailure(labels.join('\n'));
    expect(labels, contains('Adult · €100'));
    expect(labels, contains('Child · €60 · For children aged 12 and under.'));
  }, semanticsEnabled: true);

  testWidgets('the 3D scene names its way back as a button', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(pickerHarness(map, const SeatLayerVenue3D()));
    final snapshot = pickerSnapshot();
    final seats = (snapshot['selection']! as Map<String, Object?>)['seats']!
        as List<Object?>;
    final seat = seats.first! as Map<String, Object?>;
    map.emit(<String, Object?>{
      ...snapshot,
      'map': <String, Object?>{
        ...snapshot['map']! as Map<String, Object?>,
        'buyerView': 'venue3d',
        'view3dTargetSeatId': seat['id'],
        'view3dTargetSeat': seat,
      },
    });
    await tester.pumpAndSettle();
    printOnFailure(_labels(tester).join('\n'));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Back to venue')),
      isSemantics(
        label: 'Back to venue',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  }, semanticsEnabled: true);
}
