import 'package:flutter/widgets.dart';

import '../bridge/bridge_page_recovery.dart';
import '../bridge/bridge_profile.dart';
import '../payloads.dart';
import '../seat_layer_error.dart';
import '../seat_layer_page_keeper.dart';
import '../seat_layer_runtime_host.dart';
import 'seat_layer_staff_map_controller.dart';
import 'staff_map_configuration.dart';

/// The live map of one event for an organizer's own staff, to pick seats on for
/// a sale at the counter.
///
/// Give it a definite size. It draws the hall, its zoom buttons and a line about
/// the section in sight; everything else is your app's. When the system closes
/// the map's page to save memory, the map opens it again with the same seats.
class SeatLayerStaffMap extends StatefulWidget {
  const SeatLayerStaffMap({
    super.key,
    required this.controller,
    required this.configuration,
    this.onReady,
    this.onLoadError,
    this.backgroundColor,
  });

  final SeatLayerStaffMapController controller;
  final SeatLayerStaffMapConfiguration configuration;

  /// Called when the map stands, and again when it had to be opened anew.
  final void Function(ReadyInfo info)? onReady;

  /// Called when the map cannot open: no connection, a grant that is refused, or
  /// a renderer that does not know the staff map.
  final void Function(SeatLayerError error)? onLoadError;

  /// The colour behind the map while it opens.
  final Color? backgroundColor;

  @override
  State<SeatLayerStaffMap> createState() => _SeatLayerStaffMapState();
}

class _SeatLayerStaffMapState extends State<SeatLayerStaffMap>
    with WidgetsBindingObserver {
  final SeatLayerPageRecovery _recovery = SeatLayerPageRecovery();
  late final SeatLayerPageKeeper _keeper = SeatLayerPageKeeper(_pageLost);
  int _page = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _keeper.watch(widget.controller);
  }

  @override
  void didUpdateWidget(SeatLayerStaffMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _keeper.watch(widget.controller);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _keeper.appMoved(state);

  void _pageLost() {
    if (!mounted) return;
    if (_recovery.lost()) {
      setState(() => _page += 1);
      return;
    }
    widget.onLoadError?.call(
      const SeatLayerError.transport('The system closed the SeatLayer page.'),
    );
  }

  @override
  void dispose() {
    _keeper.unwatch();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _StaffPage(
        key: ValueKey<int>(_page),
        controller: widget.controller,
        configuration: widget.configuration,
        onReady: widget.onReady,
        onLoadError: widget.onLoadError,
        backgroundColor: widget.backgroundColor,
      );
}

class _StaffPage extends SeatLayerRuntimeHost<SeatLayerStaffMapConfiguration> {
  const _StaffPage({
    super.key,
    required this.controller,
    required this.configuration,
    this.onReady,
    this.onLoadError,
    this.backgroundColor,
  });

  @override
  final SeatLayerStaffMapController controller;

  @override
  final SeatLayerStaffMapConfiguration configuration;

  @override
  final void Function(ReadyInfo info)? onReady;

  @override
  final void Function(SeatLayerError error)? onLoadError;

  @override
  final Color? backgroundColor;

  @override
  SeatLayerBridgeProfile get bridgeProfile => SeatLayerBridgeProfile.staff;
}
