/// A whole suite that shows no price: the buyer asks the organizer for it.
///
/// The page writes every word of its card and its form in the buyer's
/// language, checks what was typed and sends it. The picker prints and asks.
library;

import 'package:flutter/foundation.dart' show immutable, listEquals;

import '../json.dart';
import 'picker_suites.dart';

/// Advertised by a page that hands the picker a suite buyers ask for.
const String seatLayerSuiteRequestCapability = 'suite-ask-v1';

/// The suite the buyer has pressed, which the organizer sells on request.
///
/// It is in no cart and in no selection; the map keeps it lit until
/// `dismissSuiteRequest`. All words are ready to print.
@immutable
class SeatLayerPickerSuiteRequest {
  /// Creates a request. The page's own arrives as
  /// `SeatLayerPickerController.suiteRequest`.
  const SeatLayerPickerSuiteRequest({
    required this.id,
    required this.name,
    required this.seatId,
    required this.form,
    this.guests = 0,
    this.guestsText = '',
    this.kindText = '',
    this.placeText,
    this.includedText,
    this.priceText = '',
    this.askText = '',
    this.categoryKey,
    this.seatIds = const <String>[],
  });

  /// What the page calls the suite.
  final String id;

  /// "Suite 4".
  final String name;

  /// How many guests it is for.
  final int guests;

  /// "12 guests".
  final String guestsText;

  /// What it is, in the place of a ticket type: "Whole suite".
  final String kindText;

  /// Where its seats are, "Rows A–B, seats 1–6"; null on a plan without rows.
  final String? placeText;

  /// What comes with it, "Private bar and parking"; null when the organizer
  /// wrote nothing.
  final String? includedText;

  /// In the place of a price: "Price on request".
  final String priceText;

  /// The card's button: "Ask for this suite".
  final String askText;

  /// Its category in the catalog, whose colour the card shows.
  final String? categoryKey;

  /// The seat that was pressed: the 3D view and the view from here are its.
  final String seatId;

  /// The page's ids of all its seats.
  final List<String> seatIds;

  /// The words of the form that asks for it.
  final SeatLayerSuiteRequestForm form;

  /// What a cart suite says of itself, for the parts both cards share.
  SeatLayerPickerSuite get suite => SeatLayerPickerSuite(
        id: id,
        name: name,
        guests: guests,
        guestsText: guestsText,
        kindText: kindText,
        placeText: placeText,
        includedText: includedText,
        seatIds: seatIds,
      );

  /// Decodes the payload of `evt suite.ask`; null without what a card needs.
  static SeatLayerPickerSuiteRequest? fromJson(Object? payload) {
    final value = jGet(payload, 'suite');
    String words(String key) => jStr(jGet(value, key))?.trim() ?? '';
    String? line(String key) => words(key).isEmpty ? null : words(key);

    final form = SeatLayerSuiteRequestForm.fromJson(jGet(value, 'form'));
    final id = line('id');
    final name = line('name');
    final seatId = line('seatId');
    if (id == null || name == null || seatId == null || form == null) {
      return null;
    }
    return SeatLayerPickerSuiteRequest(
      id: id,
      name: name,
      seatId: seatId,
      form: form,
      guests: jInt(jGet(value, 'guests')) ?? 0,
      guestsText: words('guestsText'),
      kindText: words('kindText'),
      placeText: line('placeText'),
      includedText: line('includedText'),
      priceText: words('priceText'),
      askText: words('askText'),
      categoryKey: line('categoryKey'),
      seatIds: <String>[
        for (final seat in jList(jGet(value, 'seatIds')) ?? const <Object?>[])
          if (jStr(seat) case final id?) id,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerPickerSuiteRequest &&
      other.id == id &&
      other.name == name &&
      other.guests == guests &&
      other.guestsText == guestsText &&
      other.kindText == kindText &&
      other.placeText == placeText &&
      other.includedText == includedText &&
      other.priceText == priceText &&
      other.askText == askText &&
      other.categoryKey == categoryKey &&
      other.seatId == seatId &&
      listEquals(other.seatIds, seatIds) &&
      other.form == form;

  @override
  int get hashCode => Object.hash(id, name, seatId, guestsText, form);

  @override
  String toString() => 'SeatLayerPickerSuiteRequest($name, $priceText)';
}

/// The words of the form that asks for a suite, and the longest answers.
@immutable
class SeatLayerSuiteRequestForm {
  /// Creates a form's words.
  const SeatLayerSuiteRequestForm({
    required this.title,
    required this.send,
    this.about = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.message = '',
    this.back = '',
    this.sent = '',
    this.done = '',
    this.nameLimit = 120,
    this.emailLimit = 254,
    this.phoneLimit = 40,
    this.messageLimit = 1000,
  });

  /// "Ask for Suite 4".
  final String title;

  /// Under the title: the guests, and the level on a plan with more than one.
  final String about;

  /// The name of each field.
  final String name, email, phone, message;

  /// The button that brings the card again.
  final String back;

  /// The button that sends the form.
  final String send;

  /// What stands in its place once the organizer has it.
  final String sent;

  /// The button under [sent].
  final String done;

  /// How many characters a field takes.
  final int nameLimit, emailLimit, phoneLimit, messageLimit;

  /// Decodes `suite.form`; null without its title and its button.
  static SeatLayerSuiteRequestForm? fromJson(Object? value) {
    String words(String key) => jStr(jGet(value, key))?.trim() ?? '';
    int limit(String key, int most) {
      final said = jInt(jGet(jGet(value, 'limits'), key));
      return said != null && said > 0 ? said : most;
    }

    if (words('title').isEmpty || words('send').isEmpty) return null;
    return SeatLayerSuiteRequestForm(
      title: words('title'),
      about: words('about'),
      name: words('name'),
      email: words('email'),
      phone: words('phone'),
      message: words('message'),
      back: words('back'),
      send: words('send'),
      sent: words('sent'),
      done: words('done'),
      nameLimit: limit('name', 120),
      emailLimit: limit('email', 254),
      phoneLimit: limit('phone', 40),
      messageLimit: limit('message', 1000),
    );
  }

  List<Object> get _all => <Object>[
        title, about, name, email, phone, message, back, send, sent, done, //
        nameLimit, emailLimit, phoneLimit, messageLimit,
      ];

  @override
  bool operator ==(Object other) =>
      other is SeatLayerSuiteRequestForm && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);
}

/// What became of a request that was sent.
@immutable
class SeatLayerSuiteRequestAnswer {
  /// Creates an answer.
  const SeatLayerSuiteRequestAnswer({
    required this.sent,
    this.nameText,
    this.emailText,
    this.messageText,
  });

  /// Whether the organizer has it.
  final bool sent;

  /// What is wrong with the name; null when nothing is.
  final String? nameText;

  /// What is wrong with the email address; null when nothing is.
  final String? emailText;

  /// Why the request as a whole was refused; null when it was not.
  final String? messageText;

  /// Decodes the answer to `picker.requestSuite`.
  factory SeatLayerSuiteRequestAnswer.fromJson(Object? value) {
    String? line(Object? raw) {
      final text = jStr(raw)?.trim() ?? '';
      return text.isEmpty ? null : text;
    }

    final fields = jGet(value, 'fields');
    return SeatLayerSuiteRequestAnswer(
      sent: jBool(jGet(value, 'sent')) ?? false,
      nameText: line(jGet(fields, 'name')),
      emailText: line(jGet(fields, 'email')),
      messageText: line(jGet(value, 'messageText')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerSuiteRequestAnswer &&
      other.sent == sent &&
      other.nameText == nameText &&
      other.emailText == emailText &&
      other.messageText == messageText;

  @override
  int get hashCode => Object.hash(sent, nameText, emailText, messageText);
}
