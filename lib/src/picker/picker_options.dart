import 'dart:async';

import 'package:flutter/widgets.dart';

import '../open_enums.dart';
import '../payloads.dart';
import '../seat_layer_error.dart';
import 'picker_chart_load.dart';
import 'picker_models.dart';
import 'picker_seat_card_options.dart';
import 'picker_strings.dart';

export 'picker_seat_card_options.dart';

/// Receives the hold the buyer is handing to the host's checkout.
typedef SeatLayerCheckoutCallback = FutureOr<void> Function(
    SeatLayerCheckoutHandoff handoff);

/// Renders one amount in one currency.
typedef SeatLayerMoneyFormatter = String Function(
    double amount, String currency);

/// The runtime capability that carries [SeatLayerPickerPricing.categories]
/// and [SeatLayerPickerPricing.objects] to the map: `init.config.pricing` and
/// `cmd picker.setPricing`.
const String seatLayerHostPricingCapability = 'host-pricing-v1';

/// Host-supplied prices for one category and its tiers.
@immutable
class SeatLayerCategoryPricing {
  /// Creates a price override for one category.
  const SeatLayerCategoryPricing({
    this.base,
    this.tiers = const <String, double>{},
  });

  /// Price when the category has no tiers, and for a tier not in [tiers].
  final double? base;

  /// Price per tier id.
  final Map<String, double> tiers;

  /// The runtime's shape: a bare number for a flat price, else
  /// `{ base, tiers }`; null when this entry sets nothing.
  Object? toBridgeJson() {
    if (tiers.isEmpty) return base;
    return <String, Object?>{
      if (base != null) 'base': base,
      'tiers': Map<String, double>.of(tiers),
    };
  }
}

/// Host-supplied price for one seat or table.
///
/// A seat has no base price: it is one price, or one price per tier.
@immutable
class SeatLayerSeatPricing {
  /// One price for this seat, whatever the tier.
  const SeatLayerSeatPricing(double this.price)
      : tiers = const <String, double>{};

  /// One price per tier id for this seat.
  const SeatLayerSeatPricing.tiers(this.tiers) : price = null;

  /// The seat's price, when it has one price for every tier.
  final double? price;

  /// Price per tier id; empty when [price] is set.
  final Map<String, double> tiers;

  /// The runtime's shape: a bare number, else `{ tiers }`; null when this
  /// entry sets nothing.
  Object? toBridgeJson() {
    if (price != null) return price;
    if (tiers.isEmpty) return null;
    return <String, Object?>{'tiers': Map<String, double>.of(tiers)};
  }
}

/// Host-supplied pricing and money formatting.
///
/// [categories] are the prices the buyer is shown — on the price rail, the
/// seat card, the cart and the checkout handoff — in place of the chart's own.
/// A ticketing host that charges from its own catalogue sets them so the map
/// says what checkout will charge; a category it leaves out keeps the chart's
/// price. [objects] price single seats and tables, keyed by their label; a
/// seat the event priced on its own keeps that price unless it is listed
/// here. Display only: the hold is still priced by SeatLayer. Needs a runtime
/// advertising [seatLayerHostPricingCapability]; an older one keeps the chart's
/// prices, and one before runtime 1.0.0 ignores [objects].
@immutable
class SeatLayerPickerPricing {
  /// Creates a pricing override.
  const SeatLayerPickerPricing({
    this.categories = const <String, SeatLayerCategoryPricing>{},
    this.objects = const <String, SeatLayerSeatPricing>{},
    this.formatter,
  });

  /// Price overrides keyed by category key.
  final Map<String, SeatLayerCategoryPricing> categories;

  /// Price overrides for single seats and tables, keyed by their label.
  ///
  /// The label is the booking identity (`SelectedSeat.label`), not the
  /// display label. A seat listed here wins over its category's price.
  final Map<String, SeatLayerSeatPricing> objects;

  /// How every amount in the native chrome is rendered.
  final SeatLayerMoneyFormatter? formatter;

  /// The runtime's `pricing` value, or null when nothing sets a price.
  Map<String, Object?>? toBridgeConfig() {
    final prices = <String, Object?>{
      for (final entry in categories.entries)
        if (entry.value.toBridgeJson() != null)
          entry.key: entry.value.toBridgeJson(),
    };
    final seats = <String, Object?>{
      for (final entry in objects.entries)
        if (entry.value.toBridgeJson() != null)
          entry.key: entry.value.toBridgeJson(),
    };
    if (prices.isEmpty && seats.isEmpty) return null;
    return <String, Object?>{
      if (prices.isNotEmpty) 'prices': prices,
      if (seats.isNotEmpty) 'objects': seats,
    };
  }
}

/// Visibility of the turnkey picker's native chrome.
///
/// These switches affect only [SeatLayerPicker]'s default composition. Every
/// corresponding control remains available as a standalone public widget for
/// hosts that build their own layout.
///
/// The nullable controls default to *auto*, which is per control: the map's
/// zoom discs are drawn on both layouts, the back-to-overview control and the
/// extend-hold card are wide-only — the phone's own header already carries
/// those — and the standalone colourblind toggle and the dock bar are off on
/// both. The floor strip is wide-only; a phone has a level button. Set one explicitly to override that.
@immutable
class SeatLayerPickerChromeOptions {
  /// Creates a chrome visibility set. Defaults are the phone layout.
  const SeatLayerPickerChromeOptions({
    this.showHeader = true,
    this.showPriceRail = true,
    this.showFloorSelector = true,
    bool? showFloorStrip,
    this.showMapControls = true,
    this.showOverviewControl,
    this.showZoomControls,
    this.showZoomToFitControl,
    this.showViewModeControl = true,
    this.showColorblindControl,
    this.showAccessibilityControl = true,
    this.showTicketPanel = true,
    this.showDockBar,
    this.showConfirmCard = true,
    this.showVenue3DChrome = true,
    this.showSeatViewChrome = true,
    this.showHoldPill = true,
    this.showExtendHoldPrompt,
    this.manageSystemOverlays = true,
    this.seatCardGlass = true,
  }) : _showFloorStrip = showFloorStrip;

  /// Whether the map behind an open seat card is put behind blurred glass
  /// with a clear hole around the seat.
  ///
  /// On by default, as on the web. The hole follows the seat through the
  /// lift (see `picker_seat_lift.dart`); a host that would rather rely on
  /// the runtime paling the venue outside the seat's section turns it off.
  final bool seatCardGlass;

  /// Whether the header renders.
  final bool showHeader;

  /// Whether the price legend renders.
  final bool showPriceRail;

  /// Whether the level button, at the map's bottom start corner, renders on a
  /// multi-floor venue. It names the level the map shows and opens the list of
  /// them. It is drawn only where the floor strip's own chips are not; place a
  /// `SeatLayerPickerFloorSelector` to have both.
  ///
  /// Over a 3D view that names its places it lists the levels and the zones to go
  /// to, on every width, and the strip is not drawn.
  final bool showFloorSelector;

  final bool? _showFloorStrip;

  /// Whether the floor chip strip renders on a multi-floor venue.
  ///
  /// Left out, the strip is in the side panel on the wide layout, and a phone
  /// has the level button instead ([showFloorSelector]). `true` puts the strip
  /// across the top of the phone's map; `false` draws it on neither. The strip
  /// draws nothing on a venue with fewer than two floors.
  ///
  /// This reads `false` only where a host turned the strip off. See
  /// [floorStripFor] for what one layout draws.
  bool get showFloorStrip => _showFloorStrip ?? true;

  /// Whether any map corner control renders.
  final bool showMapControls;

  /// Whether the back-to-overview control renders. Auto: wide only.
  final bool? showOverviewControl;

  /// Whether the zoom in/out pair renders. Auto: both layouts.
  ///
  /// The phone drew `−` alone for a while, on the argument that pinch already
  /// zooms in. It does — but a buyer who has pinched themselves somewhere odd
  /// then has one control to reason with, and it is the one that also decides
  /// when it has nothing left to do. Two labelled discs cost a corner nothing
  /// and remove the dead end.
  final bool? showZoomControls;

  /// Whether the show-the-whole-venue control renders. Auto: on.
  ///
  /// It is the phone's [SeatLayerPickerShowWholeVenueButton], which leaves any
  /// framed section as it fits. The wide rail drew a second, plainer
  /// fit-to-screen control beside it until 2026-09-06; it went, because two
  /// ways to frame the same venue on one layout is one too many and the flat
  /// map is what pinch already walks. Over a 3D view that names its places the
  /// control stands on both layouts; otherwise the scene keeps its own Fit chip.
  ///
  /// It stopped being drawn on the phone once, as a second round button beside
  /// `−` with nothing on either saying which was which. Naming it — "Show
  /// whole venue", against `−`'s one rung — is what makes the pair readable,
  /// and it is back because `−` alone left nowhere to press at the cameras a
  /// pinch reaches.
  final bool? showZoomToFitControl;

  /// Whether the Map/3D control renders on a 3D-capable event.
  final bool showViewModeControl;

  /// Whether a standalone colourblind toggle renders. Auto: off on every
  /// width, since the palette is a switch inside the display options.
  ///
  /// `true` adds the toggle at the foot of the map's control column, below
  /// `+` and `−`. Until the wide layout's default changed it was on there.
  final bool? showColorblindControl;

  /// Whether the accessibility filter control renders.
  final bool showAccessibilityControl;

  /// Whether the cart sheet renders.
  final bool showTicketPanel;

  /// Whether the rung-2 dock bar renders. Auto: off on every width.
  ///
  /// Focusing a section on a phone used to dock a bar onto the map's bottom
  /// edge — "406 · 302 seats left ‹ › ‹ Venue". Pinch-out and the zoom-out
  /// stepper already walk a buyer back to the venue, so the prev/next arrows
  /// bought "a two-tap version of a gesture the finger does better", and the
  /// per-section "N seats left" is no longer shown on phones. The way back is
  /// pinch-out past the melt point, or the single stepped `−` control in the
  /// map's bottom-right corner.
  ///
  /// A host that wants the bar back on the phone sets this to `true`; the bar
  /// also stays available as the standalone [SeatLayerDockBar] widget.
  final bool? showDockBar;

  /// Whether tapping a seat opens the native confirm card.
  final bool showConfirmCard;

  /// Whether the seat-view/3D chrome renders over the immersive scene.
  final bool showVenue3DChrome;

  /// Whether the native caption strip over the 2D seat-view panorama renders.
  ///
  /// Turning it off does NOT give the words back to the runtime: a runtime
  /// advertising `native-seat-view-chrome-v1` was asked to suppress its own at
  /// `init`, so a host that hides this owns the disclosure itself.
  final bool showSeatViewChrome;

  /// Whether the header shows the hold countdown pill.
  final bool showHoldPill;

  /// Whether the "Need more time?" card is offered over the map in the last
  /// minute of a hold. Auto: wide only.
  ///
  /// Decision of 2026-09-04. The phone shows ONE timer — the header's hold
  /// countdown, which turns to the accent and counts the last minute out loud
  /// on its own. A card that arrives over the map at that moment is a second
  /// decision at the worst moment, and a countdown that can always be pushed
  /// back is not a deadline. If the hold does lapse, the non-blocking lapse
  /// notice offers the seats back.
  ///
  /// The wide layout keeps the card, where it sits beside the clock rather
  /// than over the map. Set this to `true` to offer it on the phone too.
  final bool? showExtendHoldPrompt;

  /// Whether the picker dresses the device's status and navigation bars.
  ///
  /// On by default, and it is what keeps the clock, the wifi glyph and the
  /// battery legible: the surface behind those bars is the picker's, so the
  /// picker is the only thing that can know whether they need light icons or
  /// dark ones. The style follows the resolved theme mode live — including an
  /// `auto` device flip. The 3D scene does not change it: the picker's own
  /// surfaces stand behind the bars there too.
  ///
  /// Turn it off when the host application owns the bars, for example because
  /// it presents the picker inside its own chrome and sets one style for the
  /// whole app.
  final bool manageSystemOverlays;

  /// Resolve [showOverviewControl] for a layout.
  bool overviewControlFor({required bool phone}) =>
      showOverviewControl ?? !phone;

  /// Resolve [showZoomControls] for a layout.
  bool zoomControlsFor({required bool phone}) => showZoomControls ?? true;

  /// Resolve [showZoomToFitControl] for a layout.
  ///
  /// The same answer either way. The wide rail asks only over the 3D view: on
  /// the map it carries no fit control of its own.
  bool zoomToFitControlFor({required bool phone}) =>
      showZoomToFitControl ?? true;

  /// Resolve [showColorblindControl] for a layout.
  ///
  /// The same answer either way: the display options carry the palette on
  /// both widths, so the toggle is drawn only where a host asks for it.
  bool colorblindControlFor({required bool phone}) =>
      showColorblindControl ?? false;

  /// Resolve [showFloorStrip] for a layout.
  ///
  /// Auto: a phone draws the strip only where it has no level button, so a
  /// venue with floors always has a way to change them.
  bool floorStripFor({required bool phone}) =>
      _showFloorStrip ?? (!phone || !showFloorSelector);

  /// Resolve [showDockBar] for a layout.
  bool dockBarFor({required bool phone}) => showDockBar ?? false;

  /// Resolve [showExtendHoldPrompt] for a layout.
  bool extendHoldPromptFor({required bool phone}) =>
      showExtendHoldPrompt ?? !phone;
}

/// Behaviour of one picker session and its native chrome.
@immutable
class SeatLayerPickerOptions {
  /// Creates an options set; every default is the standard buyer experience.
  const SeatLayerPickerOptions({
    this.layout = SeatLayerPickerLayoutMode.adaptive,
    this.holdTtl,
    this.initialHoldId,
    this.readOnly = false,
    this.confirmSelection = true,
    this.seatCard = const SeatLayerSeatCardOptions(),
    this.enableBestAvailable = true,
    this.enable3D = true,
    this.enableList = true,
    this.initialBuyerView = SeatLayerInitialBuyerView.chart,
    this.open3DFromSeats,
    this.enableSeatView = true,
    this.max3DSeats,
    this.enable3DCrowd = true,
    this.prepare3D = true,
    this.leaveSlow3D = false,
    this.touchNavigation3D,
    this.hideEventDetails = false,
    this.eventName,
    this.panelInitiallyCollapsed = true,
    this.persistColorblindPreference = true,
    this.refreshOnResume = true,
    this.announceHoldLapse = true,
    this.showBookedOverlay = true,
    this.suiteRequests,
    this.chrome = const SeatLayerPickerChromeOptions(),
    this.languages = const <Locale>[],
    this.pricing,
    this.strings = const SeatLayerPickerStrings(),
    this.haptics = true,
  }) : assert(max3DSeats == null || max3DSeats > 0);

  /// Whether to compose the phone layout, the wide layout, or choose by width.
  final SeatLayerPickerLayoutMode layout;

  /// How long a hold this picker creates should live.
  final Duration? holdTtl;

  /// A hold previously acquired by the host application.
  ///
  /// The runtime verifies it with the server before exposing it and always
  /// treats it as host-owned. Native picker controls never release or mutate
  /// this hold.
  final String? initialHoldId;

  /// Prevent every selection, hold and checkout mutation.
  ///
  /// The runtime also disables canvas selection. Filters, navigation, view
  /// controls and safe teardown/rejection actions remain available.
  final bool readOnly;

  /// Whether a seat tap opens a confirmation step before it joins the cart.
  ///
  /// A table that a party of any size can have is asked about without it too:
  /// the buyer says how many come.
  final bool confirmSelection;

  /// What the card of a pressed seat shows, and your own words on it.
  final SeatLayerSeatCardOptions seatCard;

  /// Whether the best-available finder is offered.
  final bool enableBestAvailable;

  /// Whether the real venue 3D scene may be entered.
  final bool enable3D;

  /// Whether the Map | 3D | List control offers the list.
  ///
  /// False makes a picker with only the map and 3D, and
  /// [SeatLayerInitialBuyerView.list] then opens the map.
  /// `SeatLayerPickerController.setBuyerView` still opens the list, and the
  /// control names it for as long as it is up.
  final bool enableList;

  /// What the picker opens on: the view the chart's author chose, the map, the
  /// venue in 3D, or the list of seats. The buyer can always go to the map. A
  /// runtime without `first-view-v1` opens on the map.
  final SeatLayerInitialBuyerView initialBuyerView;

  /// From how many seats on a chart opens in 3D whose author left "Opens in" on
  /// Automatic. Standing places are not counted. Null opens such a chart in the
  /// map.
  ///
  /// It decides only while [initialBuyerView] is [SeatLayerInitialBuyerView.chart].
  /// Needs a page that names `first-view-by-size-v1`; an older one opens the map.
  final int? open3DFromSeats;

  /// Whether the view-from-seat surface may be opened.
  final bool enableSeatView;

  /// Optional WebGL seat ceiling. Omit to use SeatLayer's device-aware limit.
  final int? max3DSeats;

  /// Whether the 3D venue draws its standing crowd. False turns it off.
  final bool enable3DCrowd;

  /// Whether the venue in 3D is made ready while the buyer looks at the map, so
  /// that a press on 3D shows it at once.
  ///
  /// It begins a few seconds after the last touch on the map, never while seats
  /// are held, and is let go after three minutes. The first time it downloads
  /// about 330 kB, also for a buyer who never opens 3D; false waits for the
  /// press. A page without `prepare-3d-v1` always waits for it.
  final bool prepare3D;

  /// Whether a picker that opened in 3D goes back to the map on a device that
  /// draws 3D too slowly: fewer than 8 pictures in each of the first 3 seconds
  /// of movement.
  ///
  /// A buyer who chose a seat there, or pressed 3D, stays in it. A message says
  /// that 3D is slow either way, once. Needs a page that names
  /// `leave-slow-3d-v1`; an older one does nothing.
  final bool leaveSlow3D;

  /// How fingers move the 3D venue. Null takes the runtime's default,
  /// [SeatLayer3DTouchNavigation.map].
  final SeatLayer3DTouchNavigation? touchNavigation3D;

  /// Whether to suppress the event name and venue in the header.
  final bool hideEventDetails;

  /// The event's name, shown in the header until the runtime reports its own;
  /// the runtime's name wins once it arrives.
  ///
  /// The host already knows what the buyer tapped, and a header that says
  /// "Choose your seats" for the first second and then swaps to the event's
  /// name reads as the screen loading twice.
  ///
  /// Deliberately absent from [toBridgeConfig]: the runtime is the authority
  /// on what this event is called, and this is only what the header borrows
  /// while it waits. It is not part of the runtime profile either, so
  /// changing it never reboots the map.
  final String? eventName;

  /// Whether the cart sheet starts at its peek height.
  final bool panelInitiallyCollapsed;

  /// Whether a colourblind-safe choice survives the session.
  final bool persistColorblindPreference;

  /// Re-read live availability whenever the picker comes back to the front.
  ///
  /// Covers both ways it can: the application resuming from the background,
  /// and a pushed route — a checkout screen, a sign-in — popping back to the
  /// picker. A suspended app learns nothing while it is away, so without this
  /// the buyer returns to a map that was last true minutes ago and can tap a
  /// seat somebody else already bought.
  ///
  /// The route half needs [SeatLayerPicker.routeObserver] in the host's
  /// `MaterialApp.navigatorObservers`; without it the lifecycle half still
  /// works and nothing complains. Turning this off turns off BOTH triggers,
  /// for a host that refreshes on its own schedule.
  ///
  /// It governs whether this SDK ASKS for a read — not whether it honours one
  /// the runtime volunteers. A foreground `picker.lifecycle` re-reads
  /// availability inside the runtime and the reply carries what it found, and
  /// that outcome is applied whatever this is set to. It has to be: the
  /// runtime has already cleared a hold that ran out, so throwing the answer
  /// away would leave the buyer looking at an emptied cart with no account of
  /// why. This is therefore not the switch for silence — [announceHoldLapse]
  /// is, and it leaves [SeatLayerPickerCallbacks.onHoldExpired] firing.
  ///
  /// Deliberately absent from [toBridgeConfig]: when to ask is a host-side
  /// decision about the host's own navigation, and the runtime has no view of
  /// either event.
  final bool refreshOnResume;

  /// Tell the buyer, once, when their hold has lapsed while they were away.
  ///
  /// A line in the cart sheet and a toast — never a dialog, and never anything
  /// that blocks the map. [SeatLayerPickerCallbacks.onHoldExpired] fires
  /// either way, so a host that would rather own the moment turns this off and
  /// keeps the notification.
  final bool announceHoldLapse;

  /// Whether the picker draws its own "You're all set" screen once the
  /// handed-off hold is booked (`markBooked`).
  ///
  /// True mirrors the web picker. A host whose checkout ends on a confirmation
  /// of its own sets this false, so the buyer is told once; `onBooked` still
  /// fires either way.
  final bool showBookedOverlay;

  /// Whether a press on a suite that shows no price asks the organizer for it.
  ///
  /// The organizer can sell a suite on request instead of at a price. With
  /// this on, a press on one raises [SeatLayerPickerController.suiteRequest]
  /// and its card, whose form the organizer answers by email. With it off such
  /// a press does nothing.
  ///
  /// Left out, it is on in the ready-made layout, unless
  /// [SeatLayerPickerChromeOptions.showConfirmCard] is off. A layout of your
  /// own switches it on once it draws a `SeatLayerSuiteRequestCard`, or a card
  /// of its own. A [readOnly] picker never asks. Needs a page with
  /// `suite-ask-v1`.
  final bool? suiteRequests;

  /// Which parts of the native chrome render.
  final SeatLayerPickerChromeOptions chrome;

  /// Languages offered by the runtime's own language switch.
  final List<Locale> languages;

  /// Host-supplied prices and money formatting.
  final SeatLayerPickerPricing? pricing;

  /// Buyer-facing strings for the native chrome.
  final SeatLayerPickerStrings strings;

  /// Fire haptic feedback on the moments worth feeling: a seat joining the
  /// selection, the map moving into a section, and seats actually being held.
  ///
  /// Native only, and only on a device with a motor — it is silent on desktop,
  /// on web, and wherever the platform has haptics turned off. Turn it off if
  /// your app has its own feedback vocabulary and two would collide.
  ///
  /// Deliberately absent from [toBridgeConfig]: the runtime does not vibrate
  /// anything, and telling it about a purely native preference would only
  /// invite a second implementation of the same feeling.
  final bool haptics;

  /// Resolve [suiteRequests] for a map in the ready-made layout, or not.
  bool suiteRequestsFor({required bool readyMadeLayout}) =>
      !readOnly &&
      (suiteRequests ?? (readyMadeLayout && chrome.showConfirmCard));

  /// The subset of these options the runtime is told about at init.
  Map<String, Object?> toBridgeConfig({bool withInitialHold = true}) =>
      <String, Object?>{
        if (holdTtl != null) 'holdTtlMs': holdTtl!.inMilliseconds,
        if (withInitialHold && initialHoldId != null)
          'initialHoldId': initialHoldId,
        'readOnly': readOnly,
        'confirmSelection': confirmSelection,
        'enableBestAvailable': enableBestAvailable,
        'enable3D': enable3D,
        if (!enableList) 'enableList': false,
        if (!enableList && initialBuyerView == SeatLayerInitialBuyerView.list)
          'initialBuyerView': SeatLayerInitialBuyerView.map.raw
        else if (enable3D || initialBuyerView == SeatLayerInitialBuyerView.list)
          'initialBuyerView': initialBuyerView.raw,
        if (enable3D && open3DFromSeats != null)
          'open3DFromSeats': open3DFromSeats,
        'enableSeatView': enableSeatView,
        if (max3DSeats != null) 'max3DSeats': max3DSeats,
        if (!enable3DCrowd) 'enable3DCrowd': false,
        if (enable3D && prepare3D) 'prepare3D': true,
        if (enable3D && leaveSlow3D) 'leaveSlow3D': true,
        if (touchNavigation3D != null)
          'touchNavigation3D': touchNavigation3D!.raw,
        'hideEventDetails': hideEventDetails,
        'panelCollapsed': panelInitiallyCollapsed,
        'languages': languages.map((locale) => locale.toLanguageTag()).toList(),
        if (pricing?.toBridgeConfig() != null)
          'pricing': pricing!.toBridgeConfig(),
      };
}

/// Everything a host can be told about while the buyer is in the picker.
///
/// Every entry is optional; a picker with no callbacks at all is a complete,
/// working buyer flow.
@immutable
class SeatLayerPickerCallbacks {
  /// Creates a callback set.
  const SeatLayerPickerCallbacks({
    this.onReady,
    this.onChartLoad,
    this.onSelectionChanged,
    this.onSelectionValidityChanged,
    this.onHoldChanged,
    this.onHoldExpired,
    this.onBooked,
    this.onAccessExpired,
    this.onAccessUnavailable,
    this.onSelectedObjectUnavailable,
    this.onClosed,
    this.onError,
    this.onThemeResolved,
    this.onSectionFocused,
    this.onSeatSelected,
    this.onSeatRemoved,
    this.onSeatViewOpened,
    this.onSeatConfidence,
    this.onContinue,
  });

  /// The runtime finished its handshake.
  final ValueChanged<ReadyInfo>? onReady;

  /// One chart load finished, measured from the buyer's tap.
  ///
  /// Fires once per render attempt, success or failure, and only on a runtime
  /// advertising `chart-load-trace-v1`. Nothing is logged or sent by the SDK:
  /// this is the hook for a host's own analytics. See [SeatLayerChartLoad].
  final ValueChanged<SeatLayerChartLoad>? onChartLoad;

  /// The selected seats changed.
  final ValueChanged<List<SelectedSeat>>? onSelectionChanged;

  /// The selection became valid or invalid.
  final ValueChanged<SelectionValidity>? onSelectionValidityChanged;

  /// The hold was created, replaced or released.
  final void Function(
    SeatLayerPickerHold? hold,
    SeatLayerCheckoutHandoff? handoff,
  )? onHoldChanged;

  /// The hold ran out.
  final VoidCallback? onHoldExpired;

  /// The hold handed to your checkout is booked: the picker's page said so,
  /// after you called `markBooked`.
  ///
  /// It is a notice for the screen, never the proof of a sale: your server's
  /// own booking is. A hold that only leaves the map does not call it.
  final ValueChanged<SeatLayerCheckoutHandoff>? onBooked;

  /// The buyer's access token expired.
  final ValueChanged<BuyerAccessExpiredEvent>? onAccessExpired;

  /// The buyer has no access to this event.
  final ValueChanged<BuyerAccessUnavailableEvent>? onAccessUnavailable;

  /// A selected object was taken by someone else.
  final ValueChanged<SelectedObjectUnavailableEvent>?
      onSelectedObjectUnavailable;

  /// The picker session closed.
  final ValueChanged<SeatLayerPickerCloseReason>? onClosed;

  /// A typed SeatLayer failure surfaced.
  final ValueChanged<SeatLayerError>? onError;

  /// The theme mode resolved to a side, including every later device flip.
  final ValueChanged<Brightness>? onThemeResolved;

  /// The buyer moved the map into a section, by id.
  final ValueChanged<String>? onSectionFocused;

  /// The buyer accepted a seat on the confirm card. Called for each seat where
  /// one card adds several, the pressed one first, and once for a whole suite,
  /// with the seat its card stood on; see [SelectedSeat.suite].
  final ValueChanged<SelectedSeat>? onSeatSelected;

  /// The buyer removed a ticket from the cart, by its inventory label. Called
  /// once for a whole suite, with the label of one of its seats.
  final ValueChanged<String>? onSeatRemoved;

  /// The buyer opened the seat view or the 3D scene for a seat.
  final ValueChanged<SelectedSeat>? onSeatViewOpened;

  /// The buyer asked how a seat's view was produced, from the confidence
  /// teaser on the 3D seat card.
  ///
  /// The runtime owns the passport itself and the bridge exposes no command
  /// to open it, so the teaser is a BUTTON only where a host has taken this
  /// callback; without one it is a static information row. Whatever a host
  /// shows has to be built from the [SeatConfidenceDisclosure] handed over —
  /// nothing here may be embellished.
  final void Function(
    SelectedSeat seat,
    SeatConfidenceDisclosure disclosure,
  )? onSeatConfidence;

  /// The buyer pressed the checkout call to action.
  final ValueChanged<SeatLayerCheckoutHandoff>? onContinue;
}
