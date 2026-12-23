/// The waiting line of a big on-sale, as the page reports it.
///
/// The page runs the line: it joins, waits, and holds the buyer's turn. What
/// the picker draws is only what the page says, in the page's own words.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';
import 'picker_models.dart';

/// The capability under which a page reports its waiting line and takes
/// `picker.joinLine`.
const String seatLayerWaitingLineCapability = 'waiting-line-v1';

/// The bridge command, named once so the gate and the send cannot drift.
@internal
const String seatLayerJoinLineCommand = 'picker.joinLine';

/// What the page's waiting line says right now.
///
/// Every text is in the page's language and ready to print. A part that is
/// null is one the page has nothing to say in.
@immutable
class SeatLayerWaitingLine {
  /// Creates a line's words.
  const SeatLayerWaitingLine({this.button, this.note, this.turn});

  /// What takes the place of the checkout button's own words, while no seats
  /// are held.
  final SeatLayerWaitingLineButton? button;

  /// The box above the cart.
  final SeatLayerWaitingLineNote? note;

  /// The buyer's turn and when it ends.
  final SeatLayerWaitingLineTurn? turn;

  /// Whether the line has words on the button or in the note. The sale has
  /// then not opened yet for this buyer, which is not the same as closed.
  bool get speaks => button != null || note != null;

  /// Decode `snapshot.line`; null for no line and for anything that is not an
  /// object. A part that is missing its words is left out.
  static SeatLayerWaitingLine? fromJson(Object? value) {
    if (jObj(value) == null) return null;
    return SeatLayerWaitingLine(
      button: SeatLayerWaitingLineButton.fromJson(jGet(value, 'button')),
      note: SeatLayerWaitingLineNote.fromJson(jGet(value, 'note')),
      turn: SeatLayerWaitingLineTurn.fromJson(jGet(value, 'turn')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerWaitingLine &&
      other.button == button &&
      other.note == note &&
      other.turn == turn;

  @override
  int get hashCode => Object.hash(button, note, turn);

  @override
  String toString() => 'SeatLayerWaitingLine($button, $note, $turn)';
}

/// The checkout button while the buyer waits.
@immutable
class SeatLayerWaitingLineButton {
  /// Creates the button's words.
  const SeatLayerWaitingLineButton({
    required this.words,
    this.fill,
    this.joins = false,
  });

  /// "320 ahead of you", "Opens in 12:05".
  final String words;

  /// How far the buyer has come, from 0 to 100, or null for no measure.
  final double? fill;

  /// Whether a press joins the line. Otherwise the button cannot be pressed.
  final bool joins;

  /// Decode `line.button`; null without words.
  static SeatLayerWaitingLineButton? fromJson(Object? value) {
    final words = _words(value, 'words');
    if (words == null) return null;
    final fill = jDouble(jGet(value, 'fill'));
    return SeatLayerWaitingLineButton(
      words: words,
      fill: fill == null || !fill.isFinite ? null : fill.clamp(0, 100),
      joins: jBool(jGet(value, 'joins')) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerWaitingLineButton &&
      other.words == words &&
      other.fill == fill &&
      other.joins == joins;

  @override
  int get hashCode => Object.hash(words, fill, joins);

  @override
  String toString() => 'SeatLayerWaitingLineButton($words, $fill, $joins)';
}

/// The box above the cart while the buyer waits.
@immutable
class SeatLayerWaitingLineNote {
  /// Creates the note.
  const SeatLayerWaitingLineNote({
    required this.heading,
    required this.sentence,
  });

  /// "Tickets go on sale today at 18:30".
  final String heading;

  /// "Keep this page open. It opens by itself."
  final String sentence;

  /// Decode `line.note`; null when neither text is there.
  static SeatLayerWaitingLineNote? fromJson(Object? value) {
    final heading = _words(value, 'heading');
    final sentence = _words(value, 'sentence');
    if (heading == null && sentence == null) return null;
    return SeatLayerWaitingLineNote(
      heading: heading ?? '',
      sentence: sentence ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerWaitingLineNote &&
      other.heading == heading &&
      other.sentence == sentence;

  @override
  int get hashCode => Object.hash(heading, sentence);

  @override
  String toString() => 'SeatLayerWaitingLineNote($heading)';
}

/// The buyer's turn: until [endsAt] they may hold seats.
@immutable
class SeatLayerWaitingLineTurn {
  /// Creates a turn.
  const SeatLayerWaitingLineTurn({required this.words, required this.endsAt});

  /// "Your turn".
  final String words;

  /// When it ends, in milliseconds since the epoch on this device's clock.
  final double endsAt;

  /// [endsAt] as a moment.
  DateTime get endDate => DateTime.fromMillisecondsSinceEpoch(endsAt.round());

  /// Decode `line.turn`; null without its words or its end.
  static SeatLayerWaitingLineTurn? fromJson(Object? value) {
    final words = _words(value, 'words');
    final endsAt = jDouble(jGet(value, 'endsAt'));
    if (words == null || endsAt == null) return null;
    if (!endsAt.isFinite || endsAt.abs() > _lastMoment) return null;
    return SeatLayerWaitingLineTurn(words: words, endsAt: endsAt);
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerWaitingLineTurn &&
      other.words == words &&
      other.endsAt == endsAt;

  @override
  int get hashCode => Object.hash(words, endsAt);

  @override
  String toString() => 'SeatLayerWaitingLineTurn($words, $endsAt)';
}

/// The furthest moment a [DateTime] can name, in milliseconds.
const double _lastMoment = 8640000000000000;

String? _words(Object? value, String key) {
  final words = jStr(jGet(value, key))?.trim() ?? '';
  return words.isEmpty ? null : words;
}

/// What the line changes about the rest of the picker.
@internal
extension SeatLayerPickerLineState on SeatLayerPickerState {
  /// The line's button, while it stands for the checkout button: seats already
  /// held keep their own.
  SeatLayerWaitingLineButton? get lineButton =>
      hold == null ? line?.button : null;

  /// The turn whose clock the header shows. A hold's own clock wins.
  SeatLayerWaitingLineTurn? get lineTurn => hold == null ? line?.turn : null;

  /// Whether the picker says that sales are closed. Before a sale opens the
  /// page says closed too, and the line says when it does open.
  bool get saysSalesClosed =>
      event?.salesClosed == true && line?.speaks != true;
}
