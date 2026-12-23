/// The composition root: how the phone and wide layouts put the parts together.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../open_enums.dart';
import '../payloads.dart';
import '../seat_layer_map_chrome.dart';
import 'picker_internal.dart';
import 'picker_tap_area.dart';
import 'picker_builders.dart';
import 'picker_cart_list.dart';
import 'seat_layer_picker.dart';
import 'picker_seat_confirmation.dart';
import 'picker_seat_lift.dart';
import 'picker_states.dart';
import 'picker_status_views.dart';
import 'picker_toast.dart';
import 'picker_best_seats.dart';
import 'picker_blocked_regions.dart';
import 'picker_cart_sheet.dart';
import 'picker_map_over_sheet.dart';
import 'picker_confirm_card.dart';
import 'picker_connection_status.dart';
import 'picker_header.dart';
import 'picker_layout.dart';
import 'picker_legend.dart';
import 'picker_map_controls.dart';
import 'picker_venue_3d.dart';
import 'picker_price_list.dart';
import 'picker_wide_panel.dart';
import 'picker_dock_bar.dart';
import 'picker_floor_strip.dart';
import 'picker_floor_strip_touch.dart';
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
import 'picker_prompts.dart';
import 'picker_seat_view_chrome.dart';
import 'picker_section_navigator.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

const double _badgeGap = PickerPhoneTop.gap;
const double _mapInset = PickerPhoneTop.inset;
const double _railTop = PickerPhoneTop.railTop;

/// The widest the connection status is drawn on a wide map.
const double _wideStatusMaxWidth = 360;

/// How much closer to the foot the card rests in 3D: ten, not fourteen.
const double _cardLift3D = seatLayerConfirmCardRestInset -
    SeatLayerSizeTokens.confirmCardImmersiveRestInset;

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

  /// What the raised seat card covers, as a bottom viewport inset.
  ///
  /// Zero until a card has been laid out and measured. The card is built from
  /// the seat's own facts — a photo strip or the rail that stands in for it,
  /// tiers, notices — so its height is not a constant this layout can know in
  /// advance, and the runtime cannot frame the map above a sheet whose size
  /// nobody has reported. See [_reportSheetBand].
  double _sheetBand = 0;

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

  Widget _part(
    BuildContext context,
    SeatLayerPickerPartBuilder? builder,
    Widget child,
  ) {
    if (builder == null) return child;
    final controller = SeatLayerPickerScope.controllerOf(context);
    return builder(
      context,
      SeatLayerPickerPartContext(
        state: controller.state,
        controller: controller,
        defaultChild: child,
      ),
    );
  }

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
        // NO DOCK ON THE PHONE by default. The bar
        // is auto-resolved wide-only, and the drop-in mounts it only in the
        // narrow branch, so by default nothing docks anywhere and a phone's
        // bottom-corner controls sit at the map's own edge. A host that asks
        // for it explicitly gets it back, on the phone, exactly as before.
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
        final map = _part(
          context,
          widget.builders.map,
          SeatLayerPickerMap(key: _mapKey),
        );
        final header = _part(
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
            : _part(
                context,
                widget.builders.legend ?? widget.builders.priceRail,
                chrome.showPriceRail
                    ? (wide
                        ? const SeatLayerWidePriceList()
                        : const SeatLayerPriceLegend(compact: true))
                    : const SizedBox.shrink(),
              );
        // The panel names the prices only while there are prices under it.
        final pricesUp = !panoramaUp &&
            chrome.showPriceRail &&
            state.categories.any((category) => !category.notForSale);
        final sections = _part(
          context,
          widget.builders.sectionNavigator,
          const SeatLayerPickerSectionNavigator(),
        );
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
                child: _part(
                  context,
                  widget.builders.floorStrip,
                  chrome.showFloorStrip
                      ? SeatLayerFloorStripTouch(
                          compact: !wide, enabled: stripRoom > 0)
                      : const SizedBox.shrink(),
                ));
        // Nothing is drawn on a venue with one floor, so nothing is reserved
        // either: the band is reported only when the strip is really there.
        final floorStripUp = !panoramaUp &&
            chrome.showFloorStrip &&
            (state.snapshot?.map.floors.length ?? 0) > 1;
        final floorStripHeight = SeatLayerFloorStrip.heightFor(compact: !wide);
        // Held sideways the map is short, and the levels stand on its top
        // line, between the badge and the Map/3D control, where all three fit.
        final screen = MediaQuery.sizeOf(context);
        final floorOneLine = floorStripUp &&
            !venue3DUp &&
            !wide &&
            screen.width > screen.height &&
            PickerPhoneTop.fitsOneLine(
              width: constraints.maxWidth,
              badge: state.isTestEvent ? _badgeWidth : 0,
              control: viewModeControlUp ? _controlWidth : 0,
              pill: _pillWidth,
            );
        final floorStripBelow = floorStripUp && !floorOneLine;
        final dock = _part(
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
            : _part(
                context,
                widget.builders.accessibilityFilters,
                const SeatLayerPickerAccessibilityFilters(compact: true),
              );
        final tray = _part(
          context,
          widget.builders.selectionTray,
          wide ? const SeatLayerWidePanelTickets() : const SeatLayerCartList(),
        );
        final checkout = _part(
          context,
          widget.builders.checkoutBar,
          wide
              ? SeatLayerWideCheckoutFoot(onCheckout: _checkoutAndAnnounce)
              : SeatLayerBookButton(onCheckout: _checkoutAndAnnounce),
        );
        final sheet = _part(
          context,
          widget.builders.cartSheet,
          SeatLayerCartSheet(
            expanded: _sheetExpanded,
            onExpandedChanged: _setSheetExpanded,
            onCheckout: _checkoutAndAnnounce,
          ),
        );
        // What chrome standing on the map's bottom edge has to clear.
        final mapChromeBottom =
            _mapInset + (dockUp ? SeatLayerDockBar.heightFor(context) : 0.0);
        final venue3D = panoramaUp
            ? const SizedBox.shrink()
            : _part(
                context,
                widget.builders.venue3D,
                SeatLayerVenue3D(
                  // The scene's chrome starts at the map's edge: the prices
                  // are a row above the map, not a band on it.
                  topInset: immersiveTopInset,
                  bottomInset: mapChromeBottom,
                ),
              );
        // The panorama is full-screen web content inside the map surface, so
        // its words are drawn over the same box the picture fills.
        final seatViewChrome = _part(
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
            : _part(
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
                        accessibilityControl: accessibility,
                      )
                    : const SizedBox.shrink(),
              );
        final best = _part(
          context,
          widget.builders.bestAvailable,
          const SeatLayerBestSeatsForm(),
        );
        final actionError = _part(
          context,
          widget.builders.actionError,
          const SeatLayerPickerActionError(),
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
        final cardSeat = pendingSeat ?? removalSeat;
        final removing = removalSeat != null;
        // The sheet never opens itself: a sheet that springs up on every pick
        // covers the map the buyer is still choosing from. It does collapse
        // itself when a seat card opens over the map, which is the tap the
        // runtime does report to native chrome.
        if (cardSeat != null && _sheetExpanded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _sheetExpanded) _setSheetExpanded(false);
          });
        }
        _followRungToPeek(state);
        // Whether the prompt below is the seat card at the foot of the map,
        // which is the one prompt that arrives as a moment of its own rather
        // than as a dialog.
        var seatCardUp = false;
        // The same for the wide layout's card, which stands beside its seat.
        var seatCardWide = false;
        final seatFollow = cardSeat == null
            ? null
            : (points: controller.focusPoint, seatId: cardSeat.id);
        final Widget? buyerPrompt;
        // The panorama shows one seat's own view: nothing is asked over it, and
        // it stays the buyer's to turn. The question waits under it.
        if (panoramaUp) {
          buyerPrompt = null;
        } else if (!options.readOnly &&
            state.generalAdmissionCandidate != null) {
          buyerPrompt = _part(
            context,
            widget.builders.generalAdmissionPrompt,
            const SeatLayerPickerGeneralAdmissionPrompt(),
          );
        } else if (pendingSeat?.objectType == ObjectType.table &&
            pendingSeat?.suite == null &&
            pendingSeat?.bookingMode == 'variable') {
          buyerPrompt = _part(
            context,
            widget.builders.tablePrompt,
            SeatLayerPickerTablePrompt(
              key: ValueKey<String>(_question(controller, pendingSeat!)),
              table: pendingSeat,
              onConfirm: _confirmSeat,
              onCancel: (seat) => _removeSeat(controller, seat.label),
            ),
          );
        } else if (cardSeat != null && chrome.showConfirmCard) {
          final capabilities = state.snapshot?.capabilities ?? const <String>{};
          final onViewFromSeat =
              options.enableSeatView && capabilities.contains('seatView')
                  ? (SelectedSeat seat) =>
                      _inspectSeat(() => controller.openSeatView(seat))
                  : null;
          final onShow3D = options.enable3D && capabilities.contains('venue3d')
              ? (SelectedSeat seat) =>
                  _inspectSeat(() => controller.showSeatIn3D(seat))
              : null;
          // The phone gets the card at the foot of the map, the wide layout
          // beside the seat. Over the 3D scene, which reports no such place,
          // the wide layout has the phone's card too.
          seatCardUp = !wide || venue3DUp;
          seatCardWide = !seatCardUp && !removing;
          // The primary answer is whichever answer the card is asking for, and
          // Cancel is always "leave it as it was": for an add that drops the
          // candidate, for a remove that keeps the seat.
          final onPrimary = removing
              ? (SelectedSeat seat) => _removeSeat(controller, seat.label)
              : _confirmSeat;
          final onSecondary = removing
              ? (SelectedSeat seat) => controller.dismissSeatRemoval()
              : (SelectedSeat seat) => _removeSeat(controller, seat.label);
          // Only the phone's card carries the second question, so a retap
          // raises that card in either width.
          buyerPrompt = wide && !removing && !venue3DUp
              ? _part(
                  context,
                  widget.builders.seatConfirmation,
                  SeatLayerPickerSeatConfirmation(
                    key: ValueKey<String>(_question(controller, cardSeat)),
                    seat: cardSeat,
                    onConfirm: onPrimary,
                    onCancel: onSecondary,
                    onViewFromSeat: onViewFromSeat,
                    onShow3D: onShow3D,
                  ),
                )
              : _part(
                  context,
                  widget.builders.confirmCard ??
                      widget.builders.seatConfirmation,
                  SeatLayerConfirmCard(
                    // An add and a remove about the same seat are two
                    // different questions, so they are two different cards.
                    key: ValueKey<String>(
                      '${removing ? 'remove' : 'add'}:'
                      '${_question(controller, cardSeat)}',
                    ),
                    seat: cardSeat,
                    mode: removing
                        ? SeatLayerConfirmCardMode.remove
                        : SeatLayerConfirmCardMode.add,
                    onConfirm: onPrimary,
                    onCancel: onSecondary,
                    onViewFromSeat: onViewFromSeat,
                    onShow3D: onShow3D,
                  ),
                );
        } else {
          buyerPrompt = null;
        }
        // The same card over the scene, in its own dimensions.
        final seatCard3D = seatCardUp && venue3DUp;
        // An immersive inspection takes the card off the picture, not the
        // question: its seat stays out of the totals until it is answered.
        controller.setConfirmCardSeat(
          pendingSeat != null &&
                  chrome.showConfirmCard &&
                  state.generalAdmissionCandidate == null &&
                  pendingSeat.bookingMode != 'variable'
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
                ? ColoredBox(
                    color: pickerAlpha(resolved.background, .84),
                    child: _part(
                      context,
                      widget.builders.loading,
                      const SeatLayerPickerLoadingView(),
                    ),
                  )
                : switch (state.phase) {
                    SeatLayerPickerPhase.failed ||
                    SeatLayerPickerPhase.unavailable
                        when state.phase == SeatLayerPickerPhase.failed ||
                            widget.builders.error != null =>
                      // Opaque: the page under it has words of its own.
                      ColoredBox(
                        color: pickerAlpha(resolved.background, 1),
                        child: _part(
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
        final mapSurface = Semantics(
          // One node, and it says so. The seats are drawn on a canvas inside
          // the web view, which exposes nothing to assistive technology: a
          // buyer listening to this screen cannot explore the venue, and the
          // honest thing is to name the region and say where the controls
          // that DO pick a seat are, rather than leave a silent rectangle
          // filling most of the screen. Per-seat nodes are a runtime gap —
          // see `design/picker-spec.md` 4.9.
          container: true,
          label: strings.venueMap(
            state.event?.venue ?? state.event?.name ?? strings.venueView,
          ),
          hint: strings.venueMapHint,
          child: Focus(
            focusNode: _mapFocus,
            child: IgnorePointer(
              // A platform view joins iOS gesture recognition before the overlay
              // does: visual stacking alone does not prevent tap-through.
              ignoring: mapCovered,
              child: map,
            ),
          ),
        );
        _syncMapInteraction(
          controller,
          enabled: !mapCovered,
          unlockDelay: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.exit,
          ),
        );

        final dismissSeatCard = seatCardUp && cardSeat != null
            ? () => ignorePickerAction(
                  _dismissSeatCard(controller, cardSeat, removing: removing),
                )
            : null;

        if (wide) {
          // The wide composition puts its chrome beside the map rather than
          // on it, so the runtime frames against the whole surface again.
          _reportViewportInsets(SeatLayerViewportInsets.zero);
          _seatLift.forget();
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
                      Expanded(
                        child: SeatLayerMapChromeStack(
                          latch: _mapChromeLatch,
                          children: [
                            Positioned.fill(child: mapSurface),
                            PositionedDirectional(
                                top: _mapInset,
                                start: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                    child: PickerMeasuredWidth(
                                        onWidth: (width) =>
                                            _measuredTop(badge: width),
                                        child: testBadge))),
                            if (!panoramaUp)
                              Positioned.fill(
                                child: SeatLayerPickerConnectionStatus(
                                  place: PickerPhoneTop.connectionPlace(
                                    top: _mapInset,
                                    badgeWidth:
                                        state.isTestEvent ? _badgeWidth : 0,
                                    controlWidth: 0,
                                    maxWidth: _wideStatusMaxWidth,
                                  ),
                                ),
                              ),
                            // The column stands at the map's bottom end.
                            PositionedDirectional(
                                bottom: _mapInset,
                                end: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                    child: PickerControlsWhileAsking(
                                        asking: seatCardUp || seatCardWide,
                                        child: controls))),
                            if (floorListUp(chrome, widget.builders, false))
                              const PositionedDirectional(
                                start: _mapInset,
                                bottom: _mapInset,
                                child: SeatLayerMapChromeRegion(
                                  child: SeatLayerPickerFloorSelector(),
                                ),
                              ),
                            Positioned.fill(child: seatViewChrome),
                            if (!panoramaUp)
                              Positioned.fill(
                                key: const ValueKey<String>(
                                  'seatlayer-picker-prompt-transition',
                                ),
                                child: SeatLayerMapChromeRegion(
                                  enabled: buyerPrompt != null,
                                  child: PickerPromptTransition(
                                    // The scene keeps its picture: no wash.
                                    scrimColor: venue3DUp
                                        ? const Color(0x00000000)
                                        : pickerAlpha(
                                            resolved.background,
                                            .64,
                                          ),
                                    seatCard: seatCardUp,
                                    beside: seatCardWide
                                        ? controller.screenPointOf(cardSeat!)
                                        : null,
                                    follow: seatFollow,
                                    onDismiss: dismissSeatCard,
                                    child: buyerPrompt,
                                  ),
                                ),
                              ),
                            // --- toasts and buyer-facing states (P4) ---
                            Positioned.fill(
                              child: SeatLayerPickerToastLayer(
                                onCheckout: _checkoutAndAnnounce,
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
                      Container(
                        width: SeatLayerSizeTokens.widePanelWidth,
                        decoration: BoxDecoration(
                          color: resolved.surface,
                          // The edge that meets the map: the start edge, so
                          // the hairline follows the panel to the left in a
                          // right-to-left language.
                          border: BorderDirectional(
                            start: BorderSide(color: resolved.divider),
                          ),
                        ),
                        // Until the first snapshot the panel holds its shape
                        // in grey bars rather than standing empty.
                        child: state.phase == SeatLayerPickerPhase.initializing
                            ? SeatLayerWidePanelLoading(
                                ticketPrices: strings.ticketPrices,
                              )
                            : Column(
                                children: [
                                  if (pricesUp)
                                    SeatLayerWidePanelHeading(
                                        strings.ticketPrices),
                                  prices,
                                  // Beside the map rather than on it, so the wide
                                  // layout reports no band for it.
                                  if (floorStripUp)
                                    Padding(
                                      padding:
                                          EdgeInsets.only(top: 8 - stripRoom),
                                      child: floorStrip,
                                    ),
                                  sections,
                                  SeatLayerWidePanelHeading.seats(
                                      strings.yourSeats),
                                  // The filter control used to be repeated here,
                                  // under the best-seats card, while a second copy
                                  // stood in the map's bottom-left corner. One
                                  // control, in the map's column.
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                    child: best,
                                  ),
                                  SeatLayerWidePanelCart(tray: tray),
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
        // `‹ Back to venue` is drawn only once the scene is aimed at a seat,
        // so only then does anything stand in the badge's corner.
        final backPillUp = venue3DUp && chrome.showVenue3DChrome && targeted;
        // One chrome row, not map chrome: the prices and the Map/3D control
        // are a band of their own between the header and the map, so the last
        // chip is never clipped under the control and no seat number is read
        // through either of them.
        //
        // The immersive scene has no rail: a price is a fact about a seat, and
        // in 3D the buyer is choosing where to stand, not what to spend. The
        // band would also cost the scene forty-four points of sky.
        final railUp = !panoramaUp && !venue3DUp && chrome.showPriceRail;
        // The band caps the map the way the header does, so it takes the map
        // chrome palette and goes dark with the immersive scene.
        final railTheme = seatLayerMapChromeThemeOf(context);
        final topRail = Material(
          color: railTheme.surface,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: railTheme.divider)),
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
        final topBand = PickerPhoneTop.topBand(
          panorama: panoramaUp,
          testBadge: state.isTestEvent,
          venue3D: venue3DUp,
          backPill: backPillUp,
          backPillInset: immersiveTopInset,
          viewModeControl: viewModeControlUp,
          floorStrip: floorStripBelow,
          floorStripHeight: floorStripHeight,
        );
        final bottomBand = PickerPhoneTop.bottomBand(
          chrome: chrome,
          seated: targeted,
          dockLift: dockLift,
          venue3D: venue3DUp,
        );
        // The seat card is a fixed sheet, and the MAP is what moves out from
        // under it. The runtime frames every fit and every focus glide inside
        // the insets the host reports, so the sheet's own band is reported
        // along with the rest of the chrome for exactly as long as it is up:
        // a sheet the runtime has not been told about is a sheet the venue
        // goes on being framed underneath, which is how a tapped seat came to
        // sit hundreds of points above the card asking about it. The band is
        // measured from the foot of the map surface and already contains
        // [bottomBand], so the larger of the two is the whole story. In 3D the
        // scene frames itself and the card rests over the picture.
        //
        // Where the runtime can PAN a seat into place (`picker.frameSeat`),
        // the sheet is deliberately NOT reported: an inset re-frames the
        // section and changes the zoom, where the web sheet lifts the seat at
        // unchanged zoom and puts the map back when the card leaves. The lift
        // folds the sheet into its own fraction instead — see
        // `picker_seat_lift.dart`. An older runtime keeps the inset.
        final sheetBand = seatCardUp && !seatCard3D ? _sheetBand : 0.0;
        final liftsSeat = controller.supportsSeatFraming;
        _reportViewportInsets(
          SeatLayerViewportInsets(
            top: topBand,
            bottom:
                !liftsSeat && sheetBand > bottomBand ? sheetBand : bottomBand,
          ),
        );
        // The pull-back after an add waits for the chip to land (web 0.84.1):
        // the map moving under a chip still in flight read as two motions
        // fighting. The controller rebuilds this layout when the landing ends.
        final landing = sheetBand == 0 && controller.cartLanding;
        if (liftsSeat && !landing) {
          final mapHeight = _mapBox()?.size.height ?? 0;
          _seatLift.sync(
            seatId: sheetBand > 0 ? cardSeat?.id : null,
            mapHeight: mapHeight,
            top: topBand,
            bottom: bottomBand,
            sheet: sheetBand,
            revision: state.revision,
          );
          // Keep building while the map is still changing size under the
          // card, or while the lift is waiting for it to hold still: the
          // sheet collapsing to peek is an animation, and each frame of it
          // changes the height the lift is folded against.
          if (_seatLift.pending || (seatCardUp && !seatCard3D)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final now = _mapBox()?.size.height ?? 0;
              if (now != mapHeight || _seatLift.pending) setState(() {});
            });
          }
        }
        // Chrome that moved without rebuilding — a column riding up as the
        // dock arrives — reports where it is now.
        _regions.remeasureAfterFrame();
        final badgeTop = PickerPhoneTop.testBadgeTop(
          venue3D: venue3DUp,
          backPill: backPillUp,
          backPillInset: immersiveTopInset,
          viewModeControl: viewModeControlUp,
          floorStrip: floorStripBelow,
          floorStripHeight: floorStripHeight,
        );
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
                // The whole map band takes its own place in the order, so the
                // Column's four rows are all keyed: a group with some keys and
                // some without falls back to geometry for the unkeyed ones,
                // which is how the map came to be read before the prices.
                child: PickerMapOverSheet(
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
                                        (SeatLayerPickerViewModeControl.height -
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
                                onWidth: (width) => _measuredTop(badge: width),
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
                        if (floorListUp(chrome, widget.builders, venue3DUp))
                          PositionedDirectional(
                            start: _mapInset,
                            // The map's own bottom-left edge again: the ♿ disc
                            // that used to stand above it moved into the map's
                            // control column on the other side.
                            bottom: dockLift + _mapInset,
                            child: seatLayerReadingOrder(
                              SeatLayerPickerReadingOrder.mapChrome,
                              const SeatLayerMapChromeRegion(
                                child: SeatLayerPickerFloorSelector(),
                              ),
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
                        if (!panoramaUp)
                          Positioned.fill(
                            key: const ValueKey<String>(
                              'seatlayer-picker-prompt-transition',
                            ),
                            child: SeatLayerMapChromeRegion(
                              enabled: buyerPrompt != null,
                              child: PickerPromptTransition(
                                readingOrder:
                                    SeatLayerPickerReadingOrder.prompt,
                                // No wash by default: the runtime itself pales the
                                // venue outside the focused seat's section while a
                                // card asks, and the neighbours keep their ink and
                                // numbers, as on the web. A host that wants a wash
                                // over the whole map sets the slot.
                                // The 3D scene never gets one.
                                scrimColor: venue3DUp
                                    ? const Color(0x00000000)
                                    : resolved.styles.scrimColor ??
                                        const Color(0x00000000),
                                // The card is the phone's fixed sheet, and the seat
                                // it asks about is what the glass behind it leaves
                                // clear. In the scene the seat IS the picture, so
                                // there is nothing to spotlight and the card simply
                                // rests over it.
                                seatCard: seatCardUp,
                                anchor: seatCard3D ||
                                        !chrome.seatCardGlass ||
                                        cardSeat == null
                                    ? null
                                    : _spotlightAnchor(
                                        controller.screenPointOf(cardSeat),
                                      ),
                                follow: seatFollow,
                                topInset: topBand,
                                // With no anchor in 3D this band only sets where the
                                // card rests, so the lift is spent here.
                                bottomInset:
                                    bottomBand - (seatCard3D ? _cardLift3D : 0),
                                onDismiss: dismissSeatCard,
                                onSheetBand:
                                    seatCardUp ? _reportSheetBand : null,
                                child: buyerPrompt,
                              ),
                            ),
                          ),
                        // --- toasts and buyer-facing states (P4) ---
                        // Above the card, never over it: the message is the reply to
                        // the tap that opened the card, and a reply printed across
                        // Cancel / Add seat is a reply the buyer has to move to read.
                        Positioned.fill(
                          child: seatLayerReadingOrder(
                            SeatLayerPickerReadingOrder.notice,
                            SeatLayerTypeScale.state(
                              child: SeatLayerPickerToastLayer(
                                bottomInset: bottomBand,
                                lifted: seatCardUp,
                                onCheckout: _checkoutAndAnnounce,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: seatLayerReadingOrder(
                            SeatLayerPickerReadingOrder.notice,
                            SeatLayerTypeScale.state(
                              child: SeatLayerPickerStateLayer(
                                bottomInset: bottomBand,
                                showExtendHoldPrompt:
                                    chrome.extendHoldPromptFor(phone: !wide),
                              ),
                            ),
                          ),
                        ),
                        // --- end toasts and buyer-facing states ---
                        Positioned.fill(
                          child: seatLayerReadingOrder(
                            SeatLayerPickerReadingOrder.notice,
                            SeatLayerTypeScale.state(
                              child:
                                  PickerStatusOverlay(overlay: statusOverlay),
                            ),
                          ),
                        ),
                      ],
                    ),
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
        child: SafeArea(top: false, bottom: false, child: body),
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
        child: PickerTapAreaRoot(latch: _mapChromeLatch, child: themed),
      ),
    );
  }

  /// Whether the picker still has a rung of its own to descend.
  bool _ownsBackGesture(SeatLayerPickerState state) =>
      _sheetExpanded ||
      _hasOpenPrompt(state) ||
      state.snapshot?.map.rung == 'seats';

  bool _hasOpenPrompt(SeatLayerPickerState state) {
    if (SeatLayerPickerScope.optionsOf(context).readOnly) return false;
    if (state.generalAdmissionCandidate != null) return true;
    return _picker?.seatAwaitingConfirmation != null ||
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
    if (_hasOpenPrompt(state)) {
      final pending = controller.seatAwaitingConfirmation;
      if (state.generalAdmissionCandidate != null) {
        controller.dismissGeneralAdmissionCandidate();
        return;
      }
      if (pending != null) {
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
    if (state.snapshot?.map.rung == 'seats') {
      // Keep the web rung ladder: seats -> section -> venue, one Back gesture
      // at a time. The next snapshot decides whether another rung remains.
      ignorePickerAction(controller.zoomOut());
    }
  }

  /// What a prompt about [seat] is keyed by: the seat, and which question
  /// about it this is, so a seat tapped again gets a card of its own.
  String _question(SeatLayerPickerController controller, SelectedSeat seat) =>
      '${seat.label}#${controller.seatQuestion(seat.label)}';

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
    _returnFocusToMap();
  }

  /// Put the buyer back on the map once the card that took the screen is done.
  ///
  /// After the frame that unmounts the card: requesting focus while the node
  /// that has it is still mounted is a request the framework immediately
  /// overrides.
  void _returnFocusToMap() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _mapFocus.canRequestFocus) _mapFocus.requestFocus();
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

  /// The measured band of a raised seat card, from the card's own layout.
  ///
  /// One frame behind the card's arrival on purpose: the height is a fact
  /// about a laid-out card, and the card is still animating in for another
  /// 320 ms. Dropping repeats here keeps a card whose size never changes from
  /// rebuilding the whole picker on every frame of its entrance.
  void _reportSheetBand(double band) {
    if (!mounted || _sheetBand == band) return;
    setState(() => _sheetBand = band);
  }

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
    _regions.dispose();
    super.dispose();
  }

  Future<void> _inspectSeat(Future<void> Function() action) async {
    if (!mounted) return;
    // The controller only completes after the command is accepted. The
    // runtime's panorama/3D state then hides the card without answering it,
    // so returning to the map restores the same Select/Cancel decision.
    await action();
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
