// The seat card's primary answer, and what happens after it is chosen.
//
// Split out of `picker_confirm_card.dart`. `Add seat` ends the card's answer
// row; the rest of this file is the moment after `Add seat` is
// pressed — the ring that draws the thumb to it, the finish that
// sweeps across the button, the tick it settles into, and the chip that flies
// from the card down to the cart.
part of 'picker_confirm_card.dart';

/// How wide the ring around the button is, and how deep its colour goes at the
/// top of a breath.
const double _inviteRing = 6;
const double _inviteRingInk = .35;

/// The card's recommended answer, and the small theatre around it.
///
/// Three things happen here, and each says something the still button cannot.
/// On arrival one highlight crosses it: this is the thing to press. While it
/// waits a ring around it breathes, slowly, for as long as it waits: the offer
/// is still open, and it is the buyer's own hesitation that keeps it open. On the
/// press its own ink fills from the left under a drawn check and the word
/// turns to "Added": the ticket is in the cart. Only the last of the three is
/// about the buyer's own action, and the ticket was counted before the sweep
/// started — this is a receipt, not a progress bar.
class PickerSeatCardPrimary extends StatefulWidget {
  /// The answer named [label].
  const PickerSeatCardPrimary({
    super.key,
    required this.label,
    required this.onPressed,
    this.added = false,
    this.invite = false,
    this.onInviteEnd,
    this.destructive = false,
    this.tick = true,
    this.style,
  });

  /// What the button says.
  final String label;

  /// Whether this press takes a seat back out of the cart.
  ///
  /// The same button, asking the opposite question: it carries the failure
  /// colour and a bin rather than the accent and a tick. A tick reads as
  /// "done, added", and a cross is the button beside it that closes the card.
  final bool destructive;

  /// Whether the button carries the tick: a press that adds nothing has none.
  final bool tick;

  /// Whether the press has been committed and the button is now a receipt.
  final bool added;

  /// Whether the arrival highlight and the breath play at all.
  final bool invite;

  /// The buyer has found this button, so the card can stop pointing at it.
  ///
  /// Reaching the button by keyboard is the same answer as putting a finger on
  /// the card: the invitation has done its job and must not keep moving under
  /// a focus ring the buyer is already reading.
  final VoidCallback? onInviteEnd;

  /// Answers the card; null while the picker is busy.
  final VoidCallback? onPressed;

  /// The host's own primary button, laid over the picker's.
  final ButtonStyle? style;

  @override
  State<PickerSeatCardPrimary> createState() => _PickerSeatCardPrimaryState();
}

class _PickerSeatCardPrimaryState extends State<PickerSeatCardPrimary>
    with TickerProviderStateMixin {
  /// The whole invitation on one clock: the wait, the highlight, the second
  /// wait, and the breaths.
  ///
  /// One controller rather than two and a pair of timers, so the invitation is
  /// something the scheduler knows about from the first frame — a delay held
  /// in a timer is a delay nothing can settle, wind forward or stop.
  late final AnimationController _invite = AnimationController(
    vsync: this,
    duration: _inviteSpan,
  );
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: SeatLayerPickerMotion.pressSweep,
  );

  /// Whether the invitation is still running.
  ///
  /// The breath has no end of its own — it stops because the buyer answered
  /// it — so the controller alone cannot say whether the button is inviting or
  /// merely parked at some value it was stopped on.
  bool _inviting = false;

  /// How many invitations this button has played.
  int _inviteRun = 0;

  @override
  void initState() {
    super.initState();
    if (widget.invite) _startInvite();
  }

  /// Play the wait, the highlight and the second wait once, then breathe.
  ///
  /// The breath loops over the tail of the same clock rather than on a second
  /// controller, so `_elapsed` keeps meaning the same thing after the first
  /// pass: past the highlight's window for good, and cycling through one
  /// breath's worth of the span.
  void _startInvite() {
    _inviting = true;
    // Which invitation this is. Cancelling a run completes its ticker future
    // too, so without a token a card restarting for a second seat would take
    // the first card's completion as its own and start breathing early.
    final run = ++_inviteRun;
    _invite.forward().whenCompleteOrCancel(() {
      if (!mounted || !_inviting || run != _inviteRun) return;
      _invite.repeat(
        min: _inviteBreatheDelayMs / _inviteSpan.inMilliseconds,
        max: 1,
        period: SeatLayerPickerMotion.inviteBreathe,
      );
    });
  }

  /// End the invitation, and end it at rest.
  ///
  /// Its clock goes back to the start, where neither the light nor the ring is
  /// drawn: a breath frozen half-way out is a ring that never leaves.
  void _stopInvite() {
    if (!_inviting) return;
    _inviting = false;
    _invite
      ..stop()
      ..value = 0;
  }

  @override
  void didUpdateWidget(covariant PickerSeatCardPrimary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.invite && oldWidget.invite) _stopInvite();
    // A card asking about a second seat is a second card: the buyer has not
    // answered this one yet, so it points at itself from the beginning again
    // rather than inheriting the last card's spent invitation.
    if (widget.invite && !oldWidget.invite) {
      _press.value = 0;
      _invite.value = 0;
      _startInvite();
    }
    if (widget.added && !oldWidget.added) {
      _stopInvite();
      _press.forward();
    }
  }

  @override
  void dispose() {
    _invite.dispose();
    _press.dispose();
    super.dispose();
  }

  /// How much of the arrival highlight has crossed the button.
  late final Animation<double> _light =
      _invite.drive(const Animatable<double>.fromCallback(_inviteLightAt));

  /// Where in the current breath the ring is: 0 at rest, 1 at the top.
  late final Animation<double> _breath =
      _invite.drive(const Animatable<double>.fromCallback(_inviteBreathAt));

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
    final ground = styledGround ??
        (disabled
            ? Color.alphaBlend(pickerAlpha(theme.mutedText, .16), theme.surface)
            : (widget.destructive ? theme.error : theme.accent));
    // [SeatLayerPickerThemeData.onAccent] is authored against the accent and
    // says nothing about the failure colour, so the destructive ink is read
    // off the ground it actually sits on.
    final ink = styledInk ??
        (disabled
            ? pickerAlpha(theme.mutedText, .58)
            : (widget.destructive ? _inkOnError(ground) : theme.onAccent));
    final shape = seatLayerStyleRole(widget.style?.shape) ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.button),
        );
    // Every frame of the light, the ring and the press is painted and nothing
    // more: the button is built once, and nothing around it is painted again.
    return RepaintBoundary(
      // An ink well alone does not say that it is a button.
      child: Semantics(
        container: true,
        button: true,
        enabled: !disabled,
        child: CustomPaint(
          // The ring is drawn outside the button's own box, so it has to live
          // on a painter above it rather than inside its Material.
          painter: PickerInviteRing(color: theme.accent, breath: _breath),
          child: Material(
            color: ground,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: CustomPaint(
                    painter: _AddSeatFinish(
                      ink: ink,
                      light: _light,
                      press: _press,
                    ),
                  ),
                ),
                InkWell(
                  onTap: widget.onPressed,
                  onFocusChange: (focused) {
                    if (focused) widget.onInviteEnd?.call();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The check is drawn rather than swapped in: it
                          // grows out of the press it is answering.
                          if (widget.destructive)
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                              color: ink,
                            )
                          else if (widget.tick)
                            SizedBox.square(
                              dimension: 16,
                              child: CustomPaint(
                                painter: _TickPainter(
                                  color: ink,
                                  drawn: widget.added
                                      ? _press
                                      : kAlwaysCompleteAnimation,
                                ),
                              ),
                            ),
                          if (widget.destructive || widget.tick)
                            const SizedBox(width: 7),
                          // Shrinks only when it must: `Remove seat` beside
                          // the 3D square and a 34% Cancel does not fit at
                          // full size on a 390 pt phone, and an answer the
                          // buyer cannot read ("Remove s…") is worse than
                          // one a point smaller.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(color: ink).merge(
                                  pickerCardActionStyle(
                                    context,
                                    widget.style,
                                    fontSize: SeatLayerSizeTokens
                                        .confirmPrimaryFontSize,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White where a small word in white can be read on the failure colour, else
/// the darker ink: the dark theme's failure colour is a pale red.
Color _inkOnError(Color ground) =>
    1.05 / (ground.computeLuminance() + .05) >= 4.5
        ? const Color(0xFFFFFFFF)
        : seatLayerHighestContrastInk(ground);

/// The invitation's clock: the wait before the breathing, then one breath.
///
/// The breath loops over the last [SeatLayerPickerMotion.inviteBreathe] of it
/// for as long as the card is unanswered, so this is the span of the first
/// pass rather than of the whole invitation — the invitation has no length,
/// only an end, and the buyer decides when.
final Duration _inviteSpan = SeatLayerPickerMotion.inviteBreatheDelay +
    SeatLayerPickerMotion.inviteBreathe;

/// The curve each half of a breath travels, matching the web's
/// `--slm-mo-inout` `cubic-bezier(.4,0,.6,1)`.
const Curve _inviteEase = Cubic(.4, 0, .6, 1);

final double _inviteDelayMs =
    SeatLayerPickerMotion.inviteDelay.inMilliseconds.toDouble();
final double _inviteSweepMs =
    SeatLayerPickerMotion.inviteSweep.inMilliseconds.toDouble();
final double _inviteBreatheDelayMs =
    SeatLayerPickerMotion.inviteBreatheDelay.inMilliseconds.toDouble();
final double _inviteBreatheMs =
    SeatLayerPickerMotion.inviteBreathe.inMilliseconds.toDouble();

/// How much of the light has crossed the button at [t] of the whole invitation.
double _inviteLightAt(double t) {
  final since = t * _inviteSpan.inMilliseconds - _inviteDelayMs;
  return SeatLayerPickerMotion.easeEnter
      .transform((since / _inviteSweepMs).clamp(0.0, 1.0).toDouble());
}

/// How deep the ring stands at [t] of the whole invitation.
///
/// Zero before the breathing starts. In between it is the web's own two-keyframe
/// breath: up to the top by the halfway mark and back down again, each half
/// eased in and out rather than one cosine across the whole cycle — a cosine is
/// symmetric but not the same curve, and the peak is where the eye reads the
/// amplitude.
double _inviteBreathAt(double t) {
  final since = t * _inviteSpan.inMilliseconds - _inviteBreatheDelayMs;
  if (since <= 0) return 0;
  final phase = (since / _inviteBreatheMs).clamp(0.0, 1.0).toDouble();
  return phase < .5
      ? _inviteEase.transform(phase * 2)
      : 1 - _inviteEase.transform((phase - .5) * 2);
}

/// The breathing ring around the button. It keeps its size and fades in and
/// out, so the button inside it stands still.
class PickerInviteRing extends CustomPainter {
  /// A ring in [color], as deep as [breath] says.
  const PickerInviteRing({required this.color, required this.breath})
      : super(repaint: breath);

  /// The button's own colour.
  final Color color;

  /// 0 at rest, 1 at the top of a breath.
  final Animation<double> breath;

  @override
  void paint(Canvas canvas, Size size) {
    if (breath.value <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(_inviteRing / 2),
        const Radius.circular(SeatLayerRadiusTokens.button + _inviteRing / 2),
      ),
      Paint()
        ..color = pickerAlpha(color, _inviteRingInk * breath.value)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _inviteRing,
    );
  }

  @override
  bool shouldRepaint(PickerInviteRing oldDelegate) =>
      oldDelegate.color != color || oldDelegate.breath != breath;
}

/// Everything painted over `Add seat`: the arrival highlight, and the press
/// filling the button with its own ink from the left.
class _AddSeatFinish extends CustomPainter {
  _AddSeatFinish({
    required this.ink,
    required this.light,
    required this.press,
  }) : super(repaint: Listenable.merge(<Listenable>[light, press]));

  final Color ink;
  final Animation<double> light;
  final Animation<double> press;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (press.value > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width * press.value, size.height),
        Paint()..color = pickerAlpha(ink, .20),
      );
    }
    if (light.value > 0 && light.value < 1) {
      // A band two button-widths wide crossing from wholly left to wholly
      // right, so the highlight enters and leaves rather than fading in place.
      final centre = (light.value * 4) - 2;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment(centre - 1, 0),
            end: Alignment(centre + 1, 0),
            stops: const <double>[0, .32, .68, 1],
            colors: <Color>[
              pickerAlpha(ink, 0),
              pickerAlpha(ink, .24),
              pickerAlpha(ink, .24),
              pickerAlpha(ink, 0),
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_AddSeatFinish oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.light != light ||
      oldDelegate.press != press;
}

/// The tick on `Add seat`, drawn stroke-first so the press can draw it again.
class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.color,
    required this.drawn,
  }) : super(repaint: drawn);

  final Color color;

  /// How much of the stroke is on the canvas, 0 to 1.
  final Animation<double> drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final drawn = this.drawn.value;
    if (drawn <= 0) return;
    final scale = size.width / 24;
    final path = Path()
      ..moveTo(20 * scale, 6 * scale)
      ..lineTo(9 * scale, 17 * scale)
      ..lineTo(4 * scale, 12 * scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (drawn >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * drawn), paint);
    }
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.drawn != drawn;
}

/// The ticket itself, travelling from the card to the collapsed cart.
///
/// A labelled chip in the category's colour rather than a dot: what left the
/// card is a specific seat, and the buyer should be able to read which one on
/// its way to the summary that has already counted it.
class _FlyingSeat extends StatefulWidget {
  const _FlyingSeat({
    required this.from,
    required this.to,
    required this.color,
    required this.label,
    required this.fontFamily,
    required this.onDone,
  });

  final Offset from;
  final Offset to;
  final Color color;
  final String label;
  final String? fontFamily;
  final VoidCallback onDone;

  @override
  State<_FlyingSeat> createState() => _FlyingSeatState();
}

class _FlyingSeatState extends State<_FlyingSeat>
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
        builder: (context, _) {
          final raw = _controller.value;
          final t = SeatLayerPickerMotion.spring.transform(raw);
          final position = Offset.lerp(widget.from, widget.to, t)!;
          // It appears at just over half size, reaches full size a fifth of
          // the way along, and shrinks as it lands.
          final scale = raw < _flyRise
              ? .6 + (.4 * (raw / _flyRise))
              : 1 - (.45 * ((raw - _flyRise) / (1 - _flyRise)));
          final opacity = raw < _flyRise
              ? raw / _flyRise
              : 1 - (.85 * ((raw - _flyRise) / (1 - _flyRise)));
          return Positioned(
            left: position.dx,
            top: position.dy,
            child: IgnorePointer(
              child: FractionalTranslation(
                translation: const Offset(-.5, -.5),
                child: Opacity(
                  opacity: opacity.clamp(0, 1),
                  child: Transform.scale(
                    scale: scale,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.color,
                        borderRadius: BorderRadius.circular(
                          SeatLayerRadiusTokens.pill,
                        ),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              widget.label,
                              softWrap: false,
                              style: TextStyle(
                                color: _flyingInk(widget.color),
                                fontSize: 11,
                                height: 1,
                                fontWeight: seatLayerBoldWeight(
                                    context, FontWeight.w700),
                                fontFamily: widget.fontFamily,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// When the chip reaches full size, as a fraction of its flight.
const double _flyRise = .22;

/// Ink that reads on a category colour nobody chose for legibility.
Color _flyingInk(Color fill) => fill.computeLuminance() > .5
    ? const Color(0xFF111111)
    : const Color(0xFFFFFFFF);
