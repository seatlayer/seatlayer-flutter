part of 'seat_layer_picker_controller.dart';

const String _screenReaderCapability = 'screen-reader-map-v1';
const String _screenReaderCommand = 'picker.setScreenReader';

/// The page's own buttons over the map, for a screen reader.
///
/// The page puts one over every section, standing area and free seat when it is
/// told that a screen reader is on. Until it says that they are there, and
/// wherever it has none, the map is one named region.
mixin _PickerScreenReader on ValueNotifier<SeatLayerPickerState> {
  SeatLayerPickerController get _controller;

  bool _screenReader = false;
  bool _mapButtonsUp = false;

  /// Whether the page has buttons over the map for a screen reader; see
  /// [setScreenReaderEnabled].
  bool get supportsScreenReader {
    final bundle = _controller.mapController.bundleInfo;
    return bundle != null &&
        bundle.supportsCapability(_screenReaderCapability) &&
        bundle.supportsCommand(_screenReaderCommand);
  }

  /// Whether a screen reader finds buttons in the map now. The list of seats
  /// always has them; 3D and the view from a seat have none.
  @internal
  bool get mapIsReadable =>
      (_mapButtonsUp || value.snapshot?.map.isList == true) &&
      value.isReady &&
      value.snapshot?.map.isVenue3D != true &&
      _controller.seatView?.hasContent != true;

  /// Tell the page that a screen reader is on, or off again.
  ///
  /// While it is on, every section, standing area and free seat of the map is a
  /// button inside the web view, with its row, its price and its notes in its
  /// name; pressing one is a tap on the map. Completes once they are there.
  /// [SeatLayerPickerMap] calls this itself, from
  /// [MediaQueryData.accessibleNavigation].
  ///
  /// A page that is not ready is told once it is. A page without
  /// [supportsScreenReader] is sent nothing.
  Future<void> setScreenReaderEnabled(bool enabled) {
    if (enabled == _screenReader) return Future<void>.value();
    _screenReader = enabled;
    return _tellScreenReader();
  }

  /// A new page knows of no screen reader, and has no buttons yet.
  void _screenReaderPageReady() {
    _setMapButtonsUp(false);
    if (_screenReader) unawaited(_tellScreenReader().catchError((Object _) {}));
  }

  Future<void> _tellScreenReader() async {
    if (!_controller.mapController.isReady || !supportsScreenReader) return;
    final on = _screenReader;
    if (!on) _setMapButtonsUp(false);
    await _controller._serialize(
      () => _controller.mapController.runBridgeCommand(
        _screenReaderCommand,
        <String, Object?>{'on': on},
      ),
    );
    // Switched again in the meantime: the later answer counts.
    if (on == _screenReader) _setMapButtonsUp(on);
  }

  void _setMapButtonsUp(bool up) {
    if (_controller._disposed || up == _mapButtonsUp) return;
    _mapButtonsUp = up;
    notifyListeners();
  }
}
