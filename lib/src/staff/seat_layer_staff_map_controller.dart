import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import '../bridge/bridge_client.dart';
import '../bridge/bridge_profile.dart';
import '../bridge/bridge_protocol.dart';
import '../bridge/bridge_session.dart';
import '../json.dart';
import '../payloads.dart';
import '../picker/seat_layer_picker_theme.dart';
import '../seat_layer_error.dart';
import 'staff_map_configuration.dart';
import 'staff_models.dart';

/// Drives one staff map: what a person taps as streams, what your app changes
/// as methods.
///
/// Create one per screen and [dispose] it with the screen. What you set is kept:
/// set before the map is ready, it shows as soon as the map is, and a page that
/// the system closed and that opens again shows it too.
class SeatLayerStaffMapController
    extends SeatLayerBridgeSession<SeatLayerStaffMapConfiguration> {
  SeatLayerStaffMapController() {
    _ready = onReady.listen((_) => unawaited(_bringBack()));
  }

  late final StreamSubscription<ReadyInfo> _ready;

  /// The last payload of each command that sets something, for the next page.
  final Map<String, Map<String, Object?>> _set =
      <String, Map<String, Object?>>{};
  String? _event;
  List<SeatLayerStaffSeat> _selection = const <SeatLayerStaffSeat>[];
  SeatLayerStaffConnection? _staffConnection;

  final _onSelection = StreamController<List<SeatLayerStaffSeat>>.broadcast();
  final _onAreaTapped = StreamController<SeatLayerStaffArea>.broadcast();
  final _onSelectionLimit = StreamController<int>.broadcast();
  final _onStaffConnection =
      StreamController<SeatLayerStaffConnection>.broadcast();

  // MARK: - State

  /// The seats that are chosen on the map now.
  List<SeatLayerStaffSeat> get selection => _selection;

  /// How the map stands with the server, or null before it has said so.
  SeatLayerStaffConnection? get staffConnection => _staffConnection;

  // MARK: - Events

  /// A person chose or let go of a seat: every seat chosen now. What your app
  /// sets with [setSelection] does not come back here.
  Stream<List<SeatLayerStaffSeat>> get onSelection => _onSelection.stream;

  /// A person tapped a standing area: ask how many places to sell.
  Stream<SeatLayerStaffArea> get onAreaTapped => _onAreaTapped.stream;

  /// A person tapped one seat more than `maxSelectedObjects`, the number here.
  Stream<int> get onSelectionLimit => _onSelectionLimit.stream;

  /// Each change of [staffConnection].
  Stream<SeatLayerStaffConnection> get onStaffConnection =>
      _onStaffConnection.stream;

  @override
  @protected
  void handleSurfaceEvent(String name, Object? payload) {
    if (isDisposed) return;
    switch (name) {
      case 'staff.selection':
        _chosen(jListOf(jGet(payload, 'seats'), SeatLayerStaffSeat.fromJson));
        _onSelection.add(_selection);
      case 'staff.areaTapped':
        final area = SeatLayerStaffArea.fromJson(jGet(payload, 'area'));
        if (area != null) _onAreaTapped.add(area);
      case 'staff.selectionLimit':
        final max = jInt(jGet(payload, 'max'));
        if (max != null) _onSelectionLimit.add(max);
      case 'staff.connection':
        final connection = SeatLayerStaffConnection.fromJson(payload);
        if (connection == null || connection == _staffConnection) return;
        _staffConnection = connection;
        _onStaffConnection.add(connection);
      case 'staff.error':
        emitError(SeatLayerError.bridge(BridgeErrorPayload.fromJson(payload)));
      default:
        super.handleSurfaceEvent(name, payload);
    }
  }

  // MARK: - Commands

  /// Choose exactly these seats, by inventory label. The answer is what the map
  /// shows as chosen: a label it does not know, or that cannot be chosen, is not
  /// in it. Empty while the map is not ready.
  Future<List<SeatLayerStaffSeat>> setSelection(List<String> labels) async {
    final answer = await _keep(
      'staff.setSelection',
      <String, Object?>{'objects': List<String>.of(labels)},
    );
    if (answer == null) return const <SeatLayerStaffSeat>[];
    _chosen(jListOf(jGet(answer, 'seats'), SeatLayerStaffSeat.fromJson));
    return _selection;
  }

  /// Bring these seats into sight, by inventory label.
  Future<void> showObjects(List<String> labels) async {
    await run('staff.showObjects', <String, Object?>{'objects': labels});
  }

  /// Go to the section named [label], or to the whole hall for null. False when
  /// the hall has no such section.
  Future<bool> focusSection(String? label) async =>
      jBool(jGet(
        await run('staff.focusSection', <String, Object?>{'label': label}),
        'found',
      )) ==
      true;

  /// Free seats that are not to be sold here. Replaces the ones set before.
  Future<void> setUnavailableObjects(
    List<String> labels, {
    String? reason,
  }) async {
    await _keep('staff.setUnavailableObjects', <String, Object?>{
      'objects': List<String>.of(labels),
      if (reason != null) 'reason': reason,
    });
  }

  /// Put a ring around these seats, such as those a buyer has now. Replaces the
  /// ones set before.
  Future<void> setMarkedObjects(List<String> labels) async {
    await _keep(
      'staff.setMarkedObjects',
      <String, Object?>{'objects': List<String>.of(labels)},
    );
  }

  /// What the map shows as the price of each category, by its key. Null shows
  /// no price.
  Future<void> setCategoryPrices(
    Map<String, SeatLayerStaffPrice>? prices,
  ) async {
    await _keep('staff.setCategoryPrices', <String, Object?>{
      'prices': prices == null ? null : staffPricesToJson(prices),
    });
  }

  /// Show only the seats of these categories in full. Null shows all of them.
  Future<void> setCategoryFilter(List<String>? categoryKeys) async {
    await _keep('staff.setCategoryFilter', <String, Object?>{
      'categoryKeys': categoryKeys == null ? null : List.of(categoryKeys),
    });
  }

  /// Paint the map light or dark in place.
  Future<void> setThemeMode(SeatLayerThemeMode mode) async {
    await _keep('staff.setThemeMode', <String, Object?>{'mode': mode.raw});
  }

  /// The room your own bars take over the map, in logical pixels: the hall is
  /// fitted beside it. Null clears it.
  Future<void> setMapInsets(EdgeInsets? insets) async {
    await _keep('staff.setMapInsets', <String, Object?>{
      'insets': insets == null ? null : staffInsetsToJson(insets),
    });
  }

  // MARK: - The next page

  /// Remembers [payload] for the next page and sends it to the one that is up.
  /// Null while there is none.
  Future<Object?> _keep(String command, Map<String, Object?> payload) async {
    _set[command] = payload;
    return isReady ? run(command, payload) : null;
  }

  void _chosen(List<SeatLayerStaffSeat> seats) {
    _selection = List<SeatLayerStaffSeat>.unmodifiable(seats);
    _set['staff.setSelection'] = <String, Object?>{
      'objects': <String>[for (final seat in seats) seat.label],
    };
  }

  /// A page is ready: it shows what was set before it was.
  Future<void> _bringBack() async {
    final seats = _set['staff.setSelection'];
    try {
      for (final MapEntry(:key, :value) in Map.of(_set).entries) {
        if (key != 'staff.setSelection') await run(key, value);
      }
      // Last, for it can depend on the seats that are not to be sold.
      if (seats != null && identical(seats, _set['staff.setSelection'])) {
        final answer = await run('staff.setSelection', seats);
        _chosen(jListOf(jGet(answer, 'seats'), SeatLayerStaffSeat.fromJson));
      }
    } on SeatLayerError catch (error) {
      if (!isDisposed && isReady) emitError(error);
    }
  }

  @override
  @internal
  Future<ReadyInfo> beginHandshake(
    BridgeChannel channel,
    SeatLayerStaffMapConfiguration configuration, {
    SeatLayerBridgeProfile profile = SeatLayerBridgeProfile.staff,
  }) {
    // Another event's seats are not this one's.
    if (_event != null && _event != configuration.event) {
      _set.clear();
      _selection = const <SeatLayerStaffSeat>[];
    }
    _event = configuration.event;
    _staffConnection = null;
    return super.beginHandshake(channel, configuration, profile: profile);
  }

  @override
  void dispose() {
    if (isDisposed) return;
    super.dispose();
    unawaited(_ready.cancel());
    _onSelection.close();
    _onAreaTapped.close();
    _onSelectionLimit.close();
    _onStaffConnection.close();
  }
}
