// The compact seat card: one line that names the seat and its price, the
// category under it, and one row of answers.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_seat_card_face.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// The card's own surface.
Finder get _surface =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));

/// The square that closes the card: a glyph whose name is Cancel.
Finder get _close => find.byTooltip('Cancel');

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Material)).first;

void main() {
  testWidgets('the first line names the seat and ends with its price',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    final name = find.text('Gallery · Row A · Seat 1');
    expect(name, findsOneWidget);
    expect(find.bySemanticsLabel('Gallery · Row A · Seat 1'), findsOneWidget);
    // One line: the category's dot, the seat, and the price at the end.
    final line = tester.getRect(name);
    final dot = tester.getRect(find.byType(PickerCategoryDot));
    final price = tester.getRect(find.text('€25'));
    expect(dot.right, lessThan(line.left));
    expect(dot.center.dy, closeTo(line.center.dy, .5));
    expect(price.left, greaterThan(line.right));
    expect(price.center.dy, closeTo(line.center.dy, .5));
    // The category stands under the name, small.
    final category = tester.getRect(find.text('Standard'));
    expect(category.top, greaterThanOrEqualTo(line.bottom));
    expect(category.left, line.left);
    expect(tester.widget<Text>(name).style!.fontSize, 15);
    expect(tester.widget<Text>(find.text('€25')).style!.fontSize, 15);
    expect(tester.widget<Text>(find.text('Standard')).style!.fontSize, 11.5);
  }, semanticsEnabled: true);

  testWidgets('a long section keeps the row and the seat together, uncut',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    final snapshot = pickerSnapshot();
    final selection = snapshot['selection']! as Map<String, Object?>;
    ((selection['seats']! as List<Object?>).first!
            as Map<String, Object?>)['sectionLabel'] =
        'Upper Grand Circle Balcony Left Wing';
    map.emit(snapshot);
    await pumpToRest(tester);

    final section = find.text('Upper Grand Circle Balcony Left Wing');
    final place = find.text('Row A · Seat 1');
    expect(section, findsOneWidget);
    expect(place, findsOneWidget);
    expect(
      tester.getRect(place).top,
      greaterThanOrEqualTo(tester.getRect(section).bottom),
    );
    for (final text in <Finder>[section, place]) {
      expect(
        tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
        isFalse,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a place too long for one line breaks between two facts',
      (tester) async {
    const place = 'Row Upper AA · Seat 114';
    const style = TextStyle(fontSize: 16, height: 1);
    Future<List<TextBox>> seat(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: width,
              child: const PickerPlaceText(
                section: 'Balcony',
                place: place,
                style: style,
              ),
            ),
          ),
        ),
      );
      final text = tester.renderObject<RenderParagraph>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.data!.replaceAll('\u00A0', ' ') == place,
        ),
      );
      final from = place.indexOf('Seat');
      return text.getBoxesForSelection(
        TextSelection(baseOffset: from, extentOffset: place.length),
      );
    }

    // The test font draws every letter 16 wide: "Row Upper AA · Seat" fits
    // the first line, and its number alone does not.
    final boxes = await seat(16 * 20);
    expect(boxes.map((box) => box.top).toSet(), hasLength(1));
    expect(boxes.first.top, 16);
  });

  testWidgets('one row: a square to close, the way into 3D, and Add seat',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    final card = tester.getRect(_surface);
    final close = tester.getRect(_close);
    final venue = tester.getRect(_button('See it in 3D'));
    final add = tester.getRect(_button('Add seat'));
    // The close button has a glyph and no word; its name is still Cancel.
    expect(find.text('Cancel'), findsNothing);
    expect(close.size, const Size(44, 44));
    expect(close.left - card.left, 10);
    expect(venue.left - close.right, 8);
    expect(add.left - venue.right, 8);
    // The primary answer takes what the others leave, to the card's gutter.
    expect(card.right - add.right, 10);
    expect(add.width, greaterThan(venue.width));
    expect(venue.height, 44);
    expect(add.height, 44);
  });

  testWidgets('the close button is spoken as Cancel', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Cancel')),
      matchesSemantics(
        label: 'Cancel',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  }, semanticsEnabled: true);
}
