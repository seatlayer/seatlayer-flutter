/// One motion language for every native decision surface: scrim, seat card,
/// GA/table prompts and their exit, and the loading/failure overlay above
/// them. The canvas remains mounted underneath, so opening a card never resets
/// camera state or causes a map flash.
///
/// Split out of `picker_adaptive_layout.dart`: the composition root decides
/// *which* surface is up, and this file decides how one arrives and leaves.
library;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'picker_a11y.dart';
import 'picker_beside_seat.dart';
import 'picker_pressed_through_card.dart';
import 'picker_motion.dart';
import 'picker_seat_card_placement.dart';
import 'picker_selection_focus.dart';
import 'picker_spotlight_glass.dart';
import 'picker_spotlight_reach.dart';

export 'picker_spotlight_glass.dart';

/// The loading/failure overlay, fading out rather than popping.
///
/// The map is revealed by lifting this, so a hard cut is the one thing that
/// makes a finished load look like a second one starting.
class PickerStatusOverlay extends StatelessWidget {
  const PickerStatusOverlay({super.key, required this.overlay});

  /// What to cover the map with, or null to reveal it.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: overlay == null,
        child: AnimatedSwitcher(
          // Arriving is not animated: the overlay is up before the buyer sees
          // the route at all. Only its departure is watched.
          duration: Duration.zero,
          reverseDuration: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.exit,
          ),
          switchOutCurve: SeatLayerPickerMotion.easeExit,
          child: overlay ?? const SizedBox.shrink(),
        ),
      );
}

class PickerPromptTransition extends StatelessWidget {
  const PickerPromptTransition({
    super.key,
    required this.scrimColor,
    required this.child,
    this.seatCard = false,
    this.docked = false,
    this.anchor,
    this.veiled = false,
    this.beside,
    this.reach = pickerSpotlightOneSeat,
    this.follow,
    this.topInset = 0,
    this.bottomInset = 0,
    this.onDismiss,
    this.onCardTop,
    this.readingOrder,
  });

  final Color scrimColor;
  final Widget? child;

  /// Whether the prompt is a card at the foot.
  ///
  /// It rises from there, spotlights the seat it asks about, and the map
  /// behind it is still the way out. Dialogs are centred instead.
  final bool seatCard;

  /// Whether that card stands on the foot itself, from side to side, and does
  /// not float above it.
  final bool docked;

  /// Where on the map the seat was drawn, if the runtime said.
  ///
  /// The card no longer moves to it — it is a fixed sheet. The anchor is what
  /// the glass behind the card cuts its hole around, so the seat under
  /// discussion stays visible while the map around it recedes.
  final Offset? anchor;

  /// Whether the glass covers the whole map where there is no [anchor], behind
  /// a card at the foot that asks about no one place on it.
  final bool veiled;

  /// The seat a wide layout's card asks about, for a card that is not the
  /// phone's: it stands beside this place, and the map keeps its picture,
  /// because the card then never covers the seat.
  final PickerSeatPlace? beside;

  /// How far the hole reaches past the seat at [anchor], over the others the
  /// card asks about.
  final PickerSpotlightReach reach;

  /// Where the runtime reports the card's seat, every camera frame.
  ///
  /// Once a point has been heard for the seat, the hole is cut there instead
  /// of at [anchor], and only the glass rebuilds per point.
  final PickerSpotlightFollow? follow;

  /// The band of map the picker's own chrome is standing on, at the top.
  final double topInset;

  /// The same, at the bottom.
  final double bottomInset;

  /// Called when the buyer taps the map around the card.
  ///
  /// It is also what Escape does. A physical keyboard is not a phone
  /// accessory, but a switch control and an external keyboard both send it,
  /// and the buyer who reaches for it means the same thing the tap does: not
  /// this seat.
  final VoidCallback? onDismiss;

  /// Told where the top edge of the card at the foot is, in this widget's own
  /// coordinates, once it has been measured: the map moves out from under it.
  final ValueChanged<double>? onCardTop;

  /// Where the prompt sits in the picker's one reading order, if the host
  /// composition has one.
  final double? readingOrder;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final prompt = child;
    return _ordered(
      // While a prompt is up it is the only thing on the map worth hearing.
      // Everything painted before it — the map, its chrome, the dock — is
      // hidden from assistive technology, exactly as a modal route would hide
      // the page under it. The toasts and the cart sheet are painted after,
      // and stay audible on purpose: a toast is the answer to the press, and
      // the cart is what the seat is being added to.
      BlockSemantics(
        blocking: prompt != null,
        child: _escapable(
          IgnorePointer(
            ignoring: prompt == null,
            child: _overBlur(AnimatedSwitcher(
              duration: SeatLayerPickerMotion.of(
                context,
                seatCard
                    ? SeatLayerPickerMotion.cardEnter
                    : SeatLayerPickerMotion.enter,
              ),
              reverseDuration: SeatLayerPickerMotion.of(
                context,
                SeatLayerPickerMotion.exit,
              ),
              switchInCurve: SeatLayerPickerMotion.easeEnter,
              switchOutCurve: SeatLayerPickerMotion.easeExit,
              transitionBuilder: (current, animation) {
                if (reducedMotion) return current;
                final eased = CurvedAnimation(
                  parent: animation,
                  curve: SeatLayerPickerMotion.easeEnter,
                  reverseCurve: SeatLayerPickerMotion.easeExit,
                );
                if (seatCard) {
                  // It has one home, at the foot, and comes and goes the same
                  // short way however tall it is.
                  return FadeTransition(
                    opacity: eased,
                    child: AnimatedBuilder(
                      animation: eased,
                      builder: (context, inner) => Transform.translate(
                        offset: Offset(0, _cardTravel * (1 - eased.value)),
                        child: inner,
                      ),
                      child: current,
                    ),
                  );
                }
                return FadeTransition(
                  opacity: eased,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .035),
                      end: Offset.zero,
                    ).animate(eased),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: .965, end: 1).animate(eased),
                      child: current,
                    ),
                  ),
                );
              },
              child: prompt == null
                  ? const SizedBox.expand(
                      key: ValueKey<String>('picker-prompt-none'))
                  : _PromptBackdrop(
                      key: ValueKey<Object>((
                        prompt.runtimeType,
                        prompt.key ?? prompt.runtimeType,
                      )),
                      scrimColor:
                          beside == null ? scrimColor : const Color(0x00000000),
                      // Glass only for a seat card with a seat to spotlight.
                      // A prompt about no one seat has nothing to cut a hole
                      // around, and in the immersive scene the seat IS the
                      // picture.
                      spotlight: seatCard ? anchor : null,
                      veiled: seatCard && veiled,
                      reach: reach,
                      follow: follow,
                      onDismiss: onDismiss,
                      // Each prompt owns its own insets: a shared outer padding
                      // would keep a card at the foot from reaching the sides.
                      child: seatCard
                          ? _SeatCardFrame(
                              topInset: topInset,
                              bottomInset: bottomInset,
                              docked: docked,
                              onCardTop: onCardTop,
                              child: prompt,
                            )
                          : beside == null
                              ? Center(child: prompt)
                              : PickerSeatPoint(
                                  at: beside!.at,
                                  follow: follow,
                                  builder: (at) => PickerBesideSeat(
                                    at: at,
                                    table: beside!.table,
                                    child: prompt,
                                  ),
                                ),
                    ),
            )),
          ),
        ),
      ),
    );
  }

  /// [prompt] over the blurred map.
  ///
  /// The blur stands outside the prompt's own fade: inside a fading layer it
  /// would find nothing behind it to blur.
  Widget _overBlur(Widget prompt) => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PickerSpotlightBlur(
            at: child != null && seatCard ? anchor : null,
            whole: child != null && seatCard && veiled,
            reach: reach,
            follow: follow,
          ),
          prompt,
        ],
      );

  /// [child] at this composition's place in the picker's reading order.
  Widget _ordered(Widget child) {
    final order = readingOrder;
    return order == null ? child : seatLayerReadingOrder(order, child);
  }

  /// Escape answers the prompt the way a tap on the map around it does.
  Widget _escapable(Widget child) {
    final dismiss = onDismiss;
    if (dismiss == null) return child;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): dismiss,
      },
      child: child,
    );
  }
}

/// How far the seat card travels on arrival, in logical points.
const double _cardTravel = 14;

/// How much of the cart sheet is left while the card is asking its question.
///
/// The sheet is still readable — the buyer can see what is already in the cart
/// — but it is plainly not the surface being answered.
const double _confirmingDim = .58;

/// The map behind a prompt: glass, and a way out through it.
///
/// The map is never unmounted for this, so the venue stays present behind the
/// decision. Over the 3D scene the dim is transparent as well.
class _PromptBackdrop extends StatelessWidget {
  const _PromptBackdrop({
    super.key,
    required this.scrimColor,
    required this.onDismiss,
    required this.child,
    this.spotlight,
    this.veiled = false,
    this.reach = pickerSpotlightOneSeat,
    this.follow,
  });

  final Color scrimColor;

  /// Where the seat under discussion is, in this backdrop's own coordinates.
  ///
  /// When given, the glass has a hole in it there: the buyer is being asked
  /// about a seat and can still see it. Absent — the immersive scene, or a
  /// prompt about no seat in particular — the backdrop is flat.
  final Offset? spotlight;

  /// See [PickerPromptTransition.veiled].
  final bool veiled;

  /// See [PickerPromptTransition.reach].
  final PickerSpotlightReach reach;

  /// See [PickerPromptTransition.follow].
  final PickerSpotlightFollow? follow;

  final VoidCallback? onDismiss;
  final Widget child;

  /// The prompt goes, unless the press was on the way back to the venue.
  GestureTapUpCallback? _pressed(BuildContext context) {
    final dismiss = onDismiss;
    if (dismiss == null) return null;
    return (press) {
      final at = press.globalPosition;
      if (!PickerPressedThroughCard.pressAt(context, at)) dismiss();
    };
  }

  @override
  Widget build(BuildContext context) {
    final backdrop = spotlight == null
        ? veiled
            ? const PickerSpotlightVeil()
            : ColoredBox(color: scrimColor)
        : PickerSpotlightGlass(at: spotlight!, reach: reach, follow: follow);
    return Stack(
      children: [
        // The dismissing tap belongs to the backdrop, not to the whole area:
        // a detector wrapping both would take taps the card itself wanted.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _pressed(context),
            child: backdrop,
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// The map's controls while a seat card asks: gone, and out of reach.
///
/// A column of controls poking out beside the sheet that asks about a seat
/// reads as clutter, and none of them may be pressed while it asks.
class PickerControlsWhileAsking extends StatelessWidget {
  const PickerControlsWhileAsking({
    super.key,
    required this.asking,
    required this.child,
  });

  /// Whether a seat card is up.
  final bool asking;

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: asking,
        child: AnimatedOpacity(
          opacity: asking ? 0 : 1,
          duration: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.crossfade,
          ),
          child: child,
        ),
      );
}

/// The cart sheet while the seat card is up: dimmed, and out of reach.
///
/// A confirm card asks one question, and every other surface on the screen
/// has to stop offering answers to it while it does. The map's own chrome is
/// already behind the card's backdrop; the sheet is a sibling below the map,
/// so it is paused here instead — faded rather than hidden, because what is
/// already in the cart is context for the seat being decided on.
class PickerPausedWhileConfirming extends StatelessWidget {
  const PickerPausedWhileConfirming({
    super.key,
    required this.confirming,
    required this.child,
  });

  /// Whether a seat card is up.
  final bool confirming;

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: confirming,
        child: AnimatedOpacity(
          opacity: confirming ? _confirmingDim : 1,
          duration: SeatLayerPickerMotion.of(
            context,
            SeatLayerPickerMotion.exit,
          ),
          curve: SeatLayerPickerMotion.easeEnter,
          child: child,
        ),
      );
}

/// Holds a card at its one home, the foot of the area it has: standing on it
/// where it is [docked], above its chrome with some daylight where it is not.
///
/// It also measures the card, whose height is not known before it has been
/// laid out: the map has to be told what it covers.
class _SeatCardFrame extends StatelessWidget {
  const _SeatCardFrame({
    required this.topInset,
    required this.bottomInset,
    required this.docked,
    required this.onCardTop,
    required this.child,
  });

  final double topInset;
  final double bottomInset;
  final bool docked;
  final ValueChanged<double>? onCardTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final under = docked ? 0.0 : bottomInset;
    final rest = docked ? 0.0 : seatLayerConfirmCardRestInset;
    return LayoutBuilder(
      builder: (context, constraints) => CustomSingleChildLayout(
        delegate: _SeatCardLayout(
          topInset: topInset,
          bottomInset: under,
          restInset: rest,
          onCardTop: onCardTop,
        ),
        // Measured from the area's own top edge: a card too tall for the room
        // under the chrome there rises over it before it is drawn any smaller.
        child: _FitCardHeight(
          room: constraints.maxHeight -
              seatLayerConfirmCardTopInset -
              under -
              rest,
          child: SeatLayerConfirmCardRoomScope(
            docked: docked,
            room: seatLayerConfirmCardRoom(
              height: constraints.maxHeight,
              topInset: topInset,
              bottomInset: under,
              restInset: rest,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Draws the card scaled down when the map is too short to hold it.
///
/// A phone held sideways has little height, and a card whose lines and button
/// need more than all of it would run past the foot of the screen. Scaled to
/// [room], the whole card, its button included, stays where a press reaches
/// it. A card that fits is laid out and painted as it is.
class _FitCardHeight extends SingleChildRenderObjectWidget {
  const _FitCardHeight({required this.room, required super.child});

  final double room;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitCardHeight(room);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFitCardHeight renderObject,
  ) =>
      renderObject.room = room;
}

class _RenderFitCardHeight extends RenderProxyBox {
  _RenderFitCardHeight(this._room);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  /// 1 while the card fits; under 1 while it is drawn smaller.
  double _scale = 1;

  @override
  void performLayout() {
    final card = child;
    if (card == null) {
      size = constraints.smallest;
      return;
    }
    // At its own height, not the map's: capped by a short map, the card's
    // contents ran past its own box, and out of reach just the same.
    card.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    final height = card.size.height;
    _scale = height > _room && _room > 0 ? _room / height : 1;
    size = constraints.constrain(
      Size(card.size.width, height * _scale),
    );
  }

  /// Scaled about the card's top centre, so it keeps its own width's middle.
  Matrix4 get _transform => Matrix4.identity()
    ..setEntry(0, 0, _scale)
    ..setEntry(1, 1, _scale)
    ..setEntry(0, 3, size.width * (1 - _scale) / 2);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) return super.paint(context, offset);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer is TransformLayer ? layer as TransformLayer? : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_scale == 1) {
      return super.hitTestChildren(result, position: position);
    }
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_scale != 1) transform.multiply(_transform);
  }
}

/// Places the card from [seatLayerConfirmCardTop], and says where its top edge
/// has come to be.
class _SeatCardLayout extends SingleChildLayoutDelegate {
  const _SeatCardLayout({
    required this.topInset,
    required this.bottomInset,
    required this.restInset,
    required this.onCardTop,
  });

  final double topInset;
  final double bottomInset;
  final double restInset;
  final ValueChanged<double>? onCardTop;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = seatLayerConfirmCardTop(
      card: childSize,
      area: size,
      topInset: topInset,
      bottomInset: bottomInset,
      restInset: restInset,
    );
    if (onCardTop case final report?) {
      // Not from here: whoever hears it builds again.
      WidgetsBinding.instance.addPostFrameCallback((_) => report(top));
    }
    // A card narrower than the area stands in its middle.
    return Offset((size.width - childSize.width) / 2, top);
  }

  @override
  bool shouldRelayout(_SeatCardLayout oldDelegate) =>
      oldDelegate.topInset != topInset ||
      oldDelegate.bottomInset != bottomInset ||
      oldDelegate.restInset != restInset;
}
