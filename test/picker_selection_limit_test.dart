// A tap past the order's limit: the page selects nothing and sends the number,
// and the picker says it.
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_toast.dart';
import 'package:seatlayer/src/picker/picker_page_messages.dart';

import 'page_fixture.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _english = SeatLayerPickerStrings();

Map<String, Object?> _limit(Object? number) =>
    <String, Object?>{'maxSelection': number};

void main() {
  test('says the number, and nothing without one', () {
    expect(
      seatLayerLimitToast(_limit(4), _english)!.message,
      _english.maxTicketsForOrder(4),
    );
    expect(
      seatLayerLimitToast(_limit(1), _english)!.message,
      _english.maxOneTicketForOrder,
    );
    for (final payload in <Object?>[
      null,
      _limit(null),
      _limit(0),
      _limit(-1),
      _limit('four'),
    ]) {
      expect(seatLayerLimitToast(payload, _english), isNull);
    }
  });

  testWidgets('a second tap keeps one toast, for its full time again',
      (tester) async {
    final map = FakePickerMap(bundle: pageBundle());
    final picker = await pumpPagePicker(tester, map);
    map.emit(pickerSnapshot(withSelection: false));
    await pumpToRest(tester);

    final words = _english.maxTicketsForOrder(4);
    map.emitEvent('selection.limit', _limit(4));
    await pumpToRest(tester);
    expect(find.text(words), findsOneWidget);
    expect(
      seatLayerPickerToasts(picker).current!.tone,
      SeatLayerPickerToastTone.warning,
    );
    expect(picker.state.error, isNull);

    await tester.pump(seatLayerToastDwell - const Duration(seconds: 2));
    map.emitEvent('selection.limit', _limit(4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(words), findsOneWidget);
    await tester.pump(seatLayerToastDwell);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(words), findsNothing);
  });
}
