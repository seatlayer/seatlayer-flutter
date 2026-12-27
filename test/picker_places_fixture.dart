import 'package:seatlayer/src/payloads.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// A page that takes several cart lines off at once and changes how many
/// guests a table is for.
BundleInfo placesBundle({
  bool linesTogether = true,
  bool tableQuantity = true,
  bool marksAsked = false,
  bool waitingLine = false,
}) =>
    nativeChromeBundle(
      capabilities: <String>[
        'native-chrome-contract-v1',
        'viewport-insets-v1',
        if (linesTogether) 'cart-lines-remove-v1',
        if (tableQuantity) 'table-quantity-v1',
        if (marksAsked) ...<String>['seats-together-v1', 'table-card-v1'],
        if (waitingLine) 'waiting-line-v1',
      ],
      commands: <String>[
        'picker.setThemeMode',
        'picker.setViewportInsets',
        'picker.removeCartLine',
        if (tableQuantity) 'picker.setTableQuantity',
        if (marksAsked) 'picker.setSelectionFocus',
      ],
    );

/// The two ticket types of the places here.
const List<Object?> standingTiers = <Object?>[
  <String, Object?>{'id': 'standard', 'name': 'Standard', 'price': 25.0},
  <String, Object?>{'id': 'student', 'name': 'Student', 'price': 18.0},
];

/// The ticket of place [number] of the dance floor, as the page writes it.
Map<String, Object?> standingTicket(
  int number, {
  String tierId = 'standard',
  double unitPrice = 25,
  Map<String, Object?> more = const <String, Object?>{},
}) =>
    <String, Object?>{
      'lineKey': 'ga:floor:$number',
      'label': '__sl_ga__floor__$number',
      'displayLabel': 'Dance Floor',
      'objectId': 'floor',
      'objectType': 'ga',
      'categoryKey': 'standing',
      'tierId': tierId,
      'unitPrice': unitPrice,
      'currency': 'EUR',
      'quantity': 1,
      ...more,
    };

/// The ticket of seat A-1.
const Map<String, Object?> seatTicket = <String, Object?>{
  'lineKey': 'seat:A-1:adult',
  'label': 'A-1',
  'displayLabel': 'Row A, Seat 1',
  'objectId': 'seat-a-1',
  'objectType': 'seat',
  'sectionLabel': 'Gallery',
  'rowLabel': 'A',
  'seatNumber': '1',
  'categoryKey': 'standard',
  'unitPrice': 25.0,
  'currency': 'EUR',
  'quantity': 1,
};

/// A snapshot with [items] in the cart and [seats] selected, at an order limit
/// of [maxSelection] tickets.
Map<String, Object?> placesSnapshot({
  int revision = 1,
  List<Map<String, Object?>> items = const <Map<String, Object?>>[],
  List<Map<String, Object?>> seats = const <Map<String, Object?>>[],
  int maxSelection = 10,
}) {
  final count = items.fold<int>(
    0,
    (sum, one) => sum + (one['quantity']! as int),
  );
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    cartItems: items,
    ticketCount: count,
    cartTotal: items.fold<double>(
      0,
      (sum, one) =>
          sum + (one['unitPrice']! as double) * (one['quantity']! as int),
    ),
  );
  final catalog = snapshot['catalog']! as Map<String, Object?>;
  return <String, Object?>{
    ...snapshot,
    'catalog': <String, Object?>{
      ...catalog,
      'categories': <Object?>[
        ...catalog['categories']! as List<Object?>,
        <String, Object?>{
          'key': 'standing',
          'label': 'Standing',
          'color': '#0EA5E9',
          'priceMin': 18.0,
          'priceMax': 25.0,
          'available': 600,
          'notForSale': false,
          'tiers': standingTiers,
        },
      ],
    },
    'selection': <String, Object?>{
      'seats': seats,
      'validity': <String, Object?>{
        'isValid': true,
        'count': count,
        'required': 0,
        'remaining': 0,
      },
      'maxSelection': maxSelection,
    },
  };
}
