/// The seat card: what it says about a seat, or about several beside each
/// other, and what happens to the buyer's answer. Not exported.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_buyer_asset_loader.dart';
import 'picker_haptics.dart';
import 'picker_internal.dart';
import 'picker_models.dart';
import 'picker_money.dart';
import 'picker_motion.dart';
import 'picker_places_card.dart';
import 'picker_seat_card_options.dart';
import 'picker_seat_card_parts.dart';
import 'picker_seat_card_placement.dart';
import 'picker_seat_card_primary.dart';
import 'picker_seat_card_shell.dart';
import 'picker_seat_card_view.dart';
import 'picker_seat_card_words.dart';
import 'picker_seat_identity.dart';
import 'picker_seat_notes.dart';
import 'picker_seat_still.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_suites.dart';
import 'picker_table_party.dart';
import 'picker_ticket_tiers.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// What a host or the picker does with the seat of a card.
typedef PickerSeatAction = FutureOr<void> Function(SelectedSeat seat);

/// How far above the foot of the screen the flying chip lands where the cart's
/// own words can not be measured: about where a collapsed cart has its line.
const double _peekAim = 24;

/// The card about [seat]. A card about another seat, or another question about
/// this one, has another key: see [PickerSeatCard.keyFor].
class PickerSeatCard extends StatefulWidget {
  /// Asks about [seat].
  const PickerSeatCard({
    super.key,
    required this.seat,
    this.mode = SeatLayerConfirmCardMode.add,
    this.wide = false,
    this.hidden = false,
    this.onConfirm,
    this.onCancel,
    this.onViewFromSeat,
    this.onShow3D,
    this.style,
    this.maxHeight,
    this.asksForGuests = true,
  });

  /// The seat that was pressed.
  final SelectedSeat seat;

  /// Which question the card asks.
  final SeatLayerConfirmCardMode mode;

  /// Whether it is the wide layout's card: no touch of the phone's own, and no
  /// chip that flies to a cart at the foot.
  final bool wide;

  /// Whether the card stands down for the view from the seat, and is back with
  /// everything the buyer chose on it afterwards.
  final bool hidden;

  /// Called after the buyer accepts, once for each seat.
  final PickerSeatAction? onConfirm;

  /// Takes the place of giving the seat back.
  final PickerSeatAction? onCancel;

  /// Opens the view from the seat; null where there is none.
  final PickerSeatAction? onViewFromSeat;

  /// Goes to the seat in 3D; null where there is none.
  final PickerSeatAction? onShow3D;

  /// The host's own surface for this card.
  final SeatLayerSurfaceStyle? style;

  /// The room a layout of the host's own gives the card.
  final double? maxHeight;

  /// Whether the card asks for the guests at a table; the host does otherwise.
  final bool asksForGuests;

  /// Names the question a card about [seat] asks now.
  static Key keyFor(
    SeatLayerPickerController controller,
    SelectedSeat seat,
    SeatLayerConfirmCardMode mode,
  ) =>
      ValueKey<(String, String, int, SeatLayerConfirmCardMode)>((
        seat.id,
        seat.label,
        controller.seatQuestion(seat.label),
        mode,
      ));

  @override
  State<PickerSeatCard> createState() => _PickerSeatCardState();
}

class _PickerSeatCardState extends State<PickerSeatCard> {
  /// The ticket type the buyer chose on this card.
  String? _chosenTier;

  /// How many guests the buyer has set for the table, which may not be drawn
  /// yet.
  int? _guests;

  /// How many the cart had the table for when the buyer answered. The page
  /// changes that before the card is gone.
  int? _had;

  /// The pictures this card has had, and those it could not have, by where
  /// they come from.
  final Map<String, Uint8List> _pictures = <String, Uint8List>{};
  final Set<String> _missing = <String>{};

  /// Whether the press has been committed and the button says "Added".
  bool _added = false;

  /// What the card asked about when it was pressed. It says that until it is
  /// gone: the page has let go of the seats beside the pressed one by then.
  ({List<SelectedSeat> seats, SeatLayerSeatsTogether? together})? _answered;

  /// Whether an answer is on its way, so that a second one is ignored: a push
  /// and a press can land in the same frame.
  bool _answering = false;

  /// Whether the card has been answered, and what it said then.
  bool _done = false;
  Widget? _last;

  bool get _removing => widget.mode == SeatLayerConfirmCardMode.remove;

  @override
  void initState() {
    super.initState();
    if (widget.wide) return;
    // After the frame that shows the card: a phone that buzzes before it
    // answers a tap whose result nobody can see yet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.emitHaptic(PickerHapticCue.cardArrived);
    });
  }

  SeatLayerPickerController get _controller =>
      SeatLayerPickerScope.controllerOf(context);

  /// Every seat the card asks about, the pressed one first.
  List<SelectedSeat> _seats(SeatLayerPickerController controller) =>
      _answered?.seats ??
      controller.askedAbout(widget.seat, removing: _removing);

  /// How many guests the cart has the table for.
  int? _inCart(SeatLayerPickerController controller) =>
      _had ??
      controller.value.cartLines
          .where((line) => line.label == widget.seat.label)
          .firstOrNull
          ?.quantity ??
      controller.seatNow(widget.seat).quantity;

  /// The guests that the buyer may ask for at the table, or null where the card
  /// is about something else or there is only one number.
  PickerPartyRange? _party(SeatLayerPickerController controller) =>
      widget.asksForGuests
          ? controller.partyOf(controller.seatNow(widget.seat))
          : null;

  /// How many guests the card is about: those the buyer has set, or else those
  /// the table has.
  int _guestsAt(SeatLayerPickerController controller, PickerPartyRange? party) {
    final seat = controller.seatNow(widget.seat);
    final own =
        (_removing ? _inCart(controller) : null) ?? pickerGuestsOf(seat);
    return party == null
        ? own
        : (_guests ?? own).clamp(party.least, party.most);
  }

  void _stepGuests(SeatLayerPickerController controller, int by) {
    final party = _party(controller);
    if (party == null || _answering) return;
    setState(
      () => _guests =
          (_guestsAt(controller, party) + by).clamp(party.least, party.most),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The layout takes an answered card away in its own time, as it was. In a
    // host's own layout nobody does.
    if (_done) {
      return SeatLayerConfirmCardRoomScope.maybeOf(context) == null
          ? const SizedBox.shrink()
          : _last ?? const SizedBox.shrink();
    }
    if (widget.hidden) return const SizedBox.shrink();
    return _last = _card(context);
  }

  Widget _card(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final shows = SeatLayerPickerScope.optionsOf(context).seatCard;
    final state = controller.state;
    final map = state.snapshot?.map;
    final immersive = map?.isVenue3D ?? false;
    // Another ticket on its way out of the cart doesn't keep this one in it:
    // the answer waits its turn.
    final busy = state.isBusy &&
        (_answering ||
            !_removing ||
            state.busyAction != SeatLayerPickerBusyAction.removingCartLine);
    final seat = widget.seat;
    final seats = _seats(controller);
    // A seat of a whole suite stands for all of it: the card names the suite
    // and says its price, and has no ticket type to choose. Neither has a
    // ticket in the cart: its type is said with where it is.
    final suite = state.suiteBehind(seat.suite);
    final tiers = suite == null && !_removing
        ? seat.tiers ?? const <CategoryTier>[]
        : const <CategoryTier>[];
    final tierId = _chosenTier ?? seat.tierId ?? tiers.firstOrNull?.id;
    final category = state.categories
        .where((item) => item.key == seat.categoryKey)
        .firstOrNull;
    final names = pickerSeatCardNames(
      context,
      seats,
      suite: suite,
      category:
          shows.showCategory ? pickerBandName(suite, category?.label) : null,
      inCart: _removing,
    );

    final table = suite == null && pickerIsWholeTable(seat);
    final party = table ? _party(controller) : null;
    final guests = table ? _guestsAt(controller, party) : 1;
    if (party != null) controller.setGuestsAsked(seat.id, guests);
    // A table in the cart whose guests can be changed is kept with the card's
    // own button, and leaves with a second one.
    final keeps = _removing && party != null;
    final prices = <double?>[
      if (suite != null)
        suite.price
      else
        for (final one in seats)
          // A table that is sold as one costs its price for each guest.
          for (var guest = 0; guest < guests; guest++)
            seatLayerPickerSelectedPrice(one, tierId),
    ];
    final currency =
        suite?.currency ?? seatLayerPickerSelectedCurrency(seat, tierId);
    final priced = shows.showPrice && !prices.contains(null);
    final price = !priced
        ? null
        : pickerMoney(
            context,
            prices.fold<double>(0, (sum, price) => sum + price!),
            currency,
          );
    final each = priced &&
            prices.length > 1 &&
            prices.every((price) => price == prices.first)
        ? strings.priceEach(pickerMoney(context, prices.first!, currency))
        : null;

    final notes = suite == null
        ? seatLayerSeatNotesFor(
            seat,
            strings,
            showEntrance: shows.showEntrance,
          )
        : seatLayerSuiteNotes(suite);
    final resale = suite == null
        ? seatLayerResaleNote(seats.first, seats.length, strings)
        : null;
    final hasTiers =
        tiers.length > 1 || PickerCardTiers.loneNote(tiers, strings) != null;
    final together = _removing || !shows.showSeatsTogether
        ? null
        : _answered?.together ?? controller.togetherOn(seat);
    final own = _ownWords(shows);
    final thumbnails = controller.supportsSeatViewThumbnails;
    // It says how the 3D model was made, so it is said where the model is.
    final confidence = thumbnails && immersive ? seat.seatViewConfidence : null;
    final onConfidence =
        SeatLayerPickerScope.callbacksOf(context).onSeatConfidence;

    final look = _look(
      strings,
      immersive: immersive,
      seated: immersive && map?.view3DTargetSeatId == seat.id,
      busy: busy,
    );
    final view = _view(
      controller,
      immersive: immersive,
      seated: immersive && map?.view3DTargetSeatId == seat.id,
      whole: suite != null,
      shown: shows.showView,
      look: look,
      busy: busy,
    );

    final label = seats.length > 1
        ? _removing
            ? strings.removeSeats(seats.length)
            : strings.addSeats(seats.length)
        : table
            ? _tableAnswer(controller, party, guests, strings)
            : pickerConfirmLabel(seat, suite, strings, removing: _removing);
    return PickerCardShell(
      wide: widget.wide,
      overMap: !immersive,
      maxHeight: widget.maxHeight,
      style: (theme.styles.confirmCardStyle ?? const SeatLayerSurfaceStyle())
          .merge(widget.style),
      // One sentence instead of a name, a colour, a word and an amount: this
      // seat, there, at this price.
      spoken: strings.seatIdentity(<String>[
        names.title,
        if (names.place.isNotEmpty) names.place,
        if (price != null) price,
      ]),
      acts: <PickerCardAct>[
        (
          label: label,
          act: () {
            if (!busy) unawaited(_answer(controller));
          },
        ),
        if (keeps)
          (
            label: strings.removeTable,
            act: () {
              if (!busy) unawaited(_remove(controller));
            },
          ),
        (
          label: strings.cancel,
          act: () {
            if (!busy) unawaited(_close(controller));
          },
        ),
      ],
      onClose: busy ? null : () => _close(controller),
      head: (besideClose) => PickerSeatCardHead(
        names: names,
        color: !shows.showCategory
            ? null
            : pickerColor(category?.color) ?? theme.accent,
        price: price,
        each: each,
        besideClose: besideClose,
      ),
      parts: <Widget>[
        if (resale != null || notes.isNotEmpty)
          SeatLayerSeatNotes(
            rows: <SeatLayerSeatNote>[if (resale != null) resale, ...notes],
          ),
        if (hasTiers)
          PickerCardTiers(
            categoryKey: seat.categoryKey,
            tiers: tiers,
            currency: seat.currency ?? 'USD',
            selectedId: tierId,
            showPrice: shows.showPrice,
            onSelected: busy ? null : (id) => setState(() => _chosenTier = id),
          ),
        if (confidence != null)
          PickerCardBox(
            title: confidence.headline,
            detail: confidence.modeledTarget ?? confidence.reality,
            // Without a host to open it the passport is a sentence, and no
            // button.
            trailing: onConfidence == null ? null : strings.passport,
            onPressed: onConfidence == null
                ? null
                : () => onConfidence(seat, confidence),
          ),
        if (own.isNotEmpty)
          PickerCardBox(title: own.first, detail: own.skip(1).firstOrNull),
        if (table &&
            party == null &&
            (widget.asksForGuests || !pickerIsPartyTable(seat)))
          PickerCardBox(
            title: strings.wholeTable,
            detail: strings.wholeTableNote(strings.guestCount(guests)),
          ),
        if (party != null)
          PickerCardCountRow(
            title: strings.guestsWord,
            detail: pickerPartyDetail(
              guests,
              party,
              state.snapshot?.maxSelection,
              strings,
            ),
            fewer: strings.fewerGuests,
            more: strings.moreGuests,
            count: guests,
            least: party.least,
            most: party.most,
            // Off, and still there, where the order leaves no room for more.
            steps: true,
            onStep: busy ? null : (by) => _stepGuests(controller, by),
          ),
        if (together != null && together.most > 1 && !together.whole)
          PickerCardCountRow(
            title: strings.seatsTogether,
            fewer: strings.fewerSeats,
            more: strings.moreSeats,
            count: controller.askedSeats ?? seats.length,
            most: together.most,
            onStep: _answering
                ? null
                : (by) => controller.stepSeatsTogether(seat, by),
          ),
      ],
      look: look,
      other: !keeps
          ? null
          : (
              icon: null,
              label: strings.removeTable,
              name: strings.removeTable,
              onPressed: busy ? null : () => unawaited(_remove(controller)),
            ),
      view: view,
      answerLabels: keeps
          // The widest words, so that a step does not move the two buttons.
          ? <String>[
              <String>[
                for (final count in <int>[party.least, party.most])
                  for (final had in <int?>[null, count])
                    pickerPartyChangeWords(count, had, strings),
              ].reduce((a, b) => b.length > a.length ? b : a),
            ]
          : <String>[label, strings.added],
      answer: PickerSeatCardPrimary(
        label: _added ? strings.added : label,
        added: _added,
        quiet: _removing && !keeps,
        style: theme.styles.primaryButtonStyle,
        // The answer itself keeps the picker busy, and the button its look.
        onPressed:
            busy && !_answering ? null : () => unawaited(_answer(controller)),
      ),
    );
  }

  /// What the button says about a table that is sold as one.
  String _tableAnswer(
    SeatLayerPickerController controller,
    PickerPartyRange? party,
    int guests,
    SeatLayerPickerStrings strings,
  ) {
    if (_removing) {
      return party == null
          ? strings.removeTable
          : pickerPartyChangeWords(guests, _inCart(controller), strings);
    }
    return party == null ? strings.addTable : strings.addTableFor(guests);
  }

  /// The host's own words for the card. One that fails is a card without them.
  List<String> _ownWords(SeatLayerSeatCardOptions shows) {
    try {
      return pickerOwnWords(shows.text?.call(widget.seat, widget.mode));
    } catch (error) {
      debugPrint(
        '[SeatLayer] `seatCard.text` failed; the seat card goes without it. '
        '$error',
      );
      return const <String>[];
    }
  }

  /// The one way to look first: around the seat in 3D, or the view from it.
  PickerCardLook? _look(
    SeatLayerPickerStrings strings, {
    required bool immersive,
    required bool seated,
    required bool busy,
  }) {
    final around = widget.onShow3D;
    if (around != null && !seated) {
      return (
        icon: Icons.view_in_ar_outlined,
        label: strings.lookAround,
        name: strings.lookAround,
        onPressed: busy ? null : () => unawaited(_inspect(around)),
      );
    }
    final view = widget.onViewFromSeat;
    // On the phone's map the view is offered only where the venue has a
    // photograph of it.
    if (view == null ||
        !(immersive || widget.wide || widget.seat.seatViewThumb != null)) {
      return null;
    }
    return (
      icon: Icons.visibility_outlined,
      label: strings.viewFromHere,
      name: strings.viewFromThisSeat,
      onPressed: busy ? null : () => unawaited(_inspect(view)),
    );
  }

  /// The view on top: the venue's own photograph of it, or else the picture
  /// the map draws. A buyer who already looks from the seat has the view
  /// itself.
  Widget? _view(
    SeatLayerPickerController controller, {
    required bool immersive,
    required bool seated,
    required bool whole,
    required bool shown,
    required PickerCardLook? look,
    required bool busy,
  }) {
    final seatView = widget.onViewFromSeat;
    if (!shown || seated || seatView == null) return null;
    final seat = widget.seat;
    final thumb = controller.supportsSeatViewThumbnails && !(whole && immersive)
        ? seat.seatViewThumb
        : null;
    if (thumb != null && !_missing.contains(thumb.reference)) {
      return _frame(
        source: thumb.reference,
        load: () => controller.assetLoader.load(thumb.reference),
        look: look,
        sightline: seat.sightlineMetres,
        onPressed: busy ? null : () => unawaited(_inspect(seatView)),
      );
    }
    const drawn = 'drawn';
    final draws = immersive
        ? controller.supportsSeatStill
        : controller.supportsSeatStillOnMap;
    if (whole ||
        widget.onShow3D == null ||
        !draws ||
        _missing.contains(drawn)) {
      return null;
    }
    return _frame(
      source: drawn,
      load: () => controller.seatStill(seat.id),
      look: look,
      onPressed: look?.onPressed,
    );
  }

  Widget _frame({
    required String source,
    required Future<Uint8List?> Function() load,
    required PickerCardLook? look,
    required VoidCallback? onPressed,
    double? sightline,
  }) =>
      PickerSeatCardView(
        key: ValueKey<String>(source),
        known: _pictures[source],
        load: load,
        onLoaded: (bytes) => setState(() => _pictures[source] = bytes),
        onMissed: () => setState(() => _missing.add(source)),
        onPressed: onPressed,
        look: look,
        sightline: sightline,
      );

  void _finish() {
    if (mounted) setState(() => _done = true);
  }

  Future<void> _answer(SeatLayerPickerController controller) =>
      controller.whileAnswering(
        () => !_removing
            ? _add(controller)
            : _party(controller) == null
                ? _remove(controller)
                : _keep(controller),
      );

  /// Leaves the table in the cart, for as many guests as the card says now.
  Future<void> _keep(SeatLayerPickerController controller) async {
    if (_answering) return;
    _answering = true;
    if (!widget.wide) controller.emitHaptic(PickerHapticCue.seatConfirmed);
    final guests = _guestsAt(controller, _party(controller));
    _had = _inCart(controller);
    try {
      if (guests != _had) {
        await controller.setTableQuantity(
          label: widget.seat.label,
          quantity: guests,
        );
      }
      await _leaveInCart(controller);
      _finish();
    } catch (_) {
      // The controller has told the buyer why. The card keeps the number.
      _answering = false;
      _had = null;
    }
  }

  /// Puts the question about a seat in the cart away; the seat stays there.
  Future<void> _leaveInCart(SeatLayerPickerController controller) async {
    if (widget.onCancel case final cancel?) {
      await cancel(widget.seat);
    } else {
      controller.dismissSeatRemoval();
    }
  }

  Future<void> _remove(SeatLayerPickerController controller) async {
    if (_answering) return;
    _answering = true;
    if (!widget.wide) controller.emitHaptic(PickerHapticCue.ticketRemoved);
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    // Read before the seat goes: seats that are sold only together leave
    // together, and the host hears of each, as from the cart's ✕.
    final leaving = seatLayerSoldTogether(
      controller.value.selection,
      widget.seat,
    );
    try {
      if (widget.onConfirm case final confirm?) {
        await confirm(widget.seat);
      } else {
        await controller.removeObject(widget.seat.label);
      }
      for (final gone in leaving) {
        callbacks.onSeatRemoved?.call(gone.label);
      }
      _finish();
    } catch (_) {
      // The controller has told the buyer why. The card stays to be answered.
      _answering = false;
    }
  }

  Future<void> _add(SeatLayerPickerController controller) async {
    if (_answering) return;
    _answering = true;
    if (!widget.wide) controller.emitHaptic(PickerHapticCue.seatConfirmed);
    final box = context.findRenderObject();
    final from = box is RenderBox && box.hasSize
        ? box.localToGlobal(box.size.center(Offset.zero))
        : null;
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    final still = SeatLayerPickerMotion.reduced(context);
    final seat = widget.seat;
    final tierId = _chosenTier;
    try {
      // A press on "+" and one on the button right after it: these are the
      // seats the page has answered with, not the ones from before.
      await controller.seatsAsked;
      if (tierId != null && tierId != seat.tierId) {
        await controller.setSeatTier(seat.id, tierId);
      }
      // The table is the buyer's once the page knows how many come to it.
      if (widget.asksForGuests && controller.asksForParty(seat)) {
        await controller.setTableQuantity(
          label: seat.label,
          quantity: _guestsAt(controller, _party(controller)),
        );
      }
      // The host hears of the seats with the type just chosen, and its price,
      // and of a table with its guests.
      final taken = <SelectedSeat>[
        for (final one in _seats(controller))
          pickerSeatNow(controller.value.selection, one),
      ];
      if (!still) {
        _answered = (seats: taken, together: controller.togetherOn(seat));
        controller.holdAddedCard(seat);
      }
      for (final one in taken) {
        await widget.onConfirm?.call(one);
        callbacks.onSeatSelected?.call(one);
      }
      if (!mounted) return;
      // The cart has the tickets already. The rest is the picture of it.
      if (!still) {
        setState(() => _added = true);
        await Future<void>.delayed(SeatLayerPickerMotion.pressSweep);
        if (!mounted) return;
        if (from != null) _flyToCart(controller, from, taken);
      }
      _finish();
    } catch (_) {
      _answering = false;
      _answered = null;
    } finally {
      controller.releaseAddedCard(seat);
    }
  }

  /// Leaves the seat as it was before the card: one that was pressed goes back
  /// with those beside it, one that is in the cart stays.
  Future<bool> _close(SeatLayerPickerController controller) async {
    if (_answering) return true;
    _answering = true;
    if (!widget.wide) controller.emitHaptic(PickerHapticCue.cardCancelled);
    try {
      if (_removing) {
        await _leaveInCart(controller);
      } else if (widget.onCancel case final cancel?) {
        await cancel(widget.seat);
      } else {
        await controller.removeObject(widget.seat.label);
      }
      _finish();
      return true;
    } catch (_) {
      _answering = false;
      return false;
    }
  }

  Future<void> _inspect(PickerSeatAction action) async {
    final callbacks = SeatLayerPickerScope.callbacksOf(context);
    try {
      // The card stays until the page has the view up. Taken away first, the
      // tail of the same tap would reach the map and choose a seat there.
      await action(widget.seat);
      callbacks.onSeatViewOpened?.call(widget.seat);
    } catch (_) {
      // The controller has told the buyer why.
    }
  }

  /// Sends the ticket itself from the card to the cart: which one went where
  /// is what a card that closes cannot say.
  void _flyToCart(
    SeatLayerPickerController controller,
    Offset from,
    List<SelectedSeat> taken,
  ) {
    final overlay = Overlay.maybeOf(context);
    final space = overlay?.context.findRenderObject();
    if (overlay == null || space is! RenderBox || !space.hasSize) return;
    // Measured once, as the ticket leaves: a count that reflows under it must
    // not bend its way.
    final spot = controller.cartSpot;
    // A card that does not stand at the foot has no cart under it to aim at.
    final beside = widget.wide ||
        SeatLayerConfirmCardRoomScope.maybeOf(context)?.docked == false;
    if (spot == null && beside) return;
    // The overlay's own coordinates: a picker may be a part of the screen.
    final start = space.globalToLocal(from);
    final end = spot != null
        ? space.globalToLocal(spot)
        : Offset(
            space.size.width / 2,
            space.size.height -
                MediaQuery.paddingOf(overlay.context).bottom -
                _peekAim,
          );
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final category = controller.state.categories
        .where((item) => item.key == widget.seat.categoryKey)
        .firstOrNull;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => PickerFlyingSeat(
        from: start,
        to: end,
        color: pickerColor(category?.color) ?? theme.accent,
        label: taken.length > 1
            ? strings.ticketCount(taken.length)
            : widget.seat.suite?.name ?? widget.seat.buyerFacingLabel,
        fontFamily: theme.fontFamily,
        // Past a cart beside the map is the end of the screen.
        curve: beside
            ? SeatLayerPickerMotion.easeEnter
            : SeatLayerPickerMotion.spring,
        onDone: () {
          entry.remove();
          // The count swells and the map pulls back when the chip has landed.
          controller.endCartLanding();
        },
      ),
    );
    controller.beginCartLanding();
    overlay.insert(entry);
  }
}
