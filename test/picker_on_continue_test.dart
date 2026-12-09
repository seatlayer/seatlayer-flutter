// `onContinue` hears every checkout, on the phone and on the wide layout.
//
// The wide layout's checkout bar once handed the hold to the host's
// `onCheckout` without telling `onContinue`, so a host that logged or routed
// on `onContinue` saw nothing from a tablet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_builders.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_wide_panel.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

void main() {
  testWidgets('the wide checkout bar tells onContinue, then onCheckout',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.reset);
    final map = FakePickerMap(
      handler: (command, payload) async {
        if (command == 'picker.continue') {
          return <String, Object?>{
            'revision': 2,
            'snapshot': pickerSnapshot(revision: 2, holdOwner: 'host'),
            'handoff': checkoutHandoff(),
          };
        }
        return <String, Object?>{
          'revision': 1,
          'snapshot': pickerSnapshot(holdOwner: 'picker'),
        };
      },
    );
    addTearDown(map.dispose);
    final order = <String>[];
    SeatLayerCheckoutHandoff? continued;
    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerPickerAdaptiveLayout(
          onCheckout: (_) async => order.add('checkout'),
          builders: SeatLayerPickerBuilders(
            map: (context, part) => const SizedBox.expand(),
          ),
        ),
        callbacks: SeatLayerPickerCallbacks(
          onContinue: (handoff) {
            continued = handoff;
            order.add('continue');
          },
        ),
      ),
    );
    // A hold the picker owns: the checkout bar is live.
    map.emit(pickerSnapshot(holdOwner: 'picker'));
    await pumpToRest(tester);

    final foot = find.byType(SeatLayerWideCheckoutFoot);
    expect(foot, findsOneWidget);
    await tester.tap(
      find.descendant(of: foot, matching: find.byType(FilledButton)).first,
    );
    await pumpToRest(tester);

    expect(order, <String>['continue', 'checkout']);
    expect(continued?.holdId, 'hold-1');
  });
}
