/// The composition root: how the phone and wide layouts put the parts together.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../payloads.dart';
import '../seat_layer_map_chrome.dart';
import 'picker_internal.dart';
import 'picker_level_button.dart';
import 'picker_tap_area.dart';
import 'picker_builders.dart';
import 'picker_buyer_prompt.dart';
import 'picker_cart_list.dart';
import 'seat_layer_picker.dart';
import 'picker_seat_lift.dart';
import 'picker_seat_over_card_3d.dart';
import 'picker_states.dart';
import 'picker_status_views.dart';
import 'picker_still_size.dart';
import 'picker_toast.dart';
import 'picker_best_seats.dart';
import 'picker_blocked_regions.dart';
import 'picker_cart_sheet.dart';
import 'picker_map_over_sheet.dart';
import 'picker_map_region.dart';
import 'picker_connection_status.dart';
import 'picker_header.dart';
import 'picker_hold_lapse.dart';
import 'picker_layout.dart';
import 'picker_legend.dart';
import 'picker_list_view.dart';
import 'picker_map_controls.dart';
import 'picker_venue_3d.dart';
import 'picker_venue_places.dart';
import 'picker_venue_sketch.dart';
import 'picker_price_lines.dart';
import 'picker_price_list.dart';
import 'picker_waiting_line.dart';
import 'picker_wide_panel.dart';
import 'picker_wide_scene.dart';
import 'picker_dock_bar.dart';
import 'picker_floor_strip.dart';
import 'picker_floor_strip_touch.dart';
import 'picker_phone_notices.dart';
import 'picker_phone_top.dart';
import 'picker_haptics.dart';
import 'picker_camera_actions.dart';
import 'picker_models.dart';
import 'picker_motion.dart';
import 'picker_options.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'picker_a11y.dart';
import 'picker_accessibility.dart';
import 'picker_errors.dart';
import 'picker_prompt_presentation.dart';
import 'picker_seat_card_placement.dart';
import 'picker_seat_view_chrome.dart';
import 'picker_section_navigator.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

const double _badgeGap = PickerPhoneTop.gap;
const double _mapInset = PickerPhoneTop.inset;
const double _railTop = PickerPhoneTop.railTop;

/// How long the map may be held back waiting to be framed.
///
/// The insets normally settle on the frame after the first snapshot. This is
/// the backstop for a runtime that never answers: a buyer must never be left
/// on a loading screen by a refinement.
const Duration _mapFramingGrace = Duration(milliseconds: 700);

/// The complete buyer seat picker, ready to place on a route.
///
/// Everything below it is composable: each part is a public widget that works
/// standalone inside a [SeatLayerPickerScope], [options] hides any part, and
/// [builders] replaces one part while keeping the rest.
class SeatLayerPickerAdaptiveLayout extends StatefulWidget {
  const SeatLayerPickerAdaptiveLayout({
    super.key,
    required this.onCheckout,
    this.onClose,
    this.builders = const SeatLayerPickerBuilders(),
  });

  final SeatLayerCheckoutCallback onCheckout;
  final VoidCallback? onClose;
  final SeatLayerPickerBuilders builders;

  @override
  State<SeatLayerPickerAdaptiveLayout> createState() =>
      _SeatLayerPickerAdaptiveLayoutState();
}

class _SeatLayerPickerAdaptiveLayoutState
    extends State<SeatLayerPickerAdaptiveLayout> {
  final GlobalKey _mapKey = GlobalKey(debugLabel: 'seatlayer-picker-map');

  /// Where focus goes when a decision surface hands the screen back.
  ///
  /// A card that answers and leaves takes the focused button with it, and
  /// focus with nowhere to go falls to the top of the tree — which puts a
  /// screen-reader buyer back at the header after every seat. The map is
  /// where they were, so the map is where they are put back. Out of the tab
  /// order on purpose: it is a destination, not a control.
  final FocusNode _mapFocus = FocusNode(
    debugLabel: 'seatlayer-picker-map-region',
    skipTraversal: true,
  );

  /// Shared with the map surface so the platform view can resign the touches
  /// the chrome standing on it has taken. See `seat_layer_map_chrome.dart`.
  final SeatLayerMapChromeLatch _mapChromeLatch = SeatLayerMapChromeLatch();
  bool _mapInteractionEnabled = true;
  int _mapInteractionGeneration = 0;
  Timer? _mapUnlockTimer;
  String? _previousRung;
  SeatLayerViewportInsets? _reportedInsets;

  /// Where the top edge of the card at the foot was when it was last measured,
  /// from the top of the map: how tall a card is only its layout can say.
  double? _cardTop;

  /// Whether the wide layout's map stands lifted for a suite's card.
  bool _wideLift = false;

  /// What the map's top line holds held sideways, measured: the test badge,
  /// the Map/3D control and the levels' pill at its own width.
  double _badgeWidth = 0;
  double _controlWidth = 0;
  double _pillWidth = 0;

  void _measuredTop({double? badge, double? control, double? pill}) {
    if (!mounted) return;
    if ((badge ?? _badgeWidth) == _badgeWidth &&
        (control ?? _controlWidth) == _controlWidth &&
        (pill ?? _pillWidth) == _pillWidth) {
      return;
    }
    setState(() {
      _badgeWidth = badge ?? _badgeWidth;
      _controlWidth = control ?? _controlWidth;
      _pillWidth = pill ?? _pillWidth;
    });
  }

  SeatLayerPickerController? _picker;
  Timer? _framingGraceTimer;
  bool _framingGraceLapsed = false;

  /// Where the chrome standing on the map is, for the runtime's tap guard.
  late final SeatLayerBlockedRegionRegistry _regions =
      SeatLayerBlockedRegionRegistry(
    report: (rects) {
      final picker = _picker;
      if (picker != null) ignorePickerAction(picker.setBlockedRegions(rects));
    },
  );

  /// The pan that keeps a tapped seat above its card, and its undoing.
  late final PickerSeatLift _seatLift = PickerSeatLift(
    frame: (seatId, {required fraction, gestures}) =>
        _picker?.frameSeat(seatId, fraction: fraction, gestures: gestures) ??
        Future<SeatLayerSeatFrame?>.value(),
    // The pan publishes no snapshot, so nothing else rebuilds this layout
    // when the map moves under the card — and the spotlight hole is cut
    // against where the seat is NOW. See [_spotlightAnchor].
    onChanged: () => mounted ? setState(() {}) : null,
    page: () => _picker?.framingPage,
  );

  /// The same in 3D, where the view brings the seat out over its card.
  late final PickerSeatOver3D _seatOver3D = PickerSeatOver3D(
    (seatId, covered) async =>
        _picker?.seatOverCard3D(seatId, covered: covered),
  );

  /// Where the glass behind the seat card leaves the map clear.
  ///
  /// [point] is `selection[].screenPoint`, computed when the runtime built the
  /// snapshot the chrome is reading. `picker.frameSeat` then pans the map
  /// without publishing one — camera only, no revision — so the seat has since
  /// moved by the lift standing over that snapshot, and the hole has to move
  /// with it or it is cut a whole lift band below the seat it is showing.
  /// Both are in the map surface's own coordinates, which is also this
  /// backdrop's: the prompt and the map fill the same stack. A runtime with
  /// `seat-focus-point-v1` reports where the seat is on every camera frame, and
  /// the glass follows that once it has a point; this is then the fallback.
  Offset? _spotlightAnchor(Offset? point) {
    if (point == null) return null;
    final dy = _seatLift.anchorDy;
    return dy == 0 ? point : point.translate(0, dy);
  }

  /// The map surface's box once it has been laid out.
  RenderBox? _mapBox() {
    final box = _mapKey.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kept so `dispose` can clear the insets: the tree is already gone by then
    // and the scope can no longer be looked up.
    _picker = SeatLayerPickerScope.controllerOf(context);
  }

  /// Whether the buyer has the cart sheet open.
  ///
  /// Read from the controller, never from this State: a theme flip or a host
  /// rebuilding its route can hand the layout a fresh State, and a sheet that
  /// snaps shut takes the buyer's place in their own cart with it.
  bool get _sheetExpanded => _picker?.cartSheetExpanded ?? false;

  void _setSheetExpanded(bool expanded) =>
      _picker?.setCartSheetExpanded(expanded);

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    final panoramaUp = controller.seatView?.hasContent == true;
    final resolved = seatLayerPickerThemeOf(context);
    final body = LayoutBuilder(
      builder: (context, constraints) {
        final requested = SeatLayerPickerScope.optionsOf(context).layout;
        final wide = requested == SeatLayerPickerLayoutMode.wide ||
            (requested == SeatLayerPickerLayoutMode.adaptive &&
                constraints.maxWidth >= SeatLayerSizeTokens.wideBreakpoint &&
                seatLayerOnTablet(context));
        final options = SeatLayerPickerScope.optionsOf(context);
        final chrome = options.chrome;
        final venue3DUp =
            !panoramaUp && (state.snapshot?.map.isVenue3D ?? false);
        // Whether the scene has finished diving to a seat.
        final targeted = state.snapshot?.map.view3DTargetSeatId != null;
        // The map's own controls stand over a 3D view that names its places.
        final sceneControls = !panoramaUp &&
            chrome.showMapControls &&
            state.snapshot?.map.scenePlaces != null;
        // NO DOCK ON THE PHONE by default: a phone's bottom-corner controls sit
        // at the map's own edge. A host that asks for it gets it, on the phone.
        final dockUp = !panoramaUp &&
            !venue3DUp &&
            chrome.dockBarFor(phone: !wide) &&
            _dockVisible(state);
        // The Map/3D control keeps the map's top-right corner, on its own
        // line under the prices: two lines cost the map thirty points and
        // give back a rail that is never clipped under the control.
        final viewModeControlUp =
            !wide && chrome.showMapControls && !panoramaUp;
        final immersiveTopInset = PickerPhoneTop.immersiveTopInset(
          viewModeControl: viewModeControlUp,
        );
        // A host's own controls stand where the host puts them.
        final corner = wide || widget.builders.mapControls != null
            ? null
            : SeatLayerPickerMapControls.phoneCorner(
                chrome,
                Directionality.of(context),
              );
        final map = pickerPart(
          context,
          widget.builders.map,
          SeatLayerPickerMap.readyMade(
            key: _mapKey,
            // A loading picture of the host's own stays over the page.
            showVenueWhileLoading: widget.builders.loading == null,
            venueInsets:
                corner == null ? null : SeatLayerViewportInsets(corner: corner),
            venueInsets3D: viewModeControlUp
                ? SeatLayerViewportInsets(
                    top: _railTop + SeatLayerPickerViewModeControl.height,
                    corner: corner,
                  )
                : null,
          ),
        );
        final header = pickerPart(
          context,
          widget.builders.header,
          chrome.showHeader
              ? SeatLayerPickerHeader(
                  onClose: widget.onClose,
                  compact: !wide,
                  showHoldPill: chrome.showHoldPill,
                )
              : const SizedBox.shrink(),
        );
        final prices = panoramaUp
            ? const SizedBox.shrink()
            : pickerPart(
                context,
                widget.builders.legend ?? widget.builders.priceRail,
                chrome.showPriceRail
                    ? (wide
                        ? const SeatLayerWidePriceList()
                        : const SeatLayerPriceLegend(compact: true))
                    : const SizedBox.shrink(),
              );
        // The panel names the prices only while there are prices under it.
        final forSale =
            state.categories.where((category) => !category.notForSale);
        final pricesUp =
            !panoramaUp && chrome.showPriceRail && forSale.isNotEmpty;
        final sections = pickerPart(
          context,
          widget.builders.sectionNavigator,
          const SeatLayerPickerSectionNavigator(),
        );
        final stripWanted =
            floorStripWanted(chrome, widget.builders, phone: !wide);
        final stripRoom = SeatLayerFloorStripTouch.above(
            compact: !wide, enabled: widget.builders.floorStrip == null);
        final floorStrip = panoramaUp
            ? const SizedBox.shrink()
            : NotificationListener<ScrollMetricsNotification>(
                // The pill's own width, the levels and their track, however
                // much of it the map has room for.
                onNotification: (note) {
                  final metrics = note.metrics;
                  if (metrics.axis == Axis.horizontal) {
                    _measuredTop(
                      pill: metrics.viewportDimension + metrics.maxScrollExtent,
                    );
                  }
                  return false;
                },
                child: pickerPart(
                  context,
                  widget.builders.floorStrip,
                  stripWanted
                      ? SeatLayerFloorStripTouch(
                          compact: !wide, enabled: stripRoom > 0)
                      : const SizedBox.shrink(),
                ));
        // The band is reported only when the strip is really there.
        final floorStripUp = !panoramaUp &&
            stripWanted &&
            (state.snapshot?.map.hasFloorStrip ?? false);
        final floorStripHeight = SeatLayerFloorStrip.heightFor(compact: !wide);
        // Held sideways the map is short, and the levels stand on its top
        // line, between the badge and the Map/3D control, where all three fit.
        final screen = MediaQuery.sizeOf(context);
        final floorOneLine = floorStripUp &&
            !venue3DUp &&
            !wide &&
            screen.width > screen.height &&
            PickerPhoneTop.levelsFitOneLine(
              width: constraints.maxWidth,
              badge: state.isTestEvent ? _badgeWidth : 0,
              control: viewModeControlUp ? _controlWidth : 0,
              pill: _pillWidth,
            );
        final floorStripBelow = floorStripUp && !floorOneLine;
        final dock = pickerPart(
          context,
          widget.builders.dockBar,
          SeatLayerDockBar(
            onSectionChanged: SeatLayerPickerScope.callbacksOf(
              context,
            ).onSectionFocused,
            // The cart sheet below already reserves the device inset.
            reserveBottomInset: !chrome.showTicketPanel,
          ),
        );
        // The filter control is no longer placed by this layout: it rides the
        // map's own control column, above `+`, on both widths. The builder
        // slot still decides WHAT is drawn there, so a host that replaces the
        // control keeps its placement for free.
        final accessibility = panoramaUp || !chrome.showAccessibilityControl
            ? null
            : pickerPart(
                context,
                widget.builders.accessibilityFilters,
                const SeatLayerPickerAccessibilityFilters(compact: true),
              );
        final tray = pickerPart(
          context,
          widget.builders.selectionTray,
          wide
              ? const SeatLayerWidePanelTickets()
              : SeatLayerCartList(
                  changesGuests:
                      pickerSeatCardIsReadyMade(options, widget.builders),
                ),
        );
        final checkout = pickerPart(
          context,
          widget.builders.checkoutBar,
          wide
              ? SeatLayerWideCheckoutFoot(onCheckout: _checkoutAndAnnounce)
              : SeatLayerBookButton(
                  onCheckout: _checkoutAndAnnounce,
                  onFindBestSeats: () => _setSheetExpanded(true),
                ),
        );
        // What chrome standing on the map's bottom edge has to clear.
        final mapChromeBottom =
            _mapInset + (dockUp ? SeatLayerDockBar.heightFor(context) : 0.0);
        // The panorama is full-screen web content inside the map surface, so
        // its words are drawn over the same box the picture fills.
        final seatViewChrome = pickerPart(
          context,
          widget.builders.seatViewChrome,
          chrome.showSeatViewChrome
              ? SeatLayerSeatViewChrome(
                  topInset: wide ? _mapInset : immersiveTopInset,
                  bottomInset: wide ? _mapInset : mapChromeBottom,
                )
              : const SizedBox.shrink(),
        );
        final testBadge = panoramaUp
            ? const SizedBox.shrink()
            : SeatLayerPickerTestModeIndicator(compact: !wide);
        final controls = panoramaUp
            ? const SizedBox.shrink()
            : pickerPart(
                context,
                widget.builders.mapControls,
                chrome.showMapControls
                    ? SeatLayerPickerMapControls(
                        compact: !wide,
                        bottomInset: !wide && dockUp
                            ? SeatLayerDockBar.heightFor(context)
                            : 0,
                        // Under the Map/3D control, or the floor strip below.
                        topInset: floorStripBelow
                            ? PickerPhoneTop.floorStripTop(
                                    viewModeControl: viewModeControlUp) +
                                floorStripHeight +
                                _badgeGap
                            : immersiveTopInset,
                        // On a phone the top rail below owns the Map/3D control.
                        includeViewModeControl: wide,
                        besideVenue3D: chrome.showVenue3DChrome,
                        accessibilityControl: accessibility,
                      )
                    : const SizedBox.shrink(),
              );
        final best = pickerPart(
          context,
          widget.builders.bestAvailable,
          const SeatLayerBestSeatsForm(),
        );
        final actionError = pickerPart(
          context,
          widget.builders.actionError,
          const SeatLayerPickerActionError(),
        );
        // The sheet draws its own parts and knows their place in it. Only a
        // host's own is handed over.
        Widget? own(SeatLayerPickerPartBuilder? builder, Widget part) =>
            builder == null ? null : part;
        final sheet = pickerPart(
          context,
          widget.builders.cartSheet,
          SeatLayerCartSheet(
            expanded: _sheetExpanded,
            onExpandedChanged: _setSheetExpanded,
            onCheckout: _checkoutAndAnnounce,
            cartList: own(widget.builders.selectionTray, tray),
            bestSeats: own(widget.builders.bestAvailable, best),
            checkoutBar: own(widget.builders.checkoutBar, checkout),
            actionError: own(widget.builders.actionError, actionError),
          ),
        );

        // The controller owns which seat is still being asked about, so the
        // cart sheet and the checkout gate answer the same question this
        // layout does.
        final pendingSeat = controller.unansweredSeat;
        // A seat the buyer has tapped a SECOND time. A runtime that speaks
        // `seat.retap` keeps the seat selected and reports the tap instead of
        // dropping it, so the card can ask before the seat goes — and the cart
        // keeps counting it while the card is up, because it IS still in the
        // cart until the buyer answers.
        final removalSeat =
            pendingSeat == null ? controller.seatAwaitingRemoval : null;
        // A suite the buyer may ask for: a card about no seat of the cart.
        final asked = options.readOnly ? null : controller.suiteRequest;
        // A standing area, which comes before every other question.
        final area = options.readOnly ? null : state.generalAdmissionCandidate;
        final cardSeat = asked != null || area != null
            ? null
            : pendingSeat ?? removalSeat ?? controller.addedSeat;
        final removing = removalSeat != null;
        // The sheet never opens itself: a sheet that springs up on every pick
        // covers the map the buyer is still choosing from. It does collapse
        // itself when a seat card opens over the map, which is the tap the
        // runtime does report to native chrome.
        if ((asked != null || area != null || cardSeat != null) &&
            _sheetExpanded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _sheetExpanded) _setSheetExpanded(false);
          });
        }
        _followRungToPeek(state);
        final seatFollow = cardSeat == null
            ? null
            : (points: controller.focusPoint, seatId: cardSeat.id);
        final prompt = PickerBuyerPrompt.of(
          context,
          controller: controller,
          builders: widget.builders,
          wide: wide,
          venue3DUp: venue3DUp,
          panoramaUp: panoramaUp,
          onConfirm: _confirmSeat,
          onRemove: (seat) => _removeSeat(controller, seat.label),
        );
        final buyerPrompt = prompt.child;
        final seatCardUp = prompt.cardAtFoot;
        final seatCardWide = prompt.cardBesideSeat;
        // The same card over the scene, in its own dimensions.
        final seatCard3D = seatCardUp && venue3DUp;
        // Not while the buyer looks from a seat; back in the venue it is told
        // anew.
        final seat3D =
            seatCard3D && !targeted ? asked?.seatId ?? cardSeat?.id : null;
        final venue3D = panoramaUp
            ? const SizedBox.shrink()
            : pickerPart(
                context,
                widget.builders.venue3D,
                SeatLayerVenue3D(
                  // The scene's chrome starts at the map's edge: the prices
                  // are a row above the map, not a band on it.
                  topInset: wide ? _mapInset : immersiveTopInset,
                  bottomInset: wide ? _mapInset : mapChromeBottom,
                  cardAsking: seatCardUp,
                  showSceneControls: !sceneControls,
                ),
              );
        // An immersive inspection takes the card off the picture, not the
        // question: its seat stays out of the totals until it is answered.
        controller.setConfirmCardSeat(
          area == null && pickerAsksFirst(options, widget.builders, pendingSeat)
              ? pendingSeat
              : null,
        );
        // Ready, but not told what the chrome covers yet: the map would re-fit
        // in front of the buyer. Held for that moment, and never longer than
        // [_mapFramingGrace]: no answer must not hang a loading screen.
        _syncFramingGrace(state);
        final framing = state.phase == SeatLayerPickerPhase.ready &&
            !state.mapFramed &&
            !_framingGraceLapsed;
        final Widget? statusOverlay =
            state.phase == SeatLayerPickerPhase.initializing || framing
                ? PickerLoadingCover(
                    color: pickerAlpha(resolved.background, .84),
                    child: pickerPart(
                      context,
                      widget.builders.loading,
                      const SeatLayerPickerLoadingView(),
                    ),
                  )
                : switch (state.phase) {
                    SeatLayerPickerPhase.failed ||
                    SeatLayerPickerPhase.unavailable
                        when state.phase == SeatLayerPickerPhase.failed ||
                            (widget.builders.error != null &&
                                widget.builders.accessPanel == null) =>
                      // Opaque: the page under it has words of its own.
                      ColoredBox(
                        color: pickerAlpha(resolved.background, 1),
                        child: pickerPart(
                          context,
                          widget.builders.error,
                          const SeatLayerPickerErrorView(),
                        ),
                      ),
                    _ => null,
                  };
        final mapCovered = buyerPrompt != null ||
            statusOverlay != null ||
            state.phase == SeatLayerPickerPhase.unavailable;
        final strings = SeatLayerPickerScope.stringsOf(context);
        final mapSurface = PickerMapRegion(
          focusNode: _mapFocus,
          covered: mapCovered,
          child: map,
        );
        _syncMapInteraction(
          controller,
          enabled: !mapCovered,
          unlockDelay: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.exit,
          ),
        );

        final dismissPrompt = buyerPrompt == null || seatCardWide
            ? null
            : area != null
                ? () => controller.leaveStandingArea()
                : asked != null
                    ? () => ignorePickerAction(_dismissSuite(controller))
                    : cardSeat != null
                        ? () => ignorePickerAction(
                              _dismissSeatCard(
                                controller,
                                cardSeat,
                                removing: removing,
                              ),
                            )
                        : null;

        // `‹ Back to venue` is drawn only once the scene is aimed at a seat,
        // so only then does anything stand in the badge's corner.
        final sceneChromeUp = venue3DUp && chrome.showVenue3DChrome;
        final backPillUp = sceneChromeUp && targeted;

        if (wide) {
          final lineTop = PickerWideScene.top(backPill: backPillUp);
          // The wide composition puts its chrome beside the map rather than
          // on it, so the runtime frames against the whole surface again.
          _reportViewportInsets(
              pickerWideInsets(state, Directionality.of(context)));
          _liftWide(
            asked != null && !venue3DUp ? asked.seatId : null,
            revision: state.revision,
          );
          _tellScene(seat3D, 0);
          _regions.remeasureAfterFrame();
          return SeatLayerBlockedRegionScope(
            registry: _regions,
            mapBox: _mapBox,
            child: Column(
              children: [
                header,
                Expanded(
                  child: Row(
                    children: [
                      SeatLayerWideMapSide(
                        child: SeatLayerMapChromeStack(
                          latch: _mapChromeLatch,
                          children: [
                            Positioned.fill(child: mapSurface),
                            PositionedDirectional(
                                top: lineTop,
                                start: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                    child: PickerMeasuredWidth(
                                        onWidth: (width) =>
                                            _measuredTop(badge: width),
                                        child: testBadge))),
                            if (!panoramaUp)
                              Positioned.fill(
                                child: SeatLayerPickerConnectionStatus(
                                  place: PickerWideScene.connectionPlace(
                                    top: lineTop,
                                    badge: state.isTestEvent ? _badgeWidth : 0,
                                  ),
                                ),
                              ),
                            // The column stands at the map's bottom end.
                            PositionedDirectional(
                                bottom: PickerWideScene.columnFoot(context,
                                    sceneRow: sceneChromeUp && !sceneControls),
                                end: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                    child: PickerControlsWhileAsking(
                                        asking: buyerPrompt != null,
                                        child: controls))),
                            if (floorListUp(chrome, widget.builders,
                                phone: false,
                                map: panoramaUp ? null : state.snapshot?.map))
                              PositionedDirectional(
                                start: _mapInset,
                                bottom: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                  child: PickerControlsWhileAsking(
                                    asking: buyerPrompt != null,
                                    child: pickerPart(
                                      context,
                                      widget.builders.floorSelector,
                                      const SeatLayerPickerFloorSelector(),
                                    ),
                                  ),
                                ),
                              ),
                            if (chrome.showVenue3DChrome)
                              Positioned.fill(child: venue3D),
                            Positioned.fill(child: seatViewChrome),
                            if (!panoramaUp)
                              Positioned.fill(
                                key: const ValueKey<String>(
                                  'seatlayer-picker-prompt-transition',
                                ),
                                child: SeatLayerMapChromeRegion(
                                  enabled: buyerPrompt != null,
                                  child: PickerPromptTransition(
                                    // The scene keeps its picture, and so
                                    // does a card at the foot: no wash.
                                    scrimColor: venue3DUp || seatCardUp
                                        ? const Color(0x00000000)
                                        : pickerAlpha(
                                            resolved.background,
                                            .64,
                                          ),
                                    seatCard: seatCardUp,
                                    beside: seatCardWide
                                        ? controller.placeOf(cardSeat!)
                                        : null,
                                    follow: seatFollow,
                                    onDismiss: dismissPrompt,
                                    onCardTop: asked != null || seatCard3D
                                        ? _measuredCardTop
                                        : null,
                                    child: buyerPrompt,
                                  ),
                                ),
                              ),
                            // --- toasts and buyer-facing states (P4) ---
                            Positioned.fill(
                              child: pickerPart(
                                context,
                                widget.builders.toast,
                                SeatLayerPickerToastLayer(
                                  onCheckout: _checkoutAndAnnounce,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: SeatLayerPickerStateLayer(
                                showExtendHoldPrompt:
                                    chrome.extendHoldPromptFor(phone: !wide),
                              ),
                            ),
                            // --- end toasts and buyer-facing states ---
                            Positioned.fill(
                              child:
                                  PickerStatusOverlay(overlay: statusOverlay),
                            ),
                          ],
                        ),
                      ),
                      SeatLayerWidePanelSide(
                        // Until the first snapshot the panel holds its shape
                        // in grey bars rather than standing empty.
                        child: state.phase == SeatLayerPickerPhase.initializing
                            ? SeatLayerWidePanelLoading(
                                ticketPrices: strings.ticketPrices,
                              )
                            : Column(
                                children: [
                                  SeatLayerWidePanelBody(
                                    tray: tray,
                                    above: <Widget>[
                                      if (pricesUp)
                                        SeatLayerWidePanelHeading(
                                            pickerAllFree(forSale)
                                                ? strings.seatCategories
                                                : strings.ticketPrices),
                                      prices,
                                      // Beside the map rather than on it, so the wide
                                      // layout reports no band for it.
                                      if (floorStripUp)
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 8 - stripRoom),
                                          child: floorStrip,
                                        ),
                                      sections,
                                      if (!state.saysSalesClosed ||
                                          controller.confirmedTicketCount > 0)
                                        SeatLayerWidePanelHeading.seats(
                                            strings.yourSeats),
                                      // The card is the empty cart's way to
                                      // seats: a ticket takes its place.
                                      if (controller.confirmedTicketCount == 0)
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 8, 16, 0),
                                          child: best,
                                        ),
                                      const PickerHoldLapseSlot(),
                                    ],
                                  ),
                                  actionError,
                                  SeatLayerWidePanelFoot(checkout: checkout),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // The controls ride above the dock so neither covers the other; the
        // dock itself is edge-to-edge at the map's own bottom.
        final dockLift = dockUp ? SeatLayerDockBar.heightFor(context) : 0.0;
        // One chrome row, not map chrome: the prices and the Map/3D control
        // are a band of their own between the header and the map, so the last
        // chip is never clipped under the control and no seat number is read
        // through either of them.
        //
        // It stays over the 3D scene too, in the picker's own look.
        final railUp = !panoramaUp && chrome.showPriceRail;
        final topRail = Material(
          color: resolved.surface,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: resolved.divider)),
            ),
            child: SizedBox(
              // The band grows with the chips inside it, to the rail's clamp.
              height: seatLayerScaledExtent(
                context,
                resolved.layout.topRailHeight,
                max: SeatLayerTypeScaleTokens.rail,
              ),
              child: prices,
            ),
          ),
        );
        // What of the map this composition is standing on. Only chrome drawn
        // OVER the map counts: the header, the top rail and the cart sheet are
        // rows of the same Column, so the map surface begins and ends where
        // they do and the runtime already frames inside them. The floor strip,
        // the test badge and the dock are not — they are stacked on the map —
        // so a section framed to the whole surface lands partly underneath
        // them unless the runtime is told.
        final (band: topBand, :badgeTop) = PickerPhoneTop.top(
          panorama: panoramaUp,
          testBadge: state.isTestEvent,
          venue3D: venue3DUp,
          backPill: backPillUp,
          backPillInset: immersiveTopInset,
          viewModeControl: viewModeControlUp,
          floorStrip: floorStripBelow,
          floorStripHeight: floorStripHeight,
          topLine: (
            map: constraints.maxWidth,
            badge: _badgeWidth,
            control: _controlWidth,
          ),
        );
        final bottomBand = PickerPhoneTop.bottomBand(
          chrome: chrome,
          seated: targeted,
          dockLift: dockLift,
          venue3D: venue3DUp,
          sceneControls: sceneControls,
        );
        final levelsUp = !panoramaUp &&
            floorListUp(chrome, widget.builders,
                phone: true, map: state.snapshot?.map);
        // A message is as wide as the map, so it stands over the level button.
        final messageBand = levelsUp && !seatCardUp
            ? PickerPhoneLevels.reach(context, lift: bottomBand)
            : bottomBand;
        // The card stands at the foot, and the MAP is what moves out from under
        // it. In 3D the view is told what the card covers, and brings a seat
        // out from under it.
        //
        // Where the runtime can PAN a seat into place (`picker.frameSeat`), the
        // card is deliberately NOT reported as an inset: an inset re-frames the
        // section and changes the zoom, where the pan keeps it and puts the map
        // back when the card leaves. The lift folds the card into its own
        // fraction instead, see `picker_seat_lift.dart`. An older runtime keeps
        // the inset.
        final mapHeight = _mapBox()?.size.height ?? 0;
        final cardBand = seatCardUp ? _cardBand(mapHeight, topBand) : 0.0;
        final sheetBand = seatCard3D ? 0.0 : cardBand;
        final liftsSeat = controller.supportsSeatFraming;
        _reportViewportInsets(
          SeatLayerViewportInsets(
            top: topBand,
            bottom:
                !liftsSeat && sheetBand > bottomBand ? sheetBand : bottomBand,
            corner: corner,
          ),
        );
        // The pull-back after an add waits for the chip to land (web 0.84.1):
        // the map moving under a chip still in flight read as two motions
        // fighting. The controller rebuilds this layout when the landing ends.
        final landing = sheetBand == 0 && controller.cartLanding;
        if (liftsSeat && !landing) {
          _seatLift.sync(
            seatId: sheetBand > 0 ? asked?.seatId ?? cardSeat?.id : null,
            mapHeight: mapHeight,
            top: topBand,
            bottom: bottomBand,
            sheet: sheetBand,
            revision: state.revision,
          );
        }
        _tellScene(seat3D, topBand);
        // Keep building while the map is still changing size under the card, or
        // while the lift is waiting for it to hold still: the cart collapsing to
        // peek is an animation, and each frame of it changes the height the card
        // is measured against.
        if (seatCardUp || (liftsSeat && !landing && _seatLift.pending)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final now = _mapBox()?.size.height ?? 0;
            if (now != mapHeight || _seatLift.pending) setState(() {});
          });
        }
        // Chrome that moved without rebuilding — a column riding up as the
        // dock arrives — reports where it is now.
        _regions.remeasureAfterFrame();
        // One reading order for the whole phone picker. The Column already
        // reads top to bottom, but the Stack in the middle does not: its paint
        // order puts the dock between two halves of the map's own chrome and
        // the seat card after the toast that answers it. Every surface says
        // where it belongs instead — see [SeatLayerPickerReadingOrder].
        return SeatLayerBlockedRegionScope(
          registry: _regions,
          mapBox: _mapBox,
          child: Column(
            children: [
              seatLayerReadingOrder(SeatLayerPickerReadingOrder.header, header),
              if (railUp)
                seatLayerReadingOrder(
                  SeatLayerPickerReadingOrder.rail,
                  SeatLayerTypeScale.rail(child: topRail),
                ),
              Expanded(
                // The map, the cart and what stands over them are one place in
                // the order, so the Column's rows are all keyed. It is a group
                // of its own, so that a card which hides what is under it from
                // a screen reader leaves the header and the prices readable.
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  sortKey: const OrdinalSortKey(
                    SeatLayerPickerReadingOrder.map,
                    name: 'seatlayer-picker',
                  ),
                  child: PickerMapOverSheet(
                    latch: _mapChromeLatch,
                    map: seatLayerReadingOrder(
                      SeatLayerPickerReadingOrder.map,
                      SeatLayerMapChromeStack(
                        latch: _mapChromeLatch,
                        children: [
                          Positioned.fill(
                            child: seatLayerReadingOrder(
                              SeatLayerPickerReadingOrder.map,
                              mapSurface,
                            ),
                          ),
                          // The floors are the one piece of "which seats am I looking
                          // at" chrome that stays on the map, so they start at the
                          // map's own edge.
                          if (floorStripUp && !venue3DUp)
                            PositionedDirectional(
                              top: (floorOneLine
                                      ? _railTop +
                                          (SeatLayerPickerViewModeControl
                                                      .height -
                                                  floorStripHeight) /
                                              2
                                      : PickerPhoneTop.floorStripTop(
                                          viewModeControl: viewModeControlUp)) -
                                  stripRoom,
                              // The map's own margin on both sides; on the top
                              // line, the room between the badge and the control.
                              start: _mapInset +
                                  (floorOneLine && state.isTestEvent
                                      ? _badgeWidth + _badgeGap
                                      : 0),
                              end: _mapInset +
                                  (floorOneLine && viewModeControlUp
                                      ? _controlWidth + _badgeGap
                                      : 0),
                              child: SeatLayerMapChromeRegion(
                                child: seatLayerReadingOrder(
                                  SeatLayerPickerReadingOrder.mapChrome,
                                  floorStrip,
                                ),
                              ),
                            ),
                          // The immersive scene puts `‹ Back to venue` in this
                          // corner; the badge steps below that pill rather than under
                          // it, and only while the pill is actually drawn.
                          PositionedDirectional(
                            top: badgeTop,
                            start: _mapInset,
                            child: SeatLayerMapChromeRegion(
                              child: seatLayerReadingOrder(
                                SeatLayerPickerReadingOrder.mapChrome,
                                PickerMeasuredWidth(
                                  onWidth: (width) =>
                                      _measuredTop(badge: width),
                                  child: testBadge,
                                ),
                              ),
                            ),
                          ),
                          if (!panoramaUp)
                            Positioned.fill(
                              child: seatLayerReadingOrder(
                                SeatLayerPickerReadingOrder.mapChrome,
                                SeatLayerPickerConnectionStatus(
                                  place: PickerPhoneTop.connectionPlace(
                                    top: badgeTop,
                                    badgeWidth:
                                        state.isTestEvent ? _badgeWidth : 0,
                                    controlWidth:
                                        viewModeControlUp ? _controlWidth : 0,
                                    levelsOnLine: floorOneLine,
                                  ),
                                ),
                              ),
                            ),
                          if (viewModeControlUp)
                            PositionedDirectional(
                              top: _railTop,
                              end: _mapInset,
                              child: seatLayerReadingOrder(
                                // It shares the rail's band, so it is read with the
                                // prices rather than with the map's own corners.
                                SeatLayerPickerReadingOrder.rail,
                                SeatLayerMapChromeRegion(
                                  child: PickerMeasuredWidth(
                                    onWidth: (width) =>
                                        _measuredTop(control: width),
                                    child: const SizedBox(
                                      height:
                                          SeatLayerPickerViewModeControl.height,
                                      child: SeatLayerPickerViewModeControl(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (levelsUp)
                            Positioned.fill(
                              child: seatLayerReadingOrder(
                                SeatLayerPickerReadingOrder.mapChrome,
                                PickerPhoneLevels(
                                    lift: bottomBand, asking: seatCardUp),
                              ),
                            ),
                          Positioned.fill(
                            child: seatLayerReadingOrder(
                              SeatLayerPickerReadingOrder.mapChrome,
                              PickerControlsWhileAsking(
                                asking: seatCardUp,
                                child: controls,
                              ),
                            ),
                          ),
                          if (chrome.showVenue3DChrome)
                            Positioned.fill(
                              child: seatLayerReadingOrder(
                                SeatLayerPickerReadingOrder.mapChrome,
                                venue3D,
                              ),
                            ),
                          Positioned.fill(
                            child: seatLayerReadingOrder(
                              SeatLayerPickerReadingOrder.mapChrome,
                              seatViewChrome,
                            ),
                          ),
                          if (dockUp)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: seatLayerReadingOrder(
                                SeatLayerPickerReadingOrder.dock,
                                SeatLayerMapChromeRegion(
                                  child: SeatLayerTypeScale.dock(child: dock),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // The question has the whole foot of the screen: a card stands
                    // on it, over the cart, which waits until it is answered.
                    over: panoramaUp
                        ? null
                        : SeatLayerMapChromeRegion(
                            key: const ValueKey<String>(
                              'seatlayer-picker-prompt-transition',
                            ),
                            enabled: buyerPrompt != null,
                            child: PickerPromptTransition(
                              readingOrder: SeatLayerPickerReadingOrder.prompt,
                              // No wash by default: the runtime itself pales the
                              // venue outside the focused seat's section while a
                              // card asks, and the neighbours keep their ink and
                              // numbers, as on the web. A host that wants a wash
                              // sets the slot. The 3D scene never gets one.
                              scrimColor: venue3DUp
                                  ? const Color(0x00000000)
                                  : resolved.styles.scrimColor ??
                                      const Color(0x00000000),
                              // The seat it asks about is what the glass behind the
                              // card leaves clear. In the scene the seat IS the
                              // picture, so there is nothing to spotlight.
                              seatCard: seatCardUp,
                              docked: true,
                              anchor: seatCard3D ||
                                      !chrome.seatCardGlass ||
                                      cardSeat == null
                                  ? null
                                  : _spotlightAnchor(
                                      controller.screenPointOf(cardSeat),
                                    ),
                              veiled: prompt.area &&
                                  !venue3DUp &&
                                  chrome.seatCardGlass,
                              reach: pickerCardReach(
                                controller,
                                cardSeat,
                                removing: removing,
                              ),
                              follow: seatFollow,
                              topInset: topBand,
                              onDismiss: dismissPrompt,
                              onCardTop: seatCardUp ? _measuredCardTop : null,
                              // A page that has failed has nothing to ask about.
                              child: statusOverlay == null ? buyerPrompt : null,
                            ),
                          ),
                    // Above the card, never under it: a message is the reply to
                    // the press that opened the card.
                    notices: PickerPhoneNotices(
                      toastInset: math.max(messageBand, cardBand),
                      stateInset: bottomBand,
                      showExtendHoldPrompt:
                          chrome.extendHoldPromptFor(phone: true),
                      toast: widget.builders.toast,
                      onCheckout: _checkoutAndAnnounce,
                      status: statusOverlay,
                    ),
                    sheet: !chrome.showTicketPanel
                        ? null
                        : seatLayerReadingOrder(
                            SeatLayerPickerReadingOrder.sheet,
                            PickerPausedWhileConfirming(
                              key: const ValueKey<String>(
                                  'seatlayer-picker-sheet-pause'),
                              confirming: seatCardUp,
                              child: sheet,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    final canPop = !_ownsBackGesture(state);
    final themed = Theme(
      // One function themes every native surface, this composition and any
      // route it pushes alike; see seatLayerPickerMaterialTheme.
      data: seatLayerPickerMaterialTheme(context, resolved),
      // The sides are the picker's own to keep clear. Held sideways, a phone's
      // camera cutout or curved edge is a side inset, and a host that mounts
      // the picker bare, as the example does, gives it no SafeArea: only the
      // header stepped clear, and the prices, the map's chrome and the cart
      // stood under the cutout. Inside SeatLayerPickerPage, or held upright,
      // there is no side inset left, and this changes nothing.
      child: ColoredBox(
        color: resolved.background,
        child: PickerStillSize(
          still: controller.suiteFormOpen,
          child: SafeArea(top: false, bottom: false, child: body),
        ),
      ),
    );
    // The rung ladder. Android predictive back and the iOS edge swipe both
    // arrive here, so one gesture walks seat card → section → overview →
    // dismiss instead of leaving the picker on the buyer's first try out.
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _climbDown(controller, state);
      },
      child: SeatLayerMapChromeScope(
        latch: _mapChromeLatch,
        child: PickerTapAreaRoot(
          latch: _mapChromeLatch,
          child: PickerBuildersScope(builders: widget.builders, child: themed),
        ),
      ),
    );
  }

  /// Whether the picker still has a rung of its own to descend.
  bool _ownsBackGesture(SeatLayerPickerState state) =>
      _sheetExpanded ||
      _hasOpenPrompt(state) ||
      _picker?.hasViewStep == true ||
      _picker?.hasMapStep == true;

  bool _hasOpenPrompt(SeatLayerPickerState state) {
    if (SeatLayerPickerScope.optionsOf(context).readOnly) return false;
    if (state.generalAdmissionCandidate != null) return true;
    return _picker?.suiteRequest != null ||
        _picker?.seatAwaitingConfirmation != null ||
        _picker?.seatAwaitingRemoval != null;
  }

  /// One rung down, in the order the buyer built them up.
  void _climbDown(
    SeatLayerPickerController controller,
    SeatLayerPickerState state,
  ) {
    if (_sheetExpanded) {
      _setSheetExpanded(false);
      return;
    }
    if (controller.hasSeatViewStep) return controller.stepBackInView();
    if (_hasOpenPrompt(state)) {
      final pending = controller.seatAwaitingConfirmation;
      if (state.generalAdmissionCandidate != null) {
        controller.leaveStandingArea();
        return;
      }
      if (controller.suiteRequest != null) {
        ignorePickerAction(_dismissSuite(controller));
        return;
      }
      if (pending != null) {
        if (controller.isAnswering) return;
        ignorePickerAction(_removeSeat(controller, pending.label));
        return;
      }
      // Backing out of the remove question keeps the seat, exactly as Cancel
      // does: Back is a way out of the card, not an answer to it.
      if (controller.seatAwaitingRemoval != null) {
        controller.dismissSeatRemoval();
        return;
      }
    }
    if (controller.hasViewStep) return controller.stepBackInView();
    if (controller.hasMapStep) {
      // Keep the web rung ladder: seats -> section -> venue, one Back gesture
      // at a time. The next snapshot decides whether another rung remains.
      ignorePickerAction(controller.zoomOut());
    }
  }

  bool _dockVisible(SeatLayerPickerState state) =>
      state.snapshot?.map.rung == 'seats' &&
      state.snapshot?.map.focusedSectionId != null;

  /// A return to the overview collapses the sheet with it.
  ///
  /// The runtime owns the backdrop tap — tapping the dimmed map outside the
  /// focused section is what produces the rung change — so watching the rung
  /// is how the native chrome hears about it without a new snapshot field.
  void _followRungToPeek(SeatLayerPickerState state) {
    final rung = state.snapshot?.map.rung;
    if (rung == null || rung == _previousRung) return;
    final descended = _previousRung == 'seats' && rung != 'seats';
    _previousRung = rung;
    if (!descended || !_sheetExpanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sheetExpanded) _setSheetExpanded(false);
    });
  }

  Future<void> _confirmSeat(SelectedSeat seat) async {
    if (!mounted) return;
    _picker?.markSeatAnswered(seat.label);
    unawaited(_picker?.addedCardGone.then((_) => _returnFocusToMap()));
  }

  /// Put the buyer back on the map once the card that took the screen is done.
  ///
  /// After the frame that unmounts the card: requesting focus while the node
  /// that has it is still mounted is a request the framework immediately
  /// overrides. With the page's own buttons up it is the page that takes the
  /// reader back, to the seat that was pressed.
  void _returnFocusToMap() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _picker?.mapIsReadable == true) return;
      if (_mapFocus.canRequestFocus) _mapFocus.requestFocus();
    });
  }

  /// Every checkout control on either layout hands over through here, so a
  /// host's `onContinue` hears the same handoff its `onCheckout` gets.
  Future<void> _checkoutAndAnnounce(SeatLayerCheckoutHandoff handoff) async {
    SeatLayerPickerScope.callbacksOf(context).onContinue?.call(handoff);
    await widget.onCheckout(handoff);
  }

  void _syncMapInteraction(
    SeatLayerPickerController controller, {
    required bool enabled,
    required Duration unlockDelay,
  }) {
    if (_mapInteractionEnabled == enabled) return;
    _mapInteractionEnabled = enabled;
    _mapUnlockTimer?.cancel();
    _mapUnlockTimer = null;
    final generation = ++_mapInteractionGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _mapInteractionGeneration) return;
      // Keep the runtime inert while the old card completes its exit. A fast
      // second tap would otherwise land on the WebView through the fading
      // native surface. Locking is immediate; only unlocking waits — and the
      // wait is a real timer so route teardown can cancel it.
      if (enabled && unlockDelay > Duration.zero) {
        _mapUnlockTimer = Timer(unlockDelay, () {
          _mapUnlockTimer = null;
          _pushMapInteraction(controller, enabled, generation);
        });
        return;
      }
      _pushMapInteraction(controller, enabled, generation);
    });
  }

  void _pushMapInteraction(
    SeatLayerPickerController controller,
    bool enabled,
    int generation,
  ) {
    if (!mounted ||
        generation != _mapInteractionGeneration ||
        _mapInteractionEnabled != enabled) {
      return;
    }
    // The Flutter hit-test gate remains the fallback for a transport that
    // disappears during route teardown, so a failure here is not an error.
    ignorePickerAction(controller.setMapInteractionEnabled(enabled));
  }

  /// Start, or retire, the wait for the map to be framed.
  ///
  /// Called from `build`. The clock starts when the picker becomes ready and
  /// is thrown away the moment the map is framed — or the runtime is reloaded
  /// and the phase leaves ready, which is when the next wait may begin.
  void _syncFramingGrace(SeatLayerPickerState state) {
    final waiting =
        state.phase == SeatLayerPickerPhase.ready && !state.mapFramed;
    if (!waiting) {
      _framingGraceTimer?.cancel();
      _framingGraceTimer = null;
      if (state.phase != SeatLayerPickerPhase.ready) {
        _framingGraceLapsed = false;
      }
      return;
    }
    if (_framingGraceLapsed || _framingGraceTimer != null) return;
    _framingGraceTimer = Timer(_mapFramingGrace, () {
      _framingGraceTimer = null;
      if (!mounted) return;
      setState(() => _framingGraceLapsed = true);
    });
  }

  /// The card's own layout says where its top edge is, one frame after it
  /// arrived. A card that stays as it is builds nothing again.
  void _measuredCardTop(double top) {
    if (!mounted || _cardTop == top) return;
    setState(() => _cardTop = top);
  }

  /// What the card at the foot covers of a map [mapHeight] tall.
  double _cardBand(double mapHeight, double topInset) => switch (_cardTop) {
        null => 0,
        final top => seatLayerConfirmSheetBand(
            cardTop: top,
            mapHeight: mapHeight,
            topInset: topInset,
          ),
      };

  /// Hand the runtime the current chrome bands.
  ///
  /// Called from `build`, which is where the numbers are known. The controller
  /// defers delivery until after the frame, drops repeats and coalesces a
  /// frame's calls into one command.
  ///
  /// Deliberately reported on every build rather than only when the numbers
  /// move: an unchanged report costs nothing past the controller's own
  /// de-duplication, and it is what tells the picker the map has been framed
  /// once the runtime is ready — see [SeatLayerPickerState.mapFramed].
  void _reportViewportInsets(SeatLayerViewportInsets insets) {
    _reportedInsets = insets;
    final controller = SeatLayerPickerScope.controllerOf(context);
    ignorePickerAction(controller.setViewportInsets(insets));
  }

  @override
  void dispose() {
    _mapFocus.dispose();
    _mapUnlockTimer?.cancel();
    _framingGraceTimer?.cancel();
    // The runtime outlives this layout during a route swap, and chrome that is
    // gone must not keep cropping the venue.
    if (_reportedInsets != null &&
        _reportedInsets != SeatLayerViewportInsets.zero) {
      ignorePickerAction(
        _picker?.setViewportInsets(null) ?? Future<void>.value(),
      );
    }
    if (_regions.rects.isNotEmpty) {
      ignorePickerAction(
        _picker?.setBlockedRegions(const <SeatLayerBlockedRegion>[]) ??
            Future<void>.value(),
      );
    }
    // The map is not put back: the runtime either goes with this layout or
    // is re-framed by whatever mounts next.
    _seatLift.forget();
    _seatOver3D.forget();
    _regions.dispose();
    super.dispose();
  }

  /// Give a seat back because the buyer tapped the map around its card.
  ///
  /// The scrim is not decoration: it is the rest of the venue, and tapping it
  /// means "not this one" as plainly as the button does. It answers the same
  /// way the button does, cue included.
  Future<void> _dismissSeatCard(
    SeatLayerPickerController controller,
    SelectedSeat seat, {
    bool removing = false,
  }) async {
    if (controller.isAnswering) return;
    controller.emitHaptic(PickerHapticCue.cardCancelled);
    // Only where the seat was a candidate. Tapping around a REMOVE card is the
    // buyer not answering it, and the seat they already have stays theirs — a
    // stray press on the map must never be the thing that empties a cart.
    if (removing) {
      controller.dismissSeatRemoval();
      return;
    }
    await _removeSeat(controller, seat.label);
  }

  /// The buyer is not asking for this suite: the light goes off its seats.
  Future<void> _dismissSuite(SeatLayerPickerController controller) async {
    controller.emitHaptic(PickerHapticCue.cardCancelled);
    await controller.dismissSuiteRequest();
    if (mounted) _returnFocusToMap();
  }

  /// Keeps the suite [seatId] is in clear of its card on the wide layout, the
  /// one card there that stands at the foot of the map.
  void _liftWide(String? seatId, {required int revision}) {
    final lifted = _wideLift;
    _wideLift = seatId != null;
    if (seatId == null && !lifted) return _seatLift.forget();
    if (!(_picker?.supportsSeatFraming ?? false)) return;
    final mapHeight = _mapBox()?.size.height ?? 0;
    _seatLift.sync(
      seatId: seatId,
      mapHeight: mapHeight,
      top: 0,
      bottom: 0,
      sheet: _cardBand(mapHeight, 0),
      revision: revision,
    );
    if (!_seatLift.pending) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  /// What the card about [seatId] covers of the 3D view.
  void _tellScene(String? seatId, double topInset) {
    final height = _mapBox()?.size.height ?? 0;
    final covered = _cardBand(height, topInset);
    _seatOver3D.sync(seatId: seatId, mapHeight: height, covered: covered);
  }

  Future<void> _removeSeat(
    SeatLayerPickerController controller,
    String label,
  ) async {
    // A removal the page refuses throws, and the card stays to be answered.
    await controller.removeObject(label);
    // Giving a seat back ends the same dialog accepting one does, so the
    // buyer is put back in the same place either way.
    if (mounted) _returnFocusToMap();
  }
}
