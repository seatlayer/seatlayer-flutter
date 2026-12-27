// GENERATED — do not edit.
//
// Source: design/locale_strings.json (hu)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftHu(int count) => '$count maradt';

String _moreCountHu(int count) => '+$count további';

String _addMinutesHu(int minutes) => '+$minutes perc';

String _fromPriceHu(String money) => '$money-tól';

String _sightlineHu(String metres) => '≈ $metres m a színpadig';

String _secureMoreAndCheckoutHu(int count) => 'Még $count rögzítése és fizetés';

String _accessFreeCountHu(int count) => '$count szabad';

String _seatJustTakenByAnotherHu(String label) =>
    'A(z) $label helyet az imént elvitte egy másik vásárló.';

String _labelNoLongerAvailableHu(String label) =>
    '$label már nem elérhető. Válasszon másik helyet.';

String _labelsNoLongerAvailableHu(String labels) =>
    '$labels már nem elérhetők. Válasszon másik csoportot.';

String _couldNotFindSeatsTogetherHu(int count) =>
    'Nem találtunk $count egymás melletti helyet. Próbáljon kevesebb helyet vagy másik jegytípust.';

String _maxTicketsForOrderHu(int count) =>
    'Ehhez a rendeléshez legfeljebb $count jegyet választhat.';

String _couldNotRemoveLabelHu(String label) =>
    'Nem sikerült eltávolítani: $label. A foglalása változatlan.';

String _peekSecuredHu(int count, String total) =>
    '✓ $count rögzítve · $total. Még semmit sem terhelünk';

String _venueMapHu(String venue) => '$venue ülésterve';

String _accessibleStepHu(int index, int total) => '$index / $total';

String _chooseMinMaxGuestsHu(int min, int max) =>
    'Válasszon $min és $max közötti vendégszámot.';

String _chooseMoreHu(int count) => 'Válasszon még $count darabot';

String _seatsHeldForNeedMoreTimeHu(String time) =>
    'A helyeit még $time ideig fenntartjuk. Több idő kell?';

String _accessNeedWithCountHu(String need, int count) => '$need · $count';

String _rowSeatHu(String row, String seat) => '$row. sor, $seat. hely';

String _rowSeatsHu(String row, String seats) => '$row. sor, $seats. hely';

String _placeSeatHu(String place, String seat) => '$place, $seat. hely';

String _placeSeatsHu(String place, String seats) => '$place, $seats. hely';

String _seatAloneHu(String seat) => '$seat. hely';

String _seatsAloneHu(String seats) => '$seats. hely';

String _seatRangeHu(String from, String to) => '$from–$to';

String _listPairHu(String first, String second) => '$first és $second';

String _listMiddleHu(String first, String second) => '$first, $second';

String _listLastHu(String first, String second) => '$first és $second';

String _priceEachHu(String price) => '$price / hely';

String _perGuestPriceHu(String price) => '$price vendégenként';

String _addTableForHu(int count) => 'Asztal hozzáadása $count főre';

String _atThisTableHu(int min, int max) => '$min–$max fő ennél az asztalnál';

String _wholeTableNoteHu(String guests) => '$guests. Más nem ül itt.';

String _keepGuestsHu(String guests) => '$guests megtartása';

String _changeGuestsHu(String guests) => 'Módosítás: $guests';

String _ticketCountHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count jegy',
  _ => '$count jegy',
};

String _findBestSeatsHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count legjobb hely keresése',
      _ => '$count legjobb hely keresése',
    };

String _reselectSeatsHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => 'Válassza ki újra',
      _ => 'Válassza ki őket újra',
    };

String _seatsFreeHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count hely',
  _ => '$count hely',
};

String _seatsLeftInSectionHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count hely maradt',
      _ => '$count hely maradt',
    };

String _holdLapsedStillFreeHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one =>
        'A foglalása lejárt, amíg távol volt. Ez a hely még szabad.',
      _ => 'A foglalása lejárt, amíg távol volt. Ezek a helyek még szabadok.',
    };

String _holdLapsedSomeTakenHu(int count) => switch (pickerPluralCategory(
  'hu',
  count,
)) {
  PickerPluralCategory.one =>
    'A foglalása lejárt, amíg távol volt, és ezek közül $count hely már elkelt. A többi még szabad.',
  _ =>
    'A foglalása lejárt, amíg távol volt, és ezek közül $count hely már elkelt. A többi még szabad.',
};

String _holdLapsedAllTakenHu(int count) => switch (pickerPluralCategory(
  'hu',
  count,
)) {
  PickerPluralCategory.one =>
    'A foglalása lejárt, amíg távol volt, és ez a hely már elkelt.',
  _ => 'A foglalása lejárt, amíg távol volt, és ezek a helyek már elkeltek.',
};

String _accessibleSectionsHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count szektor',
      _ => '$count szektor',
    };

String _placesAvailableHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => 'Jelenleg $count hely érhető el',
      _ => 'Jelenleg $count hely érhető el',
    };

String _removeTicketsHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count jegy eltávolítása',
      _ => '$count jegy eltávolítása',
    };

String _holdMinutesLeftHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count perc van hátra',
      _ => '$count perc van hátra',
    };

String _holdSecondsLeftHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count másodperc van hátra',
      _ => '$count másodperc van hátra',
    };

String _holdLapsedBodyHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count percig voltak lefoglalva.',
      _ => '$count percig voltak lefoglalva.',
    };

String _seatsNotRecoveredHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count helyet nem sikerült visszaszerezni',
      _ => '$count helyet nem sikerült visszaszerezni',
    };

String _activeFiltersHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count szűrő',
      _ => '$count szűrő',
    };

String _accessibilityFiltersActiveHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count akadálymentesítési szűrő aktív',
      _ => '$count akadálymentesítési szűrő aktív',
    };

String _onlyLeftHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count hely maradt',
  _ => '$count hely maradt',
};

String _maintenancePausedHu(int count) => switch (pickerPluralCategory(
  'hu',
  count,
)) {
  PickerPluralCategory.one =>
    'A foglalás karbantartás miatt szünetel. Próbálja újra körülbelül $count perc múlva.',
  _ =>
    'A foglalás karbantartás miatt szünetel. Próbálja újra körülbelül $count perc múlva.',
};

String _addSeatsHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count hely hozzáadása',
  _ => '$count hely hozzáadása',
};

String _removeSeatsHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count hely eltávolítása',
  _ => '$count hely eltávolítása',
};

String _soldTogetherHu(int count) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => 'Ez a $count hely együtt eladó.',
      _ => 'Ez a $count hely együtt eladó.',
    };

String _guestCountHu(int count) => switch (pickerPluralCategory('hu', count)) {
  PickerPluralCategory.one => '$count vendég',
  _ => '$count vendég',
};

String _salesCloseHeldHu(int count) => switch (pickerPluralCategory(
  'hu',
  count,
)) {
  PickerPluralCategory.one =>
    'A(z) $count helye továbbra is le van foglalva az Ön számára. Fejezze be a fizetést, hogy megtartsa.',
  _ =>
    'A(z) $count helye továbbra is le van foglalva az Ön számára. Fejezze be a fizetést, hogy megtartsa őket.',
};

String _addTicketsForHu(int count, String price) =>
    switch (pickerPluralCategory('hu', count)) {
      PickerPluralCategory.one => '$count jegy hozzáadása · $price',
      _ => '$count jegy hozzáadása · $price',
    };

String _continueWithTotalHu(String money) => 'Tovább \u00b7 $money';

/// The `hu` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsHu = SeatLayerPickerStrings(
  close: 'Bezárás',
  overview: 'Helyszín',
  backToVenue: 'Vissza a helyszínhez',
  cancel: 'Mégse',
  select: 'Kiválasztás',
  removeSeat: 'Hely eltávolítása',
  viewFromHere: 'Kilátás innen',
  openVenue360: 'Helyszín megnyitása 360°-ban',
  recentre: 'Színpad középre',
  viewFromYourSeat: 'kilátás az Ön helyéről',
  emptyTrayHint:
      'Koppintson egy helyre az üléstervben, vagy bízza ránk a legjobb szabad helyek kiválasztását.',
  anyTicketType: 'Bármelyik jegytípus',
  anyVenueZone: 'Bármelyik zóna',
  bestSeats: 'Legjobb helyek',
  showLess: 'Kevesebb megjelenítése',
  undo: 'Visszavonás',
  holdAndCheckout: 'Helyek foglalása és fizetés',
  poweredBy: 'SeatLayer technológiával',
  testMode: 'Tesztüzemmód',
  accessibility: 'Akadálymentesítési és színbeállítások',
  accessibilityTitle: 'Akadálymentesítési és színbeállítások',
  fitVenue: 'Teljes helyszín megjelenítése',
  fitWholeVenue: 'Teljes helyszín megjelenítése',
  loading: 'Ülésterv betöltése…',
  errorMessage: 'Az ülésterv nem töltődött be',
  retry: 'Újrapróbálom',
  accessRefresh: 'Frissítés',
  noSeatsSelected: 'Nincs kiválasztott hely',
  findBestSeatsCta: 'Legjobb helyek keresése',
  organizerNote: 'Szervezői megjegyzés',
  accessiblePhysicalSeat: 'Akadálymentes fizikai hely',
  emptyWheelchairSpace: 'Üres kerekesszékes hely',
  findSeatsTogether: 'Egymás melletti helyek keresése',
  aboutBestSeats: 'Az egymás melletti helyek kereséséről',
  closestGroupChosenInstantly:
      'A legközelebbi szabad csoport, azonnal kiválasztva.',
  hideLimitedView: 'Korlátozott kilátású helyek elrejtése',
  colorblindSafe: 'Színvakbarát színek',
  notAvailable: 'Nem elérhető',
  viewGroupTitle: 'NÉZET',
  restrictedView: 'Korlátozott kilátás',
  obstructedView: 'Takart kilátás',
  premiumSeat: 'Prémium hely',
  continueWord: 'Tovább',
  allFloors: 'Minden szint',
  levelsAndAreas: 'Szintek és területek',
  levels: 'Szintek',
  areas: 'Zónák',
  previousSection: 'Előző szektor',
  nextSection: 'Következő szektor',
  addSeat: 'Hely hozzáadása',
  added: 'Hozzáadva',
  sectionWord: 'Szektor',
  rowWord: 'Sor',
  seatWord: 'Hely',
  seeItIn3D: 'Megnézem 3D-ben',
  viewFromThisSeat: 'Kilátás erről a helyről',
  allPrices: 'Minden ár',
  ticketPrices: 'Jegyárak',
  seatCategories: 'Helykategóriák',
  free: 'Ingyenes',
  yourSeats: 'A helyei',
  ticketType: 'Jegytípus',
  tierCompanionGuidance: 'A szomszédos kerekesszékes helyet igényli',
  findingBestSeats: 'A legjobb helyeket keressük…',
  findSeats: 'Helyek keresése',
  expandCart: 'Jegypanel megnyitása',
  collapseCart: 'Jegypanel összecsukása',
  continueToCheckout: 'Tovább a fizetéshez',
  secureMore: 'Több rögzítése',
  selectSeats: 'Helyek kiválasztása',
  pickYourSeats: 'Helyválasztás',
  salesClosedPill: 'Az értékesítés lezárult',
  salesClosedCta: 'Az értékesítés lezárult',
  confirmOrCancelSeat: 'Erősítse meg vagy vonja vissza ezt a helyet',
  securingSeats: 'Helyei rögzítése…',
  openingCheckout: 'Biztonságos fizetés megnyitása…',
  testModeExplained:
      'Az itteni foglalások nem valósak, és nem terhelünk meg semmilyen kártyát',
  displayOptions: 'Megjelenítési beállítások',
  companionSeatsNote: 'A mellettük lévő kísérőhelyek továbbra is választhatók',
  zoomIn: 'Nagyítás',
  zoomOut: 'Kicsinyítés',
  rotateVenue: 'Húzza a helyszín forgatásához',
  moveVenue: 'Húzza a helyszín mozgatásához',
  mapView: 'Ülésterv',
  flat2dMap: 'Sík 2D ülésterv',
  interactive3dVenueView: 'Interaktív 3D helyszínnézet',
  venueView: 'Helyszínnézet',
  listView: 'Lista',
  chooseFromList: 'Helyek választása listából',
  holdLapsedTitle: 'A helyeit felszabadítottuk',
  salesClosed: 'Az értékesítés lezárult',
  salesClosedCopy: 'Az eseményre a jegyértékesítés véget ért.',
  salesClosedToast: 'Az eseményre az értékesítés lezárult.',
  salesNotOpenPill: 'Az értékesítés még nem indult el',
  salesNotOpenCopy: 'Az eseményre a jegyek még nincsenek értékesítésben.',
  salesCloseTitle: 'Az online jegyértékesítés lezárult',
  salesCloseVenue: 'Jegyet továbbra is vehet a helyszíni jegypénztárban.',
  salesCloseSwitch:
      'Az online jegyértékesítés épp most zárult le. Az ülésrend most már csak megtekinthető.',
  salesCloseTap:
      'Nem lehet helyet választani: az online jegyértékesítés lezárult',
  eventEndedTitle: 'Ez az esemény véget ért',
  eventEndedToast: 'Ez az esemény véget ért.',
  soldOutEyebrow: 'Ez az esemény',
  soldOutTitle: 'Elfogyott',
  soldOutCopy: 'Jelenleg nincs szabad számozott hely erre az eseményre.',
  holdExpired: 'A foglalása lejárt. A helyek felszabadultak. Válasszon újra.',
  addingEllipsis: 'Hozzáadás…',
  moreTimeAdded: 'Több időt adtunk. A helyei továbbra is le vannak foglalva.',
  couldNotAddMoreTime:
      'Nem sikerült több időt adni. Kérjük, most menjen a fizetéshez.',
  seatsJustTaken: 'Egy vagy több helyet az imént elvittek. Válasszon újra.',
  ticketTypeSoldOut: 'Ez a jegytípus elfogyott. Próbáljon másik jegytípust.',
  seatsNoLongerAvailableTryAnother:
      'Azok a helyek már nem elérhetők. Próbáljon más darabszámot vagy jegytípust.',
  companionPairRequired:
      'Minden kísérőjegyhez válassza ki a szomszédos kerekesszékes helyet.',
  ticketOptionNotApplicable:
      'Ez a jegytípus nem érhető el a kiválasztott helyre.',
  maintenancePausedShortly:
      'A foglalás karbantartás miatt néhány percig szünetel. Próbálja újra hamarosan.',
  guestsOnly: 'Ez az esemény meghívott vendégeknek szól.',
  guestChoiceClosed: 'A helyválasztás most nincs nyitva.',
  maxOneTicketForOrder: 'Ehhez a rendeléshez legfeljebb 1 jegyet választhat.',
  tooManyAttempts:
      'Túl sok próbálkozás történt. Várjon egy kicsit, majd próbálja újra.',
  seatHeldForRenewal:
      'Az egyik hely egy szezonbérletesnek van fenntartva, aki még megújíthatja a bérletét. Válasszon másik helyet.',
  seatUnavailable: 'Ez a hely nem elérhető.',
  eventUnavailable: 'Jegyet most nem lehet itt foglalni.',
  savedSeatsNotRestored:
      'A korábbi helyeit nem sikerült visszaállítani. Kérjük, válasszon újra.',
  allSetTitle: 'Minden készen áll',
  confirmedAndOnWay: 'megerősítve. A visszaigazolás úton van.',
  backToMap: 'Vissza az üléstervhez',
  back: 'Vissza',
  mapDidNotLoad: 'Az ülésterv nem töltődött be',
  checkConnection: 'Ellenőrizze a kapcsolatot, és próbálja újra.',
  offline: 'Jelenleg offline',
  backOnline: 'Újra online',
  stillHeld: 'A helyei továbbra is le vannak foglalva.',
  updating: 'Frissítés…',
  takingLonger: 'Ez a szokásosnál tovább tart. Kérjük, várjon…',
  loadingTakingLonger:
      'Az ülésterv betöltése a vártnál tovább tart. Kérjük, várjon…',
  couldNotReachCheckout: 'Nem sikerült elérni a pénztárat.',
  accessPausedTitle: 'Ezek a helyek épp zárolva vannak',
  accessPausedCopy:
      'A szervező szüneteltette ezt a kiválasztást. Próbálja újra néhány perc múlva.',
  accessRevokedTitle: 'Ez a hozzáférési link már nem aktív',
  accessRevokedCopy:
      'Kérjen új linket attól, aki ide küldte, hogy tovább foglalhassa ezeket a helyeket.',
  accessUnverifiedTitle: 'Nem tudtuk ellenőrizni a hozzáférését',
  accessUnverifiedCopy:
      'Továbbra is megvásárolhat mindent, ami szabadként látszik. A többihez való hozzáférésért forduljon ahhoz, aki ide küldte.',
  generalAdmission: 'Számozatlan helyek',
  numberOfGuests: 'Vendégek száma',
  chooseGuestsCopy:
      'Válassza ki, hány vendég ül együtt. Ezt az asztalt kizárólag az Ön társaságának tartjuk fenn.',
  fewerGuests: 'Kevesebb vendég',
  moreGuests: 'Több vendég',
  selectTable: 'Asztal kiválasztása',
  updateTable: 'Asztal frissítése',
  removeWord: 'Eltávolítás',
  floorWord: 'Emelet',
  totalWord: 'Összesen',
  adjustSelection: 'Helykiválasztás módosítása',
  backToSeatMap: 'Vissza az üléstervhez',
  chooseSeats: 'Válassza ki a helyeit',
  chooseTickets: 'Válasszon jegyeket',
  placeWord: 'HELY',
  guestsWord: 'Vendégek',
  tableWord: 'Asztal',
  ticketWord: 'Jegy',
  passport: 'Hely adatlapja',
  venue3D: '3D',
  venueZone: 'Helyszínzóna',
  venueMapHint:
      'A helyeket az ülésterv körüli vezérlőkkel lehet kiválasztani: fölötte az ársáv, alatta a szektorvezérlők, legalul pedig a jegypanel.',
  previousSeat: 'Előző hely',
  nextSeat: 'Következő hely',
  orbitMode: 'Helyszín forgatása',
  panMode: 'Helyszín mozgatása',
  openInteractive3dVenue: 'Interaktív 3D helyszín megnyitása',
  showSeatsFor: 'HELYEK MEGJELENÍTÉSE A KÖVETKEZŐKHÖZ',
  accessJumpFirstSection: 'Ugrás az első szektorra',
  accessJumpNextSection: 'Ugrás a következő szektorra',
  fewerTickets: 'Kevesebb jegy',
  moreTickets: 'Több jegy',
  addTickets: 'Jegyek hozzáadása',
  noSelectableSeats: 'Jelenleg nincs választható szabad hely.',
  confirmYourTickets: 'Erősítse meg a jegyeit',
  seatsSecuredOpeningCheckout: 'Helyek rögzítve. Fizetés megnyitása…',
  holdInCheckoutTitle: 'A helyei már a fizetésnél vannak',
  holdInCheckoutBody:
      'Fejezze be a fizetést, hogy megtartsa őket. Ha más helyeket választana, előbb szabadítsa fel ezeket — visszakerülnek az eladásba.',
  releaseAndChangeSeats: 'Felszabadítás és helycsere',
  holdAlreadyHeldTitle: 'A helyei már le vannak foglalva',
  holdAlreadyHeldBody: 'Lépjen tovább a fizetéshez, hogy megtartsa őket.',
  accessExpiredTitle: 'A helyválasztási munkamenete lejárt',
  accessExpiredCopy:
      'A folytatáshoz töltse be újra az üléstervet. A kosarában lévő helyek az időzítő lejártáig lefoglalva maradnak.',
  dismissError: 'Hiba bezárása',
  testModeLong: 'Tesztüzemmód · nem foglal semmit',
  seatRemoved: 'Jegy eltávolítva',
  reloadSeatMap: 'Ülésterv újratöltése',
  seatsTogether: 'Egymás melletti helyek',
  moreSeats: 'Több hely',
  fewerSeats: 'Kevesebb hely',
  lookAround: 'Körülnézés',
  aisleSeat: 'Sorszéli hely',
  entrance: 'Bejárat',
  resale: 'Viszonteladás',
  resaleHolder: 'Ezt a helyet a tulajdonosa árulja.',
  howManyTickets: 'Hány jegy?',
  bookWholeArea: 'A teljes terület foglalása',
  bookWord: 'Foglalás',
  addTable: 'Asztal hozzáadása',
  wholeTable: 'A teljes asztal',
  removeTable: 'Asztal eltávolítása',
  changeWord: 'Módosítás',
  accessNeeds: <String, String>{
    'wheelchair': 'Kerekesszékes hely',
    'companion': 'Kísérőhely',
    'semi-ambulatory': 'Korlátozott mozgásképesség',
    'designated-aisle': 'Sorszél / átülés',
    'step-free': 'Lépcsőmentes',
    'hearing': 'Hallássegítő rendszer',
    'cart': 'Élő feliratozás',
    'sign-language': 'Jelnyelv',
    'low-vision': 'Gyengénlátó',
    'sensory-friendly': 'Ingerszegény',
    'plus-size': 'Szélesebb hely',
    'lift-armrest': 'Felhajtható kartámasz',
  },
  boothTypes: <String, String>{
    'inline': 'Soros stand · 1 nyitott oldal',
    'corner': 'Sarokstand · 2 nyitott oldal',
    'peninsula': 'Félszigetstand · 3 nyitott oldal',
    'island': 'Szigetstand · 4 nyitott oldal',
  },
  seatsLeft: _seatsLeftHu,
  moreCount: _moreCountHu,
  addMinutes: _addMinutesHu,
  fromPrice: _fromPriceHu,
  sightline: _sightlineHu,
  secureMoreAndCheckout: _secureMoreAndCheckoutHu,
  accessFreeCount: _accessFreeCountHu,
  seatJustTakenByAnother: _seatJustTakenByAnotherHu,
  labelNoLongerAvailable: _labelNoLongerAvailableHu,
  labelsNoLongerAvailable: _labelsNoLongerAvailableHu,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherHu,
  maxTicketsForOrder: _maxTicketsForOrderHu,
  couldNotRemoveLabel: _couldNotRemoveLabelHu,
  peekSecured: _peekSecuredHu,
  venueMap: _venueMapHu,
  accessibleStep: _accessibleStepHu,
  chooseMinMaxGuests: _chooseMinMaxGuestsHu,
  chooseMore: _chooseMoreHu,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeHu,
  accessNeedWithCount: _accessNeedWithCountHu,
  rowSeat: _rowSeatHu,
  rowSeats: _rowSeatsHu,
  placeSeat: _placeSeatHu,
  placeSeats: _placeSeatsHu,
  seatAlone: _seatAloneHu,
  seatsAlone: _seatsAloneHu,
  seatRange: _seatRangeHu,
  listPair: _listPairHu,
  listMiddle: _listMiddleHu,
  listLast: _listLastHu,
  priceEach: _priceEachHu,
  perGuestPrice: _perGuestPriceHu,
  addTableFor: _addTableForHu,
  atThisTable: _atThisTableHu,
  wholeTableNote: _wholeTableNoteHu,
  keepGuests: _keepGuestsHu,
  changeGuests: _changeGuestsHu,
  ticketCount: _ticketCountHu,
  findBestSeats: _findBestSeatsHu,
  reselectSeats: _reselectSeatsHu,
  seatsFree: _seatsFreeHu,
  seatsLeftInSection: _seatsLeftInSectionHu,
  holdLapsedStillFree: _holdLapsedStillFreeHu,
  holdLapsedSomeTaken: _holdLapsedSomeTakenHu,
  holdLapsedAllTaken: _holdLapsedAllTakenHu,
  accessibleSections: _accessibleSectionsHu,
  placesAvailable: _placesAvailableHu,
  removeTickets: _removeTicketsHu,
  holdMinutesLeft: _holdMinutesLeftHu,
  holdSecondsLeft: _holdSecondsLeftHu,
  holdLapsedBody: _holdLapsedBodyHu,
  seatsNotRecovered: _seatsNotRecoveredHu,
  activeFilters: _activeFiltersHu,
  accessibilityFiltersActive: _accessibilityFiltersActiveHu,
  onlyLeft: _onlyLeftHu,
  maintenancePaused: _maintenancePausedHu,
  addSeats: _addSeatsHu,
  removeSeats: _removeSeatsHu,
  soldTogether: _soldTogetherHu,
  guestCount: _guestCountHu,
  salesCloseHeld: _salesCloseHeldHu,
  addTicketsFor: _addTicketsForHu,
  continueWithTotal: _continueWithTotalHu,
);
