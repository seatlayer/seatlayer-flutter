/// The level a building's map is on, as one small button that opens the list
/// of them.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_blocked_regions.dart';
import 'picker_builders.dart';
import 'picker_camera_actions.dart';
import 'picker_internal.dart';
import 'picker_map_disc.dart';
import 'picker_models.dart';
import 'picker_motion.dart';
import 'picker_prompt_presentation.dart';
import 'picker_strings.dart';
import 'picker_styles.dart';
import 'picker_tap_area.dart';
import 'picker_tokens.g.dart';
import 'picker_venue_places.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// Names the level the map shows, and opens the list of levels.
///
/// It draws nothing on a venue with fewer than two levels. "All levels" is
/// offered where the runtime can stack them, by the same rule as in
/// `SeatLayerFloorStrip`, and the levels keep the order the snapshot gave them.
///
/// In a 3D view that names its places it says where the buyer is, and lists the
/// levels and the zones to go to.
///
/// The ready-made layout draws it in the map's bottom start corner on a phone.
/// `SeatLayerPickerStyles.floorStripStyle` styles it, as it does the strip.
class SeatLayerPickerFloorSelector extends StatelessWidget {
  /// Creates the level button.
  const SeatLayerPickerFloorSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final map = controller.state.snapshot?.map;
    if (map == null) return const SizedBox.shrink();
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final says = _says(map, strings);
    if (says == null) return const SizedBox.shrink();
    final (word, place) = says;
    final name = place ?? word;
    final style = theme.styles.floorStripStyle ?? const SeatLayerSurfaceStyle();
    final plate = pickerMapPlate(context, theme);
    final shape = style.shape ?? plate.shape;
    final decoration = ShapeDecoration(
      color: style.color ?? plate.color,
      shape: shape,
      shadows: style.elevation == null
          ? plate.shadows
          : kElevationToShadow[style.elevation!.round()],
    );
    return PickerTapArea(
      child: Semantics(
        container: true,
        button: true,
        label: place == null ? word : '$word, $place',
        child: DecoratedBox(
          decoration: decoration,
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              // A press while the picker is busy waits for the next one.
              onTap: controller.state.isBusy
                  ? null
                  : () => ignorePickerAction(_open(context, controller)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SeatLayerSizeTokens.levelButtonHeight,
                ),
                child: Padding(
                  padding: style.padding ??
                      const EdgeInsetsDirectional.only(start: 11, end: 9),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.layers_outlined,
                          size: SeatLayerSizeTokens.levelButtonIconSize,
                          color: theme.text,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _label(context, theme).merge(
                              style.textStyle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.unfold_more_rounded,
                          size: SeatLayerSizeTokens.levelButtonIconSize - 1,
                          color: theme.mutedText,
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
    );
  }

  /// What there is to choose, and where the buyer is; null where there is no
  /// choice. In 3D the second is null while the buyer looks at all of it.
  static (String, String?)? _says(
    SeatLayerPickerMapState map,
    SeatLayerPickerStrings strings,
  ) {
    final places = map.scenePlaces;
    if (places == null) {
      if (map.floors.length < 2 || map.isList) return null;
      return (
        strings.floorWord,
        map.showsAllFloors
            ? strings.allFloors
            : map.floors
                    .where((floor) => floor.id == map.activeFloorId)
                    .firstOrNull
                    ?.name ??
                strings.floorWord,
      );
    }
    final SeatLayerPickerVenuePlaces(:floors, :areas) = places;
    if (floors.isEmpty && areas.isEmpty) return null;
    return (
      areas.isEmpty
          ? strings.levels
          : floors.isEmpty
              ? strings.areas
              : strings.levelsAndAreas,
      areas.where((area) => area.id == places.areaId).firstOrNull?.label ??
          pickerSceneFloor(places)?.name,
    );
  }

  /// The groups of the list: the levels, and in 3D the areas after them.
  static List<_Group> _groups(
    SeatLayerPickerController controller,
    SeatLayerPickerMapState map,
    SeatLayerPickerStrings strings,
  ) {
    final all = _Row(seatLayerAllFloors, strings.allFloors);
    final places = map.scenePlaces;
    if (places == null) {
      final chosen =
          map.showsAllFloors ? seatLayerAllFloors : map.activeFloorId;
      return <_Group>[
        _Group(
          title: strings.floorWord,
          chosen: chosen,
          rows: <_Row>[
            if (map.hasFloorModes && controller.supportsFloorStack) all,
            for (final floor in map.floors) _Row(floor.id, floor.name),
          ],
          // The level the map is on already asks for nothing more than that.
          go: (id) =>
              id == chosen ? Future<void>.value() : controller.setFloor(id),
        ),
      ];
    }
    // In 3D every press goes, to the chosen place too: the buyer may have
    // turned the scene since.
    return <_Group>[
      if (places.floors.isNotEmpty)
        _Group(
          title: strings.levels,
          chosen: pickerSceneFloor(places)?.id ?? seatLayerAllFloors,
          rows: <_Row>[
            all,
            for (final floor in places.floors) _Row(floor.id, floor.name),
          ],
          go: controller.setFloor,
        ),
      if (places.areas.isNotEmpty)
        _Group(
          title: strings.areas,
          chosen: places.areaId,
          rows: <_Row>[
            for (final area in pickerSceneAreas(places))
              _Row(area.id, area.label, area.note),
          ],
          go: controller.focusSection,
        ),
    ];
  }

  /// Opens the list over the button, and goes to the chosen place.
  Future<void> _open(
    BuildContext context,
    SeatLayerPickerController controller,
  ) async {
    final map = controller.state.snapshot?.map;
    if (map == null) return;
    final theme = seatLayerPickerThemeOf(context);
    final groups = _groups(
      controller,
      map,
      SeatLayerPickerScope.stringsOf(context),
    );
    final titled = groups.length > 1;
    final overlayContext = Navigator.of(context).overlay!.context;
    final overlay = overlayContext.findRenderObject()! as RenderBox;
    final button = context.findRenderObject()! as RenderBox;
    final box =
        button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    // The list opens upwards: under the button is the cart.
    final plate = pickerMapPlate(context, theme);
    const inset = SeatLayerSizeTokens.mapAnchorInset;
    final widest = math.max<double>(0, overlay.size.width - 2 * inset);
    final style = _label(context, theme).copyWith(fontSize: 14);
    final titleStyle = _label(context, theme).copyWith(
      color: theme.mutedText,
      fontSize: SeatLayerSizeTokens.levelButtonFontSize - 2,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
    );
    final noteStyle = _label(context, theme).copyWith(
      color: theme.mutedText,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w500),
    );
    // A note takes the width it needs, up to half of the row.
    final room = math.max<double>(0, widest - 2 * _rowPadX - _markGap - _mark);
    final noteRoom = (room - _markGap) / 2;
    final texts = _TextSizes(context);
    // A long name takes a second line, and its row grows with it.
    var height = 16.0;
    for (final (index, group) in groups.indexed) {
      if (titled) {
        height += _GroupTitle.heightOf(
          texts.of(group.title, titleStyle, widest - 2 * _rowPadX).height,
          first: index == 0,
        );
      }
      for (final row in group.rows) {
        final note = row.note == null
            ? Size.zero
            : texts.of(row.note!, noteStyle, noteRoom);
        final name = texts.of(
          row.name,
          style,
          row.note == null ? room : room - _markGap - note.width.ceil(),
        );
        height += math.max(
          SeatLayerSizeTokens.minimumHitTarget,
          2 * _rowPadY + math.max(name.height, note.height),
        );
      }
    }
    // Under the top of the screen the list ends, and scrolls. A menu keeps 8
    // points off the screen's edges by itself.
    const gap = 8.0;
    final above = box.top - gap;
    final tallest = math.max(
      SeatLayerSizeTokens.minimumHitTarget,
      above - MediaQuery.paddingOf(overlayContext).top - 8,
    );
    // The accent, or the shade of it that can be read on the list's ground.
    final accent = seatLayerAccentTextFor(
      theme.accent,
      plate.color!,
      plate.color!,
      theme.text,
    );
    // The list is drawn over the whole app, whose reading direction and text
    // size can differ from the picker's.
    final media = MediaQuery.of(context);
    final direction = Directionality.of(context);
    Widget asInPicker(Widget child) => MediaQuery(
          data: media,
          child: Directionality(textDirection: direction, child: child),
        );
    // The whole map is covered while the list is open: a press on a level, or
    // beside the list to close it, is not a press on a seat under it.
    final picked = await SeatLayerBlockedRegionScope.coverWhile(
      context,
      () => showMenu<(_Group, _Row)>(
        context: context,
        color: plate.color,
        surfaceTintColor: const Color(0x00000000),
        popUpAnimationStyle: SeatLayerPickerMotion.reduced(context)
            ? AnimationStyle.noAnimation
            : null,
        elevation: 8,
        shadowColor: const Color(0x66000000),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(SeatLayerSizeTokens.levelListRadius),
          side: BorderSide(color: theme.divider),
        ),
        constraints: BoxConstraints(
          minWidth: math.max(box.width, SeatLayerSizeTokens.levelListMinWidth),
          maxWidth: widest,
          maxHeight: tallest,
        ),
        position: RelativeRect.fromLTRB(
          box.left,
          math.max(0, above - math.min(height, tallest)),
          overlay.size.width - box.right,
          0,
        ),
        items: <PopupMenuEntry<(_Group, _Row)>>[
          for (final (index, group) in groups.indexed) ...[
            if (titled)
              _GroupTitle(
                first: index == 0,
                line: theme.divider,
                child: asInPicker(
                  Semantics(
                    header: true,
                    child: Text(group.title, style: titleStyle),
                  ),
                ),
              ),
            for (final row in group.rows)
              PopupMenuItem<(_Group, _Row)>(
                value: (group, row),
                height: SeatLayerSizeTokens.minimumHitTarget,
                padding: const EdgeInsets.symmetric(horizontal: _rowPadX),
                child: asInPicker(
                  _RowFace(
                    row: row,
                    chosen: row.id == group.chosen,
                    style: style,
                    noteStyle: noteStyle,
                    noteRoom: noteRoom,
                    accent: accent,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
    if (picked == null) return;
    final (group, row) = picked;
    await group.go(row.id);
  }

  TextStyle _label(BuildContext context, SeatLayerResolvedPickerTheme theme) =>
      TextStyle(
        color: theme.text,
        fontSize: SeatLayerSizeTokens.levelButtonFontSize,
        height: 1.2,
        letterSpacing: 0,
        fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
        fontFamily: theme.fontFamily,
      );
}

/// A row of the list: its padding, and the check at its end with the gap
/// before it, which a note keeps from the name too.
const double _rowPadX = 14;
const double _rowPadY = 6;
const double _mark = 18;
const double _markGap = 12;

/// One place in the list.
class _Row {
  const _Row(this.id, this.name, [this.note]);

  final String id;
  final String name;

  /// What stands at the end of its row: "From €140".
  final String? note;
}

/// The levels, or the areas.
class _Group {
  const _Group({
    required this.title,
    required this.chosen,
    required this.rows,
    required this.go,
  });

  /// Said over the group where the list has more than one.
  final String title;
  final String? chosen;
  final List<_Row> rows;
  final Future<void> Function(String id) go;
}

/// Measures words as the list draws them.
class _TextSizes {
  _TextSizes(BuildContext context)
      : _base = DefaultTextStyle.of(context).style,
        _direction = Directionality.of(context),
        _scaler = MediaQuery.textScalerOf(context);

  final TextStyle _base;
  final TextDirection _direction;
  final TextScaler _scaler;

  /// The size of [text] on as many lines as [width] gives it.
  Size of(String text, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _base.merge(style)),
      textDirection: _direction,
      textScaler: _scaler,
    )..layout(maxWidth: math.max(0, width));
    final size = painter.size;
    painter.dispose();
    return size;
  }
}

/// What a row shows: the name, the note and the check.
class _RowFace extends StatelessWidget {
  const _RowFace({
    required this.row,
    required this.chosen,
    required this.style,
    required this.noteStyle,
    required this.noteRoom,
    required this.accent,
  });

  final _Row row;
  final bool chosen;
  final TextStyle style;
  final TextStyle noteStyle;
  final double noteRoom;
  final Color accent;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: chosen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _rowPadY),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  row.name,
                  style: chosen ? style.copyWith(color: accent) : style,
                ),
              ),
              if (row.note != null) ...<Widget>[
                const SizedBox(width: _markGap),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: noteRoom),
                  child: Text(row.note!, style: noteStyle),
                ),
              ],
              const SizedBox(width: _markGap),
              Icon(
                Icons.check_rounded,
                size: _mark,
                color: chosen ? accent : const Color(0x00000000),
              ),
            ],
          ),
        ),
      );
}

/// The name of a group, under a line where another group stands over it.
class _GroupTitle extends PopupMenuEntry<(_Group, _Row)> {
  const _GroupTitle({
    required this.first,
    required this.line,
    required this.child,
  });

  final bool first;
  final Color line;
  final Widget child;

  static const double _over = 6;
  static const double _under = 2;
  static const double _next = 12;

  /// How tall it stands with words [words] tall.
  static double heightOf(double words, {required bool first}) =>
      words + _over + _under + (first ? 0 : _next);

  // Only read to find the first chosen row, which this list does not ask for.
  @override
  double get height => heightOf(0, first: first);

  @override
  bool represents((_Group, _Row)? value) => false;

  @override
  State<_GroupTitle> createState() => _GroupTitleState();
}

class _GroupTitleState extends State<_GroupTitle> {
  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.only(top: widget.first ? 0 : _GroupTitle._over),
        padding: EdgeInsets.fromLTRB(
          _rowPadX,
          widget.first ? _GroupTitle._over : _GroupTitle._next,
          _rowPadX,
          _GroupTitle._under,
        ),
        decoration: widget.first
            ? null
            : BoxDecoration(
                border: Border(top: BorderSide(color: widget.line)),
              ),
        child: widget.child,
      );
}

/// The level button where the phone layout puts it: the map's bottom start
/// corner, on the middle of the button opposite.
class PickerPhoneLevels extends StatelessWidget {
  /// Places the button [lift] above the map's foot.
  const PickerPhoneLevels({
    super.key,
    required this.lift,
    required this.asking,
  });

  /// What else stands on the map's foot.
  final double lift;

  /// Whether a seat card is up: the button goes with the map's other controls.
  final bool asking;

  /// How far the button reaches over the map's foot; [lift] where there is no
  /// choice of a level, and so no button.
  static double reach(BuildContext context, {required double lift}) {
    final map = SeatLayerPickerScope.controllerOf(context).state.snapshot?.map;
    final strings = SeatLayerPickerScope.stringsOf(context);
    if (map == null ||
        SeatLayerPickerFloorSelector._says(map, strings) == null) {
      return lift;
    }
    return _foot(context, lift) + SeatLayerSizeTokens.levelButtonHeight;
  }

  /// How far over the map's foot the button starts.
  static double _foot(BuildContext context, double lift) {
    final disc = seatLayerPickerThemeOf(context).layout.mapControlSize;
    final chrome = SeatLayerPickerScope.optionsOf(context).chrome;
    // A host may ask for the colour-blind toggle in the same corner. The button
    // stands over it.
    final toggle =
        chrome.showMapControls && chrome.colorblindControlFor(phone: true);
    return lift +
        SeatLayerSizeTokens.mapAnchorInset +
        math.max(0, disc - SeatLayerSizeTokens.levelButtonHeight) / 2 +
        (toggle ? disc + SeatLayerSizeTokens.mapAnchorGap : 0);
  }

  @override
  Widget build(BuildContext context) {
    final disc = seatLayerPickerThemeOf(context).layout.mapControlSize;
    const inset = SeatLayerSizeTokens.mapAnchorInset;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset,
        // Clear of the column opposite, whose stepper may stand beside it.
        end: inset + disc + SeatLayerSizeTokens.mapAnchorGap,
        bottom: _foot(context, lift),
      ),
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        child: PickerControlsWhileAsking(
          asking: asking,
          child: SeatLayerMapChromeRegion(
            child: pickerSlot(
              context,
              (builders) => builders.floorSelector,
              const SeatLayerPickerFloorSelector(),
            ),
          ),
        ),
      ),
    );
  }
}
