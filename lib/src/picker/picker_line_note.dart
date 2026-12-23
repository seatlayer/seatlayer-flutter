/// The box above the cart on an event with a waiting line, and the quiet card
/// it shares with "Sales are closed".
library;

import 'package:flutter/foundation.dart' show ValueListenable, internal;
import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_waiting_line.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// A heading and a sentence where the tickets would be.
///
/// Neutral by design: an accent-coloured panel reads as something to act on,
/// and there is nothing here to act on.
@internal
class SeatLayerStatementCard extends StatelessWidget {
  /// Creates the card.
  const SeatLayerStatementCard({
    super.key,
    required this.theme,
    required this.heading,
    required this.sentence,
    this.child,
  });

  /// The palette of the surface it stands on.
  final SeatLayerResolvedPickerTheme theme;

  /// The bold line; left out when empty.
  final String heading;

  /// The line under it; left out when empty.
  final String sentence;

  /// What stands under the two.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = this.theme;
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(pickerAlpha(theme.text, .05), theme.surface),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: theme.divider),
      ),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (heading.isNotEmpty)
            Text(
              heading,
              style: TextStyle(
                color: theme.text,
                fontSize: 13,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                fontFamily: theme.fontFamily,
              ),
            ),
          if (heading.isNotEmpty && sentence.isNotEmpty)
            const SizedBox(height: 4),
          if (sentence.isNotEmpty)
            Text(
              sentence,
              style: TextStyle(
                color: theme.mutedText,
                fontSize: 11.5,
                height: 1.45,
                fontFamily: theme.fontFamily,
              ),
            ),
          if (child case final under?) under,
        ],
      ),
    );
  }
}

/// What the waiting line says above the cart: "Tickets go on sale today at
/// 18:30", and to keep the page open.
///
/// Draws nothing while the page has no note, so it can be placed
/// unconditionally. The words are the page's. A screen reader is told once,
/// when the note appears; the note may change after that without a word.
class SeatLayerPickerLineNote extends StatefulWidget {
  /// Creates the note.
  const SeatLayerPickerLineNote({super.key, this.capsMap = false});

  /// Whether it stands on chrome that turns dark with the 3D scene, as the
  /// phone's cart row does, rather than on a panel of its own.
  final bool capsMap;

  @override
  State<SeatLayerPickerLineNote> createState() =>
      _SeatLayerPickerLineNoteState();
}

class _SeatLayerPickerLineNoteState extends State<SeatLayerPickerLineNote> {
  ValueListenable<SeatLayerWaitingLine?>? _source;
  SeatLayerWaitingLineNote? _note;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final source = SeatLayerPickerScope.controllerOf(context).waitingLine;
    if (identical(source, _source)) return;
    _source?.removeListener(_changed);
    _source = source..addListener(_changed);
    _read();
  }

  @override
  void dispose() {
    _source?.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted && _source?.value?.note != _note) setState(_read);
  }

  void _read() {
    final next = _source?.value?.note;
    if (_note == null && next != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final note = _note;
        if (!mounted || note == null) return;
        seatLayerAnnounce(
          context,
          <String>[note.heading, note.sentence]
              .where((words) => words.isNotEmpty)
              .join('\n'),
        );
      });
    }
    _note = next;
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;
    if (note == null) return const SizedBox.shrink();
    return SingleChildScrollView(
      primary: false,
      child: Semantics(
        container: true,
        child: SeatLayerStatementCard(
          theme: widget.capsMap
              ? seatLayerMapChromeThemeOf(context)
              : seatLayerPickerThemeOf(context),
          heading: note.heading,
          sentence: note.sentence,
        ),
      ),
    );
  }
}
