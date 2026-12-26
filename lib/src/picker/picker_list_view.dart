/// The seats as a list instead of a map, as the picker's own controls and the
/// device's Back button walk it. The page draws the list itself.
library;

import 'dart:ui' show TextDirection;

import '../open_enums.dart';
import 'picker_camera_actions.dart';
import 'picker_internal.dart';
import 'picker_models.dart';
import 'picker_phone_top.dart';
import 'picker_status_views.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';

/// The steps of the list. Not exported.
extension PickerListSteps on SeatLayerPickerController {
  /// Whether Back has a step to take in the list, or back to it from 3D.
  bool get hasListStep {
    final map = state.snapshot?.map;
    return map != null && (map.isList || map.view3DReturnsTo != null);
  }

  /// One step back: from 3D to the list it was opened from, from the rows of a
  /// section to the sections, and from those to the map.
  void stepBackInList() {
    final map = state.snapshot?.map;
    if (map == null) return;
    ignorePickerAction(
      map.isList && map.listSectionId != null
          ? overview()
          : setBuyerView(map.view3DReturnsTo ?? SeatLayerBuyerView.map),
    );
  }
}

/// What a wide layout's controls cover of the list; nothing of the map, which
/// the buyer moves under them.
SeatLayerViewportInsets pickerWideInsets(
  SeatLayerPickerState state,
  TextDirection direction,
) {
  if (state.snapshot?.map.isList != true) return SeatLayerViewportInsets.zero;
  const edge = PickerPhoneTop.inset;
  const column = edge + SeatLayerSizeTokens.mapControlSize + edge;
  final rtl = direction == TextDirection.rtl;
  return SeatLayerViewportInsets(
    top: state.isTestEvent
        ? edge + SeatLayerPickerTestModeIndicator.compactHeight
        : 0,
    left: rtl ? column : 0,
    right: rtl ? 0 : column,
  );
}
