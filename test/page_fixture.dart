// Envelopes recorded from the page, and a picker mounted over them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'picker_widget_harness.dart';

/// One recorded file of `test/fixtures`, read anew so a test may change it.
Map<String, Object?> pageFixture(String name) =>
    (jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map)
        .cast<String, Object?>();

/// The `p` of a recorded envelope.
Map<String, Object?> payloadOf(Object? envelope) =>
    ((envelope! as Map)['p'] as Map).cast<String, Object?>();

/// [snapshot] at [revision].
Map<String, Object?> atRevision(Object? snapshot, int revision) =>
    <String, Object?>{
      ...(snapshot! as Map).cast<String, Object?>(),
      'revision': revision,
    };

/// A page that names both the waiting line and whole suites.
BundleInfo pageBundle({bool line = true}) => nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (line) 'waiting-line-v1',
        'whole-suites-v1',
      ],
      commands: <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        if (line) 'picker.joinLine',
      ],
    );

/// The whole picker over [map], on a phone or a tablet.
Future<SeatLayerPickerController> pumpPagePicker(
  WidgetTester tester,
  FakePickerMap map, {
  Size size = phoneSize,
  Brightness brightness = Brightness.light,
  SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
  SeatLayerCheckoutCallback? onCheckout,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  addTearDown(map.dispose);
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: SeatLayerPickerAdaptiveLayout(
          onCheckout: onCheckout ?? (_) async {},
          onClose: () {},
          builders: SeatLayerPickerBuilders(
            map: (context, part) => const SizedBox.expand(),
          ),
        ),
      ),
      controller: picker,
      options: options,
      platformBrightness: brightness,
    ),
  );
  return picker;
}
