/// The card itself, around whatever it asks: its place and its size, the view
/// on top, the words, its buttons, and the ways out of it. Not exported.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'picker_a11y.dart';
import 'picker_beside_seat.dart';
import 'picker_card_push.dart';
import 'picker_card_scroll.dart';
import 'picker_motion.dart';
import 'picker_seat_card_layout.dart';
import 'picker_seat_card_parts.dart';
import 'picker_seat_card_placement.dart';
import 'picker_styles.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// What a screen reader can do on the card without looking for the button.
typedef PickerCardAct = ({String label, VoidCallback act});

/// A card over the map that asks one question.
///
/// On the phone it is a sheet across the foot of the screen where the picker's
/// own layout says so, and a card with a gutter anywhere else. [wide] is the
/// card of the wide layout, which stands beside its seat.
class PickerCardShell extends StatefulWidget {
  /// A card about [spoken].
  const PickerCardShell({
    super.key,
    required this.spoken,
    required this.acts,
    required this.style,
    required this.onClose,
    required this.head,
    required this.parts,
    required this.answer,
    required this.answerLabels,
    this.look,
    this.other,
    this.view,
    this.wide = false,
    this.overMap = true,
    this.maxHeight,
  });

  /// The card's question, as one sentence.
  final String spoken;

  /// The card's answers, for a screen reader's own list of actions.
  final List<PickerCardAct> acts;

  /// The host's own surface, laid over the picker's.
  final SeatLayerSurfaceStyle style;

  /// Leaves the card without an answer, and says whether it is left; null
  /// while the picker is busy.
  final Future<bool> Function()? onClose;

  /// The card's first lines. It is told whether the way out stands beside
  /// them.
  final Widget Function(bool besideClose) head;

  /// What the card says under [head], from top to bottom.
  final List<Widget> parts;

  /// The card's filled button.
  final Widget answer;

  /// Every word [answer] may show.
  final List<String> answerLabels;

  /// The way to look first: on the view, or beside [answer] without one.
  final PickerCardLook? look;

  /// A second answer, which stands beside [answer] whether or not the card has
  /// a view, and in the place of [look].
  final PickerCardLook? other;

  /// The view from the seat, or null for a card without one.
  final Widget? view;

  /// Whether it is the wide layout's card.
  final bool wide;

  /// Whether the seat the card asks about is on the map behind it, and has to
  /// stay clear of a card with a view.
  final bool overMap;

  /// The room a layout of the host's own gives the card.
  final double? maxHeight;

  @override
  State<PickerCardShell> createState() => _PickerCardShellState();
}

class _PickerCardShellState extends State<PickerCardShell> {
  /// How far down the buyer has pushed the card, in logical points.
  double _drag = 0;

  /// The room in which the view had no place beside the words. In more than
  /// that it is tried again.
  double? _noViewIn;

  /// The last view, which is drawn while its frame folds.
  Widget? _lastView;

  Future<void> _settleDrag(double velocity) async {
    if (pickerCardPushedAway(_drag, velocity) &&
        (await widget.onClose?.call() ?? false)) {
      return;
    }
    if (mounted) setState(() => _drag = 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final scope = SeatLayerConfirmCardRoomScope.maybeOf(context);
    final docked = !widget.wide && (scope?.docked ?? false);
    // Beside its seat the card takes only its own width.
    final beside = PickerBesideSeat.of(context);
    final gutter = docked || beside ? 0.0 : theme.layout.confirmCardGutter;
    final maxWidth = docked
        ? SeatLayerSizeTokens.confirmSheetMaxWidth
        : widget.wide
            ? SeatLayerSizeTokens.confirmCardWideMaxWidth
            : theme.layout.confirmCardMaxWidth;
    // Never less than its first lines, one more and its button need, over what
    // the screen keeps free at its foot.
    final room = math.max<double>(
      seatLayerScaledExtent(
            context,
            SeatLayerSizeTokens.minimumHitTarget * 4,
            max: SeatLayerTypeScaleTokens.card,
          ) +
          (docked ? MediaQuery.paddingOf(context).bottom : 0),
      widget.maxHeight ??
          scope?.room?.words ??
          MediaQuery.sizeOf(context).height *
              seatLayerConfirmCardMaxHeightShare,
    );
    return Semantics(
      // A dialog: it says what it is, and has the focus while it is up.
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.spoken,
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        for (final (:label, :act) in widget.acts)
          CustomSemanticsAction(label: label): act,
      },
      child: SeatLayerTypeScale.card(
        child: FocusTraversalGroup(
          // The answer first, then the way out: a keyboard lands on what the
          // card is there for.
          policy: OrderedTraversalPolicy(),
          child: FocusScope(
            autofocus: true,
            child: Align(
              widthFactor: beside ? 1 : null,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(maxWidth: maxWidth, maxHeight: room),
                  child: widget.wide
                      ? _card(context, theme, strings.cancel, docked: false)
                      // Pushing the card down is a way out of it. It follows
                      // the finger until letting go is enough and then goes
                      // stiff, with reduced motion too: this is the buyer's
                      // own movement.
                      : GestureDetector(
                          onVerticalDragUpdate: widget.onClose == null
                              ? null
                              : (details) =>
                                  setState(() => _drag += details.delta.dy),
                          onVerticalDragEnd: widget.onClose == null
                              ? null
                              : (details) => unawaited(
                                    _settleDrag(details.primaryVelocity ?? 0),
                                  ),
                          onVerticalDragCancel: () {
                            if (_drag != 0) setState(() => _drag = 0);
                          },
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              // A sheet has nothing under it to show.
                              docked && _drag < 0 ? 0 : pickerCardPushed(_drag),
                            ),
                            child: _card(
                              context,
                              theme,
                              strings.cancel,
                              docked: docked,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    SeatLayerResolvedPickerTheme theme,
    String closeName, {
    required bool docked,
  }) =>
      PickerSeatCardSurface(
        style: widget.style,
        docked: docked,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final given = _noViewIn;
            final squeezed = given != null && constraints.maxHeight <= given;
            final view = squeezed ? null : widget.view;
            _lastView = view ?? (squeezed ? null : _lastView);
            return TweenAnimationBuilder<double>(
              // The frame of a picture that does not come folds. One without
              // room is gone at once: the card has only just been measured.
              tween: Tween<double>(end: view == null ? 0 : 1),
              duration: squeezed
                  ? Duration.zero
                  : SeatLayerPickerMotion.of(
                      context,
                      SeatLayerPickerMotion.thumbOut,
                    ),
              builder: (context, open, _) => _column(
                context,
                theme,
                closeName,
                docked: docked,
                view: open == 0 ? null : view ?? _lastView,
                viewUp: view != null,
                open: open,
              ),
            );
          },
        ),
      );

  Widget _column(
    BuildContext context,
    SeatLayerResolvedPickerTheme theme,
    String closeName, {
    required bool docked,
    required Widget? view,
    required bool viewUp,
    required double open,
  }) {
    final style = widget.style;
    final height = widget.wide
        ? SeatLayerSizeTokens.confirmViewWideHeight
        : theme.layout.confirmPhotoHeight;
    return PickerSeatCardColumn(
      view: view,
      viewHeight: height * open,
      viewRoom: widget.overMap && widget.maxHeight == null
          ? SeatLayerConfirmCardRoomScope.maybeOf(context)?.room?.withView ??
              double.infinity
          : double.infinity,
      viewMinHeight: viewUp && open == 1
          ? math.min(height, SeatLayerSizeTokens.confirmViewMinHeight)
          : 0,
      onViewDropped: !viewUp
          ? null
          : (room) {
              if (mounted && _noViewIn != room) {
                setState(() => _noViewIn = room);
              }
            },
      closeInset: viewUp ? SeatLayerSizeTokens.confirmViewInset : 4,
      close: FocusTraversalOrder(
        order: const NumericFocusOrder(2),
        child: PickerCardClose(
          name: closeName,
          onPicture: viewUp,
          onPressed: widget.onClose == null
              ? null
              : () => unawaited(widget.onClose!()),
          style: theme.styles.secondaryButtonStyle,
        ),
      ),
      body: PickerCardScroll(
        ground: style.color ?? theme.surface,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            SeatLayerSizeTokens.confirmBodyPadX,
            SeatLayerSizeTokens.confirmBodyPadTopBare -
                open *
                    (SeatLayerSizeTokens.confirmBodyPadTopBare -
                        SeatLayerSizeTokens.confirmBodyPadTop),
            SeatLayerSizeTokens.confirmBodyPadX,
            SeatLayerSizeTokens.confirmBodyPadBottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              widget.head(!viewUp),
              for (final part in widget.parts)
                Padding(
                  padding: const EdgeInsets.only(
                    top: SeatLayerSizeTokens.confirmBodyGap,
                  ),
                  child: part,
                ),
            ],
          ),
        ),
      ),
      foot: PickerCardGo(
        answer: widget.answer,
        answerLabels: widget.answerLabels,
        answerStyle: theme.styles.primaryButtonStyle,
        look: widget.other ?? (viewUp ? null : widget.look),
        bottom: docked ? MediaQuery.paddingOf(context).bottom : 0,
      ),
    );
  }
}
