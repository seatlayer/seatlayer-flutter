import 'package:flutter/widgets.dart';

import 'picker_models.dart';
import 'picker_options.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';

/// Builds a replacement for one part of the default picker composition.
typedef SeatLayerPickerPartBuilder = Widget Function(
  BuildContext context,
  SeatLayerPickerPartContext part,
);

/// What a part builder is given: the live state, the controller, and the
/// widget the drop-in would have rendered.
class SeatLayerPickerPartContext {
  /// Creates a part context. Constructed by the picker, not by hosts.
  const SeatLayerPickerPartContext({
    required this.state,
    required this.controller,
    required this.defaultChild,
  });

  /// The most recent picker state.
  final SeatLayerPickerState state;

  /// The session driver, for actions the replacement needs to perform.
  final SeatLayerPickerController controller;

  /// What the default composition would have rendered here.
  ///
  /// Wrap it to decorate a part, or ignore it to replace one outright.
  final Widget defaultChild;
}

/// [child], or what the host's [builder] makes of it.
///
/// Not exported.
Widget pickerPart(
  BuildContext context,
  SeatLayerPickerPartBuilder? builder,
  Widget child,
) {
  if (builder == null) return child;
  final controller = SeatLayerPickerScope.controllerOf(context);
  return builder(
    context,
    SeatLayerPickerPartContext(
      state: controller.state,
      controller: controller,
      defaultChild: child,
    ),
  );
}

/// Hands the layout's builders to the parts that stand inside other parts: the
/// clock in the header, the notice in the cart, the states over the map.
///
/// Not exported.
class PickerBuildersScope extends InheritedWidget {
  /// Provides [builders] below it.
  const PickerBuildersScope({
    super.key,
    required this.builders,
    required super.child,
  });

  /// The host's builders.
  final SeatLayerPickerBuilders builders;

  @override
  bool updateShouldNotify(PickerBuildersScope old) => builders != old.builders;
}

/// Whether [context] is inside the ready-made layout. Not exported.
bool pickerIsReadyMade(BuildContext context) =>
    context.getInheritedWidgetOfExactType<PickerBuildersScope>() != null;

/// Whether the picker's own seat card asks about the seats, and how many guests
/// come to a table: neither switched off nor replaced, and with no table prompt
/// of the host's. Not exported.
bool pickerSeatCardIsReadyMade(
  SeatLayerPickerOptions options,
  SeatLayerPickerBuilders builders,
) =>
    options.chrome.showConfirmCard &&
    builders.tablePrompt == null &&
    builders.confirmCard == null &&
    builders.seatConfirmation == null;

/// Whether a table in the cart at [context] can have the picker's own seat card
/// again. Not exported.
bool pickerSeatCardAsksAgain(BuildContext context) {
  final builders = context
      .dependOnInheritedWidgetOfExactType<PickerBuildersScope>()
      ?.builders;
  return builders != null &&
      pickerSeatCardIsReadyMade(
        SeatLayerPickerScope.optionsOf(context),
        builders,
      );
}

/// [child], or what the builder that [slot] picks makes of it.
///
/// Without a [PickerBuildersScope], as in a layout of the host's own, there is
/// nothing to replace. Not exported.
Widget pickerSlot(
  BuildContext context,
  SeatLayerPickerPartBuilder? Function(SeatLayerPickerBuilders builders) slot,
  Widget child,
) {
  final builders = context
      .dependOnInheritedWidgetOfExactType<PickerBuildersScope>()
      ?.builders;
  return pickerPart(context, builders == null ? null : slot(builders), child);
}

/// Optional replacements for non-mandatory parts of the adaptive picker.
///
/// Every builder works on a phone and in the wide layout, except where it says
/// otherwise, and only while the option that shows its part is on.
///
/// A part that comes and goes is built only while it is up, except
/// [actionError], [venue3D] and [seatViewChrome]: read [SeatLayerPickerPartContext
/// .state] in them and return an empty widget where it has nothing for them.
///
/// The complete layout and the test-mode marker do not have builder slots, so a
/// custom builder cannot suppress the marker. Its appearance remains
/// configurable through the picker theme.
class SeatLayerPickerBuilders {
  /// Creates a builder set; every slot is optional.
  const SeatLayerPickerBuilders({
    this.header,
    this.priceRail,
    this.legend,
    this.sectionNavigator,
    this.floorSelector,
    this.floorStrip,
    this.dockBar,
    this.accessibilityFilters,
    this.map,
    this.mapControls,
    this.bestAvailable,
    this.seatConfirmation,
    this.confirmCard,
    this.generalAdmissionPrompt,
    this.tablePrompt,
    this.suiteRequest,
    this.selectionTray,
    this.cartSheet,
    this.venue3D,
    this.seatViewChrome,
    this.holdCountdown,
    this.holdLapse,
    this.actionError,
    this.checkoutBar,
    this.loading,
    this.error,
    this.empty,
    this.accessPanel,
    this.bookedOverlay,
    this.toast,
  });

  /// Replaces the header.
  final SeatLayerPickerPartBuilder? header;

  /// Replaces the price legend. Alias of [legend]; prefer [legend].
  final SeatLayerPickerPartBuilder? priceRail;

  /// Replaces the price legend.
  final SeatLayerPickerPartBuilder? legend;

  /// Replaces the wide layout's section chip list. A phone has none.
  final SeatLayerPickerPartBuilder? sectionNavigator;

  /// Replaces the button on the map that names the level and lists the others.
  ///
  /// The wide layout has it in 3D, and on the flat map without the floor strip.
  final SeatLayerPickerPartBuilder? floorSelector;

  /// Replaces the multi-floor venue's floor chip strip. One of your own is drawn
  /// on a phone too.
  final SeatLayerPickerPartBuilder? floorStrip;

  /// Replaces the phone's rung-2 dock bar.
  final SeatLayerPickerPartBuilder? dockBar;

  /// Replaces the accessibility filter control.
  final SeatLayerPickerPartBuilder? accessibilityFilters;

  /// Replaces the drawn map surface.
  final SeatLayerPickerPartBuilder? map;

  /// Replaces the map corner controls.
  final SeatLayerPickerPartBuilder? mapControls;

  /// Replaces the best-available finder.
  final SeatLayerPickerPartBuilder? bestAvailable;

  /// Replaces the wide layout's seat confirmation. A phone uses it where there
  /// is no [confirmCard].
  final SeatLayerPickerPartBuilder? seatConfirmation;

  /// Replaces the phone's seat confirm card.
  final SeatLayerPickerPartBuilder? confirmCard;

  /// Replaces the general-admission quantity prompt.
  final SeatLayerPickerPartBuilder? generalAdmissionPrompt;

  /// Asks how many guests come to a table, in the place of the seat card, which
  /// asks it itself.
  ///
  /// Yours ends with `SeatLayerPickerController.setTableQuantity`: the table is
  /// answered for then. `removeObject` gives it back.
  final SeatLayerPickerPartBuilder? tablePrompt;

  /// Replaces the card of a suite that buyers ask the organizer for.
  ///
  /// It reads `SeatLayerPickerController.suiteRequest`, sends the answers with
  /// `sendSuiteRequest` and leaves with `dismissSuiteRequest`.
  final SeatLayerPickerPartBuilder? suiteRequest;

  /// Replaces the ticket list inside the cart. A phone has it while there are
  /// tickets.
  final SeatLayerPickerPartBuilder? selectionTray;

  /// Replaces the phone's cart sheet, with [selectionTray], [bestAvailable],
  /// [holdLapse], [actionError] and [checkoutBar] in it. The wide layout has a
  /// side panel, whose parts are replaced one by one.
  final SeatLayerPickerPartBuilder? cartSheet;

  /// Replaces the chrome drawn over the immersive 3D scene.
  final SeatLayerPickerPartBuilder? venue3D;

  /// Replaces the caption strip drawn over the 2D seat-view panorama.
  final SeatLayerPickerPartBuilder? seatViewChrome;

  /// Replaces the hold countdown in the ready-made header.
  final SeatLayerPickerPartBuilder? holdCountdown;

  /// Replaces the notice that a hold ran out.
  ///
  /// `SeatLayerPickerController.holdLapse` has what ran out,
  /// `reselectLapsedSeats` takes the seats back and `dismissHoldLapse` puts the
  /// notice away.
  final SeatLayerPickerPartBuilder? holdLapse;

  /// Replaces the inline action error bar.
  final SeatLayerPickerPartBuilder? actionError;

  /// Replaces the checkout call to action.
  final SeatLayerPickerPartBuilder? checkoutBar;

  /// Replaces the loading view.
  final SeatLayerPickerPartBuilder? loading;

  /// Replaces the load-failure view. `SeatLayerPickerController.retry` loads the
  /// map again.
  ///
  /// It also stands in for the access panel where there is no [accessPanel].
  final SeatLayerPickerPartBuilder? error;

  /// Replaces what the map says when nothing is left to choose, with the
  /// sold-out statement.
  final SeatLayerPickerPartBuilder? empty;

  /// Replaces the panel that says why the map is closed to this buyer.
  ///
  /// `state.snapshot?.accessReason` says why. Offer
  /// `SeatLayerPickerController.refreshAccess`, which keeps the map and answers
  /// false where that did not help, or `retry`, which loads the map again.
  final SeatLayerPickerPartBuilder? accessPanel;

  /// Replaces the thank-you after a completed sale.
  ///
  /// `SeatLayerPickerController.bookedHandoff` has the sale, and
  /// `dismissBookedOverlay` gives the map back.
  final SeatLayerPickerPartBuilder? bookedOverlay;

  /// Replaces the short messages on the map.
  ///
  /// It is always there: wrap it or remove it. The text itself is not handed
  /// over, and removed, a message is not said to a screen reader either.
  final SeatLayerPickerPartBuilder? toast;
}
