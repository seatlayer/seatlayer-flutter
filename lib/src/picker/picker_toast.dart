/// The picker's one voice for things that happened to the buyer's cart.
///
/// A toast is a sentence, not a chip: it wraps, it never blocks anything, and
/// it is gone in a few seconds. Everything the buyer must still be able to act
/// on lives on a surface that stays — the tray's lapse line, the access panel,
/// the peek bar — and the toast is the copy of that fact for a buyer who is
/// looking at the map instead.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../bridge/bridge_client.dart';
import '../payloads.dart';
import '../seat_layer_error.dart';
import 'picker_cart_sheet.dart' show checkoutThroughHost;
import 'picker_error_words.dart';
import 'picker_models.dart';
import 'picker_options.dart' show SeatLayerCheckoutCallback;
import 'picker_availability.dart';
import 'picker_haptics.dart';
import 'picker_page_messages.dart';
import 'picker_sales_closed.dart';
import 'picker_waiting_line.dart';
import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_refused_press.dart';
import 'picker_strings.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// How loud one toast is, and what colour its hairline takes.
///
/// Only the border changes between tones. A message the buyer did not ask for
/// should read as the same object every time, coloured by how much it matters
/// rather than repainted into a different component.
/// How long a press waits for its answer before the picker says it is taking
/// longer than usual.
const Duration seatLayerSlowPressAfter = Duration(seconds: 10);

enum SeatLayerPickerToastTone {
  /// A fact. "D-14 removed."
  neutral,

  /// Something the buyer should know before they act again.
  warning,

  /// Something that did not work.
  error,

  /// Something that did.
  success,
}

/// One thing to say, and at most one thing to do about it.
@immutable
class SeatLayerPickerToast {
  /// Creates a toast.
  const SeatLayerPickerToast(
    this.message, {
    this.tone = SeatLayerPickerToastTone.neutral,
    this.actionLabel,
    this.onAction,
  });

  /// The sentence.
  final String message;

  /// How much it matters.
  final SeatLayerPickerToastTone tone;

  /// The label of the one action, or null for a toast that only tells.
  final String? actionLabel;

  /// What that action does.
  final VoidCallback? onAction;

  /// Whether this toast offers something to press.
  bool get hasAction => actionLabel != null && onAction != null;
}

/// How long one toast stays up before it takes itself away.
const Duration seatLayerToastDwell = Duration(
  milliseconds: SeatLayerMotionTokens.toastDwell,
);

/// The queue behind one picker's toasts.
///
/// Deliberately a queue of one. Two sentences stacked over a map are two
/// things to read while the thing they are about is underneath them, so a new
/// message replaces the standing one and restarts its dwell. The same sentence
/// arriving twice in a row is ignored, because two signals commonly describe
/// one event — a conflict raises both a per-seat and a bulk telling — and a
/// toast that re-enters says something happened twice.
class SeatLayerPickerToastQueue extends ChangeNotifier {
  SeatLayerPickerToast? _current;
  Timer? _dwell;

  /// What is on screen, or null.
  SeatLayerPickerToast? get current => _current;

  /// Say [toast], replacing anything standing.
  void show(SeatLayerPickerToast toast) {
    if (_current?.message == toast.message && _current?.tone == toast.tone) {
      return;
    }
    _current = toast;
    _dwell?.cancel();
    _dwell = null;
    _arm();
    notifyListeners();
  }

  /// Start the dwell, but only once something is rendering the toast.
  ///
  /// A queue nobody is watching must not run a clock: a picker composed
  /// without a toast layer would otherwise leave a four-second timer behind
  /// every message, and the message itself would expire unseen before the
  /// surface that shows it was ever mounted.
  void _arm() {
    if (_current == null || !hasListeners || _dwell != null) return;
    _dwell = Timer(seatLayerToastDwell, dismiss);
  }

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _arm();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _dwell?.cancel();
    _dwell = null;
  }

  /// Take the standing toast away now.
  void dismiss() {
    _dwell?.cancel();
    _dwell = null;
    if (_current == null) return;
    _current = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _dwell?.cancel();
    _dwell = null;
    super.dispose();
  }
}

final Expando<SeatLayerPickerToastQueue> _queues =
    Expando<SeatLayerPickerToastQueue>('seatlayer-picker-toasts');

/// The toast queue belonging to [controller], created on first use.
///
/// Held beside the controller rather than inside it: the queue is presentation
/// and the controller is the session, and a host driving the picker headlessly
/// should never allocate one. It lives exactly as long as the controller does.
SeatLayerPickerToastQueue seatLayerPickerToasts(
  SeatLayerPickerController controller,
) =>
    _queues[controller] ??= SeatLayerPickerToastQueue();

/// The toast surface itself: a wrapping sentence on the picker's own ground.
class SeatLayerPickerToastCard extends StatelessWidget {
  /// Creates the surface for [toast].
  const SeatLayerPickerToastCard({super.key, required this.toast, this.theme});

  /// What to say.
  final SeatLayerPickerToast toast;

  /// The palette to paint with, or null to read the map chrome's.
  final SeatLayerResolvedPickerTheme? theme;

  @override
  Widget build(BuildContext context) {
    final toast = this.toast;
    final palette = theme ?? seatLayerMapChromeThemeOf(context);
    final border = switch (toast.tone) {
      SeatLayerPickerToastTone.neutral => palette.divider,
      SeatLayerPickerToastTone.warning => palette.warning,
      SeatLayerPickerToastTone.error => palette.error,
      // The picker has no green of its own, and inventing one would be a
      // fourteenth colour nobody chose. A confirmation is the buyer's own
      // action landing, which is what the accent already means here.
      SeatLayerPickerToastTone.success => palette.accent,
    };
    final Widget line = Text(
      toast.message,
      style: TextStyle(
        color: palette.text,
        fontSize: 12.5,
        height: 1.35,
        fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
        fontFamily: palette.fontFamily,
      ),
    );
    // The lift is a real shadow rather than a Material elevation: an elevation
    // cannot spread inwards, so over a pale map it draws a hard ring instead
    // of the long, offset, tighter-than-blurred shadow the rest of the
    // picker's floating surfaces use.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: pickerAlpha(const Color(0xFF000000), .5),
            blurRadius: 32,
            spreadRadius: -12,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            9,
            toast.hasAction ? 8 : 16,
            9,
          ),
          child: toast.hasAction
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(child: line),
                    const SizedBox(width: 12),
                    _ToastAction(toast: toast, theme: palette),
                  ],
                )
              : line,
        ),
      ),
    );
  }
}

class _ToastAction extends StatelessWidget {
  const _ToastAction({required this.toast, required this.theme});

  final SeatLayerPickerToast toast;
  final SeatLayerResolvedPickerTheme theme;

  /// Run the offer, and put the buyer back where they were.
  ///
  /// A toast is an interruption: it arrives beside whatever the buyer was
  /// doing, and pressing `Select them again` must not leave the focus ring
  /// stranded on a button that is about to be unmounted. The node that had
  /// focus before the press gets it back once the action has been handed off.
  void _act(BuildContext context) {
    final restore = FocusManager.instance.primaryFocus;
    toast.onAction?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (restore != null && restore.context != null) restore.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        // A 44 pt hit box around a 30 pt pill: the pill is the drawn size the
        // web picker uses, and a thumb needs the rest of it. A fixed box, not
        // a minimum with a centred child: a centre takes every point of loose
        // height it is offered, and in the toast band that was the whole map.
        height: SeatLayerSizeTokens.minimumHitTarget,
        child: Center(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: theme.onAccent,
              minimumSize: const Size(0, 30),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const StadiumBorder(),
            ),
            onPressed: () => _act(context),
            child: Text(
              toast.actionLabel!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                fontFamily: theme.fontFamily,
              ),
            ),
          ),
        ),
      );
}

/// The bottom-centre band of the map where toasts appear.
///
/// Drop it into the map's [Stack] as a `Positioned.fill`. It renders nothing
/// until something is said, and it never takes a pointer except on its own
/// action button, so the map underneath stays the way out.
class SeatLayerPickerToastLayer extends StatefulWidget {
  /// Creates the toast layer.
  const SeatLayerPickerToastLayer({
    super.key,
    this.bottomInset = 0,
    this.lifted = false,
    this.onCheckout,
  });

  /// The app's checkout, for "Try again" after the server failed a press.
  /// Null offers no "Try again": the buyer presses the button again.
  final SeatLayerCheckoutCallback? onCheckout;

  /// What the chrome standing on the bottom of the map already covers.
  final double bottomInset;

  /// Whether a seat card is up.
  ///
  /// The message is the reply to the tap that opened that card, so it rises
  /// clear of it rather than being read through it.
  final bool lifted;

  /// How far the toast rises to clear a seat card.
  ///
  /// The web measures the card's own top; a native card is laid out by the
  /// same delegate every time, so one number is the same answer with fewer
  /// moving parts.
  static const double cardLift = SeatLayerSizeTokens.toastCardLift;

  @override
  State<SeatLayerPickerToastLayer> createState() =>
      _SeatLayerPickerToastLayerState();
}

class _SeatLayerPickerToastLayerState extends State<SeatLayerPickerToastLayer> {
  SeatLayerPickerController? _controller;
  SeatLayerPickerToastQueue? _queue;
  StreamSubscription<SelectedObjectUnavailableEvent>? _conflicts;
  StreamSubscription<void>? _expiries;
  StreamSubscription<EventSignal>? _messages;
  StreamSubscription<PickerRefusedPress>? _refusals;
  SeatLayerHoldLapse? _toldAboutLapse;
  bool? _wasSalesClosed;

  /// The last failure told here, so one failure is told once.
  Object? _toldFailure;

  /// Runs while a press waits for its answer.
  Timer? _slowPress;

  /// The last message spoken, so one toast is never announced twice.
  String? _spoken;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (identical(controller, _controller)) {
      _syncState();
      return;
    }
    _detach();
    _controller = controller;
    _queue = seatLayerPickerToasts(controller);
    _queue!.addListener(_onQueue);
    controller.addListener(_onControllerChanged);
    _conflicts = controller.mapController.onSelectedObjectsUnavailable.listen(
      _onConflict,
    );
    // A hold that simply ran out, with no refresh to explain it. The richer
    // lapse telling supersedes this one on the next frame when there is one;
    // the queue's replace-in-place is what makes that read as one message.
    _expiries = controller.mapController.onHoldExpired.listen((_) {
      if (_controller?.holdLapse == null) {
        _say(
          SeatLayerPickerToast(
            _strings.holdExpired,
            tone: SeatLayerPickerToastTone.warning,
          ),
        );
      }
    });
    _messages = controller.mapController.onBridgeEvent.listen(_onBridgeEvent);
    _refusals = controller.refusedPresses.listen(_onRefusedPress);
    _wasSalesClosed = controller.state.event?.salesClosed;
  }

  void _detach() {
    _slowPress?.cancel();
    _slowPress = null;
    _controller?.removeListener(_onControllerChanged);
    _queue?.removeListener(_onQueue);
    unawaited(_conflicts?.cancel());
    unawaited(_expiries?.cancel());
    unawaited(_messages?.cancel());
    unawaited(_refusals?.cancel());
    _conflicts = null;
    _expiries = null;
    _messages = null;
    _refusals = null;
  }

  @override
  void dispose() {
    _detach();
    // The layer owns the moment, not the queue: a picker that outlives this
    // composition keeps its queue, but nothing is left ticking behind a
    // surface that is gone.
    _queue?.dismiss();
    super.dispose();
  }

  SeatLayerPickerStrings get _strings =>
      SeatLayerPickerScope.stringsOf(context);

  void _onQueue() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    if (mounted) _syncState();
  }

  void _syncState() {
    final controller = _controller;
    if (controller == null) return;
    final closed = controller.state.event?.salesClosed;
    // Not while a waiting line speaks: that sale has not opened yet.
    if (closed == true &&
        _wasSalesClosed == false &&
        controller.state.saysSalesClosed) {
      _say(
        SeatLayerPickerToast(
          PickerSalesClosedWords.of(controller.state, _strings).toast,
          tone: SeatLayerPickerToastTone.warning,
        ),
      );
    }
    _wasSalesClosed = closed;
    _tellFailure(controller);
    _watchPress(controller);

    final lapse = controller.holdLapse;
    if (lapse == null) {
      _toldAboutLapse = null;
      return;
    }
    // Identity, not equality: a second lapse covering the same seats is a
    // second thing that happened to this buyer.
    if (identical(_toldAboutLapse, lapse)) return;
    _toldAboutLapse = lapse;
    _say(lapseToastFor(_strings, lapse, controller));
  }

  void _onConflict(SelectedObjectUnavailableEvent event) {
    final strings = _strings;
    final labels = event.labels;
    _say(
      SeatLayerPickerToast(
        labels.length == 1
            ? strings.seatJustTakenByAnother(labels.single)
            : strings.seatsJustTaken,
        tone: SeatLayerPickerToastTone.error,
      ),
    );
  }

  /// The page's own message for a moment, and a tap past the order's limit,
  /// which the page answers with the number alone.
  void _onBridgeEvent(EventSignal event) {
    if (!mounted) return;
    if (event.name == 'picker.notice') {
      final toast = seatLayerNoticeToast(event.payload);
      if (toast == null) return;
      _say(toast);
      // The buyer's turn has come, and the phone may be lying on a table.
      if (toast.tone == SeatLayerPickerToastTone.success) {
        _controller?.emitHaptic(PickerHapticCue.holdCreated);
      }
    } else if (event.name == 'selection.limit') {
      final toast = seatLayerLimitToast(event.payload, _strings);
      if (toast == null) return;
      // A second tap is answered for the full time again, in the same toast.
      _queue?.dismiss();
      _say(toast);
    }
  }

  void _onRefusedPress(PickerRefusedPress press) {
    final state = _controller?.state;
    if (!mounted || state == null) return;
    // As above, a second press starts the same toast again.
    _queue?.dismiss();
    _say(
      SeatLayerPickerToast(
        press.words(state, _strings),
        tone: SeatLayerPickerToastTone.warning,
      ),
    );
  }

  void _say(SeatLayerPickerToast toast) => _queue?.show(toast);

  /// A press that failed for want of a connection, or on a server fault, is
  /// told here, in amber, rather than in the red line, which stays for
  /// refusals.
  void _tellFailure(SeatLayerPickerController controller) {
    final state = controller.state;
    final error = state.error;
    if (error == null ||
        state.phase != SeatLayerPickerPhase.ready ||
        identical(error, _toldFailure)) {
      return;
    }
    _toldFailure = error;
    final kind = pickerFailureKind(error);
    if (kind == PickerFailureKind.other) return;
    final command =
        error is SeatLayerError ? controller.failureFor(error)?.command : null;
    if (kind == PickerFailureKind.server && pickerSecuresSeats(command)) {
      final checkout = widget.onCheckout;
      _say(
        SeatLayerPickerToast(
          _strings.couldNotReachCheckout,
          tone: SeatLayerPickerToastTone.warning,
          actionLabel: checkout == null ? null : _strings.retry,
          onAction: checkout == null
              ? null
              : () => ignorePickerAction(
                    checkoutThroughHost(controller, checkout),
                  ),
        ),
      );
      return;
    }
    _say(
      SeatLayerPickerToast(
        _strings.checkConnection,
        tone: SeatLayerPickerToastTone.warning,
      ),
    );
  }

  /// From ten seconds into a press without an answer, says it is taking
  /// longer than usual.
  void _watchPress(SeatLayerPickerController controller) {
    final busy = controller.state.busyAction;
    final waiting = busy == SeatLayerPickerBusyAction.creatingHold ||
        busy == SeatLayerPickerBusyAction.findingBestAvailable;
    if (!waiting) {
      _slowPress?.cancel();
      _slowPress = null;
      return;
    }
    _slowPress ??= Timer(seatLayerSlowPressAfter, () {
      if (!mounted) return;
      final still = _controller?.state.busyAction;
      if (still == SeatLayerPickerBusyAction.creatingHold ||
          still == SeatLayerPickerBusyAction.findingBestAvailable) {
        _say(SeatLayerPickerToast(_strings.takingLonger));
      }
    });
  }

  /// Read a new toast out, once.
  ///
  /// The card is a live region as well, which is what a screen reader reads
  /// when the buyer's finger is already on the band. This is for the far more
  /// common case: the toast arrives, is read, and is gone again inside four
  /// seconds — a window a live region on a surface that is fading in and out
  /// of an [AnimatedSwitcher] cannot be relied on to catch.
  void _speak(SeatLayerPickerToast? toast) {
    final message = toast?.message;
    if (message == _spoken) return;
    _spoken = message;
    if (message == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) seatLayerAnnounce(context, message);
    });
  }

  @override
  Widget build(BuildContext context) {
    final toast = _queue?.current;
    _speak(toast);
    final motion = SeatLayerPickerMotion.of(
      context,
      SeatLayerPickerMotion.enter,
    );
    return IgnorePointer(
      // The band never eats a tap; the action button inside it re-enables
      // itself, so a toast can be acted on without the map going deaf.
      ignoring: toast?.hasAction != true,
      child: Padding(
        padding: EdgeInsets.only(
          left: 14,
          right: 14,
          bottom: widget.bottomInset +
              14 +
              (widget.lifted ? SeatLayerPickerToastLayer.cardLift : 0),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedSwitcher(
            duration: motion,
            switchInCurve: SeatLayerPickerMotion.easeEnter,
            switchOutCurve: SeatLayerPickerMotion.easeExit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .12),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: toast == null
                ? const SizedBox.shrink()
                : _NudgedToast(
                    key: ValueKey<String>('${toast.tone}:${toast.message}'),
                    toast: toast,
                  ),
          ),
        ),
      ),
    );
  }
}

/// An error toast shakes once as it lands, and nothing else does.
///
/// The shake is the difference between "here is some news" and "the thing you
/// just did did not happen", said without a second colour or a second shape.
class _NudgedToast extends StatefulWidget {
  const _NudgedToast({super.key, required this.toast});

  final SeatLayerPickerToast toast;

  @override
  State<_NudgedToast> createState() => _NudgedToastState();
}

class _NudgedToastState extends State<_NudgedToast>
    with SingleTickerProviderStateMixin {
  /// Null for every tone but error: a toast that does not shake never builds
  /// the machinery to, and never has to take it down again.
  AnimationController? _nudge;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.toast.tone != SeatLayerPickerToastTone.error) return;
    if (SeatLayerPickerMotion.reduced(context)) return;
    if (_nudge != null) return;
    _nudge = AnimationController(
      vsync: this,
      // The one overshoot budget the system already names, spent on a shake
      // rather than on an arrival.
      duration: SeatLayerPickerMotion.cardEnter,
    )..forward();
  }

  @override
  void dispose() {
    _nudge?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = Semantics(
      liveRegion: true,
      container: true,
      child: SeatLayerPickerToastCard(toast: widget.toast),
    );
    final nudge = _nudge;
    if (nudge == null) return card;
    return AnimatedBuilder(
      animation: nudge,
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeOffset(nudge.value), 0),
        child: child,
      ),
      child: card,
    );
  }

  /// Three decaying swings, ending exactly where it started.
  static double _shakeOffset(double t) {
    if (t == 0 || t == 1) return 0;
    return 5 * (1 - t) * math.sin(t * math.pi * 6);
  }
}

/// The sentence and the offer for one lapse.
///
/// Which of the three tellings applies is a fact about the refresh that found
/// the lapse, never about what the buyer had before they left: a seat the
/// buyer never noticed leaving may be back, and one they were sure of may be
/// gone.
SeatLayerPickerToast lapseToastFor(
  SeatLayerPickerStrings strings,
  SeatLayerHoldLapse lapse,
  SeatLayerPickerController controller,
) {
  final recoverable = lapse.recoverableLabels.length;
  void reselect() =>
      ignorePickerAction(controller.reselectLapsedSeats().then((_) {}));
  return switch (lapse.recovery) {
    SeatLayerRecovery.all => SeatLayerPickerToast(
        strings.holdLapsedStillFree(recoverable),
        tone: SeatLayerPickerToastTone.warning,
        actionLabel: strings.reselectSeats(recoverable),
        onAction: reselect,
      ),
    SeatLayerRecovery.partial => SeatLayerPickerToast(
        strings.holdLapsedSomeTaken(
          lapse.lapsedLabels.length - recoverable,
        ),
        tone: SeatLayerPickerToastTone.warning,
        actionLabel: strings.reselectSeats(recoverable),
        onAction: reselect,
      ),
    SeatLayerRecovery.none => SeatLayerPickerToast(
        strings.holdLapsedAllTaken(lapse.lapsedLabels.length),
        tone: SeatLayerPickerToastTone.error,
      ),
  };
}
