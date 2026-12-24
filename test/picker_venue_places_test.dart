// The 3D view of a page that names its levels and zones: the map's own buttons
// stand over the scene, and the level button lists where the buyer can go.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_map_controls.dart';
import 'package:seatlayer/src/picker/picker_phone_top.dart';
import 'package:seatlayer/src/picker/picker_venue_places.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const Size _tablet = Size(1024, 768);
const SeatLayerPickerStrings _words = SeatLayerPickerStrings();

const List<Object?> _floors = <Object?>[
  <String, Object?>{'id': 'ground', 'name': 'Ground floor'},
  <String, Object?>{'id': 'balcony', 'name': 'Balcony'},
];

Map<String, Object?> _zone(String id, String label, [String? note]) =>
    <String, Object?>{
      'id': id,
      'kind': 'zone',
      'label': label,
      if (note != null) 'note': note,
    };

/// A section that stands on one level.
Map<String, Object?> _section(String id, String label, String floorId) =>
    <String, Object?>{
      'id': id,
      'kind': 'section',
      'label': label,
      'floorId': floorId,
    };

Map<String, Object?> _places({
  List<Object?> floors = _floors,
  String? floorId,
  List<Object?>? areas,
  String? areaId,
}) =>
    <String, Object?>{
      'floors': floors,
      'floorId': floorId,
      'areas': areas ??
          <Object?>[
            _zone('main', 'Main room', 'From €95'),
            _zone('gallery', 'Gallery', 'From €70'),
          ],
      'areaId': areaId,
    };

Map<String, Object?> _scene({
  Object? places,
  int revision = 1,
  String? target,
  bool levels = false,
}) {
  final snapshot = scenePlacesSnapshot(
    pickerSnapshot(
      withSelection: target != null,
      revision: revision,
      // Among the seats and at the end of the zoom: neither counts in 3D.
      canZoomIn: false,
      canZoomOut: false,
      accessNeeds: const <Object?>[
        <String, Object?>{'key': 'wheelchair', 'count': 14},
      ],
    ),
    places: places,
  );
  (snapshot['map']! as Map<String, Object?>)
    ..['categoryFilter'] = <Object?>[]
    ..['view3dTargetSeatId'] = target;
  if (levels) (snapshot['map']! as Map<String, Object?>)['floors'] = _floors;
  return snapshot;
}

Future<FakePickerMap> _mount(
  WidgetTester tester,
  Map<String, Object?> snapshot, {
  Size size = phoneSize,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double text = 1,
  SeatLayerPickerStrings strings = _words,
  SeatLayerPickerChromeOptions chrome = const SeatLayerPickerChromeOptions(),
}) async {
  final map = FakePickerMap(
    bundle: nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'access-needs-v1',
        'colorblind-safe',
        'floor-stack-v1',
        'venue-3d-controls-v1',
        seatLayerVenuePlacesCapability,
      ],
      commands: const <String>[
        'picker.setViewportInsets',
        'picker.setAccessibilityFilter',
        'picker.setFloor',
        'picker.focusSection',
        'picker.overview',
        'picker.zoomIn',
        'picker.zoomOut',
        'picker.zoomToFit',
      ],
    ),
  );
  addTearDown(map.dispose);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    pickerHarness(
      map,
      Directionality(
        textDirection: direction,
        child: SeatLayerPickerAdaptiveLayout(
          key: UniqueKey(),
          onCheckout: (_) async {},
          builders: SeatLayerPickerBuilders(
            map: (context, part) => const ColoredBox(
                color: Color(0xFF0E1422), child: SizedBox.expand()),
          ),
        ),
      ),
      options: SeatLayerPickerOptions(strings: strings, chrome: chrome),
      theme: const SeatLayerPickerThemeData(fontFamily: 'Roboto'),
      platformBrightness: brightness,
    ),
  );
  map.emit(snapshot);
  await pumpToRest(tester);
  return map;
}

final Finder _button = find.byType(SeatLayerPickerFloorSelector);
final Finder _press =
    find.descendant(of: _button, matching: find.byType(InkWell));
final Finder _rows =
    find.byWidgetPredicate((widget) => widget is PopupMenuItem);
final Finder _wholeVenue = find.byType(SeatLayerPickerShowWholeVenueButton);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_press);
  await pumpToRest(tester);
}

/// Every word of the open list, row by row.
List<String> _listed(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: _rows, matching: find.byType(Text)))
    .map((text) => text.data!)
    .toList();

String _spoken(WidgetTester tester) => tester.getSemantics(_press).label;

SeatLayerPickerMapState _map(Object? places,
        {String view = 'venue3d', String? target}) =>
    SeatLayerPickerMapState.fromJson(<String, Object?>{
      'buyerView': view,
      'view3dPlaces': places,
      'view3dTargetSeatId': target,
    });

void main() {
  group('what the page says', () {
    test('is read with the levels, the areas and where the buyer is', () {
      final places = _map(_places(
        floorId: 'balcony',
        areas: <Object?>[
          _zone('main', 'Main room', 'From €95'),
          _section('box', 'Box A', 'balcony'),
        ],
        areaId: 'main',
      )).view3DPlaces!;
      expect(places.floors.map((floor) => floor.name),
          <String>['Ground floor', 'Balcony']);
      expect((places.floorId, places.areaId), ('balcony', 'main'));
      expect(places.areas, const <SeatLayerPickerVenueArea>[
        SeatLayerPickerVenueArea(
          id: 'main',
          label: 'Main room',
          note: 'From €95',
        ),
        SeatLayerPickerVenueArea(
          id: 'box',
          kind: 'section',
          label: 'Box A',
          floorId: 'balcony',
        ),
      ]);
    });

    test(
        'leaves out what has no id or no name, and is null where there is none',
        () {
      final places = _map(<String, Object?>{
        'floors': <Object?>[
          null,
          <String, Object?>{'id': 'x'},
          _floors.first
        ],
        'areas': <Object?>[
          'north',
          <String, Object?>{'label': 'No id'},
          _zone('main', 'Main room'),
        ],
      }).view3DPlaces!;
      expect(places.floors.single.id, 'ground');
      expect(places.areas.single.id, 'main');
      expect(places.floorId, isNull);
      for (final none in <Object?>[null, 'none', 7]) {
        expect(_map(none).view3DPlaces, isNull);
      }
    });

    test('counts only in 3D, and not with a seat as the target', () {
      expect(_map(_places()).scenePlaces, isNotNull);
      expect(_map(_places(), view: 'map').scenePlaces, isNull);
      expect(_map(_places(), target: 'seat-a-1').scenePlaces, isNull);
      expect(_map(null).scenePlaces, isNull);
    });

    test('an area of another level counts only while all levels are on show',
        () {
      List<String> ids(String? floorId) => pickerSceneAreas(
            _map(_places(
              floorId: floorId,
              areas: <Object?>[
                _zone('main', 'Main room'),
                _section('box', 'Box A', 'balcony'),
              ],
            )).view3DPlaces!,
          ).map((area) => area.id).toList();
      expect(ids(null), <String>['main', 'box']);
      expect(ids('balcony'), <String>['main', 'box']);
      expect(ids('ground'), <String>['main']);
    });
  });

  group('the level button in 3D', () {
    testWidgets('says what there is to choose, then where the buyer is',
        (tester) async {
      Future<void> says(Map<String, Object?> places, String drawn,
          [String? spoken]) async {
        await _mount(tester, _scene(places: places));
        expect(find.descendant(of: _button, matching: find.text(drawn)),
            findsOneWidget);
        expect(_spoken(tester), spoken ?? drawn);
      }

      await says(_places(), 'Levels & zones');
      await says(_places(areas: <Object?>[]), 'Levels');
      await says(_places(floors: <Object?>[]), 'Zones');
      await says(
          _places(floorId: 'balcony'), 'Balcony', 'Levels & zones, Balcony');
      await says(_places(floorId: 'balcony', areaId: 'main'), 'Main room',
          'Levels & zones, Main room');
    });

    testWidgets('lists the levels and the zones, each under its title',
        (tester) async {
      final semantics = tester.ensureSemantics();
      final map = await _mount(tester, _scene(places: _places()));
      final button = tester.getRect(_press);
      await _open(tester);
      expect(_listed(tester), <String>[
        'All levels',
        'Ground floor',
        'Balcony',
        'Main room',
        'From €95',
        'Gallery',
        'From €70',
      ]);
      for (final title in <String>['Levels', 'Zones']) {
        expect(
          tester.getSemantics(find.text(title)),
          matchesSemantics(label: title, isHeader: true),
        );
      }
      expect(tester.getRect(_rows.last).bottom, lessThanOrEqualTo(button.top));
      // One press is one command, to the zone by the way to a section.
      await tester.tap(find.text('Gallery'));
      await pumpToRest(tester);
      expect(_rows, findsNothing);
      expect(map.callsTo('picker.focusSection').single.$2,
          <String, Object?>{'sectionId': 'gallery'});
      expect(map.callsTo('picker.setFloor'), isEmpty);
      semantics.dispose();
    });

    testWidgets('opens again after a choice, and after a press beside it',
        (tester) async {
      final map = await _mount(tester, _scene(places: _places()));
      for (final name in <String>['Balcony', 'All levels']) {
        await _open(tester);
        await tester.tap(find.descendant(of: _rows, matching: find.text(name)));
        await pumpToRest(tester);
      }
      expect(
        map.callsTo('picker.setFloor').map((call) => call.$2),
        <Object?>[
          <String, Object?>{'floorId': 'balcony'},
          <String, Object?>{'floorId': 'all'},
        ],
      );
      await _open(tester);
      await tester.tapAt(const Offset(300, 300));
      await pumpToRest(tester);
      expect(_rows, findsNothing);
      await _open(tester);
      expect(_rows, findsNWidgets(5));
    });

    testWidgets('goes to the place it is at as well: the scene may have turned',
        (tester) async {
      final map = await _mount(
        tester,
        _scene(places: _places(floorId: 'balcony', areaId: 'main')),
      );
      final chosen = find.ancestor(
        of: find.byWidgetPredicate((widget) =>
            widget is Icon &&
            widget.icon == Icons.check_rounded &&
            widget.color!.a > 0),
        matching: _rows,
      );
      for (final name in <String>['Balcony', 'Main room']) {
        await _open(tester);
        expect(chosen, findsNWidgets(2));
        await tester
            .tap(find.descendant(of: chosen, matching: find.text(name)));
        await pumpToRest(tester);
      }
      expect(map.callsTo('picker.setFloor').single.$2,
          <String, Object?>{'floorId': 'balcony'});
      expect(map.callsTo('picker.focusSection').single.$2,
          <String, Object?>{'sectionId': 'main'});
    });

    testWidgets(
        'has no titles over one kind, and is not there without a choice',
        (tester) async {
      await _mount(tester, _scene(places: _places(floors: <Object?>[])));
      await _open(tester);
      expect(_listed(tester),
          <String>['Main room', 'From €95', 'Gallery', 'From €70']);
      expect(find.text('Zones'), findsOneWidget, reason: 'only on the button');
      await _mount(
        tester,
        _scene(places: _places(floors: <Object?>[], areas: <Object?>[])),
      );
      expect(_press, findsNothing);
      await _mount(
        tester,
        _scene(places: _places()),
        chrome: const SeatLayerPickerChromeOptions(showFloorSelector: false),
      );
      expect(_press, findsNothing);
    });

    testWidgets('a long list ends under the top of the screen, and scrolls',
        (tester) async {
      await _mount(
        tester,
        _scene(
          places: _places(areas: <Object?>[
            for (var index = 0; index < 30; index++)
              _zone('zone-$index', 'Zone $index', 'From €$index'),
          ]),
        ),
      );
      final button = tester.getRect(_press);
      await _open(tester);
      final list = tester.getRect(
        find.ancestor(of: _rows.first, matching: find.byType(Scrollable)).first,
      );
      expect(list.top, greaterThanOrEqualTo(8));
      expect(list.bottom, lessThanOrEqualTo(button.top));
      await tester.ensureVisible(find.text('Zone 29'));
      await pumpToRest(tester);
      expect(find.text('Zone 29').hitTestable(), findsOneWidget);
    });

    testWidgets('names and notes stay whole and apart in large text',
        (tester) async {
      const long = 'Upper dress circle with the balcony boxes';
      const note = 'Ab 1.250,00 € pro Person';
      for (final direction in TextDirection.values) {
        await _mount(
          tester,
          _scene(
            places: _places(areas: <Object?>[_zone('main', long, note)]),
          ),
          size: const Size(320, 568),
          text: 2,
          direction: direction,
        );
        final button = tester.getRect(_press);
        expect(button.overlaps(tester.getRect(_wholeVenue)), isFalse);
        await _open(tester);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text(long));
        await pumpToRest(tester);
        expect(
          tester
              .getRect(find.text(long))
              .overlaps(tester.getRect(find.text(note))),
          isFalse,
        );
        await tester.tapAt(const Offset(2, 2));
        await pumpToRest(tester);
      }
    });
  });

  group('the buttons over the scene', () {
    testWidgets('are the map\'s own on a phone, and always live',
        (tester) async {
      final map = await _mount(tester, _scene(places: _places()));
      final access = tester.getRect(
        find.byType(SeatLayerPickerAccessibilityFilters),
      );
      final zoom = tester.getRect(find.byType(SeatLayerPickerZoomInButton));
      final venue = tester.getRect(_wholeVenue);
      expect(access.bottom, lessThanOrEqualTo(zoom.top));
      expect(zoom.bottom, lessThanOrEqualTo(venue.top));
      expect(tester.getRect(_press).center.dy,
          moreOrLessEquals(venue.center.dy, epsilon: .5));
      await tester.tap(find.byType(SeatLayerPickerZoomInButton));
      await pumpToRest(tester);
      await tester.tap(_wholeVenue);
      await pumpToRest(tester);
      expect(map.callsTo('picker.zoomIn'), hasLength(1));
      expect(map.callsTo('picker.overview'), hasLength(1));
      // Not a second set of zoom buttons at the foot of the scene, and no band
      // kept for one.
      expect(find.byIcon(Icons.fit_screen_rounded), findsNothing);
      expect('${map.callsTo('picker.setViewportInsets').last.$2}',
          contains('bottom: 0.0'));
    });

    testWidgets('stand in the wide column, the whole venue at its head',
        (tester) async {
      final map = await _mount(
        tester,
        _scene(places: _places(), levels: true),
        size: _tablet,
      );
      final tops = <double>[
        for (final control in <Finder>[
          _wholeVenue,
          find.byType(SeatLayerPickerViewModeButton),
          find.byType(SeatLayerPickerAccessibilityFilters),
          find.byType(SeatLayerPickerZoomInButton),
          find.byType(SeatLayerPickerZoomOutButton),
        ])
          tester.getRect(control).top,
      ];
      expect(tops, <double>[...tops]..sort());
      expect(find.byType(SeatLayerPickerOverviewButton), findsNothing);
      await tester.tap(find.byType(SeatLayerPickerZoomOutButton));
      await pumpToRest(tester);
      expect(map.callsTo('picker.zoomOut'), hasLength(1));
      // The levels are in the button's list, not in the panel beside it too.
      expect(_press.hitTestable(), findsOneWidget);
      expect(find.text('Balcony'), findsNothing);
      await _open(tester);
      expect(_rows, findsNWidgets(5));
    });

    testWidgets('leave with a seat as the target', (tester) async {
      for (final size in <Size>[phoneSize, _tablet]) {
        await _mount(
          tester,
          _scene(places: _places(), target: 'seat-a-1'),
          size: size,
        );
        expect(_press, findsNothing);
        expect(_wholeVenue, findsNothing);
      }
    });

    testWidgets('an older page keeps the scene\'s own row', (tester) async {
      final map = await _mount(tester, _scene(levels: true));
      expect(_press, findsNothing);
      expect(_wholeVenue, findsNothing);
      expect(find.byIcon(Icons.fit_screen_rounded), findsOneWidget);
      expect('${map.callsTo('picker.setViewportInsets').last.$2}',
          contains('bottom: 56.0'));
    });

    testWidgets(
        'without the map\'s controls the level button stands over the '
        'scene\'s own row', (tester) async {
      await _mount(
        tester,
        _scene(places: _places()),
        chrome: const SeatLayerPickerChromeOptions(showMapControls: false),
      );
      final row = tester.getRect(find.byIcon(Icons.fit_screen_rounded));
      expect(tester.getRect(_press).bottom, lessThan(row.top));
    });

    test('keep no band of the map, where the scene\'s own row keeps one', () {
      double band({required bool sceneControls}) => PickerPhoneTop.bottomBand(
            chrome: const SeatLayerPickerChromeOptions(),
            seated: false,
            dockLift: 0,
            venue3D: true,
            sceneControls: sceneControls,
          );
      expect(band(sceneControls: true), 0);
      expect(band(sceneControls: false), greaterThan(44));
    });
  });

  group('pictures', () {
    final arabic = SeatLayerPickerStrings.forLocale(const Locale('ar'));
    for (final (name, size, brightness, rtl, open)
        in <(String, Size, Brightness, bool, bool)>[
      ('phone_light', phoneSize, Brightness.light, false, false),
      ('phone_list_light', phoneSize, Brightness.light, false, true),
      ('phone_list_dark_ar', phoneSize, Brightness.dark, true, true),
      ('wide_light', _tablet, Brightness.light, false, false),
      ('wide_list_dark', _tablet, Brightness.dark, false, true),
    ]) {
      testWidgets('scene_places_$name', tags: goldenTag, (tester) async {
        await _mount(
          tester,
          _scene(places: _places()),
          size: size,
          brightness: brightness,
          direction: rtl ? TextDirection.rtl : TextDirection.ltr,
          strings: rtl ? arabic : _words,
        );
        if (open) await _open(tester);
        // The list stands over the whole app, not in the picker's own tree.
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/scene_places_$name.png'),
        );
      });
    }
  }, skip: goldenSkip);
}
