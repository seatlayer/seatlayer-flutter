// The staff map over staff.html's contract (seatlayer-staff-surface-v1.json),
// against a fake page.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/bridge/envelope.dart';

import 'fake_webview_platform.dart';
import 'season_harness.dart';

const _grant = SeatLayerManageAccessToken(
  token: 'mse_first',
  expiresAt: 1795003600000,
);

Map<String, Object?> _seat(String label, {String row = 'row-a'}) =>
    <String, Object?>{
      'id': '$row:$label',
      'label': label,
      'displayLabel': 'Stalls $label',
      'objectId': row,
      'objectType': 'seat',
      'categoryKey': 'stalls',
      'sectionId': 'stalls',
    };

/// Plays staff.html's part of the bridge.
class _StaffPage extends SeasonPage {
  _StaffPage(super.fake);

  void hello({
    List<String> capabilities = const <String>['staff-surface-v1'],
  }) =>
      post(EnvelopeKind.hello, 'hello', <String, Object?>{
        'bundle': '1.11.0',
        'protocol': <String, Object?>{'min': 2, 'max': 2},
        'capabilities': capabilities,
        'events': <String>[],
        'commands': <String>[],
      });

  @override
  Future<void> boot(WidgetTester tester) async {
    hello();
    await tester.pump();
    evt('sys.ready', <String, Object?>{
      'protocol': 2,
      'transport': 'flutter',
      'surface': <String, Object?>{'kind': 'staff'},
      'event': <String, Object?>{'key': 'ev_test'},
    });
    await tester.pump();
  }

  Map<String, Object?> get init =>
      (sent.lastWhere((e) => e.kind == EnvelopeKind.init).payload! as Map)
          .cast<String, Object?>();

  /// The commands sent since the newest page's `init`.
  List<String> get commands {
    final start = sent.lastIndexWhere((e) => e.kind == EnvelopeKind.init);
    return <String>[
      for (final envelope in sent.skip(start + 1)) envelope.type,
    ];
  }

  /// Answers what is asked, until nothing more is.
  Future<void> answerAll(WidgetTester tester) async {
    final answered = <String?>{};
    for (var i = 0; i < 12; i += 1) {
      for (final envelope in sent) {
        if (envelope.kind != EnvelopeKind.cmd || !answered.add(envelope.id)) {
          continue;
        }
        final objects = (envelope.payload as Map?)?['objects'] as List?;
        post(
          EnvelopeKind.res,
          envelope.type,
          envelope.type == 'staff.setSelection'
              ? <String, Object?>{
                  'seats': <Object?>[
                    for (final label in objects!) _seat(label as String),
                  ],
                }
              : <String, Object?>{},
          id: envelope.id,
        );
      }
      await tester.pump();
    }
  }
}

void main() {
  late SeatLayerStaffMapController map;
  late FakeWebViewPlatform fake;
  late _StaffPage page;

  setUp(() {
    fake = useFakeWebViewPlatform();
    page = _StaffPage(fake);
  });

  SeatLayerStaffMapConfiguration configuration({
    String event = 'ev_test',
    List<String>? selectedObjects,
    SeatLayerManageAccessProvider? provider,
    SeatLayerManageAccessToken? token = _grant,
  }) =>
      SeatLayerStaffMapConfiguration(
        event: event,
        manageAccessToken: token,
        manageAccessProvider: provider,
        selectedObjects: selectedObjects,
      );

  Future<void> show(
    WidgetTester tester,
    SeatLayerStaffMapConfiguration configuration, {
    void Function(SeatLayerError)? onLoadError,
  }) =>
      tester.pumpWidget(MaterialApp(
        home: SizedBox(
          width: 600,
          height: 400,
          child: SeatLayerStaffMap(
            controller: map,
            configuration: configuration,
            onLoadError: onLoadError,
          ),
        ),
      ));

  testWidgets('opens staff.html of the pinned release, in its own words', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    await show(
      tester,
      SeatLayerStaffMapConfiguration(
        event: 'ev_test',
        manageAccessToken: _grant,
        manageAccessProvider: () => _grant,
        apiBase: 'https://api.example.test',
        locale: 'de',
        timeZone: 'Europe/Berlin',
        accent: const Color(0xFFF4B740),
        onAccent: const Color(0xFF1A1200),
        themeMode: SeatLayerThemeMode.dark,
        selectedObjects: const <String>['A-1'],
        maxSelectedObjects: 20,
        unavailableObjects: const <String>['A-2'],
        unavailableObjectsReason: 'Kept for renewal',
        unavailableObjectsPaint: SeatLayerStaffUnavailablePaint.taken,
        unavailableObjectsSelectable: false,
        markedObjects: const <String>['A-3'],
        categoryPrices: const <String, SeatLayerStaffPrice>{
          'stalls': SeatLayerStaffPrice(45),
          'balcony': SeatLayerStaffPrice.range(min: 20, max: 30),
        },
        mapInsets: const EdgeInsets.only(bottom: 80),
      ),
    );
    expect(fake.loads, <String>[seatLayerStaffPageUrl]);
    expect(seatLayerStaffPageUrl, isNot(contains('mse_')));
    page.hello();
    await tester.pump();
    final init = page.init;
    expect(init['protocol'], <String, Object?>{'min': 2, 'max': 2});
    expect(init['surface'], <String, Object?>{'kind': 'staff'});
    expect(init['host'], containsPair('platform', 'flutter'));
    expect(init['config'], <String, Object?>{
      'event': 'ev_test',
      'apiBase': 'https://api.example.test',
      'manageAccessToken': _grant.toJson(),
      'manageAccessProvider': true,
      'locale': 'de',
      'timeZone': 'Europe/Berlin',
      'theme': <String, Object?>{'accent': '#f4b740', 'accentInk': '#1a1200'},
      'themeMode': 'dark',
      'selectedObjects': <String>['A-1'],
      'maxSelectedObjects': 20,
      'unavailableObjects': <String>['A-2'],
      'unavailableObjectsReason': 'Kept for renewal',
      'unavailableObjectsPaint': 'taken',
      'unavailableObjectsSelectable': false,
      'markedObjects': <String>['A-3'],
      'categoryPrices': <String, Object?>{
        'stalls': 45,
        'balcony': <String, Object?>{'min': 20, 'max': 30},
      },
      'mapInsets': <String, Object?>{
        'top': 0.0, 'right': 0.0, 'bottom': 80.0, 'left': 0.0, //
      },
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('says what a person taps', (tester) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    final chosen = <List<String>>[];
    final areas = <String>[];
    final limits = <int>[];
    final lines = <String>[];
    final errors = <String>[];
    map.onSelection
        .listen((seats) => chosen.add([for (final s in seats) s.label]));
    map.onAreaTapped.listen((area) => areas.add('${area.label} ${area.name}'));
    map.onSelectionLimit.listen(limits.add);
    map.onStaffConnection.listen((line) => lines.add(line.status));
    map.onError.listen((error) => errors.add(error.code));
    await show(tester, configuration());
    await page.boot(tester);
    page
      ..evt('staff.connection', <String, Object?>{
        'status': 'live',
        'lastMessageAt': 1795000000000,
      })
      ..evt('staff.selection', <String, Object?>{
        'seats': <Object?>[_seat('A-1'), _seat('A-2'), 'not a seat'],
      })
      ..evt('staff.areaTapped', <String, Object?>{
        'area': <String, Object?>{'id': 'ga', 'label': 'GA', 'name': 'Floor'},
      })
      ..evt('staff.selectionLimit', <String, Object?>{'max': 2})
      ..evt('staff.error', <String, Object?>{'code': 'x', 'message': 'y'})
      ..evt('staff.connection', <String, Object?>{
        'status': 'ended',
        'lastMessageAt': null,
      });
    await tester.pump();
    expect(chosen, <List<String>>[
      <String>['A-1', 'A-2'],
    ]);
    final seat = map.selection.first;
    expect(seat.displayLabel, 'Stalls A-1');
    expect(seat.objectId, 'row-a');
    expect(seat.objectType, ObjectType.seat);
    expect(seat.categoryKey, 'stalls');
    expect(seat.sectionId, 'stalls');
    expect(seat.floorId, isNull);
    expect(areas, <String>['GA Floor']);
    expect(limits, <int>[2]);
    expect(lines, <String>['live', 'ended']);
    expect(map.staffConnection!.hasEnded, isTrue);
    expect(errors, <String>['x']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sends each command and reads its answer', (tester) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    await show(tester, configuration());
    await page.boot(tester);

    Future<T> run<T>(
      Future<T> command,
      String type,
      Object? payload, [
      Object? result = const <String, Object?>{},
    ]) async {
      await tester.pump();
      expect(page.sent.last.type, type);
      expect(page.sent.last.payload, payload);
      page.answer(type, result);
      return command;
    }

    final seats = await run(
      map.setSelection(<String>['A-1', 'gone']),
      'staff.setSelection',
      <String, Object?>{
        'objects': <String>['A-1', 'gone'],
      },
      <String, Object?>{
        'seats': <Object?>[_seat('A-1')],
      },
    );
    expect(seats.single.label, 'A-1');
    expect(map.selection, seats);
    expect(
      await run(
        map.focusSection('Balcony'),
        'staff.focusSection',
        <String, Object?>{'label': 'Balcony'},
        <String, Object?>{'found': false},
      ),
      isFalse,
    );
    await run(
      map.showObjects(<String>['A-1']),
      'staff.showObjects',
      <String, Object?>{
        'objects': <String>['A-1'],
      },
    );
    await run(
      map.setUnavailableObjects(<String>['A-2'], reason: 'Kept'),
      'staff.setUnavailableObjects',
      <String, Object?>{
        'objects': <String>['A-2'],
        'reason': 'Kept',
      },
    );
    await run(
      map.setMarkedObjects(const <String>[]),
      'staff.setMarkedObjects',
      <String, Object?>{'objects': <String>[]},
    );
    await run(
      map.setCategoryPrices(null),
      'staff.setCategoryPrices',
      <String, Object?>{'prices': null},
    );
    await run(
      map.setCategoryFilter(<String>['stalls']),
      'staff.setCategoryFilter',
      <String, Object?>{
        'categoryKeys': <String>['stalls'],
      },
    );
    await run(
      map.setThemeMode(SeatLayerThemeMode.light),
      'staff.setThemeMode',
      <String, Object?>{'mode': 'light'},
    );
    await run(
      map.setMapInsets(const EdgeInsets.only(right: 380)),
      'staff.setMapInsets',
      <String, Object?>{
        'insets': <String, Object?>{
          'top': 0.0, 'right': 380.0, 'bottom': 0.0, 'left': 0.0, //
        },
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('what is set before the map is ready shows once it is', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    expect(await map.setSelection(<String>['A-1']), isEmpty);
    await map.setMarkedObjects(<String>['A-9']);
    await show(tester, configuration());
    await page.boot(tester);
    await page.answerAll(tester);
    expect(page.commands, <String>[
      'staff.setMarkedObjects',
      'staff.setSelection',
    ]);
    expect(map.selection.single.label, 'A-1');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a page the system closed comes back with the same seats', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    final failures = <String>[];
    await show(
      tester,
      configuration(selectedObjects: <String>['A-1']),
      onLoadError: (error) => failures.add(error.code),
    );
    await page.boot(tester);
    page.evt('staff.selection', <String, Object?>{
      'seats': <Object?>[_seat('A-4'), _seat('A-5')],
    });
    // Asked for as the page went: it is not lost with it.
    unawaited(
      map.setCategoryFilter(<String>['stalls']).catchError((Object _) {}),
    );

    fake.endPage();
    await tester.pump();
    await tester.pump();
    expect(fake.controllersCreated, 2);
    page.reloaded();
    await page.boot(tester);
    await page.answerAll(tester);
    expect(page.commands, <String>[
      'staff.setCategoryFilter',
      'staff.setSelection',
    ]);
    expect(page.last('staff.setSelection').payload, <String, Object?>{
      'objects': <String>['A-4', 'A-5'],
    });
    expect(failures, isEmpty);

    // A page that cannot stay up ends in the app's own words.
    for (var i = 0; i < 2; i += 1) {
      fake.endPage();
      await tester.pump();
      await tester.pump();
    }
    expect(fake.controllersCreated, 3);
    expect(failures, <String>['sl_transport']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a rebuilt widget keeps its page, another event opens its own', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    await show(tester, configuration());
    await page.boot(tester);
    page.evt('staff.selection', <String, Object?>{
      'seats': <Object?>[_seat('A-4')],
    });
    await tester.pump();
    // The app's cart, a new grant: the same map.
    await show(
      tester,
      configuration(
        selectedObjects: <String>['A-4'],
        token: const SeatLayerManageAccessToken(
          token: 'mse_second',
          expiresAt: 1795007200000,
        ),
      ),
    );
    await tester.pump();
    expect(fake.loads, hasLength(1));

    await show(tester, configuration(event: 'ev_other'));
    await tester.pump();
    expect(page.sent.last.type, 'staff.destroy');
    page.answer('staff.destroy', <String, Object?>{'destroyed': true});
    await tester.pump();
    await tester.pump();
    expect(fake.loads, hasLength(2));
    expect(map.selection, isEmpty);
    await page.boot(tester);
    await page.answerAll(tester);
    expect(page.init['config'], containsPair('event', 'ev_other'));
    expect(page.commands, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hands the page a new grant, and says when there is none', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    SeatLayerManageAccessToken? next = const SeatLayerManageAccessToken(
      token: 'mse_second',
      expiresAt: 1795007200000,
    );
    await show(
      tester,
      configuration(
        token: null,
        provider: () => next ?? (throw StateError('signed out')),
      ),
    );
    page.hello();
    await tester.pump();
    expect(page.init['config'], <String, Object?>{
      'event': 'ev_test',
      'manageAccessProvider': true,
    });

    Future<Envelope> ask(String id) async {
      page.evt('access.token.request', <String, Object?>{
        'requestId': id,
        'reason': 'refresh',
      });
      await tester.pump();
      return page.sent.last;
    }

    final given = await ask('access-1');
    expect(given.type, 'access.token.provide');
    expect(given.payload, <String, Object?>{
      'requestId': 'access-1',
      'token': 'mse_second',
      'expiresAt': 1795007200000.0,
    });
    // A buyer's token, and no token at all.
    for (final refused in <SeatLayerManageAccessToken?>[
      const SeatLayerManageAccessToken(token: 'bat_buyer', expiresAt: 1),
      null,
    ]) {
      next = refused;
      final answer = await ask('access-2');
      expect(answer.type, 'access.token.unavailable');
      expect('${answer.payload}', isNot(contains('bat_buyer')));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a renderer without the staff map fails the load', (
    tester,
  ) async {
    map = SeatLayerStaffMapController();
    addTearDown(map.dispose);
    SeatLayerError? failure;
    await show(
      tester,
      configuration(),
      onLoadError: (error) => failure = error,
    );
    page.hello(capabilities: const <String>['season-surface-v1']);
    await tester.pump();
    expect(failure!.requiresAppUpdate, isTrue);
    expect(page.sent.where((e) => e.kind == EnvelopeKind.init), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  test('refuses a configuration that cannot open', () {
    expect(() => configuration(event: ' '), throwsArgumentError);
    expect(() => configuration(token: null), throwsArgumentError);
    expect(
      () => SeatLayerStaffMapConfiguration(
        event: 'ev_test',
        manageAccessToken: _grant,
        maxSelectedObjects: 0,
      ),
      throwsArgumentError,
    );
    // A key of another kind, and never its value in the error.
    try {
      configuration(
        token: const SeatLayerManageAccessToken(
          token: 'sk_live_secret',
          expiresAt: 1,
        ),
      );
      fail('a secret key was taken for a grant');
    } on ArgumentError catch (error) {
      expect('$error', isNot(contains('sk_live_secret')));
    }
    expect('$_grant', isNot(contains('mse_')));
  });
}
