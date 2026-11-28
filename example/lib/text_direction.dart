import 'package:flutter/widgets.dart';

/// The languages the example lays out right to left: the web's set. The
/// picker's Kurdish is Kurmanji in Latin script, which reads left to right.
const Set<String> rightToLeftLanguages = <String>{'ar', 'fa', 'he'};

/// The direction the example lays out a language in.
TextDirection exampleTextDirection(String languageCode) =>
    rightToLeftLanguages.contains(languageCode)
    ? TextDirection.rtl
    : TextDirection.ltr;
