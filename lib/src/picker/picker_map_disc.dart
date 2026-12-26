/// The plate every control that floats on the map is drawn on: the round map
/// buttons, the Map / 3D track and the level button. Not exported.
library;

import 'package:flutter/material.dart';

import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_tap_area.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';

/// The ground, the edge and the shadow of a control that floats on the map.
///
/// White on a light map and a raised dark plate on a dark one, lifted by a soft
/// shadow, with an edge that is hardly there. A buyer who asked the platform
/// for more contrast gets the edge in the ink.
///
/// [active] tints the plate with the accent. A plate that is not [lifted] has
/// no shadow: it is not a thing to press.
ShapeDecoration pickerMapPlate(
  BuildContext context,
  SeatLayerResolvedPickerTheme theme, {
  bool active = false,
  bool lifted = true,
}) {
  final light = theme.brightness == Brightness.light;
  final ground =
      light ? SeatLayerLightTokens.chrome : SeatLayerDarkTokens.chrome;
  final edge = MediaQuery.highContrastOf(context)
      ? theme.text
      : active
          ? pickerAlpha(theme.accent, .52)
          : light
              ? SeatLayerLightTokens.chromeLine
              : SeatLayerDarkTokens.chromeLine;
  final shadow = light
      ? SeatLayerLightTokens.chromeShadow
      : SeatLayerDarkTokens.chromeShadow;
  return ShapeDecoration(
    color: active
        ? Color.alphaBlend(pickerAlpha(theme.accent, .13), ground)
        : ground,
    shape: StadiumBorder(side: BorderSide(color: edge)),
    shadows: <BoxShadow>[
      if (lifted) ...<BoxShadow>[
        // Close to the plate, so that its edge reads on a map of its own
        // colour, then the soft one that lifts it.
        BoxShadow(
          color: pickerAlpha(shadow, shadow.a * .5),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: shadow,
          blurRadius: SeatLayerSizeTokens.mapControlShadowBlur,
          offset: const Offset(0, SeatLayerSizeTokens.mapControlShadowDrop),
        ),
      ],
    ],
  );
}

/// One round button on the map.
///
/// It dims where it has nothing to do and keeps its place: a button that comes
/// and goes moves the others under the thumb.
class PickerMapDisc extends StatelessWidget {
  /// Draws [icon] on a plate [size] across.
  const PickerMapDisc({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    this.active = false,
    this.badge = 0,
  });

  /// What the button shows.
  final Widget icon;

  /// Its name, for a pointer and for a screen reader.
  final String tooltip;

  /// Null dims the button.
  final VoidCallback? onPressed;

  /// How wide the plate is.
  final double size;

  /// Whether what the button turns on is on.
  final bool active;

  /// A number on the glyph; 0 draws none.
  final int badge;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final enabled = onPressed != null;
    final plate =
        pickerMapPlate(context, theme, active: active, lifted: enabled);
    return PickerTapArea(
      enabled: enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : SeatLayerOpacityTokens.mapControlDisabled,
        duration: SeatLayerPickerMotion.of(context, SeatLayerPickerMotion.pop),
        curve: SeatLayerPickerMotion.easeEnter,
        child: AnimatedContainer(
          duration:
              SeatLayerPickerMotion.of(context, SeatLayerPickerMotion.pop),
          curve: SeatLayerPickerMotion.easeEnter,
          width: size,
          height: size,
          decoration: plate,
          child: Material(
            type: MaterialType.transparency,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: tooltip,
              visualDensity: VisualDensity.compact,
              constraints: BoxConstraints.tightFor(width: size, height: size),
              padding: EdgeInsets.zero,
              onPressed: onPressed,
              icon: Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: SeatLayerSizeTokens.mapControlIconSize,
                    // The accent, or the shade of it that can be seen there.
                    color: active
                        ? seatLayerAccentTextFor(
                            theme.accent,
                            plate.color!,
                            plate.color!,
                            theme.text,
                            floor: 3,
                          )
                        : theme.text,
                  ),
                  child: icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two sliders, one pushed each way: how the map is drawn.
///
/// It takes its size and its colour from the [IconTheme], like an [Icon].
class PickerOptionsIcon extends StatelessWidget {
  /// Draws the mark.
  const PickerOptionsIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(theme.size ?? _grid),
        painter: _OptionsPainter(theme.color ?? const Color(0xff000000)),
      ),
    );
  }

  /// The square that the mark is drawn in; every number below is on it.
  static const double _grid = 24;
}

class _OptionsPainter extends CustomPainter {
  const _OptionsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    canvas.scale(size.shortestSide / PickerOptionsIcon._grid);
    for (final (y, knob) in const <(double, double)>[
      (7.2, 15.3),
      (16.8, 8.7)
    ]) {
      canvas
        ..drawLine(Offset(2.9, y), Offset(knob - 4, y), paint)
        ..drawCircle(Offset(knob, y), 2.6, paint)
        ..drawLine(Offset(knob + 4, y), Offset(21.1, y), paint);
    }
  }

  @override
  bool shouldRepaint(_OptionsPainter old) => old.color != color;
}
