import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../open_enums.dart';
import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_buyer_asset_loader.dart';
import 'picker_haptics.dart';
import 'picker_internal.dart';
import 'picker_money.dart';
import 'picker_seat_notes.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_suites.dart';
import 'picker_motion.dart';
import 'picker_ticket_tiers.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

part 'picker_confirm_card_parts.dart';
part 'picker_confirm_card_actions.dart';
part 'picker_confirm_card_placement.dart';

/// The phone's one-seat decision surface.
///
/// A buyer who has just tapped a seat is answering one question — this seat,
/// this price, yes or no — so the card is read top to bottom as that question:
/// where the seat is, what it costs, what it looks like from there, and then
/// the two answers.
///
/// Where it is comes first as a grid rather than a sentence. `Gallery · Row A ·
/// Seat 1` reads as one long label a buyer has to parse; three labelled cells —
/// section, row, seat — let the eye land on the number it came for. The
/// category and the price share the band under it, tinted in the category's own
/// colour, which is the same colour the seat is painted on the map.
///
/// The two questions this one card asks.
///
/// [add] is the original: a seat the buyer has tapped but not yet taken.
/// [remove] is the same card about a seat already in their cart, raised by a
/// SECOND tap on it — which used to drop the seat in silence, with no card and
/// nothing to undo it with. Same layout, same identity, same price; only the
/// primary answer changes, and Cancel keeps the seat rather than dropping it.
///
/// Deliberately not a separate card. A buyer taps a seat and expects the thing
/// that seat's tap always produces; two surfaces for one gesture is a second
/// thing to learn for no gain.
enum SeatLayerConfirmCardMode {
  /// Asking whether to put the seat in the cart.
  add,

  /// Asking whether to take the seat back out of it.
  remove,
}

/// Everything comes from the scope, so this works standalone inside a
/// [SeatLayerPickerScope].
class SeatLayerConfirmCard extends StatefulWidget {
  /// Creates a confirm card for [seat], or for the latest selected seat.
  const SeatLayerConfirmCard({
    super.key,
    this.seat,
    this.onConfirm,
    this.onCancel,
    this.onViewFromSeat,
    this.onShow3D,
    this.showSeatView = true,
    this.show3D = true,
    this.mode = SeatLayerConfirmCardMode.add,
    this.style,
    this.maxHeight,
  });

  /// The seat being decided on; defaults to the most recent selection.
  final SelectedSeat? seat;

  /// Called after the buyer accepts the seat.
  final FutureOr<void> Function(SelectedSeat seat)? onConfirm;

  /// Called instead of removing the seat when the buyer cancels.
  final FutureOr<void> Function(SelectedSeat seat)? onCancel;

  /// Replaces the SDK's view-from-seat action.
  final FutureOr<void> Function(SelectedSeat seat)? onViewFromSeat;

  /// Replaces the SDK's venue-3D action.
  final FutureOr<void> Function(SelectedSeat seat)? onShow3D;

  /// Whether the capability-gated view-from-seat pill may be shown.
  final bool showSeatView;

  /// Whether the capability-gated 3D pill may be shown.
  final bool show3D;

  /// Which of the card's two questions this one is asking.
  final SeatLayerConfirmCardMode mode;

  /// Overrides [SeatLayerPickerStyles.confirmCardStyle] for this card.
  final SeatLayerSurfaceStyle? style;

  /// The room a layout of your own gives the card, in logical pixels. The
  /// picker's own layout gives it what the map leaves under a strip for the
  /// seat; without either, the card takes at most 72% of the screen. Past
  /// the room the notes and the price choices scroll inside the card.
  final double? maxHeight;

  @override
  State<SeatLayerConfirmCard> createState() => _SeatLayerConfirmCardState();
}

class _SeatLayerConfirmCardState extends State<SeatLayerConfirmCard> {
  String? _seatKey;
  String? _tierId;

  /// The question that was answered here, as [_seatKey] names it: an answer
  /// never hides the card of a later one.
  String? _answered;

  /// Whether the buyer has found this card yet.
  ///
  /// The invitation — one highlight across `Add seat`, then a slow breath that
  /// keeps going for as long as the card goes unanswered — exists to say where
  /// the answer is. A buyer whose finger is on the card, or whose keyboard
  /// focus is on the button, has found it, so the first pointer down anywhere
  /// on the card or focus on `Add seat` ends the invitation for good.
  bool _touched = false;

  /// The buyer has found the answer; stop pointing at it.
  void _endInvite() {
    if (!_touched) setState(() => _touched = true);
  }

  /// Whether the press has been committed and the button now says "Added".
  bool _added = false;

  /// How far down the buyer has pushed the card, in logical points.
  ///
  /// Positive is towards the map's bottom edge, which is the direction the
  /// card leaves in. Reset whenever the card is asking about a new seat.
  double _drag = 0;

  /// Whether an answer is already on its way, so a second one is ignored.
  ///
  /// A swipe that ends past the threshold and a tap on `Cancel` are two ways
  /// to say the same thing, and a fling can land in the same frame as a tap.
  bool _answering = false;

  /// Whether this seat's photograph was named but never arrived.
  ///
  /// Held here rather than inside the strip because the card's DECISION ROW
  /// depends on it: a photograph that fails takes the strip with it and the 3D
  /// square has to appear in its place, one row further down.
  bool _photoMissed = false;

  /// The card and its body as last laid out, and the first note row: the
  /// parts that never scroll are the card less its body, and the body never
  /// shows less than one note.
  double? _cardHeight;
  double? _bodyHeight;
  double? _firstNoteRow;

  void _rememberCard(double height) => _remember(() => _cardHeight = height);
  void _rememberBody(double height) => _remember(() => _bodyHeight = height);
  void _rememberFirstNoteRow(double height) =>
      _remember(() => _firstNoteRow = height);

  void _remember(VoidCallback change) {
    if (mounted) setState(change);
  }

  /// How tall the card may be: its room, or the parts that never scroll and
  /// one note row where the room is less. Until the card has been laid out
  /// once, 72% of the screen, as before.
  double _maxHeight(BuildContext context, bool bodyContent, bool hasNotes) {
    final screen = MediaQuery.sizeOf(context).height *
        seatLayerConfirmCardMaxHeightShare;
    final card = _cardHeight;
    final body = _bodyHeight;
    if (!bodyContent || card == null || body == null) return screen;
    return seatLayerConfirmCardMaxHeight(
      room: widget.maxHeight ??
          SeatLayerConfirmCardRoomScope.maybeOf(context) ??
          screen,
      fixed: card - body,
      firstNoteRow: _firstNoteRow,
      hasNotes: hasNotes,
    );
  }

  /// The photograph is not coming; collapse the strip and hand 3D the row.
  void _dropPhoto() {
    if (mounted && !_photoMissed) setState(() => _photoMissed = true);
  }

  @override
  void didUpdateWidget(covariant SeatLayerConfirmCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seat?.label != widget.seat?.label ||
        oldWidget.mode != widget.mode) {
      _seatKey = null;
      _tierId = widget.seat?.tierId;
      _answered = null;
      _touched = false;
      _added = false;
      _drag = 0;
      _answering = false;
      _photoMissed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (SeatLayerPickerScope.optionsOf(context).readOnly) {
      return const SizedBox.shrink();
    }
    final selection = controller.state.selection;
    final seat = widget.seat ?? (selection.isEmpty ? null : selection.last);
    final map = controller.state.snapshot?.map;
    // The panorama is the seat's own view: it answers the same question this
    // card asks, so the card stands down for it. The 3D venue does not — the
    // buyer is still looking at a seat from outside it — so the card comes
    // back there, in its own dimensions, as soon as the seat is tapped — the
    // scene is already moving toward it, and the web card does not wait.
    final panoramaUp = controller.seatView?.hasContent == true;
    final immersive = !panoramaUp && (map?.isVenue3D ?? false);
    // A seat nobody can take is inert: the layout above already filters one
    // out of the question, and a host composing this card by hand gets the
    // same rule rather than a card asking for a seat that is already gone.
    if (seat == null || panoramaUp) return const SizedBox.shrink();
    if (!controller.mayAskAboutSeat(seat)) return const SizedBox.shrink();
    final seatKey = '${seat.id}\u0000${seat.label}'
        '\u0000${controller.seatQuestion(seat.label)}';
    // A seat of a whole suite stands for all of it: the card names the suite
    // and says its price, and has no ticket type to choose.
    final suite = controller.state.suiteBehind(seat.suite);
    final tiers = suite == null
        ? seat.tiers ?? const <CategoryTier>[]
        : const <CategoryTier>[];
    if (_seatKey != seatKey) {
      _seatKey = seatKey;
      _tierId = seat.tierId ?? tiers.firstOrNull?.id;
      _answered = null;
      _touched = false;
      _added = false;
      _drag = 0;
      _answering = false;
      _photoMissed = false;
      _announceArrival(controller);
    }
    if (seatKey == _answered) return const SizedBox.shrink();
    _tierId ??= seat.tierId ?? tiers.firstOrNull?.id;

    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final layout = theme.layout;
    final options = SeatLayerPickerScope.optionsOf(context);
    final capabilities =
        controller.state.snapshot?.capabilities ?? const <String>{};
    final category = controller.state.categories
        .where((item) => item.key == seat.categoryKey)
        .firstOrNull;
    final selectedPrice = suite == null
        ? seatLayerPickerSelectedPrice(seat, _tierId)
        : suite.price;
    final selectedCurrency =
        suite?.currency ?? seatLayerPickerSelectedCurrency(seat, _tierId);
    final bandName = pickerBandName(suite, category?.label);

    final seatView = widget.showSeatView &&
            options.enableSeatView &&
            capabilities.contains('seatView')
        ? widget.onViewFromSeat ?? controller.openSeatView
        : null;
    // The photograph is offered only where there IS one: an authored upload
    // the runtime named on this seat, on a runtime that says it reports them.
    // A stand-in it could draw for any seat is never offered, and an older
    // runtime that reports nothing is a card with no strip, not a card with an
    // empty frame. The 3D and 360° paths do not depend on any of it.
    final thumbnails = controller.supportsSeatViewThumbnails;
    final thumb = thumbnails ? seat.seatViewThumb : null;
    final realPhoto = seatView != null && thumb != null;
    // The sight line is the runtime's own figure, and it is printed wherever
    // it exists — on the photograph as a pill, and above the rail as a caption
    // when there is no photograph to put it on.
    final sightlineMetres = thumbnails ? seat.sightlineMetres : null;
    final confidence = thumbnails ? seat.seatViewConfidence : null;
    final onConfidence =
        SeatLayerPickerScope.callbacksOf(context).onSeatConfidence;
    final venue3D =
        widget.show3D && options.enable3D && capabilities.contains('venue3d')
            ? widget.onShow3D ?? controller.showSeatIn3D
            : null;
    final cardStyle =
        (theme.styles.confirmCardStyle ?? const SeatLayerSurfaceStyle())
            .merge(widget.style);

    final categoryColor = pickerColor(category?.color) ?? theme.accent;
    final invite = !_touched && !SeatLayerPickerMotion.reduced(context);

    // Everything the organizer has said about this particular seat, in the one
    // order every SeatLayer surface says it: what the seat provides, then what
    // the buyer should know before paying, then the organizer's own sentence.
    final notes = suite == null
        ? seatLayerSeatNotesFor(seat, strings)
        : seatLayerSuiteNotes(suite);
    // A lone tier is guidance, never a fieldset: an exclusive choice between
    // one option is not a choice, and drawing it as one asks for a decision
    // the buyer cannot make.
    final loneTierNote =
        tiers.length == 1 ? tiers.first.buyerMessage?.trim() : null;
    final tierContent = tiers.length > 1 || (loneTierNote?.isNotEmpty ?? false);
    final bodyContent = tierContent || notes.isNotEmpty;
    // Which question this card is asking. In `remove` the seat is already in
    // the cart and stays there — counted, priced and part of the total — until
    // the buyer answers, so nothing here takes it out of the reckoning.
    final removing = widget.mode == SeatLayerConfirmCardMode.remove;
    final primaryLabel =
        pickerConfirmLabel(seat, suite, strings, removing: removing);
    // In the scene the venue is already the picture, so a photo strip has
    // nothing left to stand in for: the one place the buyer has not looked
    // from is the seat itself, and that becomes the card's inspection row.
    final inspectUp = immersive && seatView != null;
    // The passport is a CHIP only where a host can open something; see the
    // teaser below.
    final passportUp = immersive && confidence != null && onConfidence != null;
    final inspectRow = inspectUp || passportUp;
    // No photograph, no strip — so the 3D action takes its place in the
    // decision row. Inside the scene it is hidden: the venue is already on
    // screen and the inspect row carries the view from the seat.
    final show3dSquare =
        !immersive && venue3D != null && !(realPhoto && !_photoMissed);

    // Everything the card is about, as one sentence. A screen reader that
    // walked the drawn card would hear six unlabelled cells — a name, two
    // numbers, a colour swatch, a word and an amount — in the order they are
    // painted. The card is a dialog, so it is NAMED, and the name is the
    // question it is asking: this seat, this category, this price.
    final table = pickerWholeIdentity(seat, suite, strings, inCart: removing);
    final spokenIdentity = strings.seatIdentity(<String>[
      if (suite != null)
        suite.name
      else if (seat.sectionLabel?.trim().isNotEmpty ?? false)
        seat.sectionLabel!.trim(),
      if (table != null)
        for (final (word, value) in table) '$word $value'
      else ...[
        if (seat.rowLabel?.trim().isNotEmpty ?? false)
          '${_IdentityGrid._rowWord(seat, strings)} '
              '${seat.rowLabel!.trim()}',
        '${seatLayerSpokenWord(_IdentityGrid._seatWord(seat, strings))} '
            '${seat.buyerFacingLabel}',
      ],
      if (bandName != null) bandName,
      if (selectedPrice != null)
        pickerMoney(context, selectedPrice, selectedCurrency),
    ]);
    final busy = controller.state.isBusy;
    // The card sizes itself to its content and to the screen less one gutter
    // on each side; whoever places it decides where on the map it sits.
    return Semantics(
      // A dialog, in every sense a native platform has one: it names itself,
      // it owns the focus while it is up, and the map behind it is hidden
      // (the composition's own BlockSemantics does that half).
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: spokenIdentity,
      // Both answers, reachable without hunting for the buttons. A rotor
      // action is how a screen-reader buyer says yes or no to a card they
      // have just been read.
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: primaryLabel): () {
          if (!busy) ignorePickerAction(_answer(controller, seat));
        },
        CustomSemanticsAction(label: strings.cancel): () {
          if (!busy) ignorePickerAction(_cancel(controller, seat));
        },
      },
      child: SeatLayerTypeScale.card(
        child: FocusTraversalGroup(
          // Add seat first, Cancel second: the focus lands on the answer the
          // card exists to collect, not on the way out of it. Drawn order is
          // the other way round — Cancel is the narrow box on the left — and
          // the two orders are allowed to disagree.
          policy: OrderedTraversalPolicy(),
          child: FocusScope(
            autofocus: true,
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: layout.confirmCardGutter),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    // The scene gives the card its own width: there is no map legend
                    // to read around it, and the seat's own name is longer once the
                    // buyer is inside the venue looking at it.
                    maxWidth: immersive
                        ? SeatLayerSizeTokens.confirmCardImmersiveMaxWidth
                        : layout.confirmCardMaxWidth,
                    maxHeight: _maxHeight(
                      context,
                      bodyContent,
                      notes.isNotEmpty,
                    ),
                  ),
                  child: Listener(
                    onPointerDown: (_) => _endInvite(),
                    // Pushing the card down is the third answer, and the one a thumb
                    // reaches first. It follows the finger exactly as far as the
                    // threshold and then goes stiff, so the resistance itself says
                    // the card is already far enough to let go of. The follow is
                    // direct manipulation rather than decoration, so reduced motion
                    // leaves it alone — what it does drop is the theatre after it.
                    child: GestureDetector(
                      onVerticalDragUpdate: controller.state.isBusy
                          ? null
                          : (details) =>
                              setState(() => _drag += details.delta.dy),
                      onVerticalDragEnd: controller.state.isBusy
                          ? null
                          : (details) => _settleDrag(
                                controller,
                                seat,
                                (details.primaryVelocity ?? 0).toDouble(),
                              ),
                      child: Transform.translate(
                        offset: Offset(0, _rubberBand(_drag)),
                        child: _CardSurface(
                          style: cardStyle,
                          onHeight: _rememberCard,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _IdentityGrid(
                                seat: seat,
                                suite: suite,
                                immersive: immersive,
                                inCart: removing,
                              ),
                              // The band is the category speaking for itself:
                              // its colour, its name and what it costs — and
                              // nothing else. Without a category there is
                              // nothing for it to say, and a price with no
                              // name beside it belongs nowhere on this card.
                              if (bandName != null)
                                _CategoryBand(
                                  name: bandName,
                                  color: categoryColor,
                                  price: selectedPrice,
                                  currency: selectedCurrency,
                                  immersive: immersive,
                                ),
                              // The picture is what `View from here` opens, so
                              // the strip is drawn full-bleed only where that
                              // action AND a real photograph exist; 3D rides
                              // its far corner. With no photograph there is
                              // nothing for a strip to stand in for, so the
                              // card spends no height on one at all and the 3D
                              // way in moves into the decision row below.
                              if (!immersive && realPhoto)
                                _PhotoSlot(
                                  thumb: thumb,
                                  missed: _photoMissed,
                                  sightlineMetres: sightlineMetres,
                                  onMissed: _dropPhoto,
                                  onViewFromSeat: controller.state.isBusy
                                      ? null
                                      : () => _inspect(seat, seatView),
                                  onShow3D:
                                      venue3D == null || controller.state.isBusy
                                          ? null
                                          : () => _inspect(seat, venue3D),
                                ),
                              // The notes are BANDS, and they sit directly
                              // under the category band: below the tier
                              // chooser they read as a footnote to the price
                              // list rather than as facts about the seat. So
                              // the body owns no padding of its own — the
                              // bands reach both edges and the tier chooser
                              // carries the card's gutter itself.
                              if (bodyContent)
                                Flexible(
                                  child: SeatLayerHeightReporter(
                                    onHeight: _rememberBody,
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          SeatLayerFirstNoteRowListener(
                                            onHeight: _rememberFirstNoteRow,
                                            child: SeatLayerSeatNotes(
                                              rows: notes,
                                            ),
                                          ),
                                          if (tierContent)
                                            Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                10,
                                                notes.isEmpty ? 8 : 10,
                                                10,
                                                0,
                                              ),
                                              child: tiers.length > 1
                                                  ? _TierPicker(
                                                      tiers: tiers,
                                                      currency:
                                                          seat.currency ?? 'USD',
                                                      selectedId: _tierId,
                                                      enabled: !controller
                                                          .state.isBusy,
                                                      onSelected: (id) =>
                                                          setState(
                                                              () => _tierId = id),
                                                    )
                                                  : _TierNote(
                                                      note: loneTierNote!,
                                                    ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              // A disclosure with nowhere to open stays the
                              // teaser it has always been: the headline and
                              // the detail ARE the information, and a chip
                              // saying only `Passport` beside a dead target
                              // would say nothing and do nothing.
                              if (immersive &&
                                  confidence != null &&
                                  onConfidence == null)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: _ConfidenceTeaser(
                                    disclosure: confidence,
                                    onOpen: null,
                                  ),
                                ),
                              // ONE inspection row. The passport and the view
                              // from the seat used to be two 44 pt rows above
                              // the two answers, over the very section the
                              // buyer had just flown into. They are compact
                              // chips on one 40 pt line now.
                              if (inspectRow)
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    10,
                                    bodyContent
                                        ? SeatLayerSizeTokens
                                            .confirmImmersiveInspectGap
                                        : SeatLayerSizeTokens
                                                .confirmImmersiveBodyTop +
                                            SeatLayerSizeTokens
                                                .confirmImmersiveInspectGap,
                                    10,
                                    0,
                                  ),
                                  child: _InspectionRow(
                                    onPassport: passportUp
                                        ? () => onConfidence(seat, confidence)
                                        : null,
                                    onViewFromSeat:
                                        !inspectUp || controller.state.isBusy
                                            ? null
                                            : () => _inspect(seat, seatView),
                                  ),
                                ),
                              // The two answers are boxes of their own inside the
                              // card's gutter, not a bar fused to its bottom edge: a
                              // corner-to-corner fill reads as the card's frame, not
                              // as a thing to press.
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  10,
                                  immersive
                                      ? (bodyContent || inspectUp
                                          ? SeatLayerSizeTokens
                                              .confirmImmersiveActionGap
                                          : SeatLayerSizeTokens
                                              .confirmImmersiveBodyTop)
                                      : (bodyContent ? 10 : 8),
                                  10,
                                  immersive
                                      ? SeatLayerSizeTokens
                                          .confirmImmersiveBodyBottom
                                      : 10,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    // Forty-four points of answer at the platform's default,
                                    // and proportionally more once the buyer has scaled their
                                    // text up: a fixed box would clip the word the whole card
                                    // exists to offer. It stays a HEIGHT rather than a minimum
                                    // because the button paints its arrival sweep in a Stack,
                                    // which has no intrinsic height.
                                    final height = seatLayerScaledExtent(
                                      context,
                                      layout.confirmActionHeight,
                                      max: SeatLayerTypeScaleTokens.card,
                                    );
                                    // With no photograph to ride, the 3D way in is a square in
                                    // front of the two answers: still one tap away, and it
                                    // costs the card no row of its own.
                                    final square = show3dSquare
                                        ? FocusTraversalOrder(
                                            order: const NumericFocusOrder(3),
                                            child: _See3dSquare(
                                              onPressed: controller.state.isBusy
                                                  ? null
                                                  : () => _inspect(seat, venue3D),
                                            ),
                                          )
                                        : null;
                                    final cancel = FocusTraversalOrder(
                                      order: const NumericFocusOrder(2),
                                      child: _CancelButton(
                                        label: strings.cancel,
                                        style: theme.styles.secondaryButtonStyle,
                                        onPressed: controller.state.isBusy
                                            ? null
                                            : () => _cancel(controller, seat),
                                      ),
                                    );
                                    final primary = FocusTraversalOrder(
                                      order: const NumericFocusOrder(1),
                                      child: _AddSeatButton(
                                        label: _added ? strings.added : primaryLabel,
                                        added: _added,
                                        destructive: removing,
                                        invite: invite,
                                        onInviteEnd: _endInvite,
                                        style: theme.styles.primaryButtonStyle,
                                        onPressed: controller.state.isBusy
                                            ? null
                                            : () => _answer(controller, seat),
                                      ),
                                    );
                                    final answers = seatLayerAnswerLayout(
                                      available: constraints.maxWidth,
                                      reservedFor3d: square == null
                                          ? 0
                                          : _see3dSide(context) + seatLayerAnswerGap,
                                      cancelLabel: _answerLabelWidth(
                                        context,
                                        strings.cancel,
                                        theme.styles.secondaryButtonStyle,
                                      ),
                                      // The wider of the question and its receipt, so the
                                      // row does not change shape under the press.
                                      primaryLabel: math.max(
                                        _answerLabelWidth(
                                          context,
                                          primaryLabel,
                                          theme.styles.primaryButtonStyle,
                                        ),
                                        _answerLabelWidth(
                                          context,
                                          strings.added,
                                          theme.styles.primaryButtonStyle,
                                        ),
                                      ),
                                    );
                                    if (answers.stacked) {
                                      // The primary answer on top at full width, then the way
                                      // out with the 3D square in front of it.
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          SizedBox(height: height, child: primary),
                                          const SizedBox(height: seatLayerAnswerGap),
                                          SizedBox(
                                            height: height,
                                            child: Row(
                                              children: [
                                                if (square != null) ...[
                                                  square,
                                                  const SizedBox(width: seatLayerAnswerGap),
                                                ],
                                                Expanded(child: cancel),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    }
                                    // Just over a third to leave, the rest to accept: the two
                                    // answers are not equally likely, and the card should not
                                    // pretend that they are. Cancel takes more where its own
                                    // word needs it.
                                    return SizedBox(
                                      height: height,
                                      child: Row(
                                        children: [
                                          if (square != null) ...[
                                            square,
                                            const SizedBox(width: seatLayerAnswerGap),
                                          ],
                                          SizedBox(width: answers.cancelWidth, child: cancel),
                                          const SizedBox(width: seatLayerAnswerGap),
                                          Expanded(child: primary),
                                        ],
                                      ),
                                    );
                                  },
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
          ),
        ),
      ),
    );
  }

  /// The 3D square's side, as `_See3dSquare` draws it.
  double _see3dSide(BuildContext context) => seatLayerScaledExtent(
        context,
        SeatLayerSizeTokens.minimumHitTarget,
        max: SeatLayerTypeScaleTokens.card,
      );

  /// How wide an answer's word draws, at the card's text size.
  double _answerLabelWidth(
    BuildContext context,
    String label,
    ButtonStyle? style,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context)
            .style
            .merge(_answerLabelStyle(context, style)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// Take the card down for the [question] that was answered.
  void _dismiss(String? question) {
    if (mounted) setState(() => _answered = question);
  }

  /// A light cue the first time this card asks about a seat.
  ///
  /// Fired after the frame that put it on screen rather than during it: a
  /// build is not the place for a side effect, and a card that buzzes before
  /// it is drawn is answering a tap the buyer cannot see the result of yet.
  void _announceArrival(SeatLayerPickerController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.emitHaptic(PickerHapticCue.cardArrived);
    });
  }

  /// How far the card actually moves when it has been pushed [drag] points.
  ///
  /// One to one until the card is far enough down to let go of, and a third
  /// of that afterwards. Upward it barely moves at all: there is nothing above
  /// the card to drag it towards.
  static double _rubberBand(double drag) {
    if (drag <= 0) return drag / 6;
    if (drag <= _dismissDrag) return drag;
    return _dismissDrag + ((drag - _dismissDrag) / 3);
  }

  /// The buyer let go: either the card leaves, or it springs back.
  void _settleDrag(
    SeatLayerPickerController controller,
    SelectedSeat seat,
    double velocity,
  ) {
    if (_drag >= _dismissDrag || velocity >= _dismissVelocity) {
      unawaited(_cancel(controller, seat));
      return;
    }
    setState(() => _drag = 0);
  }

  /// The card's primary answer, whichever question it is asking.
  Future<void> _answer(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) =>
      widget.mode == SeatLayerConfirmCardMode.remove
          ? _remove(controller, seat)
          : _confirm(controller, seat);

  /// Take back a seat the buyer had already added.
  ///
  /// The mirror of [_confirm], and deliberately plainer: there is no sweep to
  /// wait for and nothing to fly to the tray, so the state change and the
  /// card's departure happen on the same press. The removal itself is the
  /// SAME path the cart's own ✕ takes — this only puts a card in front of it.
  Future<void> _remove(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) async {
    if (_answering) return;
    _answering = true;
    final question = _seatKey;
    controller.emitHaptic(PickerHapticCue.ticketRemoved);
    try {
      if (widget.onConfirm != null) {
        await widget.onConfirm!(seat);
      } else {
        await controller.removeObject(seat.label);
      }
      _dismiss(question);
    } catch (_) {
      // The controller keeps the typed failure in picker state for native UI.
      // The card stays, so the answer must be offerable again.
      _answering = false;
      if (mounted) setState(() => _drag = 0);
    }
  }

  Future<void> _confirm(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) async {
    if (_answering) return;
    _answering = true;
    final question = _seatKey;
    // The tap that put the seat on the map earned the policy's light click;
    // this is a different moment and a heavier one, because it is the press
    // that decides what the buyer is going to pay for.
    controller.emitHaptic(PickerHapticCue.seatConfirmed);
    final origin = _cardCentre();
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    final reduced = SeatLayerPickerMotion.reduced(context);
    try {
      var taken = seat;
      if (seat.suite == null && _tierId != null && _tierId != seat.tierId) {
        await controller.setSeatTier(seat.id, _tierId);
        // The host hears of the seat with the type just chosen, and its price.
        taken = pickerSeatNow(controller.value.selection, seat);
      }
      await widget.onConfirm?.call(taken);
      callbacks.onSeatSelected?.call(taken);
      if (!mounted) return;
      // The facts never wait for the picture: the ticket is in the cart and
      // the peek total has already changed by the time the button admits it.
      if (!reduced) {
        setState(() => _added = true);
        await Future<void>.delayed(SeatLayerPickerMotion.pressSweep);
        if (!mounted) return;
      }
      _flyToPeek(origin, seat, controller);
      _dismiss(question);
    } catch (_) {
      // The controller keeps the typed failure in picker state for native UI.
      // The card stays, so the answer must be offerable again.
      _answering = false;
    }
  }

  Future<void> _inspect(
    SelectedSeat seat,
    FutureOr<void> Function(SelectedSeat seat) action,
  ) async {
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    try {
      await action(seat);
      // The card stays put until the runtime has actually mounted the
      // immersive surface: removing it first lets the tail of the same iOS
      // tap reach the WebView and select a seat underneath.
      callbacks.onSeatViewOpened?.call(seat);
    } catch (_) {
      // A controller-backed action already published a typed picker error.
    }
  }

  Future<void> _cancel(
    SeatLayerPickerController controller,
    SelectedSeat seat,
  ) async {
    if (_answering) return;
    _answering = true;
    final question = _seatKey;
    // A tick, not an impact: giving a seat back is the buyer changing their
    // mind, and nothing about that is worth a thump.
    controller.emitHaptic(PickerHapticCue.cardCancelled);
    try {
      if (widget.onCancel != null) {
        await widget.onCancel!(seat);
      } else if (widget.mode == SeatLayerConfirmCardMode.remove) {
        // CANCEL MEANS "LEAVE IT AS IT WAS", and what that is depends on which
        // question was asked. Cancelling an add drops the candidate;
        // cancelling a remove keeps the seat the buyer already has. The push
        // down and the tap outside both land here, so every door out of this
        // card agrees — a stray press must never empty someone's cart.
        controller.dismissSeatRemoval();
      } else {
        await controller.removeObject(seat.label);
      }
      _dismiss(question);
    } catch (_) {
      // The controller keeps the typed failure in picker state for native UI.
      _answering = false;
      if (mounted) setState(() => _drag = 0);
    }
  }

  Offset? _cardCentre() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  /// Send the seat itself from the card to the peek summary.
  ///
  /// A labelled chip in the category's own colour, not an anonymous dot: it
  /// says which ticket went where, which is the one thing a card that closes
  /// cannot say by closing. Skipped entirely under reduced motion — an
  /// indicator that appears and vanishes in the same frame is just a flicker.
  bool _flyToPeek(
    Offset? from,
    SelectedSeat seat,
    SeatLayerPickerController controller,
  ) {
    if (from == null || SeatLayerPickerMotion.reduced(context)) return false;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return false;
    final screen = MediaQuery.sizeOf(context);
    final theme = seatLayerPickerThemeOf(context);
    final category = controller.state.categories
        .where((item) => item.key == seat.categoryKey)
        .firstOrNull;
    final to = Offset(screen.width / 2, screen.height - _peekAim);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _FlyingSeat(
        from: from,
        to: to,
        color: pickerColor(category?.color) ?? theme.accent,
        label: seat.suite?.name ?? seat.buyerFacingLabel,
        fontFamily: theme.fontFamily,
        onDone: () {
          entry.remove();
          // The landing is the chip's to call: the count swells and the map
          // pulls back only now (web 0.84.1).
          controller.endCartLanding();
        },
      ),
    );
    controller.beginCartLanding();
    overlay.insert(entry);
    return true;
  }
}

/// How much of the decision row the quiet answer takes.
///
/// The web picker's `flex:0 0 34%`. Not a half, because the two answers are
/// not equally likely; not a third, because `Cancel` still has to read as a
/// button rather than as a margin.
const double _cancelShare = .34;

/// How far above the foot of the screen the flying chip aims.
///
/// The collapsed sheet's summary line is what the ticket has just changed, so
/// that is where the chip lands.
const double _peekAim = 24;

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
