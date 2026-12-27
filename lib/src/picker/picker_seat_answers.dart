part of 'seat_layer_picker_controller.dart';

/// Which seat the buyer is being asked about, and what they have answered.
///
/// Two questions share one card. The first is the original: a seat that has
/// just been tapped is already in the runtime's `selection` — and therefore in
/// the cart, the ticket count and the total — while the native card is still
/// asking whether the buyer wants it, so everything a buyer reads as a
/// commitment is counted from [confirmedCartLines] rather than from the raw
/// snapshot.
///
/// The second is its mirror, and it exists because the answer used to be taken
/// without asking: a second tap on a seat already in the cart dropped it in
/// silence — the ring went, the cart emptied, and nothing said so or offered
/// the seat back. A runtime speaking `seat.retap` keeps the seat selected and
/// reports the tap instead, and [seatAwaitingRemoval] is what the chrome reads
/// to raise the same card asking the opposite question.
///
/// A mixin rather than a plain block of the controller so the two questions,
/// their state and the rules that clear them are readable in one place.
mixin _PickerSeatAnswers on ValueNotifier<SeatLayerPickerState> {
  /// The session's options, owned by the controller this is mixed into.
  SeatLayerPickerOptions get _options;

  /// Whether the controller has been disposed.
  bool get _disposed;

  /// This controller, for the commands that live in extensions of it.
  ///
  /// `picker.setSelectionFocus` is one of those: the controller file is at its
  /// line cap, so the command lives in `picker_selection_focus.dart` and is
  /// reached from here the way a caller outside the SDK would reach it.
  SeatLayerPickerController get _controller;

  /// Labels the buyer has decided about, either way.
  final Set<String> _confirmedLabels = <String>{};

  /// Ids of the whole suites the buyer has decided about: one answer for all
  /// the seats of each.
  final Set<String> _answeredSuites = <String>{};

  /// The labels in the selection when it was last read.
  Set<String> _live = const <String>{};

  /// Labels that have left the selection. Their next time in it is a new
  /// question, whatever was answered before.
  final Set<String> _left = <String>{};

  /// How often each label has come back.
  final Map<String, int> _returns = <String, int>{};

  /// Which question a card about [label] is: another number each time the seat
  /// has left the selection and come back. A card keyed by it starts afresh,
  /// also where no snapshot ever showed the seat gone.
  @internal
  int seatQuestion(String label) => _returns[label] ?? 0;

  bool _isAnswered(SelectedSeat seat) => switch (seat.suite) {
        // One answer for all the seats that are sold only together, also for
        // one that joins the others later.
        null => seatLayerSoldTogether(value.selection, seat)
            .any((one) => _confirmedLabels.contains(one.label)),
        final suite => _answeredSuites.contains(suite.id),
      };

  /// Whether [seat] is in the cart, and not only asked about.
  @internal
  bool isInCart(SelectedSeat seat) =>
      seatNow(seat).status == SeatStatus.held || _isAnswered(seat);

  /// [seat] as the page has it now.
  @internal
  SelectedSeat seatNow(SelectedSeat seat) =>
      pickerSeatNow(value.selection, seat);

  /// The table prompts that are up, and the label of the table each asks about.
  final Map<Object, String> _tablePrompts = <Object, String>{};

  /// Whether a table prompt of its own asks about [seat], so that no seat card
  /// does.
  @internal
  bool hasTablePrompt(SelectedSeat seat) =>
      _tablePrompts.containsValue(seat.label);

  /// [prompt] asks about the table [label] from now on.
  @internal
  void tablePromptUp(Object prompt, String label) {
    _tablePrompts[prompt] = label;
    _tellAfterFrame();
  }

  /// [prompt] has gone.
  @internal
  void tablePromptGone(Object prompt) {
    if (_tablePrompts.remove(prompt) != null) _tellAfterFrame();
  }

  /// A prompt comes and goes while widgets are built, where nothing may be
  /// told to build again.
  void _tellAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });

  /// The seat an open confirm card is asking to ADD.
  SelectedSeat? _confirmCardSeat;

  /// The seat an open confirm card is asking to REMOVE.
  SelectedSeat? _retapSeat;

  /// The seat whose card says "Added" before it goes, and the end of that.
  ({SelectedSeat seat, Completer<void> gone})? _addedCard;

  /// The seat the open card has just put in the cart, while the card says so.
  ///
  /// It is answered: the cart counts it and no question is open. Only the
  /// layout still asks for it, to leave the card where it is until then.
  @internal
  SelectedSeat? get addedSeat => _addedCard?.seat;

  /// Done once no card says "Added" any more.
  @internal
  Future<void> get addedCardGone =>
      _addedCard?.gone.future ?? Future<void>.value();

  /// The card about [seat] is about to put it in the cart, and stays to say so.
  @internal
  void holdAddedCard(SelectedSeat seat) {
    _addedCard?.gone.complete();
    _addedCard = (seat: seat, gone: Completer<void>());
  }

  /// The card about [seat] has said it.
  @internal
  void releaseAddedCard(SelectedSeat seat) {
    final card = _addedCard;
    if (card == null || !identical(card.seat, seat)) return;
    _addedCard = null;
    card.gone.complete();
    if (!_disposed) notifyListeners();
  }

  int _answersUnderWay = 0;

  /// Whether an answer about a seat, a table or a standing area is on its way
  /// to the page, or its card still says "Added". Nothing beside that card
  /// takes the answer back.
  ///
  /// Counted here and not read from [SeatLayerPickerState.isBusy], which any
  /// snapshot that comes meanwhile clears.
  @internal
  bool get isAnswering => _answersUnderWay > 0;

  /// Runs [answer], and counts it as [isAnswering] until it is done.
  @internal
  Future<T> whileAnswering<T>(Future<T> Function() answer) async {
    _answersUnderWay += 1;
    try {
      return await answer();
    } finally {
      _answersUnderWay -= 1;
    }
  }

  /// The words that count the tickets, in every layout that is up.
  final List<({BuildContext words, double? fromEnd})> _cartSpots =
      <({BuildContext words, double? fromEnd})>[];

  /// The cart's words stand at [spot] now. A ticket lands in the middle of
  /// them, or [fromEnd] before the end of a line across a panel.
  @internal
  void addCartSpot(BuildContext spot, {double? fromEnd}) =>
      _cartSpots.add((words: spot, fromEnd: fromEnd));

  /// The cart's words at [spot] are gone.
  @internal
  void removeCartSpot(BuildContext spot) =>
      _cartSpots.removeWhere((item) => identical(item.words, spot));

  /// Where a ticket lands in the cart, on the screen; null where the picker
  /// draws none.
  @internal
  Offset? get cartSpot {
    for (final (:words, :fromEnd) in _cartSpots.reversed) {
      final box = words.mounted ? words.findRenderObject() : null;
      if (box is RenderBox && box.attached && box.hasSize) {
        final middle = box.size.center(Offset.zero);
        if (fromEnd == null) return box.localToGlobal(middle);
        final toTheLeft = Directionality.of(words) == TextDirection.rtl;
        return box.localToGlobal(
          Offset(toTheLeft ? fromEnd : box.size.width - fromEnd, middle.dy),
        );
      }
    }
    return null;
  }

  bool _cartLanding = false;

  /// Whether a ticket the buyer just added is still on its way to the footer.
  ///
  /// The confirm card's chip flies from the seat to the count,
  /// and the count swells only when it lands (web 0.84.1) — a number that
  /// changed before the chip arrived told the buyer the flight was decoration.
  /// While this is true the map's lift also stands: the pull-back after the
  /// card runs once the landing is over, not under the chip.
  bool get cartLanding => _cartLanding;

  /// A chip has left the card for the footer.
  ///
  /// The chip itself says when it lands — see [endCartLanding] — rather than
  /// a clock here guessing at its flight: the flight is drawn under the
  /// picker's own motion setting, and a timer of its own would outlive a
  /// widget tree that has already gone.
  @internal
  void beginCartLanding() {
    if (_cartLanding) return;
    _cartLanding = true;
    notifyListeners();
  }

  /// The chip has landed on the count; the swell and the map's pull-back run.
  @internal
  void endCartLanding() {
    if (!_cartLanding) return;
    _cartLanding = false;
    if (!_disposed) notifyListeners();
  }

  /// The seat a confirm card is standing over, unanswered.
  ///
  /// The runtime has no notion of an unconfirmed selection: a tapped seat is
  /// in `selection` — and therefore in the cart, the ticket count and the
  /// total — from the moment it is tapped. The confirm card is native chrome
  /// drawn over that, so without this the buyer sees `1 ticket · €40` and a
  /// live Continue behind a card that is still asking whether they want the
  /// seat at all.
  ///
  /// Reported by whichever chrome is actually asking, so it is null in a
  /// composed layout that shows no card — a seat nobody is asking about is
  /// simply in the cart.
  SelectedSeat? get seatAwaitingConfirmation => _confirmCardSeat;

  /// The seat the picker would ask about next, if it asks at all.
  ///
  /// Null for a read-only session, for `confirmSelection: false`, while sales
  /// are closed, and when every selected seat has been answered for. A table that
  /// is sold as one to a party of any size is asked about without confirmation
  /// too: nobody else knows how many come.
  ///
  /// A whole suite is one question: the first of its new seats stands for it.
  @internal
  SelectedSeat? get unansweredSeat {
    if (_options.readOnly || value.saysSalesClosed) return null;
    if (!_options.confirmSelection) {
      return value.selection.reversed
          .where(
            (seat) =>
                _controller.asksForParty(seat) &&
                !_isAnswered(seat) &&
                mayAskAboutSeat(seat),
          )
          .firstOrNull;
    }
    // Several seats on one card are one question, asked of the pressed one.
    final together = value.snapshot?.together;
    if (together != null) {
      final pressed = value.selection
          .where((seat) => seat.id == together.seatId)
          .firstOrNull;
      if (pressed != null &&
          !_isAnswered(pressed) &&
          mayAskAboutSeat(pressed)) {
        return pressed;
      }
    }
    // A live hold does not silence the question: the seats a hold arrived
    // with were adopted as answered when it appeared (see _applySnapshot), so
    // what is left unanswered here is what the buyer tapped since.
    for (final seat in value.selection.reversed) {
      if (_isAnswered(seat)) continue;
      // The pressed seat was answered a moment ago, and these with it.
      if (together?.seatIds.contains(seat.id) ?? false) continue;
      if (!mayAskAboutSeat(seat)) continue;
      return seat.suite == null
          ? seat
          : value.selection.firstWhere(
              (first) =>
                  seatLayerSameTicket(first, seat) && mayAskAboutSeat(first),
            );
    }
    return null;
  }

  /// Whether a card may be raised over [seat] at all.
  ///
  /// Not over one that is on its way back, see [_PickerRefusedPresses].
  ///
  /// A seat the buyer cannot take is INERT. The engine stopped reporting taps
  /// on one — no pinned card with a reason, no state card in the scene — and
  /// this is the same rule on this side of the bridge, for the case where an
  /// older runtime still reports the tap: a card asking "add this seat?" over
  /// a seat that is sold, blocked or in someone else's hold is a question with
  /// no true answer, and the buyer would be told a reason they can do nothing
  /// about instead of being left on the map.
  ///
  /// `held` is the one status that depends on WHOSE hold it is. The picker's
  /// own hold makes the buyer's seats held, and those seats keep their card —
  /// it is the card that offers them back. With no hold of the picker's own,
  /// a held seat belongs to someone else.
  @internal
  bool mayAskAboutSeat(SelectedSeat seat) => switch (seat.status) {
        _ when _controller._returning.contains(seat.label) => false,
        null => true,
        SeatStatus.booked || SeatStatus.blocked => false,
        SeatStatus.held => value.snapshot?.hold.active ?? false,
        // A status this build does not know is not a reason to swallow a seat
        // the runtime put in the selection.
        _ => true,
      };

  /// Tell the controller which seat the open confirm card is showing.
  ///
  /// Called from the chrome's build, so it deliberately does not notify: the
  /// widgets that read it are built after it in the same pass, and every one
  /// of them rebuilds with the layout that reports it.
  @internal
  void setConfirmCardSeat(SelectedSeat? seat) {
    if (_confirmCardSeat?.id != seat?.id) _askedSeats = null;
    _confirmCardSeat = seat;
    _syncSelectionFocus();
  }

  /// Record that the buyer answered for [label], and take its card down.
  ///
  /// For a seat that stays in the selection. One that is given back goes
  /// through [_seatGivenBack], because its answer must not outlive it. An
  /// answer for one seat of a suite is the answer for all of them.
  @internal
  void markSeatAnswered(String label) {
    var answered = _confirmedLabels.add(label);
    for (final seat in _togetherWith(label)) {
      answered = _confirmedLabels.add(seat.label) || answered;
    }
    for (final seat in value.selection) {
      final suite = seat.suite;
      if (suite == null || seat.label != label) continue;
      answered = _answeredSuites.add(suite.id) || answered;
    }
    final retapped = _retapSeat?.label == label;
    if (_disposed || !(answered || retapped)) return;
    if (_confirmCardSeat?.label == label) _confirmCardSeat = null;
    if (retapped) _retapSeat = null;
    _syncSelectionFocus();
    notifyListeners();
  }

  /// The seats an open card asks about together, or null where it asks about
  /// one, or where the page cannot say.
  @internal
  SeatLayerSeatsTogether? togetherOn(SelectedSeat seat) {
    final together = value.snapshot?.together;
    return together?.seatId == seat.id ? together : null;
  }

  /// The seats that one card asks about together with the seat [label], that
  /// one too; empty where it is not the pressed one.
  List<SelectedSeat> _togetherWith(String label) {
    final together = value.snapshot?.together;
    if (together == null) return const <SelectedSeat>[];
    final seats = <SelectedSeat>[
      for (final seat in value.selection)
        if (together.seatIds.contains(seat.id)) seat,
    ];
    return seats
            .any((seat) => seat.label == label && seat.id == together.seatId)
        ? seats
        : const <SelectedSeat>[];
  }

  /// Every seat the card about [seat] asks about, that one first.
  ///
  /// A card that is [removing] asks about a seat in the cart, and about those
  /// that are sold only with it.
  @internal
  List<SelectedSeat> askedAbout(SelectedSeat seat, {bool removing = false}) {
    final selection = value.selection;
    final together = removing ? null : togetherOn(seat);
    if (together == null) return seatLayerSoldTogether(selection, seat);
    return <SelectedSeat>[
      pickerSeatNow(selection, seat),
      for (final one in selection)
        if (one.id != seat.id && together.seatIds.contains(one.id)) one,
    ];
  }

  /// How many seats the buyer has asked for on the open card, until the page
  /// has said which they are.
  int? _askedSeats;

  @internal
  int? get askedSeats => _askedSeats;

  /// The last of the requests for more or fewer seats, and how many there were.
  Future<void> _asking = Future<void>.value();
  int _asks = 0;

  /// Done once the page has answered the last request for more or fewer seats.
  @internal
  Future<void> get seatsAsked => _asking;

  /// Ask the page for one seat more, or for one fewer with [by] at -1, than the
  /// card about [seat] asks about now.
  ///
  /// Counted from the newest number asked for, not from the one on the screen:
  /// presses that come faster than the card is drawn all count. A press past
  /// the last seat there is, or below one, asks for nothing.
  @internal
  void stepSeatsTogether(SelectedSeat seat, int by) {
    final most = togetherOn(seat)?.most ?? 0;
    if (most < 1) return;
    final now = _askedSeats ?? askedAbout(seat).length;
    final next = (now + by).clamp(1, most);
    if ((next - now) * by > 0) askSeatsTogether(seat, next);
  }

  /// Ask the page for [count] seats together, [seat] among them.
  @internal
  void askSeatsTogether(SelectedSeat seat, int count) {
    final together = togetherOn(seat);
    if (_disposed || together == null || together.whole) return;
    _askedSeats = count;
    final ask = ++_asks;
    notifyListeners();
    final asked = _controller.setSelectionFocus(seat.id, count: count);
    _asking = asked.catchError((Object _) {}).whenComplete(() {
      // A later request is still on its way: its number stands.
      if (_disposed || _asks != ask) return;
      _askedSeats = null;
      notifyListeners();
    });
  }

  /// The page has taken [label] out of the selection, by [revision].
  ///
  /// The answer leaves with the seat: kept, it would put the next tap on the
  /// same seat in the cart with no question. A selection newer than the
  /// removal that still has the seat means that the buyer has tapped it again
  /// and one snapshot carried both, so the card comes up anew at once. Any
  /// other selection that still has it is from before the removal: its card
  /// stays away until the next snapshot says where the seat is.
  void _seatGivenBack(String label, {required int? revision}) {
    if (_disposed) return;
    _left.add(label);
    if (_confirmCardSeat?.label == label) _confirmCardSeat = null;
    if (_retapSeat?.label == label) _retapSeat = null;
    final seat =
        value.selection.where((seat) => seat.label == label).firstOrNull;
    if (seat != null) {
      final now = value.snapshot?.revision;
      if (revision != null && now != null && now > revision) {
        _askAgain(label);
      } else {
        _confirmedLabels.add(label);
        if (seat.suite case final suite?) _answeredSuites.add(suite.id);
      }
    }
    _syncSelectionFocus();
    notifyListeners();
  }

  /// [label] is in the selection again after it had left.
  void _askAgain(String label) {
    _left.remove(label);
    _returns.update(label, (count) => count + 1, ifAbsent: () => 1);
    _confirmedLabels.remove(label);
    for (final seat in value.selection) {
      if (seat.label != label) continue;
      _answeredSuites.remove(seat.suite?.id);
      for (final one in seatLayerSoldTogether(value.selection, seat)) {
        _confirmedLabels.remove(one.label);
      }
    }
  }

  /// The cart the buyer has actually agreed to.
  ///
  /// [SeatLayerPickerState.cartLines] less the seat whose card is still open,
  /// matched on the runtime's own seat id where it gave one and on the
  /// inventory label otherwise, or less every seat of the suite it stands for.
  /// Use it — and [confirmedTicketCount], [confirmedCountText] and
  /// [confirmedCartTotal] — for anything the buyer reads as a commitment.
  List<SeatLayerCheckoutLineItem> get confirmedCartLines {
    if (_allAgreed) return value.cartLines;
    return List<SeatLayerCheckoutLineItem>.unmodifiable(
      value.cartLines.where((line) => !_isPending(line)),
    );
  }

  /// Whether the cart is what the page says: no card is asking about a part of
  /// it, and no press is on its way back.
  bool get _allAgreed =>
      seatAwaitingConfirmation == null && _controller._returning.isEmpty;

  bool _isPending(SeatLayerCheckoutLineItem line) {
    final pending = seatAwaitingConfirmation;
    return _controller._returning.contains(line.label) ||
        pending != null && _isAskedAbout(line, pending);
  }

  bool _isAskedAbout(
    SeatLayerCheckoutLineItem line,
    SelectedSeat pending,
  ) =>
      (togetherOn(pending)?.seatIds.contains(line.seatId) ?? false) ||
      (pending.resale?.seatIds.contains(line.seatId) ?? false) ||
      (pending.suite != null && line.suiteId == pending.suite?.id) ||
      (line.seatId == null
          ? line.label == pending.label
          : line.seatId == pending.id);

  /// How many tickets the buyer has agreed to.
  int get confirmedTicketCount => _allAgreed
      ? (value.snapshot?.ticketCount ?? value.cartLines.length)
      : confirmedCartLines.fold<int>(0, (sum, line) => sum + line.quantity);

  /// How many of [confirmedTicketCount] the buyer chose after the hold that is
  /// running, which nobody keeps for them yet.
  int get unheldTicketCount => value.hold == null
      ? 0
      : confirmedCartLines
          .where((line) => line.held == false)
          .fold<int>(0, (sum, line) => sum + line.quantity);

  /// What the buyer has agreed to, in the cart's currency.
  ///
  /// While a card asks about a suite, or about a seat beside one, this is the
  /// page's own total less what the card asks about: the page alone says what
  /// a suite costs.
  double get confirmedCartTotal {
    final total = value.snapshot?.cartTotal;
    if (_allAgreed) {
      return total ??
          value.cartLines.fold<double>(0, (sum, line) => sum + line.total);
    }
    final confirmed = confirmedCartLines;
    if (total == null ||
        confirmed.isEmpty ||
        value.cartLines.every((line) => line.suiteId == null)) {
      return confirmed.fold<double>(0, (sum, line) => sum + line.total);
    }
    final asked = value.suiteOf(seatAwaitingConfirmation?.suite?.id)?.price ??
        value.cartLines
            .where(_isPending)
            .fold<double>(0, (sum, line) => sum + line.total);
    return total - asked;
  }

  /// The page's words for what the buyer has agreed to ("1 suite · 12
  /// guests"), to print in the place of [confirmedTicketCount]; null where the
  /// picker's own count says it.
  ///
  /// The page counts the suite an open card asks about. Until the buyer has
  /// answered, these are the words from before the card.
  String? get confirmedCountText {
    if (_allAgreed) return value.snapshot?.cartCountText;
    final lines = confirmedCartLines;
    return _agreed.labels.length == lines.length &&
            lines.every((line) => _agreed.labels.contains(line.label))
        ? _agreed.words
        : null;
  }

  /// The page's words for the cart that was handed to checkout, for the screen
  /// that says it is booked; null without a suite.
  @internal
  String? get handoffCountText => _handoffCountText;
  String? _handoffCountText;

  /// The cart when the buyer was last asked nothing: the page's words for it,
  /// and the lines they count.
  ({String? words, Set<String> labels}) _agreed =
      (words: null, labels: const <String>{});

  /// Called before a new snapshot takes the place of this one.
  void _rememberAgreedCart() {
    if (unansweredSeat != null || _controller._returning.isNotEmpty) return;
    _agreed = (
      words: value.snapshot?.cartCountText,
      labels: <String>{for (final line in value.cartLines) line.label},
    );
  }

  /// The seat the buyer has tapped a second time, still in their cart.
  ///
  /// Set by a `seat.retap` bridge event, which a runtime sends INSTEAD of
  /// dropping the seat: the seat is still selected when this arrives, and no
  /// `selection.changed` comes with it. The chrome raises the confirm card in
  /// its remove state over this seat; the seat stays in the cart, and stays
  /// counted, until the buyer actually answers.
  ///
  /// Cleared when the seat leaves the selection, when the buyer answers for
  /// it, and by a retap of a different seat — one card, one question.
  SelectedSeat? get seatAwaitingRemoval => _retapSeat;

  /// Where the runtime drew [seat] when it last built a snapshot, and how much
  /// of the map it takes there where it is a table.
  ///
  /// `seat.retap` reports its seat without a `screenPoint`, so the seat a
  /// remove card asks about carries none of its own. It is still in the
  /// selection, and its entry there, found by id, does.
  @internal
  PickerSeatPlace? placeOf(SelectedSeat seat) {
    for (final drawn in <SelectedSeat>[seat, ...value.selection]) {
      final at = drawn.screenPoint;
      if (drawn.id == seat.id && at != null) {
        return (at: at, table: drawn.screenSize);
      }
    }
    return null;
  }

  /// The centre of [placeOf].
  @internal
  Offset? screenPointOf(SelectedSeat seat) => placeOf(seat)?.at;

  /// Take a `seat.retap` event off the bridge.
  ///
  /// A retap of the seat an ADD card is already open about is ignored: that
  /// card is asking about this very seat, and turning its own question round
  /// under the buyer's finger would be a worse surprise than the silence this
  /// replaces.
  void _applyRetap(Object? payload) {
    if (_disposed || _options.readOnly) return;
    final seat = SelectedSeat.fromJson(jGet(payload, 'seat'));
    if (seat == null || seatLayerSameTicket(seat, _confirmCardSeat)) return;
    // The same rule the add card follows: no card over a seat nobody can take.
    if (!mayAskAboutSeat(seat)) return;
    _raiseRemoval(seat);
  }

  /// Raises the card about [seat], which is in the cart, from beside the map,
  /// as a second press on the seat does.
  @internal
  void askAgain(SelectedSeat seat) {
    // A seat that is not in the cart yet is asked about first.
    if (_disposed || _options.readOnly || _confirmCardSeat != null) return;
    if (!mayAskAboutSeat(seat)) return;
    if (value.generalAdmissionCandidate != null) {
      if (isAnswering) return;
      _controller.dismissGeneralAdmissionCandidate();
    }
    _raiseRemoval(seat);
  }

  void _raiseRemoval(SelectedSeat seat) {
    _controller._leaveSuiteRequest();
    if (_retapSeat?.label == seat.label && _retapSeat == seat) return;
    _retapSeat = seat;
    _syncSelectionFocus();
    notifyListeners();
  }

  /// Put the remove question away without answering it.
  ///
  /// Cancel and the tap outside both land here: neither is an instruction to
  /// give the seat back, and a stray press on the map must never be the thing
  /// that empties someone's cart.
  @internal
  void dismissSeatRemoval() {
    if (_disposed || _retapSeat == null) return;
    _retapSeat = null;
    _syncSelectionFocus();
    notifyListeners();
  }

  /// Keep both questions honest against the selection the runtime reports.
  ///
  /// A seat that left the selection takes its answer with it, so re-picking it
  /// asks again rather than joining the cart silently — and a seat that is no
  /// longer there cannot be the one a remove card is asking about.
  void _syncSeatAnswers(Set<String> live) {
    final focused = _confirmCardSeat ?? _retapSeat;
    _left.where(live.contains).toList().forEach(_askAgain);
    _left.addAll(_live.difference(live));
    _live = live;
    _confirmedLabels.removeWhere((label) => !live.contains(label));
    _answeredSuites.removeWhere(
      (id) => value.selection.every((seat) => seat.suite?.id != id),
    );
    if (_confirmCardSeat != null && !live.contains(_confirmCardSeat!.label)) {
      _confirmCardSeat = null;
    }
    if (_retapSeat != null && !live.contains(_retapSeat!.label)) {
      _retapSeat = null;
    }
    // The runtime drops its own candidate when that seat leaves the selection,
    // so mirror the clear rather than sending a command telling it to repeat
    // what it has already done. Whatever card is left standing is then focused
    // normally — a seat lost from under an add card can still leave a remove
    // card up over a different one.
    if (focused != null &&
        focused.id == _focusedSeatId &&
        !live.contains(focused.label)) {
      forgetSelectionFocus();
    }
    _syncSelectionFocus();
  }

  /// The seat id the runtime is currently painting as the candidate.
  String? _focusedSeatId;

  /// How many guests the runtime was told of for the table with that id.
  int? _focusedGuests;

  /// The newest word of a card about a table, see [setGuestsAsked].
  ({String tableId, int guests})? _guestsAsked;

  /// Where the runtime reports the candidate seat on screen, on a runtime with
  /// `seat-focus-point-v1`; the glass behind the seat card follows it.
  final PickerFocusPoint _focusPoint = PickerFocusPoint();

  @internal
  PickerFocusPoint get focusPoint => _focusPoint;

  void _hearFocusPoint(Object? payload) {
    final bundle = _controller.mapController.bundleInfo;
    if (bundle?.supportsCapability(seatLayerSeatFocusPointCapability) != true) {
      return;
    }
    _focusPoint.hear(payload);
  }

  /// Keep the runtime's candidate paint on the seat a card is asking about.
  ///
  /// Both questions focus: an add card and a remove card are each standing
  /// over one seat the buyer has to find on the map behind them. Whichever is
  /// up wins, and there is only ever one — the layout raises the remove card
  /// only when no seat is waiting to be added.
  ///
  /// Nothing is sent when the answer has not moved. [setConfirmCardSeat] is
  /// called from the chrome's build, so without that this would send a command
  /// on every frame the picker draws.
  ///
  /// Sent from a microtask rather than inline, for the same reason: the send
  /// publishes state, and a controller that notified its listeners from inside
  /// a build would be rebuilding them mid-frame.
  void _syncSelectionFocus() {
    final seat = _disposed ? null : _confirmCardSeat ?? _retapSeat;
    final next = seat?.id;
    if (_guestsAsked?.tableId != next) _guestsAsked = null;
    final guests = seat == null || !_controller.asksForParty(seat)
        ? null
        : _guestsAsked?.guests ?? pickerGuestsOf(seat);
    if (next == _focusedSeatId && guests == _focusedGuests) return;
    if (next != null && next != _focusedSeatId) _focusPoint.focus(next);
    _focusedSeatId = next;
    _focusedGuests = guests;
    if (_disposed) return;
    scheduleMicrotask(() {
      // A later change has already claimed the paint, or the picker is gone.
      if (_disposed || _focusedSeatId != next) return;
      if (_focusedGuests != guests) return;
      if (value.phase == SeatLayerPickerPhase.closed) return;
      // A card that asks to add a seat also asks how many there can be. The
      // one of a table says how many guests come.
      final adds = next != null && next == _confirmCardSeat?.id;
      unawaited(
        _controller.setSelectionFocus(
          next,
          count: guests ??
              (adds && _options.seatCard.showSeatsTogether ? 1 : null),
        ),
      );
    });
  }

  /// The card about the table [tableId] says that [guests] come: the runtime
  /// lights as many of its chairs.
  @internal
  void setGuestsAsked(String tableId, int guests) {
    if ((_confirmCardSeat ?? _retapSeat)?.id != tableId) return;
    _guestsAsked = (tableId: tableId, guests: guests);
    _syncSelectionFocus();
  }

  /// Forget which seat the runtime is painting, without repainting it.
  ///
  /// The picker is closing or the runtime is being destroyed: there is nothing
  /// left to paint on, and a command sent into a bridge that is being torn
  /// down would fail where the buyer could do nothing about it. The runtime
  /// drops the candidate with the session anyway.
  @internal
  void forgetSelectionFocus() {
    _focusedSeatId = null;
    _focusedGuests = null;
  }

  @override
  void dispose() {
    _focusPoint.dispose();
    super.dispose();
  }
}
