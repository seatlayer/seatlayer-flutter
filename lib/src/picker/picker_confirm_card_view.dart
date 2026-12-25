// What the seat sees, at the top of its card in 3D.
//
// Over the map the card carries the photograph as a strip under the seat's
// name. In 3D the question is "how is it from there", so the view comes first
// and takes the card's whole width.
part of 'picker_confirm_card.dart';

/// The most of the screen's height the view takes.
const double _viewShare = .22;

/// The view's height where the card needs the room for something else.
const double _viewShort = 84;

/// Under this much room for the card, the view takes [_viewShort] of it.
const double _viewFullRoom = 300;

/// The view from the seat on its card in 3D: the venue's own photograph, or
/// the picture the open 3D view draws of it.
///
/// The frame has its height from the start, so nothing under the buyer's thumb
/// moves when the picture lands. A picture that does not come takes the frame
/// away again.
class _SeatViewLead extends StatefulWidget {
  const _SeatViewLead({
    super.key,
    required this.load,
    required this.known,
    required this.onLoaded,
    required this.onMissed,
    required this.short,
    required this.onPressed,
  });

  /// Fetches or draws the picture. Null is a seat without one.
  final Future<Uint8List?> Function() load;

  /// The picture, where the card has had it before.
  final Uint8List? known;

  final ValueChanged<Uint8List> onLoaded;
  final VoidCallback onMissed;

  /// Whether the card has little room to give.
  final bool short;

  /// Goes to the seat, or opens the photograph.
  final VoidCallback? onPressed;

  @override
  State<_SeatViewLead> createState() => _SeatViewLeadState();
}

class _SeatViewLeadState extends State<_SeatViewLead> {
  @override
  void initState() {
    super.initState();
    if (widget.known != null) return;
    // Once the card is on the screen: drawing the picture must not hold up
    // the answer to the buyer's tap.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final bytes = await widget.load();
      if (!mounted) return;
      if (bytes == null) {
        widget.onMissed();
      } else {
        widget.onLoaded(bytes);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final screen = MediaQuery.sizeOf(context).height;
    final bytes = widget.known;
    return ConstrainedBox(
      key: const ValueKey<String>('seatlayer.confirm-card.view'),
      constraints: BoxConstraints(
        maxHeight: widget.short ? _viewShort : screen * _viewShare,
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Semantics(
          container: true,
          button: true,
          enabled: widget.onPressed != null,
          label: strings.viewFromThisSeat,
          onTap: widget.onPressed,
          excludeSemantics: true,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const _ViewGround(),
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
                      ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: widget.onPressed,
                  focusColor: pickerAlpha(theme.accent, .28),
                ),
              ),
              PositionedDirectional(
                start: 8,
                bottom: 8,
                // The whole picture is the button; this says what it does.
                child: IgnorePointer(
                  child: _Pill(
                    icon: Icons.visibility_outlined,
                    label: strings.viewFromHere,
                    semanticsLabel: strings.viewFromHere,
                    onPlate: true,
                    onPressed: () {},
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a view's frame shows until its picture is there.
class _ViewGround extends StatelessWidget {
  const _ViewGround();

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(pickerAlpha(theme.accent, .22), theme.surface),
            Color.alphaBlend(pickerAlpha(theme.text, .12), theme.surface),
          ],
        ),
      ),
    );
  }
}
