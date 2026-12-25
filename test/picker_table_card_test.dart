// A table booked as one names itself on the seat card by its party size and
// its name, not as a row and a seat that both read the table's name.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_seat_identity.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Future<void> _pumpTable(
  WidgetTester tester, {
  required String bookingMode,
  String? sectionLabel = 'Gallery',
  String locale = 'en',
  int? quantity,
  SeatLayerConfirmCardMode mode = SeatLayerConfirmCardMode.add,
}) async {
  final map = FakePickerMap();
  addTearDown(map.dispose);
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerConfirmCard(mode: mode),
      options: SeatLayerPickerOptions(
        strings: SeatLayerPickerStrings.forLocale(Locale(locale)),
      ),
    ),
  );
  final snapshot = pickerSnapshot();
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  // What the runtime sends for a table booked as one: the table's name as
  // the row and as the display label, and no seat number.
  selection['seats'] = (selection['seats']! as List<Object?>)
      .map((item) => <String, Object?>{
            ...(item! as Map<String, Object?>)
              ..remove('seatNumber')
              ..remove('displayType')
              ..remove('sectionLabel'),
            'label': 'T2',
            'displayLabel': 'T2',
            'rowLabel': 'T2',
            'objectType': 'table',
            'bookingMode': bookingMode,
            'capacity': 4,
            if (bookingMode == 'variable') ...<String, Object?>{
              'minOccupancy': 2,
              'maxOccupancy': 6,
            },
            if (sectionLabel != null) 'sectionLabel': sectionLabel,
            if (quantity != null) 'quantity': quantity,
            if (bookingMode.isEmpty) 'seatNumber': '3',
          })
      .toList();
  map.emit(<String, Object?>{...snapshot, 'selection': selection});
  await pumpToRest(tester);
}

void main() {
  testWidgets('a whole table: section, guests and the table\'s name',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpTable(tester, bookingMode: 'whole');
    expect(find.text('Table T2'), findsOneWidget);
    expect(find.textContaining('Gallery'), findsOneWidget);
    expect(find.textContaining('· Guests 4'), findsOneWidget);
    expect(find.textContaining('Row'), findsNothing);
    expect(find.textContaining('Seat'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp(r'Table T2 · Gallery\b.*· Guests 4\b')),
      findsWidgets,
    );
    expect(find.bySemanticsLabel(RegExp(r'Seat T2')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a party table says how many guests it takes', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpTable(tester, bookingMode: 'variable');
    expect(find.textContaining('Guests 2–6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'Table T2 · .*Guests 2–6\b')),
        findsWidgets);
    semantics.dispose();
  });

  testWidgets('a party table asked about from the cart names its party',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpTable(
      tester,
      bookingMode: 'variable',
      quantity: 3,
      mode: SeatLayerConfirmCardMode.remove,
    );
    expect(find.textContaining('Guests 3'), findsOneWidget);
    expect(find.textContaining('2–6'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'Table T2 · .*Guests 3\b')),
        findsWidgets);
    semantics.dispose();
  });

  testWidgets(
      'before the buyer chooses, a party table keeps its range though the '
      'runtime sends the least as the count', (tester) async {
    // At the first tap the runtime sends quantity = minOccupancy.
    await _pumpTable(tester, bookingMode: 'variable', quantity: 2);
    expect(find.textContaining('Guests 2–6'), findsOneWidget);
    final strings = SeatLayerPickerStrings.forLocale(const Locale('en'));
    final pending = SelectedSeat.fromJson(<String, Object?>{
      'id': 'c1',
      'label': 'T2',
      'rowLabel': 'T2',
      'objectType': 'table',
      'bookingMode': 'variable',
      'minOccupancy': 2,
      'maxOccupancy': 6,
      'quantity': 2,
    })!;
    // The 3D caption and the wide confirmation never ask about a cart line.
    expect(pickerTableIdentity(pending, strings)?.first.$2, '2–6');
    expect(pickerTableIdentity(pending, strings, inCart: true)?.first.$2, '2');
  });

  testWidgets('a count outside a party table\'s range keeps the range',
      (tester) async {
    await _pumpTable(
      tester,
      bookingMode: 'variable',
      quantity: 9,
      mode: SeatLayerConfirmCardMode.remove,
    );
    expect(find.textContaining('Guests 2–6'), findsOneWidget);
  });

  testWidgets('the table is named without a section too', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpTable(tester, bookingMode: 'whole', sectionLabel: null);
    expect(find.text('Table T2'), findsOneWidget);
    expect(find.textContaining('Guests 4'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the words are the buyer\'s language', (tester) async {
    await _pumpTable(tester, bookingMode: 'whole', locale: 'de');
    expect(find.text('Tisch T2'), findsOneWidget);
    expect(find.textContaining('· Gäste 4'), findsOneWidget);
  });

  testWidgets('a seat at a table booked by the seat keeps row and seat',
      (tester) async {
    await _pumpTable(tester, bookingMode: '');
    expect(find.textContaining('Guests'), findsNothing);
    expect(find.text('Row T2, seat 3'), findsOneWidget);
  });
}
