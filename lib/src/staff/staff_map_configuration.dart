import 'package:flutter/widgets.dart';

import '../bridge/bridge_client.dart';
import '../bridge/bridge_protocol.dart';
import '../payloads.dart';
import '../picker/seat_layer_picker_theme.dart';
import '../seat_layer_configuration.dart';
import '../seat_layer_surface_configuration.dart';
import 'staff_models.dart';

/// The staff map's page of the renderer this SDK release is pinned to.
const String seatLayerStaffPageUrl =
    '$seatLayerMobileOrigin/seatlayer-js@$seatLayerHostedWebVersion/staff.html';

/// Everything needed to show an organizer's own staff the live map of one
/// event, to pick seats on for a sale.
///
/// The map shows every seat with its state, sold and held ones too, and names
/// no buyer. It holds nothing and sells nothing: your backend does, and it
/// decides what the person at the counter may sell. For a buyer use
/// [SeatLayerConfiguration].
///
/// [selectedObjects], [unavailableObjects], [markedObjects], [categoryPrices],
/// [themeMode] and [mapInsets] are what the map opens with. Change them later
/// with the controller: a new value here changes nothing on an open map.
class SeatLayerStaffMapConfiguration implements SeatLayerSurfaceConfiguration {
  SeatLayerStaffMapConfiguration({
    required this.event,
    this.apiBase,
    this.manageAccessToken,
    this.manageAccessProvider,
    this.locale,
    this.timeZone,
    this.accent,
    this.onAccent,
    this.themeMode,
    this.selectedObjects,
    this.maxSelectedObjects,
    this.unavailableObjects,
    this.unavailableObjectsReason,
    this.unavailableObjectsPaint,
    this.unavailableObjectsSelectable,
    this.markedObjects,
    this.categoryPrices,
    this.mapInsets,
    this.commandTimeout = BridgeClient.defaultTimeout,
    this.handshakeTimeout = const Duration(seconds: 45),
    this.hostInfo = const {},
    this.assetPath = defaultAssetPath,
  }) {
    if (event.trim().isEmpty) throw ArgumentError.value(event, 'event');
    if (manageAccessToken == null && manageAccessProvider == null) {
      throw ArgumentError(
        'give a manageAccessToken, a manageAccessProvider, or both',
      );
    }
    if (manageAccessToken?.isWellFormed == false) {
      // Without the value: an error text ends up in a log.
      throw ArgumentError('not a manage grant', 'manageAccessToken');
    }
    if (maxSelectedObjects != null && maxSelectedObjects! < 1) {
      throw ArgumentError.value(maxSelectedObjects, 'maxSelectedObjects');
    }
  }

  /// The page this SDK release is pinned to. Override only for a pre-release
  /// renderer or a test fixture.
  static const String defaultAssetPath = seatLayerStaffPageUrl;

  /// Event key, e.g. `ev_xxx`. Required.
  final String event;

  /// API origin. Defaults to `https://api.seatlayer.io` on the web side.
  final String? apiBase;

  /// The first grant. Without one the map asks [manageAccessProvider].
  final SeatLayerManageAccessToken? manageAccessToken;

  /// Mints the next grant, in memory, before the current one ends. Without it
  /// the map ends with its first grant.
  final SeatLayerManageAccessProvider? manageAccessProvider;

  /// BCP 47 language for the map, e.g. `de` or `es-MX`.
  final String? locale;

  /// The event's time zone, e.g. `Europe/London`.
  final String? timeZone;

  /// The colour of a chosen control, and of the words on it.
  final Color? accent;
  final Color? onAccent;

  /// Light, dark, or the device's own side.
  final SeatLayerThemeMode? themeMode;

  /// The seats chosen when the map opens, by inventory label.
  final List<String>? selectedObjects;

  /// How many seats can be chosen at once.
  final int? maxSelectedObjects;

  /// Free seats that are not to be sold here, such as those kept for a season
  /// ticket holder. They cannot be chosen.
  final List<String>? unavailableObjects;

  /// Why, in a word or two, for whoever asks the map about such a seat.
  final String? unavailableObjectsReason;

  /// Whether those seats look held (the default) or taken.
  final SeatLayerStaffUnavailablePaint? unavailableObjectsPaint;

  /// Whether held and sold seats can be chosen. Null keeps the web default
  /// (yes): your sale refuses those it cannot sell. False leaves the free ones.
  final bool? unavailableObjectsSelectable;

  /// Seats with a ring around them, such as those a buyer has now while you
  /// choose others for them.
  final List<String>? markedObjects;

  /// What the map shows as the price of a category, by its key.
  final Map<String, SeatLayerStaffPrice>? categoryPrices;

  /// The room your own bars take over the map, in logical pixels.
  final EdgeInsets? mapInsets;

  @override
  final Duration commandTimeout;

  @override
  final Duration handshakeTimeout;

  /// Free-form host identification, for server-side diagnostics.
  final Map<String, String> hostInfo;

  @override
  final String assetPath;

  /// The page asks for a grant in the words a buyer's page asks for access.
  @override
  BuyerAccessTokenProvider? get buyerAccessTokenProvider {
    final provider = manageAccessProvider;
    if (provider == null) return null;
    return (_) async {
      final grant = await provider();
      if (!grant.isWellFormed) throw StateError('not a manage grant');
      return BuyerAccessToken(token: grant.token, expiresAt: grant.expiresAt);
    };
  }

  @override
  Map<String, Object?> initPayload({
    ProtocolRange protocolRange = const ProtocolRange(min: 2, max: 2),
  }) =>
      <String, Object?>{
        'protocol': protocolRange.toJson(),
        'host': <String, Object?>{
          'platform': 'flutter',
          'sdk': seatLayerSdkVersion,
          ...hostInfo,
        },
        'config': <String, Object?>{
          'event': event,
          if (apiBase != null) 'apiBase': apiBase,
          if (manageAccessToken != null)
            'manageAccessToken': manageAccessToken!.toJson(),
          if (manageAccessProvider != null) 'manageAccessProvider': true,
          if (locale != null) 'locale': locale,
          if (timeZone != null) 'timeZone': timeZone,
          if (accent != null || onAccent != null)
            'theme': <String, Object?>{
              if (accent != null) 'accent': _css(accent!),
              if (onAccent != null) 'accentInk': _css(onAccent!),
            },
          if (themeMode != null) 'themeMode': themeMode!.raw,
          if (selectedObjects != null) 'selectedObjects': selectedObjects,
          if (maxSelectedObjects != null)
            'maxSelectedObjects': maxSelectedObjects,
          if (unavailableObjects != null)
            'unavailableObjects': unavailableObjects,
          if (unavailableObjectsReason != null)
            'unavailableObjectsReason': unavailableObjectsReason,
          if (unavailableObjectsPaint != null)
            'unavailableObjectsPaint': unavailableObjectsPaint!.name,
          if (unavailableObjectsSelectable != null)
            'unavailableObjectsSelectable': unavailableObjectsSelectable,
          if (markedObjects != null) 'markedObjects': markedObjects,
          if (categoryPrices != null)
            'categoryPrices': staffPricesToJson(categoryPrices!),
          if (mapInsets != null) 'mapInsets': staffInsetsToJson(mapInsets!),
        },
      };

  /// Whether [other] is the same map, so a rebuilt widget keeps its page instead
  /// of loading it again. What the map only opens with does not count, and a new
  /// grant is no new map: the page asks for the one it needs.
  @override
  bool semanticallyEquals(SeatLayerStaffMapConfiguration other) =>
      seatLayerSameValue(_identity, other._identity) &&
      (manageAccessProvider == null) == (other.manageAccessProvider == null);

  List<Object?> get _identity => <Object?>[
        event,
        apiBase,
        locale,
        timeZone,
        accent,
        onAccent,
        maxSelectedObjects,
        unavailableObjectsPaint,
        unavailableObjectsSelectable,
        commandTimeout,
        handshakeTimeout,
        hostInfo,
        assetPath,
      ];
}

/// [prices] in the page's shape.
Map<String, Object?> staffPricesToJson(
  Map<String, SeatLayerStaffPrice> prices,
) =>
    <String, Object?>{
      for (final MapEntry(:key, :value) in prices.entries) key: value.toJson(),
    };

/// [insets] in the page's shape.
Map<String, Object?> staffInsetsToJson(EdgeInsets insets) => <String, Object?>{
      'top': insets.top,
      'right': insets.right,
      'bottom': insets.bottom,
      'left': insets.left,
    };

String _css(Color color) {
  String channel(double value) =>
      (value * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${channel(color.r)}${channel(color.g)}${channel(color.b)}';
}
