# Changelog

## 1.1.0

Nothing in your app has to change.

**The map: 1.8.0 to 1.11.0**

**Added**

- **`SeatLayerStaffMap` shows your own staff the live map of an event,** to pick seats on for a sale at the counter: every seat with its state, sold and held ones too, and no buyer's name. `SeatLayerStaffMapController` says what a person taps (`onSelection`, `onAreaTapped`, `onSelectionLimit`) and keeps the map in line with your cart (`setSelection`, `setMarkedObjects`, `setUnavailableObjects`, `setCategoryPrices`, `setCategoryFilter`). It opens with a manage grant from your backend: [show your own staff the live map](README.md#show-your-own-staff-the-live-map). It needs a map page that names `staff-surface-v1`, as this version's does.
- **Your Analytics page in SeatLayer shows which parts of the hall buyers look at:** sections, tables, booths, standing areas, and rows in a hall without sections. The map page sends the ids of these parts when the buyer leaves it, and nothing about the buyer. `telemetry: false` switches it off.
- **Three more seat shapes on the map and in 3D:** a recliner for two, a lounger and a daybed. In 3D a sofa for two is one sofa and a bench is one long bench.

**Fixed**

- **A hall without sections shows its wheelchair and companion signs.**

## 1.0.0

The picker looks and works as in 0.20, and from here on an update of 1.x builds without a change in your app: [what 1.x promises](README.md#what-1x-promises). Two or three lines are to be changed at most: [moving from 0.x to 1.0](README.md#moving-from-0x-to-10).

**The map: 1.7.19 to 1.8.0**

**Removed**

- Three old names of widgets, `SeatLayerPickerSelectionTray`, `SeatLayerPickerBestAvailablePanel` and `SeatLayerPickerPriceRail`. Use `SeatLayerCartList`, `SeatLayerBestSeatsForm` and `SeatLayerPriceLegend`.
- `SeatLayerPickerAttribution`, which drew nothing, and 18 sizes of `SeatLayerPickerLayout` that no part read any more.
- The messages between the app and the map page, the names of page features and helpers of the ready-made parts are not public any more. The error types stay, and so does `EventSignal` for previews and tests.

**Fixed**

- **The checkout button keeps its colour while the buyer looks elsewhere.** It turned pale for a moment at a press on List or 3D, at a zoom and at a price.
- **The total grows when its ticket lands in the cart.** The number was there while the card still said "Added".
- **The view from a seat in 3D looks at the part above the card.** What the buyer wants to see stood behind it.
- **A press on a section shows no seat's name first.** The name of the seat under the finger stood there for a moment.
- **A turned tablet keeps the seat of an open card in sight.**
- **The whole venue stays in the 3D picture** when the buyer presses a stand, a price or a ticket.
- **A Season or a run on a phone:** the number of tickets in the cart is never cut, and a long date fits on its button.

## 0.20.0

**The map: 1.7.16 to 1.7.19**

**Added**

- **Choose from a list.** With a map page that names `seat-list-v1` the Map | 3D control has a third part, List: the sections, the rows of the one that is open, and a button for every free seat. It is for a buyer who knows the row already, and for one who gets on better with a list than with a map. The seat card, the filters and the cart are the ones of the map, and Back goes from the rows to the sections and on to the map. A tablet has a button for it in the map's column, `SeatLayerPickerListButton`. In your own layout: `setBuyerView(SeatLayerBuyerView.list)`, `supportsSeatList` and `snapshot.map.isList`.
- **`initialBuyerView: SeatLayerInitialBuyerView.list` opens the picker in the list,** with a map page that names `first-view-list-v1`. An older page opens on the map.
- **`enableList: false` in `SeatLayerPickerOptions` takes the list out,** for a picker with only the map and 3D.
- **3D opens at once from the map.** The venue is drawn behind the map while the buyer looks at it, and again when they come back to the app.
- **A Season or a run opens with the seat card of any event:** the view from the seat, the price for the dates chosen, the ticket types and seats together. The dates open in the card, and a press on one leaves it out.
- **A very large hall opens sooner in a Season or a run.**
- **`open3DFromSeats: 500` opens a large hall in 3D,** where the chart's author left "Opens in" on Automatic, with a map page that names `first-view-by-size-v1`. A smaller hall opens in the map, as every such chart did.
- **`leaveSlow3D: true` leaves 3D where the device draws it too slowly,** with a map page that names `leave-slow-3d-v1`. A picker that opened in 3D goes back to the map and a message says why. A buyer who pressed 3D, or chose a seat in it, stays.
- **`SeatLayerConfiguration(unselectableAsUnavailable: true)` shows the seats left out of `selectableObjects` as unavailable,** on the map, in 3D and in the list, with a map page that names `unselectable-unavailable-v1`. They looked free, and a press on one did nothing.

**Improved**

- **The cart takes much less room.** The seats of one row share a card: "215 · Row 28" and "4 × €80" once, and each seat as its number with a × of its own. Seats with different prices stand beside theirs, and seats with a note or a view to open are listed one under the other. A ticket alone in its row is one line instead of two. The line under the total says a shared row once as well: "215 · Row 28 · 5, 6, 10".
- **Standing tickets have the seat card.** It says what the place is and costs, and how many tickets are left, and the button carries the number and the total: "Add 2 tickets · €50". An area that is sold to one party asks for its guests.
- **A table that is sold as one has the whole seat card,** with the view from it. "Guests" asks how many come, "2 to 6 at this table", the price is the one of them all, and the button says "Add table for 4". A table sold whole says that nobody else sits there.
- **The guests of a table can be changed in the cart.** "Table V6 · 4 guests · Change" opens the card again, with "Keep 4 guests", "Change to 5 guests" and "Remove table"; a second press on the table does the same. In a cart of your own, `changesGuests` of `SeatLayerCartList` puts "Change" there where `SeatLayerConfirmCard` stands too. It needs a map page that names `table-quantity-v1`.
- **The map goes with the card of a table,** with a map page that names `table-card-v1`. As many chairs are marked as guests come, a table at the edge of the screen comes into sight as a whole, and on a wide screen the card leaves its chairs free. For a card of your own: `setSelectionFocus(table.id, count: guests)`, and `screenSize` of the table.
- **`SeatLayerConfirmCard` asks about a table of any size.** A layout of your own needs no `SeatLayerPickerTablePrompt` beside it, and where that is up, the card leaves the table to it. Where your layout asks for the guests in a way of its own, set `asksForGuests: false` on the card. The ready-made picker uses the prompt where you replace the seat card, switch it or the confirmation off, or give a `tablePrompt`, which goes now once it has called `setTableQuantity`.
- **Standing tickets that are the same are one line in the cart,** "Dance Floor · 3 tickets", and one × takes them off. With a map page that names `cart-lines-remove-v1` that is one command. In your own cart: `controller.removeCartLines(labels)`.
- **`SeatLayerPicker.prewarm(configuration: …)` prepares the picker of one event.** With a map page that names `page-prepare-v1` the event's map is there before the buyer opens it. Without a configuration it prepares the page alone, as before.
- **The map comes sooner,** with a map page that names `page-prepare-v1`. It asks for the event while it loads, not after it.
- **A ticket added after the seats were held looks like one.** Its outline is dashed, and the button says "Secure 2 more & checkout". Where your app has the hold, only the seats on it have the lock, and the new ones can be taken out of the cart again. It needs a map page that names `cart-line-held-v1`. In your own cart: `held` on a cart line, and `unheldTicketCount`.

**Fixed**

- **Under the total a table is "Table 7".** It said "7", which reads like a row or a seat. The cart named it right already.
- **A chair of table 5 says "Table 5, seat 3" on its card.** It said "Row 5".
- **On a tablet a small hall can be zoomed out again.** `−` stayed off after `+` until a card was opened and closed.
- **A seat nobody has is "available" in English, never "free".** "Free" is the word for a price of 0. It stood beside the kinds of seat in the accessibility list, and in the words after a hold has ended.
- **The number of seats in the accessibility list is never cut.** Longer words, Greek ones for example, take their room from the name beside them, and in large type the number stands under the name.
- **The picker says why tickets can not be bought.** An event that has not opened yet reads "Sales haven't opened yet", one whose online sales are over "Online sales have closed" with the box office where it sells on, and a past one "This event has ended" with its date. All three read as an event that had ended. It needs a map page that sends `event.salesState`; an older page keeps the words it had. New: `SeatLayerPickerEventDetails.salesState` and `venueSelling`.
- The card about closed sales shows the event's date, and the venue only where there is no date.
- "Find seats together" is not drawn while sales are closed, and the side panel of a tablet says why tickets can not be bought.
- Long words about closed sales leave the event's name its half of the header.
- **A cart card says the seat's number in a section of the same name.** Seat 6 in section
  6 stood there with its row only.
- **A ticket that leaves the cart closes its place.** The cards under it jumped up, and a swiped card came back for a moment before it was gone.
- **A seat given back through its card is told to your app.** A second press on a chosen seat and then "Remove seat" took it out of the cart without a word to `onSeatRemoved`. It is called now, as by the ✕ in the cart, once for each seat that goes.
- **While sales are closed a press puts nothing in the cart.** The seat is given back and a message says that sales are closed. Before, it stood in a cart that nobody could pay.
- **A standing area that is sold out, or that the order has no room for, says so.** Its card opened with a 0 and no reason.
- **The card of a table that is sold whole says what all of its guests cost.** It gave the price of one guest, and the cart then the whole amount. The price of one stands over it.
- **A message on a phone's map stands over the level button.** It covered the button's words.
- **The test badge never runs into the Map | 3D control.** On a very narrow phone with large text it goes under the control.
- **In 3D the pressed seat stays in view over its card,** with a map page that names `seat-over-card-3d-v1`. A seat low in the view was covered by its own card. For a card of your own there is `seatOverCard3D()` with `supportsSeatOverCard3D`. It is so again when the buyer comes back from the view of a seat.
- **The Back button and the edge swipe close the picker of a small hall.** Where all seats show with the whole hall on the screen they did nothing at all.
- **The Back button and the edge swipe leave 3D before they close the picker.** They go back as the button in 3D does. They close the view from a seat first, with a map page that has `picker.closeSeatView`; `closeSeatView()` does so for a button of your own.
- **"Add seat" says "Added", and the ticket flies to the cart.** The picker took the card away before either could be seen, so the cart only changed its number. A card of several seats keeps its words until it is gone.
- **The ticket lands on the words of the cart that count it.** It flew past them to the foot of the screen, and its name had a double line under it. A picker that is only a part of the screen has it land in its own cart.
- **On a tablet the seat card says "Added" too, and its ticket flies to the total in the side panel.**
- **"Look around" and "Add table for 2" stand beside each other wherever both fit.** On a tablet they stood under one another, and the higher card covered chairs of its own table.
- **A press right after a card has closed counts.** The map took none for half a second, so a buyer who closed one seat and pressed the next had to press again.
- **"Back to venue" takes one press while a seat card is up,** and the card stays. The first press closed the card and gave the seat back.
- **The dark buttons in 3D are round on an iPhone.** The blur behind them had square corners.
- **The display options have two sliders as their mark,** as in the other SDKs. A palette said that they are only about colours.
- **A picker that opens in 3D shows no flat map first.** The venue is built beside the map, and its picture stays until 3D stands.
- **A Season lists only the ticket types it sells.** The others stood there without a use.
- **A hold whose answer never came is asked for again,** and the buyer keeps the seats they had when other seats are taken instead.
- **A curved block carries its name in its middle.**
- **The thin lines over a ticket's notes and between the filters are as light as every other line.** They were drawn almost black.

## 0.19.0

**Map 1.7.16** (was 1.7.14)

**Added**

- **A new seat card.** It opens with the view from the seat, edge to edge, and then says "Seat 12" with its section, row and price. A photograph of the venue comes first; without one the page draws the view, on the map too with a page that names `seat-still-map-v1`. Before, a buyer saw a small picture at best, and had to fly to a seat in 3D and back to know what it sees. The card closes by its cross, by a press beside it or by a push down. A seat without a view has the same card without the picture.
- **Seats together.** With a page that names `seats-together-v1` the card has a count: a buyer who wants three seats presses plus twice, sees the free seats beside theirs light up on the map, and adds all three with one press. The light on the map covers all the seats asked about. The card says which seats they are and what they cost, and one ticket type counts for all of them. Nothing is in the cart until the press on "Add".
- **Seats that their holders sell on.** With map 1.7.15 a resale seat has two arrows on the map, and the card and the cart say "Resale". Seats that one holder sells together are one question on the card, with their names, their price and "Add 2 seats", and one press in the cart takes them all out. `SelectedSeat.resale` names the seats that go together, and `SeatLayerSeatsTogether.whole` says that there is no other number of them.
- **Where the seat is:** the card says that a seat is on the aisle, which entrance leads to it, and how many sides of a booth are open, where the page knows it.
- **`SeatLayerPickerOptions(seatCard: SeatLayerSeatCardOptions(...))`** says what the card shows (the view, the price, the category, seats together, the entrance) and adds one or two lines of your own about a seat.
- **For your own card:** `SeatLayerPickerController.seatStill()` answers the view from a seat as a JPEG, with `supportsSeatStill` for 3D and `supportsSeatStillOnMap` for the map. `setSelectionFocus(seatId, count: 3)` asks for seats beside each other and `snapshot.together` (`SeatLayerSeatsTogether`) names them.

**Improved**

- **3D opens sooner.** With a page that names `prepare-3d-v1` the venue is built while the buyer looks at the map, and a press on 3D only draws it. `SeatLayerPickerOptions(prepare3D: false)` waits for the press.
- **The whole venue stands clear of the map's buttons** where there is room above them, as on the web, and is as large as before. Your own layout can say what its buttons cover with `SeatLayerViewportInsets.corner`.
- **An open seat card stands still.** The light that crossed "Add seat" and the breath after it are gone, so a card that waits for an answer costs no drawing. `SeatLayerPickerMotion.invite…` went with them.

**Fixed**

- **The ticket types on the seat card cost what the cart says.** While an offer ran, the card listed each type at its price before the offer, and the cart had the price to pay. With map 1.7.16 both say the price to pay, and so does a standing area.
- **Colour-blind-safe colours in 3D.** The venue in 3D takes the ticket colours of the map when the setting is on.
- **The eye on a ticket in the cart** stands only where the seat has a photograph to show. It stood on every ticket, and on a seat without one a press did nothing.

## 0.18.0

**Map 1.7.14** (was 1.7.9)

- **3D says as much as the map.** A zone has its name and what it starts at, a row with room its letter, and every free chair its number up close. Areas, stages, gates and signs are named, and free accessible places are marked from the first view on.
- **3D moves with less work.** While the hall moves, only the chairs in the picture are drawn, and of a far chair only the sides that face the eye. On a slow phone the light is filtered in a cheaper way.
- **3D stands on the ground its map has.** A light map has a light hall and a dark one a dark hall, also when the theme changes while 3D is open. Before, 3D did not follow the colours of the app.
- **A taken seat in 3D** is folded and dark grey, and a free one stands open in the full colour of its ticket. A seat somebody else takes while the buyer looks gets the ring it has on the map.
- **A press in 3D** takes a booth anywhere on it, and a whole suite on its room. A press while the camera flies to a seat is not lost.
- **On the map** a tap beside a block opens it, and a phone turned on its side and back shows the part it showed before.
- **"Find best seats"** offers only the zones the event sells from, and a balcony right over the stalls too. It looks for the needs the buyer chose under accessibility, and gives wheelchair spaces and companion seats to others last.
- **The page's advice reaches the buyer** as a short message: that the seats found include a wheelchair space nobody asked for, that some seats are no longer theirs, or that a companion ticket needs the place beside it. Before, the picker showed none of them.
- **Sports fields and race tracks** are drawn on the map and in 3D, with the names of their stands.
- **Sofas for two** are drawn as such, and the chairs at a rectangular table face the table.
- **The price of a buyer's private channel** shows before the hold too, not only after it.
- **A hold whose answer breaks off on the way** counts as a lost connection, not as a refusal, so a buyer no longer meets their own seats as taken. A seat given back without an answer is remembered.

**Added**

- **Ticket offers,** with a page that names `ticket-offer-v1`. While an early bird or another offer runs, a banner says its name, its price, how many tickets are left and the time left. It stands over the prices beside the map, and at the top of the phone's open cart. A price on offer has the offer's mark, and the price before it is struck through beside it: in the price chips and in the price list. A ticket type on offer says so on the seat card, and a ticket in the cart has the mark. All words come from the page, in its language. Before, only the new price was shown.
- **For your own layout with an offer:** `SeatLayerPickerOfferBanner`, `SeatLayerPickerState.offer` (`SeatLayerTicketOffer`), `priceOfferOf()`, `SeatLayerPickerCategory.onOffer` and `CategoryTier.onOffer` (`SeatLayerPriceOffer`), and `SeatLayerTicketLine.offer`.
- **The picker opens in 3D where the chart says so,** with a page that names `first-view-v1`. A chart whose author chose "Opens in 3D" always opened on the map in an app. `SeatLayerPickerOptions(initialBuyerView:)` takes `SeatLayerInitialBuyerView.chart` (the default), `.map` or `.venue3D`.
- **Levels and zones inside 3D,** with a page that names `venue-3d-places-v1`. The level button stands over the 3D view too, says "Levels & zones" and lists both, each zone with what it starts at. A choice flies there. The accessibility button and the zoom buttons keep their places from the map, in place of the row at the foot of the 3D view, and the accessibility and price filters work in 3D. Before, a buyer had to go back to the map for any of them.
- **For your own layout in 3D:** `SeatLayerPickerMapState.view3DPlaces` (`SeatLayerPickerVenuePlaces`), and `SeatLayerVenue3D(showSceneControls: false)` to leave out its own zoom buttons where `SeatLayerPickerMapControls` is on the same map.
- **Choosing seats with VoiceOver and TalkBack,** with a page that names `screen-reader-map-v1`. Every section, standing area and free seat of the map is a button inside it, and every row a heading: "Row A, Seat 12, Standard, €45, Wheelchair space". A press opens the section or the seat card, and afterwards the reader is back on the seat. Before, the map was one region that named the venue, and a buyer who does not see it could only take the best seats. For a map widget of your own: `SeatLayerPickerController.supportsScreenReader` and `setScreenReaderEnabled()`.
- **A price of 0 reads "Free",** in the prices, on the seat card, in the ticket types and in the cart. Where everything is free the prices name the categories only, under "Seat categories". An app with its own price formatter still writes 0 itself. The words are `SeatLayerPickerStrings.free` and `seatCategories`.
- **Your app can replace every part of the picker.** Five parts have a builder of their own now: `floorSelector`, `holdLapse`, `accessPanel` (why the map is closed to this buyer), `bookedOverlay` (the thank-you after a sale) and `toast` (the short messages, to wrap or remove). `SeatLayerPickerController.dismissBookedOverlay()` puts the thank-you away. The README lists every builder and which layout has its part.
- **Asking for a suite without a price,** with a page that names `suite-ask-v1`. An organizer can sell a suite on request. A press on one opens a card with its guests, where it is, what comes with it and "Price on request", and a form for a name, an email address, a phone number and a message. The organizer answers by email. Before, such a press did nothing. `SeatLayerPickerOptions(suiteRequests: false)` switches it off.
- **For your own layout with such a suite:** `SeatLayerPickerOptions(suiteRequests: true)`, the widget `SeatLayerSuiteRequestCard`, and `SeatLayerPickerController.suiteRequest` (`SeatLayerPickerSuiteRequest`), `sendSuiteRequest()` and `dismissSuiteRequest()`. `SeatLayerPickerBuilders(suiteRequest:)` replaces the card in the ready-made layout.
- **Prices as the web picker lists them,** with a page that names `category-prices-v1`. A category's price now covers the seats that have a price of their own, private channels and whole suites, and follows what is still on sale. The list beside the map prints both ends, "€30–€40"; a chip keeps "€30+". Whole suites have a line of their own where single seats of their category sell too, and read "On request" while buyers ask the organizer. For your own layout: `SeatLayerPickerCategory.wholeSuites` (`SeatLayerCategorySuites`) and `hasPrice`.
- **The venue's own blocks while the map loads,** with a page that names `venue-sketch-v1`. The loading picture was the same for every venue. Now it gives way to this venue's blocks, in the place the map will take, a second or more before a large map is there. A loading picture of your own (`SeatLayerPickerBuilders(loading:)`) stays as it is. For your own layout: `SeatLayerPickerMap(showVenueWhileLoading: true)` and `SeatLayerPickerController.venueShown`.

**Fixed**

- **Builders that did nothing.** On a phone `selectionTray`, `bestAvailable`, `checkoutBar` and `actionError` were not used in the cart. `holdCountdown` and `empty` were used nowhere. They work now.
- A tablet says in the side panel that a hold ran out and offers the seats back, as a phone does. It showed a short message only.
- A venue whose last standing places are taken says that nothing is left. The map stayed as if there was something to choose.
- **3D from a seat on a tablet** has what a phone has: "Back to venue", the seat's name, the seats beside it and "View from here". The wide layout drew none of them, so the only way out was the map.
- A long price in large text goes under its name in the price list beside the map. It pushed the name off the row.
- A list of levels taller than the room over its button ends under the top of the screen and scrolls. It covered the button.
- **`onChartLoad` has its times.** `tapToReadyMs`, `hostMs` and `ready` were null on every load, because the page reports a load just before it is ready. A successful load is now handed over once the picker is ready. A failed one still comes at once.
- `bootMs`, `documentMs` and `handshakeMs` were null when the page measured a fraction, for example 804.9. They are rounded.

## 0.17.0

**Map 1.7.9** (was 1.2.0)

- **The 3D view looks closer to the real place.** Open-air venues have a lower sun and shade, tall stands have a roof you see from below, grass is mown in bands, and courts, ice and tracks have their own surface. A chart with a brand colour, a logo or a name shows them on the boards. The colourblind-safe colours reach the stands in 3D too.
- **A venue whose levels lie around one another opens on all of them.** It opened on its lowest level. Levels drawn one above the other still open on the lowest.
- **An area that is not for sale** reads "SOLD OUT" on the map, and a free standing place reads "Free".
- **A busy hold tries again by itself,** for up to 30 seconds. The seats stay in the cart.
- **Exact totals.** 19.99 + 12.50 is 32.49, never 32.489999999999995.
- **A Season opens on its packages:** one card for each, with its dates and its lowest price. One press opens its seats.
- **A run shows its dates above the map,** each with "Available", "Selling fast" or "Sold out". With a date open, one tap on a free seat puts it in the cart for that date.
- **Runs and Seasons follow other buyers live.** A seat someone else takes turns grey in about half a second, not up to 5 seconds, on up to 8 dates. Their hold clocks count on SeatLayer's time, so a phone with a wrong clock shows the right time left.
- A Season or a run with one date no longer speaks of every date: the lines that say the same seats are held for every date, or count the dates, are hidden.

**Added**

- **A waiting line on a big on-sale,** with a page that names `waiting-line-v1`. The checkout button says what the page says, for example "Opens in 12:05" or "320 ahead of you", and fills up as the buyer comes nearer. A box above the cart says when tickets go on sale. In the buyer's turn the clock in the header counts it down, and a message says that the turn has come, with a haptic. A buyer whose turn went by can join again with one press. Buyers choose seats while they wait, and seats already held keep their button and clock. Before the sale opens the picker no longer says that sales are closed. All words come from the page, in its language.
- **For your own layout with a waiting line:** `SeatLayerPickerState.line` (`SeatLayerWaitingLine` with `button`, `note` and `turn`), `SeatLayerPickerController.waitingLine`, `joinLine()`, `joiningLine` and `supportsWaitingLine`, the widget `SeatLayerPickerLineNote`, and `SeatLayerCheckoutCtaState.line`. During a countdown only `waitingLine` notifies every second.
- **Whole suites,** with a page that names `whole-suites-v1`. An event can sell a section as one suite, all its seats to one buyer. One tap opens one card for the suite, with its guests, its price, where its seats are and what comes with it. The cart shows it as one line and counts "1 suite · 8 guests". Cancel, Remove and the × give back the whole suite. Before, the picker opened a card for each seat, one after the other, and showed the price of one seat.
- **For your own layout and checkout with suites:** `SeatLayerPickerState.suites` (`SeatLayerPickerSuite`), `SelectedSeat.suite`, `SeatLayerCheckoutLineItem.suite` and `suiteId`, `SeatLayerPickerSnapshot.cartCountText`, `SeatLayerPickerController.confirmedCountText` and `SeatLayerTicketLine.suite`. The checkout handoff keeps one line per seat, each with its part of the price and its `suite`.
- **The ticket limit is said on the map.** A tap past the event's limit shows "You can select up to 4 tickets for this order." where nothing happened before.
- **The page's own sentence for a refusal.** Where the page writes a sentence for the buyer (`details.buyerMessage`), the picker says it as it is, before its own words for the code. For your own error UI it is `SeatLayerError.buyerMessage`; without one it is null and the code decides, as before.

**Changed**

- **A calmer seat card.** One compact card: "Stalls D · Row D · Seat 6" after the category's dot, the price at the end, the category small under it, and one row with a square to close it, "See it in 3D" and "Add seat". The three labelled cells and the band in the category's colour are gone. The close button shows a cross and is still called Cancel for a screen reader. A long section name wraps and keeps the row and the seat together on a line of their own. Ticket types each say their own price, so the first line leaves it to them. Where the screen is too short to show all of them, they scroll, the end of the list fades, and the first line has the price of the chosen type. The card that asks to remove a seat shows a bin on its button.
- **The map behind the seat card is softly blurred on Android,** clear in a circle around the seat, with a lighter veil over it. On iOS, where a round blur over the map is not possible, the veil alone is lighter than before.
- **The tablet's seat card stands beside its seat** and never covers it, for adding and for removing. It stood in the middle of the map. The map keeps its colours behind it. It takes `confirmCardStyle`, `primaryButtonStyle` and `secondaryButtonStyle` as the phone's card does.
- **The best-seats card in the tablet's side panel** is there while the cart is empty, as on a phone and on the web. The first ticket takes its place, so the tickets have its room.
- **For your own styles:** the seat card is up to 330 wide (`confirmCardMaxWidth`, was 310) and a ticket type at least 44 tall (`confirmTierHeight`, was 38). `confirmBandHeight` has no effect any more, because the card has no band. `confirmIdentityHeight` is the least height of its first lines.
- **Cart lines that say the whole place.** The first line is the category's dot and the section's name, which wraps where it is long. Under it stand "Row D · Seat 6", the price and the ×, so the seat number is never cut. The line read "D · 6 · Stalls" and was cut on a narrow phone. A table, a whole suite and a standing area take the same two lines, and a standing area shows its name and how many tickets it holds. A ticket type the buyer chose ends the line. A card is at least 58 tall (`cartCardMinHeight`, was 52).
- **Lighter buttons on the map.** The round buttons and the Map/3D control are white, or raised dark on a dark map, with a soft shadow and no dark outline. They were grey with an outline. The buttons are 40 across (`mapControlSize` and `accessibilityControlSize`, were 36), and a button with nothing to do is faded as a whole. Where the phone asks for more contrast the outline is there, in the text colour. The button for the whole venue shows the corners of a frame.
- **One small level button on a phone.** A venue with levels has a button in the map's lower corner with the name of the level, for example "All levels", and a press opens the list. The wide strip across the top of the map is gone, so the venue has that room. `showFloorStrip: true` in `SeatLayerPickerChromeOptions` puts the strip back. A tablet keeps the strip in its side panel, and your own `floorStrip` builder is drawn as before. The button takes `floorStripStyle`. `SeatLayerPickerFloorSelector` in your own layout is this button too, and its list now offers all levels at once.
- **The picker keeps your light or dark look in 3D.** The header, the cart row with its button, the Map/3D control and the device's status bar turned dark in the 3D venue. They now stay as they are over the map, and the price chips stay as well. The scene's own controls keep their dark glass. The ones at its foot step aside while a seat card asks, and the card takes their place; in a layout of your own, pass `cardAsking` to `SeatLayerVenue3D`.
- **"All levels"** names the view of all levels at once, in all 43 languages, as on the web. It read "All floors" (`allFloors`).

**Fixed**

- **The 3D venue asks on a tablet too.** A seat tapped in the 3D venue on the wide layout showed no card, and the scene stopped answering touches. It now gets the seat card at the foot of the scene, for adding and for removing. The questions about a standing area and about a table's guests are asked in 3D as well, on phones and tablets. The scene keeps its colours behind all of them.
- **A seat that was cancelled asks again.** After Cancel, the next tap on the same seat could put it in the cart without the card. Every new tap on a seat now opens its card, also in a layout of your own with `SeatLayerConfirmCard`.
- **A Cancel that the page refuses keeps the card open.** The card closed and the seat stayed in the cart.
- **The tickets in the tablet's side panel** stand in line with the rest of the panel, with a small gap over them. They touched its edges.
- **`onSeatSelected` names the ticket type the buyer chose.** After another type was chosen on the seat card it got the seat with its first type and that type's price. A confirm card's `onConfirm` in your own layout gets the same seat.
- **`onSeatSelected` hears the wide layout too.** On a tablet a seat added from the seat card did not call it.
- **Screen readers read the seat card in order:** the seat, its price and its category, then the ticket types and the answers. "Add seat", "Remove seat" and the buttons in the 3D venue are announced as buttons, and a ticket type is said once. On a tablet the card was read between two parts of the side panel.
- **The 3D venue on a narrow phone** always shows the whole seat, for example "Golden Circle · Row B · Seat 4", and keeps all its buttons on the screen at a large text size. The seat was cut and the last button was pushed off the edge.
- **Large text in the tablet's side panel.** The checkout button and the best-seats button show all their words on two lines. They were cut. Above a text size of 1.3 the prices and the tickets scroll together, because the tickets had no room left.
- **The buttons under the question for a table's guests or a standing area** stand one over the other at a large text size, where a long word broke in the middle.
- **Places without a number are no longer called "free entry"** in 17 languages, where the words said that the tickets cost nothing. In Italian they read "Posti non numerati" (`generalAdmission`).
- **Hungarian speaks to the buyer formally,** in the picker as on the map.
- The stated minimums are now Flutter 3.27 and Dart 3.6, the floor `webview_flutter` ^4.13.0 already needed. The README said Flutter 3.19 and Dart 3.4, which `pub get` could never resolve.

## 0.16.0

**Changed**

- **Map 1.2.0** (was 1.0.9). A Season opened with an `initialOperationId` that this buyer session may not read (another session's hold, for example after your token server made a new session, or an unknown id) opens with nothing held, and the controller's `onError` gets a `SeatLayerError` with code `season_operation_not_found`, so your app can forget the kept id. With 1.0.9 the page failed to load and the Season showed its failure card. The other session's hold is not released: it runs out on its own clock. A second tap on a whole or party table in the cart opens the Remove card, as it does for a seat: the card names the table and its guests ("Guests 2 | Table T3"). Cancel keeps the table and its guest count; Remove takes the whole table out. With 1.0.9 the table left the cart with no question. The map also names `seat-focus-point-v1` and reports `picker.focusPoint`, which the next two lines use.
- **The clear circle behind the seat card stays on its seat.** With a page that names `seat-focus-point-v1`, the page reports where the card's seat is on every camera frame (`picker.focusPoint`), and the circle is drawn there. It was placed from the last snapshot plus the card's own pans, so a move the page made by itself, such as keeping the seat above the card after a resize, left the circle where the seat had been or rows above it. An older page places it as before.
- **The card that asks to remove a seat has its clear circle.** A second tap on a seat in the cart reports the seat without where it is drawn, so that card stood over flat glass. The circle now takes the seat's place from the selection, and on a page that names `seat-focus-point-v1` it follows the page's reports, as the add card's does.
- **The seat card's answers fit at any text size.** `Cancel` takes the width its word needs where 34% of the row is too little, so a long word, such as "Abbrechen" at a large text size, is no longer cut short. The primary answer takes the rest and may shrink its word to 70%. Where even that does not fit, the answers stack: the primary answer on top at full width, then `Cancel` with the 3D square in front of it.
- **A seat card with many notes leaves its seat in view.** Over the map the card is at most what the map leaves under its top controls, less a strip of two hit targets (88) for the seat the map frames there. Past that its notes and price choices scroll, and one note always shows whole. The seat's name, its price band, the photograph and the answers stay put. `SeatLayerConfirmCard` takes `maxHeight` for a layout of your own; without it or the picker's map the card keeps its bound of 72% of the screen.
- **The example app reads Kurdish left to right.** The picker takes its direction from the app around it, and the example counted `ku` as right to left, mirroring Kurdish, which the picker speaks in Latin script. The example now lays out right to left only Arabic, Persian and Hebrew, as the web does.
- **A party table in the cart names its party.** Asked about again from the cart, the seat card reads "Guests 3", the number of guests the buyer chose, where it read the table's range, "Guests 2–6". Everywhere else, before the buyer chooses and in the 3D view's caption, a party table keeps its range.

## 0.15.1

**Changed**

- **Map 1.0.9** (was 1.0.8). On a phone held upright the level buttons show short codes, 2, 1, G and All, so they take less room; screen readers keep the full names, and a phone held sideways keeps the long labels. A Season hold reopened for the buyer who placed it lists its seats in the cart, where it said "No seats selected".

## 0.15.0

**Added**

- **Connection status on the map,** with a page that names `connection-state-v1`: "You’re offline" three seconds after the line goes, "Updating…" while it comes back and "Back online" for a moment once the seats are read again. It stands on the map's top line after the test badge, short of the Map/3D control, and goes under them, the map's full width, when its words do not fit beside them. With seats held it adds "Your seats are still held." until the clock reaches 0:00. It takes no touches. The page's state is `SeatLayerConnectionState`, and what the picker says is `SeatLayerPickerController.connectionShown`. An older page draws nothing new.
- **Android apps need `ACCESS_NETWORK_STATE`** in their manifest for the map to say "You’re offline": without it the web view never learns the phone went offline, and the map only says "Updating…". The example app now asks for it.
- **Opening without a connection** shows "You’re offline" with a sign, "Check your connection and try again." and "Try again", and tries again by itself after 10 and 20 seconds, then every 30, while the app is in front. The run and Season pickers do the same for a page that could not load.
- **The page's line to the server on every controller:** `connection` and `onConnection` on `SeatLayerController`, `SeatLayerRunController` and `SeatLayerSeasonController`, from a page that names `connection-state-v1`. On a run or a Season the page draws its own status over its map.
- **Seven new strings** in every language the picker speaks: `offline`, `backOnline`, `stillHeld`, `updating`, `takingLonger`, `loadingTakingLonger`, `couldNotReachCheckout`.
- **Two new strings** for a table booked as one, with a default in every language the picker speaks: `guestsWord`, `tableWord`.

**Changed**

- **A press without an answer** is told in the small amber message by the button, "Check your connection and try again.", where it was the red line; the red line stays for refusals. A server fault on the way to checkout says "Couldn’t reach checkout." with "Try again", which runs your checkout again. From 10 seconds into a hold without an answer the message says "This is taking longer than usual. Please wait…".
- **While the connection is down** a hold clock that reaches 0:00 stays at 0:00, grey, until the server has said what happened to the seats, on the event, run and Season pickers.
- **A slow opening** says "The seat map is taking longer to load. Please wait…" from 8 seconds. A page whose server failed says "The seat map didn’t load" without the line about the buyer's connection.
- **A table booked as one, on the seat card,** says how many guests it takes and its name: "Gallery · Guests 4 · Table T2", or "Guests 2–6" where the buyer chooses how many. It read "Row T2 · Seat T2". The table's name shows with or without a section, and the 3D view's caption names the table the same way. The words are new strings, `SeatLayerPickerStrings.guestsWord` and `tableWord`, translated in every language the picker speaks.
- **Map 1.0.8** (was 1.0.4). A standing area's line in the cart reads the area's name, for example "Floor", where it showed an internal label. A standing area keeps its "N left" count after a theme or language switch, where it showed its capacity. On a phone the level stack no longer narrows the whole map: the venue fits the full width above it, or beside it when it is too tall, and the stack never covers seats. When the accessibility filter takes the map to another level, the level stack marks that level. `selectObjects` with a seat on a level that is not drawn returns that seat and puts it in the cart at once. A whole or party table's `screenPoint` is the middle of its chairs, so the seat card sits on the table. The page names `connection-state-v1`, so the connection status, the offline panel and the button's messages above are on. A standing-area hold made while seats or tables were selected no longer says "Seat T3 was just taken by another buyer." for the buyer's own seats the moment the hold lands; a seat another buyer takes later is still reported. On the run and Season pages in a right-to-left language, the test badge, the connection status and the Map/3D control take the mirrored corners of the top row. On a map 640 wide or more, "+" stays on until the seat numbers show, and screen readers name the map's ⓘ buttons and display disc in the page's language.

**Fixed**

- **The open cart list on a phone held sideways** leaves the map its top line, so the test badge and the Map/3D control stay whole, and the list scrolls in the room left. The map was 38 points tall or less, with Map/3D cut, and at text 1.3 and 2.0 it was gone.
- **Small controls on a phone** answer presses on 44 points across them, each way: Close, the price chips, the halves of the Map/3D control and the map's discs. Each is drawn at its size and in its place as before; a press beside one, on nothing else, is that control's. They answered only on themselves, 28 to 42 points on their short side.
- **The header for a screen reader:** the event's name is a heading, and Close a button of its own. The two were one button to a screen reader, so a double tap on the name would close the picker.
- **A table booked as one, in the cart,** is named once: "Table T2", with "Guests 4" under it, as the web's cart reads it. Its line read "T2 · T2".
- **A refused action's notice on a phone at a large text size** stands whole wherever the screen has room for it, the open list giving way first, where its words scrolled past 15 per cent of the screen's height. At text 1.3 and 2.0 only part of the sentence showed until it was scrolled, upright and sideways. Its words scroll only where the whole notice would leave the map less than its top line.

## 0.14.0 (2026-11-26)

**Changed**

- **Map 1.0.4** (was 1.0.3). On a run and on a Season's single dates, a seat free on only some of the dates is half-coloured and can be booked for those dates, where the map said "Sold out" or the seat was grey. A hold the server never answers ends after 40 seconds with "Check your connection and try again." What else changed on the map is in the [changelog](https://docs.seatlayer.io/changelog/).
- **Levels on a phone:** held sideways, the pill of levels stands on the map's top line, between the test badge and the Map/3D control, where all three fit; where they do not, it stands under them, as upright. It keeps the map's margin on both sides and scrolls inside its own ends. The chosen level comes into view by itself, when the pill is first drawn and when the level changes, without motion where the system asks for less of it.
- **The cart on a phone** is one row: a circle that opens the list, the count and the total with the seats under them, and the button. It was a block of three rows with a handle on its edge, so the map is about 40 to 70 points taller. The words open the list as the circle does, a new seat closes it, and where the button's own words do not fit two lines it goes under the words. Under the row stands the phone's own strip alone, or 10 points where there is none. `sheetHandleWidth`, `sheetHandleHeight`, `sheetHandleOverhang` and `sheetHeadHeight` on the layout are still accepted and have no effect.
- **The seats on that row** are named as the map names them: the section once, then row and seat, "Dress Circle · C-6, C-7".
- **When nothing is left to sell** the button says "Select seats" and is off, where it opened a form that could find nothing.
- **Amounts (behaviour change)** are written as the map beside them writes them, in the language of `SeatLayerConfiguration.locale`, English when none is given: `$1,250.50`, `1.250,50 €`, `KWD 12.625`, `¥1,200`. They had no thousands mark, two decimals in every currency, and English marks in every language. Whole English amounts below 1,000 in euro, dollar, pound, rupee, yen, yuan and won are unchanged. A `formatter` of your own is used as before.
- **Test badge:** a tap on it does nothing, where it opened a sentence. `SeatLayerPickerStrings.testModeExplained` is still accepted and is drawn nowhere.
- **The map's +** stays in its place and dims on a phone when there is nothing more to zoom in to, where it left a gap.
- **Longer waits:** the page may take 45 seconds to be ready (was 30; `handshakeTimeout`), and a call that can place a hold waits 45 seconds (was 15). The page itself waits up to 40 seconds for the server, so a hold that worked could be called failed. A longer `commandTimeout` of your own is kept.
- **Under the seat card** the map is darkened, a little more than before, and no longer blurred. The seat and the seats around it stay clear.

**Fixed**

- **The Map/3D control at a large text size:** its words stand whole in the control. At text 2.0 the bottom of "Map" was cut off; from about 2.5 the words are drawn as large as the control allows.
- **The header's mark at a large text size:** the event's first letter stays inside its square. At text 2.0 it ran out of the bottom of the square.
- **The 3D view's caption** names the row and the seat in the buyer's language, with the words the seat card uses. It said "Row" and "Seat" in English in every language.
- **Arabic and Hebrew:** the toast, the lapsed-seats line, the hold-ending and booked states, the note under an accessibility row and the Row and Seat fields of the seat card keep their wider side at the start of the line, on the right. They kept it on the left.
- **The accessibility sheet on a phone held sideways:** everything under its title scrolls as one, so every row can be reached and pressed. Only the list of needs scrolled, in a window of 21 to 48 points, half a row.
- **After sales close,** a buyer who holds seats can still continue to checkout; the button was off. With no seats held the row says "Sales are closed" with the event's date and has no button.
- **The open cart on a short screen** gives way to what stands over the map.
- **"Release and change seats"** under a refused action stands whole under the words, and the words scroll; it was cut off on every phone. Where the cart's list is open on a small phone, the list gives way to it.
- **Light or dark while the page loads:** a phone that turned light or dark while the page loaded made best seats, holding, checkout and the map's fit wait up to 15 seconds. They go to the page as soon as it is ready.
- **A map that did not load:** the failure view with Try again opens when the page answers ready without a map, where an empty picker stood, and at once when the server answers the page with an HTTP error, where it took the whole wait.
- **Standing areas and boxes** offer only amounts the page accepts. A box is sold as all its places, or as a party inside its range; with the wheelchair filter on, an area offers its wheelchair places. A tap on an area with nothing to offer opens nothing. New on `GAArea`: `bookingMode`, `minOccupancy`, `maxOccupancy`, `wheelchairPlaces` and `wheelchairAvailable`.
- **When the page refuses standing places (behaviour change):** the prompt stays and the bar says "One or more seats were just taken. Please pick again." It closed as if the places were held. `setGeneralAdmissionQuantity` now completes with an error, `hold_unavailable`, for such a refusal.
- **The standing and table prompts on a short map,** a phone held sideways or a large text size: they scroll, and open with the number and the buttons in sight. The buttons were cut off.
- **When the buyer's access to the seats has run out, is paused or is revoked,** the picker says so with "Refresh" or "Try again", where the failed-to-load view was drawn. An app with its own `builders.error` is asked for these as before.
- **A booked hold is told once:** `onBooked` and "You're all set" came a second time, over a new cart, when `markBooked` was called again for a hold already booked, as a retry or a late webhook does.
- **A hold handed to checkout, when the page is loaded again** by a changed setting such as the language, or by `retry()`: the new page takes it up again. The picker stood empty while your checkout held the seats.
- **iPhone, the system ends the page (low memory):** the map comes back by itself once the app is in front, in the event picker, a Season and a run. A hold handed to checkout and a hold the picker was opened on are taken up again. A Season or run asks for its hold too and gets it when your app gives the page the same buyer token again; without a token the page starts a new buyer session, and the seats stay held until their time is up. A third time within a minute the failure view opens, with Try again. A blank map stood there, and a Season could not be closed. A bare `SeatLayerView` reports `sl_transport` on `onError`.
- **A Season closed while no page is up, with seats held (behaviour change):** `onClose` receives `kept` and the hold's operation id. It received `closed`.
- **Try again on a page that had loaded** brings one that works. The new page was cut off as the old one left.
- **The spotlight on the seat a card asks about** stands on the seat. On a map at its edge, which could not move that far, it stood up to 120 points above it. Its clear part is round and as large as the design draws it; it was twice as large, with square edges in it. The card always named the right seat.
- **A Season or run picker mounted without its route, held sideways,** stays clear of the camera cutout.

## 0.13.1 (2026-11-26)

**Fixed**

- **`onBooked` and "You're all set" (behaviour change)** come only when the page says the hold is booked, which it does after your server has booked and you call `markBooked`. They also came when the handed-off hold left the map for another reason: the page was loaded again by a changed setting such as the language, you rejected the checkout, or the hold was lost on the server. The buyer then read that their tickets were confirmed, and nothing was booked. Take a sale from your own server, never from `onBooked`. A hold is told once: a second `markBooked` for it, after the buyer started another cart, no longer calls `onBooked` again or opens the booked screen over that cart.
- **The first 15 seconds:** best seats, holding, checkout and the map's fit waited up to 15 seconds after the picker opened. They go to the page as soon as it is ready. `setMapInteractionEnabled` called before that is told to the page once it is ready.
- **`buyerAccessTokenProvider` written inline in `build` (behaviour change),** as the README shows it: a rebuild no longer loads the page again, which emptied the picker and left seats held. The newest function is asked for the next token. An app that gave another provider on purpose, to start over for another buyer, now gives the picker another `key` too.

## 0.13.0 (2026-11-25)

**New**

- **Season picker:** `SeatLayerSeasonPicker` and `showSeatLayerSeasonPicker` open a Season: packages, map and cart under the event picker's header, with the Season's name, the club's mark and the hold clock. `onContinue` gives your server the hold to book. On Close or system Back the page asks the buyer first, and `onClose` receives the answer. `SeatLayerSeasonController`, `SeatLayerSeasonConfiguration` and `SeatLayerSeasonView` are there for a layout of your own; the page leaves the Season's name and the hold clock to your bar.
- **Run picker:** `SeatLayerRunPicker` and `showSeatLayerRunPicker` open a run, a few performances sold to one buyer as one hold, under the same header. `onContinue` gives your server a hold without prices, to price and book. Close and system Back release seats that were not handed off. It stays light or dark as it opened. `SeatLayerRunController`, `SeatLayerRunConfiguration` and `SeatLayerRunView` are there for a layout of your own.
- **`SeatLayerPickerController.markBooked({holdId})`:** call it after your server has booked. The map shows the seats booked, the clock stops, the hold is never released, and the booked screen opens at once. It is false, and changes nothing, for another hold or no hold.
- **Per-seat prices:** `SeatLayerPickerPricing.objects`, by seat or table label, with `SeatLayerSeatPricing(price)` or `SeatLayerSeatPricing.tiers({...})`. A seat's own price wins over its category's.
- **Seat levels:** `SelectedSeat.floorId` and `SelectedSeat.levelName`, on charts with two or more levels.
- **3D options:** `SeatLayerPickerOptions.enable3DCrowd` (default true) and `touchNavigation3D` (`.map` or `.classic`).
- **Telemetry:** `SeatLayerConfiguration.telemetry: false` stops the map page sending SeatLayer its load and error reports. `onChartLoad` still fires.
- **Languages:** 77 more picker strings are translated and `SeatLayerPickerStrings.forLocale` covers 43 locales (was 37), adding Hindi, Indonesian, Korean, Malay, Thai and Vietnamese. Counted sentences use every plural form a language has. `nb` resolves to Norwegian. Strings without a translation yet stay English.
- **Wide header date:** `SeatLayerPickerEventDetails.startsAtLabel`; when it is present, the wide header's second line reads "date · venue".

**Changed**

- **Map 1.0.3** (was 0.101.0). A venue with several levels opens on its lowest level, and the map's loads, holds and releases are tried again when the server is busy. Moving the map over a standing area no longer opens its number, and the outermost seats are drawn whole. What else changed on the map is in the [changelog](https://docs.seatlayer.io/changelog/).
- **3D touch (behaviour change):** one finger moves the view, a pinch zooms, a two-finger twist turns the venue and a two-finger drag tilts it. The Rotate / Move pair is drawn only with `touchNavigation3D: SeatLayer3DTouchNavigation.classic`, which also keeps the earlier gestures. The pair now has labels, "Rotate venue" and "Move venue", or icons where the labels do not fit.
- **The ink on a brand colour (behaviour change):** an organizer's own ink is used where it reads at 3:1 on the accent; otherwise white where white reads at 3:1; otherwise `#1A1200` instead of black. An `onAccent` you pass is used exactly.
- **When the map does not load (behaviour change):** the buyer no longer sees the error's own message, only "The seat map didn’t load", "Check your connection and try again." and Try again. The error still reaches `onError`. A sentence you pass as `SeatLayerPickerErrorView.standalone(message:)` or `errorMessage` is still drawn when it differs from the title.
- **When something is refused (behaviour change):** the bar no longer shows the error's code and message. It says what the web picker says, in the buyer's language: "One or more seats were just taken. Please pick again.", "Check your connection and try again.", "That ticket type is sold out. Try another ticket type." and so on. The error is still in `SeatLayerPickerState.error` and on the call you awaited, unchanged. Where trying again cannot help (a wrong call, an older page) it says "Tickets can’t be booked here right now."; any other failure, an exception your `onCheckout` throws and a code the SDK does not know say "Check your connection and try again." New strings: `labelNoLongerAvailable`, `labelsNoLongerAvailable`, `couldNotFindSeatsTogether`, `ticketTypeSoldOut`, `seatsNoLongerAvailableTryAnother`, `companionPairRequired`, `ticketOptionNotApplicable`, `couldNotRemoveLabel`, `maintenancePaused`, `maintenancePausedShortly`, `guestsOnly`, `guestChoiceClosed`, `tooManyAttempts`, `seatHeldForRenewal`, `seatUnavailable`, `eventUnavailable`, `savedSeatsNotRestored`, `maxTicketsForOrder`, `maxOneTicketForOrder`.
- **No "Powered by SeatLayer"** under the checkout button. `SeatLayerPickerAttribution` is deprecated and draws nothing. On a phone with no safe area at its foot, the button keeps 12 points from the edge.
- **Sold-out prices** stay on the price rail, struck through and greyed, and can still be tapped to clear a filter.
- **Checkout button:** "Securing your seats…" and "Seats secured. Opening checkout…" are drawn without a spinner. If you set `openingCheckout` and not `seatsSecuredOpeningCheckout`, your wording is still drawn. `SeatLayerCheckoutCtaState.busyInWords` marks these states when you rebuild one with your own label.
- **Levels (behaviour change):** one level selector on a venue with several levels. The list at the map's bottom corner is no longer drawn beside the level chips, only where they are not; an app that wants both places `SeatLayerPickerFloorSelector` itself. The touch area of a level's chip is 44 points high.
- **Test mode:** a tap on the test badge says "Bookings here are not real and no card is charged". Its screen-reader name is "Test mode · books nothing".
- **Accessibility sheet:** the two map switches come first, then "SHOW SEATS FOR". A long name wraps and its row grows; it is never cut. `showSeatsFor` is drawn as written, no longer upper-cased.
- **English wording:**
  - "Adjust seat selection" (was "Adjust your selection")
  - "8 seats left" (was "Only 8 left")
  - "Live captions" (was "Mobility cart")
  - "Your hold expired and the seats were released. Pick again."
  - "More time added. Your seats are still held."
  - "Couldn’t add more time. Please head to checkout now."
  - "✓ 3 secured · €285. You won’t be charged yet"
  - "Drag to rotate the venue" and "Drag to move the venue"
- **New strings:** words that were fixed in English now come from `SeatLayerPickerStrings`: `orbitMode`, `panMode`, `showSeatsFor`, `dismissError`, `backToSeatMap`, `openInteractive3dVenue`, `floorWord`, `totalWord`, `ticketWord`, `ticketPrices`, `yourSeats`, `activeFilters`, `accessibilityFiltersActive`. The seat card's screen-reader line says "Place", not "PLACE".
- **Wide layout (tablets):**
  - The side panel has "Ticket prices" and "Your seats" headings, and lists one row per ticket type instead of the chips. A row filters the map; a second tap clears it.
  - The panel ends with the ticket count and total over one full-width button: "Hold seats & checkout", then "Continue to checkout" once the seats are held. If you changed `continueWord` for the wide layout, change `holdAndCheckout` instead. `SeatLayerPickerCheckoutBar` is still public.
  - The map's controls stand at the bottom end: back to the venue, Map / 3D, Rotate / Move, display options, `+`, `−`. Tests that find them by position see the new order.
  - The colour-blind toggle is in the display options. `SeatLayerPickerChromeOptions(showColorblindControl: true)` keeps the separate one.
  - Display options open beside their control, so the map stays in view.
  - While the map loads, the panel shows placeholder bars.
  - The seat card's button says "Add seat", as on a phone, and its labels are drawn as your strings give them.
- `SeatLayerPickerHoldCountdown` is now a `StatelessWidget`; its constructor and look are unchanged.

**Fixed**

- **A phone held sideways** keeps the phone layout and opens full screen; the dialog and the wide layout need a tablet (shortest side 600 or more). The seat card, the loading view and the map's controls fit its short map, and the prices, map controls and cart stay clear of the camera cutout. `SeatLayerPickerMapControls.topInset` keeps the controls under top chrome of your own.
- **Right to left:** the map's controls, the header's padding and the wide panel's divider follow the reading direction. The venue itself never mirrors.
- **The folded cart line** names a seat as its card does, section, row and seat, where the chart gives the row a name of its own. It showed the row's code.
- **When the map does not load**, nothing of the page shows through the message.

## 0.12.0 (2026-09-25)

Runtime pin 0.101.0. No Dart API changes; the map inside the picker is newer.

- **3D moves like a venue:** at the overview a drag turns the venue, and the near side follows your finger. Zoomed in, a drag moves you, and a two-finger twist turns.
- **Seat card on the view:** a seat's card opens on the view from that seat.
- **Your seat:** after you pick, a figure sits in your seat under a spotlight.
- **Section tags** carry the category colour and a free wheelchair-space count. **Gates** are signed, with an arrow on the ground.
- **Prices:** when the app sends its own prices, the seat card shows them, the same as the price list.

## 0.11.0 (2026-09-25)

Runtime pin 0.100.0. No Dart API changes; the map inside the picker is newer.

- **3D on a phone:** the first tap zooms to the seats, and a second tap picks one.
- **Seat types in 3D:** wheelchair, companion, access, limited-view and premium seats show their icon, as in 2D.
- **Arena venues:** floors stay level, straight banks stand as one tier, and floor seats face the stage.
- Picking a seat no longer moves the camera.

## 0.10.0 (2026-09-24)

Runtime pin 0.99.0, the first runtime with `host-pricing-v1`.

- **Host prices reach the map.** `SeatLayerPickerOptions.pricing.categories`
  was declared but never sent, so a host that sells from its own catalogue
  saw the chart's prices on the rail, the seat card and the cart. The picker
  now boots the runtime with them (`init.config.pricing`) and
  `SeatLayerPickerController.setPricing` changes them without a reload.
  Needs a runtime advertising `host-pricing-v1`; an older one keeps the
  chart's prices. Display only — the hold is still priced by SeatLayer.
- **Runtime pin 0.99.0** (was 0.84.1): the section overview, seat rendering
  and row labels of the current web picker, the maintenance-pause message,
  seats added after checkout listed in the runtime's own snapshot, host
  pricing, and a seat card that no longer freezes 3D drag and pinch. The
  bridge protocol range is unchanged (1–2).
- **A sold-out accessibility filter can still be turned off.** A provision
  whose count reached zero went dark even while its switch was on, which
  trapped the buyer holding the last space on a filtered map.
- **Tapping a cart card no longer closes the sheet.** The map still goes to
  the seat, in the room the open sheet leaves it, so a buyer can check one
  seat after another without reopening the cart each time.

## 0.9.1

Runtime pin 0.84.1. The phone picker follows the web picker's post-0.84.0
round.

- **The add lands before anything else moves.** After "Add seat" the chip
  flies from the seat to the footer; the count and total swell (1.3×, with a
  blink of the accent) when the chip lands, and only then does the map pull
  back from its lift. The sheet handle is hidden while a confirm card is up.
- **Accessibility rows read label · ⓘ · count · switch.** The ⓘ sits right
  after the words it explains, the count keeps its own column, and a 12pt gap
  holds it clear of the switch. Tapping anywhere on a row toggles it.
- **The best-seats card explains itself behind a ⓘ** beside its title —
  "Closest available group, chosen instantly." — in all 37 locales.
- **A retired "+" keeps its slot** so the accessibility disc above it never
  moves under the thumb.
- **Tapping a cart card takes the map to that seat** and, on the phone, steps
  the sheet down so the map is what the buyer sees. The × and the eye still do
  their own jobs.
- **No section dock bar by default on any width.** `showDockBar: true` brings
  it back for a host that wants it.
- **Seats added after checkout now count.** Back from checkout with the hold
  still running, a newly added seat joins the cart at once — the runtime's
  snapshot used to list only the held seats — and "Continue" replaces the hold
  with every seat instead of refusing with "Your seats are already in
  checkout". Works on runtime 0.84.0 through the picker's own cart; the
  runtime-side change that lists those seats in its own snapshot is on the
  runtime's main branch and is not yet in a published runtime (0.84.1 does
  not carry it).

## 0.9.0

Runtime pin 0.84.0. The phone picker follows the web picker's latest phone
layout item by item, and the runtime now tells native chrome when the camera
is at the whole-venue pose and at the zoom ceiling.

- **The bottom sheet is one surface with a footer block.** A pill handle
  straddles its top edge over the map; collapsed, the sheet is the total line
  and the button alone, and the cards wait behind the handle. Open, the cart
  shows one card per ticket, capped at three cards and a sliver of the fourth
  before it scrolls inside its box; the total line reads "No seats selected"
  or "N tickets · total"; an empty cart offers a full-width "Find best
  seats". The "From €X" line is gone. A seat the card is still asking about
  is not listed until the buyer adds it, and while a card is open the footer
  keeps its button, disabled, rather than turning into a sentence.
- **Three map controls on the phone.** "+", "−" and "Show whole venue" are
  always drawn and dim only at their limit: "+" at maximum zoom, the other
  two at the exact whole-venue pose, read from the runtime's `atVenueFit`
  and `canZoomIn` snapshot fields (older runtimes fall back to
  `canZoomOut`). A disabled disc keeps its ground in both themes: the glyph
  and ring step back and the shadow goes. The accessibility disc matches the
  other three in size.
- **Seat notes on every popup.** The seat card lists every attribute the
  seat carries as full-width bands under the category band, in a fixed
  order: accommodation types, the wheelchair provision, restricted view,
  obstructed view, premium seat, then the organizer's note. Twelve shared
  accommodation glyphs replace platform icons; amber and gold tones come
  from the theme (`warnText`, `premiumText`) and meet 4.5:1 in both
  themes. The cart card says the same notes once, in words.
- **The accessibility control heads the map's control column** on phone and
  wide, above "+", instead of sitting alone in the bottom-left corner. Its
  menu is bounded to the screen and scrolls inside, with one line per
  accommodation and the longer explanation behind an ⓘ; rows carry the
  shared glyphs and a sold-out provision shows 0. The legend closes with one
  grey "Not available" key. The wide layout no longer drew the control
  twice.
- **The wide layout's fit-to-screen button is gone**; the 3D "Fit" chip and
  the phone's whole-venue disc are the two fit affordances, both saying
  "Show whole venue". The best-seats card carries a one-line "Find seats
  together" title.
- **The collapsed footer says which seats.** Under "N tickets" a muted line
  lists the seats held, and tapping it opens the cards. The phone map keeps
  two discs, "+" and "Show whole venue"; the whole-venue disc is always live,
  so a pinched camera can always be brought home, and pinching steps out. The disc column
  fades out while a seat card asks. The phone price rail carries prices
  alone. The accessibility sheet is one aligned list: fixed rows with
  hairlines, counts in their own column, the two map switches under a
  "View" heading.
- **The sheet handle is a disc on the line (web 0.84.0).** A white disc,
  lifted by its own shadow, sits half over the map and half in the sheet with
  no hairline under it; the head strip under it and the footer's paddings are
  tighter, so the collapsed sheet is shorter. "+" retires once the buyer is
  among the seats or at the zoom ceiling instead of dimming: a disc that does
  nothing read as a broken map. Cart cards use 15pt names and amounts over a
  13pt position line, and the phone's disc tint is lighter in the light
  theme.
- **The seat card's spotlight follows the seat** through the lift that pans
  the map out from under the card; it used to sit one lift band below.
- **No card over an unavailable seat.** A sold seat, one not for sale, or
  one another buyer holds never raises the seat card.
- New strings — `fitWholeVenue`, `notAvailable`, `organizerNote`,
  `emptyWheelchairSpace`, `accessiblePhysicalSeat`, `noSeatsSelected`,
  `findBestSeatsCta`, `findSeatsTogether` — carry the runtime's translation in all 37 locales.

Breaking: `SeatLayerPickerStrings.accessNoneLeft` is removed (use
`notAvailable`); `SeatLayerPeekLine`, `peekLine`, `fromPriceText`,
`totalText` and `showPrices` are removed from the checkout call to action;
the dense phone ticket list and its layout tokens are removed.

## 0.8.0

Runtime pin 0.80.3. The phone picker now matches the web picker's phone
layout item by item, and three of the differences needed the runtime to grow
a command each; all three are gated on the runtime's `hello` command table
and change nothing on an older runtime.

- **The tapped seat is the candidate.** The seat a card is asking about is
  painted the way the web paints it — thick double ring, halo, neighbours
  paled — and the paint clears with the card (`picker.setSelectionFocus`).
- **The map pans out from under the seat card.** The card is a fixed bottom
  sheet, and the map is lifted so the seat rests at a constant fraction of
  the band above it, at unchanged zoom, then put back when the card leaves
  unless the buyer moved the map in between (`picker.frameSeat`). The
  sheet's band is no longer reported as a viewport inset on a runtime that
  can pan; an older runtime keeps the inset and its re-frame.
- **Chrome over the map is guarded by the runtime.** On iOS 26 a tap on a
  native control drawn over the map reached the web view as well, whatever
  the platform-view gesture boundary decided — the zoom disc selected the
  seat under it, Add seat raised a second card, the accessibility sheet's
  scrim stepped the camera out. Every control on the map, the raised card
  and any sheet or dialog over the page now report their rectangles
  (`picker.setBlockedRegions`), the runtime swallows any touch that starts
  inside one, and a rectangle keeps guarding for a moment after its control
  has gone.
- A second tap on a carted seat raises the card in its **Remove** state
  instead of dropping the seat in silence (`seat.retap`, runtime 0.80.1+) —
  including a seat already under a hold, which used to be released without a
  question (runtime 0.80.3+).
- The hold countdown lives in the header pill for as long as the hold does;
  the collapsed cart's Continue pill no longer carries a clock.
- The phone's corner zoom disc reads `+` at the whole venue and `−` once a
  section is framed, in the same slot; the dimmed `−` at home is gone.
- The card's answer scales down before it truncates; "Remove seat" fits on
  a 390 pt phone.
- Phone layout decisions carried over from the web round: no section dock,
  no hold-extend prompt, one stepped `−` control (fit-to-screen wide only),
  the accessibility sheet's switches apply live with no Apply button, "All
  prices" from inside a section frames the whole venue, cart removal is
  silent, the session-refresh and hold-lapse states each carry an action,
  and the spotlight scrim behind the card.
- A buyer back from checkout who tries to change their seats sees "Your
  seats are already in checkout" with a "Release and change seats" action,
  instead of the bridge's own `hold_owned_by_host` sentence; a second hold on
  a picker-owned one says "Your seats are already held". Five new strings,
  English until the runtime dictionaries carry them.
- `PickerViewportReport` is now `PickerCoalescedReport<T>`; the old name
  remains as a typedef.

## 0.7.3

The seat card's category band prints the category and the price, and nothing
else. The remaining count is gone from it: beside the name it said nothing a
buyer choosing one seat could act on, and on a big category it pushed the price
into the card's edge. The count still belongs to the price legend, where
categories are compared, and to the section dock. The band is a little taller
for it — name 15, price 18 — with the price kept a full
`size.confirmBandPadTrailing` clear of the card's trailing edge.

The collapsed ticket bar shows the whole of its button. Its height is now
derived from the head it holds — one number, so nothing can clip the surface
shorter than the row inside it and cut the bottom off the button the bar exists
for. The chevron leaves the collapsed bar: the whole head has always been the
tap and the swipe, and the arrow only took width from that button. It stays on
the open sheet, where it is the way back down, and while it is gone the head
itself carries the toggle's name, expanded state and tap action, so a
screen-reader buyer still has exactly one named way into the cart. `Find seats`
and `Continue` are 48 pt at `radius.peekButton` with a 16 pt label, set against
the same 12 pt inset the summary starts at.

Tapping a seat that is already in the cart asks before it takes it back out. It
used to drop the seat in silence — the ring went, the cart emptied, the total
moved, and there was no card, no notice and nothing to undo it with. On a
runtime that reports the second tap, the seat stays selected and the same
confirm card comes up over it with `Remove seat` where `Add seat` was, in the
failure colour and carrying a cross rather than a tick. Cancel, the tap outside,
the downward drag and the platform's back gesture all keep the seat; only the
button takes it, down the same path the cart row's × uses. The seat keeps its
ticket, its line and its money the whole time the card is asking, because it is
still in the cart until the buyer answers.

`SeatLayerConfirmCard` takes a `mode:` (`SeatLayerConfirmCardMode.add` or
`.remove`) for hosts placing the card themselves, and the controller reports the
candidate as `seatAwaitingRemoval` with `dismissSeatRemoval()` to put the
question away. `strings.removeSeat` is new and is translated into all 37
locales the runtime ships.

`size.confirmBandLeftFontSize` and `SeatLayerSizeTokens.confirmBandLeftFontSize`
are removed — they measured a line the card no longer draws. `strings.seatsLeft`
stays; the dock still prints it.

The hosted runtime moves to `seatlayer-js@0.77.2`. Views load
`https://cdn.seatlayer.io/seatlayer-js@0.77.2/mobile.html`. One buyer-visible
change arrives with it and needs nothing from this SDK: on the overview, the
badge marking a section the buyer holds seats in now sits over those seats
rather than over the section's name. A name is placed to clear its neighbours,
so on a large stand it could end up a block away from a front-row pick and the
mark appeared to point at the wrong section.

The accessibility sheet's switches apply as they are flipped. `Apply filters`
is gone: a switch is already the action, and staging the flips behind a button
asked twice for one decision — a buyer who dragged the sheet away, the gesture
that closes every other sheet, got a map that had ignored everything they had
just done. The web menu has never had an apply step. The sheet stays open after
a toggle, so a buyer with more than one need can flip more than one row; its
drag handle and its scrim are the way out, and the count-as-jump still closes
it to hand the walk to the map.

Opening the sheet takes down an unanswered seat card. It used to come up over
one, leaving a dimmed question behind it that the buyer could neither read nor
answer while it still held the seat. The card is now cancelled first — the seat
given back exactly as an outside tap gives it back — so one decision surface
holds the screen at a time.

`strings.applyFilters` and `SeatLayerStringTokens.applyFilters` are removed;
nothing draws that label any more.

## 0.7.2

Removing a ticket now answers the press rather than the server. The line fades
and its × goes inert in the same frame, the `Ticket removed` / `Undo` bar is
offered straight away, and the row comes back if the removal fails.

The sheet stays usable while that runs. `picker.removeCartLine` re-holds the
rest of the cart on the server, which takes seconds on a real event; the
checkout call to action no longer greys through it. Pressing it during a
removal is safe — inventory mutations are serialised, so the handoff is sent
after the removal, against the cart the buyer can see.

When a line's own words change — a run's range shortening, its `2 × €25` going,
the sheet's `2 tickets` becoming `1 ticket` — only that cell cross-fades, and
nothing does under reduced motion.

A busy checkout button no longer overflows its own width: `Opening secure
checkout…` beside the spinner overran the sheet's book button while the host
was answering.

New design token `opacity.removing`, and a new
`SeatLayerPickerBusyAction.removingCartLine` — the one busy action that does
not block checkout.

## 0.7.1

`SeatLayerPickerOptions.showBookedOverlay` lets a host whose checkout ends on
a confirmation of its own keep the picker's "You're all set" screen down, so
the buyer is told once. It defaults to true, which is the web picker's
behaviour; `onBooked` fires either way.

## 0.7.0

The hosted runtime moves to `seatlayer-js@0.77.1`, which brings the camera
behaviour the picker had been standing in for. Views load
`https://cdn.seatlayer.io/seatlayer-js@0.77.1/mobile.html`.

Turning an accessibility filter on now flies to the matching spaces, and best
available lands on the seats it found — both inside the runtime, under reduced
motion too. The two interim moves this package made after those commands are
gone: no `picker.overview` after a filter, no section landing after a hold.

The count on the accessibility sheet becomes a jump. Where a provision has
free spaces, its "15 free" is a button: it turns that provision on, applies the
filter, closes the sheet and frames the first section holding one. A stepper
pill then sits beside the accessibility control on the map — `♿ 2 of 6 ›` —
and walks the rest, so the tour continues where the map is visible rather than
under a sheet that covers it. Both are withheld from a runtime that does not
advertise `accessibility-focus-v1`.

The section dock says how many of the seats left where the buyer is standing
match their filter (`· ♿ 2`), from the new `sections[].accessibleFree`. A
section the runtime did not count says nothing rather than zero.

New on `SeatLayerPickerSectionSummary`: `accessibleFree`. New public types:
`SeatLayerAccessibleStep`, `SeatLayerAccessibleTour`,
`SeatLayerPickerAccessibleStepper`, and the controller's
`focusNextAccessibleSection`, `focusAccessibilityFilter`,
`supportsAccessibilityFocus` and `supportsSectionAccessCounts`.

## 0.6.3

The toast band's action pill keeps a fixed 44-point hit box. Offered loose
height it centred itself in all of it, so with the cart sheet open the
"seat removed" toast filled the map.

## 0.6.2

Every seat the buyer taps is asked about. Once a hold existed — after the
first Add seat, or after a best-available pick — the confirm card stopped
appearing and later taps went straight into the cart. The seats a hold
arrives with (a resumed session, a best-available pick) are adopted as
answered when it appears; everything tapped after that gets the card, as on
the web.

Best available lands the map on the seats it found. The runtime's own arrival
does not yet cross the bridge, so the picker frames the section of the new
seats after the hold lands; the runtime will carry the full arrival in a
coming patch.

The "seat removed" bar with Undo is the picker's own toast rather than the
host app's Material messenger, so it dismisses on the picker's dwell on every
host.

## 0.6.1

The collapsed cart bar sits below its grabber. Since the bar's buttons grew to
44 points inside a 50-point head, the grabber painted in the head's top four
points ran under the button; the head now lifts its row by `size.peekClockLift`
whenever it is collapsed, not only while the pill carries the clock, so the
bar is 58 points at rest.

Applying an accessibility filter now shows where the spaces are. The runtime
lights the sections that still hold matching spaces and steps the rest back,
but its bridge command does not fly to them the way the web's own menu does,
so a filter that names a need is followed by the venue overview. This is an
interim until the runtime carries the flight over the bridge.

## 0.6.0

The seat card is louder and shorter on phones, matching the web buyer picker.

Section, row and seat sit in three equal centred cells at one size; only a
section name longer than six characters drops to the small wrapping type, so a
numbered section like `209` reads as one line of equals with the row and the
seat. The category band is the category colour itself, full bleed, with its ink
chosen per colour — white where white clears 3:1 against the band, near-black
otherwise — so a pale category keeps its name; the dot and the leading rail are
gone. With no seat photograph the card drops the empty strip entirely and the
3D action becomes a 44 pt square at the head of the decision row, which also
means the sight line is now printed only on a photograph. Inside the 3D scene
the passport and the view from the seat share one row of compact chips instead
of stacking two full-width bars over the section the buyer just flew into.

On the collapsed cart bar the from-price prints the amount large and its word
as a small muted caption, and both `Find seats` and `Continue` become 44 pt
rounded rectangles at `radius.peekButton` with larger labels.

`SeatLayerPickerLayout.confirmRailHeight` is now inert on the SDK's own card;
it is kept as public API for hosts composing their own.

The hosted runtime moves to `seatlayer-js@0.77.0`. Views load
`https://cdn.seatlayer.io/seatlayer-js@0.77.0/mobile.html`. Nothing in this SDK
has to change for what it brings:

- **Tapping a seat in the 3D venue steps the camera in** before the card
  arrives, from farther out than about twelve metres, so the buyer sees where
  the seat is rather than being handed a card about a seat off in the distance.
  Seat labels inside a section print the number alone and row labels drop the
  section they are already under, both on a dark plate that stays readable
  against any part of the room.
- **The accessibility filter now shows where the spaces are.** Sections that
  still hold matching spaces keep their colour and carry a `♿ N` badge; the
  rest step back, so the venue itself answers "where" instead of only "which
  seats". This applies to all twelve provisions the filter can ask for. Three
  parts of the same runtime change reach the web picker only: the camera move
  onto the matching seats, the hint for a venue whose spaces are spread too
  wide to fly to, and the count-as-jump control all live on the web's own
  accessibility menu, which a native shell replaces. The SDK's accessibility
  sheet is unchanged.
- **A best-available pick frames the seats it found**, with a few rows of
  neighbours around them, instead of framing the whole stand the first seat
  happened to sit in — and it moves the camera under reduced motion too, where
  it used to stay put. Reduced motion still turns off the seat pops and the
  chip flights. A framing the engine decides on its own stops at the scale
  where the seat labels are legible rather than filling the screen with a
  handful of seats.
- **Fewer requests on load**: an unchanged event now boots on one chart read
  and one live availability read. Hosts that count requests in their own load
  telemetry should expect the lower numbers.
- The runtime's load beacon no longer carries the API's per-stage server
  timings — their names described how a chart read is built rather than
  anything a page can act on. `SeatLayerChartLoadTrace.chartBytes` and
  `.chartCache` are unchanged, but `.server`, `.r2Head`, `.cacheLookup`,
  `.r2Get` and `.transform` are now always null on this runtime. They stay on
  the type: they are nullable already, a host reading them was always meant to
  handle their absence, and an older pinned runtime still reports them.

## 0.5.0

The hosted runtime moves to 0.76.0, the first release that reports seat-view
thumbnails, sight lines and confidence summaries to the native chrome. It also
brings the runtime's own changes to the map: sold seats drawn hollow, price
band filtering that frames the matching seats, a tighter landing fit, and
status cues whose ink follows the backdrop.

The seat card can show the seat's own photograph. A runtime advertising
`seat-view-thumbnail-v1` names an authored view image on each selected seat,
how far the seat is from the stage, and what it is willing to say about how
that view was produced; the card draws all three. The photograph is fetched by
the SDK rather than by an image widget, because on a private event the image
answers only to the buyer's bearer — `SeatLayerBuyerAssetLoader` mirrors the
web transport, validates the reference against the event before making any
request, caches the bytes for the session, and treats every failure as "no
photograph" rather than as an error the buyer has to see. A photograph that
never arrives collapses the strip into the plain rail the card already had. The
distance to the stage rides the photograph as a pill, or sits above the rail as
a muted caption where there is none. Inside the 3D venue, a seat carrying
confidence evidence gets the web's passport teaser; because the passport itself
is a runtime surface the bridge cannot open, the teaser is a button only where
a host takes the new `SeatLayerPickerCallbacks.onSeatConfidence`, and is a
static information row otherwise. `SelectedSeat` gains `seatViewThumb`,
`sightlineMetres` and `seatViewConfidence`; the older `seatViewKind`, which no
runtime ever sent, now falls back to the kind on the thumbnail. Runtimes
without the capability are unchanged in every respect.

## 0.4.0

The "You're all set" screen now waits for the sale. It used to appear the
moment the hold was handed to the host's checkout, so a buyer who came back
from checkout without paying was congratulated over a hold that was still
running. It now appears only when the handed-off hold settles to booked — the
hold vanishes with no expiry announced — which is the web picker's rule; and a
new `SeatLayerPickerCallbacks.onBooked` fires once at the same moment, with the
handoff, for hosts that want to act on the sale themselves.

The picker loads once. A prewarmed runtime page is now adopted only after the
picker has been laid out, so the chart's first paint is at its final size
instead of a smaller one that re-fits in front of the buyer; and the loading
surface stays up until the runtime has framed the map inside the native chrome
(with a short backstop for a runtime that never answers), then fades out. The
loading surface itself is the venue silhouette the web picker shows rather
than a spinner. `SeatLayerPickerOptions.eventName` lets a host name the event
in the header before the runtime reports it, so the title does not swap once
the chart arrives.

Parity with the web picker's phone round: the test-event badge is a sentence
case pill with a status dot (`Test mode`); a filtered price legend leads with
an `All prices` chip that clears the filter; the confirm card draws its photo
strip only where `View from here` exists, so a 3D-only card no longer carries
an empty frame; the collapsed cart says `3 tickets` and leaves the total to
`Continue · €285` rather than stating it twice. New strings: `allPrices`,
`testModeLong`.

On a phone the price legend is a row of its own between the header and the
map, leading with `All prices`, and the Map/3D control keeps the map's
top-right corner on the line below — so the last chip is never clipped under
the control and no seat number reads through the gaps. The band takes the map
chrome's palette and darkens with the 3D scene.

The seat card is rebuilt around the question it asks: section, row and seat
as three labelled cells; the category in a tinted band with its name, how
many are left and the price; `See it in 3D` as a full-width action; `Cancel`
a third of the row and `✓ Add seat` two thirds, each in its own box inside the
card's gutter. `Add seat` invites once and breathes until the buyer touches
the card, and on the press sweeps, ticks and says `Added` — the seat counts on
the press. The card is a native moment: the map dims to ink behind it (a style
slot, `SeatLayerPickerStyles.scrimColor`) so the seat stays legible, the card
springs in from the seat's side with a light haptic cue, a swipe down or a
tap on the map gives the seat back, and `Add seat` answers with a medium cue.
On a runtime that reports the seat's screen point (`seat-screen-point-v1`)
the card sits 12 pt above the seat with a pointer on the edge facing it;
until then it rests at the foot of the map. A category running low says
`Only N left` in warning ink. Nothing moves under reduced motion, and a host
that turned haptics off feels none of it. New: `addSeat`, `added`,
`seeItIn3D`, `onlyLeft` and the eyebrow words; `cardEnter` motion token;
`confirmBandHeight` layout token; `SelectedSeat.screenPoint`.

The checkout call to action says why it is waiting: `Sales closed`, `Confirm
or cancel this seat`, `Securing your seats…`, `Opening secure checkout…`, or
what would fix a rejected selection (`Choose 1 more`, `Remove 2 tickets`,
`Adjust your selection`). One resolver, `seatLayerCheckoutCtaState`, drives
the collapsed pill, the sheet's button and the wide bar. New strings for each
reason, and `continueWord`.

The bottom cart grows full-size targets: a 56 pt peek bar with a 44 pt
`Continue`; an empty bar offers `✦ Find seats`, which opens the sheet on the
best-seats form and is withheld where the form would be refused. Held rows
wear a lock and a hairline; a row is named by its section, else its ticket
type. The best-seats form is one track — stepper and ticket type, a zone row
only where the venue has zones, a full-width button. Price chips, remove
buttons and run rows all reach 44 pt; a swipe on the peek row opens and closes
the sheet. New string: `findSeats`. The test-event badge sits in the map's top-left corner in both views, stepping down only
while the scene's `Back to venue` pill is drawn. New layout token:
`topRailHeight`. The `Powered by SeatLayer` credit is centred at the foot of
the sheet, where a phone's rounded corner cannot clip it, and keeps its ink on
the dark scene sheet.

Every phone surface now carries the web picker's own numbers, extracted from
its stylesheets: the 38 pt header on the picker's ground with a letter logo
and a 26 pt close ring; the 44 pt price rail with 24 pt chips, `All prices`
pinned first, ringed dots on the light theme and the `{min}+` rule; the
Map | 3D control; the test chip as one recipe in both themes; the seat card's
box, grid, band, strip, pills, tiers and every animation timing; the 50 pt
peek head with its grabber, pill, Find seats and chevron, the sheet's
ceilings and drag gestures, the peek's own lines for holding, checkout and
closed sales; dense 44 pt cart rows on one plate with the held wash and the
`+N more` row; the 52 pt dock with the outlined `Venue` pill; 12 pt map
corners; the 3D chrome on one dark glass; the accessibility sheet as switch
rows with free counts. The light ground is white and the surfaces the grey,
as the web's are. Every buyer-facing state the web shows exists natively:
toasts for a seat taken, a hold expired or lapsed and closed sales; the
sold-out overlay; the access panel with its own retry; the hold-extend
prompt; the booked overlay with the seat list and a way back; the closed
statement in the tray; the hold and closed pills in the header.

Above the web's floor, what only a native picker can do: the cart sheet is a
real bottom sheet with peek, content and full detents that tracks the finger,
rubber-bands and settles on a spring; a cart row swipes to remove; the seat
card comes up in the 3D venue too, with `View from this seat`; haptic cues for
section focus, a removed ticket, a secured hold and a hold's last minute, all
behind the host's haptics switch; one screen-reader reading order with live
regions where a change is news, the card as a dialog with custom actions,
text that scales with the buyer's setting, bold text honoured, and keyboard
focus that lands on `Add seat` and returns to the map. On runtime 0.75.2 the
card sits above the tapped seat with a pointer and the band prints the live
free count. `design/picker-spec.md` records every component for the other
SDKs to port from.

**Runtime pin**

The hosted runtime moves to `seatlayer-js@0.75.2`. Views load
`https://cdn.seatlayer.io/seatlayer-js@0.75.2/mobile.html`.

## 0.3.4

- Keeps API-required `Powered by SeatLayer` attribution at the bottom-right of
  the native picker chrome on compact and wide layouts. Server branding remains
  authoritative: a white-label entitlement hides it without a host-side switch.
- Adds an automated public-repository hygiene gate to prevent internal planning,
  audit evidence, machine-local paths, and credentials from entering releases.

## 0.3.3

A picker that comes back to the front now finds out what changed while it was
away. Returning from the background, or from a route pushed over it, re-reads
live availability: seats the buyer had selected and somebody else has since
bought are deselected and reported through `onSelectedObjectUnavailable`, and
the buyer's own hold is reconciled against the server rather than against an
in-app countdown that may never have fired. Nothing the buyer owns is touched —
selection, hold, cart total, camera and rung all stay exactly where they were.

A hold that lapsed while the buyer was away is now said out loud, once: a line
in the cart sheet and a toast, never a dialog, with the seats that are still
free offered back under `Select them again` — `Select it again` when exactly
one seat can be taken back, counted on what the offer would re-take rather than
on how many lapsed — which re-selects them and holds
them again, so the buyer lands back where they were rather than one step short
of it. A seat sold between the offer and the tap is a real race, and it is
reported the way every failed hold is reported, with the seats left selected and
unheld rather than claimed. `onHoldExpired` still fires, and
`SeatLayerPickerOptions(announceHoldLapse: false)` leaves the moment entirely to
the host. `SeatLayerPickerOptions(refreshOnResume: false)` stops the SDK asking
for a read of its own; an outcome the runtime volunteers on a foreground
lifecycle is still applied, because it has already released the hold and
discarding what it says would empty the buyer's cart without explaining it. The
route half needs `SeatLayerPicker.routeObserver` in
`MaterialApp.navigatorObservers`; without it the lifecycle half still works.
New: `SeatLayerPickerController.refreshAvailability()`,
`SeatLayerAvailabilityRefresh`, `SeatLayerHoldLapse`, `SeatLayerRecovery`,
`SeatLayerHoldLapseNotice`.

The hold countdown stops the moment a read finds the hold gone, even when the
snapshot in hand still describes a live one — it was read before the
reconciliation that ended it, and a clock still running over released seats is
the one thing that can leave a buyer reassured right up to a failed checkout.
`SeatLayerPickerState.hold` answers null from that moment, so any layout hung
off it goes quiet with the built-in pill.

The accessibility sheet now offers what the event actually has. On a runtime
that reports them, only the access needs this chart carries are drawn, in the
runtime's order, each with the number of matching free seats; a need whose seats
are all gone stays on the sheet and goes dark, so "this venue has none" and
"these are taken" remain different answers. Older runtimes keep the full static
list. Every name is still overridable through
`SeatLayerPickerStrings.accessNeeds`.

**Runtime pin**

The hosted runtime moves to `seatlayer-js@0.71.5`. Views load
`https://cdn.seatlayer.io/seatlayer-js@0.71.5/mobile.html`, which advertises the
`availability-refresh-v1` and `access-needs-v1` capabilities this release
consumes, and carries the matching fix for a hold whose lapse is decided by its
own expiry rather than by what the seats report.

A brand accent now carries white ink. When you hand the picker an accent
without naming an ink for it, the picker was choosing whichever of black and
white scored higher against it, and a brand red scores higher on black — so
`Continue`, `Hold seats & checkout`, the confirm card's `Select`, the header
tile, the Map/3D control and every accent pill came back with black text on a
red button. White is what a brand puts on its own colour, so white is now the
answer wherever white can be read, and black is kept for the pale accents where
black is the obvious reading anyway: a yellow, a mint, a near-white tint.
`onAccent` still names the ink outright, and a `ColorScheme` still brings its
own `onPrimary`.

Alongside it, documentation. The README, the public API documentation and the
architecture note now describe the SDK's surface, its layers and its security
boundary without narrating how the SeatLayer renderer is delivered. No API
changed: `seatLayerHostedWebVersion`, `seatLayerMobileOrigin` and
`SeatLayerConfiguration.assetPath` are all exactly as they were.

## 0.3.2

Documentation only. The package page now shows the picker in motion: an
animated walkthrough of the buyer flow and a still of a focused section
replace the older example capture.

## 0.3.1

Defects found on a phone, and the additive native-chrome contract that came out
of them: the seat-view panorama's words and the floor strip's confirmed shape.

**Runtime pin**

- The hosted runtime moves to `seatlayer-js@0.71.4`. Views load
  `https://cdn.seatlayer.io/seatlayer-js@0.71.4/mobile.html`, which advertises
  the `native-seat-view-chrome-v1` and `floor-stack-v1` capabilities this
  release consumes alongside the contract 0.3.0 already used.

**The system bars are the picker's**

- The clock, the wifi glyph and the battery are drawn by the operating system
  on a surface the picker owns, and nothing was telling it which side that
  surface was on: a dark picker kept the platform's dark glyphs, which is
  near-black on near-black. The drop-in now annotates `SystemUiOverlayStyle`
  from the resolved palette — iOS `statusBarBrightness` names the ground,
  Android `statusBarIconBrightness` names the glyphs, and both are filled in —
  so it follows an `auto` flip live and goes dark for the immersive 3D scene
  whatever side the picker is painted on. The page's own top safe-area strip
  follows the scene palette with it, which closes a residual defect from the
  release before: a white band above a black 3D view.
- `SeatLayerPickerChromeOptions.manageSystemOverlays` (default true) opts out a
  host that owns its own bars, and `seatLayerPickerOverlayStyle` is exported so
  it can still ask what the picker would have set.

**The dock's section name keeps its letters**

- `Sponsor Ta… · 72 left` was two defects. The name sat in a `Flexible` next to
  a `Spacer`, and two flex-1 children split the free space, so the name was
  capped at half the bar and cut while there was still room to its right. And
  nothing to its right ever gave way.
- The row is planned before it is drawn. A measured ladder gives way right to
  left — `72 left` becomes `72`, then goes; the Venue button drops to its
  chevron, keeping its tooltip — and the first rung whose leftover holds the
  whole name wins. Only when the narrowest rung still cannot hold it does the
  name take a second line at 12 sp, and only then can it ellipsize. The step
  controls never give way: they are how the buyer moves. Goldens at 390 and
  320.

**Callbacks**

- Adds an optional `onChartLoad` callback.

**The seat-view panorama's words are native**

- The 3D scene went native-clean a round ago; the 2D `View from here` fallback
  did not. It kept drawing its own header line, disclosure caption and `PREVIEW`
  badge over the picture, and on a phone all three landed under the native price
  rail — two owners drawing chrome in the same band.
- Against a runtime advertising `native-seat-view-chrome-v1` the picker adds
  `seatViewTitle`, `seatViewCaption` and `seatViewBadge` to its init suppression
  and draws `SeatLayerSeatViewChrome` instead: a caption strip and disclosure
  badge in the picker's palette, clear of the rail and the dock. The words
  arrive already localized on `evt seatView.changed` and arrive again after a
  live language switch, so nothing is re-derived here; `SeatLayerSeatView.real`
  is what separates an authored capture of the seat from one the engine drew out
  of the venue's geometry, so the badge never has to be recognised by its
  translated word.
- Composable like every other part: `SeatLayerPickerBuilders(seatViewChrome:)`,
  `SeatLayerPickerChromeOptions(showSeatViewChrome:)` and
  `SeatLayerPickerStyles(seatViewChromeStyle:)`. It takes no touch — every
  gesture over the panorama is the panorama's.
- The CLOSE button is deliberately not suppressed. It is the buyer's only way
  out of a full-screen picture, and native chrome does not reach inside the
  panorama to offer one. An older runtime is asked to suppress nothing and keeps
  drawing its own, so the disclosure is on screen exactly once either way.

**Floors read in the order the venue has them**

- The runtime confirmed the floor contract and one negative with it: there is no
  `level` field. The strip had been sorting floors top-down by it whenever every
  floor carried one, which no floor does — dead by construction, and a sort that
  would reorder half a venue the day a chart carried a partial level. Removed;
  the snapshot's order is the venue's order, stage upward.
- The "All floors" chip now needs both halves of the runtime's word: the
  `floor-stack-v1` capability and a reported `floorMode`. A chip drawn on one
  half alone would send `'all'` to a runtime with no such floor.
- `SeatLayerPickerMapState.floorLabelStyle` is read alongside, for a host
  drawing a strip of its own that wants to match the stacked view's badges.
- `SeatLayerPickerStrings.allFloors` remains the one native chrome string with
  no runtime dictionary key to take its translation from, and is now recorded as
  an ask rather than as folklore. It keeps its English wording in every locale
  until the key exists; override it for a multi-floor venue outside English.

**Prewarm**

- `SeatLayerPicker.prewarm()` loads the immutable runtime page from the screen
  the buyer is already on, so a picker opened later mounts onto a page that is
  already up. No event, no buyer token and no session: all of that still
  travels at `init`. A page with no view yet still emits its bridge `hello`, so
  the warm page installs the channel itself and buffers what it hears; the
  claiming view arms its handshake first and replays the buffer, and the bridge
  sees the same messages in the same order it would have seen live.
- Idempotent. An unclaimed page expires (default five minutes) and is dropped
  on memory pressure, blanked to `about:blank` before it is dereferenced.
  `SeatLayerPicker.cancelPrewarm()` gives it back early.

**`auto` follows the application, not only the device**

- `SeatLayerThemeMode.auto` read `MediaQuery.platformBrightness`, which is the
  device's setting and not the buyer's: an app with its own dark-mode switch
  sits in dark mode on a light phone all the time, and the picker opened white
  inside it. `auto` now asks `Theme.of(context).brightness` first — what that
  switch moves, and what a Cupertino theme reports too — and falls back to the
  device only where there is no Material or Cupertino theme to ask. Precedence:
  an explicit `themeMode`, then the host's theme, then the device. Both
  readings are live.

**One call for an app that already has a palette**

- `SeatLayerPickerThemeData.fromColorScheme(scheme)` and
  `SeatLayerPickerThemeData.of(context)` map a Material palette onto the whole
  picker: `primary`/`onPrimary` to the accent and its ink, so `Continue`,
  `Select`, `Find N best seats`, the hold pill and the Map/3D control all carry
  the brand at once; `surface`, `onSurface`, `onSurfaceVariant`,
  `outlineVariant` and `error` to the grounds, ink, hairlines and failures.
  `.of(context)` takes the theme's body typeface with the scheme.
- Ticket categories are deliberately untouched. The legend chips, the dock's
  section dot and the seats stand for prices, and a brand-coloured dot would
  disagree with the chip it is supposed to match.
- A `ColorScheme` names no recessed ground that works on both sides, so the
  page under the chrome is derived as one small step toward black. Every role
  is overridable.

**Multi-floor venues**

- `SeatLayerFloorStrip` is a chip row — `All floors`, then each floor top down
  — under the price rail on the phone and beside the map when wide, reported in
  the viewport insets with the rail so a focused section is still framed clear
  of it. Hide it with `SeatLayerPickerChromeOptions(showFloorStrip: false)`,
  replace it through `SeatLayerPickerBuilders(floorStrip:)`, restyle it with
  `SeatLayerPickerStyles(floorStripStyle:)`.
- Everything it draws comes from the snapshot, and it draws nothing it was not
  told about: no chrome below two floors, and no all-floors chip unless the
  runtime reports a `floorMode`. `SeatLayerPickerMapState.floorMode`,
  `FloorInfo.level` and `SeatLayerPickerController.showAllFloors` are the
  additive, capability-gated model behind it.
- `SeatLayerPickerStrings.allFloors` is the one string the runtime has no
  dictionary entry for and keeps English in every locale until it does.

## 0.3.0

Phone parity round. The native chrome is rebuilt against the web picker's
measured phone layout, and the package is prepared for a stable 0.3.0.

**Runtime pin**

- The hosted runtime moves to `seatlayer-js@0.71.3`. Views load
  `https://cdn.seatlayer.io/seatlayer-js@0.71.3/mobile.html`, which advertises
  protocol `1..2` plus the `native-chrome-contract-v1` and `viewport-insets-v1`
  capabilities this release consumes. The offline demo/test fixture stays on its
  byte-verified vendored `seatlayer-js@0.68.0` artifact — re-vendoring it is a
  separate change from moving production onto a new hosted runtime.

**Native chrome contract** (capability-gated at the handshake, so an app pinned
to an older hosted runtime behaves exactly as it did before)

- `SeatLayerViewportInsets` and
  `SeatLayerPickerController.setViewportInsets` report how much of the map
  surface native chrome is covering, so the runtime frames a section, the venue
  overview and a best-available result into the part the buyer can see. It is a
  framing inset, not a clip: the venue still draws and pans under the chrome.
  The drop-in reports its own rail and dock;
  `SeatLayerPickerScope.setViewportInsets` does the same for a composed layout.
  What the runtime is honouring comes back as
  `SeatLayerPickerMapState.viewportInsets`.
- `setThemeMode` takes the map's new ground alongside the mode, so a device
  appearance flip re-inks the drawn venue in place — keeping the selection, the
  focused section and the camera. Without it the boot ground pinned the canvas
  for the widget's life.
- `SeatLayerCheckoutLineItem` carries `seatId`, `sectionLabel`, `rowLabel` and
  `seatNumber`. Best Available clears the renderer selection before it holds
  and a resumed hold was never in one, so those lines had no address to render;
  they now read `Choir · A · 9–10` instead of a category and a raw label.
- `SeatLayerPickerSectionSummary.dominantCategoryKey` binds the dock's section
  dot to the category rather than to a copied hex, so it agrees with the price
  legend through a recolour or a colourblind-safe repaint.

**Design system**

- `design/tokens.json` is the single, platform-neutral source for the picker's
  palettes, sizes, radii, elevations, type scale, motion table, haptic cues and
  default strings. `dart run tool/gen_tokens.dart` generates
  `lib/src/picker/picker_tokens.g.dart` from it, the theme presets, layout,
  motion, haptics and strings read that generated file, and
  `test/design_tokens_test.dart` fails if the two ever disagree or if the
  generated file is stale. The file is written to move to the runtime
  repository and feed Swift, Kotlin and TypeScript generators next.
- `design/components.md` documents every picker widget — inputs, states,
  anatomy in tokens, style slots, callbacks and bridge commands — for the iOS,
  Android and React Native ports.

**Styling**

- Buttons are no longer pills. Every action — `Continue`, `Hold seats &
  checkout`, `Cancel`, `Select`, `Find N best seats`, `View from here`, `See it
  in 3D`, `Open venue 360°`, `Back to venue`, `Apply filters`, `Try again` —
  rounds to the new `radius.button` (8), which is what the web picker's own
  buttons measure, instead of Material's default stadium.
  `SeatLayerPickerThemeData(buttonRadius:)` moves them all at once and is its
  own role, so `radius:` still rounds cards and sheets without growing pill
  actions. The hold pill, the price-legend chips and the Map/3D segmented
  control stay true pills (`radius.pill` / `radius.chip`).
- `SeatLayerPickerStyles` adds per-element style slots to
  `SeatLayerPickerThemeData` (`primaryButtonStyle`, `secondaryButtonStyle`,
  `continueButtonStyle`, `iconButtonStyle`, `chipShape`, `legendChipStyle`,
  `dockBarStyle`, `confirmCardStyle`, `sheetStyle`, `headerStyle`,
  `pillStyle`), so one control can be restyled without replacing the widget
  that draws it. Every widget owning a slot also takes a `style:` override.

**Theme**

- `SeatLayerPicker(themeMode:)` with `SeatLayerThemeMode.auto | light | dark`.
  `auto` follows `MediaQuery.platformBrightness` live. The resolved side is
  folded into the init config as `theme: { mode }` and every later change
  travels as `picker.setThemeMode`, so a light/dark flip repaints the chrome
  and the drawn map without reloading the runtime or losing the selection.
- The light and dark presets now match the web picker's ground tokens: white
  chrome over a recessed `#e9edf4` map in light, `#0f1522`/`#1a2234` in dark.
- `SeatLayerPickerCallbacks.onThemeResolved` reports the resolved side.

**Phone chrome**

- New `SeatLayerDockBar`: the focused section, its remaining seats, prev/next
  and an explicit way back to the overview, docked under the map at rung 2.
- A native rung ladder. `PopScope` walks seat card → section → overview →
  dismiss, so Android predictive back and the iOS edge swipe both behave.
- New `SeatLayerConfirmCard`: one identity line, a photo strip carrying the
  view-from-seat and 3D pills, and a 40-point action row. 89 points without the
  strip, 158 with it.
- New `SeatLayerCartSheet`: a 50-point peek and an expanded height that follows
  its own content, capped at three fifths of the screen. The sheet never opens
  itself.
- New `SeatLayerCartList`: one 40-point line per ticket, with consecutive seats
  in the same row and price folding into a run (`Gallery · A · 1–6  6 × €25`).
  Removal is immediate with a four-second undo.
- New `SeatLayerBestSeatsForm`: two selects on one row, a stepper and one
  action. No card, no title, no helper paragraph.
- `SeatLayerPickerHeader` is one 56-point line and owns the hold countdown.
- `SeatLayerPriceLegend` replaces the price rail: dot-and-price chips that
  scroll sideways over the map's top-left corner.
- `SeatLayerPickerMapControls` puts accessibility, fit-to-screen and a
  segmented Map/3D control in the corners on a phone. The zoom pair and the
  colourblind toggle are off by default there — pinch already zooms, and the
  colourblind palette moved inside the accessibility sheet.
- New `SeatLayerVenue3D`: caption chip, seat stepper, `Open venue 360°`,
  recentre and `‹ Back to venue` over the immersive scene, in dark tokens
  whatever the picker's own mode is.

**Motion and haptics**

- `SeatLayerPickerMotion`: one duration table every animation spends, and every
  one of them collapses under `MediaQuery.disableAnimations`.
- `PickerHapticCue.holdExpired` fires `heavyImpact` from the runtime's own
  expiry signal.

**Customisation**

- `SeatLayerPickerStrings` makes every buyer-facing string an override.
- `SeatLayerPickerLayout` makes every size in the spec a default rather than a
  constant.
- New builder slots: `dockBar`, `confirmCard`, `cartSheet`, `venue3D`,
  `legend`. New chrome switches for the dock bar, confirm card, 3D chrome and
  hold pill.
- New callbacks: `onSectionFocused`, `onSeatSelected`, `onSeatRemoved`,
  `onSeatViewOpened`, `onContinue`, `onThemeResolved`.

**Package**

- `lib/seatlayer.dart` exports explicit `show` lists. Anything not listed is an
  implementation detail.
- The 1.18 MB offline fixture (`seatlayer.js`, `demo.html`, `index.html`) moved
  to `example/assets/` and out of the published archive. Production has always
  loaded the immutable hosted page.
- The example app opens on the live picker; the raw protocol-1 fixture is now
  `example/lib/offline_fixture_demo.dart`.
- Files split by concern, with a 1,500-line guard (`tool/check_file_sizes.dart`)
  and a test that runs it.
- Goldens in light and dark at 390×844 for every rebuilt widget.

**Breaking, within the 0.3 prerelease line**

- `SeatLayerPickerMobileTicketPanel`, `SeatLayerPickerTicketCard`,
  `SeatLayerPickerBestAvailable`, `SeatLayerPickerMobilePanelSafeArea` and the
  deprecated `seatLayerBundledWebVersion` are removed.
- `SeatLayerPickerSelectionTray`, `SeatLayerPickerBestAvailablePanel` and
  `SeatLayerPickerPriceRail` remain as deprecated typedefs until 0.4.

## 0.3.0-dev.4

- Pins the hosted runtime to `seatlayer-js@0.70.0`. Views load
  `https://cdn.seatlayer.io/seatlayer-js@0.70.0/mobile.html`, which advertises
  protocol `1..2` and every capability `SeatLayerBridgeProfile.picker()`
  requires, so the picker handshake still agrees on protocol 2.
- The offline demo/test fixture stays on `seatlayer-js@0.68.0`. It is a
  byte-verified vendored artifact, not a version string, and re-vendoring it is
  a separate change from moving production onto a new hosted runtime.

## 0.3.0-dev.3 (unreleased)

- Retains the hosted `seatlayer-js@0.68.1` runtime and vendors the combined
  public-bootstrap/mobile-picker fixture built from runtime commit
  `d71db683520bf6c7034208e10806d59ddd7c5c0d` (sha256
  `cadcfaea8ebda2dbef175be4462673c64ba6fe79e5e856c9b466941088a5056b`).
- Adds a machine-readable runtime provenance record and a byte-level test that
  verifies public `/bootstrap` plus all required picker, 3D, and seat-view
  capabilities.
- Documents `publicKey` for public Platform events while retaining the async
  buyer-access provider for private, presale, partner, and channel inventory.

## 0.3.0-dev.2

- Corrects the published README and install guidance after the successful
  `0.3.0-dev.1` prerelease release. Runtime and Dart behavior are unchanged.

## 0.3.0-dev.1

- Pins production views to the verified `seatlayer-js@0.68.1` mobile runtime,
  including native interaction blocking, responsive section drill-down,
  smoother WebKit pan/pinch gestures and the negotiated 3D control bridge.
- Keeps the mobile multi-ticket sheet at a stable responsive height, scrolls
  ticket rows internally and pins the total, checkout and attribution region.
- Adds complete light and dark picker/map theme presets for turnkey and custom
  component compositions.
- Adds the adaptive turnkey picker and public component kit.
- Matches the web mobile checkout strip across empty, selected and held states.
- Rebuilds seat confirmation around authored Section / Row / Seat identity,
  category color, price, ticket choices and accessibility/view disclosures.
- Replaces the horizontal chip cart with reusable vertical ticket cards.
- Keeps the compact attribution at the visual bottom without stacking the full
  gesture inset beneath it, and releases its height when branding hides it.
- Adds explicit callback-gated seat-view and venue-3D action widgets; unsupported
  actions remain hidden until the bridge advertises a real capability.
- Documents the web-to-mobile parity ledger and cross-SDK replication order.

## 0.2.2

- Documentation only. Refreshes the README, adds frequently asked questions,
  and clarifies link text. No Dart API, runtime, or behaviour changes.

## 0.2.1

- Updates the production hosted mobile runtime and explicit offline fixture to
  the verified, promotable `seatlayer-js@0.67.14` release.
- Improves package discovery around Flutter seat maps, seating charts, seat
  pickers, and reserved-seating integrations without changing the public Dart
  API.
- Adds a real iOS Simulator capture, a focused integration FAQ, and descriptive
  links to the Flutter documentation, pub.dev package, SeatLayer website, and
  clearly labelled browser buyer demo.

## 0.2.0

- Loads the pinned `seatlayer-js@0.66.0/mobile.html` document at
  `https://cdn.seatlayer.io`; buyer-access sessions require that exact origin.
- Separates the hosted runtime version (`0.66.0`) from the explicit offline
  demo/test fixture version (`0.59.0`).
- Adds renewable private buyer access, programmatic selection/category
  controls, exact-count validators, typed validity/access streams, view-mode
  parity, and fail-closed capability negotiation.
- Retains explicit Flutter asset loading for self-contained demos and tests.

## 0.1.3

- Updated the vendored buyer runtime to `seatlayer-js@0.59.0` (sha256
  `89bc29fb…`), pulled from the production CDN and byte-verified against the
  published release. Brings the mobile buyer round — an always-visible price
  rail, a locator that survives a filling cart, a venue overview that no longer
  covers the seats, accessibility filters that cannot be missed — plus the
  engine fixes that reach every surface: section focus frames the section
  rather than its whole zone, the price filter dims section blocks and not only
  seats, and map type is sized for the device.

## 0.1.2

- Updated the vendored buyer runtime to `seatlayer-js@0.48.1` (sha256
  `b459b0b6…`) for the current responsive picker, access-token, checkout, and
  duplicate-title behavior.
- Corrected the runtime SDK version constant and README dependency version.

## 0.1.1

- Re-vendored the buyer bundle at `seatlayer-js@0.35.0` (sha256 `814657ba…`),
  up from 0.26.0. 0.1.0 shipped a renderer nine releases behind the published
  web SDK.

## 0.1.0

- First public SeatLayer Flutter SDK release.
- Added the `SeatLayerView` and `SeatLayerController` buyer integration.
- Added typed commands, event streams, errors, and protocol negotiation.
- Added iOS and Android support through `webview_flutter`.
- Vendored and versioned the SeatLayer buyer bundle for deterministic startup.
- Added an offline example and bridge contract test suite.
