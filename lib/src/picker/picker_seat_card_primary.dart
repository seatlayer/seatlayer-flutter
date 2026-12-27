/// The seat card's one filled button, and what a press on it looks like. Not
/// exported.
library;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_seat_card_parts.dart';
import 'picker_styles.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';

/// What the tick takes beside the word: its own width, and the gap after it.
const double pickerPrimaryTickWidth = 16 + 7;

/// The card's answer.
///
/// It stands still until it is pressed. Then its own ink fills it from the
/// start under a tick that is being drawn, and the word turns to "Added": the
/// ticket is in the cart already, so this is a receipt and not a progress bar.
class PickerSeatCardPrimary extends StatefulWidget {
  /// The answer named [label].
  const PickerSeatCardPrimary({
    super.key,
    required this.label,
    required this.onPressed,
    this.added = false,
    this.quiet = false,
    this.style,
  });

  /// What the button says.
  final String label;

  /// Whether the press has been committed and the button is now a receipt.
  final bool added;

  /// Whether the button is drawn without the accent: taking a seat back is
  /// nothing the card recommends.
  final bool quiet;

  /// Answers the card; null while the picker is busy.
  final VoidCallback? onPressed;

  /// The host's own primary button, laid over the picker's.
  final ButtonStyle? style;

  @override
  State<PickerSeatCardPrimary> createState() => _PickerSeatCardPrimaryState();
}

class _PickerSeatCardPrimaryState extends State<PickerSeatCardPrimary>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: SeatLayerPickerMotion.pressSweep,
  );

  @override
  void didUpdateWidget(covariant PickerSeatCardPrimary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.added && !oldWidget.added) _press.forward();
    if (!widget.added && oldWidget.added) _press.value = 0;
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final disabled = widget.onPressed == null;
    final styledGround = seatLayerStyleRole(
      widget.style?.backgroundColor,
      disabled: disabled,
    );
    final styledInk =
        seatLayerStyleRole(widget.style?.foregroundColor, disabled: disabled);
    final ground = widget.quiet
        ? pickerQuietGround(theme)
        : styledGround ??
            (disabled
                ? Color.alphaBlend(
                    pickerAlpha(theme.mutedText, .16),
                    theme.surface,
                  )
                : theme.accent);
    final ink = widget.quiet
        ? pickerAlpha(theme.text, disabled ? .45 : 1)
        : styledInk ??
            (disabled ? pickerAlpha(theme.mutedText, .58) : theme.onAccent);
    return RepaintBoundary(
      // An ink well alone does not say that it is a button.
      child: Semantics(
        container: true,
        button: true,
        enabled: !disabled,
        child: Material(
          color: ground,
          shape: seatLayerStyleRole(widget.style?.shape) ??
              RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(SeatLayerRadiusTokens.confirmPrimary),
              ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _PressFill(
              ink: ink,
              press: _press,
              direction: Directionality.of(context),
            ),
            child: InkWell(
              onTap: widget.onPressed,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: theme.layout.confirmActionHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: PickerCardButtonPad.of(context),
                    vertical: 8,
                  ),
                  child: Center(
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.added)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 7),
                            child: SizedBox.square(
                              dimension: 16,
                              child: CustomPaint(
                                painter: _Tick(color: ink, drawn: _press),
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: ink).merge(
                              pickerCardButtonStyle(
                                context,
                                widget.style,
                                fontSize:
                                    SeatLayerSizeTokens.confirmPrimaryFontSize,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The press, filling the button with its own ink from the start.
class _PressFill extends CustomPainter {
  _PressFill({
    required this.ink,
    required this.press,
    required this.direction,
  }) : super(repaint: press);

  final Color ink;
  final Animation<double> press;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (press.value <= 0) return;
    final width = size.width * press.value;
    canvas.drawRect(
      Rect.fromLTWH(
        direction == TextDirection.ltr ? 0 : size.width - width,
        0,
        width,
        size.height,
      ),
      Paint()..color = pickerAlpha(ink, .20),
    );
  }

  @override
  bool shouldRepaint(_PressFill oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.press != press ||
      oldDelegate.direction != direction;
}

/// The tick beside "Added", drawn stroke by stroke with the press.
class _Tick extends CustomPainter {
  const _Tick({required this.color, required this.drawn})
      : super(repaint: drawn);

  final Color color;

  /// How much of the stroke is on the canvas, 0 to 1.
  final Animation<double> drawn;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawn.value <= 0) return;
    final scale = size.width / 24;
    final path = Path()
      ..moveTo(4 * scale, 12 * scale)
      ..lineTo(9 * scale, 17 * scale)
      ..lineTo(20 * scale, 6 * scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * drawn.value),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Tick oldDelegate) =>
      oldDelegate.color != color || oldDelegate.drawn != drawn;
}

/// The ticket itself, on its way from the card to the words of the cart.
///
/// A chip in the category's colour that says which seat it is, so that the
/// buyer can read what the summary has just counted. [onDone] is called when
/// it lands.
class PickerFlyingSeat extends StatefulWidget {
  /// Flies a chip that says [label] from [from] to [to].
  const PickerFlyingSeat({
    super.key,
    required this.from,
    required this.to,
    required this.color,
    required this.label,
    required this.fontFamily,
    this.curve = SeatLayerPickerMotion.spring,
    required this.onDone,
  });

  /// Where the chip leaves the card.
  final Offset from;

  /// Where it lands.
  final Offset to;

  /// The category's colour.
  final Color color;

  /// What it says.
  final String label;

  /// The picker's own font.
  final String? fontFamily;

  /// How it goes there. The spring takes it a tenth of its way past the end.
  final Curve curve;

  /// Called when the chip has landed.
  final VoidCallback onDone;

  @override
  State<PickerFlyingSeat> createState() => _PickerFlyingSeatState();
}

class _PickerFlyingSeatState extends State<PickerFlyingSeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SeatLayerPickerMotion.confirmFlight,
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, chip) {
          final raw = _controller.value;
          final position = Offset.lerp(
            widget.from,
            widget.to,
            widget.curve.transform(raw),
          )!;
          // It appears at just over half size, reaches full size a fifth of
          // the way along, and shrinks as it lands.
          final rising = raw < _flyRise;
          final along =
              rising ? raw / _flyRise : (raw - _flyRise) / (1 - _flyRise);
          return Positioned(
            left: position.dx,
            top: position.dy,
            child: IgnorePointer(
              child: FractionalTranslation(
                translation: const Offset(-.5, -.5),
                child: Opacity(
                  opacity: (rising ? along : 1 - .85 * along).clamp(0, 1),
                  child: Transform.scale(
                    scale: rising ? .6 + .4 * along : 1 - .45 * along,
                    child: chip,
                  ),
                ),
              ),
            ),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.pill),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  widget.label,
                  softWrap: false,
                  style: TextStyle(
                    // Read off a colour nobody chose for legibility.
                    color: widget.color.computeLuminance() > .5
                        ? const Color(0xFF111111)
                        : const Color(0xFFFFFFFF),
                    fontSize: 11,
                    height: 1,
                    fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
                    fontFamily: widget.fontFamily,
                    letterSpacing: 0,
                    // The overlay stands outside every Material, where the
                    // text around it is underlined as a warning.
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// When the chip reaches full size, as a fraction of its flight.
const double _flyRise = .22;
