// Every part of the ready-made picker, taken over by the app, on a phone and on
// a tablet: replaced, wrapped, and not asked for while it has nothing to say.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_price_list.dart';
import 'package:seatlayer/src/picker/picker_wide_panel.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const Size _tablet = Size(1180, 820);
const Key _own = ValueKey<String>('own');

typedef _Slot = SeatLayerPickerBuilders Function(
  SeatLayerPickerPartBuilder builder,
);

/// Brings the part up over a picker whose map is already there.
typedef _Steps = Future<void> Function(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
);

/// One part, and what makes the picker draw it.
class _Part {
  const _Part(
    this.name,
    this.slot, {
    this.phone,
    this.tablet,
    this.up,
    this.ready = true,
    this.chrome = const SeatLayerPickerChromeOptions(),
  });

  final String name;
  final _Slot slot;

  /// The ready-made part in each width, or null where that width has none.
  final Type? phone;
  final Type? tablet;

  final _Steps? up;

  /// Whether the map is there before [up].
  final bool ready;
  final SeatLayerPickerChromeOptions chrome;
}

SeatLayerPickerPartBuilder _nothing =
    (context, part) => const SizedBox.shrink();

/// [builders], with an empty map unless they bring their own.
SeatLayerPickerBuilders _withMap(SeatLayerPickerBuilders builders) =>
    SeatLayerPickerBuilders(
      header: builders.header,
      priceRail: builders.priceRail,
      legend: builders.legend,
      sectionNavigator: builders.sectionNavigator,
      floorSelector: builders.floorSelector,
      floorStrip: builders.floorStrip,
      dockBar: builders.dockBar,
      accessibilityFilters: builders.accessibilityFilters,
      map: builders.map ?? _nothing,
      mapControls: builders.mapControls,
      bestAvailable: builders.bestAvailable,
      seatConfirmation: builders.seatConfirmation,
      confirmCard: builders.confirmCard,
      generalAdmissionPrompt: builders.generalAdmissionPrompt,
      tablePrompt: builders.tablePrompt,
      suiteRequest: builders.suiteRequest,
      selectionTray: builders.selectionTray,
      cartSheet: builders.cartSheet,
      venue3D: builders.venue3D,
      seatViewChrome: builders.seatViewChrome,
      holdCountdown: builders.holdCountdown,
      holdLapse: builders.holdLapse,
      actionError: builders.actionError,
      checkoutBar: builders.checkoutBar,
      loading: builders.loading,
      error: builders.error,
      empty: builders.empty,
      accessPanel: builders.accessPanel,
      bookedOverlay: builders.bookedOverlay,
      toast: builders.toast,
    );

BundleInfo _bundle() => nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'availability-refresh-v1',
        'access-needs-v1',
        'hold-selection-v1',
        'venue-3d-controls-v1',
        'native-seat-view-chrome-v1',
      ],
      commands: const <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.refreshAvailability',
        'picker.holdSelection',
        'picker.setAccessibilityFilter',
        'picker.setBuyerView',
        'picker.zoomIn',
      ],
    );

Map<String, Object?> _changed(
  Map<String, Object?> snapshot,
  String key,
  Map<String, Object?> changes,
) =>
    <String, Object?>{
      ...snapshot,
      key: <String, Object?>{
        ...snapshot[key]! as Map<String, Object?>,
        ...changes,
      },
    };

Map<String, Object?> _at(FakePickerMap map, Map<String, Object?> snapshot) =>
    <String, Object?>{...snapshot, 'revision': map.revision + 1};

/// Shows [snapshot] next.
_Steps _shows(Map<String, Object?> Function() snapshot) =>
    (tester, map, picker) async {
      map.emit(_at(map, snapshot()));
      await pumpToRest(tester);
    };

Map<String, Object?> _levels() => _changed(
      pickerSnapshot(withSelection: false),
      'map',
      <String, Object?>{
        'floors': <Object?>[
          <String, Object?>{'id': 'stalls', 'name': 'Stalls'},
          <String, Object?>{'id': 'circle', 'name': 'Dress circle'},
        ],
        'activeFloorId': 'stalls',
        'floorMode': 'floor',
      },
    );

Map<String, Object?> _nothingLeft({
  List<Object?> areas = const <Object?>[],
  bool notForSale = false,
}) {
  final snapshot = pickerSnapshot(withSelection: false);
  final categories = (snapshot['catalog']! as Map)['categories']! as List;
  return _changed(snapshot, 'catalog', <String, Object?>{
    'categories': <Object?>[
      <String, Object?>{
        ...categories.first as Map<String, Object?>,
        'available': 0,
        'notForSale': notForSale,
      },
    ],
    'gaAreas': areas,
  });
}

Map<String, Object?> _table() {
  final snapshot = pickerSnapshot();
  final seat = ((snapshot['selection']! as Map)['seats']! as List).first as Map;
  return _changed(snapshot, 'selection', <String, Object?>{
    'seats': <Object?>[
      <String, Object?>{
        ...seat.cast<String, Object?>()..remove('seatNumber'),
        'label': 'T2',
        'displayLabel': 'T2',
        'rowLabel': 'T2',
        'objectType': 'table',
        'bookingMode': 'variable',
        'capacity': 4,
        'minOccupancy': 2,
        'maxOccupancy': 6,
      },
    ],
  });
}

Map<String, Object?> _closed() => _changed(
      pickerSnapshot(withSelection: false),
      'access',
      <String, Object?>{
        'configured': true,
        'status': 'expired',
        'reason': 'no_token',
      },
    );

Future<void> _held(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) =>
    _shows(() => pickerSnapshot(holdOwner: 'picker'))(tester, map, picker);

Future<void> _openCart(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) async {
  await _held(tester, map, picker);
  picker.setCartSheetExpanded(true);
  await pumpToRest(tester);
}

Future<void> _lapse(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) async {
  await _shows(heldRowSnapshot)(tester, map, picker);
  await picker.refreshAvailability();
  await pumpToRest(tester);
}

Future<void> _refuse(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) async {
  map.failing.add('picker.zoomIn');
  await picker.zoomIn().catchError((_) => null);
  await pumpToRest(tester);
}

Future<void> _suite(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) async {
  map.emitEvent('suite.ask', <String, Object?>{
    'suite': <String, Object?>{
      'id': 'sec4',
      'name': 'Suite 4',
      'guests': 12,
      'guestsText': '12 guests',
      'kindText': 'Whole suite',
      'priceText': 'Price on request',
      'askText': 'Ask for this suite',
      'seatId': 's4-2',
      'seatIds': <Object?>['s4-1', 's4-2'],
      'form': <String, Object?>{
        'title': 'Ask for Suite 4',
        'name': 'Name',
        'email': 'Email',
        'send': 'Send',
      },
    },
  });
  await pumpToRest(tester);
}

Future<void> _booked(
  WidgetTester tester,
  FakePickerMap map,
  SeatLayerPickerController picker,
) async {
  await _shows(() => pickerSnapshot(holdOwner: 'host'))(tester, map, picker);
  await picker.checkout();
  picker.bookedByPage('hold-1');
  await pumpToRest(tester);
}

final List<_Part> _parts = <_Part>[
  _Part('header', (it) => SeatLayerPickerBuilders(header: it),
      phone: SeatLayerPickerHeader, tablet: SeatLayerPickerHeader),
  _Part('priceRail', (it) => SeatLayerPickerBuilders(priceRail: it),
      phone: SeatLayerPriceLegend, tablet: SeatLayerWidePriceList),
  _Part('legend', (it) => SeatLayerPickerBuilders(legend: it),
      phone: SeatLayerPriceLegend, tablet: SeatLayerWidePriceList),
  _Part(
      'sectionNavigator', (it) => SeatLayerPickerBuilders(sectionNavigator: it),
      tablet: SeatLayerPickerSectionNavigator),
  _Part('floorSelector', (it) => SeatLayerPickerBuilders(floorSelector: it),
      phone: SeatLayerPickerFloorSelector, up: _shows(_levels)),
  _Part('floorSelector without the strip',
      (it) => SeatLayerPickerBuilders(floorSelector: it),
      phone: SeatLayerPickerFloorSelector,
      tablet: SeatLayerPickerFloorSelector,
      chrome: const SeatLayerPickerChromeOptions(showFloorStrip: false),
      up: _shows(_levels)),
  _Part('floorStrip', (it) => SeatLayerPickerBuilders(floorStrip: it),
      phone: SeatLayerFloorStrip,
      tablet: SeatLayerFloorStrip,
      chrome: const SeatLayerPickerChromeOptions(showFloorStrip: true),
      up: _shows(_levels)),
  _Part('dockBar', (it) => SeatLayerPickerBuilders(dockBar: it),
      phone: SeatLayerDockBar,
      chrome: const SeatLayerPickerChromeOptions(showDockBar: true),
      up: _shows(() => pickerSnapshot(
            withSelection: false,
            sections: pickerSections(),
          ))),
  _Part('accessibilityFilters',
      (it) => SeatLayerPickerBuilders(accessibilityFilters: it),
      phone: SeatLayerPickerAccessibilityFilters,
      tablet: SeatLayerPickerAccessibilityFilters),
  _Part('mapControls', (it) => SeatLayerPickerBuilders(mapControls: it),
      phone: SeatLayerPickerMapControls, tablet: SeatLayerPickerMapControls),
  _Part('bestAvailable', (it) => SeatLayerPickerBuilders(bestAvailable: it),
      phone: SeatLayerBestSeatsForm,
      tablet: SeatLayerBestSeatsForm, up: (tester, map, picker) async {
    picker.setCartSheetExpanded(true);
    await pumpToRest(tester);
  }),
  _Part(
      'seatConfirmation', (it) => SeatLayerPickerBuilders(seatConfirmation: it),
      phone: SeatLayerConfirmCard,
      tablet: SeatLayerPickerSeatConfirmation,
      up: _shows(pickerSnapshot)),
  _Part('confirmCard', (it) => SeatLayerPickerBuilders(confirmCard: it),
      phone: SeatLayerConfirmCard, up: _shows(pickerSnapshot)),
  _Part('generalAdmissionPrompt',
      (it) => SeatLayerPickerBuilders(generalAdmissionPrompt: it),
      phone: SeatLayerPickerGeneralAdmissionPrompt,
      tablet: SeatLayerPickerGeneralAdmissionPrompt,
      up: (tester, map, picker) async {
    map.emitStandingTap(
        const GAArea(id: 'ga-1', label: 'Standing', available: 9));
    await pumpToRest(tester);
  }),
  _Part('tablePrompt', (it) => SeatLayerPickerBuilders(tablePrompt: it),
      phone: SeatLayerPickerTablePrompt,
      tablet: SeatLayerPickerTablePrompt,
      up: _shows(_table)),
  _Part('suiteRequest', (it) => SeatLayerPickerBuilders(suiteRequest: it),
      phone: SeatLayerSuiteRequestCard,
      tablet: SeatLayerSuiteRequestCard,
      up: _suite),
  _Part('selectionTray', (it) => SeatLayerPickerBuilders(selectionTray: it),
      phone: SeatLayerCartList,
      tablet: SeatLayerWidePanelTickets,
      up: _openCart),
  _Part('cartSheet', (it) => SeatLayerPickerBuilders(cartSheet: it),
      phone: SeatLayerCartSheet),
  _Part('venue3D', (it) => SeatLayerPickerBuilders(venue3D: it),
      phone: SeatLayerVenue3D,
      tablet: SeatLayerVenue3D,
      up: _shows(() => _changed(pickerSnapshot(withSelection: false), 'map',
          <String, Object?>{'buyerView': 'venue3d'}))),
  _Part('seatViewChrome', (it) => SeatLayerPickerBuilders(seatViewChrome: it),
      phone: SeatLayerSeatViewChrome,
      tablet: SeatLayerSeatViewChrome, up: (tester, map, picker) async {
    map.emitEvent('seatView.changed', <String, Object?>{
      'seatView': <String, Object?>{
        'seatId': 'seat-a-1',
        'title': 'View from Gallery · A-1',
        'real': true,
        'generated': false,
      },
    });
    await pumpToRest(tester);
  }),
  _Part('holdCountdown', (it) => SeatLayerPickerBuilders(holdCountdown: it),
      phone: SeatLayerPickerHoldCountdown,
      tablet: SeatLayerPickerHoldCountdown,
      up: _held),
  _Part('holdLapse', (it) => SeatLayerPickerBuilders(holdLapse: it),
      phone: SeatLayerHoldLapseNotice,
      tablet: SeatLayerHoldLapseNotice,
      up: _lapse),
  _Part('actionError', (it) => SeatLayerPickerBuilders(actionError: it),
      phone: SeatLayerPickerActionError,
      tablet: SeatLayerPickerActionError,
      up: _refuse),
  _Part('checkoutBar', (it) => SeatLayerPickerBuilders(checkoutBar: it),
      phone: SeatLayerBookButton, tablet: SeatLayerWideCheckoutFoot, up: _held),
  _Part('loading', (it) => SeatLayerPickerBuilders(loading: it),
      phone: SeatLayerPickerLoadingView,
      tablet: SeatLayerPickerLoadingView,
      ready: false),
  _Part('error', (it) => SeatLayerPickerBuilders(error: it),
      phone: SeatLayerPickerErrorView,
      tablet: SeatLayerPickerErrorView,
      ready: false,
      up: _refuse),
  _Part('empty', (it) => SeatLayerPickerBuilders(empty: it),
      phone: SeatLayerPickerSoldOutOverlay,
      tablet: SeatLayerPickerSoldOutOverlay,
      up: _shows(_nothingLeft)),
  _Part('empty with a full standing area',
      (it) => SeatLayerPickerBuilders(empty: it),
      phone: SeatLayerPickerEmptyView,
      tablet: SeatLayerPickerEmptyView,
      up: _shows(() => _nothingLeft(areas: <Object?>[
            <String, Object?>{'id': 'floor', 'label': 'Floor', 'available': 0},
          ]))),
  _Part('accessPanel', (it) => SeatLayerPickerBuilders(accessPanel: it),
      phone: SeatLayerPickerAccessPanel,
      tablet: SeatLayerPickerAccessPanel,
      up: _shows(_closed)),
  _Part('bookedOverlay', (it) => SeatLayerPickerBuilders(bookedOverlay: it),
      phone: SeatLayerPickerBookedOverlay,
      tablet: SeatLayerPickerBookedOverlay,
      up: _booked),
  _Part('toast', (it) => SeatLayerPickerBuilders(toast: it),
      phone: SeatLayerPickerToastLayer, tablet: SeatLayerPickerToastLayer),
];

/// The picker with [builders], and [part] brought up in it.
Future<(FakePickerMap, SeatLayerPickerController)> _open(
  WidgetTester tester,
  SeatLayerPickerBuilders builders, {
  _Part? part,
  Size size = phoneSize,
  SeatLayerPickerOptions? options,
  SeatLayerCheckoutCallback? onCheckout,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  late final FakePickerMap map;
  map = FakePickerMap(
    bundle: _bundle(),
    handler: (command, payload) async => switch (command) {
      'picker.refreshAvailability' => availabilityRefresh(
          snapshot: lapsedRowSnapshot(revision: map.revision + 1),
          holdLapsed: true,
          lapsedLabels: const <String>['A-1', 'A-2', 'A-3'],
          recoverable: const <String>['A-1', 'A-2', 'A-3'],
          revision: map.revision + 1,
        ),
      'picker.continue' => <String, Object?>{
          'revision': map.revision + 1,
          'snapshot':
              pickerSnapshot(revision: map.revision + 1, holdOwner: 'host'),
          'handoff': checkoutHandoff(),
        },
      _ => <String, Object?>{
          'revision': map.revision,
          'snapshot': map.current,
        },
    },
  );
  addTearDown(map.dispose);
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  await tester.pumpWidget(
    pickerHarness(
      map,
      SeatLayerPickerAdaptiveLayout(
        onCheckout: onCheckout ?? (_) async {},
        onClose: () {},
        builders: _withMap(builders),
      ),
      controller: picker,
      options: options ??
          SeatLayerPickerOptions(
            chrome: part?.chrome ?? const SeatLayerPickerChromeOptions(),
          ),
    ),
  );
  if (part?.ready ?? true) {
    map.emit(pickerSnapshot(
      withSelection: false,
      accessNeeds: <Object?>[accessNeed('wheelchair', 4)],
    ));
    await pumpToRest(tester);
  }
  await part?.up?.call(tester, map, picker);
  return (map, picker);
}

void main() {
  for (final part in _parts) {
    for (final (width, size, stock) in <(String, Size, Type?)>[
      ('phone', phoneSize, part.phone),
      ('tablet', _tablet, part.tablet),
    ]) {
      if (stock == null) continue;
      // The ready-made picker asks for the guests of a table on the seat card.
      final readyMade = part.name != 'tablePrompt'
          ? stock
          : size == phoneSize
              ? SeatLayerConfirmCard
              : SeatLayerPickerSeatConfirmation;

      testWidgets('${part.name} on a $width: replaced', (tester) async {
        await _open(
          tester,
          part.slot(
            (context, it) => const SizedBox.square(key: _own, dimension: 40),
          ),
          part: part,
          size: size,
        );
        expect(find.byKey(_own), findsOneWidget);
        expect(find.byType(stock), findsNothing);
      });

      testWidgets('${part.name} on a $width: wrapped', (tester) async {
        await _open(
          tester,
          part.slot(
              (context, it) => KeyedSubtree(key: _own, child: it.defaultChild)),
          part: part,
          size: size,
        );
        expect(
          find.descendant(of: find.byKey(_own), matching: find.byType(stock)),
          findsOneWidget,
        );
        expect(find.byType(stock), findsOneWidget);
      });

      testWidgets('${part.name} on a $width: ready-made', (tester) async {
        await _open(
          tester,
          const SeatLayerPickerBuilders(),
          part: part,
          size: size,
        );
        expect(find.byType(readyMade), findsOneWidget);
      });
    }
  }

  for (final (width, size) in <(String, Size)>[
    ('phone', phoneSize),
    ('tablet', _tablet),
  ]) {
    testWidgets('a part that has nothing to say is not asked for on a $width',
        (tester) async {
      final asked = <String>[];
      SeatLayerPickerPartBuilder of(String name) => (context, part) {
            asked.add(name);
            return part.defaultChild;
          };
      await _open(
        tester,
        SeatLayerPickerBuilders(
          holdLapse: of('holdLapse'),
          loading: of('loading'),
          error: of('error'),
          empty: of('empty'),
          accessPanel: of('accessPanel'),
          bookedOverlay: of('bookedOverlay'),
          suiteRequest: of('suiteRequest'),
          tablePrompt: of('tablePrompt'),
          generalAdmissionPrompt: of('generalAdmissionPrompt'),
          confirmCard: of('confirmCard'),
          seatConfirmation: of('seatConfirmation'),
        ),
        size: size,
      );
      expect(asked.toSet(), <String>{'loading'});
    });
  }

  testWidgets('the ready-made button in a wrapper still opens the form',
      (tester) async {
    final (_, picker) = await _open(
      tester,
      SeatLayerPickerBuilders(
        checkoutBar: (context, part) =>
            Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          const Text('Card or cash'),
          part.defaultChild,
        ]),
      ),
    );
    expect(find.text('Card or cash'), findsOneWidget);
    expect(picker.cartSheetExpanded, isFalse);

    await tester.tap(find.byType(SeatLayerBookButton));
    await pumpToRest(tester);
    expect(picker.cartSheetExpanded, isTrue);
    expect(find.byType(SeatLayerBestSeatsForm).hitTestable(), findsOneWidget);
  });

  testWidgets('and still checks out', (tester) async {
    final sales = <SeatLayerCheckoutHandoff>[];
    final (map, picker) = await _open(
      tester,
      SeatLayerPickerBuilders(
          checkoutBar: (context, part) => part.defaultChild),
      onCheckout: (sale) async => sales.add(sale),
    );
    await _shows(() => pickerSnapshot(holdOwner: 'picker'))(
        tester, map, picker);
    await tester.tap(find.byType(SeatLayerBookButton));
    await pumpToRest(tester);
    expect(map.callsTo('picker.continue'), hasLength(1));
    expect(sales, hasLength(1));
  });

  testWidgets('a sale the app has thanked for gives the map back',
      (tester) async {
    final (_, picker) = await _open(
      tester,
      SeatLayerPickerBuilders(
        bookedOverlay: (context, part) => TextButton(
          onPressed:
              SeatLayerPickerScope.controllerOf(context).dismissBookedOverlay,
          child: const Text('Done'),
        ),
      ),
      part: _parts.firstWhere((part) => part.name == 'bookedOverlay'),
    );
    expect(picker.bookedHandoff?.holdId, 'hold-1');
    await tester.tap(find.text('Done'));
    await pumpToRest(tester);
    expect(find.text('Done'), findsNothing);
    expect(picker.bookedHandoff, isNull);
  });

  testWidgets('without an access panel of its own, the app\'s error stands in',
      (tester) async {
    final part = _parts.firstWhere((part) => part.name == 'accessPanel');
    await _open(
      tester,
      SeatLayerPickerBuilders(error: (_, __) => const Text('Own error')),
      part: part,
    );
    expect(find.text('Own error').hitTestable(), findsOneWidget);
  });

  testWidgets('with one, the access panel is what the buyer sees',
      (tester) async {
    final part = _parts.firstWhere((part) => part.name == 'accessPanel');
    await _open(
      tester,
      SeatLayerPickerBuilders(
        error: (_, __) => const Text('Own error'),
        accessPanel: (_, __) => const Text('Own panel'),
      ),
      part: part,
    );
    expect(find.text('Own error'), findsNothing);
    expect(find.text('Own panel').hitTestable(), findsOneWidget);
  });

  testWidgets('a standing area whose count is unknown is not called empty',
      (tester) async {
    final (map, picker) = await _open(tester, const SeatLayerPickerBuilders());
    await _shows(() => _nothingLeft(areas: <Object?>[
          <String, Object?>{'id': 'floor', 'label': 'Floor'},
        ]))(tester, map, picker);
    expect(find.byType(SeatLayerPickerEmptyView), findsNothing);
    expect(find.byType(SeatLayerPickerSoldOutOverlay), findsNothing);
  });
}
