// A seat under an open confirm card is not yet in the buyer's cart.
//
// The runtime has no notion of an unconfirmed selection. `cart.items` in
// `seatlayer.picker.snapshot/1` is built straight from `selection.seats`, so a
// tapped seat is in the cart, the ticket count and the total from the moment
// it is tapped — while the native confirm card is still asking whether the
// buyer wants it. On a real device that read as `1 ticket · €40` on the peek bar
// under the card, with a live Continue behind the scrim.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_accessibility.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_prompt_presentation.dart';
import 'package:seatlayer/src/picker/picker_seat_card_primary.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';
import 'package:seatlayer/src/picker/picker_venue_3d.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Widget _layout() => SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {});

/// The same snapshot, with the runtime reporting where it drew the seat.
///
/// `screenPoint` arrives with `seat-screen-point-v1`; every runtime before it
/// omits the field, which is what [pickerSnapshot] itself still models.
Map<String, Object?> _seatDrawnAt(double x, double y, {int revision = 1}) {
  final snapshot =
      pickerSnapshot(sections: pickerSections(), revision: revision);
  final selection = Map<String, Object?>.from(
    snapshot['selection']! as Map<String, Object?>,
  );
  final seats = (selection['seats']! as List<Object?>)
      .map((seat) => Map<String, Object?>.from(seat! as Map<String, Object?>))
      .toList();
  seats.first['screenPoint'] = <String, Object?>{'x': x, 'y': y};
  selection['seats'] = seats;
  return <String, Object?>{...snapshot, 'selection': selection};
}

/// The same event with the buyer inside the 3D venue.
///
/// [targeted] is what the runtime reports once the camera has arrived at the
/// tapped seat; before that the scene is still diving towards it.
Map<String, Object?> _inVenue3D({bool targeted = true, int revision = 1}) {
  final snapshot =
      pickerSnapshot(sections: pickerSections(), revision: revision);
  final map =
      Map<String, Object?>.from(snapshot['map']! as Map<String, Object?>)
        ..['buyerView'] = 'venue3d'
        ..['view3dTargetSeatId'] = targeted ? 'seat-a-1' : null;
  return <String, Object?>{...snapshot, 'map': map};
}

/// A runtime that draws the scene and reports what the chrome covers.
BundleInfo _venue3DBundle() => nativeChromeBundle(
      capabilities: const <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        'venue-3d-controls-v1',
        'seat-view-v1',
      ],
      commands: const <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.setBuyerView',
        'picker.openSeatView',
      ],
    );

/// Where the map surface starts, in the test surface's own coordinates.
Offset _mapOrigin(WidgetTester tester) => tester.getTopLeft(
      find.byKey(const ValueKey<String>('seatlayer-picker-prompt-transition')),
    );

/// The card's own top edge, in the test surface's coordinates.
double _cardTop(WidgetTester tester) => tester
    .getTopLeft(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
    )
    .dy;

/// The bottom inset the runtime was last told about.
double _reportedBottomInset(FakePickerMap map) {
  final args =
      map.callsTo('picker.setViewportInsets').last.$2! as Map<String, Object?>;
  return (args['bottom']! as num).toDouble();
}

/// Where the glass behind the card leaves the map clear, if anywhere.
Offset? _spotlight(WidgetTester tester) => tester
    .widget<PickerPromptTransition>(find.byType(PickerPromptTransition))
    .anchor;

/// The wrapper that pauses the cart sheet while a seat card is up.
final Finder _sheetPause =
    find.byKey(const ValueKey<String>('seatlayer-picker-sheet-pause'));

AnimatedOpacity _pausedSheet(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(
      find
          .descendant(of: _sheetPause, matching: find.byType(AnimatedOpacity))
          .first,
    );

/// The sheet's one call to action, or null when it is not drawn at all.
///
/// It carries its own label and nothing else: the total is on the line above
/// it, and a foot that states the money twice is how the button ended up
/// being read as a second, different price.
FilledButton? _continueButton(WidgetTester tester) {
  final found = find.byType(FilledButton);
  if (found.evaluate().isEmpty) return null;
  expect(
    find.descendant(of: found.first, matching: find.text('€25')),
    findsNothing,
    reason: 'the total is the foot\'s own line, not the button',
  );
  return tester.widget<FilledButton>(found.first);
}

void main() {
  testWidgets('the peek does not count a seat whose card is still open',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: picker),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    // The card is up, over the seat the buyer just tapped.
    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
    expect(picker.seatAwaitingConfirmation?.label, 'A-1');

    expect(find.text('1 ticket'), findsNothing);
    expect(picker.confirmedTicketCount, 0);
    expect(picker.confirmedCartTotal, 0);
    expect(picker.confirmedCartLines, isEmpty);
  });

  testWidgets('Continue cannot be pressed from behind the card',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: picker),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    expect(picker.canCheckout, isFalse);
    // Either withheld entirely, or offered and disabled — never live.
    expect(_continueButton(tester)?.onPressed, isNull);
  });

  testWidgets('answering the card puts the seat in the cart', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: picker),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    expect(picker.seatAwaitingConfirmation, isNull);
    expect(picker.confirmedTicketCount, 1);
    expect(picker.confirmedCartTotal, 25);
    expect(find.text('1 ticket'), findsOneWidget);
    expect(picker.canCheckout, isTrue);
    expect(_continueButton(tester)?.onPressed, isNotNull);
  });

  testWidgets('the card says "Added", and then its ticket flies to the cart',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: picker),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);
    final card =
        find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));

    await tester.tap(find.text('Add seat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // In the cart since the press, and the card is still there to say so.
    expect(picker.confirmedTicketCount, 1);
    expect(find.text('Added'), findsOneWidget);
    expect(find.byType(PickerFlyingSeat), findsNothing);

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(find.byType(PickerFlyingSeat), findsOneWidget);
    expect(picker.cartLanding, isTrue);
    expect(picker.addedSeat, isNull);

    await pumpToRest(tester);
    expect(card, findsNothing);
    expect(find.byType(PickerFlyingSeat), findsNothing);
    expect(picker.cartLanding, isFalse);
  });

  testWidgets('a second seat under a card leaves the first one counted',
      (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, _layout(), controller: picker),
    );
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);
    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    // The buyer taps a second seat: one agreed to, one still being asked.
    map.emit(snapshotWithTicketCount(2, revision: 5));
    await pumpToRest(tester);

    expect(picker.seatAwaitingConfirmation?.label, 'A-2');
    expect(picker.confirmedTicketCount, 1);
    expect(picker.confirmedCartTotal, 25);
    expect(
      picker.confirmedCartLines.single.label,
      'A-1',
      reason: 'the pending line is matched off, not the whole cart',
    );
  });

  testWidgets('tapping the map around the card gives the seat back', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    // Beside the card, inside its gutter: still the venue, still a way out.
    await tester.tapAt(Offset(6, _mapOrigin(tester).dy + 200));
    await pumpToRest(tester);

    expect(
      map.callsTo('picker.removeCartLine').map((call) => call.$2),
      <Object?>[
        <String, Object?>{'label': 'A-1'},
      ],
    );
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
  });

  testWidgets('the map goes behind glass, with the seat left in the clear', (
    tester,
  ) async {
    // The card rests over a map that is otherwise fully legible, so the moment
    // of decision competed with several thousand other seats. The glass
    // quiets the map; the hole is what keeps this a spotlight rather than a
    // curtain — the buyer is being asked about one seat and can still see it.
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(_seatDrawnAt(195, 300));
    await pumpToRest(tester);

    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
    expect(find.byType(PickerSpotlightGlass), findsOneWidget);
    // The map is blurred in rings around the seat, none of which reaches
    // into the clear circle.
    final blur = find.byType(PickerSpotlightBlur);
    expect(
      find.descendant(of: blur, matching: find.byType(BackdropFilter)),
      findsNWidgets(3),
    );
    for (final ring in tester.widgetList<ClipPath>(
      find.descendant(of: blur, matching: find.byType(ClipPath)),
    )) {
      final area = ring.clipper!.getClip(tester.getSize(blur));
      expect(area.contains(const Offset(195, 300)), isFalse);
      expect(
        area.contains(const Offset(
            195 + SeatLayerSizeTokens.confirmScrimClearRadius - 1, 300)),
        isFalse,
      );
    }
    // The hole is a mask over the veil, not a second painted circle.
    expect(find.byType(ShaderMask), findsWidgets);

    // And it must not eat the way out: a press over the glass still reaches
    // the map underneath, exactly as a press on bare map does.
    await tester.tapAt(Offset(6, _mapOrigin(tester).dy + 200));
    await pumpToRest(tester);
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    // With the card gone nothing is left blurred.
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('without a round blur the veil stands alone', (tester) async {
    // On iOS a blur over the map cannot keep a round hole clear.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout()));
    map.emit(_seatDrawnAt(195, 300));
    await pumpToRest(tester);

    expect(find.byType(PickerSpotlightGlass), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the clear hole is as large as the design draws it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final root = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 700)),
          child: RepaintBoundary(
            key: root,
            child: const ColoredBox(
              color: Color(0xFFFFFFFF),
              child: PickerSpotlightGlass(at: Offset(195, 300)),
            ),
          ),
        ),
      ),
    );
    final boundary =
        root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    int lightAt(int x, int y) => pixels!.getUint8((y * 390 + x) * 4);
    const full = 1 - SeatLayerOpacityTokens.confirmScrim;
    const clear = SeatLayerSizeTokens.confirmScrimClearRadius;
    const feather = SeatLayerSizeTokens.confirmScrimFeatherRadius;
    for (final (dx, dy) in const <(int, int)>[
      (1, 0),
      (-1, 0),
      (0, 1),
      (0, -1)
    ]) {
      int at(double r) =>
          lightAt(195 + (dx * r).round(), 300 + (dy * r).round());
      expect(at(0), 255);
      expect(at(clear - 3), closeTo(255, 2));
      expect(at((clear + feather) / 2), closeTo(255 * (1 + full) / 2, 6));
      expect(at(feather + 3), closeTo(255 * full, 2));
    }
  });

  testWidgets('the card rests in one place whatever seat is tapped', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));

    // The invariant neither the sliding card nor the two homes could keep:
    // Cancel and Add seat are under the same pixels for every seat on the
    // map, high or low. The card does not move to the seat; the map moves out
    // from under the card.
    final tops = <double>{};
    var revision = 0;
    for (final y in <double>[40, 200, 300, 420, 520, 600]) {
      map.emit(_seatDrawnAt(195, y, revision: ++revision));
      await pumpToRest(tester);
      tops.add(_cardTop(tester));
    }
    expect(tops, hasLength(1));

    // And that one place is the foot of the screen, over the cart.
    final card = tester.getRect(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
    );
    expect(card.bottom, phoneSize.height);
    expect(card.width, phoneSize.width);
  });

  testWidgets('the sheet is part of the band the runtime frames above', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    // A card with enough to say to reach past the cart it stands on.
    final asked = _seatDrawnAt(195, 520);
    final selection = asked['selection']! as Map<String, Object?>;
    ((selection['seats']! as List<Object?>).first!
        as Map<String, Object?>)['accessibility'] = <String>[
      'companion',
      'hearing'
    ];
    map.emit(asked);
    await pumpToRest(tester);

    // Everything from the foot of the map, which ends where the cart begins,
    // up to the daylight above the card, so a fit or a focus glide lands the
    // seat in the band the buyer can read rather than behind the card asking
    // about it.
    final foot = tester.getRect(_sheetPause).top;
    final withCard = _reportedBottomInset(map);
    expect(
      withCard,
      closeTo(
        foot - _cardTop(tester) + SeatLayerSizeTokens.confirmCardSeatGap,
        .01,
      ),
    );

    // And the band is given back the moment the question is answered.
    await tester.tap(find.byTooltip('Cancel'));
    await pumpToRest(tester);
    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    expect(_reportedBottomInset(map), lessThan(withCard));
  });

  testWidgets('the spotlight follows the seat the map moved', (tester) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(_seatDrawnAt(195, 520));
    await pumpToRest(tester);
    expect(_spotlight(tester), const Offset(195, 520));

    // Reporting the sheet's band re-frames the map underneath it, so the seat
    // is drawn somewhere else and the next snapshot says where. The hole in
    // the glass is cut in map coordinates, so it has to follow.
    map.emit(_seatDrawnAt(195, 210, revision: 2));
    await pumpToRest(tester);
    expect(_spotlight(tester), const Offset(195, 210));
  });

  testWidgets('the cart sheet is paused while the card is asking', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    // Faded rather than hidden — what is already in the cart is context for
    // the seat being decided on — and out of reach, so nothing under the card
    // can answer the question the card is asking.
    expect(_pausedSheet(tester).opacity, .58);
    expect(
      tester
          .widget<IgnorePointer>(
            find
                .descendant(
                    of: _sheetPause, matching: find.byType(IgnorePointer))
                .first,
          )
          .ignoring,
      isTrue,
    );

    await tester.tap(find.byTooltip('Cancel'));
    await pumpToRest(tester);

    expect(_pausedSheet(tester).opacity, 1);
  });

  testWidgets('a runtime that never says where the seat is points at nothing', (
    tester,
  ) async {
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(pickerSnapshot(sections: pickerSections()));
    await pumpToRest(tester);

    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
    expect(_spotlight(tester), isNull);
  });

  testWidgets('the scene gets the card on the tap, before and after the dive',
      (tester) async {
    final map = FakePickerMap(bundle: _venue3DBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    // Still travelling: nothing to ask about yet.
    map.emit(_inVenue3D(targeted: false));
    await pumpToRest(tester);
    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);

    map.emit(_inVenue3D(revision: 3));
    await pumpToRest(tester);
    expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
    // Its own action, and no spotlight: in the scene the seat is the picture.
    // The chip prints the short word; the sentence is what is spoken. The
    // scene's own deck carries the same words, so this looks on the card.
    expect(
      find.descendant(
        of: find.byType(SeatLayerConfirmCard),
        matching: find.text('View from here'),
      ),
      findsOneWidget,
    );
    expect(_spotlight(tester), isNull);

    // The controls at the foot leave while the card asks, and it takes their
    // place: they lay right under it and named the same seat a second time.
    final deck = find.descendant(
      of: find.byType(SeatLayerVenue3D),
      matching: find.byIcon(Icons.filter_center_focus_rounded),
    );
    double deckOpacity() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: deck,
            matching: find.descendant(
              of: find.byType(PickerControlsWhileAsking),
              matching: find.byType(AnimatedOpacity),
            ),
          ),
        )
        .opacity;
    expect(deckOpacity(), 0);
    expect(deck.hitTestable(), findsNothing);
    final card = tester.getRect(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface')),
    );
    expect(card.bottom, phoneSize.height);

    // Answered, the way between seats is back.
    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);
    expect(deckOpacity(), 1);
    expect(deck.hitTestable(), findsOneWidget);
  });

  testWidgets('the card never moves the band the runtime frames against',
      (tester) async {
    final map = FakePickerMap(bundle: _venue3DBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    useFakeWebViewPlatform();
    usePhoneSurface(tester);

    await tester.pumpWidget(pickerHarness(map, _layout(), controller: picker));
    map.emit(_inVenue3D());
    await pumpToRest(tester);
    final withCard = map.callsTo('picker.setViewportInsets').last.$2;

    // The card is transient chrome: answering it leaves the scene's own bands
    // exactly where the runtime already framed against them.
    await tester.tap(find.text('Add seat'));
    await pumpToRest(tester);

    expect(find.byType(SeatLayerConfirmCard), findsNothing);
    expect(map.callsTo('picker.setViewportInsets').last.$2, withCard);
  });

  testWidgets('opening the accessibility sheet takes a pending card down',
      (tester) async {
    // Seen on a device: the sheet came up OVER an unanswered seat card, which
    // sat behind it dimmed — a question the buyer could neither read nor
    // answer, still holding the seat. Only one decision surface may have the
    // screen: the web picker clears them all before another goes up
    // (`SeatPicker.clearDecisionSurfaces`), and here the seat goes back the
    // way the card's own Cancel gives it back.
    //
    // Composed rather than through the phone layout, because that layout puts
    // its scrim over the map controls and the button cannot be reached there
    // at all. The hook belongs to the sheet, and this is where it is asked.
    final map = FakePickerMap(
      bundle: accessibilityFocusBundle(focus: false, counts: false),
    );
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const Align(
          alignment: Alignment.bottomLeft,
          child: SeatLayerPickerAccessibilityFilters(compact: true),
        ),
        controller: picker,
      ),
    );
    map.emit(
      pickerSnapshot(accessNeeds: <Object?>[accessNeed('wheelchair', 4)]),
    );
    await tester.pumpAndSettle();

    // A card is up over the seat the buyer just tapped, as the chrome that
    // draws one reports.
    picker.setConfirmCardSeat(picker.state.selection.single);
    expect(picker.seatAwaitingConfirmation?.label, 'A-1');

    await tester.tap(find.byIcon(Icons.accessible_forward_rounded));
    await tester.pumpAndSettle();

    expect(
      map.callsTo('picker.removeCartLine').single.$2,
      <String, Object?>{'label': 'A-1'},
      reason: 'the seat is given back, not left held under the sheet',
    );
    expect(
      picker.seatAwaitingConfirmation,
      isNull,
      reason: 'the card is answered for, so no chrome draws it again',
    );
    expect(find.text('Accessibility and view'), findsOneWidget);
  });

  testWidgets('a composed layout that asks nothing keeps the seat counted',
      (tester) async {
    // The suppression belongs to whichever chrome is actually asking. A host
    // that places the cart sheet with no confirm card must not lose the seat.
    final map = FakePickerMap(bundle: nativeChromeBundle());
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(map, const SizedBox.shrink(), controller: picker),
    );
    map.emit(pickerSnapshot());
    await pumpToRest(tester);

    expect(picker.seatAwaitingConfirmation, isNull);
    expect(picker.confirmedTicketCount, 1);
    expect(picker.canCheckout, isTrue);
  });
}
