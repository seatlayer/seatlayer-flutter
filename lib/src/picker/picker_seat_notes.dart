/// SEAT NOTES — the one list of what a seat's own attributes say.
///
/// A seat can carry twelve accommodations, a wheelchair provision, three
/// selling marks and the organizer's own sentence, and every surface that
/// mentioned any of them used to decide for itself which ones matter. The tap
/// card showed a wheelchair line and one limited-view line in which restricted
/// BEAT obstructed, so a seat marked both told the buyer only half; the confirm
/// card showed a different pair; the cart showed two markers; premium reached
/// two surfaces out of five.
///
/// So the ANSWER lives here — [seatLayerSeatNoteRows] decides which rows a seat
/// earns and in what order — and the surfaces only draw it. It mirrors
/// `core/seatNotes.ts` in the runtime row for row, including the two rules
/// worth naming:
///
///  * **Restricted and obstructed are separate rows.** They used to collapse
///    into one line with restricted winning, which meant a seat behind both a
///    rail and a pillar was told about the rail and never about the pillar.
///  * **A wheelchair seat with a provision gets the provision row INSTEAD.**
///    "Empty wheelchair space" already says everything "wheelchair space"
///    would, and more precisely; listing both is one seat explained twice.
///
/// [SeatLayerSeatNotes] draws what the buyer has to know in quiet boxes, and
/// where the seat is in plain lines.
library;

import 'package:flutter/material.dart';

import '../payloads.dart';
import 'picker_seat_card_parts.dart';
import 'picker_seat_icons.dart';
import 'picker_strings.dart';
import 'picker_suites.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_theme.dart';

/// How a note row reads: its meaning is here, its colour is the surface's.
enum SeatLayerSeatNoteTone {
  /// An accommodation or a wheelchair provision — a neutral, factual row.
  access,

  /// A view restriction. Surfaces give this the amber caution treatment.
  warn,

  /// A premium seat — the gold tag.
  premium,

  /// The organizer's own sentence, with no attribute of its own.
  note,

  /// Where the seat is: at an aisle, in which kind of booth, by which way in.
  place,
}

/// One row of a seat's notes.
@immutable
class SeatLayerSeatNote {
  /// Creates a note row.
  const SeatLayerSeatNote({
    required this.key,
    required this.title,
    required this.tone,
    this.iconKey,
    this.note,
  });

  /// Stable identity for the row, for keying and for tests.
  final String key;

  /// Which drawing in [seatLayerSeatGlyphs] this row wears; null for a row of
  /// words alone.
  final String? iconKey;

  /// The row's title, already in the buyer's language.
  final String title;

  /// The tone the surface paints it in.
  final SeatLayerSeatNoteTone tone;

  /// The organizer's free text, attached to the row it belongs to.
  final String? note;

  @override
  bool operator ==(Object other) =>
      other is SeatLayerSeatNote &&
      other.key == key &&
      other.iconKey == iconKey &&
      other.title == title &&
      other.tone == tone &&
      other.note == note;

  @override
  int get hashCode => Object.hash(key, iconKey, title, tone, note);
}

/// What there is to say about a standing [area]: its wheelchair places with how
/// many of them are left, and the way in.
List<SeatLayerSeatNote> seatLayerAreaNotes(
  GAArea area,
  SeatLayerPickerStrings strings, {
  bool showEntrance = true,
}) {
  final entrance = area.entrance?.trim() ?? '';
  return <SeatLayerSeatNote>[
    if ((area.wheelchairPlaces ?? 0) > 0)
      if (strings.accessNeeds[_wheelchairKey] case final title?)
        SeatLayerSeatNote(
          key: 'access:$_wheelchairKey',
          iconKey: _wheelchairKey,
          title: title,
          tone: SeatLayerSeatNoteTone.access,
          note: strings.seatsLeft(area.wheelchairAvailable ?? 0),
        ),
    if (showEntrance && entrance.isNotEmpty)
      SeatLayerSeatNote(
        key: 'place:entrance',
        iconKey: 'entrance',
        title: strings.entrance,
        tone: SeatLayerSeatNoteTone.place,
        note: entrance,
      ),
  ];
}

/// Every row a seat's attributes earn, in reading order.
///
/// The order is fixed and is not discovery order: what kind of booth it is,
/// then what the seat PROVIDES (accommodations, then the physical wheelchair
/// fact) and that it is at an aisle, then what a buyer should know before
/// paying (restricted, obstructed, premium), then the organizer's own words,
/// and the way in last. Two seats with the same attributes always produce the
/// same list.
List<SeatLayerSeatNote> seatLayerSeatNoteRows({
  required SeatLayerPickerStrings strings,
  List<String>? accessibility,
  String? wheelchairSpaceType,
  SeatCommercialAttributes? commercial,
  bool aisle = false,
  String? boothType,
  String? entrance,
}) {
  final rows = <SeatLayerSeatNote>[];
  if (strings.boothTypes[boothType] case final booth?) {
    rows.add(SeatLayerSeatNote(
      key: 'booth:$boothType',
      iconKey: 'booth',
      title: booth,
      tone: SeatLayerSeatNoteTone.place,
    ));
  }
  final provision = wheelchairSpaceType;
  for (final type in accessibility ?? const <String>[]) {
    if (type == _wheelchairKey && provision != null) continue;
    final label = strings.accessNeeds[type];
    if (label == null) continue; // a key this build's taxonomy does not know
    rows.add(SeatLayerSeatNote(
      key: 'access:$type',
      iconKey: type,
      title: label,
      tone: SeatLayerSeatNoteTone.access,
    ));
  }
  if (provision == 'no-seat') {
    rows.add(SeatLayerSeatNote(
      key: 'wheelchair:no-seat',
      iconKey: _wheelchairKey,
      title: strings.emptyWheelchairSpace,
      tone: SeatLayerSeatNoteTone.access,
    ));
  } else if (provision == 'seat-present') {
    rows.add(SeatLayerSeatNote(
      key: 'wheelchair:seat-present',
      iconKey: _wheelchairKey,
      title: strings.accessiblePhysicalSeat,
      tone: SeatLayerSeatNoteTone.access,
    ));
  }
  if (aisle) {
    rows.add(SeatLayerSeatNote(
      key: 'place:aisle',
      iconKey: 'aisle',
      title: strings.aisleSeat,
      tone: SeatLayerSeatNoteTone.place,
    ));
  }
  if (commercial?.restrictedView == true) {
    rows.add(SeatLayerSeatNote(
      key: 'mark:restrictedView',
      iconKey: 'restrictedView',
      title: strings.restrictedView,
      tone: SeatLayerSeatNoteTone.warn,
    ));
  }
  if (commercial?.obstructedView == true) {
    rows.add(SeatLayerSeatNote(
      key: 'mark:obstructedView',
      iconKey: 'obstructedView',
      title: strings.obstructedView,
      tone: SeatLayerSeatNoteTone.warn,
    ));
  }
  if (commercial?.premium == true) {
    rows.add(SeatLayerSeatNote(
      key: 'mark:premium',
      iconKey: 'premium',
      title: strings.premiumSeat,
      tone: SeatLayerSeatNoteTone.premium,
    ));
  }
  _addOrganizerNote(rows, commercial?.note?.trim() ?? '', strings);
  final door = entrance?.trim() ?? '';
  if (door.isNotEmpty) {
    rows.add(SeatLayerSeatNote(
      key: 'place:entrance',
      iconKey: 'entrance',
      title: strings.entrance,
      tone: SeatLayerSeatNoteTone.place,
      note: door,
    ));
  }
  return rows;
}

void _addOrganizerNote(
  List<SeatLayerSeatNote> rows,
  String note,
  SeatLayerPickerStrings strings,
) {
  if (note.isEmpty) return;
  // The sentence belongs to the FIRST selling mark on the seat: an organizer
  // writing "pillar at the aisle end" is explaining the restriction, not
  // adding a second unrelated fact. With no mark to explain, it is its own row.
  final owner = rows.indexWhere((row) =>
      row.tone == SeatLayerSeatNoteTone.warn ||
      row.tone == SeatLayerSeatNoteTone.premium);
  if (owner >= 0) {
    final explained = rows[owner];
    rows[owner] = SeatLayerSeatNote(
      key: explained.key,
      iconKey: explained.iconKey,
      title: explained.title,
      tone: explained.tone,
      note: note,
    );
    return;
  }
  rows.add(SeatLayerSeatNote(
    key: 'note',
    iconKey: 'note',
    title: strings.organizerNote,
    tone: SeatLayerSeatNoteTone.note,
    note: note,
  ));
}

/// The rows a selected seat earns, read from the runtime's own fields.
List<SeatLayerSeatNote> seatLayerSeatNotesFor(
  SelectedSeat seat,
  SeatLayerPickerStrings strings, {
  bool showEntrance = true,
}) =>
    seatLayerSeatNoteRows(
      strings: strings,
      accessibility: seat.accessibility,
      wheelchairSpaceType: seat.wheelchairSpaceType,
      commercial: seat.commercial,
      aisle: seat.aisle,
      boothType: seat.boothType,
      entrance: showEntrance ? seat.entrance : null,
    );

/// What a card says of a seat that its holder sells on, [count] of them with
/// it on the card; null for any other seat.
SeatLayerSeatNote? seatLayerResaleNote(
  SelectedSeat seat,
  int count,
  SeatLayerPickerStrings strings,
) =>
    seat.resale == null
        ? null
        : SeatLayerSeatNote(
            key: 'resale',
            iconKey: 'resale',
            title: strings.resale,
            tone: SeatLayerSeatNoteTone.access,
            note:
                count > 1 ? strings.soldTogether(count) : strings.resaleHolder,
          );

/// What stands under a whole suite's band: where its seats are, then what
/// comes with it. The page's words, without an icon.
List<SeatLayerSeatNote> seatLayerSuiteNotes(SeatLayerPickerSuite suite) =>
    <SeatLayerSeatNote>[
      for (final (key, words) in <(String, String?)>[
        ('suite:place', suite.placeText),
        ('suite:included', suite.includedText),
      ])
        if (words != null)
          SeatLayerSeatNote(
            key: key,
            title: words,
            tone: SeatLayerSeatNoteTone.access,
          ),
    ];

const String _wheelchairKey = 'wheelchair';

/// The colour of a note's drawing: only a warning and a premium seat have one
/// of their own.
Color seatLayerSeatNoteIconInk(
  SeatLayerResolvedPickerTheme theme,
  SeatLayerSeatNoteTone tone,
) =>
    switch (tone) {
      SeatLayerSeatNoteTone.warn => theme.warnText,
      SeatLayerSeatNoteTone.premium => theme.premiumText,
      _ => theme.mutedText,
    };

/// A seat's notes, one under the other.
class SeatLayerSeatNotes extends StatelessWidget {
  /// Draws [rows].
  const SeatLayerSeatNotes({super.key, required this.rows});

  /// The notes, in reading order.
  final List<SeatLayerSeatNote> rows;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (index, row) in rows.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: index == 0 ? 0 : SeatLayerSizeTokens.confirmBodyGap,
              ),
              child: _NoteRow(row: row),
            ),
        ],
      );
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.row});

  final SeatLayerSeatNote row;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final Widget? icon = switch (row.iconKey) {
      null => null,
      final key => SeatLayerSeatIcon(
          iconKey: key,
          size: SeatLayerSizeTokens.confirmNoteIconSize,
          color: seatLayerSeatNoteIconInk(theme, row.tone),
        ),
    };
    final note = row.note;
    if (row.tone != SeatLayerSeatNoteTone.place) {
      return PickerCardBox(title: row.title, detail: note, leading: icon);
    }
    // Where the seat is needs no box: it is a fact, not something to weigh.
    final words = PickerCardBox.detailStyle(context).copyWith(
      color: theme.text,
    );
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            PickerFirstLine(style: words, child: icon),
            const SizedBox(width: SeatLayerSizeTokens.confirmNoteGap),
          ],
          Expanded(
            child: Text(
              note == null ? row.title : '${row.title}: $note',
              style: words,
            ),
          ),
        ],
      ),
    );
  }
}
