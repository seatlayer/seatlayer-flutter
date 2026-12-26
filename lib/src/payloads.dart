import 'dart:async';
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'bridge/bridge_protocol.dart';
import 'json.dart';
import 'open_enums.dart';

// Every type here decodes from a raw JSON graph via a `fromJson` that CANNOT
// throw on an unfamiliar or missing field: unknown fields are ignored and
// missing ones become null. The web bundle is updated independently of the app,
// so an app compiled today must keep working when a bundle a year from now adds
// a field or ships a new enum value. Open enums fold unknown values into their
// `Unknown` variant (see open_enums.dart).

/// Why private buyer access needs a fresh bearer.
class BuyerAccessRefreshReason {
  const BuyerAccessRefreshReason(this.raw);
  final String raw;

  static const initial = BuyerAccessRefreshReason('initial');
  static const expiring = BuyerAccessRefreshReason('expiring');
  static const expired = BuyerAccessRefreshReason('expired');
  static const unauthorized = BuyerAccessRefreshReason('unauthorized');
  static const reconnect = BuyerAccessRefreshReason('reconnect');
  static const manual = BuyerAccessRefreshReason('manual');

  /// A private-event image is being fetched for the buyer's own chrome —
  /// today the seat-view thumbnail on the confirm card.
  static const asset = BuyerAccessRefreshReason('asset');

  factory BuyerAccessRefreshReason.fromRaw(String raw) => switch (raw) {
        'initial' => initial,
        'expiring' => expiring,
        'expired' => expired,
        'unauthorized' => unauthorized,
        'reconnect' => reconnect,
        'manual' => manual,
        'asset' => asset,
        _ => BuyerAccessRefreshReason(raw),
      };

  @override
  bool operator ==(Object other) =>
      other is BuyerAccessRefreshReason && other.raw == raw;
  @override
  int get hashCode => raw.hashCode;
}

class BuyerAccessUnavailableReason {
  const BuyerAccessUnavailableReason(this.raw);
  final String raw;

  static const revoked = BuyerAccessUnavailableReason('revoked');
  static const paused = BuyerAccessUnavailableReason('paused');
  static const invalid = BuyerAccessUnavailableReason('invalid');
  static const originMismatch = BuyerAccessUnavailableReason('origin_mismatch');
  static const eventMismatch = BuyerAccessUnavailableReason('event_mismatch');
  static const groupMismatch = BuyerAccessUnavailableReason('group_mismatch');
  static const modeMismatch = BuyerAccessUnavailableReason('mode_mismatch');
  static const channelDenied = BuyerAccessUnavailableReason('channel_denied');
  static const invalidScope = BuyerAccessUnavailableReason('invalid_scope');
  static const providerFailed = BuyerAccessUnavailableReason('provider_failed');
  static const noToken = BuyerAccessUnavailableReason('no_token');

  factory BuyerAccessUnavailableReason.fromRaw(String raw) =>
      BuyerAccessUnavailableReason(raw);
}

class SelectionViolation {
  const SelectionViolation(this.raw);
  final String raw;

  @override
  bool operator ==(Object other) =>
      other is SelectionViolation && other.raw == raw;
  @override
  int get hashCode => raw.hashCode;
}

class SelectedObjectUnavailableReason {
  const SelectedObjectUnavailableReason(this.raw);
  final String raw;
}

class BuyerAccessToken {
  const BuyerAccessToken({required this.token, this.expiresAt});
  final String token;

  /// Epoch milliseconds; omit to refresh reactively.
  final double? expiresAt;

  Map<String, Object?> toJson() => {
        'token': token,
        if (expiresAt != null) 'expiresAt': expiresAt,
      };
}

class BuyerAccessRequestContext {
  const BuyerAccessRequestContext({required this.reason});
  final BuyerAccessRefreshReason reason;
}

typedef BuyerAccessTokenProvider = FutureOr<BuyerAccessToken> Function(
  BuyerAccessRequestContext context,
);

sealed class SelectionValidator {
  const SelectionValidator();
  Map<String, Object?> toJson();
}

final class MinimumSelectedPlaces extends SelectionValidator {
  const MinimumSelectedPlaces(this.minimum);
  final int minimum;
  @override
  Map<String, Object?> toJson() => {
        'type': 'minimumSelectedPlaces',
        'minimum': minimum,
      };
}

final class ConsecutiveSeats extends SelectionValidator {
  const ConsecutiveSeats();
  @override
  Map<String, Object?> toJson() => const {'type': 'consecutiveSeats'};
}

final class NoOrphanSeats extends SelectionValidator {
  const NoOrphanSeats();
  @override
  Map<String, Object?> toJson() => const {'type': 'noOrphanSeats'};
}

/// A price that a ticket offer sets, as the web picker's list marks it.
///
/// Sent by a runtime that advertises `ticket-offer-v1`, and there only while an
/// offer sets the price.
@immutable
class SeatLayerPriceOffer {
  /// Creates the offer of one price.
  const SeatLayerPriceOffer({
    this.name,
    this.earlyBird = false,
    this.previousPrice,
  });

  /// The offer's name, "Early bird"; null where the organizer gave it none.
  final String? name;

  /// Whether the organizer calls it an early bird, which has its own mark.
  final bool earlyBird;

  /// The price before the offer, to strike through beside the price now. Null
  /// where it was not higher, and on a category whose ticket types alone are on
  /// offer: each of those has its own.
  final double? previousPrice;

  static SeatLayerPriceOffer? fromJson(Object? v) {
    if (jObj(v) == null) return null;
    final name = jStr(jGet(v, 'name'))?.trim() ?? '';
    return SeatLayerPriceOffer(
      name: name.isEmpty ? null : name,
      earlyBird: jBool(jGet(v, 'earlyBird')) ?? false,
      previousPrice: jDouble(jGet(v, 'previousPrice')),
    );
  }
}

/// A ticket tier a category offers (Adult / Child / …).
class CategoryTier {
  const CategoryTier({
    required this.id,
    required this.name,
    required this.price,
    this.currency,
    this.restriction,
    this.buyerMessage,
    this.onOffer,
  });
  final String id;
  final String name;
  final double price;
  final String? currency;
  final String? restriction;
  final String? buyerMessage;

  /// The ticket offer that sets [price], or null. Known on the types of a
  /// `SeatLayerPickerCategory`; a selected seat's own types never have it.
  final SeatLayerPriceOffer? onOffer;

  static CategoryTier? fromJson(Object? v) {
    final id = jStr(jGet(v, 'id'));
    final name = jStr(jGet(v, 'name'));
    final price = jDouble(jGet(v, 'price'));
    if (id == null || name == null || price == null) return null;
    return CategoryTier(
      id: id,
      name: name,
      price: price,
      currency: jStr(jGet(v, 'currency')),
      restriction: jStr(jGet(v, 'restriction')),
      buyerMessage: jStr(jGet(v, 'buyerMessage')),
      onOffer: SeatLayerPriceOffer.fromJson(jGet(v, 'onOffer')),
    );
  }
}

/// Commercial selling/view attributes resolved for a seat.
class SeatCommercialAttributes {
  const SeatCommercialAttributes({
    this.restrictedView,
    this.obstructedView,
    this.premium,
    this.note,
  });
  final bool? restrictedView;
  final bool? obstructedView;
  final bool? premium;
  final String? note;

  static SeatCommercialAttributes? fromJson(Object? v) {
    if (jObj(v) == null) return null;
    return SeatCommercialAttributes(
      restrictedView: jBool(jGet(v, 'restrictedView')),
      obstructedView: jBool(jGet(v, 'obstructedView')),
      premium: jBool(jGet(v, 'premium')),
      note: jStr(jGet(v, 'note')),
    );
  }
}

/// Where the runtime keeps a real photograph of the view from a seat.
///
/// [reference] is an EVENT-SCOPED API path, not a fetchable URL: a private
/// event answers it only for a buyer bearer, so the bytes come through
/// `SeatLayerBuyerAssetLoader` rather than through `Image.network`.
class SeatViewThumb {
  /// Creates a reference to one authored seat-view image.
  const SeatViewThumb({required this.reference, required this.kind});

  /// `/pub/events/<eventKey>/assets/<asset>`, as the runtime wrote it.
  final String reference;

  /// `real` for an uploaded photograph. Decoded as an OPEN string: a value
  /// this package has never heard of is not a reason to drop the photo, and
  /// nothing here may be used to justify drawing a generated stand-in.
  final String kind;

  static SeatViewThumb? fromJson(Object? v) {
    final reference = jStr(jGet(v, 'reference'));
    // A thumbnail with no reference is not half a photograph, it is none:
    // showing the strip for it would promise an image that cannot arrive.
    if (reference == null || reference.isEmpty) return null;
    return SeatViewThumb(
      reference: reference,
      kind: jStr(jGet(v, 'kind')) ?? 'real',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatViewThumb &&
      other.reference == reference &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(reference, kind);
}

/// What the runtime is willing to say about how a seat's view was produced.
///
/// Present only where the seat carries confidence evidence. Every field is
/// buyer-safe copy the runtime already resolved; nothing here is computed or
/// upgraded on this side.
class SeatConfidenceDisclosure {
  /// Creates one resolved passport summary.
  const SeatConfidenceDisclosure({
    required this.headline,
    required this.model,
    required this.reality,
    required this.coverage,
    required this.provenance,
    required this.freshness,
    required this.limitations,
    this.modeledTarget,
  });

  /// The one line the teaser shows.
  final String headline;

  /// How the view was modelled.
  final String model;

  /// How the model relates to the real venue.
  final String reality;

  /// How much of the venue the evidence covers.
  final String coverage;

  /// Where the evidence came from.
  final String provenance;

  /// How current the evidence is.
  final String freshness;

  /// What the model does not claim.
  final List<String> limitations;

  /// What was modelled, when the runtime names it. Optional.
  final String? modeledTarget;

  static SeatConfidenceDisclosure? fromJson(Object? v) {
    final headline = jStr(jGet(v, 'headline'));
    if (headline == null) return null;
    return SeatConfidenceDisclosure(
      headline: headline,
      model: jStr(jGet(v, 'model')) ?? '',
      reality: jStr(jGet(v, 'reality')) ?? '',
      coverage: jStr(jGet(v, 'coverage')) ?? '',
      provenance: jStr(jGet(v, 'provenance')) ?? '',
      freshness: jStr(jGet(v, 'freshness')) ?? '',
      limitations: jGet(v, 'limitations') == null
          ? const <String>[]
          : jListOf(jGet(v, 'limitations'), (item) => jStr(item)),
      modeledTarget: jStr(jGet(v, 'modeledTarget')),
    );
  }
}

/// The whole suite a seat belongs to, on an event that sells a section as one.
class SeatSuite {
  const SeatSuite({required this.id, required this.name, required this.seats});

  /// The suite's id, the same on each of its seats.
  final String id;

  /// Its buyer-facing name, "Suite 4".
  final String name;

  /// How many seats it has.
  final int seats;

  static SeatSuite? fromJson(Object? v) {
    final id = jStr(jGet(v, 'id'))?.trim() ?? '';
    final name = jStr(jGet(v, 'name'))?.trim() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    return SeatSuite(id: id, name: name, seats: jInt(jGet(v, 'seats')) ?? 1);
  }

  @override
  bool operator ==(Object other) =>
      other is SeatSuite &&
      other.id == id &&
      other.name == name &&
      other.seats == seats;

  @override
  int get hashCode => Object.hash(id, name, seats);
}

/// What a seat that its holder sells on is sold with.
///
/// Seats that a holder put up together are bought together: the page chooses
/// and gives back all of them at once.
class SeatResale {
  const SeatResale({required this.seatIds});

  /// The ids of the seats that go together, this one among them, in the order
  /// of the map. One id for a seat that is sold on its own.
  final List<String> seatIds;

  static SeatResale? fromJson(Object? v) {
    if (v is! Map) return null;
    return SeatResale(
      seatIds: List<String>.unmodifiable(
        jListOf(jGet(v, 'seatIds'), (item) => jStr(item)),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatResale && listEquals(other.seatIds, seatIds);

  @override
  int get hashCode => Object.hashAll(seatIds);
}

/// One selected seat.
class SelectedSeat {
  const SelectedSeat({
    required this.id,
    required this.label,
    this.displayLabel,
    this.displayType,
    this.rowType,
    this.objectId,
    this.objectType,
    this.sectionLabel,
    this.rowLabel,
    this.seatNumber,
    this.categoryKey,
    this.price,
    this.currency,
    this.tiers,
    this.tierId,
    this.commercial,
    this.quantity,
    this.bookingMode,
    this.capacity,
    this.minOccupancy,
    this.maxOccupancy,
    this.accessibility,
    this.wheelchairSpaceType,
    this.aisle = false,
    this.boothType,
    this.entrance,
    this.status,
    this.screenPoint,
    this.screenSize,
    this.seatViewThumb,
    this.sightlineMetres,
    this.seatViewConfidence,
    this.floorId,
    this.levelName,
    this.suite,
    this.resale,
    String? seatViewKind,
  }) : _seatViewKind = seatViewKind;

  final String id;
  final String label;

  /// Buyer-facing label (row `displayLabel` applied). Falls back to [label].
  /// NEVER use for booking — [label] is the inventory identity.
  final String? displayLabel;
  final String? displayType;

  /// Deprecated compatibility alias supplied by older chart documents.
  /// New integrations should use [displayType].
  final String? rowType;
  final String? objectId;
  final ObjectType? objectType;

  /// Buyer-facing spatial identity used by native confirmation and cart UI.
  /// These values are display-only; [label] remains the booking identity.
  final String? sectionLabel;
  final String? rowLabel;
  final String? seatNumber;
  final String? categoryKey;

  /// Price for the chosen tier when the category has tiers, else base price.
  final double? price;
  final String? currency;
  final List<CategoryTier>? tiers;

  /// The chosen tier's id; absent when the category has no tiers.
  final String? tierId;
  final SeatCommercialAttributes? commercial;
  final int? quantity;
  final String? bookingMode;
  final int? capacity;
  final int? minOccupancy;
  final int? maxOccupancy;
  final List<String>? accessibility;
  final String? wheelchairSpaceType;

  /// Whether the seat is at an aisle: the end of its row, or beside a way
  /// through it.
  final bool aisle;

  /// How a booth stands, by its open sides: `inline`, `corner`, `peninsula` or
  /// `island`. Null for anything else.
  final String? boothType;

  /// The way in to this seat ("Door 4"), in the organizer's own words.
  final String? entrance;

  /// What the runtime says this seat's live status is, where it says anything.
  ///
  /// Null on every runtime that does not report it, which is why nothing may
  /// require it to be present. It exists for one rule: a seat the buyer cannot
  /// take never raises a card (see `unansweredSeat`). The engine stopped
  /// reporting taps on such seats at all, so this is the belt to that braces —
  /// an older runtime that still reports one must not produce a card asking
  /// the buyer to buy a seat that is already gone.
  final SeatStatus? status;

  /// Where the seat is drawn on the map, in the map surface's own logical
  /// points, or null when the runtime does not report it.
  ///
  /// Present only from runtimes advertising `seat-screen-point-v1`; every
  /// runtime shipped before it omits the field, and a map that has panned
  /// since the seat was tapped makes even a reported point stale. Native
  /// chrome may use it to point at the seat and must never need it: anything
  /// that reads this has to be correct with null.
  final Offset? screenPoint;

  /// How wide and high a table that is sold as one is drawn round
  /// [screenPoint], its chairs included, or null for a seat.
  ///
  /// Present only from runtimes advertising `table-card-v1`.
  final Size? screenSize;

  /// What a view from this seat would show: `real` for an uploaded
  /// photograph, `generated` for a stand-in the runtime drew, or null when
  /// the runtime has not said.
  ///
  /// Sent by a runtime that advertises `seat-view-thumbnail-v1`. A picker
  /// offers `View from here` only for a real photograph; a generated view is
  /// never offered from the card, though the 3D and 360° paths are unchanged.
  ///
  /// No shipped runtime emits a top-level `seatViewKind`: the field was a
  /// guess, and the wire carries the kind inside [seatViewThumb] instead. It
  /// is kept for source compatibility and now falls back to that.
  String? get seatViewKind => _seatViewKind ?? seatViewThumb?.kind;
  final String? _seatViewKind;

  /// The authored photograph of the view from this seat, when the runtime has
  /// one AND its own predicate accepted the reference. Absent means there is
  /// no photograph to show — never a licence to draw a stand-in.
  final SeatViewThumb? seatViewThumb;

  /// How far the seat is from the stage, already rounded the way the web
  /// picker prints it. Only charts with a stage report it.
  final double? sightlineMetres;

  /// What the runtime will say about how this seat's view was produced.
  final SeatConfidenceDisclosure? seatViewConfidence;

  /// The id of the level this seat is on, on a chart with two or more
  /// levels; null on a single-level chart and from a runtime that does not
  /// report it.
  ///
  /// Set even when the level has no name, and names can repeat, so this is
  /// what counts a buyer's seats per level.
  final String? floorId;

  /// The authored name of this seat's level ("Stalls"), on a chart with two
  /// or more levels; null where the chart has one level or the level has no
  /// name. Display only.
  final String? levelName;

  /// The suite this seat is sold with, or null for a seat sold on its own.
  ///
  /// The page selects and gives back all the seats of a suite together. Show
  /// them as one, with the price of the suite rather than this seat's [price].
  final SeatSuite? suite;

  /// Set on a seat that its holder sells on, with the seats that go with it;
  /// null for any other seat.
  final SeatResale? resale;

  /// What to show the buyer. Booking still uses [label].
  String get buyerFacingLabel => displayLabel ?? label;

  static SelectedSeat? fromJson(Object? v) {
    final id = jStr(jGet(v, 'id'));
    final label = jStr(jGet(v, 'label'));
    if (id == null || label == null) return null;
    final tiers = jGet(v, 'tiers');
    return SelectedSeat(
      id: id,
      label: label,
      displayLabel: jStr(jGet(v, 'displayLabel')),
      displayType: jStr(jGet(v, 'displayType')),
      rowType: jStr(jGet(v, 'rowType')),
      objectId: jStr(jGet(v, 'objectId')),
      objectType: objectTypeOrNull(jGet(v, 'objectType')),
      sectionLabel: jStr(jGet(v, 'sectionLabel')),
      rowLabel: jStr(jGet(v, 'rowLabel')),
      seatNumber: jStr(jGet(v, 'seatNumber')),
      categoryKey: jStr(jGet(v, 'categoryKey')),
      price: jDouble(jGet(v, 'price')),
      currency: jStr(jGet(v, 'currency')),
      tiers: tiers == null ? null : jListOf(tiers, CategoryTier.fromJson),
      tierId: jStr(jGet(v, 'tierId')),
      commercial: SeatCommercialAttributes.fromJson(jGet(v, 'commercial')),
      quantity: jInt(jGet(v, 'quantity')),
      bookingMode: jStr(jGet(v, 'bookingMode')),
      capacity: jInt(jGet(v, 'capacity')),
      minOccupancy: jInt(jGet(v, 'minOccupancy')),
      maxOccupancy: jInt(jGet(v, 'maxOccupancy')),
      accessibility: jGet(v, 'accessibility') == null
          ? null
          : jListOf(jGet(v, 'accessibility'), (item) => jStr(item)),
      wheelchairSpaceType: jStr(jGet(v, 'wheelchairSpaceType')),
      aisle: jBool(jGet(v, 'aisle')) ?? false,
      boothType: jStr(jGet(v, 'boothType')),
      entrance: jStr(jGet(v, 'entrance')),
      status: seatStatusOrNull(jGet(v, 'status')),
      screenPoint: _screenPoint(jGet(v, 'screenPoint')),
      screenSize: _screenSize(jGet(v, 'screenSize')),
      seatViewThumb: SeatViewThumb.fromJson(jGet(v, 'seatViewThumb')),
      sightlineMetres: jDouble(jGet(v, 'sightlineMetres')),
      seatViewConfidence:
          SeatConfidenceDisclosure.fromJson(jGet(v, 'seatViewConfidence')),
      floorId: jStr(jGet(v, 'floorId')),
      levelName: jStr(jGet(v, 'levelName')),
      suite: SeatSuite.fromJson(jGet(v, 'suite')),
      resale: SeatResale.fromJson(jGet(v, 'resale')),
      seatViewKind: jStr(jGet(v, 'seatViewKind')),
    );
  }

  /// `{x, y}`, and nothing else. A point with one coordinate missing or
  /// non-finite is not a place on the map, and half a point would aim native
  /// chrome at the map's top-left corner rather than at the seat.
  static Offset? _screenPoint(Object? v) {
    final x = jDouble(jGet(v, 'x'));
    final y = jDouble(jGet(v, 'y'));
    if (x == null || y == null || !x.isFinite || !y.isFinite) return null;
    return Offset(x, y);
  }

  /// `{w, h}`, both of them more than nothing.
  static Size? _screenSize(Object? v) {
    final width = jDouble(jGet(v, 'w'));
    final height = jDouble(jGet(v, 'h'));
    if (width == null || height == null) return null;
    final size = Size(width, height);
    return size.isFinite && !size.isEmpty ? size : null;
  }
}

class SelectionValidity {
  const SelectionValidity({
    required this.isValid,
    required this.count,
    required this.required,
    required this.remaining,
    required this.seats,
    required this.violations,
  });

  final bool isValid;
  final int count;
  final int required;
  final int remaining;
  final List<SelectedSeat> seats;
  final List<SelectionViolation> violations;

  static SelectionValidity? fromJson(Object? value) {
    final isValid = jBool(jGet(value, 'isValid'));
    final count = jInt(jGet(value, 'count'));
    final required = jInt(jGet(value, 'required'));
    final remaining = jInt(jGet(value, 'remaining'));
    if (isValid == null ||
        count == null ||
        required == null ||
        remaining == null) {
      return null;
    }
    return SelectionValidity(
      isValid: isValid,
      count: count,
      required: required,
      remaining: remaining,
      seats: jListOf(jGet(value, 'seats'), SelectedSeat.fromJson),
      violations: jListOf(
        jGet(value, 'violations'),
        (item) => item is String ? SelectionViolation(item) : null,
      ),
    );
  }
}

class BuyerAccessExpiredEvent {
  const BuyerAccessExpiredEvent({
    required this.reason,
    required this.refreshed,
    this.code,
  });
  final BuyerAccessRefreshReason reason;
  final String? code;
  final bool refreshed;

  static BuyerAccessExpiredEvent? fromJson(Object? value) {
    final reason = jStr(jGet(value, 'reason'));
    final refreshed = jBool(jGet(value, 'refreshed'));
    if (reason == null || refreshed == null) return null;
    return BuyerAccessExpiredEvent(
      reason: BuyerAccessRefreshReason.fromRaw(reason),
      code: jStr(jGet(value, 'code')),
      refreshed: refreshed,
    );
  }
}

class BuyerAccessUnavailableEvent {
  const BuyerAccessUnavailableEvent({
    required this.reason,
    required this.retryable,
    this.code,
    this.status,
  });
  final BuyerAccessUnavailableReason reason;
  final String? code;
  final int? status;
  final bool retryable;

  static BuyerAccessUnavailableEvent? fromJson(Object? value) {
    final reason = jStr(jGet(value, 'reason'));
    final retryable = jBool(jGet(value, 'retryable'));
    if (reason == null || retryable == null) return null;
    return BuyerAccessUnavailableEvent(
      reason: BuyerAccessUnavailableReason.fromRaw(reason),
      code: jStr(jGet(value, 'code')),
      status: jInt(jGet(value, 'status')),
      retryable: retryable,
    );
  }
}

class SelectedObjectUnavailableEvent {
  const SelectedObjectUnavailableEvent({
    required this.labels,
    required this.reason,
    this.code,
  });
  final List<String> labels;
  final SelectedObjectUnavailableReason reason;
  final String? code;

  static SelectedObjectUnavailableEvent? fromJson(Object? value) {
    final reason = jStr(jGet(value, 'reason'));
    if (reason == null) return null;
    return SelectedObjectUnavailableEvent(
      labels: jListOf(jGet(value, 'labels'), (item) => jStr(item)),
      reason: SelectedObjectUnavailableReason(reason),
      code: jStr(jGet(value, 'code')),
    );
  }
}

/// One line of a hold.
class HoldLineItem {
  const HoldLineItem({
    required this.label,
    this.objectId,
    this.objectType,
    this.categoryKey,
    this.tierId,
    this.unitPrice,
    this.currency,
    this.quantity,
  });

  final String label;
  final String? objectId;
  final ObjectType? objectType;
  final String? categoryKey;
  final String? tierId;

  /// Price in major currency units (45 means $45.00).
  final double? unitPrice;
  final String? currency;
  final int? quantity;

  static HoldLineItem? fromJson(Object? v) {
    final label = jStr(jGet(v, 'label'));
    if (label == null) return null;
    return HoldLineItem(
      label: label,
      objectId: jStr(jGet(v, 'objectId')),
      objectType: objectTypeOrNull(jGet(v, 'objectType')),
      categoryKey: jStr(jGet(v, 'categoryKey')),
      tierId: jStr(jGet(v, 'tierId')),
      unitPrice: jDouble(jGet(v, 'unitPrice')),
      currency: jStr(jGet(v, 'currency')),
      quantity: jInt(jGet(v, 'quantity')),
    );
  }
}

/// An open hold.
class HoldResult {
  const HoldResult({
    required this.holdId,
    required this.expiresAt,
    this.seats,
    this.items,
  });

  final String holdId;

  /// Server expiry, in milliseconds since the epoch. A double: an integral JSON
  /// number (`1712…000`) still decodes here, thanks to [jDouble]'s tolerance —
  /// the double-vs-int guard.
  final double expiresAt;
  final List<SelectedSeat>? seats;
  final List<HoldLineItem>? items;

  DateTime get expiryDate =>
      DateTime.fromMillisecondsSinceEpoch(expiresAt.round());
  Duration get timeRemaining {
    final remaining = expiryDate.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static HoldResult? fromJson(Object? v) {
    if (v == null) return null;
    final holdId = jStr(jGet(v, 'holdId'));
    final expiresAt = jDouble(jGet(v, 'expiresAt'));
    if (holdId == null || expiresAt == null) return null;
    final seats = jGet(v, 'seats');
    final items = jGet(v, 'items');
    return HoldResult(
      holdId: holdId,
      expiresAt: expiresAt,
      seats: seats == null ? null : jListOf(seats, SelectedSeat.fromJson),
      items: items == null ? null : jListOf(items, HoldLineItem.fromJson),
    );
  }
}

/// Best-available response — the server-picked seats plus the hold.
class BestAvailableResult {
  const BestAvailableResult({
    required this.holdId,
    required this.expiresAt,
    required this.labels,
    this.seats,
    this.items,
  });

  final String holdId;
  final double expiresAt;
  final List<String> labels;
  final List<SelectedSeat>? seats;
  final List<HoldLineItem>? items;

  DateTime get expiryDate =>
      DateTime.fromMillisecondsSinceEpoch(expiresAt.round());

  static BestAvailableResult? fromJson(Object? v) {
    if (v == null) return null;
    final holdId = jStr(jGet(v, 'holdId'));
    final expiresAt = jDouble(jGet(v, 'expiresAt'));
    if (holdId == null || expiresAt == null) return null;
    final seats = jGet(v, 'seats');
    final items = jGet(v, 'items');
    return BestAvailableResult(
      holdId: holdId,
      expiresAt: expiresAt,
      labels: jListOf(jGet(v, 'labels'), (e) => jStr(e)),
      seats: seats == null ? null : jListOf(seats, SelectedSeat.fromJson),
      items: items == null ? null : jListOf(items, HoldLineItem.fromJson),
    );
  }
}

/// A general-admission area and its live availability.
class GAArea {
  const GAArea({
    required this.id,
    this.label,
    this.capacity,
    this.available,
    this.categoryKey,
    this.price,
    this.currency,
    this.tiers,
    this.bookingMode,
    this.minOccupancy,
    this.maxOccupancy,
    this.wheelchairPlaces,
    this.wheelchairAvailable,
    this.displayLabel,
    this.displayType,
    this.entrance,
  });

  final String id;
  final String? label;

  /// The name buyers read, where it is not [label].
  final String? displayLabel;

  /// What the chart calls such an area ("Lawn"); null for one without a word
  /// of its own.
  final String? displayType;

  /// The way in to the area.
  final String? entrance;
  final int? capacity;
  final int? available;
  final String? categoryKey;
  final double? price;
  final String? currency;
  final List<CategoryTier>? tiers;

  /// How an area is sold when it is one box for one party: `whole` takes all
  /// its places, `variable` a party from [minOccupancy] to [maxOccupancy].
  /// Null for an area sold per person.
  final String? bookingMode;
  final int? minOccupancy;
  final int? maxOccupancy;

  /// The area's wheelchair places, and how many of them are free.
  final int? wheelchairPlaces;
  final int? wheelchairAvailable;

  static GAArea? fromJson(Object? v) {
    final id = jStr(jGet(v, 'id'));
    if (id == null) return null;
    final tiers = jGet(v, 'tiers');
    return GAArea(
      id: id,
      label: jStr(jGet(v, 'label')),
      capacity: jInt(jGet(v, 'capacity')),
      available: jInt(jGet(v, 'available')),
      categoryKey: jStr(jGet(v, 'categoryKey')),
      price: jDouble(jGet(v, 'price')),
      currency: jStr(jGet(v, 'currency')),
      tiers: tiers == null ? null : jListOf(tiers, CategoryTier.fromJson),
      bookingMode: jStr(jGet(v, 'bookingMode')),
      minOccupancy: jInt(jGet(v, 'minOccupancy')),
      maxOccupancy: jInt(jGet(v, 'maxOccupancy')),
      wheelchairPlaces: jInt(jGet(v, 'wheelchairPlaces')),
      wheelchairAvailable: jInt(jGet(v, 'wheelchairAvailable')),
      displayLabel: jStr(jGet(v, 'displayLabel')),
      displayType: jStr(jGet(v, 'displayType')),
      entrance: jStr(jGet(v, 'entrance')),
    );
  }
}

/// One floor of a multi-floor venue.
class FloorInfo {
  const FloorInfo({required this.id, required this.name, this.level});
  final String id;
  final String name;

  /// Where this floor sits in the building, ground being zero.
  ///
  /// **The SeatLayer runtime does not send this** (confirmed against the
  /// native-chrome contract, 2026-08-28), so it is null in practice and the
  /// SDK orders nothing by it: the snapshot's own order is the venue's order,
  /// stage upward, and it is the order the strip draws. Read leniently anyway,
  /// so a chart that one day carries a level is not a decode failure.
  final int? level;

  static FloorInfo? fromJson(Object? v) {
    final id = jStr(jGet(v, 'id'));
    final name = jStr(jGet(v, 'name'));
    if (id == null || name == null) return null;
    return FloorInfo(id: id, name: name, level: jInt(jGet(v, 'level')));
  }
}

/// Rich hover payload — everything a seat popover needs.
class SeatHoverDetails {
  const SeatHoverDetails({
    this.id,
    this.label,
    this.displayLabel,
    this.categoryKey,
    this.categoryLabel,
    this.categoryColor,
    this.status,
    this.price,
    this.currency,
    this.sectionLabel,
    this.rowLabel,
    this.seatNumber,
    this.rowType,
    this.tiers,
    this.tierId,
    this.commercial,
  });

  final String? id;
  final String? label;
  final String? displayLabel;
  final String? categoryKey;
  final String? categoryLabel;
  final String? categoryColor;
  final SeatStatus? status;
  final double? price;
  final String? currency;
  final String? sectionLabel;
  final String? rowLabel;
  final String? seatNumber;

  /// Buyer-facing type word for the row/table; absent means "Row".
  final String? rowType;
  final List<CategoryTier>? tiers;
  final String? tierId;
  final SeatCommercialAttributes? commercial;

  static SeatHoverDetails? fromJson(Object? v) {
    if (jObj(v) == null) return null;
    final tiers = jGet(v, 'tiers');
    return SeatHoverDetails(
      id: jStr(jGet(v, 'id')),
      label: jStr(jGet(v, 'label')),
      displayLabel: jStr(jGet(v, 'displayLabel')),
      categoryKey: jStr(jGet(v, 'categoryKey')),
      categoryLabel: jStr(jGet(v, 'categoryLabel')),
      categoryColor: jStr(jGet(v, 'categoryColor')),
      status: seatStatusOrNull(jGet(v, 'status')),
      price: jDouble(jGet(v, 'price')),
      currency: jStr(jGet(v, 'currency')),
      sectionLabel: jStr(jGet(v, 'sectionLabel')),
      rowLabel: jStr(jGet(v, 'rowLabel')),
      seatNumber: jStr(jGet(v, 'seatNumber')),
      rowType: jStr(jGet(v, 'rowType')),
      tiers: tiers == null ? null : jListOf(tiers, CategoryTier.fromJson),
      tierId: jStr(jGet(v, 'tierId')),
      commercial: SeatCommercialAttributes.fromJson(jGet(v, 'commercial')),
    );
  }
}

/// What `sys.ready` reports once the chart exists.
class ReadyInfo {
  const ReadyInfo({
    required this.protocolRevision,
    required this.mode,
    required this.transport,
    this.eventKey,
    this.timeToHelloMs,
    this.timeToReadyMs,
  });

  /// The negotiated protocol revision.
  final int protocolRevision;

  /// Whether the served event books real inventory.
  final EventMode mode;

  /// Which shim the bundle actually selected — confirm this is
  /// [TransportName.flutter].
  final TransportName transport;

  /// The event key the chart was built for.
  final String? eventKey;

  /// Milliseconds from arming the handshake to the runtime's `hello`.
  ///
  /// This isolates WebView creation, document fetch and bundle evaluation from
  /// the event/API work after `init`. Subtract it from [timeToReadyMs] for the
  /// `hello` → ready span. Null outside a live handshake.
  final int? timeToHelloMs;

  /// Milliseconds from the view arming the handshake to `sys.ready`.
  ///
  /// The whole cold path, end to end, up to the chart's first render. It is
  /// the number that decides whether a buyer thinks the app is broken.
  ///
  /// Nothing is logged with it. Report it to your own analytics if you want it;
  /// an SDK that prints timings into a host's console is a nuisance, and one
  /// that ships them somewhere is worse.
  ///
  /// `null` for a [ReadyInfo] not produced by a live handshake.
  final int? timeToReadyMs;

  factory ReadyInfo.fromJson(
    Object? payload, {
    int? timeToHelloMs,
    int? timeToReadyMs,
  }) =>
      ReadyInfo(
        protocolRevision:
            jInt(jGet(payload, 'protocol')) ?? seatLayerProtocolMin,
        mode: eventModeOrNull(jGet(payload, 'mode')) ?? EventMode.live,
        transport: transportNameOrNull(jGet(payload, 'transport')) ??
            const TransportNameUnknown(''),
        eventKey: jStr(jGet(jGet(payload, 'chart'), 'event')),
        timeToHelloMs: timeToHelloMs,
        timeToReadyMs: timeToReadyMs,
      );
}

/// Advertised by a runtime that reports the 2D panorama's own words instead of
/// drawing them, so a native host can print them on its own chrome.
///
/// Named here rather than beside the picker because both sides of the bridge
/// need it: the handshake reads it to decide what to suppress, and the picker
/// reads it to decide whether to draw.
const String seatLayerSeatViewChromeCapability = 'native-seat-view-chrome-v1';

/// Advertised by a runtime that speaks the native-chrome contract, including
/// `picker.setThemeMode`'s optional map ground.
const String seatLayerNativeChromeContractCapability =
    'native-chrome-contract-v1';

/// Advertised by a runtime that frames against host-reported viewport insets.
const String seatLayerViewportInsetsCapability = 'viewport-insets-v1';

/// Advertised by a runtime that stacks a multi-floor venue and accepts the
/// `'all'` sentinel on `picker.setFloor`.
const String seatLayerFloorStackCapability = 'floor-stack-v1';

/// Advertised by a runtime that hands its own chart-load beacon to the host.
const String seatLayerChartLoadTraceCapability = 'chart-load-trace-v1';

/// Advertised by a runtime that reports the authored seat-view photograph,
/// the distance to the stage and the seat's confidence disclosure on each
/// `selection[]` entry.
const String seatLayerSeatViewThumbnailCapability = 'seat-view-thumbnail-v1';

/// Advertised by a runtime whose accessibility filter moves the camera the way
/// the web menu does, and that answers `picker.focusAccessibilityFilter` and
/// `picker.focusNextAccessibleSection`.
///
/// Without it the three commands are simply absent: an older runtime applies a
/// filter and leaves the camera where it was, so native chrome that offered a
/// "jump to the next section" control would be offering a command with nowhere
/// to land.
const String seatLayerAccessibilityFocusCapability = 'accessibility-focus-v1';

/// Advertised by a runtime that reports `sections[].accessibleFree` — how many
/// free spaces each section holds per provision key.
///
/// Present-only: a key that is absent was NOT COUNTED, which is a different
/// fact from zero, so chrome reads a missing entry as "say nothing" rather
/// than as "none left".
const String seatLayerSectionAccessCountsCapability =
    'section-access-counts-v1';

/// What the bundle advertises in `hello`.
class BundleInfo {
  const BundleInfo({
    required this.bundle,
    required this.protocolRange,
    required this.capabilities,
    required this.events,
    required this.commands,
  });

  final String bundle;
  final ProtocolRange protocolRange;
  final List<String> capabilities;
  final List<String> events;
  final List<String> commands;

  factory BundleInfo.fromJson(Object? payload) => BundleInfo(
        bundle: jStr(jGet(payload, 'bundle')) ?? 'unknown',
        protocolRange: ProtocolRange.from(jGet(payload, 'protocol')) ??
            ProtocolRange.native,
        capabilities: jListOf(jGet(payload, 'capabilities'), (e) => jStr(e)),
        events: jListOf(jGet(payload, 'events'), (e) => jStr(e)),
        commands: jListOf(jGet(payload, 'commands'), (e) => jStr(e)),
      );

  /// Whether the bundle accepts a command, so the app can hide UI for
  /// capabilities an older bundle lacks instead of discovering
  /// `unsupported_command` at tap time.
  bool supportsCommand(String command) => commands.contains(command);
  bool supportsCapability(String capability) =>
      capabilities.contains(capability);
}

/// An event this build does not model — a bundle newer than the app. Delivered
/// raw so it can be logged rather than silently lost.
class UnknownEvent {
  const UnknownEvent({required this.name, this.payload});
  final String name;
  final Object? payload;
}
