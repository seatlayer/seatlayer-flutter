part of 'seat_layer_picker_controller.dart';

/// The commands that choose seats and give them back.
///
/// A mixin for the same reason as [_PickerSeatAnswers]: the controller file is
/// at its line cap.
mixin _PickerSelectionCommands on ValueNotifier<SeatLayerPickerState> {
  SeatLayerPickerController get _controller;

  Future<void> clearSelection() => _controller._inventoryMutation(
        'picker.clearSelection',
        null,
        SeatLayerPickerBusyAction.updatingSelection,
      );

  Future<void> removeObject(String objectId) async {
    final line = value.cartLines
        .where(
          (candidate) =>
              candidate.objectId == objectId || candidate.label == objectId,
        )
        .firstOrNull;
    final label = line?.label ?? objectId;
    final result = await _controller._inventoryMutation(
        'picker.removeCartLine',
        <String, Object?>{'label': label},
        SeatLayerPickerBusyAction.removingCartLine);
    _controller._seatGivenBack(label, revision: jInt(jGet(result, 'revision')));
  }

  /// Take several lines off the cart, by the labels of the lines: the standing
  /// tickets of one area, for example.
  ///
  /// The server holds the rest of the cart again once for all of them. A map
  /// page that does not name `cart-lines-remove-v1` does it once for each line.
  Future<void> removeCartLines(List<String> labels) async {
    final all = <String>[
      for (final label in labels)
        if (label.trim().isNotEmpty) label,
    ];
    final together = all.length > 1 &&
        (_controller.mapController.bundleInfo
                ?.supportsCapability(seatLayerCartLinesRemoveCapability) ??
            false);
    if (!together) {
      for (final label in all) {
        await removeObject(label);
      }
      return;
    }
    final result = await _controller._inventoryMutation(
        'picker.removeCartLine',
        <String, Object?>{'labels': all},
        SeatLayerPickerBusyAction.removingCartLine);
    final revision = jInt(jGet(result, 'revision'));
    for (final label in all) {
      _controller._seatGivenBack(label, revision: revision);
    }
  }

  Future<void> setSeatTier(String seatId, String? tierId) =>
      _controller._inventoryMutation(
        'picker.setSeatTier',
        <String, Object?>{'seatId': seatId, 'tierId': tierId},
        SeatLayerPickerBusyAction.updatingSelection,
      );

  /// Select objects by their stable labels through the picker-v2 runtime.
  Future<List<SelectedSeat>> selectObjects(List<String> objects) async {
    await _controller._whileChoosing(
      () => _controller._inventoryMutation(
        'picker.selectObjects',
        <String, Object?>{'objects': List<String>.of(objects)},
        SeatLayerPickerBusyAction.updatingSelection,
      ),
    );
    return value.selection;
  }

  /// Deselect objects by their stable labels.
  Future<void> deselectObjects(List<String> objects) =>
      _controller._inventoryMutation(
        'picker.deselectObjects',
        <String, Object?>{'objects': List<String>.of(objects)},
        SeatLayerPickerBusyAction.updatingSelection,
      );

  /// Select every eligible object in the supplied categories.
  Future<List<SelectedSeat>> selectCategories(
    List<String> categoryKeys,
  ) async {
    await _controller._whileChoosing(
      () => _controller._inventoryMutation(
        'picker.selectCategories',
        <String, Object?>{
          'categoryKeys': List<String>.of(categoryKeys),
        },
        SeatLayerPickerBusyAction.updatingSelection,
      ),
    );
    return value.selection;
  }

  /// Deselect every selected object in the supplied categories.
  Future<void> deselectCategories(List<String> categoryKeys) =>
      _controller._inventoryMutation(
        'picker.deselectCategories',
        <String, Object?>{
          'categoryKeys': List<String>.of(categoryKeys),
        },
        SeatLayerPickerBusyAction.updatingSelection,
      );

  /// Restrict canvas selection to [objects], or pass `null` to remove it.
  Future<void> setSelectableObjects(List<String>? objects) =>
      _controller._inventoryMutation(
        'picker.setSelectableObjects',
        <String, Object?>{
          'objects': objects == null ? null : List<String>.of(objects),
        },
        SeatLayerPickerBusyAction.updatingSelection,
      );

  /// Change the maximum number of tickets the buyer may select.
  Future<void> setMaxSelection(int maximum) {
    if (maximum < 1) {
      return Future<void>.error(ArgumentError.value(maximum, 'maximum'));
    }
    return _controller._inventoryMutation(
      'picker.setMaxSelection',
      <String, Object?>{'maxSelection': maximum},
      SeatLayerPickerBusyAction.updatingSelection,
    );
  }
}
