import 'package:flutter/widgets.dart';

import 'picker_internal.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';

/// Tells the page about the phone's screen reader, around the map itself.
class PickerScreenReaderSync extends StatefulWidget {
  /// Creates the sync around [child].
  const PickerScreenReaderSync({super.key, required this.child});

  /// The map.
  final Widget child;

  @override
  State<PickerScreenReaderSync> createState() => _PickerScreenReaderSyncState();
}

class _PickerScreenReaderSyncState extends State<PickerScreenReaderSync> {
  SeatLayerPickerController? _picker;
  bool? _on;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final picker = SeatLayerPickerScope.controllerOf(context);
    final on = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    if (identical(picker, _picker) && on == _on) return;
    _picker = picker;
    _on = on;
    // Not from inside the build: the controller tells its listeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(picker, _picker) || on != _on) return;
      // Refused, the map stays one named region: nothing a buyer or an app has
      // to act on.
      ignorePickerAction(picker.setScreenReaderEnabled(on));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The map's place in the ready-made picker, as a screen reader meets it.
///
/// The seats are drawn on a canvas inside the web view, which exposes nothing
/// to assistive technology. With a screen reader on, the page puts its own
/// buttons over them, in a group that names the venue, and this region says
/// nothing. Without them (an earlier page, 3D) the honest thing is to name the
/// region and say where the controls that DO pick a seat are, rather than leave
/// a silent rectangle filling most of the screen.
class PickerMapRegion extends StatelessWidget {
  /// Creates the region around [child].
  const PickerMapRegion({
    super.key,
    required this.focusNode,
    required this.covered,
    required this.child,
  });

  /// Where focus goes when a card hands the screen back.
  final FocusNode focusNode;

  /// Whether something on the map owns the touches now.
  final bool covered;

  /// The map.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final picker = SeatLayerPickerScope.controllerOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final event = picker.state.event;
    final readable = picker.mapIsReadable;
    return Semantics(
      container: true,
      label: readable
          ? null
          : strings.venueMap(event?.venue ?? event?.name ?? strings.venueView),
      hint: readable ? null : strings.venueMapHint,
      child: Focus(
        focusNode: focusNode,
        includeSemantics: !readable,
        child: IgnorePointer(
          // A platform view joins iOS gesture recognition before the overlay
          // does: visual stacking alone does not prevent tap-through.
          ignoring: covered,
          child: child,
        ),
      ),
    );
  }
}
