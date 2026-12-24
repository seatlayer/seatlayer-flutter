/// Where the pieces over a wide map stand while the 3D scene's own chrome is
/// drawn over it.
library;

import 'package:flutter/widgets.dart';

import 'picker_connection_status.dart';
import 'picker_phone_top.dart';
import 'picker_tokens.g.dart';
import 'picker_venue_3d.dart';

/// The arithmetic of the wide map's top line and its column's foot.
abstract final class PickerWideScene {
  /// The small plan of the venue the page draws at the left of the scene's
  /// foot, once the scene is aimed at a seat.
  static const double _planHeight = 104;

  /// Where the test badge and the connection status start: under
  /// `‹ Back to venue` while it is up.
  static double top({required bool backPill}) =>
      PickerPhoneTop.inset +
      (backPill ? SeatLayerVenue3D.backPillHeight + PickerPhoneTop.gap : 0);

  /// Where the connection status goes on that line, beside the test badge.
  static PickerConnectionStatusPlace connectionPlace({
    required double top,
    required double badge,
  }) =>
      PickerPhoneTop.connectionPlace(
        top: top,
        badgeWidth: badge,
        controlWidth: 0,
        maxWidth: 360,
      );

  /// Where the column of controls ends: over the scene's row of buttons while
  /// that is drawn. Where the interface reads from right to left the column is
  /// at the left, so it stands over the page's plan as well.
  static double columnFoot(BuildContext context, {required bool sceneRow}) {
    if (!sceneRow) return PickerPhoneTop.inset;
    final atTheLeft = Directionality.of(context) == TextDirection.rtl;
    return PickerPhoneTop.inset +
        PickerPhoneTop.gap +
        (atTheLeft ? _planHeight : SeatLayerSizeTokens.minimumHitTarget);
  }
}
