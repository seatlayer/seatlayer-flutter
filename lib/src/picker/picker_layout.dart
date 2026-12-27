import 'package:flutter/widgets.dart';

import 'picker_tokens.g.dart';

/// The measured sizes the phone picker is built from.
///
/// Every number the phone layout depends on lives here rather than inside a
/// widget, so an integrator can retune the chrome without forking it. The
/// defaults are the phone specification and are what the
/// zero-configuration [SeatLayerPicker] renders.
@immutable
class SeatLayerPickerLayout {
  /// Creates a layout token set; every field defaults to the phone spec.
  const SeatLayerPickerLayout({
    this.wideBreakpoint = SeatLayerSizeTokens.wideBreakpoint,
    this.headerHeight = SeatLayerSizeTokens.headerHeight,
    this.headerLogoSize = SeatLayerSizeTokens.headerLogoSize,
    this.topRailHeight = SeatLayerSizeTokens.topRailHeight,
    this.dockBarHeight = SeatLayerSizeTokens.dockBarHeight,
    this.sheetMaxHeight = SeatLayerSizeTokens.sheetMaxHeight,
    this.emptyTrayMaxHeightFraction =
        SeatLayerSizeTokens.emptyTrayMaxHeightFraction,
    this.checkoutButtonHeight = SeatLayerSizeTokens.checkoutButtonHeight,
    this.cartCardMinHeight = SeatLayerSizeTokens.cartCardMinHeight,
    this.cartCardGap = SeatLayerSizeTokens.cartCardGap,
    this.cartPeekMaxHeight = SeatLayerSizeTokens.cartPeekMaxHeight,
    this.bestSeatsSelectHeight = SeatLayerSizeTokens.bestSeatsSelectHeight,
    this.bestSeatsStepperWidth = SeatLayerSizeTokens.bestSeatsStepperWidth,
    this.sheetMaxHeightFraction = SeatLayerSizeTokens.sheetMaxHeightFraction,
    this.emptyTrayMaxHeight = SeatLayerSizeTokens.emptyTrayMaxHeight,
    this.sheetFullHeightFraction = SeatLayerSizeTokens.sheetFullHeightFraction,
    this.confirmCardGutter = SeatLayerSizeTokens.confirmCardGutter,
    this.confirmCardMaxWidth = SeatLayerSizeTokens.confirmCardMaxWidth,
    this.confirmCardRestInset = SeatLayerSizeTokens.confirmCardRestInset,
    this.confirmCardSeatGap = SeatLayerSizeTokens.confirmCardSeatGap,
    this.confirmCardTopInset = SeatLayerSizeTokens.confirmCardTopInset,
    this.confirmPhotoHeight = SeatLayerSizeTokens.confirmPhotoHeight,
    this.confirmPillHeight = SeatLayerSizeTokens.confirmPillHeight,
    this.confirmTierHeight = SeatLayerSizeTokens.confirmTierHeight,
    this.confirmActionHeight = SeatLayerSizeTokens.confirmActionHeight,
    this.selectorHeight = SeatLayerSizeTokens.selectorHeight,
    this.accessibilityControlSize =
        SeatLayerSizeTokens.accessibilityControlSize,
    this.mapControlSize = SeatLayerSizeTokens.mapControlSize,
    this.legendChipFontSize = SeatLayerSizeTokens.legendChipFontSize,
  });

  /// Widths at or above this use the two-pane wide composition.
  final double wideBreakpoint;

  /// Height of the phone header, excluding the top safe area.
  final double headerHeight;

  /// Edge length of the square brand tile inside the phone header.
  final double headerLogoSize;

  /// Height of the phone's top rail of prices, between header and map.
  final double topRailHeight;

  /// Height of the rung-2 dock bar, excluding the bottom safe area.
  final double dockBarHeight;

  /// Absolute ceiling for the expanded cart sheet.
  final double sheetMaxHeight;

  /// Ceiling for the expanded sheet while the cart is empty, as a fraction of the screen height.
  final double emptyTrayMaxHeightFraction;

  /// Height of the sheet footer's call to action.
  final double checkoutButtonHeight;

  /// Height of one best-seats dropdown on a phone.
  final double bestSeatsSelectHeight;

  /// Width of the best-seats quantity stepper.
  final double bestSeatsStepperWidth;

  /// Ceiling for the expanded cart sheet as a fraction of the screen height.
  final double sheetMaxHeightFraction;

  /// Ceiling for the expanded cart sheet body while the cart is empty.
  final double emptyTrayMaxHeight;

  /// Ceiling for the sheet's native-only full detent, as a fraction of the
  /// screen height.
  ///
  /// Only reachable by dragging, and only offered when the cart is taller than
  /// [sheetMaxHeight] allows: it is the buyer asking to see the rest of a long
  /// order, not a resting height the picker ever chooses for them.
  final double sheetFullHeightFraction;

  /// Least height of one cart card, which is what its two full-size targets need.
  final double cartCardMinHeight;

  /// Gap between two cart cards.
  final double cartCardGap;

  /// Ceiling on the cart list while the sheet is collapsed: three whole cards and a sliver of the fourth.
  final double cartPeekMaxHeight;

  /// Horizontal inset between the confirm card and the screen edge.
  final double confirmCardGutter;

  /// Ceiling for the confirm card's width.
  final double confirmCardMaxWidth;

  /// Where the confirm card rests: the gap between its bottom edge and the
  /// foot of the map. The phone card has no other home.
  final double confirmCardRestInset;

  /// The daylight between the card's top edge and the band the map is framed
  /// into above it, so a seat is never pressed against the card asking about
  /// it.
  final double confirmCardSeatGap;

  /// The closest the card may come to the top of the map.
  final double confirmCardTopInset;

  /// Height of the confirm card's seat-view photo strip.
  final double confirmPhotoHeight;

  /// Height of one pill riding the photo strip.
  final double confirmPillHeight;

  /// Smallest height of one ticket-type row on the confirm card.
  final double confirmTierHeight;

  /// Height of the confirm card's Cancel / Select row.
  final double confirmActionHeight;

  /// Height of one best-seats dropdown.
  final double selectorHeight;

  /// Edge length of the accessibility map control.
  final double accessibilityControlSize;

  /// Edge length of every other map corner control.
  final double mapControlSize;

  /// Font size of a price legend chip.
  final double legendChipFontSize;

  /// A copy of this layout with the supplied fields replaced.
  SeatLayerPickerLayout copyWith({
    double? wideBreakpoint,
    double? headerHeight,
    double? headerLogoSize,
    double? topRailHeight,
    double? dockBarHeight,
    double? sheetMaxHeight,
    double? emptyTrayMaxHeightFraction,
    double? checkoutButtonHeight,
    double? bestSeatsSelectHeight,
    double? bestSeatsStepperWidth,
    double? sheetMaxHeightFraction,
    double? emptyTrayMaxHeight,
    double? sheetFullHeightFraction,
    double? cartCardMinHeight,
    double? cartCardGap,
    double? cartPeekMaxHeight,
    double? confirmCardGutter,
    double? confirmCardMaxWidth,
    double? confirmCardRestInset,
    double? confirmCardSeatGap,
    double? confirmCardTopInset,
    double? confirmPhotoHeight,
    double? confirmPillHeight,
    double? confirmTierHeight,
    double? confirmActionHeight,
    double? selectorHeight,
    double? accessibilityControlSize,
    double? mapControlSize,
    double? legendChipFontSize,
  }) =>
      SeatLayerPickerLayout(
        wideBreakpoint: wideBreakpoint ?? this.wideBreakpoint,
        headerHeight: headerHeight ?? this.headerHeight,
        headerLogoSize: headerLogoSize ?? this.headerLogoSize,
        topRailHeight: topRailHeight ?? this.topRailHeight,
        dockBarHeight: dockBarHeight ?? this.dockBarHeight,
        sheetMaxHeight: sheetMaxHeight ?? this.sheetMaxHeight,
        emptyTrayMaxHeightFraction:
            emptyTrayMaxHeightFraction ?? this.emptyTrayMaxHeightFraction,
        checkoutButtonHeight: checkoutButtonHeight ?? this.checkoutButtonHeight,
        bestSeatsSelectHeight:
            bestSeatsSelectHeight ?? this.bestSeatsSelectHeight,
        bestSeatsStepperWidth:
            bestSeatsStepperWidth ?? this.bestSeatsStepperWidth,
        sheetMaxHeightFraction:
            sheetMaxHeightFraction ?? this.sheetMaxHeightFraction,
        emptyTrayMaxHeight: emptyTrayMaxHeight ?? this.emptyTrayMaxHeight,
        sheetFullHeightFraction:
            sheetFullHeightFraction ?? this.sheetFullHeightFraction,
        cartCardMinHeight: cartCardMinHeight ?? this.cartCardMinHeight,
        cartCardGap: cartCardGap ?? this.cartCardGap,
        cartPeekMaxHeight: cartPeekMaxHeight ?? this.cartPeekMaxHeight,
        confirmCardGutter: confirmCardGutter ?? this.confirmCardGutter,
        confirmCardMaxWidth: confirmCardMaxWidth ?? this.confirmCardMaxWidth,
        confirmCardRestInset: confirmCardRestInset ?? this.confirmCardRestInset,
        confirmCardSeatGap: confirmCardSeatGap ?? this.confirmCardSeatGap,
        confirmCardTopInset: confirmCardTopInset ?? this.confirmCardTopInset,
        confirmPhotoHeight: confirmPhotoHeight ?? this.confirmPhotoHeight,
        confirmPillHeight: confirmPillHeight ?? this.confirmPillHeight,
        confirmTierHeight: confirmTierHeight ?? this.confirmTierHeight,
        confirmActionHeight: confirmActionHeight ?? this.confirmActionHeight,
        selectorHeight: selectorHeight ?? this.selectorHeight,
        accessibilityControlSize:
            accessibilityControlSize ?? this.accessibilityControlSize,
        mapControlSize: mapControlSize ?? this.mapControlSize,
        legendChipFontSize: legendChipFontSize ?? this.legendChipFontSize,
      );

  @override
  bool operator ==(Object other) =>
      other is SeatLayerPickerLayout &&
      other.wideBreakpoint == wideBreakpoint &&
      other.headerHeight == headerHeight &&
      other.headerLogoSize == headerLogoSize &&
      other.topRailHeight == topRailHeight &&
      other.dockBarHeight == dockBarHeight &&
      other.sheetMaxHeight == sheetMaxHeight &&
      other.emptyTrayMaxHeightFraction == emptyTrayMaxHeightFraction &&
      other.checkoutButtonHeight == checkoutButtonHeight &&
      other.bestSeatsSelectHeight == bestSeatsSelectHeight &&
      other.bestSeatsStepperWidth == bestSeatsStepperWidth &&
      other.sheetMaxHeightFraction == sheetMaxHeightFraction &&
      other.emptyTrayMaxHeight == emptyTrayMaxHeight &&
      other.sheetFullHeightFraction == sheetFullHeightFraction &&
      other.cartCardMinHeight == cartCardMinHeight &&
      other.cartCardGap == cartCardGap &&
      other.cartPeekMaxHeight == cartPeekMaxHeight &&
      other.confirmCardGutter == confirmCardGutter &&
      other.confirmCardMaxWidth == confirmCardMaxWidth &&
      other.confirmCardRestInset == confirmCardRestInset &&
      other.confirmCardSeatGap == confirmCardSeatGap &&
      other.confirmCardTopInset == confirmCardTopInset &&
      other.confirmPhotoHeight == confirmPhotoHeight &&
      other.confirmPillHeight == confirmPillHeight &&
      other.confirmTierHeight == confirmTierHeight &&
      other.confirmActionHeight == confirmActionHeight &&
      other.selectorHeight == selectorHeight &&
      other.accessibilityControlSize == accessibilityControlSize &&
      other.mapControlSize == mapControlSize &&
      other.legendChipFontSize == legendChipFontSize;

  @override
  int get hashCode => Object.hashAll(<Object>[
        wideBreakpoint,
        headerHeight,
        headerLogoSize,
        topRailHeight,
        dockBarHeight,
        sheetMaxHeight,
        emptyTrayMaxHeightFraction,
        checkoutButtonHeight,
        bestSeatsSelectHeight,
        bestSeatsStepperWidth,
        sheetMaxHeightFraction,
        emptyTrayMaxHeight,
        sheetFullHeightFraction,
        cartCardMinHeight,
        cartCardGap,
        cartPeekMaxHeight,
        confirmCardGutter,
        confirmCardMaxWidth,
        confirmCardRestInset,
        confirmCardSeatGap,
        confirmCardTopInset,
        confirmPhotoHeight,
        confirmPillHeight,
        confirmTierHeight,
        confirmActionHeight,
        selectorHeight,
        accessibilityControlSize,
        mapControlSize,
        legendChipFontSize,
      ]);
}

/// Whether the device is a tablet: its shortest side is
/// [SeatLayerSizeTokens.tabletShortestSide] or more.
///
/// A phone is a phone however it is held. Turned sideways it is wide enough
/// for the wide composition and the dialog, but only 390 to 430 tall, and
/// both are built for a tablet's height. So the device's shortest side
/// decides, never its width alone.
bool seatLayerOnTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >=
    SeatLayerSizeTokens.tabletShortestSide;
