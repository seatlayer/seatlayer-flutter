# SeatLayer SDK for Flutter: seat map and seat picker for iOS and Android

[![CI](https://github.com/seatlayer/seatlayer-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/seatlayer/seatlayer-flutter/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/seatlayer.svg)](https://pub.dev/packages/seatlayer)
[![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.27-02569B.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%E2%89%A53.6-0175C2.svg)](https://dart.dev/)
[![License: MIT](https://img.shields.io/badge/license-MIT-111827.svg)](LICENSE)

The official SeatLayer Flutter seat map SDK adds an interactive seating chart
and seat picker to Flutter ticketing apps on iOS and Android. Use Dart APIs and customizable
Flutter widgets for live availability, best-available seats, and temporary
holds, then confirm bookings on your trusted backend. SeatLayer is seating chart
and reserved-seat ticketing software built for venues up to stadium scale.

![The seat map picker of the Flutter SDK: the whole venue, a section, a seat's card with the view from it and its ticket types, both seats in the cart, the list of sections, and the venue in 3D](https://raw.githubusercontent.com/seatlayer/seatlayer-flutter/main/doc/media/picker-flow.gif)

## What SeatLayer is

SeatLayer is reserved-seat ticketing and seating software: organizers sell with hosted checkout,
a box office, door check-in and season tickets, and platforms add the same seat maps, with 3D
seat views, through the SeatLayer SDK and API. One chart drives the 2D map, the 3D venue and the
view from each seat (3D for venues up to 60,000 seats; the 2D map benchmarked at 200,000 seats).

[Website](https://seatlayer.io/) · [For developers](https://seatlayer.io/developers/) ·
[Season tickets](https://seatlayer.io/season-tickets/) · [Pricing](https://seatlayer.io/pricing/) ·
[Live demo](https://seatlayer.io/demo/)

Season tickets and runs open with `showSeatLayerSeasonPicker` and `showSeatLayerRunPicker`.

## Try it

- [Buyer seat-map demo](https://app.seatlayer.io/demo/play/grand-theatre) in your browser, no account needed · [All live demos](https://seatlayer.io/demo/)
- [Quickstart](https://docs.seatlayer.io/start/quickstart/): your first event and keys
- [Flutter seat-map documentation](https://docs.seatlayer.io/buyer-sdk/flutter/) · [Customize the Flutter seat picker](https://docs.seatlayer.io/buyer-sdk/flutter/customise/) · [Holds and checkout](https://docs.seatlayer.io/buyer-sdk/holds-and-checkout/) · [SDK catalog](https://docs.seatlayer.io/sdk-catalog.json)
- [SeatLayer Flutter package on pub.dev](https://pub.dev/packages/seatlayer) · [SeatLayer SDK and API overview](https://seatlayer.io/developers/)
- [Pricing](https://seatlayer.io/pricing/): test mode is free; live, the first 100 sold seats each month are free, then 10¢ down to 5¢ per sold seat, with no subscription, and purchased credits never expire.

Two-step shape: the buyer picks and holds seats in the client with your public key, then your server confirms the booking with your secret key while your platform keeps checkout and its own payment provider.

More from SeatLayer:
[SeatLayer iOS seat map SDK](https://github.com/seatlayer/seatlayer-ios) ·
[SeatLayer Android seat map SDK](https://github.com/seatlayer/seatlayer-android) ·
[SeatLayer React Native SDK](https://github.com/seatlayer/seatlayer-react-native) ·
[SeatLayer AI Toolkit](https://github.com/seatlayer/seatlayer-ai-toolkit)

## Quick start

```bash
flutter pub add seatlayer
```

> **Latest release:** see the version on [pub.dev](https://pub.dev/packages/seatlayer).
> Pin it in `pubspec.yaml` and test your event, checkout hand-off and target
> devices before release.

```dart
import 'package:seatlayer/seatlayer.dart';

SeatLayerPicker(
  configuration: SeatLayerConfiguration(
    event: 'ev_your_event',
    publicKey: 'pk_test_your_key',
  ),
  themeMode: SeatLayerThemeMode.auto,
  onCheckout: (handoff) => bookOnYourBackend(handoff.holdId),
  onClose: () => Navigator.of(context).pop(),
)
```

That is the whole flow: live inventory, price and accessibility filters, section
and floor navigation, one card for seats, tables and standing tickets, Best Available,
the cart, a hold with its countdown, real venue 3D, the seat-view panorama and
the checkout handoff. It fills the bounded space its parent gives it, so do not
nest it in a gesture-driven `ListView` or `SingleChildScrollView`.

On Android, let the app see the network state, beside `INTERNET` in
`android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

Without it the map's web view never learns that the phone went offline, so the
picker says "Updating…" where it should say "You’re offline".

`SeatLayerPickerPage(configuration:, onCheckout:)` is the same widget as a route
you push; `showSeatLayerPicker(context, configuration:, presentation:)` is it as
a modal returning the handoff, or `null` if the buyer closes it. `adaptive` is
edge-to-edge on a phone, however it is held, and a constrained dialog on a
tablet (shortest side 600 or more) at 700 logical pixels or wider;
`.fullScreen` / `.dialog` force one. Both intercept close and system back and
release a picker-owned hold before the route leaves. A hold already handed to
you is never released.

**Map version.** Each SDK release uses one matching SeatLayer map version,
exported as `seatLayerHostedWebVersion`, so an app on a given `seatlayer`
version always shows the same map.

Register the SDK's renderer origin, `https://cdn.seatlayer.io` (exported as
`seatLayerMobileOrigin`), on the publishable key you use. For private,
login-gated, presale, partner or channel inventory, drop `publicKey` and mint a
short-lived, origin-bound buyer session from your own backend instead:

```dart
SeatLayerConfiguration(
  event: 'ev_private',
  buyerAccessTokenProvider: (request) =>
      buyerBackend.mintSeatLayerAccess(request.reason),
)
```

Never ship a SeatLayer secret in the app binary.

**Prepare the picker in advance (optional).** Call `SeatLayerPicker.prewarm()`
when the event screen appears. With the `configuration` you will open, the event's
map comes in advance too, for an event with a public key and with a page that names
`page-prepare-v1`. It is safe to call on every build; an unused one is released after
a few minutes or on memory pressure, and `SeatLayerPicker.cancelPrewarm()` releases
it early.

```dart
@override
void initState() {
  super.initState();
  SeatLayerPicker.prewarm(configuration: configuration);
}
```

**Stay current when the buyer comes back.** A picker that has been in the
background learns nothing while it is there, so a buyer returning from a
payment sheet or a phone call can otherwise tap a seat somebody else already
bought. The picker re-reads live availability whenever it comes back to the
front, and reconciles the buyer's hold against the server rather than against
the in-app countdown, which may never have fired at all. Seats the buyer had
selected and lost reach `onSelectedObjectUnavailable`; a hold that lapsed is
stated once in the cart sheet, and `Select them again` re-selects the seats that
are still free and holds them, so the buyer is back where they were rather than
one step short of it. A seat sold in the moment between the two is reported like
any other failed hold, and the seats are left selected and unheld rather than
claimed.

Add `SeatLayerPicker.routeObserver` so the same thing happens when your own
checkout screen pops back; that path never backgrounds the application, so
nothing else can notice it:

```dart
MaterialApp(
  navigatorObservers: <NavigatorObserver>[SeatLayerPicker.routeObserver],
  home: const MyHome(),
)
```

It is optional: without it the lifecycle trigger still works and nothing
complains. `SeatLayerPickerOptions(refreshOnResume: false)` turns both triggers
off, and `announceHoldLapse: false` keeps the refresh but leaves the lapse
message to you; `onHoldExpired` fires either way. Call
`controller.refreshAvailability()` yourself from a composed layout. Details:
[lifecycle and recovery](https://docs.seatlayer.io/buyer-sdk/flutter/lifecycle-and-recovery/#control-automatic-behavior).

## Sell a Season or a run

A **Season** is a package of dates sold as the same seat for every date. A
**run** is a few performances sold to one buyer as one hold.

<img src="https://raw.githubusercontent.com/seatlayer/seatlayer-flutter/main/doc/media/season-picker.png" width="260" alt="Season picker in a Flutter app: the package, its prices and dates, and the Choose seats button">

```dart
final handoff = await showSeatLayerSeasonPicker(
  context,
  configuration: SeatLayerSeasonConfiguration(
    season: 'sea_your_season',
    publicKey: 'pk_test_your_key',
  ),
  onContinue: (handoff) => bookOnYourBackend(handoff.operationId),
);
```

```dart
final handoff = await showSeatLayerRunPicker(
  context,
  configuration: SeatLayerRunConfiguration(run: 'pg_your_run'),
  onContinue: (handoff) => bookOnYourBackend(handoff.operationId),
);
```

- `onContinue` runs before the screen closes; throw there to keep the buyer on
  their seats. Your server books the hold by `operationId`, at your prices. A
  run's handoff carries no prices.
- Closing a Season with seats held asks the buyer to release or keep them.
  Closing a run releases the seats that were not handed off.
- `initialOperationId` (and a run's `initialHoldId`) opens a hold again only
  for the buyer who placed it, so pass that buyer's `buyerAccessToken` or
  `buyerAccessTokenProvider` with it. A buyer without a token is new to every
  page: once the app or the page has ended, their hold cannot be opened again.
- For a Season, the hold belongs to the buyer access session that placed it.
  To open it again, give the page that same session's token while it is
  still valid: a new session made for the same buyer does not see the hold.
  The Season then opens with nothing held, and the controller's `onError`
  gets a `SeatLayerError` with code `season_operation_not_found`.
- In these two the header is a Flutter widget; the packages, map and cart are
  SeatLayer's page, shown inside your app.

More: [open a Season or a run](https://docs.seatlayer.io/buyer-sdk/flutter/#open-a-season-or-a-run).

## Show your own staff the live map

`SeatLayerStaffMap` is the map for the people who sell at the counter: every
seat with its state, sold and held ones too, and what they tap comes to your
app. It holds nothing, sells nothing and names no buyer. Your backend sells, and
decides what the person at the counter may sell.

```dart
final map = SeatLayerStaffMapController();

map.onSelection.listen((seats) => cart.setSeats([for (final s in seats) s.label]));
map.onAreaTapped.listen((area) => askHowMany(area.label));

SeatLayerStaffMap(
  controller: map,
  configuration: SeatLayerStaffMapConfiguration(
    event: 'ev_your_event',
    manageAccessProvider: () => yourBackend.mintStaffMapGrant('ev_your_event'),
  ),
)
```

- Your backend mints the grant (`mse_…`) for one event with
  [a manage session](https://docs.seatlayer.io/platform/embedded-control-room/), the `event:view`
  capability and `https://cdn.seatlayer.io` (`seatLayerMobileOrigin`) as
  `allowedOrigin`. It stays in memory, and the map asks for the next one before
  it ends. Never put a secret key in the app.
- `setSelection` makes the map follow your cart, `setMarkedObjects` puts a ring
  around the seats a buyer has now, `setUnavailableObjects` shows the seats you
  keep back, and `setCategoryFilter`, `setCategoryPrices`, `focusSection`,
  `showObjects`, `setThemeMode` and `setMapInsets` do what they say.
- `onStaffConnection` says whether the map is live. After `hasEnded` it shows its
  last state only: open it again with a new grant.

## Works as a native picker

**In the event picker, every piece of chrome is a Flutter widget.** The header,
price rail, level button, seat confirm card, cart sheet, checkout button and the captions over the 3D scene and the seat-view
panorama are all Dart: drawn in your palette, laid out by Flutter, replaceable
one at a time. The seat map itself (seats, labels, sections, the 3D scene and
the view from a seat) is the SeatLayer map from the web, shown inside your app.
It leaves the tooltip, test badge and buttons to your Flutter widgets, so
nothing is drawn twice.

Three ways in, and they are a ladder: each level keeps what the one below gave
you. Level 2 is not an escape hatch and level 3 is not a rewrite: the drop-in is
built from exactly the widgets level 3 hands you.

| | You want | You write | You keep |
| --- | --- | --- | --- |
| **1** | The whole buyer flow, now | `SeatLayerPicker(…)` | Everything below |
| **2** | It, in your brand and your words | A theme, a style slot, an option, a builder | The layout, the flow, the holds |
| **3** | Your own screen | `SeatLayerPickerScope` + the widgets | Inventory, holds, snapshots, checkout |

```mermaid
flowchart TD
  A["SeatLayerConfiguration<br/>event + publishable key"] --> B{"How much<br/>do you own?"}
  B -->|"Nothing"| C["SeatLayerPicker"]
  B -->|"The look"| D["theme · style slots<br/>options · builders"]
  B -->|"The screen"| E["SeatLayerPickerScope<br/>+ the widgets"]
  C --> F["onCheckout(handoff)"]
  D --> F
  E --> F
  F --> G["Your backend inspects<br/>and books the hold"]
```

## Customise the picker

Four levels, cheapest first. None of them rebuilds the layout or the flow.

**Colours and type: a theme.** One line adopts an app palette whole. Before,
the SeatLayer palette; after, yours, on the chrome and the drawn map together:

```dart
theme: SeatLayerPickerThemeData.fromColorScheme(Theme.of(context).colorScheme),
```

**One control's shape: a style slot.** Every surface the picker draws has a
slot on the theme, so one control changes without replacing the widget:

```dart
// before: the picker's 8-pt button radius everywhere.
// after: only the checkout action is a pill; every other button is untouched.
theme: SeatLayerPickerThemeData.light(
  styles: SeatLayerPickerStyles(
    continueButtonStyle: FilledButton.styleFrom(shape: const StadiumBorder()),
  ),
)
```

Slots: `primaryButtonStyle`, `secondaryButtonStyle`, `continueButtonStyle`,
`iconButtonStyle`, `chipShape`, `legendChipStyle`, `floorStripStyle`,
`seatViewChromeStyle`, `dockBarStyle`, `confirmCardStyle`, `sheetStyle`,
`headerStyle`, `pillStyle`. Button slots take a Material `ButtonStyle`; surface
slots take a `SeatLayerSurfaceStyle` (colour, shape, elevation, padding, type).
Every widget owning a slot also takes `style:`, which wins for that one instance,
for example `SeatLayerCartSheet(style: SeatLayerSurfaceStyle(shape: …))`.

**Sizes, visibility and words: layout, chrome switches, strings.** The spec's
numbers are defaults, not constants, and every buyer-facing string is an
override:

```dart
// before: the default phone metrics and English defaults.
// after: a shorter cart sheet, floor chips over a phone's map, French wording.
theme: const SeatLayerPickerThemeData.light(
  layout: SeatLayerPickerLayout(sheetMaxHeightFraction: .5),
),
options: SeatLayerPickerOptions(
  chrome: const SeatLayerPickerChromeOptions(showFloorStrip: true),
  strings: SeatLayerPickerStrings(holdAndCheckout: 'Réserver et payer'),
),
```

Or take the forty-three translations SeatLayer already ships, from the same
reviewed dictionaries the drawn map uses:
`strings: SeatLayerPickerStrings.forLocale(Localizations.localeOf(context))`.
It resolves by language, and by script for Chinese; an untranslated locale (and
any entry with no runtime wording yet) keeps its English default, and the
result is an ordinary `SeatLayerPickerStrings` you can still override on top of.

**The seat card** opens with the view from the seat, names it, and offers the
free seats beside it with one count, so three seats together are one press on
"Add 3 seats". Say what it shows, and add a line of your own:

```dart
options: SeatLayerPickerOptions(
  seatCard: SeatLayerSeatCardOptions(
    showSeatsTogether: true, // needs a page that names seats-together-v1
    text: (seat, mode) => seat.sectionLabel == 'Floor'
        ? ['Standing room in front of you']
        : null,
  ),
),
```

**Your own prices.** Show the prices your backend charges on the price rail, the
seat card and the cart, by category and by single seat:

```dart
options: const SeatLayerPickerOptions(
  pricing: SeatLayerPickerPricing(
    categories: {
      'stalls': SeatLayerCategoryPricing(base: 45, tiers: {'child': 20}),
    },
    objects: {
      'A-12': SeatLayerSeatPricing(60),
      'A-13': SeatLayerSeatPricing.tiers({'adult': 60, 'child': 30}),
    },
  ),
),
```

A seat's own price wins over its category's. These prices are for display:
charge from your server.

**3D.** `SeatLayerPickerOptions(max3DSeats:)`: 3D opens for venues up to 60,000
seats; on a touch screen the default is 30,000 unless you set this option.
`enable3DCrowd: false` hides the crowd in standing areas, and
`touchNavigation3D: SeatLayer3DTouchNavigation.classic` keeps the 0.12 gestures.
A chart whose author chose "Opens in 3D" in the Designer opens in 3D. Set
`initialBuyerView: SeatLayerInitialBuyerView.map` or `.venue3D` to decide it in
the app. `open3DFromSeats: 500` opens a chart left on Automatic in 3D from 500
seats on; it needs a page that names `first-view-by-size-v1`. Where 3D cannot be
shown the map stays. Over the 3D venue the level
button lists the levels and the zones to go to, and the accessibility and price
filters work as on the map. While the buyer looks at the map the page makes 3D
ready, so that it opens at once; `prepare3D: false` waits for the press and saves
a download of about 330 kB for buyers who never open it. `leaveSlow3D: true`
takes a picker that opened in 3D back to the map, with a message, on a device that
draws 3D too slowly; it needs a page that names `leave-slow-3d-v1`.

**Choose from a list.** With a map page that names `seat-list-v1` the Map | 3D
control has a third part, List: the sections, the rows of the one that is open,
and a button for every free seat. `setBuyerView(SeatLayerBuyerView.list)` opens it
from a button of your own, and `initialBuyerView: SeatLayerInitialBuyerView.list`
opens the picker in it, with a page that names `first-view-list-v1`.
`enableList: false` takes the list out, for a picker with only the map and 3D.

**Telemetry.** `SeatLayerConfiguration(telemetry: false)` stops the map page
sending SeatLayer its load and error reports, and which parts of the hall were
looked at.

**Only some seats.** `SeatLayerConfiguration(selectableObjects: ['A-1', 'A-2'])`
lets this buyer choose those seats and no others, a guest's own for example.
`unselectableAsUnavailable: true` shows the others as unavailable, with a map page
that names `unselectable-unavailable-v1`.

**Levels.** `SelectedSeat.levelName` names a seat's level on a chart with two or
more levels.

**One whole part: a builder slot.** The builder receives the live state, the
controller and the widget the drop-in would have rendered:

```dart
// before: the picker's own cart sheet. after: yours, the rest untouched.
builders: SeatLayerPickerBuilders(
  cartSheet: (context, part) =>
      MyOwnSheet(state: part.state, fallback: part.defaultChild),
),
```

Return `part.defaultChild` inside your own widget to wrap a part, leave it out to
replace it, and return an empty widget to remove it.

| Slot | Phone | Wide | The part |
| --- | --- | --- | --- |
| `header` | yes | yes | The bar at the top, with the hold's clock and the way out |
| `holdCountdown` | yes | yes | The hold's clock in the ready-made header |
| `legend` or `priceRail` | yes | yes | The prices: chips over a phone's map, a list beside a wide one |
| `map` | yes | yes | The map itself |
| `mapControls` | yes | yes | The buttons on the map |
| `accessibilityFilters` | yes | yes | The accessibility button |
| `floorSelector` | yes | in 3D | The level button. With `showFloorStrip: false` the wide layout has it on the flat map too |
| `floorStrip` | yes | yes | The strip of levels. Your own is drawn on a phone too |
| `sectionNavigator` | no | yes | The list of sections |
| `dockBar` | yes | no | The bar of the section the buyer is in, with `showDockBar: true` |
| `venue3D`, `seatViewChrome` | yes | yes | The controls over the 3D venue and over the view from a seat |
| `confirmCard` | yes | no | The card that asks about a seat |
| `seatConfirmation` | without `confirmCard` | yes | The same beside the seat |
| `generalAdmissionPrompt`, `suiteRequest` | yes | yes | How many standing tickets, and a suite sold on request |
| `tablePrompt` | yes | yes | How many guests at a table. The ready-made seat card asks it itself; this is for a card of your own, which ends with `setTableQuantity` |
| `cartSheet` | yes | no | The whole cart, with the five parts below in it |
| `selectionTray` | yes | yes | The tickets in the cart |
| `bestAvailable` | yes | yes | The best-seats form |
| `checkoutBar` | yes | yes | The checkout button; in the wide layout with the total |
| `holdLapse` | yes | yes | A hold ran out. `reselectLapsedSeats()` takes the seats back |
| `actionError` | yes | yes | What a refused action says |
| `toast` | yes | yes | The short messages. Wrap or remove them: the text is not handed over |
| `loading`, `error`, `empty` | yes | yes | The map loads, did not load, or has nothing left. `retry()` loads it again |
| `accessPanel` | yes | yes | Why the map is closed to this buyer. `refreshAccess()` asks again |
| `bookedOverlay` | yes | yes | The thank-you after a sale. `dismissBookedOverlay()` gives the map back |

The test badge has no builder slot: its colours and type follow your theme, but
it cannot be returned as an empty widget. Organizer ticket categories are never
rebranded, because they mean a price.

## Build your own layout

Place a `SeatLayerPickerScope` and arrange the widgets yourself. Each reads its
own state from the scope, so nothing needs the drop-in layout:

```dart
SeatLayerPickerScope(
  configuration: configuration,
  themeMode: SeatLayerThemeMode.auto,
  child: Column(children: [
    SeatLayerPickerHeader(compact: true, onClose: close),
    const Expanded(child: Stack(children: [
      Positioned.fill(child: SeatLayerChart()),
      Positioned(top: 8, left: 0, child: SeatLayerPriceLegend(compact: true)),
      Positioned(top: 40, left: 0, right: 0, child: SeatLayerFloorStrip()),
      Positioned.fill(child: SeatLayerPickerMapControls(compact: true)),
      Positioned(left: 0, right: 0, bottom: 0, child: SeatLayerDockBar()),
      Positioned.fill(child: SeatLayerVenue3D(showSceneControls: false)),
      Positioned.fill(child: SeatLayerSeatViewChrome()),
    ])),
    SeatLayerCartSheet(expanded: expanded, onCheckout: book,
        onExpandedChanged: (v) => setState(() => expanded = v)),
  ]),
)
```

**Every action is a callback.** All optional; a picker with none is still a
complete buyer flow:

```dart
callbacks: SeatLayerPickerCallbacks(
  onReady: (info) => debugPrint('ready in ${info.timeToReadyMs} ms'),
  onSelectionChanged: (seats) => setState(() => _seats = seats),
  onSectionFocused: (id) => analytics.log('section', id),
  onHoldChanged: (hold, handoff) => _armCountdown(hold),
  onContinue: (handoff) => analytics.log('checkout', handoff.holdId),
  onError: (error) => report(error),
)
```

Also `onSeatSelected`, `onSeatRemoved`, `onSeatViewOpened`,
`onSelectionValidityChanged`, `onHoldExpired`, `onAccessExpired`,
`onAccessUnavailable`, `onSelectedObjectUnavailable`, `onThemeResolved`,
`onClosed`.

**Drive it directly.** The controller speaks typed Dart methods:

```dart
await picker.selectObjects(['A-12', 'A-13']);
await picker.setMaxSelection(4);
await picker.focusSection('section-a');
await picker.setFloor('mezzanine');     // or picker.showAllFloors()
await picker.showSeatIn3D(seat);        // enter or retarget without remounting
await picker.setBuyerView(SeatLayerBuyerView.list); // where supportsSeatList
await picker.openSeatView(seat);        // authored 360° or drawn preview
await picker.closeSeatView();           // where supportsSeatViewClose
await picker.seatStill(seat.id);        // that view as a JPEG, on the map and in 3D
await picker.setViewportInsets(insets); // frame clear of your own chrome
```

**A big on-sale with a waiting line** needs no code in the drop-in picker: the
button counts down to the opening, says how many are ahead and joins again after
a turn went by, and the header counts the buyer's turn. In a layout of your own,
`picker.waitingLine` is a `ValueListenable` with the page's words (`button`,
`note`, `turn`), once a second during a countdown, and `picker.joinLine()` joins.
`state.line` has the same value; a tick of the countdown alone does not notify
the controller's own listeners.

**A ticket offer,** such as an early bird, needs no code either. A banner says
its name, its price, how many tickets are left and when it ends. Each price it
sets has the offer's mark, with the price before it struck through. For your own
layout: the widget `SeatLayerPickerOfferBanner`, `SeatLayerPickerState.offer`
for its words, and `priceOfferOf(categoryKey, tierId: …)` for one price.

**A section sold as one whole suite** needs no code either: one card, one cart
line and one price for all of its seats. In a layout of your own, a seat of
`state.selection` that has a `suite` stands for the whole of it. `state.suites`
has the suite's words and its price, the cart lines of one suite share
`suiteId`, and `state.snapshot?.cartCountText` ("1 suite · 12 guests") takes the
place of a ticket count. Show the suite's `price`, never the price of one of its
seats. Removing any one of its lines gives back the whole suite.

**A suite sold on request** needs no code in the drop-in picker: a press on it
opens a card that says "Price on request" and a form, and the organizer answers
by email. Nothing joins the cart. In a layout of your own, set
`SeatLayerPickerOptions(suiteRequests: true)` and put a
`SeatLayerSuiteRequestCard` over the map. Or draw it yourself:
`picker.suiteRequest` has every word of the card and the form,
`picker.sendSuiteRequest(name: …, email: …)` answers with what is wrong beside a
field or that it was sent, and `picker.dismissSuiteRequest()` takes the light off
the suite. `suiteRequests: false` switches it off: a press on such a suite then
does nothing.

Dispose a controller you created, and `await picker.close()` first so a
picker-owned hold is acknowledged as released.

**Cover the map safely.** An `IgnorePointer` is not enough on iOS: UIKit can
hit-test the venue map beneath composited Flutter chrome, so bracket your own
overlay with `await picker.setMapInteractionEnabled(false)` and `true` in a
`finally`, which makes the map itself inert. The turnkey layout already does
this around its decision chrome. Do not wrap the map in an app-level drag or
scale recognizer and do not forward raw touch coordinates to it: both fight the
map's own tap-versus-pan suppression.

**One back gesture, one ladder.** Android predictive back and the iOS edge swipe
both reach the picker's `PopScope`, which walks seat card → section → overview →
dismiss rather than leaving on the buyer's first try out. **Haptics** fire one
cue on selection, removal, a section landing, a hold and a hold expiry, decided
off the snapshot so they never buzz twice for one seat;
`SeatLayerPickerOptions(haptics: false)` turns them off.

## Theme

`themeMode` resolves in one order: **your `themeMode` → your app's theme → the
device.** `auto` reads `Theme.of(context).brightness` first, so it tracks the
dark-mode switch inside your app (the setting the buyer actually chose) and
falls back to `MediaQuery.platformBrightness` only when no Material or Cupertino
theme sits above the picker. Either reading is live: flip your app's theme or
the device appearance and the chrome **and the drawn map** repaint together, no
reload, no lost selection, no moved camera.

```dart
themeMode: SeatLayerThemeMode.auto,
theme: const SeatLayerPickerThemeData(accent: Color(0xFFE54558)),
```

The default constructor sets only the roles you name, so every ground role still
comes from `themeMode`. Name `accent` alone and the ink on it is derived for
you: white, the colour a brand already puts on its own, unless the accent is
pale enough that white cannot be read on it at 3:1 (a yellow, a mint, a
near-white tint), where it turns near-black (`#1A1200`), the web picker's ink. An
organizer's own ink from the chart is used where it reads at 3:1 on the accent.
Pass `onAccent` to say it yourself and the picker uses exactly that, whatever it
reads like. **A preset pins the mode:**
`SeatLayerPickerThemeData.light()` and `.dark()` are complete ground palettes;
each also sends a contrast-paired `SeatLayerMapThemeData` for the canvas
background, row labels, free text and the selection ring, and an explicit
ground outranks a resolved mode, so `themeMode: auto` with `.light()` never goes
dark. Reach for a preset when you want one fixed side; pick the preset yourself
if you want both.

The status and navigation bars are the picker's surface, so the picker dresses
them: light glyphs on a dark picker, dark on a light one, in the 3D venue too,
re-evaluated on every `auto` flip.
`SeatLayerPickerChromeOptions(manageSystemOverlays: false)` opts out;
`seatLayerPickerOverlayStyle(resolvedTheme)` still says what it would have set.

## Checkout handoff

The app selects and holds inventory. Your trusted backend inspects and books the
hold after payment or order validation.

`SeatLayerCheckoutHandoff` carries an opaque `holdId`, the server expiry, the
currency, priced line items with object/category/tier identity and seat address,
and a display total. The ordinary picker snapshot deliberately does **not**
contain the `holdId`: it says only whether a hold is active, when it expires and
who owns it. The capability crosses into Dart at the handoff and nowhere else.

On an event that sells whole suites, the handoff keeps one line per seat, each
with its part of the price and the `suite` it belongs to (`id`, `name`,
`seats`): group the lines by `suiteId` to show the order as the picker does.

- Never ship a SeatLayer secret in the app.
- Never put buyer tokens or hold ids in logs, analytics or URLs.
- Send the `holdId` only to your trusted checkout backend.
- Inspect the hold server-side and calculate the charge from server data.
- Reuse a stable host order id as the booking reference for safe retries.

After your server has booked, tell the picker: the map shows the seats booked
and the hold clock stops.

```dart
await bookOnYourBackend(handoff.holdId);
await picker.markBooked(holdId: handoff.holdId);
```

`onBooked` comes after this call, once per hold. Take a sale from your own
server, never from `onBooked`.

Checkout transfers ownership: closing the picker afterwards must not release the
hold, while closing *before* handoff releases a picker-owned one. Process
termination cannot guarantee a release, so the server TTL is the final boundary.
If a turnkey `onCheckout` throws, the picker rejects the handoff before
surfacing your error; it can release only the exact hold that session just
handed over. A custom flow rolls back the same way:

```dart
final handoff = await picker.checkout();
try {
  await openCheckout(handoff);
} catch (_) {
  await picker.rejectCheckoutHandoff(handoff);
  rethrow;
}
```

`SeatLayerPickerOptions(initialHoldId:)` always restores a **host-owned** hold;
ownership is not caller-configurable and picker cart controls never release it.
`readOnly: true` inspects a map, selection or restored hold with inventory
changes refused in the runtime *and* in the controller, which fails such a call
with a typed `read_only` error rather than relying on hidden UI. Continue with
[holds and secure server-side checkout](https://docs.seatlayer.io/buyer-sdk/holds-and-checkout/).

## Widget catalogue

Every widget below works standalone inside a `SeatLayerPickerScope`, except the
last three rows: a Season, a run and the staff map have their own controllers,
outside the event scope.

| Widget | What it draws |
| --- | --- |
| `SeatLayerChart` | The map itself (alias of `SeatLayerPickerMap`) |
| `SeatLayerPickerHeader` | Event identity, hold pill, dismiss |
| `SeatLayerPriceLegend` | Price chips that filter the map |
| `SeatLayerPickerFloorSelector` | The level button and its list on a multi-floor venue; in 3D also the zones |
| `SeatLayerFloorStrip` | Floor chips on a multi-floor venue |
| `SeatLayerDockBar` | Focused section, seats left, prev/next, Venue (off in the drop-in picker) |
| `SeatLayerPickerMapControls` | Accessibility, fit, Map/3D/List in the corners |
| `SeatLayerConfirmCard` | The phone's one-seat decision card. It asks for a table's guests too; `asksForGuests: false` where you do |
| `SeatLayerSuiteRequestCard` | A suite sold on request, and the form that asks for it |
| `SeatLayerCartSheet` | Peek bar and content-height cart |
| `SeatLayerCartList` | The dense ticket list with run folding |
| `SeatLayerBestSeatsForm` | Two selects, a stepper, one action |
| `SeatLayerBookButton` | The full-width checkout call to action |
| `SeatLayerPickerLineNote` | What an event's waiting line says above the cart |
| `SeatLayerPickerOfferBanner` | The ticket offer that runs, or the next one |
| `SeatLayerVenue3D` | Caption, seat stepper and exits over the 3D scene |
| `SeatLayerSeatViewChrome` | Caption strip and badge over the panorama |
| `SeatLayerPickerAccessibilityFilters` | Access needs, colourblind palette |
| `SeatLayerPickerGeneralAdmissionPrompt` | How many tickets of a standing area |
| `SeatLayerPickerTablePrompt` | How many guests at a table, where there is no `SeatLayerConfirmCard`, which asks it itself |
| `SeatLayerPickerSectionNavigator` | Section list and stepping |
| `SeatLayerPickerTestModeIndicator` | The one test-event badge |
| `SeatLayerSeasonPicker` / `SeatLayerSeasonView` | The Season picker, and its page alone |
| `SeatLayerRunPicker` / `SeatLayerRunView` | The run picker, and its page alone |
| `SeatLayerStaffMap` | The live map for your own staff, to pick seats on at the counter |

The individual corner controls (`…ZoomInButton`, `…ZoomToFitButton`,
`…ViewModeControl`, `…ListButton`, `…ColorblindButton`, `…OverviewButton`,
`…3DNavigationModeButton`), the status views (`…LoadingView`, `…ErrorView`,
`…EmptyView`, `…ActionError`) and the seat inspection buttons
(`…SeatViewButton`, `…Seat3DButton`) are exported too, all prefixed
`SeatLayerPicker`. Each is absent rather than decorative when the venue map
does not support what it drives.

`SeatLayerView` remains for an application that owns *all* buyer chrome,
selection presentation and hold orchestration itself: the stable, source-
compatible `0.2.x` surface, with raw hold/selection/view commands and typed
event streams.

The picker fails closed rather than showing a control that quietly does
nothing, and it reads one immutable state snapshot at a time: stale state is
dropped, and inventory-changing actions are serialized, repeated checkout taps
included. Private buyer tokens stay in memory and never enter a snapshot.

How to build and test the package is in [CONTRIBUTING.md](CONTRIBUTING.md).

## What 1.x promises

An app that builds with one 1.x version also builds with every later one. Public names stay, and a setting keeps its meaning. A name that gets a better one is marked as deprecated and works until 2.0.

What can come in any update:

- New values in lists of values, such as error codes, notices and busy states. Keep a default case where you handle them.
- New settings. Pass settings by name, not by position.
- Changes to how the ready-made picker looks and moves. Your own theme, styles and parts stay as you set them.

Each version of the SDK loads one fixed version of the map page. That page changes only when you update the SDK.

## Moving from 0.x to 1.0

1.0 is 0.20 without the names and settings that did nothing. An app that uses
`SeatLayerPicker` with its options, theme and builders builds as it is. Flutter does
not take 1.0 by itself, so set `seatlayer: ^1.0.0` in your `pubspec.yaml`.

| 0.x | 1.0 |
| --- | --- |
| `SeatLayerPickerSelectionTray` | `SeatLayerCartList` |
| `SeatLayerPickerBestAvailablePanel` | `SeatLayerBestSeatsForm` |
| `SeatLayerPickerPriceRail` | `SeatLayerPriceLegend` |
| `SeatLayerPickerAttribution` | Delete it: it drew nothing. |
| 18 sizes of `SeatLayerPickerLayout` | Delete them: no part read them any more. |

The sizes are `attributionHeight`, `confirmBandHeight`, `confirmCardClearance`,
`confirmIdentityHeight`, `confirmRailHeight`, `findPillHeight`, `peekHeight`,
`phoneBreakpoint`, `sheetGrabberHeight`, `sheetGrabberInset`, `sheetGrabberWidth`,
`sheetHandleHeight`, `sheetHandleOverhang`, `sheetHandleWidth`, `sheetHeadHeight`,
`sheetOpenHeadHeight`, `sheetToggleOpenSize` and `sheetToggleSize`.

The messages between the app and the map page, the names of page features such as
`seatLayerFloorStackCapability`, and helpers that only the ready-made parts use are
not public any more. To know what a page can do, ask the controller, for example
`controller.supportsSeatList`.

## Upgrading from 0.14

- **Android:** add `ACCESS_NETWORK_STATE` to your app's manifest (see
  [Quick start](#quick-start)). Without it the map never learns that the phone
  went offline, and it only says "Updating…".
- **A press without an answer** is told in the small message by the button,
  "Check your connection and try again.", not in the red line. The red line
  stays for refusals.
- **Strings:** nine new keys: `offline`, `backOnline`, `stillHeld`,
  `updating`, `takingLonger`, `loadingTakingLonger`, `couldNotReachCheckout`,
  `guestsWord` and `tableWord`. `SeatLayerPickerStrings.forLocale` has them in
  every language; a `SeatLayerPickerStrings` you build yourself has them in
  English until you set them.
- **Tests that find the header by semantics:** the event's name is a heading
  and Close is a button of its own. They were one button.

Everything else is in the [changelog](CHANGELOG.md).

## Frequently asked questions

### Is there a Flutter SDK for seat selection in a ticketing app?

Yes. The `seatlayer` package gives Flutter apps on iOS and Android a ready-made
seat picker: live availability, seat selection, best available, holds with a
countdown, a cart, 3D and the view from a seat for venues up to 60,000 seats,
and a checkout hand-off to your backend. Every control of the event picker is a
Flutter widget you can restyle or replace, and the seat map itself is the
SeatLayer map from the web, shown inside your app. You pay only for sold seats, with 100 free every
month, and the same charts run on the web, iOS, Android and React Native. Your
own server and payment provider keep the order and the money.

### How do I add a seat map to a Flutter app?

Run `flutter pub add seatlayer` and place a `SeatLayerPicker` with your event
key on a route. That one widget is the whole buyer flow: the live seat map,
price and accessibility filters, seat confirmation, cart, holds with a
countdown, best available, 3D and the view from a seat for venues up to 60,000
seats, and the checkout hand-off. `SeatLayerView` remains for an app that wants
only the map and draws every control itself.

### Can I sell season tickets in a Flutter app?

Yes. `showSeatLayerSeasonPicker` opens a Season: the buyer picks a package and
one seat that is the same at every date, and your server books the hold.
`showSeatLayerRunPicker` sells a run of performances the same way, as one hold.

### What is native in the SeatLayer Flutter SDK?

In the event picker, every control around the seat map is a Flutter widget: the
header, price rail, seat card, cart sheet and checkout button, drawn in your
palette and replaceable one at a time. In the Season and run pickers the header
is a Flutter widget and the rest is SeatLayer's page. The seat map itself is the SeatLayer map from the
web, shown inside your app, so a seat, its price and its 3D view (for venues up
to 60,000 seats) are the same on Flutter, iOS, Android and the web.

### How much does the SeatLayer Flutter SDK cost?

Building and testing is free: test mode has no time limit, needs no card and
uses no credits. Live, you pay per sold seat: the first 100 sold seats each
month are free, then 10 cents down to 5 cents a seat, with no subscription, and
credits you buy never expire.

### Which Flutter platforms are supported?

iOS and Android, on Flutter 3.27 or newer and Dart 3.6 or newer. For a web page,
the SeatLayer web SDK shows the same charts in JavaScript, React, Vue or
Angular.

### How do temporary seat holds work?

When a buyer goes to checkout, the SeatLayer picker holds the seats they picked
for that buyer for a set time, which you can change per event, so no other buyer
can take them. A hold that is never booked lapses on its own, and
`onHoldExpired` tells your app. If it lapses while the app is in the background,
the picker checks with the server when the buyer returns, tells them once, and
offers back the seats that are still free. With `SeatLayerView`, your code calls
`hold()` itself.

### Can I try the Flutter seat map without a SeatLayer account or API key?

Yes. In the repository's example app,
`flutter run -t lib/offline_fixture_demo.dart` opens the seat map on a packaged
sample venue with no account or key. The complete picker needs a test event.
Test mode is free, with no time limit and no card, and it uses no credits.

## Continue your Flutter integration

- [Follow the Flutter seat-map integration guide](https://docs.seatlayer.io/buyer-sdk/flutter/)
  for setup, lifecycle, commands, events, and runtime requirements.
- [Customise the picker](https://docs.seatlayer.io/buyer-sdk/flutter/customise/)
  with themes, style slots, layout metrics, strings and builder slots.
- [Build your own layout](https://docs.seatlayer.io/buyer-sdk/flutter/custom-layout/)
  from the composable widgets under a `SeatLayerPickerScope`.
- [Read the picker architecture](https://docs.seatlayer.io/buyer-sdk/flutter/architecture/)
  for the layers, the snapshot model and chrome ownership.
- [Connect seat holds to secure server-side checkout](https://docs.seatlayer.io/buyer-sdk/holds-and-checkout/)
  without exposing booking credentials in the app.
- [Run the complete checkout example](https://docs.seatlayer.io/examples/complete-checkout/)
  to connect the buyer hold id to payment and idempotent booking.
- [Compare SeatLayer's mobile seat map SDKs](https://docs.seatlayer.io/buyer-sdk/mobile/)
  when choosing between Flutter, React Native, and the native iOS and Android
  packages.
- [See how the 3D seat map works](https://seatlayer.io/3d-seat-map/): the 3D
  venue and the view from each seat, built from the same chart, on every plan,
  for venues up to 60,000 seats.
- [Point AI coding agents at the SeatLayer docs index](https://docs.seatlayer.io/llms.txt)
  (`llms.txt`) for an agent-readable map of the documentation.

## SeatLayer SDK ecosystem

| Surface | Package or source |
| --- | --- |
| Flutter | [`seatlayer`](https://pub.dev/packages/seatlayer) (this package) |
| JavaScript | [`@seatlayer/js`](https://www.npmjs.com/package/@seatlayer/js) |
| React | [`@seatlayer/react`](https://www.npmjs.com/package/@seatlayer/react) |
| Vue | [`@seatlayer/vue`](https://www.npmjs.com/package/@seatlayer/vue) |
| Angular | [`@seatlayer/angular`](https://www.npmjs.com/package/@seatlayer/angular) |
| React Native | [`@seatlayer/react-native`](https://www.npmjs.com/package/@seatlayer/react-native) |
| iOS | [`seatlayer-ios`](https://github.com/seatlayer/seatlayer-ios) |
| Android | [`seatlayer-android`](https://github.com/seatlayer/seatlayer-android) |
| Server SDKs | [Node.js, Python, PHP, Ruby, .NET, Java, and Go](https://docs.seatlayer.io/server-sdk/install/) |

## Scale evidence

Benchmarked on public 100,000-, 150,000- and 200,000-seat venue fixtures on 28 December 2026: 200,000 seats chart-ready in 0.53 s, desktop, SDK 1.8.0. Tested at 10,000 simulated concurrent buyers on one 12,000-seat event (18 September 2026): engine-side hold latency p99 9 ms, zero server errors. Method, fixtures and run files: https://github.com/seatlayer/seatlayer-performance. Live 200,000-seat stadium demo: https://app.seatlayer.io/demo/play/century-stadium-200k.

## License

MIT © SeatLayer
