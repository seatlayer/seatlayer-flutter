/// Pieces of the wide layout's side panel: its headings and its foot.
///
/// The adaptive layout composes them; they live here so that file stays
/// within the package's readability cap. Not exported: a host composing its
/// own wide layout draws its own headings.

library;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_builders.dart';
import 'picker_cart_list.dart';
import 'picker_cart_sheet.dart';
import 'picker_cart_spot.dart';
import 'picker_checkout_cta.dart';
import 'picker_internal.dart';
import 'picker_line_note.dart';
import 'picker_motion.dart';
import 'picker_offer_banner.dart';
import 'picker_options.dart';
import 'picker_states.dart';
import 'picker_styles.dart';
import 'picker_tokens.g.dart';
import 'picker_waiting_line.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The map's side of the wide layout, read whole before the panel beside it.
///
/// Without a node of its own a screen reader goes line by line across both, and
/// the seat card is heard between two headings of the panel.
class SeatLayerWideMapSide extends StatelessWidget {
  /// Gives [child] the width the panel leaves.
  const SeatLayerWideMapSide({super.key, required this.child});

  /// The map and what stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: child,
        ),
      );
}

/// The wide layout's panel, read whole after the map.
class SeatLayerWidePanelSide extends StatelessWidget {
  /// Draws the panel around [child].
  const SeatLayerWidePanelSide({super.key, required this.child});

  /// The prices, the buyer's seats and the checkout.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        width: SeatLayerSizeTokens.widePanelWidth,
        decoration: BoxDecoration(
          color: theme.surface,
          // The edge that meets the map: the start edge, so the hairline
          // follows the panel to the left in a right-to-left language.
          border: BorderDirectional(start: BorderSide(color: theme.divider)),
        ),
        child: child,
      ),
    );
  }
}

/// A heading in the wide panel — "Ticket prices", "Your seats".
///
/// Drawn as given: upper-casing in code is not a language's own capitals
/// (Turkish `i` would become `I`, not `İ`). Marked as a heading, so a screen
/// reader can step from the prices to the buyer's seats.
class SeatLayerWidePanelHeading extends StatelessWidget {
  /// Creates a panel heading reading [text].
  const SeatLayerWidePanelHeading(this.text, {super.key})
      : padTop = SeatLayerSizeTokens.widePanelHeadingPadTop;

  /// The heading over the buyer's seats, which stands a little further from
  /// the prices above it than the first heading does from the header.
  const SeatLayerWidePanelHeading.seats(this.text, {super.key})
      : padTop = SeatLayerSizeTokens.widePanelSeatsHeadingPadTop;

  /// The words, as the strings object gives them.
  final String text;

  /// The air above the heading.
  final double padTop;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        SeatLayerSizeTokens.widePanelPadX,
        padTop,
        SeatLayerSizeTokens.widePanelPadX,
        SeatLayerSizeTokens.widePanelHeadingPadBottom,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          container: true,
          header: true,
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.mutedText,
              fontSize: SeatLayerSizeTokens.widePanelHeadingFontSize,
              fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
              fontFamily: theme.fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}

/// The foot of the wide panel: the checkout bar over the device's bottom
/// inset, which is taken once, here: the checkout bar is told there is none.
class SeatLayerWidePanelFoot extends StatelessWidget {
  /// Creates the foot from the layout's [checkout] bar.
  const SeatLayerWidePanelFoot({
    super.key,
    required this.checkout,
  });

  /// The checkout bar, or whatever a host's builder drew in its place.
  final Widget checkout;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (SeatLayerPickerScope.stateOf(context).saysSalesClosed)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SeatLayerPickerSalesClosedStatement(),
            ),
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: checkout,
          ),
          const SafeArea(top: false, child: SizedBox.shrink()),
        ],
      );
}

/// The panel while the first snapshot is on its way.
///
/// It keeps the shape it is about to have — the prices heading, three grey
/// bars where the prices will be, and a bar and a button-sized block at the
/// foot — so nothing in the panel jumps when the prices land. The bars
/// breathe with the venue silhouette on the map beside them, and stand still
/// for a viewer who asked for less movement. They say nothing to a screen
/// reader: the map's loading surface already announces the load.
class SeatLayerWidePanelLoading extends StatefulWidget {
  /// Creates the placeholder panel under the [ticketPrices] heading.
  const SeatLayerWidePanelLoading({super.key, required this.ticketPrices});

  /// The heading drawn above the bars, as the strings object gives it.
  final String ticketPrices;

  /// Each price bar's share of the panel's inner width, top to bottom.
  static const List<double> priceBarFractions = <double>[.70, .55, .62];

  /// The foot's summary bar, as a share of the panel's inner width.
  static const double footBarFraction = .40;

  @override
  State<SeatLayerWidePanelLoading> createState() =>
      _SeatLayerWidePanelLoadingState();
}

class _SeatLayerWidePanelLoadingState extends State<SeatLayerWidePanelLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: SeatLayerMotionTokens.loadingBreath),
    value: 1,
  );

  // The silhouette's own curve and depth, so the two breathe as one.
  late final Animation<double> _opacity = _breath
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(Tween<double>(begin: .55, end: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SeatLayerPickerMotion.reduced(context)) {
      _breath.stop();
      _breath.value = 1;
      return;
    }
    if (!_breath.isAnimating) _breath.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    Widget bar(double fraction) => FractionallySizedBox(
          widthFactor: fraction,
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            height: SeatLayerSizeTokens.widePanelPlaceholderBarHeight,
            decoration: BoxDecoration(
              color: theme.divider,
              borderRadius: BorderRadius.circular(
                SeatLayerSizeTokens.widePanelPlaceholderBarHeight / 2,
              ),
            ),
          ),
        );
    const gap =
        SizedBox(height: SeatLayerSizeTokens.widePanelPlaceholderBarGap);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SeatLayerWidePanelHeading(widget.ticketPrices),
        ExcludeSemantics(
          child: FadeTransition(
            opacity: _opacity,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SeatLayerSizeTokens.widePanelPadX,
                vertical: 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final (index, fraction) in SeatLayerWidePanelLoading
                      .priceBarFractions.indexed) ...[
                    if (index > 0) gap,
                    bar(fraction),
                  ],
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        ExcludeSemantics(
          child: FadeTransition(
            opacity: _opacity,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SeatLayerSizeTokens.widePanelPadX,
                  8,
                  SeatLayerSizeTokens.widePanelPadX,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    bar(SeatLayerWidePanelLoading.footBarFraction),
                    gap,
                    Container(
                      height:
                          SeatLayerSizeTokens.widePanelPlaceholderButtonHeight,
                      decoration: BoxDecoration(
                        color: theme.divider,
                        borderRadius: BorderRadius.circular(
                          SeatLayerRadiusTokens.peekButton,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The buyer's tickets, in line with everything else in the panel.
class SeatLayerWidePanelTickets extends StatelessWidget {
  /// Creates the panel's list of tickets.
  const SeatLayerWidePanelTickets({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          SeatLayerSizeTokens.widePanelPadX,
          // As far from what stands over them as the lines are from each other.
          SeatLayerPickerScope.stateOf(context).cartLines.isEmpty
              ? 0
              : seatLayerPickerThemeOf(context).layout.cartCardGap,
          SeatLayerSizeTokens.widePanelPadX,
          0,
        ),
        child: SeatLayerCartList(
          compact: false,
          changesGuests: pickerSeatCardAsksAgain(context),
        ),
      );
}

/// The wide panel's cart, scrolling in the room the rest leaves it, with what
/// the event's waiting line has to say above it.
class SeatLayerWidePanelCart extends StatelessWidget {
  /// Creates the panel's cart around [tray].
  const SeatLayerWidePanelCart({
    super.key,
    required this.tray,
    this.scrolls = true,
  });

  /// The cart itself.
  final Widget tray;

  /// Whether the cart scrolls on its own in the height it is left. It does not
  /// where the panel scrolls it with the parts above it.
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    final noted = SeatLayerPickerScope.stateOf(context).line?.note != null;
    final cart = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (noted)
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SeatLayerSizeTokens.widePanelPadX,
              vertical: 8,
            ),
            child: SeatLayerPickerLineNote(),
          ),
        tray,
      ],
    );
    if (!scrolls) return cart;
    return Expanded(child: SingleChildScrollView(child: cart));
  }
}

/// The panel over its foot: the prices, then the best-seats card or the tickets.
///
/// The tickets scroll in the height the parts above them leave. Above a text
/// size of 1.3 those parts can take all of it, and a ticket that cannot be
/// seen cannot be given back, so there everything scrolls as one list.
class SeatLayerWidePanelBody extends StatelessWidget {
  /// Stacks [above] over the cart around [tray].
  const SeatLayerWidePanelBody({
    super.key,
    required this.above,
    required this.tray,
  });

  /// What stands over the tickets, top to bottom.
  final List<Widget> above;

  /// The cart itself.
  final Widget tray;

  @override
  Widget build(BuildContext context) {
    final large = seatLayerTypeScaleOf(context, max: double.infinity) >
        SeatLayerTypeScaleTokens.rail;
    final parts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SeatLayerPickerOfferBanner(
          margin: EdgeInsets.fromLTRB(
            SeatLayerSizeTokens.widePanelPadX,
            SeatLayerSizeTokens.widePanelPadX,
            SeatLayerSizeTokens.widePanelPadX,
            0,
          ),
        ),
        ...above,
        SeatLayerWidePanelCart(tray: tray, scrolls: !large),
      ],
    );
    return Expanded(
      child: large ? SingleChildScrollView(child: parts) : parts,
    );
  }
}

/// The wide panel's checkout: the summary line over one full-width button.
///
/// The phone sheet's foot, standing in the panel: "No seats selected", or the
/// count and the total, and under it the one button that holds the seats and
/// hands them to checkout. With an empty cart, where the panel has a
/// best-seats card, the button names the way to seats — "Find best seats" —
/// but is drawn off: the card above it is the door, and a second live copy of
/// it here would be the same question asked twice. Where there is no card
/// (best seats switched off, or a read-only picker) it says "Select seats",
/// as the phone's button does.
class SeatLayerWideCheckoutFoot extends StatelessWidget {
  /// Creates the wide checkout foot.
  const SeatLayerWideCheckoutFoot({super.key, required this.onCheckout});

  /// Receives the hold once the runtime has created it.
  final SeatLayerCheckoutCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final theme = seatLayerPickerThemeOf(context);
    return Material(
      color: theme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SeatLayerSizeTokens.widePanelPadX,
            8,
            SeatLayerSizeTokens.widePanelPadX,
            12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // An amount is about 56 wide.
              const PickerCartSpot(
                  fromEnd: 28, child: SeatLayerWideTotalLine()),
              const SizedBox(height: SeatLayerSizeTokens.footTotalGap),
              SeatLayerCheckoutCta(
                label: (context) =>
                    SeatLayerPickerScope.stringsOf(context).holdAndCheckout,
                ticketCount: controller.confirmedTicketCount,
                pendingCount: controller.unheldTicketCount,
                // The gate the phone's button uses: the way to seats is
                // offered only where the best-seats card can exist.
                canOfferFind: options.enableBestAvailable && !options.readOnly,
                onPressed: () => checkoutThroughHost(controller, onCheckout),
                builder: (context, cta, onPressed) {
                  return FilledButton(
                    style: seatLayerLineFill(
                      FilledButton.styleFrom(
                        backgroundColor: theme.accent,
                        foregroundColor: theme.onAccent,
                        disabledBackgroundColor: pickerAlpha(theme.text, .08),
                        disabledForegroundColor: pickerAlpha(theme.text, .55),
                        minimumSize:
                            Size.fromHeight(theme.layout.checkoutButtonHeight),
                        textStyle: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              seatLayerBoldWeight(context, FontWeight.w800),
                          fontFamily: theme.fontFamily,
                        ),
                      )
                          .merge(theme.styles.resolvedContinueButtonStyle)
                          .merge(seatLayerButtonShape(theme.buttonRadius)),
                      cta,
                      accent: theme.accent,
                      ink: theme.text,
                    ),
                    // Offered by the ladder, drawn off: the card above is the
                    // live way to seats.
                    onPressed: cta.findsBestSeats ? null : onPressed,
                    // The panel has the height for a second line, so the words
                    // of the one button that takes the seats are never cut.
                    child: cta.busy || cta.line != null
                        ? SeatLayerCheckoutCtaLabel(
                            cta: cta,
                            color: theme.onAccent,
                          )
                        : Text(cta.label, textAlign: TextAlign.center),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
