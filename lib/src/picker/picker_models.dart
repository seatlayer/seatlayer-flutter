import 'dart:collection';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

import '../json.dart';
import '../open_enums.dart';
import '../payloads.dart';
import 'picker_category.dart';
import 'picker_connection.dart';
import 'picker_offer.dart';
import 'picker_seats_together.dart';
import 'picker_suites.dart';
import 'picker_venue_places.dart';
import 'picker_waiting_line.dart';

export 'picker_category.dart';
export 'picker_offer.dart'
    show
        SeatLayerPickerPriceOffers,
        SeatLayerTicketOffer,
        seatLayerTicketOfferCapability;
export 'picker_seat_view.dart' show SeatLayerSeatView;
export 'picker_seats_together.dart';
export 'picker_suites.dart'
    show SeatLayerPickerSuite, seatLayerWholeSuitesCapability;
export 'picker_venue_places.dart'
    show
        SeatLayerPickerVenueArea,
        SeatLayerPickerVenuePlaces,
        seatLayerVenuePlacesCapability;
export 'picker_waiting_line.dart'
    show
        SeatLayerWaitingLine,
        SeatLayerWaitingLineButton,
        SeatLayerWaitingLineNote,
        SeatLayerWaitingLineTurn,
        seatLayerWaitingLineCapability;

/// The floor id that means "every floor at once".
///
/// Not a floor in the chart — the runtime's own sentinel for
/// `picker.setFloor`, named here so nothing has to spell it twice.
const String seatLayerAllFloors = 'all';

enum SeatLayerHoldOwner { picker, host }

enum SeatLayerPickerPhase { initializing, ready, unavailable, failed, closed }

enum SeatLayerPickerBusyAction {
  none,
  synchronizing,
  updatingSelection,
  findingBestAvailable,
  creatingHold,
  releasingHold,
  refreshingAccess,

  /// The camera, the view, a filter or the colours: nothing of the cart.
  changingView,

  /// One line on its way out of the cart.
  ///
  /// Its own action rather than [updatingSelection] because it is the one
  /// inventory mutation that does NOT stand between the buyer and checkout:
  /// see [SeatLayerPickerState.blocksCheckout].
  removingCartLine,
}

enum SeatLayerPickerCloseReason {
  closeButton,
  systemBack,
  barrier,
  programmatic,
}

enum SeatLayerPickerLayoutMode { adaptive, compact, wide }

enum SeatLayerPickerPresentation { adaptive, fullScreen, dialog }

@immutable
class SeatLayerPickerEventDetails {
  const SeatLayerPickerEventDetails({
    required this.key,
    required this.name,
    required this.mode,
    required this.currency,
    this.venue,
    this.startsAt,
    this.timezone,
    this.startsAtLabel,
    this.locale,
    this.posterUrl,
    this.salesClosed = false,
    this.salesState,
    this.venueSelling = false,
  });

  final String key;
  final String name;
  final EventMode mode;
  final String currency;
  final String? venue;
  final double? startsAt;
  final String? timezone;

  /// The start written out for a buyer, in the event's own time zone and the
  /// picker's language — for example `Sat 15 Aug · 15:00`.
  ///
  /// The wide header draws it before the venue. It is never derived here from
  /// [startsAt]: that is an instant, and printing it in the device's zone
  /// would show a travelling buyer the wrong hour. Null draws no date at all.
  final String? startsAtLabel;
  final String? locale;
  final String? posterUrl;

  /// Whether tickets can not be bought online now.
  final bool salesClosed;

  /// Why, in the map's own word: `setup` or `testable` before sales have
  /// opened, `paused` or `live` once online sales have closed, `ended` after
  /// the event. Null when the map does not say.
  final String? salesState;

  /// Whether the box office sells on while [salesClosed] is true.
  final bool venueSelling;

  static SeatLayerPickerEventDetails? fromJson(Object? value) {
    final key = jStr(jGet(value, 'key'));
    if (key == null) return null;
    return SeatLayerPickerEventDetails(
      key: key,
      name: jStr(jGet(value, 'name')) ?? key,
      mode: EventMode.fromRaw(jStr(jGet(value, 'mode')) ?? 'live'),
      currency: jStr(jGet(value, 'currency')) ?? 'USD',
      venue: jStr(jGet(value, 'venue')),
      startsAt: jDouble(jGet(value, 'startsAt')),
      timezone: jStr(jGet(value, 'timezone')),
      startsAtLabel: jStr(jGet(value, 'startsAtLabel')),
      locale: jStr(jGet(value, 'locale')),
      posterUrl: jStr(jGet(value, 'posterUrl')),
      salesClosed: jBool(jGet(value, 'salesClosed')) ?? false,
      salesState: jStr(jGet(value, 'salesState')),
      venueSelling: jBool(jGet(value, 'venueSelling')) ?? false,
    );
  }
}

@immutable
class SeatLayerPickerBranding {
  const SeatLayerPickerBranding({
    this.brandName,
    this.logoUrl,
    this.attributionRequired = true,
    this.accent,
    this.accentInk,
    this.background,
    this.surface,
    this.text,
    this.muted,
    this.line,
    this.fontFamily,
    this.radius,
  });

  final String? brandName;
  final String? logoUrl;
  final bool attributionRequired;
  final String? accent;
  final String? accentInk;
  final String? background;
  final String? surface;
  final String? text;
  final String? muted;
  final String? line;
  final String? fontFamily;
  final double? radius;

  factory SeatLayerPickerBranding.fromJson(Object? value) {
    final tokens = jGet(value, 'tokens');
    return SeatLayerPickerBranding(
      brandName: jStr(jGet(value, 'brandName')),
      logoUrl: jStr(jGet(value, 'logoUrl')),
      attributionRequired: jBool(jGet(value, 'attributionRequired')) ?? true,
      accent: jStr(jGet(value, 'accent')) ?? jStr(jGet(tokens, 'accent')),
      accentInk:
          jStr(jGet(value, 'accentInk')) ?? jStr(jGet(tokens, 'accentInk')),
      background:
          jStr(jGet(value, 'background')) ?? jStr(jGet(tokens, 'background')),
      surface: jStr(jGet(tokens, 'surface')),
      text: jStr(jGet(value, 'textColor')) ?? jStr(jGet(tokens, 'text')),
      muted: jStr(jGet(tokens, 'muted')),
      line: jStr(jGet(tokens, 'line')),
      fontFamily: jStr(jGet(tokens, 'fontFamily')),
      radius: jDouble(jGet(tokens, 'radius')),
    );
  }
}

@immutable
class SeatLayerPickerSectionSummary {
  const SeatLayerPickerSectionSummary({
    required this.id,
    required this.label,
    this.displayLabel,
    this.zoneId,
    this.zoneLabel,
    this.entrance,
    this.color,
    this.dominantCategoryKey,
    this.seatsLeft,
    this.priceMin,
    this.priceMax,
    this.accessibleFree = const <String, int>{},
  });

  final String id;
  final String label;
  final String? displayLabel;
  final String? zoneId;
  final String? zoneLabel;
  final String? entrance;
  final String? color;

  /// The category most of this section's free seats belong to.
  ///
  /// Prefer it over [color] when the host paints its own dot: the key survives
  /// a colourblind-safe palette, a category recolour and a legend that has
  /// already resolved the same colour, where a copied hex does not. Absent on
  /// a section with nothing free to be dominant.
  final String? dominantCategoryKey;

  final int? seatsLeft;
  final double? priceMin;
  final double? priceMax;

  /// How many free spaces this section holds per access provision — e.g.
  /// `{'wheelchair': 2}`.
  ///
  /// Present-only, and empty on a runtime that does not advertise
  /// [seatLayerSectionAccessCountsCapability]. A provision key that is ABSENT
  /// was not counted, which is a different fact from zero: chrome reading this
  /// says nothing about a missing key rather than drawing a `0`. The counts
  /// describe the floor the renderer currently holds, not the whole venue.
  final Map<String, int> accessibleFree;

  static SeatLayerPickerSectionSummary? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id'));
    if (id == null) return null;
    return SeatLayerPickerSectionSummary(
      id: id,
      label: jStr(jGet(value, 'label')) ?? id,
      displayLabel: jStr(jGet(value, 'displayLabel')),
      zoneId: jStr(jGet(value, 'zoneId')),
      zoneLabel: jStr(jGet(value, 'zoneLabel')),
      entrance: jStr(jGet(value, 'entrance')),
      color: jStr(jGet(value, 'color')),
      dominantCategoryKey: jStr(jGet(value, 'dominantCategoryKey')),
      seatsLeft: jInt(jGet(value, 'seatsLeft')),
      priceMin: jDouble(jGet(value, 'priceMin')),
      priceMax: jDouble(jGet(value, 'priceMax')),
      accessibleFree: _accessibleFree(jGet(value, 'accessibleFree')),
    );
  }

  /// `{ wheelchair: 2 }` as a typed map, dropping anything that is not a count.
  ///
  /// A junk value is dropped rather than coerced: a provision whose count the
  /// runtime could not state is one this side must stay silent about, and a
  /// `0` invented from a `"two"` would be a claim the wire never made.
  static Map<String, int> _accessibleFree(Object? value) {
    final raw = jObj(value);
    if (raw == null || raw.isEmpty) return const <String, int>{};
    final counts = <String, int>{};
    for (final entry in raw.entries) {
      final count = jInt(entry.value);
      if (count != null) counts[entry.key] = count;
    }
    return counts.isEmpty ? const <String, int>{} : Map.unmodifiable(counts);
  }
}

/// One stop on the accessible-section tour.
///
/// `picker.focusNextAccessibleSection` answers with the section it just framed
/// and where that section sits in the walk, so native chrome can say
/// "2 of 6" without keeping a list of its own. A `null` step — nothing matches
/// the active filter — is not an error and is modelled as a null result rather
/// than as a step with a zero total.
@immutable
class SeatLayerAccessibleStep {
  /// Creates one stop on the tour.
  const SeatLayerAccessibleStep({
    required this.id,
    required this.label,
    required this.free,
    required this.index,
    required this.total,
  });

  /// The section the runtime framed.
  final String id;

  /// What that section is called, already buyer-facing.
  final String label;

  /// How many matching free spaces it holds.
  final int free;

  /// Which stop this is, one-based as the runtime counts it.
  /// Zero-based position of this section in the tour; the chrome prints it
  /// one-based, as a buyer counts.
  final int index;

  /// How many stops the walk has.
  final int total;

  /// The step in [value], or `null` when the runtime answered with none.
  static SeatLayerAccessibleStep? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id'));
    if (id == null) return null;
    return SeatLayerAccessibleStep(
      id: id,
      label: jStr(jGet(value, 'label')) ?? id,
      free: jInt(jGet(value, 'free')) ?? 0,
      index: jInt(jGet(value, 'index')) ?? 0,
      total: jInt(jGet(value, 'total')) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerAccessibleStep &&
      other.id == id &&
      other.label == label &&
      other.free == free &&
      other.index == index &&
      other.total == total;

  @override
  int get hashCode => Object.hash(id, label, free, index, total);

  @override
  String toString() =>
      'SeatLayerAccessibleStep($id, $index/$total, $free free)';
}

@immutable
class SeatLayerPickerZone {
  const SeatLayerPickerZone({
    required this.id,
    required this.label,
    this.color,
  });

  final String id;
  final String label;
  final String? color;

  static SeatLayerPickerZone? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id'));
    if (id == null) return null;
    return SeatLayerPickerZone(
      id: id,
      label: jStr(jGet(value, 'label')) ?? id,
      color: jStr(jGet(value, 'color')),
    );
  }
}

@immutable
class SeatLayerCheckoutLineItem {
  const SeatLayerCheckoutLineItem({
    required this.lineKey,
    required this.label,
    required this.objectId,
    required this.objectType,
    required this.categoryKey,
    required this.unitPrice,
    required this.currency,
    required this.quantity,
    this.displayLabel,
    this.displayType,
    this.tierId,
    this.seatId,
    this.sectionLabel,
    this.rowLabel,
    this.seatNumber,
    this.suite,
    this.held,
    String? suiteId,
  }) : _suiteId = suiteId;

  final String lineKey;
  final String label;
  final String? displayLabel;
  final String? displayType;
  final String objectId;
  final ObjectType objectType;
  final String categoryKey;
  final String? tierId;
  final double unitPrice;
  final String currency;
  final int quantity;

  /// The renderer's own id for the seat this line stands for.
  ///
  /// Present whenever the runtime knew which seat the line is, which is the
  /// reliable way to join a line back to the selection: an inventory label is
  /// the primary key but it is not always what the line arrived under.
  final String? seatId;

  /// Where the seat is — `Stalls D`. Absent for a general-admission unit,
  /// which has no seat.
  final String? sectionLabel;

  /// The seat's row — `C`. May be authored fully qualified (`Stalls D C`);
  /// print it through `pickerRowLabel` rather than raw.
  final String? rowLabel;

  /// The seat's number in its row — `6`.
  final String? seatNumber;

  /// The suite this line is one seat of, or null for a seat sold on its own.
  ///
  /// The lines of one suite share [suiteId], in the cart and in the checkout
  /// handoff, and each has its part of the suite's price. Removing any one of
  /// them gives back the whole suite.
  final SeatSuite? suite;

  /// The id of [suite], which names it in [SeatLayerPickerSnapshot.suites].
  String? get suiteId => _suiteId ?? suite?.id;
  final String? _suiteId;

  /// While a hold runs, whether this line is on it. A seat the buyer chose
  /// since is not, and nobody keeps it for them until the next hold.
  ///
  /// Null without a hold, and with a map page that does not name
  /// `cart-line-held-v1`: every line counts as held there.
  final bool? held;

  /// Whether the runtime named this line's seat on the line itself.
  ///
  /// Best Available clears the renderer selection before it holds, and a
  /// resumed hold was never in one, so joining back to `selection` finds
  /// nothing for exactly the two paths where the buyer did not tap the seat.
  /// The address travels on the line for those.
  bool get hasSeatIdentity =>
      (sectionLabel?.trim().isNotEmpty ?? false) ||
      (rowLabel?.trim().isNotEmpty ?? false) ||
      (seatNumber?.trim().isNotEmpty ?? false);

  String get buyerFacingLabel => displayLabel ?? label;
  double get total => unitPrice * quantity;

  static SeatLayerCheckoutLineItem? fromJson(Object? value) {
    final label = jStr(jGet(value, 'label'));
    if (label == null) return null;
    return SeatLayerCheckoutLineItem(
      lineKey: jStr(jGet(value, 'lineKey')) ??
          jStr(jGet(value, 'key')) ??
          jStr(jGet(value, 'objectId')) ??
          label,
      label: label,
      displayLabel: jStr(jGet(value, 'displayLabel')),
      displayType: jStr(jGet(value, 'displayType')),
      objectId: jStr(jGet(value, 'objectId')) ?? label,
      objectType: ObjectType.fromRaw(jStr(jGet(value, 'objectType')) ?? 'seat'),
      categoryKey: jStr(jGet(value, 'categoryKey')) ?? '',
      tierId: jStr(jGet(value, 'tierId')),
      unitPrice: jDouble(jGet(value, 'unitPrice')) ?? 0,
      currency: jStr(jGet(value, 'currency')) ?? 'USD',
      quantity: jInt(jGet(value, 'quantity')) ?? 1,
      seatId: jStr(jGet(value, 'seatId')),
      sectionLabel: jStr(jGet(value, 'sectionLabel')),
      rowLabel: jStr(jGet(value, 'rowLabel')),
      seatNumber: jStr(jGet(value, 'seatNumber')),
      suite: SeatSuite.fromJson(jGet(value, 'suite')),
      held: jBool(jGet(value, 'held')),
      suiteId: jStr(jGet(value, 'suiteId')),
    );
  }

  /// A line for a seat the runtime selected but did not put in its cart.
  ///
  /// The seat carries its own price, category and address, so nothing here
  /// is invented; a seat without a price is a line at zero, which the
  /// runtime's own hold corrects the moment it is made.
  factory SeatLayerCheckoutLineItem.fromSelectedSeat(SelectedSeat seat) =>
      SeatLayerCheckoutLineItem(
        lineKey: seat.objectId ?? seat.id,
        label: seat.label,
        displayLabel: seat.displayLabel,
        displayType: seat.displayType,
        objectId: seat.objectId ?? seat.id,
        objectType: seat.objectType ?? ObjectType.seat,
        categoryKey: seat.categoryKey ?? '',
        tierId: seat.tierId,
        unitPrice: seat.price ?? 0,
        currency: seat.currency ?? 'USD',
        quantity: seat.quantity ?? 1,
        seatId: seat.id,
        sectionLabel: seat.sectionLabel,
        rowLabel: seat.rowLabel,
        seatNumber: seat.seatNumber,
        suite: seat.suite,
      );

  HoldLineItem toHoldLineItem() => HoldLineItem(
        label: label,
        objectId: objectId,
        objectType: objectType,
        categoryKey: categoryKey,
        tierId: tierId,
        unitPrice: unitPrice,
        currency: currency,
        quantity: quantity,
      );
}

@immutable
class SeatLayerCheckoutHandoff {
  const SeatLayerCheckoutHandoff({
    required this.holdId,
    required this.expiresAt,
    required this.currency,
    required this.lineItems,
    required this.total,
  });

  final String holdId;
  final double expiresAt;
  final String currency;
  final List<SeatLayerCheckoutLineItem> lineItems;
  final double total;

  DateTime get expiryDate =>
      DateTime.fromMillisecondsSinceEpoch(expiresAt.round());

  static SeatLayerCheckoutHandoff? fromJson(Object? value) {
    final holdId = jStr(jGet(value, 'holdId'));
    final expiresAt = jDouble(jGet(value, 'expiresAt'));
    if (holdId == null || expiresAt == null) return null;
    final lines = List<SeatLayerCheckoutLineItem>.unmodifiable(
      jListOf(jGet(value, 'lineItems'), SeatLayerCheckoutLineItem.fromJson),
    );
    return SeatLayerCheckoutHandoff(
      holdId: holdId,
      expiresAt: expiresAt,
      currency: jStr(jGet(value, 'currency')) ??
          (lines.isEmpty ? 'USD' : lines.first.currency),
      lineItems: lines,
      total: jDouble(jGet(value, 'total')) ??
          lines.fold<double>(0, (sum, line) => sum + line.total),
    );
  }
}

/// Token-free hold state exposed while the buyer remains inside the picker.
///
/// The hold id is intentionally delivered only by [SeatLayerCheckoutHandoff]
/// at the checkout ownership boundary; ordinary snapshots never expose that
/// booking capability.
@immutable
class SeatLayerPickerHold {
  const SeatLayerPickerHold({
    required this.active,
    required this.owner,
    this.expiresAt,
  });

  final bool active;
  final double? expiresAt;
  final SeatLayerHoldOwner? owner;

  DateTime? get expiryDate => expiresAt == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(expiresAt!.round());

  factory SeatLayerPickerHold.fromJson(Object? value) {
    final ownership = jStr(jGet(value, 'ownership'));
    return SeatLayerPickerHold(
      active: jBool(jGet(value, 'active')) ?? false,
      expiresAt: jDouble(jGet(value, 'expiresAt')),
      owner: ownership == 'picker'
          ? SeatLayerHoldOwner.picker
          : ownership == 'host'
              ? SeatLayerHoldOwner.host
              : null,
    );
  }
}

/// How much time ONE tap of the extend control adds.
///
/// Named, fixed, and printed on the button. Five minutes finishes a checkout;
/// the server's own cap on how many extensions a hold may have still means a
/// buyer cannot park inventory for long.
const Duration seatLayerHoldExtendStep = Duration(minutes: 5);

/// How much of the map surface the host's own chrome is covering.
///
/// The runtime frames the venue — `zoomToFit`, a focused section, the glide
/// that follows a tap, a best-available result — against the whole map
/// rectangle. Native chrome drawn over that rectangle therefore covers a
/// perfectly framed venue. These insets shrink the rectangle the camera aims
/// at without clipping anything: the map still draws and pans underneath the
/// chrome, so nothing is hidden that the buyer cannot reach.
///
/// Every side is in the same logical points Flutter lays out in, which is what
/// the venue map reads as a CSS pixel.
@immutable
class SeatLayerViewportInsets {
  /// Creates a set of insets; every omitted side is zero.
  const SeatLayerViewportInsets({
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
    this.left = 0,
    this.corner,
  });

  /// No chrome over the map.
  static const SeatLayerViewportInsets zero = SeatLayerViewportInsets();

  /// Height of the chrome covering the top of the map.
  final double top;

  /// Width of the chrome covering the right of the map.
  final double right;

  /// Height of the chrome covering the bottom of the map.
  final double bottom;

  /// Width of the chrome covering the left of the map.
  final double left;

  /// What the buttons in the map's bottom right corner cover, measured from
  /// that corner and with the air around them.
  ///
  /// Not a strip the map keeps clear: a venue short enough to fit above the
  /// buttons stands there, and a taller one keeps the whole map. Only in a
  /// venue with levels may they never cover seats, so it stands above them or
  /// beside them. An older map ignores it.
  final Size? corner;

  /// Whether nothing covers the map.
  bool get isEmpty =>
      top == 0 && right == 0 && bottom == 0 && left == 0 && corner == null;

  /// The payload `picker.setViewportInsets` accepts.
  ///
  /// Negative and non-finite sides are floored to zero rather than sent: the
  /// runtime answers `bad_payload` for them, and a mis-measured piece of
  /// chrome must not fail an action the buyer started.
  Map<String, Object?> toBridgePayload() => <String, Object?>{
        'top': _wire(top),
        'right': _wire(right),
        'bottom': _wire(bottom),
        'left': _wire(left),
        if (corner case final corner?)
          'corner': <String, Object?>{
            'width': _wire(corner.width),
            'height': _wire(corner.height),
          },
      };

  static double _wire(double value) =>
      value.isFinite && value > 0 ? value : 0.0;

  static SeatLayerViewportInsets? fromJson(Object? value) {
    if (jObj(value) == null) return null;
    double side(String key) => _wire(jDouble(jGet(value, key)) ?? 0);
    return SeatLayerViewportInsets(
      top: side('top'),
      right: side('right'),
      bottom: side('bottom'),
      left: side('left'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerViewportInsets &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom &&
      other.left == left &&
      other.corner == corner;

  @override
  int get hashCode => Object.hash(top, right, bottom, left, corner);

  @override
  String toString() =>
      'SeatLayerViewportInsets(top: $top, right: $right, bottom: $bottom, '
      'left: $left, corner: $corner)';
}

/// One access need this event's chart actually offers, and how many free seats
/// currently match it.
///
/// Reported only by a runtime advertising `access-needs-v1`. A need whose seats
/// are all taken is still listed, with a [count] of zero — "this venue has no
/// step-free seats" and "its step-free seats are gone" are different facts, and
/// a filter chip that simply vanished would tell the buyer the first when the
/// truth was the second.
@immutable
class SeatLayerAccessNeed {
  /// Creates one offered access need.
  const SeatLayerAccessNeed({required this.key, required this.count});

  /// The runtime's wire key, for example `wheelchair` or `step-free`.
  ///
  /// Named through [SeatLayerPickerStrings.accessNeeds]; a key that table has
  /// no name for is drawn under this key rather than dropped.
  final String key;

  /// How many free seats match this need right now.
  final int count;

  /// Whether any seat is still available under this need.
  bool get isAvailable => count > 0;

  /// Decode one `{ key, count }` entry, or null if it names nothing.
  static SeatLayerAccessNeed? fromJson(Object? value) {
    final key = jStr(jGet(value, 'key'));
    if (key == null || key.isEmpty) return null;
    final count = jInt(jGet(value, 'count')) ?? 0;
    return SeatLayerAccessNeed(key: key, count: count < 0 ? 0 : count);
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerAccessNeed && other.key == key && other.count == count;

  @override
  int get hashCode => Object.hash(key, count);

  @override
  String toString() => 'SeatLayerAccessNeed($key: $count)';
}

@immutable
class SeatLayerPickerMapState {
  const SeatLayerPickerMapState({
    required this.rung,
    required this.viewMode,
    required this.buyerView,
    required this.view3DNavigationMode,
    required this.colorblindSafe,
    required this.hideLimitedView,
    required this.canZoomIn,
    required this.canZoomOut,
    this.atVenueFit,
    required this.categoryFilter,
    required this.accessibilityFilter,
    required this.floors,
    this.accessNeeds = const <SeatLayerAccessNeed>[],
    this.activeFloorId,
    this.floorMode,
    this.floorLabelStyle,
    this.focusedSectionId,
    this.focusedSection,
    this.view3DTargetSeatId,
    this.view3DTargetSeat,
    this.view3DPreviousSeatId,
    this.view3DNextSeatId,
    this.view3DFocusedSectionId,
    this.view3DPlaces,
    this.reportsView3DPosition = false,
    this.viewportInsets,
    this.connection,
    this.listSectionId,
    this.view3DReturnsTo,
  });

  final String rung;
  final String viewMode;
  final SeatLayerBuyerView buyerView;
  final SeatLayer3DNavigationMode view3DNavigationMode;
  final String? view3DTargetSeatId;

  /// Buyer-display identity for the seat under the 3D camera, selected or not.
  final SelectedSeat? view3DTargetSeat;

  /// Same-row neighbours in authored inventory order.
  final String? view3DPreviousSeatId;
  final String? view3DNextSeatId;

  /// The section framed by the 3D scene, separate from the 2D map focus.
  final String? view3DFocusedSectionId;

  /// The 3D view's levels and areas; null while the map is up.
  final SeatLayerPickerVenuePlaces? view3DPlaces;

  /// The section whose rows are open, while the list of seats is up in two
  /// steps. Null on the list of sections, and where both stand side by side.
  final String? listSectionId;

  /// Where the way back from 3D leads, when it is not the map:
  /// [SeatLayerBuyerView.list] after a look from a seat of the list.
  final SeatLayerBuyerView? view3DReturnsTo;

  /// Whether the runtime reports the explicit 3D target/neighbour contract.
  ///
  /// Null is a valid boundary value for a neighbour, so the SDK must retain
  /// the difference between an old runtime that omitted the fields and a new
  /// runtime saying there is no seat in that direction.
  final bool reportsView3DPosition;
  final String? activeFloorId;
  final String? focusedSectionId;
  final SeatLayerPickerSectionSummary? focusedSection;
  final bool colorblindSafe;
  final bool hideLimitedView;
  final bool canZoomIn;
  final bool canZoomOut;

  /// Whether the camera stands exactly at the whole-venue fit pose.
  ///
  /// Null on a runtime that does not report it, which is a third answer and
  /// not a `false`: [canStepBack] falls back to [canZoomOut] there rather than
  /// inventing a pose the engine never described.
  ///
  /// Pose, not scale. A pan at the fit scale is not the fit.
  final bool? atVenueFit;

  /// Whether a back-out control still has somewhere to take the buyer.
  ///
  /// The ladder the runtime walks, read the way the web picker reads it:
  ///
  /// * inside a framed section there is always a rung left — out of the
  ///   section, then out to the venue;
  /// * otherwise the fit pose itself is the one camera with nothing to offer;
  /// * and where the runtime cannot answer that, [canZoomOut] is the older,
  ///   coarser reading it falls back to.
  ///
  /// The fallback is why this is not simply `!atVenueFit`. [canZoomOut] is
  /// computed from whether seats are the visible layer, which reads every
  /// camera a pinch leaves BETWEEN the venue fit and the seats — blocks on
  /// screen, no seats, venue not framed — as "already home". A buyer there had
  /// a dimmed control and nowhere to press. A runtime reporting the pose gives
  /// the honest answer; an older one keeps its old behaviour rather than a new
  /// guess.
  bool get canStepBack {
    if (focusedSectionId != null) return true;
    final fit = atVenueFit;
    if (fit != null) return !fit;
    return canZoomOut;
  }

  final Set<String> categoryFilter;
  final Set<String> accessibilityFilter;
  final List<FloorInfo> floors;

  /// The access needs this event's chart offers, in the runtime's own order.
  ///
  /// Empty when the runtime reports that this chart offers no access need, or
  /// when an older runtime does not advertise `access-needs-v1`. Chrome fails
  /// closed in both cases instead of inventing filters that empty the map.
  final List<SeatLayerAccessNeed> accessNeeds;

  /// Whether the runtime is drawing every floor or just [activeFloorId].
  ///
  /// `'all'` or `'single'`, and null on a runtime that does not report it —
  /// which is how the floor chrome knows whether an "all floors" choice
  /// exists at all rather than guessing one into being.
  final String? floorMode;

  /// What the runtime is currently framing against, echoed back.
  ///
  /// Null on a runtime that predates the command, which frames against the
  /// whole surface. A host can compare this with what it last sent to tell a
  /// dropped command from an applied one without a round trip.
  final SeatLayerViewportInsets? viewportInsets;

  /// The page's line to the server; null on a page that does not say it.
  final SeatLayerConnectionState? connection;

  String get projection => viewMode;
  String? get floorId => activeFloorId;

  /// Whether every floor is drawn at once.
  bool get showsAllFloors => floorMode == 'all';

  /// How the runtime marks a level in the stacked whole-venue view.
  ///
  /// `'number'` (the default) prints a `G` / `1` / `2` badge; `'name'` prints
  /// the authored floor name. Null on a runtime that does not report it. The
  /// native strip always prints names — this is here so a host drawing its own
  /// can match what the map is showing.
  final String? floorLabelStyle;

  /// Whether this runtime lets the buyer choose between one floor and all.
  ///
  /// The mode alone; `SeatLayerPickerController.supportsFloorStack` is the
  /// other half of the gate, and chrome offering the choice needs both.
  bool get hasFloorModes => floorMode != null;
  bool get isVenue3D => buyerView == SeatLayerBuyerView.venue3D;

  /// Whether the seats are up as a list, over the map.
  bool get isList => buyerView == SeatLayerBuyerView.list;

  factory SeatLayerPickerMapState.fromJson(Object? value) =>
      SeatLayerPickerMapState(
        rung: jStr(jGet(value, 'rung')) ?? 'overview',
        viewMode: jStr(jGet(value, 'viewMode')) ??
            jStr(jGet(value, 'projection')) ??
            'flat',
        buyerView: SeatLayerBuyerView.fromRaw(
          jStr(jGet(value, 'buyerView')) ?? 'map',
        ),
        view3DNavigationMode: SeatLayer3DNavigationMode.fromRaw(
          jStr(jGet(value, 'view3dNavigationMode')) ?? 'orbit',
        ),
        view3DTargetSeatId: jStr(jGet(value, 'view3dTargetSeatId')),
        view3DTargetSeat: SelectedSeat.fromJson(
          jGet(value, 'view3dTargetSeat'),
        ),
        view3DPreviousSeatId: jStr(jGet(value, 'view3dPreviousSeatId')),
        view3DNextSeatId: jStr(jGet(value, 'view3dNextSeatId')),
        view3DFocusedSectionId: jStr(jGet(value, 'view3dFocusedSectionId')),
        view3DPlaces: SeatLayerPickerVenuePlaces.fromJson(
          jGet(value, 'view3dPlaces'),
        ),
        reportsView3DPosition: <String>[
          'view3dPreviousSeatId',
          'view3dNextSeatId',
          'view3dFocusedSectionId',
        ].any((key) => jObj(value)?.containsKey(key) ?? false),
        listSectionId: jStr(jGet(value, 'listSectionId')),
        view3DReturnsTo: switch (jStr(jGet(value, 'view3dReturnsTo'))) {
          final view? => SeatLayerBuyerView.fromRaw(view),
          null => null,
        },
        activeFloorId:
            jStr(jGet(value, 'activeFloorId')) ?? jStr(jGet(value, 'floorId')),
        focusedSectionId: jStr(jGet(value, 'focusedSectionId')),
        focusedSection: SeatLayerPickerSectionSummary.fromJson(
          jGet(value, 'focusedSection'),
        ),
        colorblindSafe: jBool(jGet(value, 'colorblindSafe')) ?? false,
        hideLimitedView: jBool(jGet(value, 'hideLimitedView')) ?? false,
        canZoomIn: jBool(jGet(value, 'canZoomIn')) ?? true,
        canZoomOut: jBool(jGet(value, 'canZoomOut')) ?? true,
        atVenueFit: jBool(jGet(value, 'atVenueFit')),
        categoryFilter: Set<String>.unmodifiable(
          jListOf(jGet(value, 'categoryFilter'), (item) => jStr(item)),
        ),
        accessibilityFilter: Set<String>.unmodifiable(
          jListOf(jGet(value, 'accessibilityFilter'), (item) => jStr(item)),
        ),
        floors: List<FloorInfo>.unmodifiable(
          jListOf(jGet(value, 'floors'), FloorInfo.fromJson),
        ),
        accessNeeds: List<SeatLayerAccessNeed>.unmodifiable(
          jListOf(jGet(value, 'accessNeeds'), SeatLayerAccessNeed.fromJson),
        ),
        floorMode: jStr(jGet(value, 'floorMode')),
        floorLabelStyle: jStr(jGet(value, 'floorLabelStyle')),
        viewportInsets: SeatLayerViewportInsets.fromJson(
          jGet(value, 'viewportInsets'),
        ),
        connection:
            SeatLayerConnectionState.fromJson(jGet(value, 'connection')),
      );
}

@immutable
class SeatLayerPickerSnapshot {
  static const String currentSchema = 'seatlayer.picker.snapshot/1';

  const SeatLayerPickerSnapshot({
    required this.schema,
    required this.sessionId,
    required this.revision,
    required this.event,
    required this.branding,
    required this.categories,
    required this.zones,
    required this.sections,
    required this.generalAdmissionAreas,
    required this.bestAvailableZones,
    required this.map,
    required this.selection,
    required this.selectionValidity,
    required this.maxSelection,
    required this.ticketCount,
    required this.cartLines,
    required this.cartTotal,
    required this.currency,
    required this.hold,
    required this.accessConfigured,
    required this.accessStatus,
    required this.capabilities,
    this.accessReason,
    this.line,
    this.suites = const <SeatLayerPickerSuite>[],
    this.cartCountText,
    this.offer,
    this.together,
  });

  final String schema;
  final String sessionId;
  final int revision;
  final SeatLayerPickerEventDetails event;
  final SeatLayerPickerBranding branding;
  final List<SeatLayerPickerCategory> categories;
  final List<SeatLayerPickerZone> zones;
  final List<SeatLayerPickerSectionSummary> sections;
  final List<GAArea> generalAdmissionAreas;
  final List<SeatLayerPickerZone> bestAvailableZones;
  final SeatLayerPickerMapState map;
  final List<SelectedSeat> selection;
  final SelectionValidity? selectionValidity;
  final int maxSelection;
  final int ticketCount;
  final List<SeatLayerCheckoutLineItem> cartLines;
  final double cartTotal;
  final String currency;
  final SeatLayerPickerHold hold;
  final bool accessConfigured;
  final String accessStatus;
  final String? accessReason;
  final Set<String> capabilities;

  /// The waiting line as this snapshot reports it.
  ///
  /// Between snapshots the page reports it on its own, so read
  /// [SeatLayerPickerState.line] for what it says now.
  final SeatLayerWaitingLine? line;

  /// Each whole suite that is chosen or held, on an event that sells them.
  ///
  /// For a moment it can lack a suite that a seat of [selection] names; the
  /// next snapshot has it.
  final List<SeatLayerPickerSuite> suites;

  /// What the cart holds, in the page's words ("1 suite · 12 guests"), or null
  /// without a suite. Print it in the place of a ticket count.
  final String? cartCountText;

  /// The ticket offer that runs, or the next one, in the page's words.
  final SeatLayerTicketOffer? offer;

  /// The seats an open seat card asks about together, or null where it asks
  /// about one. They are in [selection], and in no cart yet.
  final SeatLayerSeatsTogether? together;

  List<FloorInfo> get floors => map.floors;
  SeatLayerHoldOwner? get holdOwner => hold.owner;

  static SeatLayerPickerSnapshot? fromJson(Object? value) {
    final schema = jStr(jGet(value, 'schema'));
    final sessionId = jStr(jGet(value, 'sessionId'));
    final revision = jInt(jGet(value, 'revision'));
    final event = SeatLayerPickerEventDetails.fromJson(jGet(value, 'event'));
    if (schema != currentSchema ||
        sessionId == null ||
        revision == null ||
        event == null) {
      return null;
    }

    final catalog = jGet(value, 'catalog');
    final selectionNode = jGet(value, 'selection');
    final cart = jGet(value, 'cart');
    final holdNode = jGet(value, 'hold');
    final access = jGet(value, 'access');
    final reported = jListOf(
      jGet(cart, 'items') ?? jGet(cart, 'lines'),
      SeatLayerCheckoutLineItem.fromJson,
    );
    final selected = List<SelectedSeat>.unmodifiable(
      jListOf(jGet(selectionNode, 'seats'), SelectedSeat.fromJson),
    );
    // A runtime with a live hold reports the HOLD's lines as the cart and
    // drops a seat the buyer selected since (runtime ≤ 0.84.0, bridge
    // `checkoutLines`): back from checkout, every new seat was drawn selected
    // on the map and missing from the cart. The seat is a fact the snapshot
    // still carries, so the cart is completed from it here; the runtime's
    // Continue already replaces the hold with the whole selection.
    final reportedLabels = <String>{for (final line in reported) line.label};
    final missing = <SeatLayerCheckoutLineItem>[
      for (final seat in selected)
        if (!reportedLabels.contains(seat.label))
          SeatLayerCheckoutLineItem.fromSelectedSeat(seat),
    ];
    final lines = List<SeatLayerCheckoutLineItem>.unmodifiable(
      <SeatLayerCheckoutLineItem>[...reported, ...missing],
    );
    // The runtime's own count and total describe the lines it reported; once
    // a line is added here they are recounted from the lines themselves.
    final completed = missing.isNotEmpty;

    return SeatLayerPickerSnapshot(
      schema: schema!,
      sessionId: sessionId,
      revision: revision,
      event: event,
      branding: SeatLayerPickerBranding.fromJson(jGet(value, 'branding')),
      categories: List<SeatLayerPickerCategory>.unmodifiable(
        jListOf(jGet(catalog, 'categories'), SeatLayerPickerCategory.fromJson),
      ),
      zones: List<SeatLayerPickerZone>.unmodifiable(
        jListOf(jGet(catalog, 'zones'), SeatLayerPickerZone.fromJson),
      ),
      sections: List<SeatLayerPickerSectionSummary>.unmodifiable(
        jListOf(
          jGet(catalog, 'sections'),
          SeatLayerPickerSectionSummary.fromJson,
        ),
      ),
      generalAdmissionAreas: List<GAArea>.unmodifiable(
        jListOf(jGet(catalog, 'gaAreas'), GAArea.fromJson),
      ),
      bestAvailableZones: List<SeatLayerPickerZone>.unmodifiable(
        jListOf(
          jGet(catalog, 'bestAvailableZones'),
          SeatLayerPickerZone.fromJson,
        ),
      ),
      map: SeatLayerPickerMapState.fromJson(jGet(value, 'map')),
      selection: selected,
      selectionValidity: SelectionValidity.fromJson(
        jGet(selectionNode, 'validity'),
      ),
      maxSelection: jInt(jGet(selectionNode, 'maxSelection')) ?? 10,
      ticketCount: completed
          ? lines.fold<int>(0, (sum, line) => sum + line.quantity)
          : (jInt(jGet(cart, 'quantity')) ?? selected.length),
      cartLines: lines,
      cartTotal: completed
          ? lines.fold<double>(0, (sum, line) => sum + line.total)
          : (jDouble(jGet(cart, 'total')) ??
              lines.fold<double>(0, (sum, line) => sum + line.total)),
      currency: jStr(jGet(cart, 'currency')) ?? event.currency,
      hold: SeatLayerPickerHold.fromJson(holdNode),
      accessConfigured: jBool(jGet(access, 'configured')) ?? false,
      accessStatus: jStr(jGet(access, 'status')) ?? 'public',
      accessReason: jStr(jGet(access, 'reason')),
      capabilities: Set<String>.unmodifiable(
        _enabledCapabilities(jGet(value, 'features')),
      ),
      line: SeatLayerWaitingLine.fromJson(jGet(value, 'line')),
      suites: List<SeatLayerPickerSuite>.unmodifiable(
        jListOf(jGet(value, 'suites'), SeatLayerPickerSuite.fromJson),
      ),
      cartCountText: completed ? null : _countText(cart),
      offer: SeatLayerTicketOffer.fromJson(jGet(value, 'offer')),
      together: SeatLayerSeatsTogether.fromJson(
        jGet(selectionNode, 'together'),
      ),
    );
  }
}

String? _countText(Object? cart) {
  final words = jStr(jGet(cart, 'countText'))?.trim() ?? '';
  return words.isEmpty ? null : words;
}

Set<String> _enabledCapabilities(Object? value) {
  final fields = jObj(value);
  if (fields == null) return const <String>{};
  final out = <String>{};
  for (final entry in fields.entries) {
    if (entry.value == true) out.add(entry.key);
    if (entry.value is List && (entry.value as List).isNotEmpty) {
      out.add(entry.key);
    }
  }
  return out;
}

@immutable
class SeatLayerPickerState {
  const SeatLayerPickerState({
    required this.phase,
    required this.busyAction,
    this.snapshot,
    this.checkoutHandoff,
    this.generalAdmissionCandidate,
    this.error,
    this.holdLapsed = false,
    this.mapFramed = false,
    this.line,
  });

  const SeatLayerPickerState.initializing()
      : phase = SeatLayerPickerPhase.initializing,
        busyAction = SeatLayerPickerBusyAction.none,
        snapshot = null,
        checkoutHandoff = null,
        generalAdmissionCandidate = null,
        error = null,
        holdLapsed = false,
        mapFramed = false,
        line = null;

  final SeatLayerPickerPhase phase;
  final SeatLayerPickerBusyAction busyAction;
  final SeatLayerPickerSnapshot? snapshot;
  final SeatLayerCheckoutHandoff? checkoutHandoff;
  final GAArea? generalAdmissionCandidate;
  final Object? error;

  /// Whether the last availability read found the buyer's own hold gone.
  ///
  /// The snapshot in hand may still describe a live hold — it was read before
  /// the reconciliation that condemned it, or the runtime has not pushed the
  /// cleared one yet — and a countdown running off THAT is the whole defect
  /// this flag closes: a dead hold with a live clock, discovered at checkout.
  /// While it is set [hold] answers null, so nothing downstream can tick.
  final bool holdLapsed;

  /// Whether the runtime has framed the map inside the chrome standing on it.
  ///
  /// False until the first viewport-inset report lands after the picker is
  /// ready. The first snapshot arrives before the renderer has been told what
  /// the native chrome covers, so a map revealed on that snapshot alone is
  /// shown in one frame and re-fitted in the next — which a buyer reads as the
  /// screen loading twice. Presentation only: nothing waits on this, and the
  /// picker is fully ready and callable while it is still false.
  final bool mapFramed;

  /// What the event's waiting line says now; null on an event without one, and
  /// on a page without `waiting-line-v1`.
  ///
  /// During a countdown the page reports it once a second. Such a tick changes
  /// this value without notifying the controller's own listeners: listen to
  /// `SeatLayerPickerController.waitingLine` for it.
  final SeatLayerWaitingLine? line;

  int get revision => snapshot?.revision ?? 0;
  String? get sessionId => snapshot?.sessionId;
  SeatLayerPickerEventDetails? get event => snapshot?.event;
  SeatLayerPickerBranding? get branding => snapshot?.branding;
  List<SeatLayerPickerCategory> get categories =>
      snapshot?.categories ?? const <SeatLayerPickerCategory>[];
  List<SelectedSeat> get selection =>
      snapshot?.selection ?? const <SelectedSeat>[];
  List<SeatLayerCheckoutLineItem> get cartLines =>
      snapshot?.cartLines ?? const <SeatLayerCheckoutLineItem>[];

  /// The ticket offer that runs, or the next one; null without one, and on a
  /// page without `ticket-offer-v1`.
  SeatLayerTicketOffer? get offer => snapshot?.offer;

  /// The whole suites the buyer has chosen or holds.
  List<SeatLayerPickerSuite> get suites =>
      snapshot?.suites ?? const <SeatLayerPickerSuite>[];
  SeatLayerPickerHold? get hold =>
      !holdLapsed && snapshot?.hold.active == true ? snapshot!.hold : null;
  SeatLayerHoldOwner? get holdOwner => snapshot?.holdOwner;
  bool get isReady => phase == SeatLayerPickerPhase.ready;
  bool get isBusy => busyAction != SeatLayerPickerBusyAction.none;
  bool get isTestEvent => event?.mode == EventMode.test;
  bool get hasPickerOwnedHold =>
      hold != null && holdOwner == SeatLayerHoldOwner.picker;
  bool get hasHostOwnedHold =>
      hold != null && holdOwner == SeatLayerHoldOwner.host;
  bool get canMutateInventory => !hasHostOwnedHold;

  /// Whether the work in flight stands between the cart and the checkout.
  ///
  /// Every busy action does, with two exceptions. `picker.removeCartLine`
  /// re-holds the seats that are left before the server answers, which takes
  /// close to two seconds on a real event; greying the one button the buyer
  /// came for through all of it — over a line they have already been told is
  /// gone, and already offered back — reads as a sheet that has stopped
  /// working. It is safe because the controller serialises inventory
  /// mutations: a Continue pressed during a removal is sent after it, against
  /// the cart the buyer can see. What only shows the venue in another way
  /// leaves the cart as it is, and the button with it.
  bool get blocksCheckout =>
      isBusy &&
      busyAction != SeatLayerPickerBusyAction.removingCartLine &&
      busyAction != SeatLayerPickerBusyAction.changingView;

  bool get canCheckout =>
      isReady &&
      !blocksCheckout &&
      lineButton == null &&
      (event?.salesClosed != true ||
          (hold != null && event?.salesState != 'ended')) &&
      (snapshot?.ticketCount ?? 0) > 0 &&
      (snapshot?.selectionValidity?.isValid ?? true);

  Duration holdRemaining(DateTime now) {
    final current = hold;
    if (current == null) return Duration.zero;
    final expiry = current.expiryDate;
    if (expiry == null) return Duration.zero;
    final remaining = expiry.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  SeatLayerPickerState applying(SeatLayerPickerSnapshot next) =>
      SeatLayerPickerState(
        phase:
            next.accessStatus == 'unavailable' || next.accessStatus == 'expired'
                ? SeatLayerPickerPhase.unavailable
                : SeatLayerPickerPhase.ready,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: next,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        // The line may have moved on since a snapshot that is applied again.
        line: identical(next, snapshot) ? line : next.line,
      );

  SeatLayerPickerState withBusy(SeatLayerPickerBusyAction action) =>
      SeatLayerPickerState(
        phase: phase,
        busyAction: action,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        holdLapsed: holdLapsed,
        line: line,
      );

  SeatLayerPickerState withError(Object next) => SeatLayerPickerState(
        phase: SeatLayerPickerPhase.failed,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        error: next,
        holdLapsed: holdLapsed,
        line: line,
      );

  SeatLayerPickerState withActionError(Object next) => SeatLayerPickerState(
        phase: snapshot == null ? SeatLayerPickerPhase.failed : phase,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        error: next,
        holdLapsed: holdLapsed,
        line: line,
      );

  SeatLayerPickerState withGeneralAdmissionCandidate(GAArea? area) =>
      SeatLayerPickerState(
        phase: phase,
        busyAction: busyAction,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: area,
        mapFramed: mapFramed,
        error: error,
        holdLapsed: holdLapsed,
        line: line,
      );

  SeatLayerPickerState withoutError() => SeatLayerPickerState(
        phase: phase,
        busyAction: busyAction,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        holdLapsed: holdLapsed,
        line: line,
      );

  SeatLayerPickerState withHandoff(SeatLayerCheckoutHandoff handoff) =>
      SeatLayerPickerState(
        phase: phase,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: snapshot,
        checkoutHandoff: handoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        holdLapsed: holdLapsed,
        line: line,
      );

  /// A page that takes another's place starts over; the hold handed to checkout
  /// is still the host's.
  SeatLayerPickerState reloading() => SeatLayerPickerState(
        phase: SeatLayerPickerPhase.initializing,
        busyAction: SeatLayerPickerBusyAction.none,
        checkoutHandoff: checkoutHandoff,
      );

  SeatLayerPickerState withoutHandoff() => SeatLayerPickerState(
        phase: phase,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: snapshot,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        error: error,
        holdLapsed: holdLapsed,
        line: line,
      );

  /// The same state with the buyer's hold condemned.
  ///
  /// Applied the moment a refresh reports `holdLapsed`, so the countdown pill
  /// stops on the same frame the buyer is told — rather than on whenever the
  /// runtime's next snapshot happens to arrive.
  SeatLayerPickerState withLapsedHold() => SeatLayerPickerState(
        phase: phase,
        busyAction: busyAction,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        error: error,
        holdLapsed: true,
        line: line,
      );

  /// The same state, with the map now framed inside the native chrome.
  ///
  /// One way only, until the runtime is reloaded and the state starts again
  /// from [SeatLayerPickerState.initializing].
  SeatLayerPickerState withMapFramed() => SeatLayerPickerState(
        phase: phase,
        busyAction: busyAction,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        error: error,
        holdLapsed: holdLapsed,
        mapFramed: true,
        line: line,
      );

  SeatLayerPickerState closed() => SeatLayerPickerState(
        phase: SeatLayerPickerPhase.closed,
        busyAction: SeatLayerPickerBusyAction.none,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        holdLapsed: holdLapsed,
        line: line,
      );

  /// The same state with [next] as what the waiting line says.
  SeatLayerPickerState withLine(SeatLayerWaitingLine? next) =>
      SeatLayerPickerState(
        phase: phase,
        busyAction: busyAction,
        snapshot: snapshot,
        checkoutHandoff: checkoutHandoff,
        generalAdmissionCandidate: generalAdmissionCandidate,
        mapFramed: mapFramed,
        error: error,
        holdLapsed: holdLapsed,
        line: next,
      );
}

/// Read-only convenience view for hosts that prefer map semantics.
UnmodifiableListView<SeatLayerCheckoutLineItem> checkoutLinesOf(
  SeatLayerPickerState state,
) =>
    UnmodifiableListView(state.cartLines);

/// Whether two selections name the same seats on the same tiers.
///
/// Identity and tier only: a snapshot repeats the whole selection on every
/// revision, and comparing the objects would report a change every time the
/// runtime re-serialised seats nothing had happened to.
bool pickerSameSelection(List<SelectedSeat> left, List<SelectedSeat> right) {
  if (left.length != right.length) return false;
  for (var i = 0; i < left.length; i++) {
    if (left[i].id != right[i].id || left[i].tierId != right[i].tierId) {
      return false;
    }
  }
  return true;
}

/// Whether two validity reports say the same thing.
bool pickerSameValidity(SelectionValidity? left, SelectionValidity? right) =>
    left?.isValid == right?.isValid &&
    left?.count == right?.count &&
    left?.required == right?.required &&
    left?.remaining == right?.remaining;
