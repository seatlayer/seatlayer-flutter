// A table booked as one names itself on the seat card by its name, not as a row
// and a seat that both read it, and says how many guests it is for.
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
  String name = 'T2',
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
            'label': name,
            'displayLabel': name,
            'rowLabel': name,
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
  testWidgets('a whole table: section, the table\'s name and its guests',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpTable(tester, bookingMode: 'whole');
    expect(find.text('Table T2'), findsOneWidget);
    expect(find.textContaining('Gallery'), findsOneWidget);
    expect(find.text('The whole table'), findsOneWidget);
    expect(find.text('4 guests. Nobody else sits here.'), findsOneWidget);
    // The place says where it is, and nothing about the guests.
    expect(find.textContaining('Guests'), findsNothing);
    expect(find.textContaining('Row'), findsNothing);
    expect(find.textContaining('Seat'), findsNothing);
    expect(
        find.bySemanticsLabel(RegExp(r'Table T2 · Gallery\b')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(r'Seat T2')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a page that cannot be told how many come has them on the card',
      (tester) async {
    await _pumpTable(tester, bookingMode: 'variable', quantity: 2);
    expect(find.text('2 guests. Nobody else sits here.'), findsOneWidget);
    expect(find.text('Add table'), findsOneWidget);
  });

  testWidgets('a party table asked about from the cart names its party',
      (tester) async {
    await _pumpTable(
      tester,
      bookingMode: 'variable',
      quantity: 3,
      mode: SeatLayerConfirmCardMode.remove,
    );
    expect(find.text('3 guests. Nobody else sits here.'), findsOneWidget);
    expect(find.text('Remove table'), findsOneWidget);
  });

  test('over the 3D scene a party table says how many guests it takes', () {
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
    expect(pickerTableIdentity(pending, strings)?.first.$2, '2–6');
  });

  testWidgets('the table is named without a section too', (tester) async {
    await _pumpTable(tester, bookingMode: 'whole', sectionLabel: null);
    expect(find.text('Table T2'), findsOneWidget);
    expect(find.text('4 guests. Nobody else sits here.'), findsOneWidget);
  });

  testWidgets('a name that has the word already has it once', (tester) async {
    await _pumpTable(tester, bookingMode: 'whole', name: 'Table 5');
    expect(find.text('Table 5'), findsOneWidget);
  });

  testWidgets('the words are the buyer\'s language', (tester) async {
    await _pumpTable(tester, bookingMode: 'whole', locale: 'de');
    expect(find.text('Tisch T2'), findsOneWidget);
    expect(find.textContaining('4 Gäste'), findsOneWidget);
  });

  testWidgets('a seat at a table booked by the seat names its table and seat',
      (tester) async {
    await _pumpTable(tester, bookingMode: '');
    expect(find.textContaining('uests'), findsNothing);
    expect(find.text('Table T2, seat 3'), findsOneWidget);
  });
}
