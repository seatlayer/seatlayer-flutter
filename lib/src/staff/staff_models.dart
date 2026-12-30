import 'dart:async';

import '../json.dart';
import '../open_enums.dart';

/// An event-scoped manage grant for the staff map.
///
/// Your backend mints it for one event with the `event:view` capability and
/// `seatLayerMobileOrigin` (`https://cdn.seatlayer.io`), the origin the map
/// runs on, as its allowed origin. A grant lasts a short time: give the map a
/// [SeatLayerManageAccessProvider], so it can ask for the next one.
class SeatLayerManageAccessToken {
  const SeatLayerManageAccessToken({
    required this.token,
    required this.expiresAt,
  });

  /// The grant, `mse_…`.
  final String token;

  /// When the grant ends, epoch milliseconds.
  final double expiresAt;

  /// Whether this has the shape of a manage grant. The map refuses any other.
  bool get isWellFormed =>
      RegExp(r'^mse_[A-Za-z0-9]+$').hasMatch(token) && expiresAt.isFinite;

  Map<String, Object?> toJson() =>
      <String, Object?>{'token': token, 'expiresAt': expiresAt};

  /// Never the grant itself, so that it does not reach a log.
  @override
  String toString() => 'SeatLayerManageAccessToken(expiresAt: $expiresAt)';
}

/// Asks your backend for a new grant: when the map opens without one, before the
/// current one ends, and when the server refused it. Throw when there is none to
/// have, because the person signed out, say.
typedef SeatLayerManageAccessProvider = FutureOr<SeatLayerManageAccessToken>
    Function();

/// A seat or a booth on the staff map.
class SeatLayerStaffSeat {
  const SeatLayerStaffSeat({
    required this.id,
    required this.label,
    required this.displayLabel,
    required this.objectId,
    required this.objectType,
    required this.categoryKey,
    this.sectionId,
    this.floorId,
  });

  final String id;

  /// The inventory label: what your sale names the seat by.
  final String label;

  /// The label as the map shows it.
  final String displayLabel;

  /// The row or the table the seat belongs to; a booth's own id. The chairs of
  /// a table that is sold as one share it.
  final String objectId;

  final ObjectType objectType;
  final String categoryKey;
  final String? sectionId;
  final String? floorId;

  static SeatLayerStaffSeat? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id'));
    final label = jStr(jGet(value, 'label'));
    if (id == null || label == null) return null;
    return SeatLayerStaffSeat(
      id: id,
      label: label,
      displayLabel: jStr(jGet(value, 'displayLabel')) ?? label,
      objectId: jStr(jGet(value, 'objectId')) ?? id,
      objectType: objectTypeOrNull(jGet(value, 'objectType')) ?? ObjectType.seat,
      categoryKey: jStr(jGet(value, 'categoryKey')) ?? '',
      sectionId: jStr(jGet(value, 'sectionId')),
      floorId: jStr(jGet(value, 'floorId')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerStaffSeat && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// A standing area on the staff map.
class SeatLayerStaffArea {
  const SeatLayerStaffArea({
    required this.id,
    required this.label,
    required this.name,
  });

  final String id;

  /// The inventory label: what your sale names the area by.
  final String label;

  /// The name as the map shows it.
  final String name;

  static SeatLayerStaffArea? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id'));
    final label = jStr(jGet(value, 'label'));
    if (id == null || label == null) return null;
    return SeatLayerStaffArea(
      id: id,
      label: label,
      name: jStr(jGet(value, 'name')) ?? label,
    );
  }
}

/// How the staff map stands with the server.
class SeatLayerStaffConnection {
  const SeatLayerStaffConnection({required this.status, this.lastMessageAt});

  /// `live`, `reconnecting`, or `ended` once the grant could not be renewed.
  /// An open set: treat anything else as `reconnecting`.
  final String status;

  /// When the map last heard from the server, epoch milliseconds; null before
  /// the first time. What the map shows is as old as this.
  final int? lastMessageAt;

  bool get isLive => status == 'live';

  /// The map shows its last state and gets no more changes. Open it again with
  /// a new grant.
  bool get hasEnded => status == 'ended';

  static SeatLayerStaffConnection? fromJson(Object? value) {
    final status = jStr(jGet(value, 'status'));
    if (status == null) return null;
    return SeatLayerStaffConnection(
      status: status,
      lastMessageAt: jInt(jGet(value, 'lastMessageAt')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerStaffConnection &&
      other.status == status &&
      other.lastMessageAt == lastMessageAt;

  @override
  int get hashCode => Object.hash(status, lastMessageAt);
}

/// The price the staff map shows for one category: an amount, or a range where
/// its seats differ. For display only: your sale sets what is charged.
class SeatLayerStaffPrice {
  const SeatLayerStaffPrice(num this.amount)
      : min = null,
        max = null;

  const SeatLayerStaffPrice.range({required num this.min, required num this.max})
      : amount = null;

  final num? amount;
  final num? min;
  final num? max;

  Object toJson() => amount ?? <String, Object?>{'min': min, 'max': max};
}

/// How the map paints the seats that are free but not to be sold.
enum SeatLayerStaffUnavailablePaint { held, taken }
