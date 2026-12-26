import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import 'picker_builders.dart';
import 'picker_internal.dart';
import 'picker_connection.dart';
import 'picker_motion.dart';
import 'picker_sales_closed.dart';
import 'picker_styles.dart';
import 'picker_strings.dart';
import 'seat_layer_picker_scope.dart';
import 'picker_tokens.g.dart';
import 'picker_waiting_line.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';
import 'picker_tap_area.dart';

/// Whose event this is, how long the seats are held, and the way out.
///
/// The hold pill lives here and nowhere else. A countdown inside the cart sheet
/// is invisible while the sheet is at peek, which is where a buyer spends most
/// of the flow, and two countdowns on one screen is one too many.
class SeatLayerPickerHeader extends StatelessWidget {
  /// Creates the picker header.
  const SeatLayerPickerHeader({
    super.key,
    this.onClose,
    this.showEventDetails = true,
    this.compact = false,
    this.showHoldPill = true,
    this.style,
  });

  /// Called when the buyer dismisses the picker; omit to hide the control.
  final VoidCallback? onClose;

  /// Whether to name the event and its venue.
  final bool showEventDetails;

  /// Whether to render the phone's 38-point line.
  final bool compact;

  /// Whether to show the hold countdown while seats are held.
  final bool showHoldPill;

  /// Overrides [SeatLayerPickerStyles.headerStyle] for this header.
  final SeatLayerSurfaceStyle? style;

  @override
  Widget build(BuildContext context) {
    final state = SeatLayerPickerScope.stateOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final event = state.event;
    // The runtime's own name wins the moment it arrives; until then the host's
    // is a better placeholder than a generic instruction, because it is the
    // name the buyer just tapped and the header never has to change its mind.
    final placeholder = options.eventName;
    final runtimeName = event?.name;
    final name = runtimeName != null && runtimeName.isNotEmpty
        ? runtimeName
        : (placeholder != null && placeholder.isNotEmpty
            ? placeholder
            : strings.chooseSeats);
    // When, then where. The date is drawn only from the label the runtime
    // writes in the event's own time zone: `startsAt` is an instant, and
    // formatting it here would print the device's hour, which for a buyer
    // abroad is a wrong time — worse than no time at all.
    final details = <String>[
      for (final part in <String?>[event?.startsAtLabel, event?.venue])
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ];
    return SeatLayerHeaderBar(
      theme: seatLayerPickerThemeOf(context),
      strings: strings,
      logoUrl: state.branding?.logoUrl,
      markName: state.branding?.brandName ?? event?.name,
      title: showEventDetails && !options.hideEventDetails ? name : null,
      details: details.isEmpty ? null : details.join(' · '),
      // Sales that have ended are a fact about the event, so they are stated
      // beside its name — and never in the accent, which in this header means
      // "your seats".
      notice: state.saysSalesClosed
          ? SeatLayerPickerSalesClosedPill(compact: compact)
          : null,
      // The turn of a waiting line has the hold's own pill, until a hold takes
      // it: never two clocks.
      clock: showHoldPill && (state.hold != null || state.lineTurn != null)
          ? pickerSlot(
              context,
              (builders) => builders.holdCountdown,
              SeatLayerPickerHoldCountdown(compact: compact),
            )
          : null,
      onClose: onClose,
      compact: compact,
      style: style,
    );
  }
}

/// The header's layout, fed what to show rather than reading it: the event
/// picker and the Season page draw the same bar from their own state.
@internal
class SeatLayerHeaderBar extends StatelessWidget {
  /// Creates the bar.
  const SeatLayerHeaderBar({
    super.key,
    required this.theme,
    required this.strings,
    this.logoUrl,
    this.markName,
    this.title,
    this.details,
    this.notice,
    this.clock,
    this.onClose,
    this.compact = false,
    this.style,
  });

  final SeatLayerResolvedPickerTheme theme;
  final SeatLayerPickerStrings strings;

  /// The organizer's logo; [SeatLayerResolvedPickerTheme.logo] wins over it.
  final String? logoUrl;

  /// The name the mark takes its letter from when there is no logo.
  final String? markName;

  /// The name on the bar, or null to leave the space empty.
  final String? title;

  /// When and where, under the name; never on a phone.
  final String? details;

  /// A fact stated beside the name.
  final Widget? notice;

  /// The hold clock.
  final Widget? clock;

  final VoidCallback? onClose;
  final bool compact;
  final SeatLayerSurfaceStyle? style;

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? theme.layout.headerLogoSize : 36.0;

    final headerStyle =
        (theme.styles.headerStyle ?? const SeatLayerSurfaceStyle())
            .merge(style);
    // The phone header is a 38-point line with 6 points of air above and
    // below its tallest piece — a minimum, not a fixed height, so a buyer who
    // has scaled their text up gets a taller header rather than a clipped one.
    final gap = SizedBox(width: compact ? 8 : 12);
    // The event's name keeps at least the half that the notice leaves.
    Widget line(double noticeRoom) => Row(
          children: [
            _air(
              compact,
              _PickerBrandMark(
                theme: theme,
                logoUrl: logoUrl,
                markName: markName,
                size: logoSize,
              ),
            ),
            gap,
            Expanded(
              child: _air(
                compact,
                title != null
                    // The event's name is the screen's heading, a node of
                    // its own: merged with the close button it read as
                    // part of that button.
                    ? Semantics(
                        container: true,
                        header: true,
                        child: _HeaderTitle(
                          theme: theme,
                          name: title!,
                          details: details,
                          compact: compact,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            if (notice != null) ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: noticeRoom),
                child: _air(compact, notice!),
              ),
              gap,
            ],
            // The one clock in the picker: it
            // stands here for as long as the hold does, and the Continue
            // pill below stays a button. It used to step aside while the
            // collapsed cart's pill carried the clock, the web's
            // data-peek-clock rule; a clock inside the button read as
            // clutter on the phone.
            if (clock != null) ...[
              _air(compact, clock!),
              gap,
            ],
            if (onClose != null)
              compact
                  ? _CloseRing(
                      theme: theme,
                      onClose: onClose!,
                      tooltip: strings.close,
                    )
                  : IconButton(
                      tooltip: strings.close,
                      onPressed: onClose,
                      color: theme.text,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 40,
                        height: 40,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close_rounded, size: 24),
                    ),
          ],
        );
    return Material(
      // The header sits on the picker's ground, as the web's does; the rail
      // under it is the first surface.
      color: headerStyle.color ?? theme.background,
      elevation: headerStyle.elevation ?? 0,
      shape: headerStyle.shape,
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: compact ? theme.layout.headerHeight : 0,
          ),
          child: Padding(
            // No trailing pad on a phone: the close button carries its own, so
            // its ring ends ten points from the edge while the target it
            // answers to runs all the way out to the corner.
            padding: compact
                ? const EdgeInsetsDirectional.only(start: 12)
                : const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
            child: notice == null
                ? line(0)
                : LayoutBuilder(
                    builder: (context, room) => line(room.maxWidth / 2),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Six points of air above and below a header piece, on a phone.
///
/// The close button's touch target is the whole height of the line, so the
/// row itself carries no vertical padding; everything beside it takes its own.
Widget _air(bool compact, Widget child) => compact
    ? Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: child,
      )
    : child;

/// The way out: a 26-point ring, inside a target that reaches the corner.
///
/// The web draws the same ring and hangs a 44-point pseudo-element off it,
/// which can overflow its 38-point row; a Flutter hit box cannot leave its
/// parent, so the target is the whole height of the header line and wide
/// enough to reach the screen edge while the ring stays ten points clear of
/// it, and [PickerTapArea] lets the picker's root give it the rest of the 44.
class _CloseRing extends StatelessWidget {
  const _CloseRing({
    required this.theme,
    required this.onClose,
    required this.tooltip,
  });

  final SeatLayerResolvedPickerTheme theme;
  final VoidCallback onClose;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    const ring = SeatLayerSizeTokens.headerCloseSize;
    // The target is the line, so it has to be the line the header was told to
    // draw rather than the default the tokens ship.
    return PickerTapArea(
      child: Semantics(
        container: true,
        button: true,
        label: tooltip,
        child: Tooltip(
          message: tooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: SizedBox(
              width: ring + 20,
              height: theme.layout.headerHeight,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.divider),
                  ),
                  child: SizedBox.square(
                    dimension: ring,
                    child: Icon(
                      Icons.close_rounded,
                      size: 12,
                      color: theme.mutedText,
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

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({
    required this.theme,
    required this.name,
    required this.details,
    required this.compact,
  });

  final SeatLayerResolvedPickerTheme theme;
  final String name;
  final String? details;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      // One line. A phone header that stacks a name over a venue spends the
      // height the map needs on words the buyer already chose their way past.
      return Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: theme.text,
          fontSize: SeatLayerSizeTokens.headerNameFontSize,
          fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
          height: 1.2,
          fontFamily: theme.fontFamily,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: theme.text,
            fontSize: 16,
            fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
            fontFamily: theme.fontFamily,
          ),
        ),
        if (details != null)
          Text(
            details!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.mutedText,
              fontSize: 12,
              fontFamily: theme.fontFamily,
            ),
          ),
      ],
    );
  }
}

class _PickerBrandMark extends StatelessWidget {
  const _PickerBrandMark({
    required this.theme,
    required this.logoUrl,
    required this.markName,
    required this.size,
  });

  final SeatLayerResolvedPickerTheme theme;
  final String? logoUrl;
  final String? markName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final provider = theme.logo;
    final url = logoUrl;
    if (provider != null || url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Image(
          image: provider ?? NetworkImage(url!),
          width: size,
          height: size,
          // A logo is a mark, not a picture: `cover` is what the web uses, so
          // a wordmark fills the square instead of shrinking inside it.
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(context),
        ),
      );
    }
    return _fallback(context);
  }

  double get _radius => size < 30 ? SeatLayerRadiusTokens.headerLogo : 10;

  /// The organizer's initial, or the seat glyph when nothing is named.
  ///
  /// A letter is the mark the web falls back to, and it is the one thing on
  /// the header that says whose event this is when no logo was uploaded.
  Widget _fallback(BuildContext context) {
    final named = markName;
    final letter = named == null || named.trim().isEmpty
        ? null
        : String.fromCharCode(named.trim().runes.first).toUpperCase();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.accent,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: letter == null
              ? Icon(
                  Icons.event_seat_rounded,
                  size: size * .56,
                  color: theme.onAccent,
                )
              : Text(
                  letter,
                  // Drawn to the square, like the seat glyph beside it: a
                  // letter that grew with the text size ran out of the square.
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: theme.onAccent,
                    fontSize: size * .5,
                    fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                    fontFamily: theme.fontFamily,
                  ),
                ),
        ),
      ),
    );
  }
}

/// The instant every hold-derived surface reads its clock from.
///
/// One clock for the pill, the extend prompt and anything else counting the
/// same hold down: two clocks read a fraction of a second apart show the buyer
/// two different numbers for one fact. Pinned by `flutter_test_config` so a
/// golden of a countdown is the same picture every run.
DateTime seatLayerPickerNow() => SeatLayerPickerHoldCountdown.debugClock();

/// How long the buyer's seats stay held, counting down once a second.
///
/// On an event with a waiting line it also counts the buyer's turn down, with
/// the page's words before the clock, until seats are held.
///
/// Renders nothing until there is a hold or a turn, so it can be placed
/// unconditionally.
class SeatLayerPickerHoldCountdown extends StatelessWidget {
  /// Creates the hold countdown pill.
  const SeatLayerPickerHoldCountdown({super.key, this.compact = false});

  /// Whether to render the phone's smaller pill.
  final bool compact;

  /// Below this much time left the pill stops being a fact and starts being a
  /// warning: it fills with the accent and its dot breathes.
  static const Duration expiring = Duration(minutes: 1);

  /// The wall clock this pill counts down against.
  ///
  /// A golden of the header is a picture of a running countdown, so the real
  /// clock would make it a different picture every second. `flutter_test_config`
  /// pins this to a fixed instant for the whole test run; nothing in the
  /// shipped SDK ever reassigns it.
  @visibleForTesting
  static DateTime Function() debugClock = DateTime.now;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final state = controller.state;
    if (state.hold == null) {
      return ValueListenableBuilder<SeatLayerWaitingLine?>(
        valueListenable: controller.waitingLine,
        builder: (context, _, __) {
          final turn = controller.state.lineTurn;
          if (turn == null) return const SizedBox.shrink();
          return SeatLayerHoldClock(
            expiresAt: turn.endDate,
            theme: seatLayerPickerThemeOf(context),
            strings: SeatLayerPickerScope.stringsOf(context),
            compact: compact,
            words: turn.words,
          );
        },
      );
    }
    return ValueListenableBuilder<SeatLayerConnectionShown>(
      valueListenable: controller.connectionShown,
      builder: (context, shown, _) => SeatLayerHoldClock(
        expiresAt: state.hold!.expiryDate,
        theme: seatLayerPickerThemeOf(context),
        strings: SeatLayerPickerScope.stringsOf(context),
        compact: compact,
        // Until the line is back, a clock at 0:00 is not an answer.
        awaitingServer: shown == SeatLayerConnectionShown.offline ||
            shown == SeatLayerConnectionShown.updating,
      ),
    );
  }
}

/// How much of the screen's width the words before the clock may take.
const double _wordsShare = .4;

/// The hold pill itself, counting [expiresAt] down: the event picker's and
/// the Season page's.
@internal
class SeatLayerHoldClock extends StatefulWidget {
  /// Creates the pill.
  const SeatLayerHoldClock({
    super.key,
    required this.expiresAt,
    required this.theme,
    required this.strings,
    this.compact = false,
    this.awaitingServer = false,
    this.words,
  });

  /// What stands before the clock when it is not a hold it counts down: the
  /// page's words for the buyer's turn in a waiting line.
  final String? words;

  /// When the hold runs out; null reads as run out.
  final DateTime? expiresAt;
  final SeatLayerResolvedPickerTheme theme;
  final SeatLayerPickerStrings strings;
  final bool compact;

  /// Whether the server cannot be asked right now. A clock that reaches
  /// 0:00 then stays at 0:00 in grey: the hold's end is the server's to say.
  final bool awaitingServer;

  @override
  State<SeatLayerHoldClock> createState() => _SeatLayerHoldClockState();
}

class _SeatLayerHoldClockState extends State<SeatLayerHoldClock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration get _remaining {
    final expiry = widget.expiresAt;
    if (expiry == null) return Duration.zero;
    final remaining = expiry.difference(seatLayerPickerNow());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final strings = widget.strings;
    final remaining = _remaining;
    final minutes =
        remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds =
        remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    final stalled = widget.awaitingServer && remaining == Duration.zero;
    final expiring =
        !stalled && remaining <= SeatLayerPickerHoldCountdown.expiring;
    // Two states, one pill: a tinted plate while there is time, and the whole
    // accent once there is not. A countdown that only changes its number is a
    // countdown a buyer reads once and then stops looking at.
    final ink = stalled
        ? theme.mutedText
        : expiring
            ? theme.onAccent
            : seatLayerAccentText(theme);
    final compact = widget.compact;
    // What the pill SAYS, as opposed to what it draws. `m:ss` read aloud is
    // either a time of day or two bare numbers, and a live region fed the
    // running clock would speak once a second for a quarter of an hour. The
    // spoken form is therefore throttled to the beats that matter: each
    // minute mark while there is time, then every second of the last one,
    // where a buyer is owed the count. Unchanged text is not re-announced, so
    // the throttle IS the announcement policy.
    final left = expiring
        ? strings.holdSecondsLeft(remaining.inSeconds)
        : strings.holdMinutesLeft(((remaining.inSeconds + 59) ~/ 60));
    final words = widget.words;
    return Semantics(
      liveRegion: true,
      container: true,
      label: words == null ? left : '$words, $left',
      child: ExcludeSemantics(
        child: _pill(theme, ink, expiring, stalled, compact, minutes, seconds),
      ),
    );
  }

  Widget _pill(
    SeatLayerResolvedPickerTheme theme,
    Color ink,
    bool expiring,
    bool stalled,
    bool compact,
    String minutes,
    String seconds,
  ) {
    final strings = widget.strings;
    final words = widget.words;
    final style = TextStyle(
      color: ink,
      fontSize: compact ? 11 : 12,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
      fontFamily: theme.fontFamily,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: stalled
            ? Color.alphaBlend(pickerAlpha(theme.mutedText, .14), theme.surface)
            : expiring
                ? theme.accent
                : Color.alphaBlend(
                    pickerAlpha(theme.accent, .14), theme.surface),
        borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.pill),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 9 : 12,
          vertical: compact ? 4 : 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HoldDot(color: ink, pulsing: expiring),
            SizedBox(width: compact ? 5 : 6),
            if (words != null) ...<Widget>[
              // The page's words can be long in some languages. They give way
              // before the clock does, and before they push the row apart.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * _wordsShare,
                ),
                child: Text(
                  words,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Text(strings.heldFor('$minutes:$seconds'), style: style),
          ],
        ),
      ),
    );
  }
}

/// The accent, darkened toward the text colour until it can be read as text.
///
/// A brand accent is chosen to be seen as a filled button, not to be legible
/// as 11 pt type on a pale plate. This walks it toward the picker's own ink
/// until the pair clears the 4.5:1 contrast a small label needs, and stops as
/// soon as it does, so a brand that was already legible keeps its own colour.
Color seatLayerAccentText(SeatLayerResolvedPickerTheme theme) {
  Color candidate = theme.accent;
  for (var step = 0; step < 10; step += 1) {
    if (_contrast(candidate, theme.surface) >= 4.5 &&
        _contrast(candidate, theme.background) >= 4.5) {
      return candidate;
    }
    candidate = Color.lerp(theme.accent, theme.text, (step + 1) * .1)!;
  }
  return theme.text;
}

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + .05) / (darker + .05);
}

/// The hold pill's status light, breathing once the hold is nearly out.
class _HoldDot extends StatefulWidget {
  const _HoldDot({required this.color, required this.pulsing});

  final Color color;
  final bool pulsing;

  @override
  State<_HoldDot> createState() => _HoldDotState();
}

class _HoldDotState extends State<_HoldDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didUpdateWidget(_HoldDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (widget.pulsing && !SeatLayerPickerMotion.reduced(context)) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pickerAlpha(widget.color, .78),
            boxShadow: _pulse.value == 0
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: pickerAlpha(
                        widget.color,
                        .9 * (1 - _pulse.value),
                      ),
                      spreadRadius: 7 * _pulse.value,
                    ),
                  ],
          ),
          child: const SizedBox.square(dimension: 7),
        ),
      );
}

/// Why tickets can not be bought now, stated in the header beside the event's
/// name.
class SeatLayerPickerSalesClosedPill extends StatelessWidget {
  /// Creates the sales-closed pill.
  const SeatLayerPickerSalesClosedPill({super.key, this.compact = false});

  /// Whether to render the phone's smaller pill.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(pickerAlpha(theme.text, .12), theme.surface),
        borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.pill),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 9 : 12,
          vertical: compact ? 4 : 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.lock_outline_rounded, size: 13, color: theme.text),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                PickerSalesClosedWords.of(
                  SeatLayerPickerScope.stateOf(context),
                  strings,
                ).pill,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: theme.text,
                  fontSize: compact ? 11 : 12,
                  fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
                  fontFamily: theme.fontFamily,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
