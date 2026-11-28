import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The example app is a package of its own, so its rule is reached by path.
// ignore: avoid_relative_lib_imports
import '../example/lib/text_direction.dart';

void main() {
  test('the example reads right to left only where the web does', () {
    expect(rightToLeftLanguages, <String>{'ar', 'fa', 'he'});
    expect(exampleTextDirection('ar'), TextDirection.rtl);
    expect(exampleTextDirection('fa'), TextDirection.rtl);
    expect(exampleTextDirection('he'), TextDirection.rtl);
    // Kurmanji, in Latin script.
    expect(exampleTextDirection('ku'), TextDirection.ltr);
    expect(exampleTextDirection('de'), TextDirection.ltr);
  });
}
