/// What the seat sees, at the top of its card. Not exported.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_seat_card_parts.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The view from the seat: the venue's own photograph, or the picture the map
/// draws of it.
///
/// The frame has its height from the start, so nothing under the buyer's thumb
/// moves when the picture lands. The whole of it is one button.
class PickerSeatCardView extends StatefulWidget {
  /// A frame for the picture that [load] brings.
  const PickerSeatCardView({
    super.key,
    required this.known,
    required this.load,
    required this.onLoaded,
    required this.onMissed,
    required this.onPressed,
    this.look,
    this.sightline,
  });

  /// The picture, where the card has had it before.
  final Uint8List? known;

  /// Fetches or draws the picture. Null is a seat without one.
  final Future<Uint8List?> Function() load;

  /// Told the picture.
  final ValueChanged<Uint8List> onLoaded;

  /// Told that there is none.
  final VoidCallback onMissed;

  /// Opens the photograph, or goes to the seat; null while the picker is busy.
  final VoidCallback? onPressed;

  /// The way to look, on the picture.
  final PickerCardLook? look;

  /// How far the seat is from the stage, in metres, where the page says it.
  final double? sightline;

  @override
  State<PickerSeatCardView> createState() => _PickerSeatCardViewState();
}

class _PickerSeatCardViewState extends State<PickerSeatCardView> {
  @override
  void initState() {
    super.initState();
    if (widget.known != null) return;
    // Once the card is on the screen: a picture must not hold up the answer to
    // the buyer's tap.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      Uint8List? bytes;
      try {
        bytes = await widget.load();
      } catch (_) {
        // A picture that cannot be had is a card without one, and no error.
      }
      if (!mounted) return;
      bytes == null ? widget.onMissed() : widget.onLoaded(bytes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final bytes = widget.known;
    const inset = SeatLayerSizeTokens.confirmViewInset;
    return ColoredBox(
      key: const ValueKey<String>('seatlayer.confirm-card.view'),
      color: pickerQuietGround(theme),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Semantics(
            container: true,
            button: true,
            image: true,
            enabled: widget.onPressed != null,
            label: strings.viewFromThisSeat,
            onTap: widget.onPressed,
            excludeSemantics: true,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                AnimatedOpacity(
                  opacity: bytes == null ? 0 : 1,
                  duration: SeatLayerPickerMotion.of(
                    context,
                    SeatLayerPickerMotion.crossfade,
                  ),
                  child: bytes == null
                      ? const SizedBox.expand()
                      : Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          // Bytes that are no picture leave the quiet ground.
                          errorBuilder: (_, __, ___) => const SizedBox.expand(),
                        ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: widget.onPressed,
                    focusColor: pickerAlpha(theme.accent, .28),
                  ),
                ),
              ],
            ),
          ),
          if (widget.sightline case final metres?)
            PositionedDirectional(
              start: inset,
              top: inset,
              child: IgnorePointer(child: _Sightline(metres: metres)),
            ),
          if (widget.look case final look?)
            PositionedDirectional(
              start: inset,
              end: inset,
              bottom: inset,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FocusTraversalOrder(
                  order: const NumericFocusOrder(3),
                  child: PickerCardLookButton(look: look, onPicture: true),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "About 12 m from the stage", on the venue's own photograph.
class _Sightline extends StatelessWidget {
  const _Sightline({required this.metres});

  final double metres;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: pickerPicturePlate,
          borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SeatLayerSizeTokens.confirmSightPadX,
            vertical: SeatLayerSizeTokens.confirmSightPadY,
          ),
          child: Text(
            // The page has rounded it already: "7", not "7.0".
            SeatLayerPickerScope.stringsOf(context).sightline(
              metres == metres.roundToDouble()
                  ? '${metres.round()}'
                  : '$metres',
            ),
            softWrap: false,
            style: TextStyle(
              color: pickerPlateInk,
              fontSize: SeatLayerSizeTokens.confirmSightFont,
              fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
              fontFamily: seatLayerPickerThemeOf(context).fontFamily,
            ),
          ),
        ),
      );
}
