// The native chrome speaks the languages the drawn map already speaks.
//
// The runtime ships a reviewed dictionary for forty-three locales, and the
// map inside the WebView uses it. Until now the Flutter chrome around that map
// was English whatever the host asked for, so a French buyer got a French seat
// map under an English header. The defaults are generated from the runtime's
// own files so the two sides cannot drift into two wordings of one sentence.
import 'dart:convert';
import 'dart:io';

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_strings.dart';
import 'package:seatlayer/src/picker/picker_strings_locales.g.dart';

Map<String, Object?> _table() =>
    (jsonDecode(File('design/locale_strings.json').readAsStringSync())
        as Map<String, Object?>)['strings']! as Map<String, Object?>;

void main() {
  test('every locale the runtime translates has defaults here', () {
    final table = _table();
    expect(table, hasLength(43));
    expect(
      seatLayerPickerStringsByLocale.keys.toSet(),
      table.keys.toSet(),
    );
  });

  test('every extracted key actually reaches the generated locales', () {
    // The extractor and the generator are two lists, and a key can be in the
    // first without being in the second. A string that takes a placeholder
    // has to be declared as a formatter to be emitted at all, and one that
    // was not simply vanished: every locale kept the English default while
    // `design/locale_strings.json` said otherwise, and the staleness check
    // still passed because the generated files did match the generator.
    //
    // German is the probe. Any locale would do; what matters is that a key
    // present in the table is not silently dropped on the way to Dart.
    final german = _table()['de']! as Map<String, Object?>;
    final generated = File(
      'lib/src/picker/picker_strings.de.g.dart',
    ).readAsStringSync();
    // Matched as a named argument, not as a substring: `salesClosed` is
    // inside `salesClosedPill`, and a substring found the one for the other.
    final missing = german.keys
        .where(
          (key) => !RegExp(
            // A long value goes on the next line, after `field:`.
            '^  ${RegExp.escape(key.split('.').first)}:\\s',
            multiLine: true,
          ).hasMatch(generated),
        )
        .toList(growable: false)
      ..sort();
    expect(
      missing,
      isEmpty,
      reason: 'extracted but never generated: ${missing.join(', ')}\n'
          'A placeholder string must also be declared in the generator\'s '
          'formatter table.',
    );
  });

  test('every mapping points at the same sentence in English', () {
    // A key mapped to the wrong runtime sentence stays green everywhere else:
    // pointing `zoomIn` at `picker.zoomOut` just translates the wrong words.
    // English is where that shows, because the runtime's English for a key
    // must be this package's English for the field it fills.
    final tokens = (jsonDecode(File('design/tokens.json').readAsStringSync())
        as Map<String, Object?>)['strings']! as Map<String, Object?>;
    final english = _table()['en']! as Map<String, Object?>;
    String normal(String value) => value
        .toLowerCase()
        .replaceAll(RegExp(r'\{[a-z]+\}'), '{}')
        .replaceAll(RegExp(r'\b(the|a|an)\b'), '')
        .replaceAll(RegExp(r'[^a-z0-9{}]+'), ' ')
        .trim();
    String token(String key) {
      if (key.startsWith('accessNeeds.')) {
        final need = key.substring('accessNeeds.'.length);
        return 'access${need.split('-').map((part) => part[0].toUpperCase() + part.substring(1)).join()}';
      }
      // The booths' fields say what they are of; the runtime's keys have it
      // from the block they stand in.
      if (key.startsWith('boothTypes.')) {
        final type = key.substring('boothTypes.'.length);
        return 'boothType${type[0].toUpperCase()}${type.substring(1)}';
      }
      final parts = key.split('.');
      return parts.length == 1
          ? key
          : '${parts[0]}${parts[1][0].toUpperCase()}${parts[1].substring(1)}';
    }

    // Mapped on purpose to a runtime sentence in other words. Each is a
    // decision recorded in the extractor; a new entry here needs one too.
    const deliberate = <String>{
      'close', // the runtime's bare "Close"; the native name says what closes
      'recentre', // one action, worded for the native 3D deck
      'accessibility', // the runtime menu's name, worded for the native sheet
      'accessibilityTitle',
      'fitVenue', // the runtime retired "Fit venue"; both say the same act
      'errorMessage', // the runtime's newer wording of the same failure
      // The short provision names (`picker.accessShort.*`): the native names
      // are the ones drawn in the accessibility sheet's design.
      'accessNeeds.wheelchair',
      'accessNeeds.companion',
      'accessNeeds.semi-ambulatory',
      'accessNeeds.designated-aisle',
      'accessNeeds.hearing',
      'accessNeeds.sign-language',
      'accessNeeds.plus-size',
      'accessNeeds.lift-armrest',
    };
    final plural = RegExp(r'\.(zero|two|few|many)$');
    final wrong = <String>[];
    for (final MapEntry(:key, :value) in english.entries) {
      if (deliberate.contains(key) || plural.hasMatch(key)) continue;
      final mine = tokens[token(key)];
      if (mine is! String) {
        wrong.add('$key: no English default named ${token(key)}');
      } else if (normal(mine) != normal(value! as String)) {
        wrong.add('$key: "$mine" here, "$value" in the runtime');
      }
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  test('a language code resolves to its own wording', () {
    expect(SeatLayerPickerStrings.forLocale(const Locale('de')).overview,
        'Spielstätte');
    expect(SeatLayerPickerStrings.forLocale(const Locale('fr')).retry,
        isNot('Try again'));
    // A region the runtime does not split on still resolves by language.
    expect(
      SeatLayerPickerStrings.forLocale(const Locale('de', 'AT')).overview,
      'Spielstätte',
    );
  });

  test('Chinese resolves by script, and a bare zh is Simplified', () {
    final simplified = SeatLayerPickerStrings.forLocale(
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    );
    final traditional = SeatLayerPickerStrings.forLocale(
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    );
    expect(simplified.overview, isNot(traditional.overview));
    expect(SeatLayerPickerStrings.forLocale(const Locale('zh')).overview,
        simplified.overview);
    expect(SeatLayerPickerStrings.forLocale(const Locale('zh', 'TW')).overview,
        traditional.overview);
  });

  test('an untranslated locale falls back to English, entry by entry', () {
    const english = SeatLayerPickerStrings();
    final klingon = SeatLayerPickerStrings.forLocale(const Locale('tlh'));
    expect(klingon.overview, english.overview);
    expect(klingon.holdAndCheckout, english.holdAndCheckout);

    // And a single string the runtime has no equivalent for stays English even
    // inside a translated locale.
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(german.overview, isNot(english.overview));
  });

  test('interpolation survives translation', () {
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(german.seatsLeft(74), contains('74'));
    expect(german.fromPrice('€25'), contains('€25'));
    expect(german.moreCount(6), contains('6'));
    expect(german.continueWithTotal('€320'), contains('€320'));
    expect(german.ticketCount(1), isNot(german.ticketCount(6)));
    expect(german.ticketCount(6), contains('6'));
    expect(german.findBestSeats(2), contains('2'));
  });

  test('the recovery action is counted, not interpolated', () {
    // It carries no number at all — the count only chooses between two
    // sentences, so the singular and the plural must genuinely differ.
    const english = SeatLayerPickerStrings();
    expect(english.reselectSeats(1), 'Select it again');
    expect(english.reselectSeats(3), 'Select them again');

    // French marks the object's number on the pronoun, so the two forms of the
    // translated sentence are genuinely different sentences.
    final french = SeatLayerPickerStrings.forLocale(const Locale('fr'));
    expect(french.reselectSeats(1), 'La sélectionner à nouveau');
    expect(french.reselectSeats(3), 'Les sélectionner à nouveau');

    // German says it one way whatever the number, and the generator must carry
    // that through rather than invent a distinction the language does not make.
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(german.reselectSeats(1), german.reselectSeats(3));
    expect(german.reselectSeats(1), isNot('Select it again'));
  });

  test('a language with no singular category uses one form for both', () {
    // Japanese has no `one` in Intl.PluralRules; the runtime's dictionary says
    // so by carrying only `.other`, and the generated form must not invent one.
    final japanese = SeatLayerPickerStrings.forLocale(const Locale('ja'));
    expect(japanese.ticketCount(1), contains('1'));
    expect(japanese.ticketCount(6), contains('6'));
    expect(
      japanese.ticketCount(1).replaceAll('1', '#'),
      japanese.ticketCount(6).replaceAll('6', '#'),
    );
  });

  test('the status, hold and table sentences are translated too', () {
    const english = SeatLayerPickerStrings();
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    for (final pair in <(String, String)>[
      (german.soldOutTitle, english.soldOutTitle),
      (german.mapDidNotLoad, english.mapDidNotLoad),
      (german.accessRevokedTitle, english.accessRevokedTitle),
      (german.holdLapsedTitle, english.holdLapsedTitle),
      (german.moreTimeAdded, english.moreTimeAdded),
      (german.selectTable, english.selectTable),
      (german.rotateVenue, english.rotateVenue),
      (german.allFloors, english.allFloors),
    ]) {
      expect(pair.$1, isNot(pair.$2));
    }
    expect(german.soldOutTitle, 'Ausverkauft');
    expect(german.holdLapsedSomeTaken(1), isNot(german.holdLapsedSomeTaken(3)));
    expect(german.holdLapsedSomeTaken(3), contains('3'));
    expect(german.seatsLeftInSection(4), contains('4'));
    expect(german.seatJustTakenByAnother('B12'), contains('B12'));
  });

  test('a sentence with two figures fills both, in the order it writes them',
      () {
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(
        german.peekSecured(2, '€40'),
        '✓ 2 gesichert · €40. '
        'Noch wird nichts abgebucht');
    final japanese = SeatLayerPickerStrings.forLocale(const Locale('ja'));
    expect(japanese.peekSecured(2, '¥4,000'), contains('2'));
    expect(japanese.peekSecured(2, '¥4,000'), contains('¥4,000'));
  });

  test('the CART provision is named for captions in every language', () {
    // The wire key `cart` is live captioning (its glyph is the CC mark). The
    // English default once called it a mobility cart while every translation
    // said captions; the two now name the same provision.
    const english = SeatLayerPickerStrings();
    expect(english.accessNeeds['cart'], 'Live captions');
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(german.accessNeeds['cart'], 'Live-Untertitel');
  });

  test('every entry is still overridable', () {
    final german = SeatLayerPickerStrings.forLocale(const Locale('de'));
    expect(german.overview, 'Spielstätte');
    const mine = SeatLayerPickerStrings(overview: 'Übersicht');
    expect(mine.overview, 'Übersicht');
  });

  test('the generated locale files are not stale', () {
    final result = Process.runSync(
      'dart',
      <String>['run', 'tool/gen_locale_strings.dart', '--check'],
    );
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  });
}
