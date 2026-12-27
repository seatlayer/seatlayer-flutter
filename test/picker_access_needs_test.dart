// The accessibility sheet offers what this event has, not what the SDK knows.
//
// Twelve chips is the vocabulary of the filter, not the inventory of the venue.
// A buyer who needs a step-free seat and taps "Step-free" on a chart with none
// gets an empty map and no explanation, and the twelve dead chips are also
// twelve rows of nothing between them and the two needs the venue does offer.
//
// The distinction the runtime is careful about and this sheet has to keep: a
// need with a count of zero is still listed, greyed. "This venue has no
// wheelchair spaces" and "its wheelchair spaces are taken" are different facts,
// and a chip that simply vanished would state the first when the truth is the
// second.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_accessibility.dart';
import 'package:seatlayer/src/picker/picker_map_disc.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_seat_icons.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

BundleInfo _accessBundle({
  bool access = true,
  bool limited = false,
  bool colorblind = true,
}) =>
    nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        if (access) 'access-needs-v1',
        if (colorblind) 'colorblind-safe',
      ],
      commands: <String>[
        'picker.setThemeMode',
        if (access) 'picker.setAccessibilityFilter',
        if (limited) 'picker.setLimitedViewFilter',
        if (colorblind) 'picker.setColorblindSafe',
      ],
    );

/// Every access-need row on the open sheet, in the order it is drawn.
///
/// A row is read as `label` or `label · count`, which is the pair of things it
/// draws — the provision and how much of it is left.
List<String> _rowLabels(WidgetTester tester) => tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Semantics),
          ),
        )
        .where((row) => row.properties.toggled != null)
        // The two switches over the map share the scroll; they are not needs.
        .where((row) => !_mapSwitches.contains(row.properties.label))
        .map((row) {
      final label = row.properties.label!;
      final count = _countFor(tester, label);
      return count == null ? label : '$label · $count';
    }).toList(growable: false);

final Set<String> _mapSwitches = <String>{
  const SeatLayerPickerStrings().hideLimitedView,
  const SeatLayerPickerStrings().colorblindSafe,
};

/// The count drawn at the end of the row named [label], if it draws one.
String? _countFor(WidgetTester tester, String label) {
  final texts = tester
      .widgetList<Text>(
        find.descendant(
          // The label shares an inner Row with its ⓘ (web 0.84.1); the count
          // sits on the row's outer Row, one ancestor further up.
          of: find
              .ancestor(of: find.text(label), matching: find.byType(Row))
              .at(1),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data)
      .where((data) => data != null && data != label)
      .toList(growable: false);
  return texts.isEmpty ? null : texts.last;
}

bool _rowEnabled(WidgetTester tester, String label) => tester
    .widgetList<Semantics>(
      find.ancestor(of: find.text(label), matching: find.byType(Semantics)),
    )
    .any((row) => row.properties.enabled == true);

/// Mount the control, open its sheet, and settle.
Future<void> _openSheet(
  WidgetTester tester,
  FakePickerMap map,
  Map<String, Object?> snapshot, {
  SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
}) async {
  await tester.pumpWidget(
    pickerHarness(
      map,
      const Align(
        alignment: Alignment.bottomLeft,
        child: SeatLayerPickerAccessibilityFilters(compact: true),
      ),
      options: options,
    ),
  );
  map.emit(snapshot);
  await tester.pumpAndSettle();
  await tester.tap(find.byType(IconButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('only the needs this event offers render, in the runtime order', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('step-free', 12),
          accessNeed('wheelchair', 4),
          accessNeed('companion', 4),
        ],
      ),
    );

    expect(
      _rowLabels(tester),
      <String>[
        'Step-free · 12 available',
        'Wheelchair · 4 available',
        'Companion · 4 available',
      ],
      reason: 'the runtime already ordered these; re-sorting them here would '
          'be a second opinion about the same venue',
    );
    expect(find.text('Hearing support'), findsNothing);
  });

  testWidgets('a need whose seats are gone stays, named and disabled', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('wheelchair', 0),
          accessNeed('companion', 6),
        ],
      ),
    );

    expect(
      _rowLabels(tester),
      // A FIGURE, INCLUDING AT ZERO. "Not available" was a sentence in a
      // column of numbers; it needed a chip to hold it and made the sold-out
      // row the loudest line in the sheet. The dimmed switch beside it is
      // what says it cannot be had.
      <String>['Wheelchair · 0', 'Companion · 6 available'],
    );
    expect(
      _rowEnabled(tester, 'Wheelchair'),
      isFalse,
      reason: 'a filter that can only ever return nothing must not be tappable',
    );
    expect(_rowEnabled(tester, 'Companion'), isTrue);

    await tester.tap(find.text('Wheelchair'));
    await tester.pumpAndSettle();
    expect(_rowLabels(tester), <String>[
      'Wheelchair · 0',
      'Companion · 6 available',
    ]);
  });

  testWidgets('a wheelchair row says the companion place beside it stays', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('wheelchair', 4),
          accessNeed('companion', 4),
        ],
      ),
    );

    // BEHIND AN ⓘ, not on a second line of the row. Twelve provisions each
    // able to grow one turned a sheet of switches into a page of prose, so
    // the sentence opens under the row that owns it and the row itself stays
    // one line.
    expect(
      find.text('Companion places beside them stay selectable'),
      findsNothing,
    );
    final info = find.byIcon(Icons.info_outline_rounded);
    expect(info, findsOneWidget);
    await tester.tap(info);
    await tester.pumpAndSettle();
    expect(
      find.text('Companion places beside them stay selectable'),
      findsOneWidget,
    );
  });

  testWidgets('every row is one line, even with the whole vocabulary on it', (
    tester,
  ) async {
    // Seen on the web the same day: a chart carrying the full attribute set
    // gave the menu twelve accommodation rows plus two display switches, and
    // an unbounded panel put the first rows off the top of the screen. The
    // sheet is bounded and scrolls inside the bound, and no row is taller
    // than one line of type plus its padding.
    const keys = <String>[
      'wheelchair',
      'companion',
      'semi-ambulatory',
      'designated-aisle',
      'step-free',
      'hearing',
      'cart',
      'sign-language',
      'low-vision',
      'sensory-friendly',
      'plus-size',
      'lift-armrest',
    ];
    final map = FakePickerMap(bundle: _accessBundle(limited: true));
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final snapshot = pickerSnapshot(
      accessNeeds: <Object?>[for (final key in keys) accessNeed(key, 6)],
    );
    (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] = true;

    await _openSheet(tester, map, snapshot);

    expect(_rowLabels(tester), hasLength(keys.length));
    // The sheet stops short of the screen, so the map it is filtering is
    // still there behind it.
    final sheet = tester.getRect(find.byType(SingleChildScrollView));
    expect(
      sheet.height,
      lessThanOrEqualTo(
        seatLayerAccessSheetMaxHeight(tester.view.physicalSize.height),
      ),
    );
    // Twelve rows do not fit that window — which is exactly why it scrolls.
    expect(
      find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      ),
      findsOneWidget,
    );
    for (final key in keys) {
      final label = SeatLayerPickerStrings.defaultAccessNeeds[key]!;
      // On this width every English name fits on one line; none is ever cut.
      final text = tester.widget<Text>(find.text(label));
      expect(text.maxLines, isNull, reason: label);
      expect(
        tester.getSize(find.text(label)).height,
        lessThan(24),
        reason: label,
      );
    }
  });

  test('the sheet is bounded to a fraction of the screen, with a floor', () {
    // A tall phone gets the fraction; a short one gets the floor, so it is
    // handed a window worth scrolling rather than a sliver.
    expect(seatLayerAccessSheetMaxHeight(844), closeTo(844 * .72, .001));
    expect(seatLayerAccessSheetMaxHeight(300), 240);
    // Never taller than the screen bounding it.
    expect(seatLayerAccessSheetMaxHeight(200), 200);
  });

  testWidgets('a chart with no companion places makes no such promise', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(accessNeeds: <Object?>[accessNeed('wheelchair', 4)]),
    );

    expect(
      find.text('Companion places beside them stay selectable'),
      findsNothing,
    );
  });

  testWidgets('a chart with no provisions at all is named Display options', (
    tester,
  ) async {
    // The control is still worth having — the palette lives behind it — but
    // calling it accessibility on a chart that authors none would promise
    // seats this venue does not have.
    final map = FakePickerMap(
      bundle: _accessBundle(access: false, colorblind: true),
    );
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const Align(
          alignment: Alignment.bottomLeft,
          child: SeatLayerPickerAccessibilityFilters(compact: true),
        ),
      ),
    );
    map.emit(pickerSnapshot());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Display options'), findsOneWidget);
    expect(find.byTooltip('Accessibility and view filters'), findsNothing);
    expect(find.byType(PickerOptionsIcon), findsOneWidget);
  });

  testWidgets('an empty inventory does not invent the static taxonomy', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(tester, map, pickerSnapshot());

    expect(_rowLabels(tester), isEmpty);
    expect(find.text('Colourblind-friendly colours'), findsOneWidget);
    expect(find.text('Hide limited-view seats'), findsNothing);
  });

  testWidgets('a limited-view-only event shows only its supported group', (
    tester,
  ) async {
    final map = FakePickerMap(
      bundle: _accessBundle(access: false, limited: true, colorblind: false),
    );
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final snapshot = pickerSnapshot();
    final features = snapshot['features']! as Map<String, Object?>;
    features['accessibilityFilter'] = false;
    features['limitedViewFilter'] = true;

    await _openSheet(tester, map, snapshot);

    expect(_rowLabels(tester), isEmpty);
    expect(find.text('Hide limited-view seats'), findsOneWidget);
    expect(find.text('Colourblind-friendly colours'), findsNothing);
  });

  testWidgets('the control disappears when no filter operation is supported', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerPickerAccessibilityFilters(compact: true),
      ),
    );
    map.emit(pickerSnapshot());
    await tester.pumpAndSettle();

    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('a switch applies as it is flipped, with no apply step', (
    tester,
  ) async {
    // A switch IS the action. Staging the flips behind an "Apply filters"
    // button made the sheet ask twice for one decision, and left a buyer who
    // dragged the sheet away — the gesture that closes every other sheet —
    // with a map that had ignored everything they just did. The web menu has
    // never had an apply step: `pickerAccessibilityMenu.wire()` calls
    // `setColorblindSafe` / `setLimitedViewHidden` / `applyFilter()` straight
    // out of the row's own click handler.
    final map = FakePickerMap(bundle: _accessBundle(limited: true));
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final snapshot = pickerSnapshot(
      accessNeeds: <Object?>[accessNeed('wheelchair', 15)],
    );
    (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] = true;

    await _openSheet(tester, map, snapshot);

    expect(find.text('Apply filters'), findsNothing);
    expect(map.callsTo('picker.setAccessibilityFilter'), isEmpty);

    await tester.tap(find.text('Wheelchair'));
    await tester.pumpAndSettle();

    expect(
      map.callsTo('picker.setAccessibilityFilter').single.$2,
      <String, Object?>{
        'types': <String>['wheelchair'],
      },
    );
    // The buyer may well flip another; only the drag handle and the scrim
    // take the sheet away.
    expect(find.text('Wheelchair'), findsOneWidget);
    expect(find.text('Colourblind-friendly colours'), findsOneWidget);

    await tester.tap(find.text('Hide limited-view seats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colourblind-friendly colours'));
    await tester.pumpAndSettle();

    expect(
      map.callsTo('picker.setLimitedViewFilter').single.$2,
      <String, Object?>{'on': true},
    );
    expect(map.callsTo('picker.setColorblindSafe').single.$2, <String, Object?>{
      'on': true,
    });
    expect(find.text('Hide limited-view seats'), findsOneWidget);
  });

  testWidgets('a sold-out need whose switch is ON can still be turned off', (
    tester,
  ) async {
    // The buyer holding the last wheelchair space emptied the count; a
    // switch that went dark with it would trap them on a filtered map.
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('wheelchair', 0),
          accessNeed('companion', 6),
        ],
        accessibilityFilter: <String>['wheelchair'],
      ),
    );

    expect(_rowEnabled(tester, 'Wheelchair'), isTrue);
    await tester.tap(find.text('Wheelchair'));
    await tester.pumpAndSettle();
    expect(
      map.callsTo('picker.setAccessibilityFilter').map((call) => call.$2),
      <Map<String, Object?>>[
        <String, Object?>{'types': null},
      ],
      reason: 'an empty set is sent as null, which clears the filter',
    );
  });

  testWidgets('flipping a switch back turns it off on the runtime too', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('wheelchair', 15),
          accessNeed('companion', 15),
        ],
      ),
    );

    await tester.tap(find.text('Wheelchair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Companion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wheelchair'));
    await tester.pumpAndSettle();

    expect(
      map.callsTo('picker.setAccessibilityFilter').map((call) => call.$2),
      <Map<String, Object?>>[
        <String, Object?>{
          'types': <String>['wheelchair'],
        },
        <String, Object?>{
          'types': <String>['wheelchair', 'companion'],
        },
        <String, Object?>{
          'types': <String>['companion'],
        },
      ],
      reason: 'the sheet holds the union it drew, and sends it whole each time',
    );
  });

  testWidgets('a host override still names the need', (tester) async {
    final map = FakePickerMap(bundle: _accessBundle());
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await _openSheet(
      tester,
      map,
      pickerSnapshot(
        accessNeeds: <Object?>[
          accessNeed('wheelchair', 3),
          accessNeed('quiet-room', 1),
        ],
      ),
      options: const SeatLayerPickerOptions(
        strings: SeatLayerPickerStrings(
          accessNeeds: <String, String>{'wheelchair': 'Rollstuhlplatz'},
        ),
      ),
    );

    expect(
      _rowLabels(tester),
      <String>['Rollstuhlplatz · 3 available', 'quiet-room · 1 available'],
      reason: 'the override wins, and a need this table has no name for is '
          'still reachable under its wire key',
    );
  });

  testWidgets(
      'the provisions sit under their own heading, after the map '
      'switches', (tester) async {
    final map = FakePickerMap(bundle: _accessBundle(limited: true));
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final snapshot = pickerSnapshot(
      accessNeeds: <Object?>[accessNeed('wheelchair', 4)],
    );
    (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] = true;
    await _openSheet(tester, map, snapshot);

    final heading = find.text('SHOW SEATS FOR');
    expect(heading, findsOneWidget);
    expect(find.text('VIEW'), findsNothing);
    final headingY = tester.getTopLeft(heading).dy;
    expect(tester.getTopLeft(find.text('Hide limited-view seats')).dy,
        lessThan(headingY));
    expect(
        tester.getTopLeft(find.text('Wheelchair')).dy, greaterThan(headingY));
    final headingStyle = tester.widget<Text>(heading).style!;
    expect(headingStyle.fontSize, 11);
    expect(headingStyle.letterSpacing, closeTo(1.1, 1e-9),
        reason: 'the heading is tracked at .1em, as designed');
  });

  testWidgets('the sheet title is the picker\'s own type, not the host\'s',
      (tester) async {
    final map = FakePickerMap(bundle: _accessBundle(limited: true));
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final snapshot = pickerSnapshot(
      accessNeeds: <Object?>[accessNeed('wheelchair', 4)],
    );
    (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] = true;
    await _openSheet(tester, map, snapshot);

    final title = tester.widget<Text>(find.text('Accessibility and view'));
    expect(title.style!.fontSize, 17);
    expect(title.style!.fontWeight, FontWeight.w800);
    expect(title.style!.height, 1.2);
  });

  testWidgets('each row wears the drawing its own provision carries', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: _accessBundle(limited: true));
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    final snapshot = pickerSnapshot(
      accessNeeds: <Object?>[
        accessNeed('wheelchair', 4),
        accessNeed('hearing', 2),
      ],
    );
    (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] = true;
    await _openSheet(tester, map, snapshot);

    final keys = tester
        .widgetList<SeatLayerSeatIcon>(find.byType(SeatLayerSeatIcon))
        .map((icon) => icon.iconKey)
        .toList(growable: false);
    expect(keys, <String>[
      // The two map switches come first. The one that hides limited-view
      // seats wears the mark those seats carry…
      'restrictedView',
      // …and the colour row wears a contrast disc, because it recolours the
      // map rather than choosing seats.
      'contrast',
      // Then one drawing per provision — every row used to wear the same
      // wheelchair, which said nothing about which provision it was.
      'wheelchair',
      'hearing',
    ]);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'the sheet\'s rows golden — ${brightness.name}',
      (tester) async {
        final map = FakePickerMap(bundle: _accessBundle(limited: true));
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        final snapshot = pickerSnapshot(
          accessNeeds: <Object?>[
            accessNeed('wheelchair', 4),
            accessNeed('companion', 4),
            accessNeed('hearing', 0),
          ],
        );
        (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] =
            true;

        await tester.pumpWidget(
          pickerHarness(
            map,
            const Align(
              alignment: Alignment.bottomLeft,
              child: SeatLayerPickerAccessibilityFilters(compact: true),
            ),
            platformBrightness: brightness,
          ),
        );
        map.emit(snapshot);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(IconButton));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(SingleChildScrollView).first,
          matchesGoldenFile('goldens/access_sheet_${brightness.name}.png'),
        );
      },
      tags: goldenTag,
      skip: goldenSkip != null,
    );
  }
  for (final (name, size) in const <(String, Size)>[
    ('667x375', Size(667, 375)),
    ('844x390', Size(844, 390)),
    ('915x412', Size(915, 412)),
  ]) {
    testWidgets('held sideways, $name: every row can be reached and pressed',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final map = FakePickerMap(bundle: _accessBundle(limited: true));
      addTearDown(map.dispose);
      final snapshot = pickerSnapshot(
        accessNeeds: <Object?>[
          for (final key in <String>[
            'wheelchair',
            'companion',
            'hearing',
            'visual',
            'stepFree',
            'aisle',
          ])
            accessNeed(key, 4),
        ],
      );
      (snapshot['features']! as Map<String, Object?>)['limitedViewFilter'] =
          true;
      await _openSheet(tester, map, snapshot);

      final scroll = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scroll, findsOneWidget);
      final window = tester.getRect(scroll);
      // Room for more than a row at a time.
      expect(window.height, greaterThan(_rowHeight * 2));
      final rows = find.descendant(
        of: scroll,
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.toggled != null,
          skipOffstage: false,
        ),
      );
      final count = rows.evaluate().length;
      expect(count, 8);
      for (var i = 0; i < count; i += 1) {
        await tester.ensureVisible(rows.at(i));
        await tester.pumpAndSettle();
        final row = tester.getRect(rows.at(i));
        expect(row.top, greaterThanOrEqualTo(window.top - .5), reason: '$i');
        expect(row.bottom, lessThanOrEqualTo(window.bottom + .5), reason: '$i');
        expect(rows.at(i).hitTestable(), findsOneWidget, reason: 'row $i');
      }
    });
  }
}

/// A row's own height on the sheet.
const double _rowHeight = 50;
