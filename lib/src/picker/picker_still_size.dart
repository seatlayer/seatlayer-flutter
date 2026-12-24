/// The picker behind its own form, which the keyboard must not move.
/// Not exported.
library;

import 'dart:async';

import 'package:flutter/material.dart';

/// How long the keyboard may take to leave after the form has gone.
const Duration _keyboardLeaves = Duration(milliseconds: 700);

/// Keeps [child] at its size while [still], however much the keyboard takes.
///
/// A host's `Scaffold` gives its body the room above the keyboard. The map
/// would fit itself to that strip and back again behind the form, and the
/// buyer would find another picture than the one they left.
class PickerStillSize extends StatefulWidget {
  /// Holds [child] while [still].
  const PickerStillSize({super.key, required this.still, required this.child});

  /// Whether the form is up.
  final bool still;

  /// The whole picker.
  final Widget child;

  @override
  State<PickerStillSize> createState() => _PickerStillSizeState();
}

class _PickerStillSizeState extends State<PickerStillSize> {
  Size? _size;
  EdgeInsets _padding = EdgeInsets.zero;
  EdgeInsets _insets = EdgeInsets.zero;

  /// Whether the keyboard may still be on its way out.
  Timer? _leaving;

  bool get _held => widget.still || _leaving != null;

  @override
  void didUpdateWidget(covariant PickerStillSize oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.still && !widget.still) {
      _leaving?.cancel();
      _leaving = Timer(_keyboardLeaves, () {
        if (mounted) setState(() => _leaving = null);
      });
    }
  }

  @override
  void dispose() {
    _leaving?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.biggest;
        final before = _size;
        // Turned on its side, or grown: a size of its own, not the keyboard's.
        final held = _held &&
            before != null &&
            room.width == before.width &&
            room.height <= before.height;
        if (!held) {
          _size = room;
          _padding = media.padding;
          _insets = media.viewInsets;
        }
        if (!room.isFinite) return widget.child;
        final size = _size!;
        return OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: size.width,
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
          child: MediaQuery(
            data: held
                ? media.copyWith(padding: _padding, viewInsets: _insets)
                : media,
            child: widget.child,
          ),
        );
      },
    );
  }
}
