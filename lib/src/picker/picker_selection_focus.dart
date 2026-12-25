/// The candidate seat, as the runtime paints it.
///
/// A tapped seat is in `selection` from the moment it is tapped, and every
/// selected seat is drawn the same way — whether it is the one a card is
/// standing over or one of five the buyer settled minutes ago. On a map of
/// several thousand seats that leaves the buyer hunting for the seat they are
/// being asked about.
///
/// The web picker separates the two by telling the runtime which seat the card
/// is asking about: the runtime rings that one seat and pales its neighbours,
/// and clears the ring when the card goes. This is the same instruction, over
/// the bridge — paint, and nothing but paint.
library;

import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:meta/meta.dart';

import '../bridge/bridge_protocol.dart';
import '../json.dart';
import '../seat_layer_error.dart';
import 'picker_models.dart';
import 'seat_layer_picker_controller.dart';

/// The bridge command, named once so the gate and the send cannot drift.
@internal
const String seatLayerSelectionFocusCommand = 'picker.setSelectionFocus';

/// The capability under which a seat's card can take the seats beside it.
@internal
const String seatLayerSeatsTogetherCapability = 'seats-together-v1';

/// The capability under which the runtime reports where the focused seat is.
@internal
const String seatLayerSeatFocusPointCapability = 'seat-focus-point-v1';

/// The runtime's report of where the focused seat is on screen.
///
/// `{ seatId, x, y }` in the map surface's own coordinates, the space of
/// `selection[].screenPoint`: once when the focus is set, then on every camera
/// frame while it stays set, whoever moved the camera. Nothing is sent once
/// the focus is cleared or the seat has left the selection.
@internal
const String seatLayerFocusPointEvent = 'picker.focusPoint';

/// The point a `picker.focusPoint` [payload] reports for [seatId].
///
/// Null for another seat, and for anything that is not a whole, finite point:
/// half a point would aim the spotlight at the map's top-left corner.
@internal
Offset? seatLayerFocusPointFor(Object? payload, String seatId) {
  if (jStr(jGet(payload, 'seatId')) != seatId) return null;
  final x = jDouble(jGet(payload, 'x'));
  final y = jDouble(jGet(payload, 'y'));
  if (x == null || y == null || !x.isFinite || !y.isFinite) return null;
  return Offset(x, y);
}

/// Where the runtime last reported the focused seat, for the glass behind the
/// seat card to follow.
///
/// Only the glass listens, so a point a frame rebuilds the glass and nothing
/// around it.
@internal
final class PickerFocusPoint extends ChangeNotifier {
  String? _seatId;
  Offset? _at;

  /// The newest point heard for [seatId] since it was last focused, if any.
  Offset? of(String seatId) => seatId == _seatId ? _at : null;

  /// [seatId] is now the focused seat.
  ///
  /// Points heard before are for an earlier card, which may have stood over
  /// this same seat before the map moved. Quiet, because the focus is set from
  /// the chrome's build and the glass is built after it in the same pass. A
  /// cleared focus keeps the last point: the glass fading out with its card
  /// stays where it was.
  void focus(String seatId) {
    _seatId = seatId;
    _at = null;
  }

  /// A `picker.focusPoint` [payload]; one for another seat is ignored.
  void hear(Object? payload) {
    final seatId = _seatId;
    final at = seatId == null ? null : seatLayerFocusPointFor(payload, seatId);
    if (at == null || at == _at) return;
    _at = at;
    notifyListeners();
  }
}

/// The seat a spotlight follows, and where its points are heard.
@internal
typedef PickerSpotlightFollow = ({PickerFocusPoint points, String seatId});

/// The one paint-only selection command.
extension SeatLayerPickerSelectionFocus on SeatLayerPickerController {
  /// Whether the mounted runtime paints a candidate seat.
  ///
  /// Gated on the command being in the bundle's own `hello` table rather than
  /// on a capability string: this changes nothing a snapshot reports, so the
  /// command table IS the whole contract. An older runtime advertises neither
  /// and is left drawing every selected seat alike, exactly as before.
  bool get supportsSelectionFocus =>
      mapController.bundleInfo?.supportsCommand(
        seatLayerSelectionFocusCommand,
      ) ==
      true;

  /// Whether the card of a seat can take the free seats beside it too.
  bool get supportsSeatsTogether =>
      supportsSelectionFocus &&
      mapController.bundleInfo?.supportsCapability(
            seatLayerSeatsTogetherCapability,
          ) ==
          true;

  /// Paint [seatId] as the seat the buyer is being asked about, or clear the
  /// candidate with `null`.
  ///
  /// Without [count] this is paint only: it selects nothing, holds nothing and
  /// moves no camera, so it is safe on a read-only picker. With it, the page
  /// also chooses the free seats beside [seatId], [count] in all, and reports
  /// them as [SeatLayerPickerSnapshot.together]; a page that cannot do that
  /// ignores it. Neither carries a busy action: a buyer must not watch the
  /// chrome grey out because a card opened over a seat.
  ///
  /// Nothing is sent to a runtime that does not advertise the command. One
  /// that advertises it and still answers `unsupported_command` is not a
  /// failure the buyer has anything to do with either — the seat is simply
  /// painted the way it was before — so that one code is swallowed rather than
  /// published as an action error. Every other failure surfaces as usual.
  Future<void> setSelectionFocus(String? seatId, {int? count}) async {
    if (!supportsSelectionFocus) return;
    try {
      await runPickerMutation(
        seatLayerSelectionFocusCommand,
        <String, Object?>{
          'seatId': seatId,
          if (count != null && supportsSeatsTogether) 'count': count,
        },
        SeatLayerPickerBusyAction.none,
      );
    } on SeatLayerError catch (error) {
      if (error.code != BridgeErrorCode.unsupportedCommand) rethrow;
      // Only ours to take back: anything else that has landed on the state
      // since is a live failure with chrome of its own.
      if (identical(value.error, error)) value = value.withoutError();
    }
  }
}
