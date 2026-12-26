import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_internal.dart';
import 'picker_list_view.dart';
import 'picker_map_controls.dart';
import 'picker_camera_actions.dart';
import 'picker_pressed_through_card.dart';
import 'picker_strings.dart';
import 'picker_models.dart';
import 'picker_venue_places.dart';
import 'picker_motion.dart';
import 'picker_prompt_presentation.dart';
import 'picker_seat_card_parts.dart' show pickerTextWidth;
import 'picker_seat_identity.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';

/// How far the scene's chrome stands off the picture's edges.
const double _anchorInset = SeatLayerSizeTokens.mapAnchorInset;

/// The gap between two chips on the seat deck.
const double _chipGap = 6;

/// The least width of the deck's chip with a word. Under it the word would be
/// too small to read, and the deck scrolls instead.
const double _actionFloor = 112;

/// `.03em` of tracking, expressed in points against each size that carries it.
const double _backTracking = SeatLayerSizeTokens.immersiveBackFontSize * 0.03;
const double _captionTracking =
    SeatLayerSizeTokens.immersiveCaptionFontSize * 0.03;

/// The chrome drawn over the immersive venue scene.
///
/// The scene itself is the venue map; this is everything around it — where the
/// buyer is sitting, how to move a seat either way, how to look at the whole
/// venue, and how to get back to the map. It adopts the dark palette whatever
/// the resolved theme mode is, because white chrome over a dark venue reads as
/// a mistake rather than as a choice.
///
/// Renders nothing until the snapshot says the scene is up, so it can be
/// placed unconditionally over the map.
class SeatLayerVenue3D extends StatelessWidget {
  /// Creates the immersive chrome.
  const SeatLayerVenue3D({
    super.key,
    this.onBackToVenue,
    this.topInset = 10,
    this.bottomInset = 10,
    this.cardAsking = false,
    this.showSceneControls = true,
  });

  /// Replaces the built-in return from a seat target to the 3D venue.
  final VoidCallback? onBackToVenue;

  /// Space to leave at the top, clear of the header.
  final double topInset;

  /// Space to leave at the bottom, clear of the cart sheet.
  final double bottomInset;

  /// Whether a seat card is up. The controls at the foot of the scene leave
  /// for as long as it asks: the card stands there, and names the seat itself.
  final bool cardAsking;

  /// Whether the zoom buttons stand at the foot of the scene while no seat is
  /// the target.
  ///
  /// False where `SeatLayerPickerMapControls` is on the same map: they stand
  /// over the scene themselves, and two sets of zoom buttons are one too many.
  /// With a page that does not name the scene's places they do not, and the
  /// buttons stay.
  final bool showSceneControls;

  /// How tall `‹ Back to venue` is.
  ///
  /// Published so a host stacking its own chrome under the scene's way back —
  /// the turnkey layout stacks the test-mode badge there — measures the same
  /// pill this widget draws instead of repeating a number.
  static const double backPillHeight =
      SeatLayerSizeTokens.immersiveBackPillHeight;

  /// How tall the caption chip naming the buyer's seat is.
  static const double captionChipHeight = 28;

  /// The gap between the caption chip and the control row below it.
  static const double captionGap = SeatLayerSizeTokens.mapAnchorGap;

  /// How tall the seat deck at the bottom of the scene is.
  ///
  /// The chips are always there; the caption chip only once the buyer is
  /// sitting in a seat, where it names the seat directly above the controls
  /// that move between them. Published so the layout can report the band this
  /// chrome stands on without repeating either number.
  static double seatDeckHeight({required bool seated}) =>
      (seated ? captionChipHeight + captionGap : 0) +
      SeatLayerSizeTokens.minimumHitTarget;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final map = state.snapshot?.map;
    final active =
        (map?.isVenue3D ?? false) && controller.seatView?.hasContent != true;
    final targeted = map?.view3DTargetSeatId != null;
    final returnsTo = map?.view3DReturnsTo;
    final theme = seatLayerPickerThemeOf(context).immersive;
    final strings = SeatLayerPickerScope.stringsOf(context);
    final back = state.isBusy
        ? null
        : onBackToVenue ??
            (returnsTo != null
                ? controller.stepBackInList
                : () => ignorePickerAction(
                      controller.setBuyerView(
                        SeatLayerBuyerView.venue3D,
                        resetView: true,
                      ),
                    ));

    return IgnorePointer(
      ignoring: !active,
      child: AnimatedOpacity(
        duration: SeatLayerPickerMotion.of(
          context,
          SeatLayerPickerMotion.immersive,
        ),
        curve: SeatLayerPickerMotion.easeEnter,
        opacity: active ? 1 : 0,
        child: !active
            ? const SizedBox.expand()
            : Stack(
                children: <Widget>[
                  // One row across the scene's top: the way back at the
                  // start, the Rotate / Move pair at the end, and the pair
                  // given only the room the way back leaves it.
                  Positioned.fill(
                    child: CustomMultiChildLayout(
                      delegate: _SceneTopRowLayout(
                        top: topInset,
                        textDirection: Directionality.of(context),
                      ),
                      children: <Widget>[
                        if (targeted)
                          LayoutId(
                            id: _SceneTopSlot.back,
                            child: SeatLayerTypeScale.rail(
                              child: PickerPressedThroughCard(
                                onPressed: back,
                                child: _BackPill(
                                  label: returnsTo == null
                                      ? strings.backToVenue
                                      : strings.back,
                                  onPressed: back,
                                ),
                              ),
                            ),
                          ),
                        LayoutId(
                          id: _SceneTopSlot.pair,
                          child: const SeatLayerPicker3DNavigationModeButton(),
                        ),
                      ],
                    ),
                  ),
                  if (targeted || showSceneControls || map?.scenePlaces == null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: bottomInset,
                      child: PickerControlsWhileAsking(
                        asking: cardAsking,
                        child: SeatLayerTypeScale.rail(
                            child: _SeatDeck(theme: theme)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

enum _SceneTopSlot { back, pair }

/// The scene's top row: the back pill at the start edge, at its own width,
/// and the Rotate / Move pair at the end edge in whatever room is left.
///
/// The pair used to be laid out with no bound at all, so at a large text size
/// it ran off a phone's edge. Bounded, it draws its glyphs instead of its
/// words when the words do not fit — and never narrower than its two glyph
/// halves, so it cannot be squeezed out of existence.
class _SceneTopRowLayout extends MultiChildLayoutDelegate {
  _SceneTopRowLayout({required this.top, required this.textDirection});

  final double top;
  final TextDirection textDirection;

  static const double _pairFloor = 2 * SeatLayerSizeTokens.minimumHitTarget +
      2 * SeatLayerSizeTokens.immersiveModePairPadding;

  @override
  void performLayout(Size size) {
    final rtl = textDirection == TextDirection.rtl;
    var taken = 0.0;
    if (hasChild(_SceneTopSlot.back)) {
      final back = layoutChild(_SceneTopSlot.back, const BoxConstraints());
      positionChild(
        _SceneTopSlot.back,
        Offset(
            rtl ? size.width - _anchorInset - back.width : _anchorInset, top),
      );
      taken = back.width + SeatLayerSizeTokens.mapAnchorGap;
    }
    if (hasChild(_SceneTopSlot.pair)) {
      final room = size.width - 2 * _anchorInset - taken;
      final pair = layoutChild(
        _SceneTopSlot.pair,
        BoxConstraints(maxWidth: room < _pairFloor ? _pairFloor : room),
      );
      positionChild(
        _SceneTopSlot.pair,
        Offset(
            rtl ? _anchorInset : size.width - _anchorInset - pair.width, top),
      );
    }
  }

  @override
  bool shouldRelayout(_SceneTopRowLayout oldDelegate) =>
      top != oldDelegate.top || textDirection != oldDelegate.textDirection;
}

class _SeatDeck extends StatelessWidget {
  const _SeatDeck({required this.theme});

  final SeatLayerResolvedPickerTheme theme;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final strings = SeatLayerPickerScope.stringsOf(context);
    final seats = state.selection;
    final snapshot = state.snapshot!;
    final map = snapshot.map;
    final targetId = map.view3DTargetSeatId;
    final index =
        targetId == null ? -1 : seats.indexWhere((seat) => seat.id == targetId);
    final targeted = targetId != null;
    final previousSeatId = map.reportsView3DPosition
        ? map.view3DPreviousSeatId
        : index > 0
            ? seats[index - 1].id
            : null;
    final nextSeatId = map.reportsView3DPosition
        ? map.view3DNextSeatId
        : index >= 0 && index < seats.length - 1
            ? seats[index + 1].id
            : null;
    final busy = state.isBusy;
    final bundle = controller.mapController.bundleInfo;
    bool supports3DCommand(String command) =>
        bundle?.supportsCapability('venue-3d-controls-v1') == true &&
        bundle?.supportsCommand(command) == true;
    final seatViewAvailable = targeted &&
        snapshot.capabilities.contains('seatView') &&
        bundle?.supportsCapability('seat-view-v1') == true &&
        bundle?.supportsCommand('picker.openSeatView') == true;
    final controls = <Widget>[
      if (targeted) ...<Widget>[
        _ImmersiveIcon(
          theme: theme,
          icon: Icons.chevron_left_rounded,
          tooltip: strings.previousSeat,
          onPressed: previousSeatId == null || busy
              ? null
              : () => _sit(controller, previousSeatId),
        ),
        if (seatViewAvailable)
          _ImmersiveAction(
            theme: theme,
            icon: Icons.threesixty_rounded,
            label: strings.viewFromHere,
            onPressed: busy
                ? null
                : () => ignorePickerAction(
                      controller.openSeatViewById(targetId),
                    ),
          ),
        _ImmersiveIcon(
          theme: theme,
          icon: Icons.chevron_right_rounded,
          tooltip: strings.nextSeat,
          onPressed: nextSeatId == null || busy
              ? null
              : () => _sit(controller, nextSeatId),
        ),
        _ImmersiveIcon(
          theme: theme,
          icon: Icons.filter_center_focus_rounded,
          tooltip: strings.recentre,
          onPressed: busy
              ? null
              : () => ignorePickerAction(
                    controller.setBuyerView(
                      SeatLayerBuyerView.venue3D,
                      flyToSeatId: targetId,
                      resetView: true,
                    ),
                  ),
        ),
      ] else ...<Widget>[
        if (supports3DCommand('picker.zoomOut'))
          _ImmersiveIcon(
            theme: theme,
            icon: Icons.remove_rounded,
            tooltip: strings.zoomOut,
            onPressed:
                busy ? null : () => ignorePickerAction(controller.zoomOut()),
          ),
        if (supports3DCommand('picker.zoomToFit'))
          _ImmersiveAction(
            theme: theme,
            icon: Icons.fit_screen_rounded,
            // The same words as the phone's whole-venue disc: one name for
            // "put the whole thing on screen", whichever camera is asking.
            label: strings.fitWholeVenue,
            onPressed:
                busy ? null : () => ignorePickerAction(controller.zoomToFit()),
          ),
        if (supports3DCommand('picker.zoomIn'))
          _ImmersiveIcon(
            theme: theme,
            icon: Icons.add_rounded,
            tooltip: strings.zoomIn,
            onPressed:
                busy ? null : () => ignorePickerAction(controller.zoomIn()),
          ),
      ],
    ];

    if (controls.isEmpty) return const SizedBox.shrink();
    // Its own scroller, so a venue that grows another action never pushes one
    // off the edge of a 320-point phone; centred while they all fit.
    final row = SizedBox(
      height: SeatLayerSizeTokens.minimumHitTarget,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // What the round chips leave the one with a word, which shrinks a
          // little before anything is pushed off the edge.
          final room = constraints.maxWidth -
              2 * _anchorInset -
              (controls.length - 1) *
                  (SeatLayerSizeTokens.minimumHitTarget + _chipGap);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _anchorInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: math.max(0, constraints.maxWidth - _anchorInset * 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var index = 0;
                      index < controls.length;
                      index++) ...<Widget>[
                    if (index > 0) const SizedBox(width: _chipGap),
                    if (controls[index] is _ImmersiveAction)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(_actionFloor, room),
                        ),
                        child: controls[index],
                      )
                    else
                      controls[index],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
    if (!targeted) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _SeatCaption(theme: theme),
        const SizedBox(height: SeatLayerVenue3D.captionGap),
        row,
      ],
    );
  }

  /// Move to the next seat without standing up.
  ///
  /// Retargeting the existing scene keeps the buyer seated; leaving 3D and
  /// re-entering would rebuild it and read as the map snapping back.
  void _sit(SeatLayerPickerController controller, String seatId) {
    ignorePickerAction(
      controller.setBuyerView(
        SeatLayerBuyerView.venue3D,
        flyToSeatId: seatId,
      ),
    );
  }

  /// The section, row and seat the scene is aimed at, in that order; for a
  /// table booked as one, its guests and its name, as the seat card says.
  static List<String> identityParts(
    SeatLayerPickerState state,
    SelectedSeat seat,
    SeatLayerPickerStrings strings,
  ) {
    final row = pickerRowLabel(
      seat.rowLabel,
      seat.sectionLabel,
      sectionCode: pickerSectionCode(state, seat.sectionLabel),
    );
    final table = pickerTableIdentity(seat, strings);
    return <String>[
      if (seat.sectionLabel?.trim().isNotEmpty ?? false)
        seat.sectionLabel!.trim(),
      // In the buyer's language, as the seat card names them.
      if (table != null)
        for (final (word, value) in table) '$word $value'
      else ...[
        if (row.isNotEmpty) '${pickerRowWord(seat, strings)} $row',
        if (seat.seatNumber?.trim().isNotEmpty ?? false)
          '${seatLayerSpokenWord(pickerSeatWord(seat, strings))} '
              '${seat.seatNumber!.trim()}',
      ],
    ];
  }
}

/// Where the buyer is sitting, printed under the way out.
class _SeatCaption extends StatelessWidget {
  const _SeatCaption({required this.theme});

  final SeatLayerResolvedPickerTheme theme;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final strings = SeatLayerPickerScope.stringsOf(context);
    final map = state.snapshot?.map;
    final targetId = map?.view3DTargetSeatId;
    if (map == null || targetId == null) return const SizedBox.shrink();
    final index = state.selection.indexWhere((seat) => seat.id == targetId);
    final target =
        map.view3DTargetSeat ?? (index >= 0 ? state.selection[index] : null);
    if (target == null) return const SizedBox.shrink();
    final identity = _SeatDeck.identityParts(state, target, strings);
    final sentence =
        strings.seatIdentity(<String>[...identity, strings.viewFromYourSeat]);
    final style = TextStyle(
      color: SeatLayerDarkTokens.immersiveCaptionInk,
      fontSize: SeatLayerSizeTokens.immersiveCaptionFontSize,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
      letterSpacing: _captionTracking,
      fontFamily: theme.fontFamily,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _anchorInset),
      child: Center(
        child: Semantics(
          container: true,
          label: sentence,
          excludeSemantics: true,
          child: seatLayerImmersiveGlass(
            blur: SeatLayerSizeTokens.immersiveCaptionBlur,
            fill: SeatLayerDarkTokens.immersiveCaption,
            border: SeatLayerDarkTokens.immersiveCaptionBorder,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: LayoutBuilder(
                builder: (context, box) {
                  // The seat is what the caption is for. Short of room the
                  // words after it go first, then the seat takes a new line.
                  final whole = pickerTextWidth(context, sentence, style)
                          .ceilToDouble() <=
                      box.maxWidth;
                  return Text(
                    whole || identity.isEmpty
                        ? sentence
                        : strings.seatIdentity(identity),
                    textAlign: TextAlign.center,
                    style: style,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `‹ Back to venue` — the only way out of an exact seat.
class _BackPill extends StatelessWidget {
  const _BackPill({required this.label, required this.onPressed});

  /// Carried only so the pill's accessible name is the drawn word.
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        button: true,
        enabled: onPressed != null,
        child: seatLayerImmersiveGlass(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              customBorder: const StadiumBorder(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SeatLayerVenue3D.backPillHeight,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 9, end: 13),
                  child: _BackPillContents(label: label),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Split out only so the pill's own padding can stay `const`.
class _BackPillContents extends StatelessWidget {
  const _BackPillContents({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(
          Icons.chevron_left_rounded,
          size: SeatLayerSizeTokens.immersiveBackIconSize,
          color: SeatLayerDarkTokens.immersiveGlassInk,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: SeatLayerDarkTokens.immersiveGlassInk,
            fontSize: SeatLayerSizeTokens.immersiveBackFontSize,
            fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
            letterSpacing: _backTracking,
          ),
        ),
      ],
    );
  }
}

/// A labelled chip on the seat deck.
class _ImmersiveAction extends StatelessWidget {
  const _ImmersiveAction({
    required this.theme,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final SeatLayerResolvedPickerTheme theme;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        button: true,
        enabled: onPressed != null,
        child: seatLayerImmersiveGlass(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              customBorder: const StadiumBorder(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SeatLayerSizeTokens.minimumHitTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SeatLayerSizeTokens.immersiveNavChipPaddingX,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        icon,
                        size: SeatLayerSizeTokens.immersiveBackIconSize,
                        color: SeatLayerDarkTokens.immersiveGlassInk,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            softWrap: false,
                            style: TextStyle(
                              color: SeatLayerDarkTokens.immersiveGlassInk,
                              fontSize:
                                  SeatLayerSizeTokens.immersiveNavChipFontSize,
                              fontWeight:
                                  seatLayerBoldWeight(context, FontWeight.w700),
                              fontFamily: theme.fontFamily,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A round chip on the seat deck: one glyph, no word.
class _ImmersiveIcon extends StatelessWidget {
  const _ImmersiveIcon({
    required this.theme,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final SeatLayerResolvedPickerTheme theme;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => seatLayerImmersiveGlass(
        circular: true,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: SeatLayerSizeTokens.minimumHitTarget,
            height: SeatLayerSizeTokens.minimumHitTarget,
          ),
          style: const ButtonStyle(
            backgroundColor: WidgetStatePropertyAll<Color>(Color(0x00000000)),
          ),
          color: SeatLayerDarkTokens.immersiveGlassInk,
          disabledColor: pickerAlpha(SeatLayerDarkTokens.immersiveGlassInk, .6),
          icon: Icon(icon, size: SeatLayerSizeTokens.immersiveBackIconSize + 5),
        ),
      );
}
