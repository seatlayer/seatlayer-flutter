// The two answers under a form never break a word in the middle.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_prompt_actions.dart';

import 'fake_webview_platform.dart';
import 'picker_widget_harness.dart';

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
        child: Align(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: PickerPromptActions(
              dismissLabel: 'Entfernen',
              confirmLabel: 'Tisch auswählen',
              onDismiss: () {},
              onConfirm: () {},
            ),
          ),
        ),
      ),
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
