// `screen-reader-map-v1`: the page's own buttons over the map, for VoiceOver
// and TalkBack.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/open_enums.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_map_region.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const String _command = 'picker.setScreenReader';

BundleInfo _bundle() => nativeChromeBundle(
      capabilities: const <String>['screen-reader-map-v1'],
      commands: const <String>[_command],
    );

List<Object?> _told(FakePickerMap map) => <Object?>[
      for (final (command, payload) in map.calls)
        if (command == _command) (payload! as Map<String, Object?>)['on'],
    ];

Future<SeatLayerPickerController> _ready(
  WidgetTester tester,
  FakePickerMap map,
) async {
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  addTearDown(map.dispose);
  map.emit(pickerSnapshot());
  await tester.pump();
  expect(picker.state.isReady, isTrue);
  return picker;
}

void main() {
  testWidgets('the page is told of a screen reader, and that it is off again',
      (tester) async {
    final map = FakePickerMap(bundle: _bundle());
    final picker = await _ready(tester, map);
    expect(picker.supportsScreenReader, isTrue);

    await picker.setScreenReaderEnabled(false);
    expect(_told(map), isEmpty, reason: 'it was never told of one');

    await picker.setScreenReaderEnabled(true);
    await picker.setScreenReaderEnabled(true);
    expect(picker.mapIsReadable, isTrue);

    await picker.setScreenReaderEnabled(false);
    expect(picker.mapIsReadable, isFalse);
    expect(_told(map), <Object?>[true, false]);
  });

  testWidgets('an earlier page is sent nothing', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    final picker = await _ready(tester, map);

    await picker.setScreenReaderEnabled(true);

    expect(picker.supportsScreenReader, isFalse);
    expect(picker.mapIsReadable, isFalse);
    expect(_told(map), isEmpty);
  });

  testWidgets('a page that is loaded again is told again', (tester) async {
    final map = FakePickerMap(bundle: _bundle());
    final picker = await _ready(tester, map);
    await picker.setScreenReaderEnabled(true);

    map.emitReady(const ReadyInfo(
      protocolRevision: 2,
      mode: EventMode.live,
      transport: TransportName.flutter,
    ));
    await tester.pump();
    await tester.pump();

    expect(_told(map), <Object?>[true, true]);
    expect(picker.mapIsReadable, isTrue);
  });

  testWidgets('a map whose buttons did not come stays one region',
      (tester) async {
    final map = FakePickerMap(bundle: _bundle())..failing.add(_command);
    final picker = await _ready(tester, map);

    await expectLater(picker.setScreenReaderEnabled(true), throwsA(anything));

    expect(picker.mapIsReadable, isFalse);
    expect(picker.state.error, isNull);
  });

  testWidgets('the map follows the phone\'s screen reader', (tester) async {
    final map = FakePickerMap(bundle: _bundle());
    final picker = await _ready(tester, map);
    Widget phone({required bool reader}) => pickerHarness(
          map,
          controller: picker,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                accessibleNavigation: reader,
              ),
              child: const PickerScreenReaderSync(child: SizedBox.expand()),
            ),
          ),
        );
    await tester.pumpWidget(phone(reader: false));
    await pumpToRest(tester);
    expect(_told(map), isEmpty);

    await tester.pumpWidget(phone(reader: true));
    await pumpToRest(tester);
    expect(_told(map), <Object?>[true]);

    await tester.pumpWidget(phone(reader: false));
    await pumpToRest(tester);
    expect(_told(map), <Object?>[true, false]);
  });
}
