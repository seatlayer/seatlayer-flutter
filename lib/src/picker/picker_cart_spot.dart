/// Where a ticket the buyer has just added lands. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';

/// Marks [child] as the words of the cart that count the tickets, so that the
/// flying ticket lands on them wherever the layout puts them.
class PickerCartSpot extends StatefulWidget {
  /// Marks [child].
  const PickerCartSpot({super.key, this.fromEnd, required this.child});

  /// How far before the end of [child] the ticket lands, for a line across a
  /// panel with the amount at its end; null for the middle of the words.
  final double? fromEnd;

  /// The words.
  final Widget child;

  @override
  State<PickerCartSpot> createState() => _PickerCartSpotState();
}

class _PickerCartSpotState extends State<PickerCartSpot> {
  SeatLayerPickerController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (identical(controller, _controller)) return;
    _controller?.removeCartSpot(context);
    _controller = controller..addCartSpot(context, fromEnd: widget.fromEnd);
  }

  @override
  void dispose() {
    _controller?.removeCartSpot(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
