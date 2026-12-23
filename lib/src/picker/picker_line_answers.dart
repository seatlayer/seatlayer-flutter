part of 'seat_layer_picker_controller.dart';

/// The waiting line: what the page says of it, and joining it.
///
/// A mixin for the same reason as [_PickerSeatAnswers]: the controller file is
/// at its line cap.
mixin _PickerLineAnswers
    on ValueNotifier<SeatLayerPickerState>, PickerFailureLog {
  SeatLayerPickerController get _controller;

  final ValueNotifier<SeatLayerWaitingLine?> _line =
      ValueNotifier<SeatLayerWaitingLine?>(null);

  Future<bool>? _joinInFlight;

  /// Whether a value is being set that only [waitingLine]'s listeners are told.
  bool _quiet = false;

  /// [SeatLayerPickerState.line], with every change of it.
  ///
  /// The page counts down once a second, and such a tick is told here alone:
  /// the controller's own listeners hear only of a part of the line that comes
  /// or goes. A layout of your own that prints the line listens to this.
  ValueListenable<SeatLayerWaitingLine?> get waitingLine => _line;

  /// Whether the mounted page reports a waiting line.
  bool get supportsWaitingLine =>
      _controller.mapController.bundleInfo
          ?.supportsCapability(seatLayerWaitingLineCapability) ==
      true;

  /// Whether [joinLine] is waiting for its answer.
  bool get joiningLine => _joinInFlight != null;

  /// Join the waiting line, or join it again after a turn went by.
  ///
  /// The page offers it with [SeatLayerWaitingLineButton.joins]. It answers
  /// whether the buyer is in the line; the line's own words follow by
  /// themselves. One press is one request: a second call while the first is
  /// open shares its answer, and a failed one is never sent again.
  ///
  /// False, with nothing sent, on a page without `waiting-line-v1`.
  Future<bool> joinLine() {
    final rejected = _controller._rejectReadOnly<bool>(
      seatLayerJoinLineCommand,
    );
    if (rejected != null) return rejected;
    if (!supportsWaitingLine) return Future<bool>.value(false);
    final current = _joinInFlight;
    if (current != null) return current;
    final future = _controller
        .runPickerMutation(
          seatLayerJoinLineCommand,
          null,
          SeatLayerPickerBusyAction.none,
        )
        .then((result) => jBool(jGet(result, 'joined')) ?? false);
    _joinInFlight = future;
    notifyListeners();
    unawaited(
      future.then<void>(
        (_) => _joinAnswered(),
        onError: (Object _, StackTrace __) => _joinAnswered(),
      ),
    );
    return future;
  }

  void _joinAnswered() {
    _joinInFlight = null;
    if (!_controller._disposed) notifyListeners();
  }

  /// `evt picker.line`. The last of this and a snapshot is what counts.
  void _hearLine(Object? payload) {
    if (_controller._disposed || !supportsWaitingLine) return;
    final fields = jObj(payload);
    if (fields == null || !fields.containsKey('line')) return;
    final said = fields['line'];
    if (said != null && jObj(said) == null) return;
    final before = value.line;
    final next = SeatLayerWaitingLine.fromJson(said);
    if (next == before) return;
    // What stands on the screen changes only when a part of the line comes or
    // goes. Everything else is new words in the same places.
    final sameParts = (next?.button == null) == (before?.button == null) &&
        (next?.note == null) == (before?.note == null) &&
        (next?.turn == null) == (before?.turn == null);
    _quiet = sameParts;
    try {
      value = value.withLine(next);
    } finally {
      _quiet = false;
    }
  }

  /// [next] without a line that the page has not said it speaks.
  SeatLayerPickerState _withLineOf(SeatLayerPickerState next) =>
      next.line == null || supportsWaitingLine ? next : next.withLine(null);

  @override
  set value(SeatLayerPickerState next) {
    super.value = next;
    if (!_controller._disposed) _line.value = next.line;
  }

  @override
  void notifyListeners() {
    if (!_quiet) super.notifyListeners();
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }
}
