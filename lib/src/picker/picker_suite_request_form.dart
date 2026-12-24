/// The form that asks the organizer for a suite. Not exported.
///
/// A sheet at the foot of a phone, a dialog on a tablet. It is a route of its
/// own, so the system's Back closes it and the keyboard never covers it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'picker_a11y.dart';
import 'picker_card_scroll.dart';
import 'picker_error_words.dart';
import 'picker_haptics.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_prompt_actions.dart';
import 'picker_strings.dart';
import 'picker_suite_request.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_controller.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// How wide the form is where it stands in the middle of a large window.
const double _dialogWidth = 440;

/// A window at least this wide and this high gets the dialog.
const double _dialogWindow = 600;

/// Under this much room, a phone on its side over its keyboard, the buttons
/// scroll with the fields: pinned, they would leave no field in sight.
const double _lowRoom = 300;

/// The one side padding of the form.
const double _side = 18;

/// What the buyer has typed for one suite, and what became of it.
///
/// The card keeps it, so Back and a press beside the form lose nothing.
class PickerSuiteFormState extends ChangeNotifier {
  /// The answer to each field.
  String name = '', email = '', phone = '', message = '';

  /// Whether the page is asking the organizer now.
  bool sending = false;

  /// What came of the last try; `sent` once the organizer has it.
  SeatLayerSuiteRequestAnswer answer =
      const SeatLayerSuiteRequestAnswer(sent: false);

  /// Whether the organizer has it.
  bool get sent => answer.sent;

  bool _disposed = false;

  /// Asks the organizer for the suite of [controller] with what was typed.
  Future<void> send(
    SeatLayerPickerController controller,
    SeatLayerPickerStrings strings,
  ) async {
    if (sending || sent) return;
    sending = true;
    notifyListeners();
    SeatLayerSuiteRequestAnswer heard;
    try {
      heard = await controller.sendSuiteRequest(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        message: message.trim(),
      );
    } catch (error) {
      heard = SeatLayerSuiteRequestAnswer(
        sent: false,
        messageText: pickerErrorWords(error, strings).message,
      );
    }
    if (_disposed) return;
    sending = false;
    answer = heard;
    if (heard.sent) controller.emitHaptic(PickerHapticCue.seatConfirmed);
    notifyListeners();
  }

  /// The buyer is mending the name, or the email address.
  void mend({bool name = false, bool email = false}) {
    final had = answer;
    if (!(name && had.nameText != null) && !(email && had.emailText != null)) {
      return;
    }
    answer = SeatLayerSuiteRequestAnswer(
      sent: had.sent,
      nameText: name ? null : had.nameText,
      emailText: email ? null : had.emailText,
      messageText: had.messageText,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Opens the form for [request] over the picker above [context].
///
/// Completes when it is gone, by Back, by a press beside it, or by the button
/// under "Your request is sent".
Future<void> showPickerSuiteForm(
  BuildContext context, {
  required SeatLayerPickerSuiteRequest request,
  required PickerSuiteFormState typed,
}) {
  final theme = seatLayerPickerThemeOf(context);
  final window = MediaQuery.sizeOf(context);
  final body = SeatLayerPickerScope.inherit(
    context,
    PickerSuiteForm(request: request, typed: typed),
  );
  if (window.shortestSide >= _dialogWindow) {
    return showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => Dialog(
        backgroundColor: theme.surface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.card),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _dialogWidth),
          child: Padding(
            padding: const EdgeInsets.only(top: _side),
            child: body,
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: theme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(SeatLayerRadiusTokens.card),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: SafeArea(top: false, child: body),
    ),
  );
}

/// The form itself, and "Your request is sent" in its place.
class PickerSuiteForm extends StatefulWidget {
  /// The form for [request], with what was [typed] before.
  const PickerSuiteForm({
    super.key,
    required this.request,
    required this.typed,
  });

  /// The suite that is asked for.
  final SeatLayerPickerSuiteRequest request;

  /// What the buyer has typed so far.
  final PickerSuiteFormState typed;

  @override
  State<PickerSuiteForm> createState() => _PickerSuiteFormState();
}

class _PickerSuiteFormState extends State<PickerSuiteForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.typed.name);
  late final TextEditingController _email =
      TextEditingController(text: widget.typed.email);
  late final TextEditingController _phone =
      TextEditingController(text: widget.typed.phone);
  late final TextEditingController _message =
      TextEditingController(text: widget.typed.message);
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final GlobalKey _fieldsKey = GlobalKey();
  final GlobalKey _failedKey = GlobalKey();
  bool _wasSending = false;

  @override
  void initState() {
    super.initState();
    widget.typed.addListener(_heard);
  }

  @override
  void dispose() {
    widget.typed.removeListener(_heard);
    for (final field in <TextEditingController>[
      _name,
      _email,
      _phone,
      _message,
    ]) {
      field.dispose();
    }
    _nameFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _heard() {
    if (!mounted) return;
    setState(() {});
    final answered = _wasSending && !widget.typed.sending;
    _wasSending = widget.typed.sending;
    if (!answered) return;
    final answer = widget.typed.answer;
    if (answer.sent) {
      FocusManager.instance.primaryFocus?.unfocus();
      seatLayerAnnounce(context, widget.request.form.sent);
    } else if (answer.nameText != null) {
      _nameFocus.requestFocus();
    } else if (answer.emailText != null) {
      _emailFocus.requestFocus();
    } else if (answer.messageText != null) {
      // Over the buttons, which may have scrolled out of sight on low room.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final failed = _failedKey.currentContext;
        if (failed != null) unawaited(Scrollable.ensureVisible(failed));
      });
    }
  }

  void _send() {
    unawaited(
      widget.typed.send(
        SeatLayerPickerScope.controllerOf(context),
        SeatLayerPickerScope.stringsOf(context),
      ),
    );
  }

  /// The suite is asked for no longer, on a page that was loaded again for
  /// example: a form without it can send nothing.
  void _leaveWithout() {
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route != null && route.isActive) route.navigator?.removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = SeatLayerPickerScope.controllerOf(context);
    final request = widget.request;
    if (controller.suiteRequest?.id != request.id) _leaveWithout();
    final typed = widget.typed;
    final form = request.form;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: form.title,
      child: AnimatedSize(
        duration: SeatLayerPickerMotion.of(
          context,
          SeatLayerPickerMotion.enter,
        ),
        curve: SeatLayerPickerMotion.easeEnter,
        alignment: Alignment.topCenter,
        child: typed.sent
            ? _Sent(request: request)
            : AutofillGroup(child: _fields(context, typed, form)),
      ),
    );
  }

  Widget _fields(
    BuildContext context,
    PickerSuiteFormState typed,
    SeatLayerSuiteRequestForm form,
  ) {
    final theme = seatLayerPickerThemeOf(context);
    final failed = typed.answer.messageText;
    // Keyed: the keyboard changes the room under it, and the field that is
    // typed in has to stay the same one.
    final fields = Padding(
      key: _fieldsKey,
      padding: const EdgeInsets.fromLTRB(_side, 0, _side, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(form.title, style: _titleStyle(context, theme)),
          ),
          if (form.about.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(form.about, style: _aboutStyle(theme)),
            ),
          _Field(
            label: form.name,
            controller: _name,
            focusNode: _nameFocus,
            // A reader starts at the title; everyone else came to type.
            autofocus: typed.name.isEmpty &&
                !MediaQuery.accessibleNavigationOf(context),
            limit: form.nameLimit,
            error: typed.answer.nameText,
            readOnly: typed.sending,
            keyboard: TextInputType.name,
            capitals: TextCapitalization.words,
            hints: const <String>[AutofillHints.name],
            onChanged: (text) {
              typed
                ..name = text
                ..mend(name: true);
            },
          ),
          _Field(
            label: form.email,
            controller: _email,
            focusNode: _emailFocus,
            limit: form.emailLimit,
            error: typed.answer.emailText,
            readOnly: typed.sending,
            keyboard: TextInputType.emailAddress,
            hints: const <String>[AutofillHints.email],
            onChanged: (text) {
              typed
                ..email = text
                ..mend(email: true);
            },
          ),
          _Field(
            label: form.phone,
            controller: _phone,
            limit: form.phoneLimit,
            readOnly: typed.sending,
            keyboard: TextInputType.phone,
            hints: const <String>[AutofillHints.telephoneNumber],
            onChanged: (text) => typed.phone = text,
          ),
          _Field(
            label: form.message,
            controller: _message,
            limit: form.messageLimit,
            readOnly: typed.sending,
            keyboard: TextInputType.multiline,
            capitals: TextCapitalization.sentences,
            lines: 2,
            onChanged: (text) => typed.message = text,
          ),
        ],
      ),
    );
    final answers = Padding(
      padding: const EdgeInsets.fromLTRB(_side, 0, _side, _side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (failed != null)
            Padding(
              key: _failedKey,
              padding: const EdgeInsets.only(top: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(failed, style: _badStyle(context, theme)),
              ),
            ),
          PickerPromptActions(
            dismissLabel: form.back,
            confirmLabel: form.send,
            busy: typed.sending,
            onDismiss: () => Navigator.of(context).pop(),
            onConfirm: _send,
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxHeight < _lowRoom
          ? SingleChildScrollView(
              child: Column(children: <Widget>[fields, answers]),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: PickerCardScroll(
                    ground: theme.surface,
                    onOverflow: (_) {},
                    child: fields,
                  ),
                ),
                answers,
              ],
            ),
    );
  }
}

TextStyle _titleStyle(
  BuildContext context,
  SeatLayerResolvedPickerTheme theme,
) =>
    TextStyle(
      color: theme.text,
      fontSize: 18,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
      fontFamily: theme.fontFamily,
    );

TextStyle _aboutStyle(SeatLayerResolvedPickerTheme theme) => TextStyle(
      color: theme.mutedText,
      fontSize: 13,
      height: 1.45,
      letterSpacing: 0,
      fontFamily: theme.fontFamily,
    );

TextStyle _badStyle(
  BuildContext context,
  SeatLayerResolvedPickerTheme theme,
) =>
    TextStyle(
      color: theme.error,
      fontSize: 13,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
      fontFamily: theme.fontFamily,
    );

/// One field: its name over it, and what is wrong with it under it.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.limit,
    required this.keyboard,
    required this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
    this.error,
    this.capitals = TextCapitalization.none,
    this.hints,
    this.lines = 1,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool readOnly;
  final int limit;
  final String? error;
  final TextInputType keyboard;
  final TextCapitalization capitals;
  final Iterable<String>? hints;

  /// How many lines it shows; more than one takes line breaks.
  final int lines;

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    final wrong = error;
    final words = keyboard == TextInputType.name || lines > 1;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(SeatLayerRadiusTokens.control),
          borderSide: BorderSide(color: color, width: width),
        );
    final resting = wrong == null
        ? border(pickerAlpha(theme.mutedText, .6))
        : border(theme.error);
    // One node for a reader: the field, its name and what is wrong with it.
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              label,
              style: _aboutStyle(theme).copyWith(
                height: 1.3,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              readOnly: readOnly,
              keyboardType: keyboard,
              keyboardAppearance: theme.brightness,
              textCapitalization: capitals,
              textInputAction:
                  lines > 1 ? TextInputAction.newline : TextInputAction.next,
              autocorrect: lines > 1,
              enableSuggestions: words,
              autofillHints: hints,
              minLines: lines > 1 ? lines : null,
              maxLines: lines > 1 ? lines + 3 : 1,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(limit),
              ],
              cursorColor: theme.accent,
              // 16 points: a phone's browser and a phone's eye agree on it.
              style: TextStyle(
                color: theme.text,
                fontSize: 16,
                height: 1.35,
                letterSpacing: 0,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w500),
                fontFamily: theme.fontFamily,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Color.alphaBlend(
                  pickerAlpha(theme.background, .55),
                  theme.surface,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
                border: resting,
                enabledBorder: resting,
                focusedBorder:
                    border(wrong == null ? theme.accent : theme.error, 2),
              ),
              onChanged: onChanged,
            ),
            if (wrong != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(wrong, style: _badStyle(context, theme)),
              ),
          ],
        ),
      ),
    );
  }
}

/// In the form's place once the organizer has it: who answers, and how.
class _Sent extends StatelessWidget {
  const _Sent({required this.request});

  final SeatLayerPickerSuiteRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = seatLayerPickerThemeOf(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(_side, 6, _side, _side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: pickerAlpha(theme.accent, .14),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 52,
                child: Icon(
                  Icons.check_rounded,
                  size: 28,
                  color: seatLayerAccentTextFor(
                    theme.accent,
                    theme.background,
                    theme.surface,
                    theme.text,
                    floor: 3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              request.name,
              textAlign: TextAlign.center,
              style: _titleStyle(context, theme),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            request.form.sent,
            textAlign: TextAlign.center,
            style: _aboutStyle(theme).copyWith(fontSize: 14),
          ),
          const SizedBox(height: _side),
          FilledButton(
            autofocus: true,
            style: FilledButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: theme.onAccent,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              request.form.done,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
