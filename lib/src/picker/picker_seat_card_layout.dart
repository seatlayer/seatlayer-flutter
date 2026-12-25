/// How the seat card shares its height out between its parts. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// One part of the card.
enum PickerSeatCardPart {
  /// The view from the seat.
  view,

  /// What the card says.
  body,

  /// The button row.
  foot,

  /// The way out.
  close,
}

/// The view from the seat, what the card says, and its button, from top to
/// bottom, with the way out of the card over its top corner.
///
/// The button always has its height, and the words theirs as long as there is
/// room. The view gives way first, down to [viewMinHeight]; where the words
/// would still have to scroll, the card goes without it, and [onViewDropped]
/// is told so that its button can move beside the other one. Only then do the
/// words scroll.
class PickerSeatCardColumn
    extends SlottedMultiChildRenderObjectWidget<PickerSeatCardPart, RenderBox> {
  /// Lays the parts of a seat card out.
  const PickerSeatCardColumn({
    super.key,
    required this.body,
    required this.foot,
    required this.close,
    required this.closeInset,
    this.view,
    this.viewHeight = 0,
    this.viewMinHeight = 0,
    this.viewRoom = double.infinity,
    this.onViewDropped,
  });

  /// The view, or null for a card without one.
  final Widget? view;

  /// How tall the view is where the card has room for all of it.
  final double viewHeight;

  /// The least height the view is still worth showing at.
  final double viewMinHeight;

  /// The height past which a card with a view covers what it asks about.
  final double viewRoom;

  /// Told the room the card had when there was none for the view.
  final ValueChanged<double>? onViewDropped;

  /// What the card says. It scrolls where it is given less than its height.
  final Widget body;

  /// The button row.
  final Widget foot;

  /// The way out of the card.
  final Widget close;

  /// How far [close] stands from the top and the end of the card.
  final double closeInset;

  @override
  Iterable<PickerSeatCardPart> get slots => PickerSeatCardPart.values;

  @override
  Widget? childForSlot(PickerSeatCardPart slot) => switch (slot) {
        PickerSeatCardPart.view => view,
        PickerSeatCardPart.body => body,
        PickerSeatCardPart.foot => foot,
        PickerSeatCardPart.close => close,
      };

  @override
  SlottedContainerRenderObjectMixin<PickerSeatCardPart, RenderBox>
      createRenderObject(
    BuildContext context,
  ) =>
          _RenderCardColumn(
            viewHeight: viewHeight,
            viewMinHeight: viewMinHeight,
            viewRoom: viewRoom,
            closeInset: closeInset,
            direction: Directionality.of(context),
            onViewDropped: onViewDropped,
          );

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    covariant _RenderCardColumn renderObject,
  ) =>
      renderObject
        ..viewHeight = viewHeight
        ..viewMinHeight = viewMinHeight
        ..viewRoom = viewRoom
        ..closeInset = closeInset
        ..direction = Directionality.of(context)
        ..onViewDropped = onViewDropped;
}

class _RenderCardColumn extends RenderBox
    with SlottedContainerRenderObjectMixin<PickerSeatCardPart, RenderBox> {
  _RenderCardColumn({
    required double viewHeight,
    required double viewMinHeight,
    required double viewRoom,
    required double closeInset,
    required TextDirection direction,
    required this.onViewDropped,
  })  : _viewHeight = viewHeight,
        _viewMinHeight = viewMinHeight,
        _viewRoom = viewRoom,
        _closeInset = closeInset,
        _direction = direction;

  ValueChanged<double>? onViewDropped;

  double _viewHeight;
  set viewHeight(double value) {
    if (value == _viewHeight) return;
    _viewHeight = value;
    markNeedsLayout();
  }

  double _viewMinHeight;
  set viewMinHeight(double value) {
    if (value == _viewMinHeight) return;
    _viewMinHeight = value;
    markNeedsLayout();
  }

  double _viewRoom;
  set viewRoom(double value) {
    if (value == _viewRoom) return;
    _viewRoom = value;
    markNeedsLayout();
  }

  double _closeInset;
  set closeInset(double value) {
    if (value == _closeInset) return;
    _closeInset = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  /// Whether the view has no room in this layout and is not drawn.
  bool _viewHidden = false;

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  static void _place(RenderBox child, Offset offset) =>
      (child.parentData! as BoxParentData).offset = offset;

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final room = constraints.maxHeight;
    final across = BoxConstraints.tightFor(width: width);
    final foot = childForSlot(PickerSeatCardPart.foot)!
      ..layout(across, parentUsesSize: true);
    final body = childForSlot(PickerSeatCardPart.body)!
      // At its own height first: what is left over is the view's.
      ..layout(across, parentUsesSize: true);
    final words = body.size.height;
    final view = childForSlot(PickerSeatCardPart.view);
    final over = math.min(room, _viewRoom) - foot.size.height - words;
    _viewHidden = view == null || over < _viewMinHeight;
    final viewHeight = _viewHidden ? 0.0 : math.min(over, _viewHeight);
    if (view != null) {
      view.layout(
        BoxConstraints.tight(Size(width, math.max(viewHeight, _viewMinHeight))),
      );
      _place(view, Offset.zero);
      final dropped = onViewDropped;
      if (_viewHidden && dropped != null) {
        // The card is told after this frame: it is built differently without.
        WidgetsBinding.instance.addPostFrameCallback((_) => dropped(room));
      }
    }
    final left = math.max<double>(0, room - foot.size.height - viewHeight);
    if (words > left) {
      body.layout(across.copyWith(maxHeight: left), parentUsesSize: true);
    }
    _place(body, Offset(0, viewHeight));
    final footTop = viewHeight + body.size.height;
    _place(foot, Offset(0, footTop));
    final close = childForSlot(PickerSeatCardPart.close)!
      ..layout(const BoxConstraints(), parentUsesSize: true);
    _place(
      close,
      Offset(
        _direction == TextDirection.ltr
            ? width - _closeInset - close.size.width
            : _closeInset,
        _closeInset,
      ),
    );
    size = constraints.constrain(Size(width, footTop + foot.size.height));
  }

  Iterable<RenderBox> get _drawn => <RenderBox>[
        for (final part in PickerSeatCardPart.values)
          if (childForSlot(part) case final child?
              when part != PickerSeatCardPart.view || !_viewHidden)
            child,
      ];

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _drawn.forEach(visitor);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _drawn) {
      context.paintChild(child, offset + _offsetOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _drawn.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
