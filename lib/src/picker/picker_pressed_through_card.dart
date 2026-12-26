/// A control over the map that is pressed through a seat card's backdrop. Not
/// exported.
library;

import 'package:flutter/widgets.dart';

import 'picker_blocked_regions.dart';

/// Marks [child] as that control: the way back from a seat to the venue.
///
/// A press beside a seat card takes the card away. One on this control only goes
/// back: a buyer who looked from the seat still has its question to answer.
class PickerPressedThroughCard extends StatefulWidget {
  const PickerPressedThroughCard({
    super.key,
    required this.onPressed,
    required this.child,
  });

  /// What the control does, or null while it can do nothing.
  final VoidCallback? onPressed;

  final Widget child;

  /// Presses the control when it stands at [at], a place on the screen, and
  /// says whether it does.
  static bool pressAt(BuildContext context, Offset at) {
    final control = context
        .getInheritedWidgetOfExactType<SeatLayerBlockedRegionScope>()
        ?.registry
        .pressedThroughCard;
    if (control == null || !control.context.mounted) return false;
    final box = control.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    if (!box.paintBounds.contains(box.globalToLocal(at))) return false;
    control.press();
    return true;
  }

  @override
  State<PickerPressedThroughCard> createState() =>
      _PickerPressedThroughCardState();
}

class _PickerPressedThroughCardState extends State<PickerPressedThroughCard> {
  SeatLayerBlockedRegionRegistry? _registry;
  late final PickerThroughCard _control =
      (context: context, press: () => widget.onPressed?.call());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final registry = SeatLayerBlockedRegionScope.maybeOf(context)?.registry;
    if (registry == _registry) return;
    _leave();
    _registry = registry?..pressedThroughCard = _control;
  }

  void _leave() {
    final registry = _registry;
    if (registry?.pressedThroughCard == _control) {
      registry?.pressedThroughCard = null;
    }
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
