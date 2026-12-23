// The two answers under a quantity question never break a word in the middle.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_prompts.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _german = SeatLayerPickerStrings(
  removeWord: 'Entfernen',
  selectTable: 'Tisch auswählen',
);

Future<(Rect, Rect)> _answers(WidgetTester tester, double textScale) async {
  final map = FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  useFakeWebViewPlatform();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      MediaQuery(
        data: MediaQueryData(
          size: const Size(320, 568),
          textScaler: TextScaler.linear(textScale),
        ),
        child: const SeatLayerPickerTablePrompt(
          table: SelectedSeat(
            id: 'T2',
            label: 'T2',
            minOccupancy: 2,
            maxOccupancy: 8,
          ),
        ),
      ),
      options: const SeatLayerPickerOptions(strings: _german),
    ),
  );
  await pumpToRest(tester);
  return (
    tester.getRect(find.widgetWithText(OutlinedButton, 'Entfernen')),
    tester.getRect(find.widgetWithText(FilledButton, 'Tisch auswählen')),
  );
}

void main() {
  testWidgets('side by side where every word fits', (tester) async {
    final (remove, select) = await _answers(tester, 1);
    expect(remove.right, lessThan(select.left));
    expect(remove.width, select.width);
  });

  testWidgets('one over the other where a word does not', (tester) async {
    final (remove, select) = await _answers(tester, 2);
    expect(select.bottom, lessThan(remove.top));
    expect(remove.width, 320 - 36);
    expect(select.width, 320 - 36);
  });
}
