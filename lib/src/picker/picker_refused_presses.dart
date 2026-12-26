part of 'seat_layer_picker_controller.dart';

/// The presses on the map that nothing can come of: they are given back, and
/// the picker says why.
///
/// A mixin for the same reason as [_PickerSeatAnswers]: the controller file is
/// at its line cap.
mixin _PickerRefusedPresses on ValueNotifier<SeatLayerPickerState> {
  SeatLayerPickerController get _controller;

  final StreamController<PickerRefusedPress> _refusedPresses =
      StreamController<PickerRefusedPress>.broadcast();

  /// Tells of each press that is given back, once.
  @internal
  Stream<PickerRefusedPress> get refusedPresses => _refusedPresses.stream;

  /// Seats on their way back out of the page's selection. They are in no cart.
  final Set<String> _returning = <String>{};

  /// How many commands of the app are choosing seats. What comes into the
  /// selection meanwhile is the app's choice, and no press.
  int _choosing = 0;

  Future<T> _whileChoosing<T>(Future<T> Function() choose) async {
    _choosing += 1;
    try {
      return await choose();
    } finally {
      _choosing -= 1;
    }
  }

  /// A press on a standing area: its card comes up, unless nothing of the area
  /// can be had.
  void _areaPressed(GAArea area) {
    if (_controller._options.readOnly) return;
    if (pickerAreaRefusal(area, value) case final refusal?) {
      return _refusedPresses.add(refusal);
    }
    _controller._leaveSuiteRequest();
    value = value.withGeneralAdmissionCandidate(area);
  }

  /// [next] without the questions that can no longer be answered. Called before
  /// it takes the place of the state now.
  ///
  /// The page selects a seat before the picker hears of it, so one that is
  /// pressed while sales are closed goes out of the selection again, and so
  /// does one whose card was still asking when they closed.
  SeatLayerPickerState _refusingPresses(SeatLayerPickerState next) {
    if (_controller._options.readOnly) return next;
    final before = value.snapshot;
    final now = next.snapshot;
    if (now == null) return next;
    final labels = <String>{for (final seat in now.selection) seat.label};
    _returning.removeWhere((label) => !labels.contains(label));
    // The cart a page starts with, or a hold brings, was chosen before.
    if (next.saysSalesClosed &&
        before != null &&
        before.sessionId == now.sessionId &&
        (value.hold != null || next.hold == null)) {
      _refuseSeats(before, now);
    }
    final area = next.generalAdmissionCandidate;
    if (area == null || _controller.isAnswering) return next;
    final refusal = pickerAreaRefusal(area, next);
    if (refusal == null) return next;
    // That sales have closed is said without a press.
    if (refusal != PickerRefusedPress.salesClosed) _refusedPresses.add(refusal);
    return next.withGeneralAdmissionCandidate(null);
  }

  void _refuseSeats(
    SeatLayerPickerSnapshot before,
    SeatLayerPickerSnapshot now,
  ) {
    final had = <String>{for (final seat in before.selection) seat.label};
    final pressed = <String>{
      if (_choosing == 0)
        for (final seat in now.selection)
          if (seat.status != SeatStatus.held && !had.contains(seat.label))
            seat.label,
    };
    if (pressed.isNotEmpty) {
      _refusedPresses.add(PickerRefusedPress.salesClosed);
    }
    final asked = _controller.seatAwaitingConfirmation;
    final back = <String>[
      for (final label in <String>{
        ...pressed,
        if (asked != null && !_controller.isAnswering)
          for (final seat in _controller.askedAbout(asked))
            if (now.selection.any((other) => other.label == seat.label))
              seat.label,
      })
        if (_returning.add(label)) label,
    ];
    if (back.isNotEmpty) unawaited(_giveBack(back));
  }

  Future<void> _giveBack(List<String> labels) async {
    try {
      await _controller.runPickerMutation(
        'picker.deselectObjects',
        <String, Object?>{'objects': labels},
        SeatLayerPickerBusyAction.none,
      );
    } catch (_) {
      // The controller has told the buyer why.
    }
    if (_controller._disposed) return;
    // A seat the page has kept is in the cart after all, and leaves by its ×.
    final kept = labels.where(_returning.contains).toList();
    if (kept.isEmpty) return;
    _returning.removeAll(kept);
    notifyListeners();
  }
}
