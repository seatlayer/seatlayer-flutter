import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import '../open_enums.dart';
import 'picker_camera_actions.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_options.dart';
import 'picker_accessibility.dart';
import 'picker_blocked_regions.dart';
import 'picker_map_disc.dart';
import 'picker_accessibility_popover.dart';
import 'picker_tokens.g.dart';
import 'picker_venue_places.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';
import 'picker_a11y.dart';
import 'picker_tap_area.dart';

/// The dark glass every piece of 3D chrome is drawn on.
///
/// Deliberately theme-independent: this floats over a rendered venue, not over
/// the picker's own ground, and white chrome over a lit stage reads as a
/// mistake in either palette. One recipe — a near-black fill at 62 %, a
/// one-point white hairline at 22 %, and a six-point blur behind both — so the
/// back pill, the deck's chips and the caption cannot drift apart.
Widget seatLayerImmersiveGlass({
  required Widget child,
  double blur = SeatLayerSizeTokens.immersiveGlassBlur,
  Color fill = SeatLayerDarkTokens.immersiveGlass,
  Color border = SeatLayerDarkTokens.immersiveGlassBorder,
  bool circular = false,
  double? radius,
}) {
  final ShapeBorder shape = circular
      ? CircleBorder(side: BorderSide(color: border))
      : radius != null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(color: border),
            )
          : StadiumBorder(side: BorderSide(color: border));
  return ClipRRect(
    clipper: _GlassClipper(circular: circular, radius: radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: DecoratedBox(
        decoration: ShapeDecoration(color: fill, shape: shape),
        child: child,
      ),
    ),
  );
}

/// The glass's own shape as a rounded rectangle.
///
/// On iOS the map is a view of the system, and its blur can be cut by nothing
/// but a rounded rectangle: under a path it keeps its square corners.
class _GlassClipper extends CustomClipper<RRect> {
  const _GlassClipper({required this.circular, required this.radius});

  final bool circular;
  final double? radius;

  @override
  RRect getClip(Size size) {
    final most = size.shortestSide / 2;
    final box = circular
        ? Rect.fromCircle(center: size.center(Offset.zero), radius: most)
        : Offset.zero & size;
    // No more than the box has room for: the system draws a larger one askew.
    final corner = circular ? most : math.min(radius ?? most, most);
    return RRect.fromRectAndRadius(box, Radius.circular(corner));
  }

  @override
  bool shouldReclip(_GlassClipper oldClipper) =>
      oldClipper.circular != circular || oldClipper.radius != radius;
}

/// The controls that sit on the map itself.
///
/// On a phone they go to the map's anchor regions — Map/3D top-right, and one
/// column bottom-right: the ♿ filter disc, then `+`, `−` and the whole venue.
///
/// The ♿ disc used to stand alone in the map's bottom-left corner, opposite
/// the stack of zoom discs. One control facing four, in the corner the floor
/// selector already owns, read as something the layout had forgotten — so it
/// is IN THIS COLUMN now, above `+`, on both layouts, which is where a buyer
/// already looks for the controls that act on the map. A control about who can
/// sit where does not belong below the controls about how close the camera is.
///
/// The corner carried one disc before, and each of the two absences had an
/// argument. Pinch already zooms in, so `+` was noise; fit-to-venue made the
/// same journey as `−` in one jump, with nothing on either round button saying
/// which was which. Together they left a buyer who had pinched to a camera
/// between the whole-venue fit and the seats — section blocks on screen, no
/// seats, the venue not framed — with a single control, and that control read
/// "no seats visible" as "you are already home" and dimmed itself. Nothing
/// left to press.
///
/// Three discs, each saying a different thing: `+` steps in, `−` walks one
/// rung back out (out of the section, then out to the venue), and the
/// frame puts the whole venue on screen from any depth. They dim in place rather
/// than coming and going under the buyer's thumb, and the two back-out discs
/// dim from ONE reading — the runtime's own fit pose — so they can never
/// disagree about whether there is a venue left to go back to.
///
/// The wide layout keeps the vertical rail, where there is room for it.
///
/// Over a 3D view that names its places the same controls stand while no seat is
/// the target, and the zoom is always live: the scene has no rungs.
class SeatLayerPickerMapControls extends StatelessWidget {
  /// Creates the map controls for the current layout.
  const SeatLayerPickerMapControls({
    super.key,
    this.compact = false,
    this.edgeInset = SeatLayerSizeTokens.mapAnchorInset,
    this.bottomInset = 0,
    this.topInset = 0,
    this.includeViewModeControl = true,
    this.besideVenue3D = false,
    this.accessibilityControl,
  });

  /// Whether to render the phone's corner placement.
  final bool compact;

  /// Distance from each screen edge.
  final double edgeInset;

  /// Extra space to leave at the bottom, so controls ride above the dock bar.
  final double bottomInset;

  /// The highest the phone's control column may reach: under whatever
  /// stands on the map's top line on its side, with the gap it keeps.
  ///
  /// The column never climbs past it: on a map too short for the column, as
  /// on a phone held sideways, the column flows into a second one beside it.
  /// A host that draws the Map/3D control or a band of its own across the
  /// map's top passes where the column must stop. Zero keeps it inside the
  /// map's own edge.
  final double topInset;

  /// Whether the Map/3D control belongs to this stack.
  ///
  /// The turnkey phone layout draws the price legend and the Map/3D control as
  /// one top rail, so the two cannot land on top of each other whatever the
  /// translated labels measure. It therefore takes the control out of here and
  /// places it itself. A host composing its own layout keeps the default.
  final bool includeViewModeControl;

  /// Whether a `SeatLayerVenue3D` is on the same map. It has the way back to
  /// the venue and the rotate and move pair of the older 3D gestures itself,
  /// so in 3D the wide column leaves both out.
  final bool besideVenue3D;

  /// The control drawn at the head of the map's control column.
  ///
  /// Null draws the picker's own [SeatLayerPickerAccessibilityFilters]. The
  /// drop-in layout passes whatever `builders.accessibilityFilters` returns,
  /// so a host that replaces the filter control still has it placed here
  /// rather than having to rebuild the column around it.
  final Widget? accessibilityControl;

  /// What the phone's column covers, from the map's bottom right corner, with
  /// the air a venue keeps from it. Null when the host has turned all its discs
  /// off. Read from right to left the column stands in the other corner, so
  /// only its height counts.
  @internal
  static Size? phoneCorner(
    SeatLayerPickerChromeOptions chrome,
    TextDirection direction,
  ) {
    final discs = <bool>[
      chrome.showAccessibilityControl,
      chrome.zoomControlsFor(phone: true),
      chrome.zoomToFitControlFor(phone: true),
    ].where((shown) => shown).length;
    if (!chrome.showMapControls || discs == 0) return null;
    const disc = SeatLayerSizeTokens.mapControlSize;
    const edge = SeatLayerSizeTokens.mapAnchorInset + _venueAir;
    return Size(
      direction == TextDirection.ltr ? edge + disc : 0,
      edge + discs * disc + (discs - 1) * SeatLayerSizeTokens.zoomColumnGap,
    );
  }

  /// The least room between a venue and the column, as on the web.
  static const double _venueAir = 8;

  @override
  Widget build(BuildContext context) =>
      compact ? _CornerControls(this) : _RailControls(this);
}

class _RailControls extends StatelessWidget {
  const _RailControls(this.owner);

  final SeatLayerPickerMapControls owner;

  @override
  Widget build(BuildContext context) {
    final state = SeatLayerPickerScope.stateOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final chrome = options.chrome;
    final map = state.snapshot?.map;
    final inScene = map?.scenePlaces != null;
    final sceneHasItsOwn = owner.besideVenue3D && map?.isVenue3D == true;
    return AnimatedSize(
      duration: SeatLayerPickerMotion.of(context, SeatLayerPickerMotion.pop),
      curve: SeatLayerPickerMotion.easeEnter,
      // Anchored at its foot, so a control joining the top grows the column
      // upward and moves nothing under the pointer.
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          // TOP TO BOTTOM: the way back, what kind of map, what it shows, how
          // close. The way back to the whole venue joins the top only while a
          // section fills the map, so it never pushes the others down under a
          // pointer already on its way to them; Map | 3D heads the column
          // otherwise; then display options, then `+` and `−`.
          // Over a 3D view that names its places the whole-venue disc stands
          // there instead, at all times.
          if (inScene && chrome.zoomToFitControlFor(phone: false))
            const SeatLayerPickerShowWholeVenueButton(),
          if (!inScene &&
              !sceneHasItsOwn &&
              chrome.overviewControlFor(phone: false) &&
              map?.focusedSection != null)
            const SeatLayerPickerOverviewButton(),
          if (chrome.showViewModeControl &&
              options.enable3D &&
              state.snapshot?.capabilities.contains('venue3d') == true)
            const SeatLayerPickerViewModeButton(),
          if (chrome.showViewModeControl &&
              _offersList(SeatLayerPickerScope.controllerOf(context), options))
            const SeatLayerPickerListButton(),
          if (!sceneHasItsOwn &&
              map?.isVenue3D == true &&
              options.touchNavigation3D == SeatLayer3DTouchNavigation.classic)
            const SeatLayerPicker3DNavigationModeButton(),
          // Here its options open as a popover beside it, not a sheet.
          if (chrome.showAccessibilityControl)
            SeatLayerAccessPopoverAnchor(
              child: owner.accessibilityControl ??
                  const SeatLayerPickerAccessibilityFilters(compact: true),
            ),
          if (chrome.zoomControlsFor(phone: false) &&
              map?.isList != true) ...<Widget>[
            const SeatLayerPickerZoomInButton(),
            const SeatLayerPickerZoomOutButton(),
          ],
          // Only where the host asks for it: the colour-blind palette is a
          // switch in the display options already, and a second copy here
          // was the same choice twice.
          if (chrome.colorblindControlFor(phone: false))
            const SeatLayerPickerColorblindButton(),
        ]
            .map(
              (control) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: control,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _CornerControls extends StatelessWidget {
  const _CornerControls(this.owner);

  final SeatLayerPickerMapControls owner;

  @override
  Widget build(BuildContext context) {
    final state = SeatLayerPickerScope.stateOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final chrome = options.chrome;
    final inset = owner.edgeInset;
    final bottom = inset + owner.bottomInset;
    final hasViews = owner.includeViewModeControl &&
        chrome.showViewModeControl &&
        _hasViews(SeatLayerPickerScope.controllerOf(context), options);
    // Over the immersive scene SeatLayerVenue3D owns that corner and only the
    // way back stays, unless the page names the scene's places: then the same
    // column stands there as on the map.
    final map = state.snapshot?.map;
    final onMap = !(map?.isVenue3D ?? false);
    final columnUp = onMap || map?.scenePlaces != null;
    // THREE DISCS, ALWAYS THE SAME THREE. `+` steps in, `−` walks one rung
    // back out, and the framed dot shows the whole venue from wherever the
    // buyer is. None of them is conditional on the camera: a control that
    // appears and disappears moves the target under a thumb that is already
    // reaching for it, so they dim instead — and only where dimming is true,
    // which is the whole point of reading the runtime's fit pose rather than
    // guessing one from what happens to be on screen.
    //
    // `−` and the whole-venue disc do not duplicate each other. `−` is the
    // ladder, one rung at a time; the disc is the venue immediately, however
    // deep the buyer went.
    //
    // Over the list of seats there is no camera, and only ♿ stays.
    final zoomsUp = columnUp && map?.isList != true;
    final zoomColumn = <Widget>[
      // THE ♿ DISC HEADS THE COLUMN. It stood alone in the opposite corner
      // until 2026-09-06 — one control facing a stack of them, in the corner
      // the floor selector owns — and a buyer already looks here for whatever
      // acts on the map. Above `+`, because who can sit where is a different
      // and earlier question than how close the camera is.
      //
      // The stepper that walks the sections holding matching spaces rides
      // with it, beside it rather than above it: they are one subject. It
      // draws nothing at all until a filter is on and the runtime answers the
      // tour, so the column is three discs the rest of the time.
      if (columnUp && chrome.showAccessibilityControl)
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const SeatLayerPickerAccessibleStepper(),
            const SizedBox(width: SeatLayerSizeTokens.accessStepGap),
            owner.accessibilityControl ??
                const SeatLayerPickerAccessibilityFilters(compact: true),
          ],
        ),
      // "+" and the whole-venue disc, nothing between them:
      // a "−" that only sometimes had a step to take read as a control that
      // sometimes worked. Pinch steps out; the disc below goes home.
      // "+" stays in its place and dims once the buyer is among the seats or
      // at the zoom ceiling: there is nothing more to step in to.
      if (zoomsUp && chrome.zoomControlsFor(phone: true))
        const SeatLayerPickerZoomInButton._phone(),
      if (zoomsUp && chrome.zoomToFitControlFor(phone: true))
        const SeatLayerPickerShowWholeVenueButton(),
    ];
    final bottomLeftColumn = <Widget>[
      if (columnUp && chrome.colorblindControlFor(phone: true))
        const SeatLayerPickerColorblindButton(),
    ];
    // The column's ceiling: under whatever stands on the map's top line on
    // its side, one anchor gap below it, and never past the map's own edge.
    var ceiling = owner.topInset > inset ? owner.topInset : inset;
    final under3D = inset +
        SeatLayerPickerViewModeControl.height +
        SeatLayerSizeTokens.mapAnchorGap;
    if (hasViews && under3D > ceiling) ceiling = under3D;
    return LayoutBuilder(
      builder: (context, constraints) => _cornerStack(
        hasViews: hasViews,
        onMap: onMap,
        inset: inset,
        bottom: bottom,
        room: constraints.maxHeight - bottom - ceiling,
        zoomColumn: zoomColumn,
        bottomLeftColumn: bottomLeftColumn,
        showOverview: onMap &&
            chrome.overviewControlFor(phone: true) &&
            map?.focusedSection != null,
      ),
    );
  }

  Widget _cornerStack({
    required bool hasViews,
    required bool onMap,
    required double inset,
    required double bottom,
    required double room,
    required List<Widget> zoomColumn,
    required List<Widget> bottomLeftColumn,
    required bool showOverview,
  }) {
    return Stack(
      children: <Widget>[
        if (hasViews)
          PositionedDirectional(
            top: inset,
            end: inset,
            child: const SeatLayerMapChromeRegion(
              child: SeatLayerPickerViewModeControl(),
            ),
          ),
        if (bottomLeftColumn.isNotEmpty)
          PositionedDirectional(
            start: inset,
            bottom: bottom,
            child: SeatLayerMapChromeRegion(
              child: _AnchorColumn(
                gap: SeatLayerSizeTokens.mapAnchorGap,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: bottomLeftColumn,
              ),
            ),
          ),
        // A map too short for even one disc, as under an open cart sheet on a
        // small phone at a large text size, draws none rather than a sliver.
        if (zoomColumn.isNotEmpty && room >= SeatLayerSizeTokens.mapControlSize)
          PositionedDirectional(
            end: inset,
            bottom: bottom,
            child: SeatLayerMapChromeRegion(
              child: _FlowingColumn(
                room: room,
                gap: SeatLayerSizeTokens.zoomColumnGap,
                children: zoomColumn,
              ),
            ),
          ),
        // The back-to-overview control is a different question from the zoom
        // ladder: it only has an answer while a section is actually framed.
        if (showOverview)
          PositionedDirectional(
            start: inset,
            top: inset,
            child: const SeatLayerMapChromeRegion(
              child: SeatLayerPickerOverviewButton(),
            ),
          ),
      ],
    );
  }
}

/// The phone's control column, anchored at its foot in the map's end corner.
///
/// Where it fits under [room] it is one column, exactly as [_AnchorColumn]
/// draws it. On a shorter map the discs that would climb past [room] flow
/// into a second column on its start side, at full size and in the same
/// order from the foot, so none is drawn over the chrome above it.
class _FlowingColumn extends StatelessWidget {
  const _FlowingColumn({
    required this.room,
    required this.gap,
    required this.children,
  });

  final double room;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Runs go from the end corner towards the start, so the Wrap reads the
    // other way round from the text around it.
    final towardsStart = Directionality.of(context) == TextDirection.ltr
        ? TextDirection.rtl
        : TextDirection.ltr;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: room),
      child: Wrap(
        direction: Axis.vertical,
        verticalDirection: VerticalDirection.up,
        textDirection: towardsStart,
        spacing: gap,
        runSpacing: gap,
        children: children.reversed.toList(growable: false),
      ),
    );
  }
}

/// One of the map's anchor regions: a column of controls with an even gap.
///
/// The regions are what stop a floating control from landing on top of
/// another one, so every stack of chrome goes through one rather than being
/// positioned against a number of its own.
class _AnchorColumn extends StatelessWidget {
  const _AnchorColumn({
    required this.gap,
    required this.crossAxisAlignment,
    required this.children,
  });

  final double gap;
  final CrossAxisAlignment crossAxisAlignment;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: <Widget>[
          for (var index = 0; index < children.length; index++) ...<Widget>[
            if (index > 0) SizedBox(height: gap),
            children[index],
          ],
        ],
      );
}

/// Whether the buyer is offered the list. One that is up always is, so that
/// they can leave a list the app has opened.
bool _offersList(
  SeatLayerPickerController controller,
  SeatLayerPickerOptions options,
) =>
    controller.supportsSeatList &&
    (options.enableList || controller.state.snapshot?.map.isList == true);

/// Whether the buyer has more than the map to look at.
bool _hasViews(
  SeatLayerPickerController controller,
  SeatLayerPickerOptions options,
) =>
    _offersList(controller, options) ||
    (options.enable3D &&
        controller.state.snapshot?.capabilities.contains('venue3d') == true);

/// Map, 3D or List, as one segmented control.
///
/// Labelled parts say what the other views are; a single icon button only says
/// that something will change. 3D is there where the venue has it, and List
/// where the page does.
class SeatLayerPickerViewModeControl extends StatelessWidget {
  /// Creates the Map / 3D / List segmented control.
  const SeatLayerPickerViewModeControl({super.key});

  /// How tall the control is; the segments are built to this.
  static const double height = SeatLayerSizeTokens.viewModeControlHeight;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final options = SeatLayerPickerScope.optionsOf(context);
    final state = controller.state;
    if (!_hasViews(controller, options)) return const SizedBox.shrink();
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final map = state.snapshot?.map;
    final up = map?.isVenue3D == true
        ? SeatLayerBuyerView.venue3D
        : map?.isList == true
            ? SeatLayerBuyerView.list
            : SeatLayerBuyerView.map;
    Widget segment(SeatLayerBuyerView view, String label, String tooltip) =>
        _Segment(
          label: label,
          tooltip: tooltip,
          selected: view == up,
          onPressed: state.isBusy || view == up
              ? null
              : () => ignorePickerAction(controller.setBuyerView(view)),
        );
    // A track with the parts inside it: the pill the buyer is in is filled,
    // the ones they can move to are quiet, and the plate under all of them
    // says it is one control rather than buttons that happen to touch.
    return Semantics(
      container: true,
      label: strings.venueView,
      // A Container, not a DecoratedBox: the hairline is part of the track's
      // measured height, the way a border-box is on the web, so the control
      // stands exactly as tall as the layout reserves for it.
      child: Container(
        // The track floats on the venue like the round buttons, so it stands on
        // their plate rather than on the panel's.
        decoration: pickerMapPlate(context, theme),
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: <Widget>[
            segment(
              SeatLayerBuyerView.map,
              strings.mapView,
              strings.flat2dMap,
            ),
            if (state.snapshot?.capabilities.contains('venue3d') == true)
              segment(
                SeatLayerBuyerView.venue3D,
                strings.venue3D,
                strings.interactive3dVenueView,
              ),
            if (_offersList(controller, options))
              segment(
                SeatLayerBuyerView.list,
                strings.listView,
                strings.chooseFromList,
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return PickerTapArea(
      enabled: onPressed != null,
      child: Semantics(
        button: true,
        selected: selected,
        tooltip: tooltip,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: selected ? theme.accent : const Color(0x00000000),
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SeatLayerSizeTokens.viewModeButtonHeight,
                  minWidth: SeatLayerSizeTokens.viewModeButtonMinWidth,
                ),
                // Both factors, so a half is the size of its own label plus its
                // minimum — not whatever room the corner it is placed in has.
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Padding(
                    // The half's own height centres the words, so they keep all
                    // of it for themselves as the text grows.
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    // The map holds the control at its own height. Words taller
                    // than a half are drawn smaller rather than cut off.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: selected ? theme.onAccent : theme.mutedText,
                          fontSize: SeatLayerSizeTokens.viewModeLabelFontSize,
                          fontWeight:
                              seatLayerBoldWeight(context, FontWeight.w800),
                          letterSpacing:
                              SeatLayerSizeTokens.viewModeLabelFontSize * .04,
                          fontFamily: theme.fontFamily,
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
}

/// A standalone back-to-venue control for custom picker compositions.
class SeatLayerPickerOverviewButton extends StatelessWidget {
  /// Creates the back-to-venue control.
  const SeatLayerPickerOverviewButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    return _ControlButton(
      icon: Icons.arrow_back_rounded,
      tooltip: SeatLayerPickerScope.stringsOf(context).backToVenue,
      onPressed: controller.overview,
    );
  }
}

/// A standalone zoom-in control for custom picker compositions.
class SeatLayerPickerZoomInButton extends StatelessWidget {
  /// Creates the zoom-in control.
  const SeatLayerPickerZoomInButton({super.key}) : _endsAtSeats = false;

  const SeatLayerPickerZoomInButton._phone() : _endsAtSeats = true;

  /// The phone corner's disc has nothing to do among the seats.
  final bool _endsAtSeats;

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final map = controller.state.snapshot?.map;
    return _ControlButton(
      icon: Icons.add_rounded,
      tooltip: SeatLayerPickerScope.stringsOf(context).zoomIn,
      onPressed: map?.scenePlaces == null &&
              (map?.canZoomIn == false ||
                  (_endsAtSeats && map?.rung == 'seats'))
          ? null
          : controller.zoomIn,
    );
  }
}

/// A standalone zoom-out control for custom picker compositions.
///
/// Live while the seats show, and only then. The runtime reports its fit pose
/// with a change of rung, and a hall whose seats show from the start is zoomed
/// in without one, so that pose is not asked here.
class SeatLayerPickerZoomOutButton extends StatelessWidget {
  /// Creates the zoom-out control.
  const SeatLayerPickerZoomOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final map = controller.state.snapshot?.map;
    return _ControlButton(
      icon: Icons.remove_rounded,
      tooltip: SeatLayerPickerScope.stringsOf(context).zoomOut,
      // Live only once the buyer is in among the seats: at a section's own
      // frame the only step back is the whole venue, and that is the disc
      // below this one. Two discs for one move read as a puzzle.
      onPressed: map?.scenePlaces == null && map?.rung != 'seats'
          ? null
          : controller.zoomOut,
    );
  }
}

/// A standalone show-the-whole-venue control for custom picker compositions.
///
/// The last rung of the `−` ladder on its own, reached from any depth. It
/// sends `picker.overview` rather than `picker.zoomToFit` so a framed section
/// is released with the same press that fits the chart — the two controls then
/// agree about where "the whole venue" is, card and dim included.
///
/// It dims from the same reading as `−`, so the pair can never disagree about
/// whether there is a venue left to go back to.
class SeatLayerPickerShowWholeVenueButton extends StatelessWidget {
  /// Creates the show-the-whole-venue control.
  const SeatLayerPickerShowWholeVenueButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    return _ControlButton(
      // The corners of a frame: the venue, whole. Drawn, not lettered: the
      // disc carries its name for a screen reader and its tooltip for a
      // pointer.
      icon: Icons.crop_free_rounded,
      tooltip: SeatLayerPickerScope.stringsOf(context).fitWholeVenue,
      // ALWAYS live. The camera facts in the snapshot are only as fresh as the
      // last state change, and a pinch changes no state: dimming this disc on
      // a stale "at the venue" reading stranded a buyer with no way out. At
      // the venue already, the press is a harmless no-op.
      onPressed: controller.overview,
    );
  }
}

/// A standalone fit-to-venue control for custom picker compositions.
///
/// NOT drawn by the wide rail any more. Two ways to frame the venue on one
/// layout is one too many: the phone's [SeatLayerPickerShowWholeVenueButton]
/// also releases a framed section, the immersive scene's own Fit chip frames
/// the 3D camera, and this one only re-fitted a flat map that pinch already
/// walks. A host whose composition wants it back mounts it itself.
class SeatLayerPickerZoomToFitButton extends StatelessWidget {
  /// Creates the fit-to-venue control.
  const SeatLayerPickerZoomToFitButton({super.key});

  @override
  Widget build(BuildContext context) => _ControlButton(
        icon: Icons.crop_free_rounded,
        tooltip: SeatLayerPickerScope.stringsOf(context).fitVenue,
        onPressed: SeatLayerPickerScope.controllerOf(context).zoomToFit,
      );
}

/// A standalone Map / real venue-3D toggle for custom picker compositions.
///
/// This drives the same lazy WebGL venue scene and gesture system as the web
/// picker; it is not a canvas projection change.
class SeatLayerPickerViewModeButton extends StatelessWidget {
  /// Creates the Map / 3D toggle.
  const SeatLayerPickerViewModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final is3D = controller.state.snapshot?.map.isVenue3D ?? false;
    final available =
        controller.state.snapshot?.capabilities.contains('venue3d') == true;
    if (!available) return const SizedBox.shrink();
    return _ControlButton(
      icon: is3D ? Icons.map_outlined : Icons.view_in_ar_rounded,
      tooltip: is3D
          ? SeatLayerPickerScope.stringsOf(context).backToSeatMap
          : SeatLayerPickerScope.stringsOf(context).openInteractive3dVenue,
      active: is3D,
      onPressed: controller.state.isBusy
          ? null
          : () => controller.setBuyerView(
                is3D ? SeatLayerBuyerView.map : SeatLayerBuyerView.venue3D,
              ),
    );
  }
}

/// A standalone Map / List toggle for custom picker compositions.
///
/// The list has the sections, the rows of the one that is open, and a button
/// for every free seat. Nothing is drawn where the page has no list.
class SeatLayerPickerListButton extends StatelessWidget {
  /// Creates the Map / List toggle.
  const SeatLayerPickerListButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    if (!controller.supportsSeatList) return const SizedBox.shrink();
    final strings = SeatLayerPickerScope.stringsOf(context);
    final isList = controller.state.snapshot?.map.isList ?? false;
    return _ControlButton(
      icon: isList ? Icons.map_outlined : Icons.view_list_rounded,
      tooltip: isList ? strings.backToSeatMap : strings.chooseFromList,
      active: isList,
      onPressed: controller.state.isBusy
          ? null
          : () => controller.setBuyerView(
                isList ? SeatLayerBuyerView.map : SeatLayerBuyerView.list,
              ),
    );
  }
}

/// Rotate / Move toggle for the active real venue-3D camera.
///
/// Pinch-to-zoom and two-finger movement remain available in both modes; this
/// explicit control makes the primary one-finger gesture discoverable.
///
/// Drawn only under the older touch gestures,
/// [SeatLayer3DTouchNavigation.classic]. Under the runtime's default map
/// gestures a finger moves the venue whatever this says, and a two-finger
/// twist turns it, so the choice would change nothing and is not offered, as
/// on the web.
class SeatLayerPicker3DNavigationModeButton extends StatelessWidget {
  /// Creates the 3D navigation-mode toggle.
  const SeatLayerPicker3DNavigationModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final map = controller.state.snapshot?.map;
    if (map?.isVenue3D != true) return const SizedBox.shrink();
    if (SeatLayerPickerScope.optionsOf(context).touchNavigation3D !=
        SeatLayer3DTouchNavigation.classic) {
      return const SizedBox.shrink();
    }
    final bundle = controller.mapController.bundleInfo;
    if (bundle?.supportsCapability('venue-3d-controls-v1') != true ||
        bundle?.supportsCommand('picker.setVenue3DNavigationMode') != true) {
      return const SizedBox.shrink();
    }
    final moving = map!.view3DNavigationMode == SeatLayer3DNavigationMode.move;
    final strings = SeatLayerPickerScope.stringsOf(context);
    final busy = controller.state.isBusy;
    final ink = busy
        ? pickerAlpha(SeatLayerDarkTokens.immersiveGlassInk, .6)
        : SeatLayerDarkTokens.immersiveGlassInk;
    final labelStyle = TextStyle(
      color: ink,
      fontSize: SeatLayerSizeTokens.immersiveNavChipFontSize,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
      height: 1,
    );
    Widget segment(
      SeatLayer3DNavigationMode mode,
      String label,
      String hint,
      IconData icon, {
      required bool labelled,
    }) {
      final selected = (mode == SeatLayer3DNavigationMode.move) == moving;
      return Semantics(
        button: true,
        selected: selected,
        // A press while the picker is busy does nothing, so it is said so.
        enabled: !busy,
        // Drawn as a glyph, the half still says its words.
        label: labelled ? null : label,
        hint: hint,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: busy || selected
              ? null
              : () => ignorePickerAction(controller.set3DNavigationMode(mode)),
          child: ConstrainedBox(
            // The pair is drawn small, but each half keeps a full touch reach
            // both ways, whatever its words measure.
            constraints: const BoxConstraints(
              minWidth: SeatLayerSizeTokens.minimumHitTarget,
              minHeight: SeatLayerSizeTokens.minimumHitTarget,
            ),
            child: Center(
              widthFactor: 1,
              child: AnimatedContainer(
                duration: SeatLayerPickerMotion.of(
                  context,
                  SeatLayerPickerMotion.crossfade,
                ),
                // At least the token tall, and taller with large text rather
                // than clipping the label.
                constraints: const BoxConstraints(
                  minHeight: SeatLayerSizeTokens.immersiveModeSegmentHeight,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: SeatLayerSizeTokens.immersiveModeSegmentPaddingX,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? SeatLayerDarkTokens.immersiveModeSelected
                      : const Color(0x00000000),
                  borderRadius:
                      BorderRadius.circular(SeatLayerRadiusTokens.pill),
                ),
                child: labelled
                    ? Text(label, maxLines: 1, style: labelStyle)
                    : Tooltip(
                        message: label,
                        excludeFromSemantics: true,
                        child: Icon(
                          icon,
                          size: SeatLayerSizeTokens.immersiveModeIconSize,
                          color: ink,
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    }

    // One labelled pair, the selected half filled: an icon that flipped
    // between two drawings never said which gesture a drag would make. This
    // control only ever exists over the rendered venue, so it wears the
    // scene's glass rather than the picker's own surface.
    //
    // WHERE THE WORDS DO NOT FIT, two glyphs. At a large text size the pair
    // measured wider than a phone; it now asks how much room it has and,
    // short of room for both words, draws each half as its glyph — still a
    // pair, the selected half still filled, each half still named to a
    // screen reader and on a long press.
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelled = !constraints.hasBoundedWidth ||
            _labelledWidth(
                  context,
                  labelStyle,
                  <String>[strings.orbitMode, strings.panMode],
                ) <=
                constraints.maxWidth;
        return seatLayerImmersiveGlass(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SeatLayerSizeTokens.immersiveModePairPadding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                segment(
                  SeatLayer3DNavigationMode.rotate,
                  strings.orbitMode,
                  strings.rotateVenue,
                  Icons.threesixty_rounded,
                  labelled: labelled,
                ),
                segment(
                  SeatLayer3DNavigationMode.move,
                  strings.panMode,
                  strings.moveVenue,
                  Icons.open_with_rounded,
                  labelled: labelled,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The width the labelled pair takes at this text size.
  ///
  /// Each half is its words plus its padding, and never narrower than a
  /// touch target; the pair adds its own inset at both ends.
  static double _labelledWidth(
    BuildContext context,
    TextStyle style,
    List<String> labels,
  ) {
    final resolved = DefaultTextStyle.of(context).style.merge(style);
    var width = 2 * SeatLayerSizeTokens.immersiveModePairPadding;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: resolved),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final half =
          painter.width + 2 * SeatLayerSizeTokens.immersiveModeSegmentPaddingX;
      width += half < SeatLayerSizeTokens.minimumHitTarget
          ? SeatLayerSizeTokens.minimumHitTarget
          : half;
      painter.dispose();
    }
    return width;
  }
}

/// A standalone colorblind-safe map toggle for custom picker compositions.
///
/// On the phone this lives inside the accessibility sheet rather than on the
/// map, which is where a buyer who needs it goes looking.
class SeatLayerPickerColorblindButton extends StatelessWidget {
  /// Creates the colourblind-safe toggle.
  const SeatLayerPickerColorblindButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final active = controller.state.snapshot?.map.colorblindSafe ?? false;
    return _ControlButton(
      icon: Icons.visibility_rounded,
      tooltip: SeatLayerPickerScope.stringsOf(context).colorblindSafe,
      active: active,
      onPressed: () => controller.setColorblindSafe(!active),
    );
  }
}

/// One of the map's buttons, at the size the layout gives them.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final Future<void> Function()? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) => PickerMapDisc(
        icon: Icon(icon),
        tooltip: tooltip,
        size: seatLayerPickerThemeOf(context).layout.mapControlSize,
        active: active,
        onPressed:
            onPressed == null ? null : () => ignorePickerAction(onPressed!()),
      );
}
