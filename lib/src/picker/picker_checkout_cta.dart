/// What the checkout call to action says, and whether it can be pressed.
///
/// The picker draws that one button in two places — the sheet's foot, which
/// the phone shows collapsed as well as open, and the wide layout's checkout
/// bar — and both used to do the same thing when the
/// cart could not be handed over: go grey, keep their label, and say nothing
/// about why. A grey button that still reads "Hold seats & checkout" tells the
/// buyer only that pressing it achieved nothing; it does not tell them a
/// confirm card is open behind their thumb, that two more seats are needed, or
/// that the hold is already on its way.
///
/// [seatLayerCheckoutCtaState] is the single rule they share, in the same
/// precedence the web picker resolves, so they cannot disagree with each other
/// or with the web. [SeatLayerCheckoutCta] wraps it with the one fact the
/// picker state cannot supply — whether this button's own handoff is still
/// running inside the host.
library;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/material.dart';

import 'picker_internal.dart';
import 'picker_models.dart';
import 'picker_sales_closed.dart';
import 'picker_strings.dart';
import 'picker_waiting_line.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';

/// One resolved reading of the checkout call to action.
@immutable
class SeatLayerCheckoutCtaState {
  /// Creates a resolved call-to-action reading.
  const SeatLayerCheckoutCtaState({
    required this.label,
    required this.enabled,
    required this.busy,
    required this.statesReason,
    this.findsBestSeats = false,
    this.busyInWords = false,
    this.line,
  });

  /// The words on the button.
  final String label;

  /// Whether the buyer may press it.
  final bool enabled;

  /// Whether something the buyer already asked for is in flight, so the
  /// button stays down. The picker's own readings say so in words alone
  /// ([busyInWords]); [SeatLayerCheckoutCtaLabel] draws a spinner beside any
  /// other busy reading.
  ///
  /// Only ever true while something the buyer already asked for is in flight —
  /// the hold being created, or the host's checkout opening.
  final bool busy;

  /// Whether [label] is a reason the button cannot be pressed, rather than the
  /// caller's own label.
  final bool statesReason;

  /// Whether a press opens the best-seats form rather than starting a
  /// checkout.
  ///
  /// The phone's empty cart, and only that: the desktop footer's "Select
  /// seats" is a disabled label telling a buyer to use the map beside it,
  /// which is fair on a width that shows both at once. On a phone the footer
  /// IS the sheet, so a full-width disabled button would be the largest thing
  /// on screen saying no.
  final bool findsBestSeats;

  /// Whether a [busy] reading says what is in flight in its [label] alone,
  /// so it is drawn without a spinner.
  ///
  /// True for the picker's own busy readings: "Securing your seats…" and
  /// "Seats secured. Opening checkout…". A host that builds its own reading
  /// from one of these (to change the words, say) carries it across to keep
  /// the button spinner-free, and a host drawing its own button reads it to
  /// draw the state the same way. Defaults to false, so a busy reading a host
  /// builds itself keeps its spinner.
  final bool busyInWords;

  /// The waiting line's button, when it is the line that speaks here.
  ///
  /// [label] is then its words, which change every second in a countdown and
  /// may need two lines. [SeatLayerWaitingLineButton.fill] is painted on the
  /// button's own ground, and a press of an enabled one joins the line.
  final SeatLayerWaitingLineButton? line;
}

/// Resolve the checkout call to action for [state].
///
/// [label] is the caller's own wording for the ordinary case — the pill's
/// `Continue · €190`, the sheet footer's "Hold seats & checkout", the wide
/// bar's "Continue" — and is returned unchanged whenever nothing is in the
/// buyer's way. [canCheckout] is the controller's composite permission, which
/// already accounts for the session being ready, not busy, not read-only and
/// holding at least one ticket. [seatCardOpen] is whether a seat's confirm
/// card is still unanswered, and [handoffInFlight] whether the host's own
/// checkout callback is still running; both are passed in rather than read
/// here so this function stays pure and testable on its own. [joiningLine] is
/// whether a press that joins the waiting line still waits for its answer.
///
/// The order is the web picker's, and it matters: a waiting line outranks
/// everything until seats are held, sales closing outranks an
/// open prompt, an open prompt outranks the hold that a press behind it would
/// create, and a selection the event's rules reject is only worth mentioning
/// once nothing is in flight.
SeatLayerCheckoutCtaState seatLayerCheckoutCtaState({
  required SeatLayerPickerState state,
  required SeatLayerPickerStrings strings,
  required String label,
  required bool canCheckout,
  required bool seatCardOpen,
  bool handoffInFlight = false,
  bool joiningLine = false,
  int? ticketCount,
  int pendingCount = 0,
  bool canOfferFind = false,
}) {
  final count = ticketCount ?? 0;
  final holdActive = state.hold != null;

  SeatLayerCheckoutCtaState reason(String words, {bool busy = false}) =>
      SeatLayerCheckoutCtaState(
        label: words,
        enabled: false,
        busy: busy,
        statesReason: true,
      );

  // 0. An event with a waiting line lets a buyer hold only in their turn, and
  //    the line says how far off it is. Seats already held keep the button.
  final line = state.lineButton;
  if (line != null) {
    return SeatLayerCheckoutCtaState(
      label: line.words,
      enabled: line.joins && !joiningLine && !seatCardOpen,
      busy: false,
      statesReason: !line.joins,
      line: line,
    );
  }

  // 1. Nothing else is worth saying about an event that has stopped selling,
  //    but seats already held can still be paid for until the event has ended.
  if (state.closedForThisBuyer) {
    return reason(PickerSalesClosedWords.of(state, strings).button);
  }

  // 2. A prompt the buyer has not answered. The places under it are already in
  //    the runtime's selection, so without this the button reads as live.
  if (state.generalAdmissionCandidate != null) {
    return reason(strings.confirmYourTickets);
  }
  // The card standing over the map is the answer to this one; the footer says
  // so rather than reading as live behind it.
  // A seat card that is open holds the button, but says nothing about it:
  // the card is the question, and the footer keeps the label it had so the
  // buyer's cart still reads as their cart underneath it.
  if (seatCardOpen) {
    final under = seatLayerCheckoutCtaState(
      state: state,
      strings: strings,
      label: label,
      canCheckout: canCheckout,
      seatCardOpen: false,
      handoffInFlight: handoffInFlight,
      ticketCount: ticketCount,
      pendingCount: pendingCount,
      canOfferFind: canOfferFind,
    );
    if (under.busyInWords) return under;
    return SeatLayerCheckoutCtaState(
      label: under.label,
      enabled: false,
      busy: under.busy,
      statesReason: under.statesReason,
      // Not even the finder: nothing on the sheet is pressable while the
      // card is asking.
      findsBestSeats: false,
    );
  }

  // 3. and 4. Work the buyer has already asked for. The hold comes first
  //    because the handoff cannot exist until it succeeds — which is also why
  //    the remaining in-flight window is exactly the host's own callback, and
  //    the button stays down through it: a second press buys nothing and
  //    reads as a failure.
  if (state.busyAction == SeatLayerPickerBusyAction.creatingHold) {
    // Words alone, like the handoff below: the sentence already says the
    // seats are being secured, and the button stays down while it does.
    return _busyInWords(strings.securingSeats);
  }
  if (handoffInFlight) {
    // The seats are already held, so there is nothing left to wait on but
    // the host: the words say so, and a spinner beside them would say the
    // opposite. Still busy, so the button stays down until the host answers.
    return _busyInWords(seatLayerCheckoutHandoffWords(strings));
  }

  // 5. A selection the event's own rules reject. Say what would fix it where
  //    the runtime gave a number to say it with, and fall back to the general
  //    sentence where it did not: `required` is 0 for a rule about the SHAPE
  //    of a selection rather than its size (a seat left stranded, a row broken
  //    up), and "Remove 1 ticket" would be a wrong instruction there.
  final validity = state.snapshot?.selectionValidity;
  if (validity != null && !validity.isValid) {
    if (validity.remaining > 0) {
      return reason(strings.chooseMore(validity.remaining));
    }
    if (validity.required > 0 && validity.count > validity.required) {
      return reason(strings.removeTickets(validity.count - validity.required));
    }
    return reason(strings.adjustSelection);
  }

  // 6. THE EMPTY PHONE CART HAS A DOOR, NOT A DEAD BUTTON. The same button
  //    offers the best-seats form instead, gated
  //    exactly as the tray's own card is: a performance group or an existing
  //    hold means no card would render, and a door into an empty room is
  //    worse than none. The caller decides that and passes [canOfferFind].
  if (ticketCount != null && count == 0 && canOfferFind && !holdActive) {
    return SeatLayerCheckoutCtaState(
      label: strings.findBestSeatsCta,
      enabled: true,
      busy: false,
      statesReason: false,
      findsBestSeats: true,
    );
  }

  // 7. A hold that already exists changes what the button is offering: the
  //    seats are secured, so it offers the till — or offers to take the seats
  //    picked since into the same hold first.
  if (ticketCount != null && holdActive) {
    return SeatLayerCheckoutCtaState(
      label: pendingCount > 0
          ? strings.secureMoreAndCheckout(pendingCount)
          : strings.continueToCheckout,
      enabled: canCheckout,
      busy: false,
      statesReason: false,
    );
  }

  // 8. An empty cart. Not a reason the button failed — there is simply
  //    nothing in it yet — but it is still the one thing left to do.
  if (ticketCount != null && count == 0) {
    return SeatLayerCheckoutCtaState(
      label: strings.selectSeats,
      enabled: false,
      busy: false,
      statesReason: true,
    );
  }

  // 9. Nothing in the way: the caller's own label, live if there is anything
  //    to check out with.
  return SeatLayerCheckoutCtaState(
    label: label,
    enabled: canCheckout,
    busy: false,
    statesReason: false,
  );
}

/// The checkout call to action, resolved and wired, in whatever shape the
/// caller draws it.
///
/// Owns one fact and nothing else: whether the handoff this button started is
/// still running inside the host. The picker state cannot answer that —
/// `checkoutHandoff` is set the moment the hold exists and stays set until the
/// host refuses it, so it outlives the moment the buyer is waiting through —
/// and the button that started the work is the honest owner of it.
class SeatLayerCheckoutCta extends StatefulWidget {
  /// Creates a wired checkout call to action.
  const SeatLayerCheckoutCta({
    super.key,
    required this.label,
    required this.onPressed,
    required this.builder,
    this.ticketCount,
    this.pendingCount = 0,
    this.canOfferFind = false,
  });

  /// How many tickets the buyer has agreed to, when the caller knows.
  ///
  /// Supplying it turns on the readings that depend on the size of the cart —
  /// the hold's own wording, the empty cart's door into the finder, and the
  /// disabled "Select seats". A caller that leaves it null gets exactly the
  /// resolution it got before the cart was counted here.
  final int? ticketCount;

  /// How many of those tickets are not yet inside the hold.
  ///
  /// Zero unless the session can tell a held seat from a freshly picked one.
  final int pendingCount;

  /// Whether an empty cart may offer the best-seats form here.
  final bool canOfferFind;

  /// The caller's own wording for the ordinary case, resolved against the
  /// current context because it may carry money.
  final String Function(BuildContext context) label;

  /// The work a press starts — creating the hold and handing it to the host.
  final Future<void> Function() onPressed;

  /// Draws the button. Receives the resolved reading and the press handler,
  /// which is null whenever the button may not be pressed.
  final Widget Function(
    BuildContext context,
    SeatLayerCheckoutCtaState cta,
    VoidCallback? onPressed,
  ) builder;

  @override
  State<SeatLayerCheckoutCta> createState() => _SeatLayerCheckoutCtaState();
}

class _SeatLayerCheckoutCtaState extends State<SeatLayerCheckoutCta> {
  bool _handingOff = false;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    // A countdown moves once a second, and only what prints it is drawn again.
    return ValueListenableBuilder<SeatLayerWaitingLine?>(
      valueListenable: controller.waitingLine,
      builder: (context, _, __) => _button(context, controller),
    );
  }

  Widget _button(BuildContext context, SeatLayerPickerController controller) {
    final cta = seatLayerCheckoutCtaState(
      state: controller.state,
      strings: SeatLayerPickerScope.stringsOf(context),
      label: widget.label(context),
      canCheckout: controller.canCheckout,
      seatCardOpen: controller.seatAwaitingConfirmation != null,
      handoffInFlight: _handingOff,
      joiningLine: controller.joiningLine,
      ticketCount: widget.ticketCount,
      pendingCount: widget.pendingCount,
      canOfferFind: widget.canOfferFind,
    );
    final press = cta.line == null
        ? _press
        : () => ignorePickerAction(controller.joinLine());
    return widget.builder(context, cta, cta.enabled ? press : null);
  }

  void _press() {
    if (_handingOff) return;
    setState(() => _handingOff = true);
    ignorePickerAction(
      widget.onPressed().whenComplete(() {
        if (mounted) setState(() => _handingOff = false);
      }),
    );
  }
}

/// Work the buyer already asked for — the hold being secured, then the
/// checkout opening on it: busy, in words alone.
SeatLayerCheckoutCtaState _busyInWords(String label) =>
    SeatLayerCheckoutCtaState(
      label: label,
      enabled: false,
      busy: true,
      statesReason: true,
      busyInWords: true,
    );

/// The label of a resolved call to action.
///
/// Shared so the three buttons narrate a hold the same way. The picker's own
/// busy readings are words alone; a busy reading a host built itself keeps a
/// spinner beside its label, in the button's own foreground colour, and the label ellipsizes rather than
/// wrapping: a reason is longer than "Continue", and a call to action that
/// grows a second line moves everything under it.
class SeatLayerCheckoutCtaLabel extends StatelessWidget {
  /// Creates the label for a resolved call to action.
  const SeatLayerCheckoutCtaLabel({super.key, required this.cta, this.color});

  /// The resolved reading being drawn.
  final SeatLayerCheckoutCtaState cta;

  /// The spinner's colour; defaults to the surrounding icon theme.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Deliberately not `Flexible`: two of the three buttons are laid out with
    // an unbounded width, where a flexible child cannot be measured at all.
    // A one-line label ellipsizes wherever it IS bounded and sizes to its
    // words wherever it is not, which is what each of the three wants.
    if (cta.line != null) {
      // The line's words are the only thing that says why the button waits:
      // they wrap, and are never cut.
      return Text(
        cta.label,
        textAlign: TextAlign.center,
        style: seatLayerLineDigits,
      );
    }
    final text = Text(
      cta.label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );
    if (!cta.busy || cta.busyInWords) return text;
    // A row lays its non-flexible children out with an unbounded main axis, so
    // the ellipsis above never fires inside one: `Seats secured. Opening checkout…`
    // beside a spinner overran the sheet's own book button by 46 points for as
    // long as the host took to answer. The label is made flexible exactly where
    // there is a width to be flexible within — a flex child cannot be measured
    // at all in the two callers that lay this out unbounded.
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
          const SizedBox(width: 8),
          if (constraints.hasBoundedWidth) Flexible(child: text) else text,
        ],
      ),
    );
  }
}

/// Digits of one width, so a countdown does not shift the words beside it.
@internal
const TextStyle seatLayerLineDigits = TextStyle(
  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
);

/// How strong the accent of [seatLayerLineFill] is.
const double _fillOpacity = .3;

/// [style] with how far the buyer has come in the line painted on the button's
/// ground: [SeatLayerWaitingLineButton.fill] per cent of its width, from the
/// reading start, under the words and inside the button's corner.
///
/// The words over it take [ink]: a disabled button's muted ink falls under 3:1
/// on the painted part.
///
/// [style] itself where the line has no measure to paint, and on a button that
/// can be pressed: that one is the primary button.
@internal
ButtonStyle seatLayerLineFill(
  ButtonStyle style,
  SeatLayerCheckoutCtaState cta, {
  required Color accent,
  required Color ink,
}) {
  final fill = cta.line?.fill;
  if (fill == null || cta.enabled) return style;
  final app = style.backgroundBuilder;
  return style.copyWith(
    foregroundColor: WidgetStatePropertyAll<Color>(ink),
    backgroundBuilder: (context, states, child) {
      final painted = CustomPaint(
        painter: _LineFillPainter(
          share: fill / 100,
          color: pickerAlpha(accent, _fillOpacity),
          direction: Directionality.of(context),
          shape: style.shape?.resolve(states),
        ),
        child: child,
      );
      return app == null ? painted : app(context, states, painted);
    },
  );
}

class _LineFillPainter extends CustomPainter {
  const _LineFillPainter({
    required this.share,
    required this.color,
    required this.direction,
    required this.shape,
  });

  final double share;
  final Color color;
  final TextDirection direction;

  /// The button's own shape: a Material button does not clip what is painted
  /// on its ground.
  final OutlinedBorder? shape;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * share;
    if (width <= 0) return;
    final shape = this.shape;
    if (shape != null) {
      canvas.clipPath(
        shape.getOuterPath(Offset.zero & size, textDirection: direction),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(
        direction == TextDirection.rtl ? size.width - width : 0,
        0,
        width,
        size.height,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LineFillPainter old) =>
      old.share != share ||
      old.color != color ||
      old.direction != direction ||
      old.shape != shape;
}
