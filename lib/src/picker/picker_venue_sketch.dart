import 'package:flutter/widgets.dart';

import 'picker_models.dart';
import 'picker_motion.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';

/// The page draws the venue's own blocks while it builds the map.
///
/// The chart reaches the page a good second before a phone can show its map:
/// every seat is worked out in between. This SDK covers the page in that time
/// and cannot know the venue, so the page draws it and says so.
const String seatLayerVenueSketchEvent = 'picker.venueShown';

/// `init.config.venueSketch`: what the blocks stand on, and what will cover
/// them. An older page ignores it.
///
/// Null where [ground] lets the app's own picture through: the blocks need a
/// ground to stand on until the map takes their place.
Map<String, Object?>? pickerVenueSketchConfig({
  required Color ground,
  required Color ink,
  SeatLayerViewportInsets? insets,
  SeatLayerViewportInsets? insets3D,
}) {
  if (_argb(ground) >>> 24 != 0xFF) return null;
  return <String, Object?>{
    'ground': _hex(ground),
    'ink': _hex(ink),
    if (insets != null) 'insets': insets.toBridgePayload(),
    if (insets3D != null) 'insets3D': insets3D.toBridgePayload(),
  };
}

// `value` keeps this SDK source-compatible with Flutter 3.19.
// ignore: deprecated_member_use
int _argb(Color color) => color.value;

String _hex(Color color) =>
    '#${(_argb(color) & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// The ground of the loading picture, over the map area.
///
/// It clears once the venue stands on the page under it. It still takes the
/// taps: there is no map to press yet.
class PickerLoadingCover extends StatelessWidget {
  /// Creates the cover with the loading picture on it.
  const PickerLoadingCover({
    super.key,
    required this.color,
    required this.child,
  });

  /// The ground while there is no venue to show.
  final Color color;

  /// The loading picture.
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: SeatLayerPickerScope.controllerOf(context).venueShown,
        child: child,
        builder: (context, shown, child) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AnimatedOpacity(
              opacity: shown ? 0 : 1,
              duration: pickerVenueFade(context),
              child: ColoredBox(color: color),
            ),
            child!,
          ],
        ),
      );
}

/// How long the loading picture takes to give way to the venue.
Duration pickerVenueFade(BuildContext context) => SeatLayerPickerMotion.of(
      context,
      const Duration(milliseconds: SeatLayerMotionTokens.exit),
    );
