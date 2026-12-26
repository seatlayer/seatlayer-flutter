// The device's Back button: it leaves what stands over the flat map, 3D or the
// view from a seat, before it leaves the picker, and it does leave the picker.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Map<String, Object?> _snapshot(Map<String, Object?> map, {int revision = 1}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    rung: 'overview',
  );
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{'bestAvailable': true, 'venue3d': true},
    'map': <String, Object?>{
      ...snapshot['map']! as Map<String, Object?>,
      ...map,
    },
  };
}

Future<FakePickerMap> _mount(WidgetTester tester, {BundleInfo? bundle}) async {
  final map = FakePickerMap(bundle: bundle);
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = phoneSize;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(
        onCheckout: (_) async {},
        builders: SeatLayerPickerBuilders(
          map: (context, part) => const SizedBox.expand(),
        ),
      ),
    ),
  );
  return map;
}

/// What the Back button does now; false where it leaves the picker.
Future<bool> _back(WidgetTester tester) async {
  final scope = tester
      .widgetList<PopScope<dynamic>>(
        find.byWidgetPredicate((widget) => widget is PopScope),
      )
      .last;
  if (scope.canPop) return false;
  scope.onPopInvokedWithResult!(false, null);
  await tester.pump();
  return true;
}

void main() {
  testWidgets('goes from a seat in 3D to the venue, to the map, and out',
      (tester) async {
    final map = await _mount(tester);
    map.emit(_snapshot(const <String, Object?>{
      'buyerView': 'venue3d',
      'view3dTargetSeatId': 'seat-a-1',
    }));
    await pumpToRest(tester);
    expect(await _back(tester), isTrue);
    map.emit(_snapshot(
      const <String, Object?>{'buyerView': 'venue3d'},
      revision: map.revision + 1,
    ));
    await pumpToRest(tester);
    expect(await _back(tester), isTrue);
    expect(
      map.callsTo('picker.setBuyerView').map((call) => call.$2),
      <Object?>[
        <String, Object?>{'view': 'venue3d', 'resetView': true},
        <String, Object?>{'view': 'map'},
      ],
    );
    map.emit(_snapshot(const <String, Object?>{}, revision: map.revision + 1));
    await pumpToRest(tester);
    expect(await _back(tester), isFalse);
  });

  testWidgets('leaves a small hall, which has its seats out from the start',
      (tester) async {
    final map = await _mount(tester);
    map.emit(_snapshot(const <String, Object?>{
      'rung': 'seats',
      'canZoomOut': true,
      'atVenueFit': true,
    }));
    await pumpToRest(tester);
    expect(await _back(tester), isFalse);
    map.emit(_snapshot(
      const <String, Object?>{'rung': 'seats', 'atVenueFit': false},
      revision: map.revision + 1,
    ));
    await pumpToRest(tester);
    expect(await _back(tester), isTrue);
    expect(map.callsTo('picker.zoomOut'), hasLength(1));
  });

  for (final closes in <bool>[true, false]) {
    testWidgets(
        closes
            ? 'closes the view from a seat'
            : 'leaves that view to an older page, which alone can close it',
        (tester) async {
      final map = await _mount(
        tester,
        bundle: nativeChromeBundle(
          capabilities: const <String>[
            'native-chrome-contract-v1',
            'native-seat-view-chrome-v1',
          ],
          commands: <String>[if (closes) 'picker.closeSeatView'],
        ),
      );
      map.emit(_snapshot(const <String, Object?>{}));
      map.emitEvent('seatView.changed', const <String, Object?>{
        'seatView': <String, Object?>{
          'seatId': 'seat-a-1',
          'title': 'View from A-1',
          'caption': 'About 18 m from the stage',
        },
      });
      await pumpToRest(tester);
      expect(await _back(tester), closes);
      expect(map.callsTo('picker.closeSeatView'), hasLength(closes ? 1 : 0));
    });
  }
}
