/// The views that stand over the map, 3D and the seats as a list, as the
/// picker's own controls and the device's Back button walk them.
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

/// The steps out of them. Not exported.
extension PickerViewSteps on SeatLayerPickerController {
  /// Whether the view from a seat is up, and the page lets Back close it. It is
  /// the first to go: it covers the card that asks about its seat.
  bool get hasSeatViewStep =>
      supportsSeatViewClose && seatView?.hasContent == true;

  /// Whether another view than the map is up, and Back has a step to take.
  bool get hasViewStep {
    final map = state.snapshot?.map;
    return hasSeatViewStep || (map != null && (map.isList || map.isVenue3D));
  }

  /// Whether the map has a step to take: from a seat to its section, and from
  /// there to the venue. A small hall shows its seats with all of it on the
  /// screen, where there is none.
  bool get hasMapStep {
    final map = state.snapshot?.map;
    return map?.rung == 'seats' && map?.canStepBack == true;
  }

  /// One step back: out of the view from a seat, from a seat in 3D to the venue, from there to the map or to
  /// the list it was opened from, from the rows of a section to the sections,
  /// and from those to the map.
  void stepBackInView() {
    if (hasSeatViewStep) return ignorePickerAction(closeSeatView());
    final map = state.snapshot?.map;
    if (map == null) return;
    final inPlace =
        map.view3DTargetSeatId != null || map.view3DFocusedSectionId != null;
    ignorePickerAction(switch (map) {
      _ when map.isList && map.listSectionId != null => overview(),
      _ when map.isVenue3D && map.view3DReturnsTo == null && inPlace =>
        setBuyerView(SeatLayerBuyerView.venue3D, resetView: true),
      _ => setBuyerView(map.view3DReturnsTo ?? SeatLayerBuyerView.map),
    });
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
