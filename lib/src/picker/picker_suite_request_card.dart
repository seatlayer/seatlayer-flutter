/// The card of a suite that shows no price: what it is, and the way to ask.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../open_enums.dart';
import 'picker_a11y.dart';
import 'picker_blocked_regions.dart';
import 'picker_card_push.dart';
import 'picker_card_scroll.dart';
import 'picker_confirm_card.dart';
import 'picker_haptics.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_seat_card_face.dart';
import 'picker_seat_notes.dart';
import 'picker_styles.dart';
import 'picker_suite_request.dart';
import 'picker_suite_request_form.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The suite the buyer has pressed, which the organizer sells on request.
///
/// It draws `SeatLayerPickerController.suiteRequest` and nothing without one.
/// Its button opens the form, over the whole picker, and the form sends the
/// request; × takes the card down. The ready-made layout places it at the foot
/// of the map. In a layout of your own, put it over the map and switch on
/// `SeatLayerPickerOptions.suiteRequests`.
class SeatLayerSuiteRequestCard extends StatefulWidget {
  /// Creates the card for [request], or for the suite that is asked for now.
  const SeatLayerSuiteRequestCard({super.key, this.request, this.style});

  /// The suite on the card; defaults to the controller's own.
  final SeatLayerPickerSuiteRequest? request;

  /// Overrides [SeatLayerPickerStyles.confirmCardStyle] for this card.
  final SeatLayerSurfaceStyle? style;

  @override
  State<SeatLayerSuiteRequestCard> createState() =>
      _SeatLayerSuiteRequestCardState();
}

class _SeatLayerSuiteRequestCardState extends State<SeatLayerSuiteRequestCard> {
  /// The suite this card was opened for, and what was typed for it.
  String? _id;
  PickerSuiteFormState? _typed;
  bool _formOpen = false;

  bool _touched = false;
  bool _leaving = false;
  double _drag = 0;

  @override
  void dispose() {
    _typed?.dispose();
    super.dispose();
  }

  /// Another suite: a card and a form of its own.
  void _start(SeatLayerPickerController controller, String id) {
    _id = id;
    _typed?.dispose();
    _typed = PickerSuiteFormState()..addListener(_heard);
    _touched = false;
    _leaving = false;
    _drag = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.emitHaptic(PickerHapticCue.cardArrived);
    });
  }

  /// Sent after the buyer had gone back to the card: they are told all the
  /// same.
  void _heard() {
    if (mounted && !_formOpen && _typed?.sent == true) unawaited(_openForm());
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final request = widget.request ?? controller.suiteRequest;
    final options = SeatLayerPickerScope.optionsOf(context);
    final state = controller.state;
    if (request == null ||
        options.readOnly ||
        controller.seatView?.hasContent == true) {
      return const SizedBox.shrink();
    }
    if (_id != request.id) _start(controller, request.id);

    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final immersive = state.snapshot?.map.isVenue3D ?? false;
    final capabilities = state.snapshot?.capabilities ?? const <String>{};
    final busy = state.isBusy;
    final notes = seatLayerSuiteNotes(request.suite);
    final style =
        (theme.styles.confirmCardStyle ?? const SeatLayerSurfaceStyle())
            .merge(widget.style);

    // One way to look first, as on a seat's card: the venue in 3D, or inside
    // it the view from the seat that was pressed.
    final in3D =
        !immersive && options.enable3D && capabilities.contains('venue3d');
    final fromHere =
        !in3D && options.enableSeatView && capabilities.contains('seatView');
    final PickerCardLook? look = in3D
        ? (
            icon: Icons.view_in_ar_outlined,
            label: strings.seeItIn3D,
            name: strings.seeItIn3D,
            onPressed: busy
                ? null
                : () => ignorePickerAction(
                      controller.setBuyerView(
                        SeatLayerBuyerView.venue3D,
                        flyToSeatId: request.seatId,
                      ),
                    ),
          )
        : fromHere
            ? (
                icon: Icons.visibility_outlined,
                label: strings.viewFromHere,
                name: strings.viewFromThisSeat,
                onPressed: busy
                    ? null
                    : () => ignorePickerAction(
                          controller.openSeatViewById(request.seatId),
                        ),
              )
            : null;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: strings.seatIdentity(<String>[
        request.name,
        if (request.guestsText.isNotEmpty) request.guestsText,
        if (request.kindText.isNotEmpty) request.kindText,
        if (request.priceText.isNotEmpty) request.priceText,
      ]),
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: request.askText): _openForm,
        CustomSemanticsAction(label: strings.cancel): () =>
            unawaited(_close(controller)),
      },
      child: SeatLayerTypeScale.card(
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: FocusScope(
            autofocus: true,
            child: Align(
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.layout.confirmCardGutter,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: immersive
                        ? SeatLayerSizeTokens.confirmCardImmersiveMaxWidth
                        : theme.layout.confirmCardMaxWidth,
                    maxHeight: _maxHeight(context),
                  ),
                  child: Listener(
                    onPointerDown: (_) => _endInvite(),
                    child: GestureDetector(
                      onVerticalDragUpdate: (details) =>
                          setState(() => _drag += details.delta.dy),
                      onVerticalDragEnd: (details) {
                        if (pickerCardPushedAway(
                          _drag,
                          details.primaryVelocity ?? 0,
                        )) {
                          unawaited(_close(controller));
                        } else {
                          setState(() => _drag = 0);
                        }
                      },
                      child: Transform.translate(
                        offset: Offset(0, pickerCardPushed(_drag)),
                        child: PickerSeatCardSurface(
                          style: style,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _Head(
                                request: request,
                                color: pickerColor(
                                      state.categories
                                          .where((category) =>
                                              category.key ==
                                              request.categoryKey)
                                          .firstOrNull
                                          ?.color,
                                    ) ??
                                    theme.accent,
                              ),
                              if (notes.isNotEmpty)
                                Flexible(
                                  child: PickerCardScroll(
                                    ground: style.color ?? theme.surface,
                                    onOverflow: (_) {},
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: SeatLayerSizeTokens
                                            .confirmHeadGapBelow,
                                      ),
                                      child: SeatLayerSeatNotes(rows: notes),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: PickerCardAnswers(
                                  closeName: strings.cancel,
                                  onClose: () => unawaited(_close(controller)),
                                  closeStyle: theme.styles.secondaryButtonStyle,
                                  look: look,
                                  primaryStyle: theme.styles.primaryButtonStyle,
                                  primaryLabels: <String>[request.askText],
                                  primary: PickerSeatCardPrimary(
                                    label: request.askText,
                                    tick: false,
                                    invite: !_touched &&
                                        !SeatLayerPickerMotion.reduced(context),
                                    onInviteEnd: _endInvite,
                                    style: theme.styles.primaryButtonStyle,
                                    onPressed: _openForm,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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

  void _endInvite() {
    if (!_touched) setState(() => _touched = true);
  }

  /// The room the layout gives the card, and never less than its lines, one
  /// note and its button need.
  double _maxHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    final room = SeatLayerConfirmCardRoomScope.maybeOf(context) ??
        screen * seatLayerConfirmCardMaxHeightShare;
    final least = seatLayerScaledExtent(
      context,
      SeatLayerSizeTokens.minimumHitTarget * 4,
      max: SeatLayerTypeScaleTokens.card,
    );
    return room < least ? least : room;
  }

  /// The form over the picker, until the buyer comes back or it is sent.
  Future<void> _openForm() async {
    final typed = _typed;
    final controller = SeatLayerPickerScope.controllerOf(context);
    final request = widget.request ?? controller.suiteRequest;
    if (_formOpen || typed == null || request == null) return;
    _endInvite();
    _formOpen = true;
    controller.suiteFormOpen = true;
    try {
      await SeatLayerBlockedRegionScope.coverWhile(
        context,
        () => showPickerSuiteForm(context, request: request, typed: typed),
      );
    } finally {
      _formOpen = false;
      controller.suiteFormOpen = false;
    }
    // The organizer has it: the card would only ask again.
    if (typed.sent) ignorePickerAction(controller.dismissSuiteRequest());
  }

  Future<void> _close(SeatLayerPickerController controller) async {
    if (_leaving) return;
    _leaving = true;
    controller.emitHaptic(PickerHapticCue.cardCancelled);
    try {
      await controller.dismissSuiteRequest();
    } catch (_) {
      // Its light may stay on the map; the card has gone either way.
    }
  }
}

/// The suite's name and its guests, then what it is and "Price on request".
class _Head extends StatelessWidget {
  const _Head({required this.request, required this.color});

  final SeatLayerPickerSuiteRequest request;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final name = TextStyle(
      color: theme.text,
      fontSize: SeatLayerSizeTokens.confirmNameFontSize,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
      fontFamily: theme.fontFamily,
    );
    final kind = TextStyle(
      color: theme.mutedText,
      fontSize: SeatLayerSizeTokens.confirmMetaFontSize,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
      fontFamily: theme.fontFamily,
    );
    return ConstrainedBox(
      constraints:
          BoxConstraints(minHeight: theme.layout.confirmIdentityHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SeatLayerSizeTokens.confirmHeadPadX,
          SeatLayerSizeTokens.confirmHeadPadTop,
          SeatLayerSizeTokens.confirmHeadPadX,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PickerFirstLine(
              style: name,
              child: PickerCategoryDot(color: color),
            ),
            const SizedBox(width: SeatLayerSizeTokens.confirmHeadGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Semantics(
                    container: true,
                    child: PickerPlaceText(
                      section: request.name,
                      place: request.guestsText,
                      style: name,
                    ),
                  ),
                  if (request.kindText.isNotEmpty ||
                      request.priceText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: SeatLayerSizeTokens.confirmMetaGap,
                      ),
                      child: Semantics(
                        container: true,
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: <String>[
                                  request.kindText,
                                  if (request.kindText.isNotEmpty &&
                                      request.priceText.isNotEmpty)
                                    pickerFactSeparator,
                                ].join(),
                              ),
                              TextSpan(
                                text: request.priceText,
                                style: TextStyle(color: theme.text),
                              ),
                            ],
                          ),
                          style: kind,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
