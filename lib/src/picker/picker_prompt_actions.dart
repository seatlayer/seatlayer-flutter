/// The two answers under a prompt or a form. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'seat_layer_picker_theme.dart';

/// The way out and the way on, side by side and thumb-sized.
class PickerPromptActions extends StatelessWidget {
  /// Answers named [dismissLabel] and [confirmLabel].
  const PickerPromptActions({
    super.key,
    required this.dismissLabel,
    required this.confirmLabel,
    required this.onDismiss,
    required this.onConfirm,
    this.busy = false,
  });

  /// The way out.
  final String dismissLabel;

  /// The way on.
  final String confirmLabel;

  /// Called for the way out.
  final VoidCallback onDismiss;

  /// Called for the way on; null while it cannot be taken.
  final VoidCallback? onConfirm;

  /// Whether the way on was taken and has no answer yet: it turns a ring
  /// beside its word and takes no second press.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    final label = TextStyle(
      fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
    );
    final dismiss = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: theme.mutedText,
        side: BorderSide(color: theme.divider),
        minimumSize: const Size(0, 48),
        shape: shape,
      ),
      onPressed: onDismiss,
      child: Text(dismissLabel, textAlign: TextAlign.center, style: label),
    );
    final confirm = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: theme.accent,
        foregroundColor: theme.onAccent,
        minimumSize: const Size(0, 48),
        shape: shape,
      ),
      onPressed: busy ? () {} : onConfirm,
      child: busy
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.onAccent,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    confirmLabel,
                    textAlign: TextAlign.center,
                    style: label,
                  ),
                ),
              ],
            )
          : Text(confirmLabel, textAlign: TextAlign.center, style: label),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 17),
      child: LayoutBuilder(
        builder: (context, box) {
          final half = (box.maxWidth - _gap) / 2 - _buttonPadding;
          if (_widestWord(context, label) > half) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                confirm,
                const SizedBox(height: _gap),
                dismiss,
              ],
            );
          }
          return Row(
            children: <Widget>[
              Expanded(child: dismiss),
              const SizedBox(width: _gap),
              Expanded(child: confirm),
            ],
          );
        },
      ),
    );
  }

  static const double _gap = 9;

  /// What a button keeps clear at its two sides.
  static const double _buttonPadding = 48;

  /// The widest word of the two labels. Two words may stand on two lines, but
  /// a word broken in the middle cannot be read.
  double _widestWord(BuildContext context, TextStyle label) {
    var widest = 0.0;
    for (final text in <String>[dismissLabel, confirmLabel]) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: Theme.of(context).textTheme.labelLarge?.merge(label) ?? label,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      widest = math.max(widest, painter.minIntrinsicWidth);
      painter.dispose();
    }
    return widest;
  }
}
