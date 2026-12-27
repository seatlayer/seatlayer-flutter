/// What a refused action says to the buyer, in the web picker's own sentences.
///
/// The machine code and the server's message stay with the host's `onError`.
/// A sentence the page wrote for the buyer comes first. Which sentence a code
/// gets then follows the web picker: the code decides where it names its own
/// sentence, and otherwise the action the buyer asked for does.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';
import '../seat_layer_error.dart';
import 'picker_models.dart';
import 'picker_strings.dart';

/// The action a failure answered, as far as its sentence needs it.
class PickerActionFailure {
  const PickerActionFailure(
    this.command, {
    this.quantity,
    this.label,
    this.suiteNames = const <String, String>{},
  });

  final String command;

  /// How many seats Best Available was asked for.
  final int? quantity;

  /// The cart line a removal named, as the buyer reads it.
  final String? label;

  /// What the buyer knows a seat of a whole suite as, by the seat's label.
  final Map<String, String> suiteNames;
}

/// Remembers which action each failure answered: what a refusal says depends
/// on what the buyer asked for.
@internal
mixin PickerFailureLog on ValueNotifier<SeatLayerPickerState> {
  final Expando<PickerActionFailure> _failures =
      Expando<PickerActionFailure>('picker action failures');

  /// The state with [error], the answer to [command] with [payload].
  @internal
  SeatLayerPickerState failed(Object error, String command, [Object? payload]) {
    if (error is SeatLayerError) {
      final labels = jGet(payload, 'labels');
      final label = jStr(
        labels is List ? labels.firstOrNull : jGet(payload, 'label'),
      );
      final line = value.cartLines
          .where((item) => label != null && item.label == label)
          .firstOrNull;
      _failures[error] = PickerActionFailure(
        command,
        quantity: jInt(jGet(payload, 'qty')),
        label: line?.suite?.name ?? line?.buyerFacingLabel ?? label,
        suiteNames: <String, String>{
          for (final item in value.cartLines)
            if (item.suite case final suite?) item.label: suite.name,
        },
      );
    }
    return value.withActionError(error);
  }

  Object? _onCard;

  /// A card over the map tells the buyer of [error] itself.
  @internal
  void saidOnCard(Object error) => _onCard = error;

  /// Whether [error] is told by a card, and by nothing else.
  @internal
  bool isSaidOnCard(Object error) => identical(_onCard, error);

  /// The action [error] answered, when it answered one.
  @internal
  PickerActionFailure? failureFor(SeatLayerError error) => _failures[error];
}

/// One buyer sentence, with the line under it where the picker has one.
typedef PickerErrorWords = ({String message, String? detail});

/// A hold asked for outside the buyer's turn on an event with a waiting line.
/// Its message is what to say.
const String seatLayerLineWaitingCode = 'line_waiting';

/// Commands that secure seats, where any refusal means the seats were not
/// secured.
const Set<String> _holdCommands = <String>{
  'hold',
  'picker.continue',
  'picker.holdGA',
  'picker.holdSelection',
  'picker.resumeHold',
  'picker.setTableQuantity',
};

/// Whether [command] secures seats: a hold, or the step to checkout.
bool pickerSecuresSeats(String? command) =>
    command != null && _holdCommands.contains(command);

/// Failures of the app, the page or the call itself, where asking again cannot
/// help: a page the app cannot speak to, or a call made wrongly.
const Set<String> _cannotRetry = <String>{
  'bad_payload',
  'destroyed',
  'handoff_not_owned',
  'holdId_required',
  'idempotency_key_conflict',
  'idempotency_key_reused',
  'invalid_channel_scope',
  'invalid_expect_extends',
  'invalid_idempotency_key',
  'invalid_referral',
  'labels_and_holdId_required',
  'picker_requires_protocol_2',
  'read_only',
  'selections_required',
  'sl_incompatible',
  'table_quantity_rejected',
  'unsupported_command',
  'unsupported_state_contract',
};

/// The same, where asking again may help.
const Set<String> _mayRetry = <String>{
  'command_failed',
  'internal_error',
  'not_ready',
  'picker_error',
  'render_failed',
  'sl_decoding',
  'sl_handshake_timeout',
  'sl_transport',
  'unknown_error',
};

/// What a web view calls a request that reached no server. Such a failure has
/// no code of its own: it arrives under the page's fallback code with only the
/// browser's message.
final RegExp _noConnection = RegExp(
  'failed to fetch|load failed|network ?error|network connection was lost|'
  'internet connection appears to be offline|could not connect to the server|'
  'request timed out|hostname could not be found',
  caseSensitive: false,
);

/// The buyer's sentence for [error]: never a code, the server's message or an
/// exception's own text.
PickerErrorWords pickerErrorWords(
  Object error,
  SeatLayerPickerStrings strings, {
  PickerActionFailure? failure,
}) {
  PickerErrorWords line(String message, [String? detail]) =>
      (message: message, detail: detail);

  // An exception of the app's own: its request may go through a second time.
  if (error is! SeatLayerError) return line(strings.checkConnection);

  final payload = error is BridgeFailure ? error.payload : null;
  final written = payload?.buyerMessage;
  if (written != null) return line(written);

  final details = payload?.details;
  final status = jInt(jGet(details, 'status'));
  final command = failure?.command;
  final code = error.code;
  // The page's fallback codes carry an HTTP status when the server did answer,
  // with nothing more to say about it.
  final answered = !_cannotRetry.contains(code) && !_mayRetry.contains(code) ||
      (status != null && (code == 'command_failed' || code == 'picker_error'));

  // Neither the action's sentence nor one of the code's own is true of it.
  final other = line(
    _cannotRetry.contains(code)
        ? strings.eventUnavailable
        : strings.checkConnection,
  );

  switch (code) {
    case seatLayerLineWaitingCode:
      // The seats are free: it is the buyer's turn that has not come.
      final sentence = payload?.message.trim() ?? '';
      return line(sentence.isEmpty ? strings.takingLonger : sentence);
    case 'maintenance_mode':
      final notice = jStr(jGet(details, 'notice'))?.trim() ?? '';
      if (notice.isNotEmpty) return line(notice);
      final seconds = jDouble(jGet(details, 'retryAfterS'));
      if (seconds == null || seconds < 0) {
        return line(strings.maintenancePausedShortly);
      }
      final minutes = (seconds / 60).ceil();
      return line(strings.maintenancePaused(minutes < 1 ? 1 : minutes));
    case 'sl_timeout' || 'host_timeout':
      return line(strings.checkConnection);
    case 'rate_limited':
      return line(strings.tooManyAttempts);
    case 'guests_only':
      return line(strings.guestsOnly);
    case 'guest_choice_closed':
      return line(strings.guestChoiceClosed);
    case 'event_closed':
      return line(strings.salesClosedToast);
    case 'companion_pair_required':
      return line(strings.companionPairRequired);
    case 'ticket_option_not_applicable':
      return line(strings.ticketOptionNotApplicable);
    case 'cannot_extend':
      return line(strings.couldNotAddMoreTime);
    case 'channel_paused':
      return line(strings.accessPausedTitle, strings.accessPausedCopy);
    case 'buyer_access_revoked':
      return line(strings.accessRevokedTitle, strings.accessRevokedCopy);
    case 'buyer_access_invalid' ||
          'buyer_access_expired' ||
          'access_provider_timeout' ||
          'access_provider_closed' ||
          'provider_failed' ||
          'no_token':
      return line(strings.accessExpiredTitle, strings.accessExpiredCopy);
    case 'access_provider_unavailable':
      return line(strings.accessUnverifiedTitle, strings.accessUnverifiedCopy);
  }
  if (code.startsWith('buyer_access_') && code.endsWith('_mismatch')) {
    return line(strings.accessUnverifiedTitle, strings.accessUnverifiedCopy);
  }

  final message = payload?.message ?? '';
  if (status == null
      ? _noConnection.hasMatch(message)
      : status == 503 ||
          (status >= 500 && message.startsWith('request_failed'))) {
    return line(strings.checkConnection);
  }
  if (message.contains('seat sales are closed')) {
    return line(strings.salesClosedToast);
  }

  // A removal and more time have their own sentence for every refusal; what
  // else was asked for is refused for a reason the code names.
  if (command != 'picker.removeCartLine' && command != 'picker.extendHold') {
    switch (code) {
      case 'hold_quantity_exceeded':
        // The limit, when the page passes the server's number on.
        final limit =
            jInt(jGet(details, 'max')) ?? jInt(jGet(details, 'limit'));
        if (limit == 1) return line(strings.maxOneTicketForOrder);
        if (limit != null && limit > 1) {
          return line(strings.maxTicketsForOrder(limit));
        }
      case 'seat_held_for_renewal':
        return line(strings.seatHeldForRenewal);
      case 'channel_access_denied':
        return line(strings.accessUnverifiedCopy);
      case 'hold_not_active':
        return line(strings.holdExpired);
      case 'hold_not_found' || 'legacy_hold_requires_restart':
        return line(strings.savedSeatsNotRestored);
      case 'order_edit_in_progress' ||
            'event_not_found' ||
            'key_not_found' ||
            'key_revoked' ||
            'mode_mismatch' ||
            'org_mismatch' ||
            'credit_limit_reached':
        return line(strings.eventUnavailable);
      case 'forbidden' || 'not_found'
          when command == 'picker.bestAvailable' ||
              _holdCommands.contains(command):
        return line(strings.eventUnavailable);
    }
  }

  if (command == 'picker.bestAvailable') {
    if (!answered) return other;
    return line(switch (code) {
      'not_enough_together' when failure?.quantity != null =>
        strings.couldNotFindSeatsTogether(failure!.quantity!),
      'sold_out' => strings.ticketTypeSoldOut,
      _ => strings.seatsNoLongerAvailableTryAnother,
    });
  }
  if (command == 'picker.removeCartLine') {
    final label = failure?.label;
    if (label == null || !answered) return other;
    return line(
      strings.couldNotRemoveLabel(
        label.startsWith('__sl_ga__') ? strings.generalAdmission : label,
      ),
    );
  }
  if (command == 'picker.extendHold' && answered) {
    return line(strings.couldNotAddMoreTime);
  }

  // A standing place has no name of its own to lose, and its area may well
  // have more: only seats are named.
  final named = (error.conflicts ?? const [])
      .map((conflict) => conflict.label ?? '')
      .where((label) => label.isNotEmpty)
      .map((label) => failure?.suiteNames[label] ?? label)
      .toSet()
      .take(3)
      .where((label) => !label.startsWith('__sl_ga__'))
      .toList(growable: false);
  if (named.isNotEmpty) {
    return line(
      named.length == 1
          ? strings.labelNoLongerAvailable(named.single)
          : strings.labelsNoLongerAvailable(named.join(', ')),
    );
  }
  if (code == 'sold_out') return line(strings.ticketTypeSoldOut);
  if (code == 'not_for_sale') return line(strings.seatUnavailable);
  if (_takenCodes.contains(code) ||
      (answered && _holdCommands.contains(command))) {
    return line(strings.seatsJustTaken);
  }
  return other;
}

/// Refusals that are about the seats whichever action met them.
const Set<String> _takenCodes = <String>{
  'allocation_exhausted',
  'conflict',
  'hold_unavailable',
  'invalid_selection',
  'not_enough_together',
  'release_closed',
  'release_exhausted',
};

/// How a failure is told: a lost line, a server that answered with a fault, or
/// anything else.
enum PickerFailureKind {
  /// No answer: the device or the line is down, or nothing came back in time.
  connection,

  /// The server answered, with a fault of its own (5xx).
  server,

  /// A refusal, or anything the two above do not cover.
  other,
}

final RegExp _pageHttpStatus = RegExp(r'page load failed: HTTP (\d{3})');

/// Which kind of failure [error] is.
PickerFailureKind pickerFailureKind(Object error) {
  if (error is TimeoutFailure || error is HandshakeTimeoutFailure) {
    return PickerFailureKind.connection;
  }
  if (error is TransportFailure) {
    final status = int.tryParse(
      _pageHttpStatus.firstMatch(error.detail)?.group(1) ?? '',
    );
    if (status != null) {
      return status >= 500 ? PickerFailureKind.server : PickerFailureKind.other;
    }
    return error.detail.startsWith('page load failed')
        ? PickerFailureKind.connection
        : PickerFailureKind.other;
  }
  if (error is! BridgeFailure) return PickerFailureKind.other;
  final payload = error.payload;
  // It has words of its own, which the two kinds above would not say.
  if (payload.buyerMessage != null || error.code == seatLayerLineWaitingCode) {
    return PickerFailureKind.other;
  }
  final status = jInt(jGet(payload.details, 'status'));
  if (error.code == 'sl_timeout' || error.code == 'host_timeout') {
    return PickerFailureKind.connection;
  }
  if (status == null) {
    return _noConnection.hasMatch(payload.message)
        ? PickerFailureKind.connection
        : PickerFailureKind.other;
  }
  return status >= 500 &&
          (error.code == 'command_failed' ||
              error.code == 'picker_error' ||
              error.code == 'internal_error' ||
              payload.message.startsWith('request_failed'))
      ? PickerFailureKind.server
      : PickerFailureKind.other;
}
