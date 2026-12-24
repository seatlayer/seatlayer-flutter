part of 'seat_layer_picker_controller.dart';

const String _requestSuiteCommand = 'picker.requestSuite';

/// The suite without a price that the buyer has pressed.
///
/// It is no selection: the page keeps it lit, counts it nowhere, and takes the
/// light off when its seats are given back.
mixin _PickerSuiteAsking on ValueNotifier<SeatLayerPickerState> {
  SeatLayerPickerController get _controller;

  SeatLayerPickerSuiteRequest? _suiteRequest;
  bool _suiteFormOpen = false;

  /// The suite the buyer may ask the organizer for, whose card is up.
  ///
  /// Set by a press on a suite that shows no price, where
  /// [SeatLayerPickerOptions.suiteRequests] is on. Null again after
  /// [dismissSuiteRequest], after a press on another place, and on a new page.
  SeatLayerPickerSuiteRequest? get suiteRequest =>
      value.isReady ? _suiteRequest : null;

  /// Whether the form of [suiteRequest] is over the picker, which then keeps
  /// its size behind the keyboard.
  @internal
  bool get suiteFormOpen => _suiteFormOpen;

  @internal
  set suiteFormOpen(bool open) {
    if (_controller._disposed || open == _suiteFormOpen) return;
    _suiteFormOpen = open;
    notifyListeners();
  }

  /// Ask the organizer for [suiteRequest] with what the buyer typed.
  ///
  /// The page checks the answers: a name and an email address are needed. It
  /// says what is wrong in [SeatLayerSuiteRequestAnswer], in the buyer's
  /// language. Sending does not take the card down; [dismissSuiteRequest]
  /// does. Throws a [SeatLayerError] when the page gives no answer.
  Future<SeatLayerSuiteRequestAnswer> sendSuiteRequest({
    required String name,
    required String email,
    String phone = '',
    String message = '',
  }) async {
    final asked = suiteRequest;
    if (asked == null) {
      throw StateError('No suite is being asked for');
    }
    return SeatLayerSuiteRequestAnswer.fromJson(
      await _controller._serialize(
        () => _controller.mapController.runBridgeCommand(
          _requestSuiteCommand,
          <String, Object?>{
            'suiteId': asked.id,
            'name': name,
            'email': email,
            'phone': phone,
            'message': message,
          },
        ),
      ),
    );
  }

  /// Take the card of [suiteRequest] down and the light off its seats.
  Future<void> dismissSuiteRequest() async {
    final asked = _suiteRequest;
    if (asked == null) return;
    _setSuiteRequest(null);
    if (!_controller.mapController.isReady) return;
    await _controller.runPickerMutation(
      'picker.deselectObjects',
      <String, Object?>{
        'objects': <String>[asked.seatId],
      },
      SeatLayerPickerBusyAction.none,
    );
  }

  void _hearSuiteAsk(Object? payload) {
    if (_controller._disposed || _controller._options.readOnly) return;
    final asked = SeatLayerPickerSuiteRequest.fromJson(payload);
    if (asked == null) return;
    // The latest press counts: a standing area is asked about no longer.
    if (value.generalAdmissionCandidate != null) {
      _controller.dismissGeneralAdmissionCandidate();
    }
    _setSuiteRequest(asked);
  }

  /// The buyer pressed another place: the suite makes room for its card.
  void _leaveSuiteRequest() {
    if (_suiteRequest == null) return;
    unawaited(dismissSuiteRequest().catchError((Object _) {}));
  }

  /// A place joined the selection that is not one of the suite's own seats.
  void _makeRoomFor(List<SelectedSeat> before, List<SelectedSeat> now) {
    final asked = _suiteRequest;
    if (asked == null) return;
    final known = <String>{
      ...asked.seatIds,
      for (final seat in before) seat.id,
    };
    if (now.any((seat) => !known.contains(seat.id))) _leaveSuiteRequest();
  }

  void _setSuiteRequest(SeatLayerPickerSuiteRequest? asked) {
    if (_controller._disposed || asked == _suiteRequest) return;
    _suiteRequest = asked;
    notifyListeners();
  }
}
