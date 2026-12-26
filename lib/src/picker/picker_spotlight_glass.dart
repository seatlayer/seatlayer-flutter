/// The map put behind glass while a seat card asks: a soft blur where the
/// platform can draw one, and a light veil, both clear in one circle over the
/// seats the card asks about.
///
/// Split out of `picker_prompt_presentation.dart`. Not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'picker_motion.dart';
import 'picker_selection_focus.dart';
import 'picker_spotlight_reach.dart';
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

/// The clear circle in the glass: over the pressed seat, and over those the
/// card asks about with it.
///
/// It follows the pressed seat point by point, and takes its time only where
/// the seats asked about have changed.
class PickerSpotlightCircle extends StatelessWidget {
  /// Rebuilds [builder] with the circle as it is now.
  const PickerSpotlightCircle({
    super.key,
    required this.at,
    required this.reach,
    required this.follow,
    required this.builder,
  });

  /// Where the pressed seat is, until [follow] has a point for it.
  final Offset at;

  /// How far the circle reaches past the pressed seat's own.
  final PickerSpotlightReach reach;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  /// Draws around `centre`; `spread` widens every radius of one seat's circle.
  final Widget Function(Offset centre, double spread) builder;

  @override
  Widget build(BuildContext context) =>
      TweenAnimationBuilder<PickerSpotlightReach>(
        tween: PickerSpotlightReachTween(end: reach),
        duration: SeatLayerPickerMotion.of(
          context,
          SeatLayerPickerMotion.cardEnter,
        ),
        curve: SeatLayerPickerMotion.easeEnter,
        builder: (context, reach, _) => PickerSeatPoint(
          at: at,
          follow: follow,
          builder: (at) => builder(at + reach.offset, reach.spread),
        ),
      );
}

/// The veil over the map, clear around the seats the card asks about.
///
/// The card rests over a map that is otherwise fully legible, so the moment
/// of decision would compete with every other seat. The veil quiets the map,
/// and the hole in it is what makes it a spotlight rather than a curtain.
///
/// Never takes a pointer event of its own: a press has to reach the
/// dismissing detector underneath, exactly as a press on bare map does.
class PickerSpotlightGlass extends StatelessWidget {
  /// Creates the glass.
  const PickerSpotlightGlass({
    super.key,
    required this.at,
    this.reach = pickerSpotlightOneSeat,
    this.follow,
  });

  /// Where the pressed seat is, until [follow] has a point for it.
  final Offset at;

  /// How far the clear hole reaches past the pressed seat's own.
  final PickerSpotlightReach reach;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  @override
  Widget build(BuildContext context) => PickerSpotlightCircle(
        at: at,
        reach: reach,
        follow: follow,
        builder: (centre, spread) =>
            PickerSpotlightHole(at: centre, spread: spread),
      );
}

/// The veil over the whole map, for a card that asks about no one place on it.
class PickerSpotlightVeil extends StatelessWidget {
  /// Creates the veil.
  const PickerSpotlightVeil({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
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
      );
}

/// The veil itself, clear around [at].
class PickerSpotlightHole extends StatelessWidget {
  /// Creates the veil with its hole at [at].
  const PickerSpotlightHole({super.key, required this.at, this.spread = 0});

  /// The centre of the clear hole.
  final Offset at;

  /// How much wider the hole is than one seat's.
  final double spread;

  @override
  Widget build(BuildContext context) {
    // The feather runs from the clear radius out to the full-strength one, so
    // the hole has no hard edge to read as a drawn circle.
    final clear = SeatLayerSizeTokens.confirmScrimClearRadius + spread;
    final feather = SeatLayerSizeTokens.confirmScrimFeatherRadius + spread;
    return IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => RadialGradient(
          center: Alignment(
            (at.dx / bounds.width) * 2 - 1,
            (at.dy / bounds.height) * 2 - 1,
          ),
          // A part of the box's WHOLE shorter side.
          radius: feather / bounds.shortestSide,
          colors: const <Color>[Color(0x00000000), Color(0xFF000000)],
          stops: <double>[clear / feather, 1],
        ).createShader(bounds),
        child: const PickerSpotlightVeil(),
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
  const PickerSpotlightBlur({
    super.key,
    required this.at,
    this.whole = false,
    this.reach = pickerSpotlightOneSeat,
    this.follow,
  });

  /// Where the pressed seat is, or null for no blur.
  final Offset? at;

  /// Whether the whole map is blurred where [at] is null, for a card that asks
  /// about no one place on it.
  final bool whole;

  /// How far the clear circle reaches past the pressed seat's own.
  final PickerSpotlightReach reach;

  /// The runtime's own reports of where the seat is, every camera frame.
  final PickerSpotlightFollow? follow;

  @override
  State<PickerSpotlightBlur> createState() => _PickerSpotlightBlurState();
}

class _PickerSpotlightBlurState extends State<PickerSpotlightBlur> {
  /// The circle the blur last had, and its seat, so it can clear in place. A
  /// blur of the whole map has no `at`.
  ({Offset? at, PickerSpotlightReach reach, String? seatId})? _last;

  @override
  Widget build(BuildContext context) {
    final up = pickerMapBlurs(context) && (widget.at != null || widget.whole);
    if (up) {
      _last = (
        at: widget.at,
        reach: widget.reach,
        seatId: widget.follow?.seatId,
      );
    }
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: up ? 1 : 0),
        duration: SeatLayerPickerMotion.of(
          context,
          up ? SeatLayerPickerMotion.cardEnter : SeatLayerPickerMotion.exit,
        ),
        builder: (context, strength, _) {
          final last = _last;
          if (strength == 0 || last == null) return const SizedBox.expand();
          final at = last.at;
          if (at == null) {
            return ClipRect(
              child: BackdropFilter(
                filter: _blur(strength),
                child: const SizedBox.expand(),
              ),
            );
          }
          return PickerSpotlightCircle(
            // Another seat's card has a circle of its own from the start.
            key: ValueKey<String?>(last.seatId),
            at: at,
            reach: last.reach,
            follow: up ? widget.follow : null,
            // The rings around a seat near the map's edge reach past it. What
            // stands beside the map there, such as the prices, stays sharp.
            builder: (centre, spread) => ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  for (var ring = 0; ring < _rings; ring++)
                    ClipPath(
                      clipper: _Ring(at: centre, spread: spread, ring: ring),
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
  const _Ring({required this.at, required this.spread, required this.ring});

  final Offset at;
  final double spread;
  final int ring;

  double _radius(int ring) =>
      SeatLayerSizeTokens.confirmScrimClearRadius +
      spread +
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
      oldClipper.at != at ||
      oldClipper.spread != spread ||
      oldClipper.ring != ring;
}
