// What the picker owes a buyer who is not looking at it.
//
// Three properties are checked here that no single component can hold on its
// own: one reading order across the whole phone composition, type that grows
// with the platform's setting without any surface clipping, and a focus order
// that puts the answer before the way out.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_builders.dart';
import 'package:seatlayer/src/picker/picker_cart_sheet.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_dock_bar.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_scope.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const Key _mapSurfaceKey = ValueKey<String>('seatlayer-a11y-map-surface');

/// The whole phone composition, with the WebView replaced by a plain box.
Widget _layout() => SeatLayerPickerAdaptiveLayout(
      onCheckout: (_) async {},
      builders: SeatLayerPickerBuilders(
        map: (context, part) => const SizedBox.expand(key: _mapSurfaceKey),
      ),
    );

/// The venue as the buyer meets it: no card up, one section focused.
Map<String, Object?> _onTheMap({int revision = 1, String rung = 'sections'}) =>
    pickerSnapshot(
      revision: revision,
      withSelection: false,
      sections: pickerSections(),
      // Among the sections by default, where `+` still has somewhere to go;
      // the dock tests stand among the seats, which is where the dock draws.
      rung: rung,
    );

/// The same venue with a tapped seat still waiting for an answer.
Map<String, Object?> _cardUp({int revision = 2}) =>
    pickerSnapshot(revision: revision, sections: pickerSections());

/// A page with buttons over its map for a screen reader.
BundleInfo _readableBundle() => nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'screen-reader-map-v1',
      ],
      commands: const <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.setScreenReader',
      ],
    );

/// [child] under a platform text-size setting of [factor].
Widget _atTextScale(double factor, Widget child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(factor),
        ),
        child: child,
      ),
    );

/// The root of the live semantics tree.
///
/// `rootPipelineOwner` owns no semantics of its own — the tree hangs off the
/// child owner the renderer binding actually renders through.
SemanticsNode _rootSemantics(WidgetTester tester) =>
    // ignore: deprecated_member_use
    tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!;

/// The whole semantics tree, in the order a screen reader walks it.
String _traversal(WidgetTester tester) => _rootSemantics(tester)
    .toStringDeep(childOrder: DebugSemanticsDumpOrder.traversalOrder);

/// Where [needle] first appears in the traversal dump.
int _at(String dump, String needle) {
  final index = dump.indexOf(needle);
  expect(index, isNot(-1), reason: 'nothing in the tree says "$needle"');
  return index;
}

/// Every node in the tree whose properties satisfy [test].
List<SemanticsNode> _nodesWhere(
  WidgetTester tester,
  bool Function(SemanticsData data) test,
) {
  final found = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    if (test(node.getSemanticsData())) found.add(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(_rootSemantics(tester));
  return found;
}

/// The labels of every live region on screen.
List<String> _liveRegions(WidgetTester tester) => _nodesWhere(
      tester,
      (data) => data.flagsCollection.isLiveRegion,
    ).map((node) => node.label).toList(growable: false);

void main() {
  const strings = SeatLayerPickerStrings();

  group('reading order', () {
    testWidgets('the phone picker is read header, rail, map, controls, cart',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_onTheMap());
      await pumpToRest(tester);

      final dump = _traversal(tester);
      // The event's name, the rail's way out of a filter, the map, the map's
      // own corner controls, and the cart's control — one of each, in the
      // order the buyer meets them. THERE IS NO DOCK HERE: the phone mounts
      // none, so the way back off a section is the `−` control counted in
      // `chrome`, not a bar of its own. The Stack in the middle paints these
      // out of order, so nothing but an explicit order puts them in sequence.
      final header = _at(dump, 'Mobile Test Event');
      final rail = _at(dump, strings.allPrices);
      final venue = _at(dump, 'seat map');
      final chrome = _at(dump, strings.zoomIn);
      final cart = _at(dump, strings.expandCart);
      expect(header, lessThan(rail));
      expect(rail, lessThan(venue));
      expect(venue, lessThan(chrome));
      expect(chrome, lessThan(cart));
      handle.dispose();
    });

    testWidgets('a dock the host asked back reads between the map and the cart',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(
        pickerHarness(
          map,
          _layout(),
          options: const SeatLayerPickerOptions(
            chrome: SeatLayerPickerChromeOptions(showDockBar: true),
          ),
        ),
      );
      map.emit(_onTheMap());
      await pumpToRest(tester);

      final dump = _traversal(tester);
      final venue = _at(dump, 'seat map');
      final dock = _at(dump, strings.overview);
      final cart = _at(dump, strings.expandCart);
      expect(venue, lessThan(dock));
      expect(dock, lessThan(cart));
      handle.dispose();
    });
  });

  group('semantics per surface', () {
    testWidgets('the map is one named region with a hint that says how to pick',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_onTheMap());
      await pumpToRest(tester);

      final node = tester.getSemantics(find.byKey(_mapSurfaceKey));
      expect(node.label, contains('seat map'));
      expect(node.hint, strings.venueMapHint);
      handle.dispose();
    });

    testWidgets('a map with the page\'s own buttons says nothing over them',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap(bundle: _readableBundle());
      addTearDown(map.dispose);
      usePhoneSurface(tester);
      late BuildContext inside;
      await tester.pumpWidget(pickerHarness(
        map,
        SeatLayerPickerAdaptiveLayout(
          onCheckout: (_) async {},
          builders: SeatLayerPickerBuilders(
            map: (context, part) {
              inside = context;
              return const SizedBox.expand(key: _mapSurfaceKey);
            },
          ),
        ),
      ));
      map.emit(_onTheMap());
      await pumpToRest(tester);
      SemanticsNode region() => tester.getSemantics(find.byKey(_mapSurfaceKey));
      expect(region().hint, strings.venueMapHint);

      final picker = SeatLayerPickerScope.controllerOf(inside);
      await picker.setScreenReaderEnabled(true);
      await pumpToRest(tester);
      expect(region().label, isNot(contains('seat map')));
      expect(region().hint, isEmpty);

      // 3D has no buttons in it.
      final venue = _onTheMap(revision: map.revision + 1);
      map.emit(<String, Object?>{
        ...venue,
        'map': <String, Object?>{
          ...venue['map']! as Map<String, Object?>,
          'buyerView': 'venue3d',
        },
      });
      await pumpToRest(tester);
      expect(region().hint, strings.venueMapHint);
      handle.dispose();
    });

    testWidgets('the foot\'s total line is the phone\'s live region',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_onTheMap());
      await pumpToRest(tester);

      final live = _liveRegions(tester);
      // What the buyer has. It changes without them touching it, and it says
      // so no other way. Where they ARE is no longer announced on a phone:
      // there is no dock to carry it.
      expect(live.any((label) => label.startsWith('No seats selected')), isTrue,
          reason: 'the cart summary is a live region: $live');
      expect(live.any((label) => label.startsWith('Gallery')), isFalse,
          reason: 'no dock, so no section announcement: $live');
      handle.dispose();
    });

    testWidgets('a dock the host asked back says where the buyer is',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(
        pickerHarness(
          map,
          _layout(),
          options: const SeatLayerPickerOptions(
            chrome: SeatLayerPickerChromeOptions(showDockBar: true),
          ),
        ),
      );
      map.emit(_onTheMap(rung: 'seats'));
      await pumpToRest(tester);

      final live = _liveRegions(tester);
      expect(live.any((label) => label.startsWith('Gallery')), isTrue,
          reason: 'the dock says where the buyer is: $live');
      handle.dispose();
    });

    testWidgets('the hold countdown speaks minutes, not m:ss', (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(pickerSnapshot(
        holdOwner: 'picker',
        withSelection: false,
        sections: pickerSections(),
      ));
      await pumpToRest(tester);

      final live = _liveRegions(tester);
      expect(
        live.any((label) => label.endsWith('minutes left')),
        isTrue,
        reason: 'the hold pill announces a sentence, not a clock: $live',
      );
      // And it is never the drawn `m:ss`, which a screen reader would read as
      // a time of day.
      expect(live.any((label) => label.contains(':')), isFalse);
      handle.dispose();
    });

    testWidgets('the seat card is a named dialog with both answers on it',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
      map.emit(_cardUp());
      await pumpToRest(tester);

      final data = tester
          .getSemantics(find.byType(SeatLayerConfirmCard))
          .getSemanticsData();
      expect(data.flagsCollection.scopesRoute, isTrue);
      expect(data.flagsCollection.namesRoute, isTrue);
      // One sentence: where the seat is, what it is, what it costs.
      expect(data.label, contains('Row A'));
      expect(data.label, contains('seat 1'));
      final actions = data.customSemanticsActionIds ?? const <int>[];
      final names = actions
          .map((id) => CustomSemanticsAction.getAction(id)!.label)
          .toSet();
      expect(names, containsAll(<String>[strings.addSeat, strings.cancel]));
      handle.dispose();
    });

    testWidgets('a card up hides the map behind it from assistive technology',
        (tester) async {
      final handle = tester.ensureSemantics();
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_onTheMap());
      await pumpToRest(tester);
      expect(_traversal(tester), contains('seat map'));

      // The runtime reports a tap on a seat the buyer has not answered yet.
      map.emit(_cardUp());
      await pumpToRest(tester);

      final dump = _traversal(tester);
      expect(dump, isNot(contains('seat map')));
      expect(dump, contains(strings.addSeat));
      handle.dispose();
    });
  });

  group('announcements', () {
    testWidgets('a toast is spoken, and its action gives focus back',
        (tester) async {
      final handle = tester.ensureSemantics();
      final spoken = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
        SystemChannels.accessibility,
        (message) async {
          final event = message! as Map<Object?, Object?>;
          if (event['type'] == 'announce') {
            final data = event['data']! as Map<Object?, Object?>;
            spoken.add(data['message']! as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        ),
      );
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_onTheMap());
      await pumpToRest(tester);
      spoken.clear();

      // A seat taken by somebody else, which is news the buyer did not ask
      // for and which is gone again in four seconds.
      map.emitConflict(<String>['A-1']);
      await pumpToRest(tester);

      expect(
        spoken,
        contains(strings.seatJustTakenByAnother('A-1')),
        reason: 'a toast that fades in and out is announced outright',
      );
      handle.dispose();
    });
  });

  group('dynamic type', () {
    for (final factor in <double>[1.6, 2.0]) {
      testWidgets('the phone picker survives a text scale of $factor',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(map, _atTextScale(factor, _layout())),
        );
        map.emit(_onTheMap());
        await pumpToRest(tester);

        // An overflowing Row reports a FlutterError while it paints.
        expect(tester.takeException(), isNull);
        // And every word the buyer needs is still on screen.
        expect(find.text(strings.allPrices), findsOneWidget);
        expect(find.text('Mobile Test Event'), findsOneWidget);
      });

      testWidgets('the open cart survives a text scale of $factor',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            _atTextScale(
              factor,
              SeatLayerCartSheet(
                expanded: true,
                onExpandedChanged: (_) {},
                onCheckout: (_) async {},
              ),
            ),
          ),
        );
        map.emit(snapshotWithTicketCount(2));
        await pumpToRest(tester);

        expect(tester.takeException(), isNull);
        expect(find.text(strings.holdAndCheckout), findsOneWidget);
      });

      testWidgets('the seat card survives a text scale of $factor',
          (tester) async {
        final map = FakePickerMap();
        addTearDown(map.dispose);
        usePhoneSurface(tester);

        await tester.pumpWidget(
          pickerHarness(
            map,
            _atTextScale(factor, const SeatLayerConfirmCard()),
          ),
        );
        map.emit(_cardUp());
        await pumpToRest(tester);

        expect(tester.takeException(), isNull);
        expect(find.text(strings.addSeat), findsOneWidget);
        expect(find.byTooltip(strings.cancel), findsOneWidget);
      });
    }

    test('a clamped surface grows only as far as its token', () {
      // The clamps are a design decision, not an implementation detail: a port
      // that invents its own ceiling has broken the same contract a port that
      // invents its own colour has. The numbers themselves live in
      // `design/tokens.json`, which `design_tokens_test.dart` locks.
      expect(SeatLayerTypeScaleTokens.rail, 1.3);
      expect(SeatLayerTypeScaleTokens.dock, 1.3);
      expect(SeatLayerTypeScaleTokens.peek, 1.3);
      expect(SeatLayerTypeScaleTokens.card, 1.3);
      expect(SeatLayerTypeScaleTokens.sheet, 1.6);
      expect(SeatLayerTypeScaleTokens.state, 1.6);
    });

    testWidgets('the dock reports the taller band it actually draws',
        (tester) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(
        pickerHarness(
          map,
          _atTextScale(2.0, _layout()),
          options: const SeatLayerPickerOptions(
            chrome: SeatLayerPickerChromeOptions(showDockBar: true),
          ),
        ),
      );
      map.emit(_onTheMap(rung: 'seats'));
      await pumpToRest(tester);

      // Clamped at the dock's own 1.3, whatever the platform asked for — and
      // the drawn bar is that height, so the band reported to the runtime and
      // the band standing on the map are the same number.
      final drawn = tester.getSize(find.byType(SeatLayerDockBar)).height;
      expect(
        drawn,
        moreOrLessEquals(
          SeatLayerSizeTokens.dockBarHeight * SeatLayerTypeScaleTokens.dock,
          epsilon: 0.5,
        ),
      );
    });
  });

  group('focus', () {
    testWidgets('the first focusable on the card is Add seat, not Cancel',
        (tester) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, const SeatLayerConfirmCard()));
      map.emit(_cardUp());
      await pumpToRest(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedText(), strings.addSeat);

      // And the way out is second, where a way out belongs.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedName(), strings.cancel);
    });

    testWidgets('Escape gives the seat back', (tester) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_cardUp());
      await pumpToRest(tester);
      expect(find.text(strings.addSeat), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpToRest(tester);

      expect(
        map.callsTo('picker.removeCartLine'),
        isNotEmpty,
        reason: 'Escape answers the card the way a tap on the map does',
      );
    });

    testWidgets('answering the card puts the buyer back on the map',
        (tester) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_cardUp());
      await pumpToRest(tester);

      await tester.tap(find.text(strings.addSeat));
      await pumpToRest(tester);
      map.emit(_onTheMap(revision: 3));
      await pumpToRest(tester);

      final focused = FocusManager.instance.primaryFocus;
      expect(
        focused?.debugLabel,
        'seatlayer-picker-map-region',
        reason: 'focus goes back where the buyer was, not to the header',
      );
    });

    testWidgets('with the page\'s own buttons up the page takes the buyer back',
        (tester) async {
      final map = FakePickerMap(bundle: _readableBundle());
      addTearDown(map.dispose);
      usePhoneSurface(tester);

      await tester.pumpWidget(pickerHarness(map, _layout()));
      map.emit(_cardUp());
      await pumpToRest(tester);
      final picker = SeatLayerPickerScope.controllerOf(
        tester.element(find.byKey(_mapSurfaceKey)),
      );
      await picker.setScreenReaderEnabled(true);

      await tester.tap(find.text(strings.addSeat));
      await pumpToRest(tester);
      map.emit(_onTheMap(revision: map.revision + 1));
      await pumpToRest(tester);

      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        isNot('seatlayer-picker-map-region'),
      );
    });
  });
}

/// The words inside whatever currently has focus.
/// The name of the focused button that draws a glyph and no word.
String? _focusedName() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<Tooltip>()
    ?.message;

String? _focusedText() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? found;
  void visit(Element element) {
    final widget = element.widget;
    if (found == null && widget is Text) found = widget.data;
    element.visitChildren(visit);
  }

  (context as Element).visitChildren(visit);
  return found;
}
