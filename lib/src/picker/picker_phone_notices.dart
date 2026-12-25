/// What the phone's picker says over its map: messages, the states a buyer has
/// to know of, and the loading or failure cover. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'picker_a11y.dart';
import 'picker_builders.dart';
import 'picker_options.dart';
import 'picker_prompt_presentation.dart';
import 'picker_states.dart';
import 'picker_toast.dart';

/// The three, one over the other.
class PickerPhoneNotices extends StatelessWidget {
  /// Lays them over the map.
  const PickerPhoneNotices({
    super.key,
    required this.toastInset,
    required this.stateInset,
    required this.showExtendHoldPrompt,
    required this.toast,
    required this.onCheckout,
    required this.status,
  });

  /// What a message has to stand clear of at the foot of the map: the card
  /// that asks, or else the map's own chrome.
  final double toastInset;

  /// The same for the states, which take the card's place.
  final double stateInset;

  /// Whether the picker offers more time itself.
  final bool showExtendHoldPrompt;

  /// The host's own message layer.
  final SeatLayerPickerPartBuilder? toast;

  /// The host's checkout, for a message's "Try again".
  final SeatLayerCheckoutCallback onCheckout;

  /// What covers the map while the page loads or has failed; null reveals it.
  final Widget? status;

  @override
  Widget build(BuildContext context) => seatLayerReadingOrder(
        SeatLayerPickerReadingOrder.notice,
        SeatLayerTypeScale.state(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              pickerPart(
                context,
                toast,
                SeatLayerPickerToastLayer(
                  bottomInset: toastInset,
                  onCheckout: onCheckout,
                ),
              ),
              SeatLayerPickerStateLayer(
                bottomInset: stateInset,
                showExtendHoldPrompt: showExtendHoldPrompt,
              ),
              PickerStatusOverlay(overlay: status),
            ],
          ),
        ),
      );
}
