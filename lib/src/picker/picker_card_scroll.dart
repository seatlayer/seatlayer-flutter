/// The part of a seat card that scrolls where the card is short of room.
/// Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A seat card's notes and ticket types: whole where they fit, else a list
/// that scrolls and fades out at its foot for as long as more follows.
///
/// Without the fade a list cut exactly between two rows looks complete.
class PickerCardScroll extends StatefulWidget {
  /// Scrolls [child] on a card of the colour [ground].
  const PickerCardScroll({
    super.key,
    required this.ground,
    required this.onOverflow,
    required this.child,
  });

  /// The card's own colour, which the foot fades into.
  final Color ground;

  /// Told whether [child] is taller than its room, each time that changes.
  final ValueChanged<bool> onOverflow;

  /// The notes and the ticket types.
  final Widget child;

  @override
  State<PickerCardScroll> createState() => _PickerCardScrollState();
}

class _PickerCardScrollState extends State<PickerCardScroll> {
  bool _overflows = false;
  bool _more = false;

  bool _measured(ScrollMetrics metrics) {
    if (!mounted || metrics.axis != Axis.vertical) return false;
    // Half a point is a rounding of the layout, not a hidden row.
    final overflows = metrics.maxScrollExtent > .5;
    final more = metrics.extentAfter > .5;
    if (overflows != _overflows) {
      _overflows = overflows;
      widget.onOverflow(overflows);
    }
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _measured(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _measured(note.metrics),
          child: CustomPaint(
            foregroundPainter: _more ? _Fade(widget.ground) : null,
            child: SingleChildScrollView(child: widget.child),
          ),
        ),
      );
}

/// [ground] laid over the foot of the list, clear at its top.
class _Fade extends CustomPainter {
  const _Fade(this.ground);

  final Color ground;

  /// How far up the foot the fade reaches, and the most of a very short list
  /// it may take, so that the words of its last row stay readable.
  static const double _height = 18;
  static const double _share = .3;

  @override
  void paint(Canvas canvas, Size size) {
    final height = math.min(_height, size.height * _share);
    final foot = Rect.fromLTWH(0, size.height - height, size.width, height);
    canvas.drawRect(
      foot,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[ground.withAlpha(0), ground],
        ).createShader(foot),
    );
  }

  @override
  bool shouldRepaint(_Fade oldDelegate) => oldDelegate.ground != ground;
}
