/// The level a building's map is on, as one small button that opens the list
/// of them.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_a11y.dart';
import 'picker_blocked_regions.dart';
import 'picker_internal.dart';
import 'picker_map_disc.dart';
import 'picker_models.dart';
import 'picker_motion.dart';
import 'picker_prompt_presentation.dart';
import 'picker_styles.dart';
import 'picker_tap_area.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// Names the level the map shows, and opens the list of levels.
///
/// It draws nothing on a venue with fewer than two levels. "All levels" is
/// offered where the runtime can stack them, by the same rule as in
/// `SeatLayerFloorStrip`, and the levels keep the order the snapshot gave them.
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
    final floors = map?.floors ?? const <FloorInfo>[];
    if (map == null || floors.length < 2) return const SizedBox.shrink();
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final style = theme.styles.floorStripStyle ?? const SeatLayerSurfaceStyle();
    final active =
        floors.where((floor) => floor.id == map.activeFloorId).firstOrNull;
    final name = map.showsAllFloors
        ? strings.allFloors
        : active?.name ?? strings.floorWord;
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
        label: '${strings.floorWord}, $name',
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

  /// Opens the list over the button, and takes the map to the chosen level.
  Future<void> _open(
    BuildContext context,
    SeatLayerPickerController controller,
  ) async {
    final map = controller.state.snapshot?.map;
    if (map == null) return;
    final theme = seatLayerPickerThemeOf(context);
    final strings = SeatLayerPickerScope.stringsOf(context);
    final levels = <(String, String)>[
      if (map.hasFloorModes && controller.supportsFloorStack)
        (seatLayerAllFloors, strings.allFloors),
      for (final floor in map.floors) (floor.id, floor.name),
    ];
    final chosen = map.showsAllFloors ? seatLayerAllFloors : map.activeFloorId;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final button = context.findRenderObject()! as RenderBox;
    final box =
        button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    // The list opens upwards: under the button is the cart.
    final plate = pickerMapPlate(context, theme);
    const row = SeatLayerSizeTokens.minimumHitTarget;
    const inset = SeatLayerSizeTokens.mapAnchorInset;
    final widest = math.max<double>(0, overlay.size.width - 2 * inset);
    final style = _label(context, theme).copyWith(fontSize: 14);
    // A long name takes a second line, and its row grows with it.
    final height = levels.fold<double>(
      16,
      (total, level) =>
          total +
          math.max(
            row,
            2 * _rowPadY +
                _nameHeight(
                  context,
                  level.$2,
                  style,
                  widest - 2 * _rowPadX - _markGap - _mark,
                ),
          ),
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
    // The whole map is covered while the list is open: a press on a level, or
    // beside the list to close it, is not a press on a seat under it.
    final picked = await SeatLayerBlockedRegionScope.coverWhile(
      context,
      () => showMenu<String>(
        context: context,
        color: plate.color,
        surfaceTintColor: const Color(0x00000000),
        popUpAnimationStyle: SeatLayerPickerMotion.reduced(context)
            ? AnimationStyle.noAnimation
            : null,
        elevation: 8,
        shadowColor: const Color(0x66000000),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(SeatLayerSizeTokens.levelListRadius),
          side: BorderSide(color: theme.divider),
        ),
        constraints: BoxConstraints(
          minWidth: math.max(box.width, SeatLayerSizeTokens.levelListMinWidth),
          maxWidth: widest,
        ),
        position: RelativeRect.fromLTRB(
          box.left,
          math.max(0, box.top - 8 - height),
          overlay.size.width - box.right,
          0,
        ),
        items: <PopupMenuEntry<String>>[
          for (final (id, name) in levels)
            PopupMenuItem<String>(
              value: id,
              height: row,
              padding: const EdgeInsets.symmetric(horizontal: _rowPadX),
              child: MediaQuery(
                data: media,
                child: Directionality(
                  textDirection: direction,
                  child: Semantics(
                    selected: id == chosen,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: _rowPadY),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              name,
                              style: style.copyWith(
                                color: id == chosen ? accent : theme.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: _markGap),
                          Icon(
                            Icons.check_rounded,
                            size: _mark,
                            color:
                                id == chosen ? accent : const Color(0x00000000),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (picked == null || picked == chosen) return;
    await controller.setFloor(picked);
  }

  /// How tall [name] is in the list, on as many lines as [width] gives it.
  static double _nameHeight(
    BuildContext context,
    String name,
    TextStyle style,
    double width,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: math.max(0, width));
    final height = painter.height;
    painter.dispose();
    return height;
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
/// before it.
const double _rowPadX = 14;
const double _rowPadY = 6;
const double _mark = 18;
const double _markGap = 12;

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

  @override
  Widget build(BuildContext context) {
    final disc = seatLayerPickerThemeOf(context).layout.mapControlSize;
    final chrome = SeatLayerPickerScope.optionsOf(context).chrome;
    // A host may ask for the colour-blind toggle in the same corner. The button
    // stands over it.
    final toggle =
        chrome.showMapControls && chrome.colorblindControlFor(phone: true);
    const inset = SeatLayerSizeTokens.mapAnchorInset;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset,
        // Clear of the column opposite, whose stepper may stand beside it.
        end: inset + disc + SeatLayerSizeTokens.mapAnchorGap,
        bottom: lift +
            inset +
            math.max(0, disc - SeatLayerSizeTokens.levelButtonHeight) / 2 +
            (toggle ? disc + SeatLayerSizeTokens.mapAnchorGap : 0),
      ),
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        child: PickerControlsWhileAsking(
          asking: asking,
          child: const SeatLayerMapChromeRegion(
            child: SeatLayerPickerFloorSelector(),
          ),
        ),
      ),
    );
  }
}
