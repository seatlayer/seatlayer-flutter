/// The map put behind glass while a seat card asks about one seat: a soft
/// blur where the platform can draw one, and a light veil, both clear in a
/// circle around the seat.
///
/// Split out of `picker_prompt_presentation.dart`. Not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'picker_motion.dart';
import 'picker_selection_focus.dart';
import 'picker_tokens.g.dart';

/// Whether a round blur can be drawn over the map here.
///
/// The map is a platform view. On Android it is drawn into a texture, so it
/// blurs like anything else. On iOS a backdrop blur over a platform view is
/// clipped to rectangles only and could not leave a round hole clear, so the
/// veil stands alone there, as it does for a buyer who asked for more
/// contrast.
bool pickerMapBlurs(BuildContext context) =>
    defaultTargetPlatform == TargetPlatform.android &&
    !MediaQuery.highContrastOf(context);

/// The seat's place, as the runtime reports it frame by frame.
///
/// The page moves the map on its own, a re-frame after a resize or a glide
/// still under way, and publishes no snapshot for it, so [at] can only be
/// where the seat was. A reported point is where it is.
class PickerSeatPoint extends StatelessWidget {
  /// Rebuilds [builder] with the seat's latest point.
  const PickerSeatPoint({
    super.key,
    required this.at,
    required this.follow,
    required this.builder,
  });

  /// Where the seat was in the last snapshot.
  final Offset at;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  /// Draws whatever stands at the seat.
  final Widget Function(Offset at) builder;

  @override
  Widget build(BuildContext context) {
    final follow = this.follow;
    if (follow == null) return builder(at);
    return ListenableBuilder(
      listenable: follow.points,
      builder: (context, _) => builder(follow.points.of(follow.seatId) ?? at),
    );
  }
}

/// The veil over the map, clear around the seat.
///
/// The card rests over a map that is otherwise fully legible, so the moment
/// of decision would compete with every other seat. The veil quiets the map,
/// and the hole in it is what makes it a spotlight rather than a curtain.
///
/// Never takes a pointer event of its own: a press has to reach the
/// dismissing detector underneath, exactly as a press on bare map does.
class PickerSpotlightGlass extends StatelessWidget {
  /// Creates the glass.
  const PickerSpotlightGlass({super.key, required this.at, this.follow});

  /// The centre of the clear hole, until [follow] has a point for its seat.
  final Offset at;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  @override
  Widget build(BuildContext context) => PickerSeatPoint(
        at: at,
        follow: follow,
        builder: (at) => PickerSpotlightHole(at: at),
      );
}

/// The veil itself, clear around [at].
class PickerSpotlightHole extends StatelessWidget {
  /// Creates the veil with its hole at [at].
  const PickerSpotlightHole({super.key, required this.at});

  /// The centre of the clear hole.
  final Offset at;

  @override
  Widget build(BuildContext context) {
    // The feather runs from the clear radius out to the full-strength one, so
    // the hole has no hard edge to read as a drawn circle.
    return IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => RadialGradient(
          center: Alignment(
            (at.dx / bounds.width) * 2 - 1,
            (at.dy / bounds.height) * 2 - 1,
          ),
          // A part of the box's WHOLE shorter side.
          radius: SeatLayerSizeTokens.confirmScrimFeatherRadius /
              bounds.shortestSide,
          colors: const <Color>[Color(0x00000000), Color(0xFF000000)],
          stops: const <double>[
            SeatLayerSizeTokens.confirmScrimClearRadius /
                SeatLayerSizeTokens.confirmScrimFeatherRadius,
            1,
          ],
        ).createShader(bounds),
        child: ColoredBox(
          color: Color.fromRGBO(
            0,
            0,
            0,
            pickerMapBlurs(context)
                ? SeatLayerOpacityTokens.confirmScrim
                : SeatLayerOpacityTokens.confirmScrimFlat,
          ),
        ),
      ),
    );
  }
}

/// The blur under the veil: none inside the clear circle, growing across the
/// feather to its full strength.
///
/// A backdrop blur cannot be masked by a gradient, so it is drawn in rings
/// that do not overlap, each a little stronger than the one inside it.
class PickerSpotlightBlur extends StatefulWidget {
  /// Blurs the map around [at]; null clears it again.
  const PickerSpotlightBlur({super.key, required this.at, this.follow});

  /// The centre of the clear circle, or null for no blur.
  final Offset? at;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  @override
  State<PickerSpotlightBlur> createState() => _PickerSpotlightBlurState();
}

class _PickerSpotlightBlurState extends State<PickerSpotlightBlur> {
  /// Where the blur was last centred, so it can clear in place.
  Offset? _last;

  @override
  Widget build(BuildContext context) {
    final at = pickerMapBlurs(context) ? widget.at : null;
    if (at != null) _last = at;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: at == null ? 0 : 1),
        duration: SeatLayerPickerMotion.of(
          context,
          at == null
              ? SeatLayerPickerMotion.exit
              : SeatLayerPickerMotion.cardEnter,
        ),
        builder: (context, strength, _) {
          final centre = _last;
          if (strength == 0 || centre == null) return const SizedBox.expand();
          return PickerSeatPoint(
            at: centre,
            follow: at == null ? null : widget.follow,
            // The rings around a seat near the map's edge reach past it. What
            // stands beside the map there, such as the prices, stays sharp.
            builder: (at) => ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  for (var ring = 0; ring < _rings; ring++)
                    ClipPath(
                      clipper: _Ring(at: at, ring: ring),
                      child: BackdropFilter(
                        filter:
                            _blur(strength * math.pow((ring + 1) / _rings, 2)),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static ImageFilter _blur(double strength) {
    final sigma = SeatLayerSizeTokens.confirmScrimBlur * strength;
    return ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.mirror,
    );
  }
}

/// How many steps the blur grows in.
const int _rings = 3;

/// One ring of the blur; the last one is everything outside the feather.
class _Ring extends CustomClipper<Path> {
  const _Ring({required this.at, required this.ring});

  final Offset at;
  final int ring;

  static double _radius(int ring) =>
      SeatLayerSizeTokens.confirmScrimClearRadius +
      (SeatLayerSizeTokens.confirmScrimFeatherRadius -
              SeatLayerSizeTokens.confirmScrimClearRadius) *
          ring /
          (_rings - 1);

  @override
  Path getClip(Size size) {
    final outer = Path();
    if (ring == _rings - 1) {
      outer.addRect(Offset.zero & size);
    } else {
      outer.addOval(Rect.fromCircle(center: at, radius: _radius(ring + 1)));
    }
    return outer
      ..addOval(Rect.fromCircle(center: at, radius: _radius(ring)))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(_Ring oldClipper) =>
      oldClipper.at != at || oldClipper.ring != ring;
}
