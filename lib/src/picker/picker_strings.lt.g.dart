// GENERATED — do not edit.
//
// Source: design/locale_strings.json (lt)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftLt(int count) => 'Liko $count';

String _moreCountLt(int count) => '+$count daugiau';

String _addMinutesLt(int minutes) => '+$minutes min';

String _fromPriceLt(String money) => 'Nuo $money';

String _sightlineLt(String metres) => '≈ $metres m iki scenos';

String _secureMoreAndCheckoutLt(int count) => 'Užtikrinti dar $count ir mokėti';

String _accessFreeCountLt(int count) => 'Laisvų: $count';

String _seatJustTakenByAnotherLt(String label) =>
    'Vietą $label ką tik užėmė kitas pirkėjas.';

String _labelNoLongerAvailableLt(String label) =>
    '$label nebepasiekiama. Pasirinkite kitą vietą.';

String _labelsNoLongerAvailableLt(String labels) =>
    '$labels nebepasiekiamos. Pasirinkite kitą grupę.';

String _couldNotFindSeatsTogetherLt(int count) =>
    'Neradome $count vietų greta. Pabandykite mažiau vietų arba kitą bilieto tipą.';

String _maxTicketsForOrderLt(int count) =>
    'Šiame užsakyme galite pasirinkti iki $count bilietų.';

String _couldNotRemoveLabelLt(String label) =>
    'Nepavyko pašalinti $label. Rezervacija nepakito.';

String _peekSecuredLt(int count, String total) =>
    '✓ $count užtikrinta · $total. Kol kas nieko nenuskaičiuosime';

String _venueMapLt(String venue) => '$venue: vietų planas';

String _accessibleStepLt(int index, int total) => '$index iš $total';

String _chooseMinMaxGuestsLt(int min, int max) =>
    'Pasirinkite nuo $min iki $max svečių.';

String _chooseMoreLt(int count) => 'Pasirinkite dar $count';

String _seatsHeldForNeedMoreTimeLt(String time) =>
    'Jūsų vietos rezervuotos dar $time. Reikia daugiau laiko?';

String _accessNeedWithCountLt(String need, int count) => '$need · $count';

String _rowSeatLt(String row, String seat) => 'Eilė $row, vieta $seat';

String _rowSeatsLt(String row, String seats) => 'Eilė $row, vietos $seats';

String _placeSeatLt(String place, String seat) => '$place, vieta $seat';

String _placeSeatsLt(String place, String seats) => '$place, vietos $seats';

String _seatAloneLt(String seat) => 'Vieta $seat';

String _seatsAloneLt(String seats) => 'Vietos $seats';

String _seatRangeLt(String from, String to) => 'nuo $from iki $to';

String _listPairLt(String first, String second) => '$first ir $second';

String _listMiddleLt(String first, String second) => '$first, $second';

String _listLastLt(String first, String second) => '$first ir $second';

String _priceEachLt(String price) => '$price už vietą';

String _perGuestPriceLt(String price) => '$price vienam svečiui';

String _addTableForLt(int count) => 'Pridėti stalą, svečių: $count';

String _atThisTableLt(int min, int max) => 'Prie šio stalo: $min–$max';

String _wholeTableNoteLt(String guests) => '$guests. Niekas kitas čia nesėdi.';

String _keepGuestsLt(String guests) => 'Palikti: $guests';

String _changeGuestsLt(String guests) => 'Pakeisti: $guests';

String _ticketCountLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => '$count bilietas',
  PickerPluralCategory.few => '$count bilietai',
  PickerPluralCategory.many => '$count bilieto',
  _ => '$count bilietų',
};

String _findBestSeatsLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Rasti $count geriausią vietą',
      PickerPluralCategory.few => 'Rasti $count geriausias vietas',
      PickerPluralCategory.many => 'Rasti $count geriausios vietos',
      _ => 'Rasti $count geriausių vietų',
    };

String _reselectSeatsLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Pasirinkti ją dar kartą',
      PickerPluralCategory.few => 'Pasirinkti jas dar kartą',
      PickerPluralCategory.many => 'Pasirinkti jas dar kartą',
      _ => 'Pasirinkti jas dar kartą',
    };

String _seatsFreeLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => '$count vieta',
  PickerPluralCategory.few => '$count vietos',
  PickerPluralCategory.many => '$count vietos',
  _ => '$count vietų',
};

String _seatsLeftInSectionLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Liko $count vieta',
      PickerPluralCategory.few => 'Liko $count vietos',
      PickerPluralCategory.many => 'Liko $count vietos',
      _ => 'Liko $count vietų',
    };

String _holdLapsedStillFreeLt(int count) => switch (pickerPluralCategory(
  'lt',
  count,
)) {
  PickerPluralCategory.one =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo. Ta vieta vis dar laisva.',
  PickerPluralCategory.few =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo. Tos vietos vis dar laisvos.',
  PickerPluralCategory.many =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo. Tos vietos vis dar laisvos.',
  _ => 'Jūsų rezervacija baigėsi, kol jūsų nebuvo. Tos vietos vis dar laisvos.',
};

String _holdLapsedSomeTakenLt(int count) => switch (pickerPluralCategory(
  'lt',
  count,
)) {
  PickerPluralCategory.one =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir $count iš tų vietų jau užimta. Likusios vis dar laisvos.',
  PickerPluralCategory.few =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir $count iš tų vietų jau užimtos. Likusios vis dar laisvos.',
  PickerPluralCategory.many =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir $count iš tų vietų jau užimtos. Likusios vis dar laisvos.',
  _ =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir $count iš tų vietų jau užimta. Likusios vis dar laisvos.',
};

String _holdLapsedAllTakenLt(int count) => switch (pickerPluralCategory(
  'lt',
  count,
)) {
  PickerPluralCategory.one =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir ta vieta jau užimta.',
  PickerPluralCategory.few =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir tos vietos jau užimtos.',
  PickerPluralCategory.many =>
    'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir tos vietos jau užimtos.',
  _ => 'Jūsų rezervacija baigėsi, kol jūsų nebuvo, ir tos vietos jau užimtos.',
};

String _accessibleSectionsLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => '$count sektorius',
      PickerPluralCategory.few => '$count sektoriai',
      PickerPluralCategory.many => '$count sektoriaus',
      _ => '$count sektorių',
    };

String _placesAvailableLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Šiuo metu laisva $count vieta',
      PickerPluralCategory.few => 'Šiuo metu laisvos $count vietos',
      PickerPluralCategory.many => 'Šiuo metu laisva $count vietos',
      _ => 'Šiuo metu laisva $count vietų',
    };

String _removeTicketsLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Pašalinti $count bilietą',
      PickerPluralCategory.few => 'Pašalinti $count bilietus',
      PickerPluralCategory.many => 'Pašalinti $count bilieto',
      _ => 'Pašalinti $count bilietų',
    };

String _holdMinutesLeftLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Liko $count minutė',
      PickerPluralCategory.few => 'Liko $count minutės',
      PickerPluralCategory.many => 'Liko $count minutės',
      _ => 'Liko $count minučių',
    };

String _holdSecondsLeftLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Liko $count sekundė',
      PickerPluralCategory.few => 'Liko $count sekundės',
      PickerPluralCategory.many => 'Liko $count sekundės',
      _ => 'Liko $count sekundžių',
    };

String _holdLapsedBodyLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Jos buvo rezervuotos $count minutę.',
      PickerPluralCategory.few => 'Jos buvo rezervuotos $count minutes.',
      PickerPluralCategory.many => 'Jos buvo rezervuotos $count minutės.',
      _ => 'Jos buvo rezervuotos $count minučių.',
    };

String _seatsNotRecoveredLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => '$count vietos nepavyko atkurti',
      PickerPluralCategory.few => '$count vietų nepavyko atkurti',
      PickerPluralCategory.many => '$count vietos nepavyko atkurti',
      _ => '$count vietų nepavyko atkurti',
    };

String _activeFiltersLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => '$count filtras',
      PickerPluralCategory.few => '$count filtrai',
      PickerPluralCategory.many => '$count filtro',
      _ => '$count filtrų',
    };

String _accessibilityFiltersActiveLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => '$count prieinamumo filtras įjungtas',
      PickerPluralCategory.few => '$count prieinamumo filtrai įjungti',
      PickerPluralCategory.many => '$count prieinamumo filtro įjungta',
      _ => '$count prieinamumo filtrų įjungta',
    };

String _onlyLeftLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => 'Liko $count vieta',
  PickerPluralCategory.few => 'Liko $count vietos',
  PickerPluralCategory.many => 'Liko $count vietos',
  _ => 'Liko $count vietų',
};

String _maintenancePausedLt(int count) => switch (pickerPluralCategory(
  'lt',
  count,
)) {
  PickerPluralCategory.one =>
    'Rezervavimas pristabdytas dėl techninės priežiūros. Bandykite dar kartą maždaug po $count minutės.',
  PickerPluralCategory.few =>
    'Rezervavimas pristabdytas dėl techninės priežiūros. Bandykite dar kartą maždaug po $count minučių.',
  PickerPluralCategory.many =>
    'Rezervavimas pristabdytas dėl techninės priežiūros. Bandykite dar kartą maždaug po $count minutės.',
  _ =>
    'Rezervavimas pristabdytas dėl techninės priežiūros. Bandykite dar kartą maždaug po $count minučių.',
};

String _addSeatsLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => 'Pridėti $count vietą',
  PickerPluralCategory.few => 'Pridėti $count vietas',
  PickerPluralCategory.many => 'Pridėti $count vietos',
  _ => 'Pridėti $count vietų',
};

String _removeSeatsLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => 'Pašalinti $count vietą',
  PickerPluralCategory.few => 'Pašalinti $count vietas',
  PickerPluralCategory.many => 'Pašalinti $count vietos',
  _ => 'Pašalinti $count vietų',
};

String _soldTogetherLt(int count) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Kartu parduodama $count vieta.',
      PickerPluralCategory.few => 'Kartu parduodamos $count vietos.',
      PickerPluralCategory.many => 'Kartu parduodama $count vietos.',
      _ => 'Kartu parduodama $count vietų.',
    };

String _guestCountLt(int count) => switch (pickerPluralCategory('lt', count)) {
  PickerPluralCategory.one => '$count svečias',
  PickerPluralCategory.few => '$count svečiai',
  PickerPluralCategory.many => '$count svečio',
  _ => '$count svečių',
};

String _salesCloseHeldLt(int count) => switch (pickerPluralCategory(
  'lt',
  count,
)) {
  PickerPluralCategory.one =>
    'Jūsų $count vieta vis dar laikoma jums. Užbaikite mokėjimą, kad ją išlaikytumėte.',
  PickerPluralCategory.few =>
    'Jūsų $count vietos vis dar laikomos jums. Užbaikite mokėjimą, kad jas išlaikytumėte.',
  PickerPluralCategory.many =>
    'Jūsų $count vietos vis dar laikomos jums. Užbaikite mokėjimą, kad jas išlaikytumėte.',
  _ =>
    'Jūsų $count vietų vis dar laikoma jums. Užbaikite mokėjimą, kad jas išlaikytumėte.',
};

String _addTicketsForLt(int count, String price) =>
    switch (pickerPluralCategory('lt', count)) {
      PickerPluralCategory.one => 'Pridėti $count bilietą · $price',
      PickerPluralCategory.few => 'Pridėti $count bilietus · $price',
      PickerPluralCategory.many => 'Pridėti $count bilieto · $price',
      _ => 'Pridėti $count bilietų · $price',
    };

String _continueWithTotalLt(String money) => 'Tęsti \u00b7 $money';

/// The `lt` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsLt = SeatLayerPickerStrings(
  close: 'Uždaryti',
  overview: 'Vieta',
  backToVenue: 'Atgal į vietą',
  cancel: 'Atšaukti',
  select: 'Pasirinkti',
  removeSeat: 'Pašalinti vietą',
  viewFromHere: 'Vaizdas iš čia',
  openVenue360: 'Atverti vietą 360°',
  recentre: 'Vėl centruoti į sceną',
  viewFromYourSeat: 'vaizdas iš jūsų vietos',
  emptyTrayHint:
      'Bakstelėkite vietą plane arba leiskite mums parinkti geriausias laisvas vietas.',
  anyTicketType: 'Bet koks bilieto tipas',
  anyVenueZone: 'Bet kuri zona',
  bestSeats: 'Geriausios vietos',
  showLess: 'Rodyti mažiau',
  undo: 'Atšaukti',
  holdAndCheckout: 'Rezervuoti vietas ir mokėti',
  poweredBy: 'Veikia su SeatLayer',
  testMode: 'Bandymo režimas',
  accessibility: 'Prieinamumo ir spalvų parinktys',
  accessibilityTitle: 'Prieinamumo ir spalvų parinktys',
  fitVenue: 'Rodyti visą renginio vietą',
  fitWholeVenue: 'Rodyti visą renginio vietą',
  loading: 'Įkeliamas vietų planas…',
  errorMessage: 'Vietų planas neįsikėlė',
  retry: 'Bandyti dar kartą',
  accessRefresh: 'Atnaujinti',
  noSeatsSelected: 'Vietų nepasirinkta',
  findBestSeatsCta: 'Rasti geriausias vietas',
  organizerNote: 'Organizatoriaus pastaba',
  accessiblePhysicalSeat: 'Pritaikyta fizinė vieta',
  emptyWheelchairSpace: 'Laisva vieta vežimėliui',
  findSeatsTogether: 'Rasti vietas greta',
  aboutBestSeats: 'Apie vietų šalia viena kitos paiešką',
  closestGroupChosenInstantly: 'Artimiausia laisva grupė, parinkta iškart.',
  hideLimitedView: 'Slėpti vietas su ribotu matomumu',
  colorblindSafe: 'Daltonikams pritaikytos spalvos',
  notAvailable: 'Negalima',
  viewGroupTitle: 'VAIZDAS',
  restrictedView: 'Ribotas matomumas',
  obstructedView: 'Užstotas vaizdas',
  premiumSeat: 'Premium vieta',
  continueWord: 'Tęsti',
  allFloors: 'Visi lygiai',
  levelsAndAreas: 'Lygiai ir sritys',
  levels: 'Lygiai',
  areas: 'Zonos',
  previousSection: 'Ankstesnis sektorius',
  nextSection: 'Kitas sektorius',
  addSeat: 'Pridėti vietą',
  added: 'Pridėta',
  sectionWord: 'Sektorius',
  rowWord: 'Eilė',
  seatWord: 'Vieta',
  seeItIn3D: 'Peržiūrėti 3D',
  viewFromThisSeat: 'Vaizdas iš šios vietos',
  allPrices: 'Visos kainos',
  ticketPrices: 'Bilietų kainos',
  seatCategories: 'Vietų kategorijos',
  free: 'Nemokamai',
  yourSeats: 'Jūsų vietos',
  ticketType: 'Bilieto tipas',
  tierCompanionGuidance: 'Reikalinga gretima vieta vežimėliui',
  findingBestSeats: 'Ieškome geriausių vietų…',
  findSeats: 'Rasti vietas',
  expandCart: 'Atverti bilietų skydelį',
  collapseCart: 'Sutraukti bilietų skydelį',
  continueToCheckout: 'Tęsti į mokėjimą',
  secureMore: 'Užtikrinti daugiau',
  selectSeats: 'Pasirinkti vietas',
  pickYourSeats: 'Pasirinkite savo vietas',
  salesClosedPill: 'Pardavimas uždarytas',
  salesClosedCta: 'Pardavimas uždarytas',
  confirmOrCancelSeat: 'Patvirtinkite arba atšaukite šią vietą',
  securingSeats: 'Užtikriname jūsų vietas…',
  openingCheckout: 'Atidaromas saugus mokėjimas…',
  testModeExplained: 'Užsakymai čia nėra tikri, jokia kortelė nenuskaičiuojama',
  displayOptions: 'Rodymo parinktys',
  companionSeatsNote: 'Greta esančios palydovo vietos lieka pasirenkamos',
  zoomIn: 'Priartinti',
  zoomOut: 'Atitolinti',
  rotateVenue: 'Vilkite, kad pasuktumėte renginio vietą',
  moveVenue: 'Vilkite, kad perkeltumėte renginio vietą',
  mapView: 'Planas',
  flat2dMap: 'Plokščias 2D planas',
  interactive3dVenueView: 'Interaktyvus 3D vietos vaizdas',
  venueView: 'Vietos vaizdas',
  listView: 'Sąrašas',
  chooseFromList: 'Rinktis vietas iš sąrašo',
  holdLapsedTitle: 'Jūsų vietos atlaisvintos',
  salesClosed: 'Pardavimas uždarytas',
  salesClosedCopy: 'Šio renginio bilietų pardavimas baigėsi.',
  salesClosedToast: 'Šio renginio pardavimas uždarytas.',
  salesNotOpenPill: 'Pardavimas dar neprasidėjo',
  salesNotOpenCopy: 'Bilietai į šį renginį dar neparduodami.',
  salesCloseTitle: 'Internetinė prekyba baigta',
  salesCloseVenue: 'Bilietus vis dar galite įsigyti renginio vietos kasoje.',
  salesCloseSwitch:
      'Internetinė prekyba ką tik baigta. Salės schema dabar skirta tik peržiūrai.',
  salesCloseTap: 'Vietų pasirinkti negalima: internetinė prekyba baigta',
  eventEndedTitle: 'Šis renginys baigėsi',
  eventEndedToast: 'Šis renginys baigėsi.',
  soldOutEyebrow: 'Šis renginys',
  soldOutTitle: 'Išparduota',
  soldOutCopy: 'Šiuo metu šiam renginiui nėra laisvų numeruotų vietų.',
  holdExpired:
      'Jūsų rezervacija baigėsi. Vietos atlaisvintos. Rinkitės iš naujo.',
  addingEllipsis: 'Pridedama…',
  moreTimeAdded: 'Pridėta laiko. Jūsų vietos tebėra rezervuotos.',
  couldNotAddMoreTime: 'Nepavyko pridėti laiko. Pereikite prie mokėjimo dabar.',
  seatsJustTaken: 'Viena ar kelios vietos ką tik užimtos. Rinkitės iš naujo.',
  ticketTypeSoldOut: 'Šis bilieto tipas išparduotas. Pabandykite kitą tipą.',
  seatsNoLongerAvailableTryAnother:
      'Tos vietos nebepasiekiamos. Pabandykite kitą kiekį arba bilieto tipą.',
  companionPairRequired:
      'Prie kiekvieno lydinčiojo bilieto pasirinkite gretimą vietą vežimėliui.',
  ticketOptionNotApplicable:
      'Šis bilieto variantas pasirinktai vietai negalimas.',
  maintenancePausedShortly:
      'Rezervavimas kelioms minutėms pristabdytas dėl techninės priežiūros. Netrukus bandykite dar kartą.',
  guestsOnly: 'Šis renginys skirtas pakviestiems svečiams.',
  guestChoiceClosed: 'Vietų pasirinkimas šiuo metu neatidarytas.',
  maxOneTicketForOrder: 'Šiame užsakyme galite pasirinkti iki 1 bilieto.',
  tooManyAttempts:
      'Per daug bandymų. Palaukite akimirką ir bandykite dar kartą.',
  seatHeldForRenewal:
      'Viena iš šių vietų laikoma abonemento turėtojui, kuris dar gali jį pratęsti. Pasirinkite kitą vietą.',
  seatUnavailable: 'Ši vieta neprieinama.',
  eventUnavailable: 'Šiuo metu čia negalima užsisakyti bilietų.',
  savedSeatsNotRestored:
      'Ankstesnių jūsų vietų atkurti nepavyko. Pasirinkite iš naujo.',
  allSetTitle: 'Viskas paruošta',
  confirmedAndOnWay: 'patvirtinta. Patvirtinimas jau pakeliui.',
  backToMap: 'Atgal į planą',
  back: 'Atgal',
  mapDidNotLoad: 'Vietų planas neįsikėlė',
  checkConnection: 'Patikrinkite ryšį ir bandykite dar kartą.',
  offline: 'Esate neprisijungę',
  backOnline: 'Vėl prisijungta',
  stillHeld: 'Jūsų vietos tebėra rezervuotos.',
  updating: 'Atnaujinama…',
  takingLonger: 'Tai trunka ilgiau nei įprasta. Palaukite…',
  loadingTakingLonger: 'Vietų planas įkeliamas ilgiau nei įprastai. Palaukite…',
  couldNotReachCheckout: 'Nepavyko pasiekti apmokėjimo.',
  accessPausedTitle: 'Šios vietos šiuo metu rezervuotos',
  accessPausedCopy:
      'Organizatorius pristabdė šį pasirinkimą. Pabandykite po kelių minučių.',
  accessRevokedTitle: 'Ši prieigos nuoroda nebeaktyvi',
  accessRevokedCopy:
      'Paprašykite naujos nuorodos to, kas ją jums atsiuntė, kad galėtumėte toliau rezervuoti šias vietas.',
  accessUnverifiedTitle: 'Nepavyko patvirtinti jūsų prieigos',
  accessUnverifiedCopy:
      'Vis dar galite įsigyti viską, kas rodoma kaip laisva. Dėl prieigos prie kitų kreipkitės į tą, kas atsiuntė jums nuorodą.',
  generalAdmission: 'Nenumeruotos vietos',
  numberOfGuests: 'Svečių skaičius',
  chooseGuestsCopy:
      'Pasirinkite, kiek svečių sėdės kartu. Šis stalas rezervuojamas tik jūsų kompanijai.',
  fewerGuests: 'Mažiau svečių',
  moreGuests: 'Daugiau svečių',
  selectTable: 'Pasirinkti stalą',
  updateTable: 'Atnaujinti stalą',
  removeWord: 'Pašalinti',
  floorWord: 'Aukštas',
  totalWord: 'Iš viso',
  adjustSelection: 'Koreguoti vietų pasirinkimą',
  backToSeatMap: 'Atgal į vietų planą',
  chooseSeats: 'Pasirinkite savo vietas',
  chooseTickets: 'Pasirinkite bilietus',
  placeWord: 'VIETA',
  guestsWord: 'Svečiai',
  tableWord: 'Stalas',
  ticketWord: 'Bilietas',
  passport: 'Vietos profilis',
  venue3D: '3D',
  venueZone: 'Renginio vietos zona',
  venueMapHint:
      'Vietos renkamos valdikliais aplink planą: kainų juosta virš jo, sektorių valdikliai po juo ir bilietų skydelis apačioje.',
  previousSeat: 'Ankstesnė vieta',
  nextSeat: 'Kita vieta',
  orbitMode: 'Pasukti renginio vietą',
  panMode: 'Perkelti renginio vietą',
  openInteractive3dVenue: 'Atidaryti interaktyvų 3D vietos vaizdą',
  showSeatsFor: 'RODYTI VIETAS:',
  accessJumpFirstSection: 'Eiti į pirmą sektorių',
  accessJumpNextSection: 'Eiti į kitą sektorių',
  fewerTickets: 'Mažiau bilietų',
  moreTickets: 'Daugiau bilietų',
  addTickets: 'Pridėti bilietų',
  noSelectableSeats: 'Šiuo metu nėra vietų, kurias galima pasirinkti.',
  confirmYourTickets: 'Patvirtinkite savo bilietus',
  seatsSecuredOpeningCheckout: 'Vietos užtikrintos. Atidaromas apmokėjimas…',
  holdInCheckoutTitle: 'Jūsų vietos jau laukia apmokėjimo',
  holdInCheckoutBody:
      'Užbaikite apmokėjimą, kad jas išlaikytumėte. Norėdami pasirinkti kitas vietas, pirmiausia atlaisvinkite šias — jos vėl bus parduodamos.',
  releaseAndChangeSeats: 'Atlaisvinti ir keisti vietas',
  holdAlreadyHeldTitle: 'Jūsų vietos jau rezervuotos',
  holdAlreadyHeldBody: 'Pereikite prie apmokėjimo, kad jas išlaikytumėte.',
  accessExpiredTitle: 'Jūsų vietų pasirinkimo sesija baigėsi',
  accessExpiredCopy:
      'Norėdami tęsti, iš naujo įkelkite vietų planą. Vietos, kurios jau yra krepšelyje, lieka rezervuotos, kol baigsis laikmatis.',
  dismissError: 'Uždaryti klaidos pranešimą',
  testModeLong: 'Bandymo režimas · nieko nerezervuojama',
  seatRemoved: 'Bilietas pašalintas',
  reloadSeatMap: 'Iš naujo įkelti vietų planą',
  seatsTogether: 'Vietos greta',
  moreSeats: 'Daugiau vietų',
  fewerSeats: 'Mažiau vietų',
  lookAround: 'Apsidairyti',
  aisleSeat: 'Vieta prie tako',
  entrance: 'Įėjimas',
  resale: 'Perpardavimas',
  resaleHolder: 'Šios vietos turėtojas ją parduoda.',
  howManyTickets: 'Kiek bilietų?',
  bookWholeArea: 'Rezervuoti visą zoną',
  bookWord: 'Rezervuoti',
  addTable: 'Pridėti stalą',
  wholeTable: 'Visas stalas',
  removeTable: 'Pašalinti stalą',
  changeWord: 'Keisti',
  accessNeeds: <String, String>{
    'wheelchair': 'Vieta vežimėliui',
    'companion': 'Palydovo vieta',
    'semi-ambulatory': 'Ribotas judrumas',
    'designated-aisle': 'Takas / persėdimas',
    'step-free': 'Be laiptelių',
    'hearing': 'Klausos pagalba',
    'cart': 'Tiesioginiai subtitrai',
    'sign-language': 'Gestų kalba',
    'low-vision': 'Silpnaregystė',
    'sensory-friendly': 'Jusliškai draugiška',
    'plus-size': 'Platesnė vieta',
    'lift-armrest': 'Pakeliamas porankis',
  },
  boothTypes: <String, String>{
    'inline': 'Eilinis stendas · 1 atvira pusė',
    'corner': 'Kampinis stendas · 2 atviros pusės',
    'peninsula': 'Pusiasalio stendas · 3 atviros pusės',
    'island': 'Salos stendas · 4 atviros pusės',
  },
  seatsLeft: _seatsLeftLt,
  moreCount: _moreCountLt,
  addMinutes: _addMinutesLt,
  fromPrice: _fromPriceLt,
  sightline: _sightlineLt,
  secureMoreAndCheckout: _secureMoreAndCheckoutLt,
  accessFreeCount: _accessFreeCountLt,
  seatJustTakenByAnother: _seatJustTakenByAnotherLt,
  labelNoLongerAvailable: _labelNoLongerAvailableLt,
  labelsNoLongerAvailable: _labelsNoLongerAvailableLt,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherLt,
  maxTicketsForOrder: _maxTicketsForOrderLt,
  couldNotRemoveLabel: _couldNotRemoveLabelLt,
  peekSecured: _peekSecuredLt,
  venueMap: _venueMapLt,
  accessibleStep: _accessibleStepLt,
  chooseMinMaxGuests: _chooseMinMaxGuestsLt,
  chooseMore: _chooseMoreLt,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeLt,
  accessNeedWithCount: _accessNeedWithCountLt,
  rowSeat: _rowSeatLt,
  rowSeats: _rowSeatsLt,
  placeSeat: _placeSeatLt,
  placeSeats: _placeSeatsLt,
  seatAlone: _seatAloneLt,
  seatsAlone: _seatsAloneLt,
  seatRange: _seatRangeLt,
  listPair: _listPairLt,
  listMiddle: _listMiddleLt,
  listLast: _listLastLt,
  priceEach: _priceEachLt,
  perGuestPrice: _perGuestPriceLt,
  addTableFor: _addTableForLt,
  atThisTable: _atThisTableLt,
  wholeTableNote: _wholeTableNoteLt,
  keepGuests: _keepGuestsLt,
  changeGuests: _changeGuestsLt,
  ticketCount: _ticketCountLt,
  findBestSeats: _findBestSeatsLt,
  reselectSeats: _reselectSeatsLt,
  seatsFree: _seatsFreeLt,
  seatsLeftInSection: _seatsLeftInSectionLt,
  holdLapsedStillFree: _holdLapsedStillFreeLt,
  holdLapsedSomeTaken: _holdLapsedSomeTakenLt,
  holdLapsedAllTaken: _holdLapsedAllTakenLt,
  accessibleSections: _accessibleSectionsLt,
  placesAvailable: _placesAvailableLt,
  removeTickets: _removeTicketsLt,
  holdMinutesLeft: _holdMinutesLeftLt,
  holdSecondsLeft: _holdSecondsLeftLt,
  holdLapsedBody: _holdLapsedBodyLt,
  seatsNotRecovered: _seatsNotRecoveredLt,
  activeFilters: _activeFiltersLt,
  accessibilityFiltersActive: _accessibilityFiltersActiveLt,
  onlyLeft: _onlyLeftLt,
  maintenancePaused: _maintenancePausedLt,
  addSeats: _addSeatsLt,
  removeSeats: _removeSeatsLt,
  soldTogether: _soldTogetherLt,
  guestCount: _guestCountLt,
  salesCloseHeld: _salesCloseHeldLt,
  addTicketsFor: _addTicketsForLt,
  continueWithTotal: _continueWithTotalLt,
);
