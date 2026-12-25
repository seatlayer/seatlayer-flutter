/// The map with the cart under it, and what stands over the two. Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../seat_layer_map_chrome.dart';

/// One part of [PickerMapOverSheet], in the order in which they are painted.
enum PickerMapPart {
  /// The map and what stands on it.
  map,

  /// The cart.
  sheet,

  /// A card at the foot of the screen.
  over,

  /// Messages over the map.
  notices,
}

/// Gives the cart the height it wants and the map the rest. On a screen too
/// short for the two, the cart is told so and its list gives way.
///
/// [over] has the room of both, so that a card can stand on the foot of the
/// screen. [notices] have the map's.
class PickerMapOverSheet
    extends SlottedMultiChildRenderObjectWidget<PickerMapPart, RenderBox> {
  /// Lays the parts out.
  const PickerMapOverSheet({
    super.key,
    required this.latch,
    required this.map,
    this.sheet,
    this.over,
    this.notices,
  });

  /// The latch of the [SeatLayerMapChromeStack] in [map].
  final SeatLayerMapChromeLatch latch;

  /// What fills the room the cart leaves.
  final Widget map;

  /// The cart, if there is one.
  final Widget? sheet;

  /// What stands over the map and the cart.
  final Widget? over;

  /// What is said over the map, and over [over].
  final Widget? notices;

  @override
  Iterable<PickerMapPart> get slots => PickerMapPart.values;

  @override
  Widget? childForSlot(PickerMapPart slot) => switch (slot) {
        PickerMapPart.map => map,
        PickerMapPart.sheet => sheet,
        PickerMapPart.over => over,
        PickerMapPart.notices => notices,
      };

  @override
  SlottedContainerRenderObjectMixin<PickerMapPart, RenderBox>
      createRenderObject(BuildContext context) => _RenderMapOverSheet(latch);

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    covariant _RenderMapOverSheet renderObject,
  ) =>
      renderObject.latch = latch;
}

class _RenderMapOverSheet extends RenderBox
    with SlottedContainerRenderObjectMixin<PickerMapPart, RenderBox> {
  _RenderMapOverSheet(this.latch);

  SeatLayerMapChromeLatch latch;

  /// In the order in which they are painted: what covers another part comes
  /// after it for a screen reader too.
  @override
  Iterable<RenderBox> get children => <RenderBox>[
        for (final part in PickerMapPart.values)
          if (childForSlot(part) case final child?) child,
      ];

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final sheet = childForSlot(PickerMapPart.sheet)
      ?..layout(
        BoxConstraints(
          minWidth: size.width,
          maxWidth: size.width,
          maxHeight: size.height,
        ),
        parentUsesSize: true,
      );
    final map = Size(size.width, size.height - (sheet?.size.height ?? 0));
    if (sheet != null) {
      (sheet.parentData! as BoxParentData).offset = Offset(0, map.height);
    }
    childForSlot(PickerMapPart.map)!.layout(BoxConstraints.tight(map));
    childForSlot(PickerMapPart.over)?.layout(BoxConstraints.tight(size));
    childForSlot(PickerMapPart.notices)?.layout(BoxConstraints.tight(map));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + _offsetOf(child));
    }
  }

  bool _hit(PickerMapPart part, BoxHitTestResult result, Offset position) {
    final child = childForSlot(part);
    return child != null &&
        result.addWithPaintOffset(
          offset: _offsetOf(child),
          position: position,
          hitTest: (result, at) => child.hitTest(result, position: at),
        );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_hit(PickerMapPart.notices, result, position) ||
        _hit(PickerMapPart.over, result, position)) {
      // The map hears of the touch too, and that it is not the map's: a
      // platform view that is told nothing takes it (see
      // seat_layer_map_chrome.dart).
      latch.covered = true;
      _hit(PickerMapPart.map, result, position);
      latch.covered = false;
      return true;
    }
    return _hit(PickerMapPart.sheet, result, position) ||
        _hit(PickerMapPart.map, result, position);
  }
}
