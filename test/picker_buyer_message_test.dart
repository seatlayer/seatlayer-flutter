// The page's own sentence for the buyer comes before any words the picker has
// for a code, and a refusal of the waiting line never says seats were taken.
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_error_words.dart';
import 'package:seatlayer/src/picker/picker_errors.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _english = SeatLayerPickerStrings();

SeatLayerError _refused(String code, {String message = '', Object? details}) =>
    SeatLayerError.bridge(
      BridgeErrorPayload.fromJson(<String, Object?>{
        'code': code,
        'message': message,
        'details': details,
      }),
    );

String _said(SeatLayerError error, {String? command}) => pickerErrorWords(
      error,
      _english,
      failure: command == null ? null : PickerActionFailure(command),
    ).message;

void main() {
  test('is said as it is, whatever the code and the action', () {
    const sentence = 'You can buy up to 4 tickets for this event.';
    for (final code in <String>[
      'hold_quantity_exceeded',
      'hold_limit_reached',
      'conflict',
      'maintenance_mode',
      'a_code_from_next_year',
    ]) {
      final error = _refused(
        code,
        message: 'server words',
        details: <String, Object?>{'buyerMessage': sentence, 'limit': 9},
      );
      expect(error.buyerMessage, sentence, reason: code);
      for (final command in <String?>[
        'picker.continue',
        'picker.removeCartLine',
        'picker.bestAvailable',
        null,
      ]) {
        expect(_said(error, command: command), sentence, reason: code);
      }
    }
  });

  test('an empty or malformed one leaves the words to the code', () {
    for (final written in <Object?>[
      null,
      '',
      '  ',
      4,
      <String>['x']
    ]) {
      final error = _refused(
        'conflict',
        details: <String, Object?>{'status': 409, 'buyerMessage': written},
      );
      expect(error.buyerMessage, isNull);
      expect(
        _said(error, command: 'picker.continue'),
        _english.seatsJustTaken,
      );
    }
    expect(const SeatLayerError.destroyed().buyerMessage, isNull);
  });

  test('a refusal of the line says its own message, never that seats went', () {
    for (final command in <String>[
      'picker.continue',
      'picker.holdSelection',
      'picker.holdGA',
      'picker.bestAvailable',
    ]) {
      expect(
        _said(
          _refused('line_waiting', message: '320 ahead of you'),
          command: command,
        ),
        '320 ahead of you',
      );
      expect(
        _said(_refused('line_waiting'), command: command),
        _english.takingLonger,
      );
    }
  });

  test('is told in the red line, also on a server fault', () {
    expect(
      pickerFailureKind(_refused(
        'command_failed',
        details: <String, Object?>{'status': 503},
      )),
      PickerFailureKind.server,
    );
    expect(
      pickerFailureKind(_refused(
        'command_failed',
        details: <String, Object?>{'status': 503, 'buyerMessage': 'A pause.'},
      )),
      PickerFailureKind.other,
    );
  });

  testWidgets('a refused checkout says it and keeps the cart', (tester) async {
    final error = _refused(
      'line_waiting',
      message: '320 ahead of you',
      details: <String, Object?>{'buyerMessage': '320 ahead of you'},
    );
    final map = FakePickerMap(handler: (command, payload) async => throw error);
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    await tester.pumpWidget(
      pickerHarness(map, const SeatLayerPickerActionError(),
          controller: picker),
    );
    map.emit(pickerSnapshot());
    await tester.pump();
    await expectLater(picker.checkout(), throwsA(error));
    await tester.pump();
    expect(find.text('320 ahead of you'), findsOneWidget);
    expect(find.text(_english.seatsJustTaken), findsNothing);
    expect(picker.state.cartLines, hasLength(1));
    expect(picker.state.error, same(error));
    // One press is one request.
    expect(map.callsTo('picker.continue'), hasLength(1));
  });

  testWidgets('a map that did not load says it under the title',
      (tester) async {
    final error = _refused(
      'render_failed',
      details: <String, Object?>{'buyerMessage': 'Members only.'},
    );
    final map = FakePickerMap(handler: (command, payload) async => throw error);
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    await tester.pumpWidget(
      pickerHarness(map, const SeatLayerPickerErrorView(), controller: picker),
    );
    await expectLater(picker.synchronize(), throwsA(error));
    await tester.pump();
    expect(find.text(_english.mapDidNotLoad), findsOneWidget);
    expect(find.text('Members only.'), findsOneWidget);
  });
}
