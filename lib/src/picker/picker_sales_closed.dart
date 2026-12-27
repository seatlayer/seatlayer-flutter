import 'package:flutter/foundation.dart';

import 'picker_models.dart';
import 'picker_strings.dart';
import 'picker_waiting_line.dart';

/// What the picker says about an event whose tickets can not be bought now:
/// one reason, in the same words in every place.
@internal
class PickerSalesClosedWords {
  const PickerSalesClosedWords._({
    required this.title,
    required this.sentence,
    required this.pill,
    required this.button,
    required this.toast,
    String? press,
  }) : press = press ?? toast;

  /// Reads the reason from the event.
  ///
  /// [held] is the number of tickets the buyer holds.
  factory PickerSalesClosedWords.of(
    SeatLayerPickerState state,
    SeatLayerPickerStrings strings, {
    int held = 0,
  }) {
    final event = state.event;
    switch (event?.salesState) {
      case 'setup' || 'testable':
        return PickerSalesClosedWords._(
          title: strings.salesNotOpenPill,
          sentence: strings.salesNotOpenCopy,
          pill: strings.salesNotOpenPill,
          button: strings.salesNotOpenPill,
          toast: strings.salesNotOpenCopy,
        );
      case 'paused' || 'live':
        return PickerSalesClosedWords._(
          title: strings.salesCloseTitle,
          sentence: state.hold != null && held > 0
              ? strings.salesCloseHeld(held)
              : event?.venueSelling == true
                  ? strings.salesCloseVenue
                  : '',
          pill: strings.salesClosed,
          button: strings.salesClosedCta,
          toast: strings.salesCloseSwitch,
          press: strings.salesCloseTap,
        );
      case 'ended':
        return PickerSalesClosedWords._(
          title: strings.eventEndedTitle,
          // The event's own date stands under the title and says when.
          sentence: '',
          pill: strings.eventEndedTitle,
          button: strings.salesClosedCta,
          toast: strings.eventEndedToast,
        );
      default:
        return PickerSalesClosedWords._(
          title: strings.salesClosed,
          sentence: strings.salesClosedCopy,
          pill: strings.salesClosed,
          button: strings.salesClosedCta,
          toast: strings.salesClosedToast,
        );
    }
  }

  /// The cart's own line, and the statement's bold one.
  final String title;

  /// The line under it; empty when there is nothing to add.
  final String sentence;

  /// The header's short words.
  final String pill;

  /// The checkout button's words, while it can not be pressed.
  final String button;

  /// Said once, when the sale closes while the picker is open.
  final String toast;

  /// Said about a press that is given back. The sale may have closed long
  /// before it.
  final String press;
}

/// What closed sales mean for this buyer.
@internal
extension SeatLayerPickerSalesClosedState on SeatLayerPickerState {
  /// Whether there is nothing left to buy or to pay for. Seats held before
  /// online sales closed can still be paid for; after the event they can not.
  bool get closedForThisBuyer =>
      saysSalesClosed && (hold == null || event?.salesState == 'ended');
}
