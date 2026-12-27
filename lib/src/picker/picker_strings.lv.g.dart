// GENERATED — do not edit.
//
// Source: design/locale_strings.json (lv)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftLv(int count) => 'Atlicis $count';

String _moreCountLv(int count) => '+$count vairāk';

String _addMinutesLv(int minutes) => '+$minutes min';

String _fromPriceLv(String money) => 'No $money';

String _sightlineLv(String metres) => '≈ $metres m līdz skatuvei';

String _secureMoreAndCheckoutLv(int count) => 'Nodrošināt vēl $count un maksāt';

String _accessFreeCountLv(int count) => '$count brīvas';

String _seatJustTakenByAnotherLv(String label) =>
    'Vietu $label tikko aizņēma cits pircējs.';

String _labelNoLongerAvailableLv(String label) =>
    '$label vairs nav pieejama. Izvēlieties citu vietu.';

String _labelsNoLongerAvailableLv(String labels) =>
    '$labels vairs nav pieejamas. Izvēlieties citu grupu.';

String _couldNotFindSeatsTogetherLv(int count) =>
    'Neatradām $count vietas blakus. Mēģiniet mazāk vietu vai citu biļetes veidu.';

String _maxTicketsForOrderLv(int count) =>
    'Šim pasūtījumam varat izvēlēties līdz $count biļetēm.';

String _couldNotRemoveLabelLv(String label) =>
    'Neizdevās noņemt $label. Rezervācija nav mainījusies.';

String _peekSecuredLv(int count, String total) =>
    '✓ $count nodrošinātas · $total. Vēl nekas netiks norakstīts';

String _venueMapLv(String venue) => 'Vietu plāns: $venue';

String _accessibleStepLv(int index, int total) => '$index no $total';

String _chooseMinMaxGuestsLv(int min, int max) =>
    'Izvēlieties no $min līdz $max viesiem.';

String _chooseMoreLv(int count) => 'Izvēlēties vēl $count';

String _seatsHeldForNeedMoreTimeLv(String time) =>
    'Jūsu vietas rezervētas vēl $time. Vai nepieciešams vairāk laika?';

String _accessNeedWithCountLv(String need, int count) => '$need · $count';

String _rowSeatLv(String row, String seat) => 'Rinda $row, vieta $seat';

String _rowSeatsLv(String row, String seats) => 'Rinda $row, vietas $seats';

String _placeSeatLv(String place, String seat) => '$place, vieta $seat';

String _placeSeatsLv(String place, String seats) => '$place, vietas $seats';

String _seatAloneLv(String seat) => 'Vieta $seat';

String _seatsAloneLv(String seats) => 'Vietas $seats';

String _seatRangeLv(String from, String to) => 'no $from līdz $to';

String _listPairLv(String first, String second) => '$first un $second';

String _listMiddleLv(String first, String second) => '$first, $second';

String _listLastLv(String first, String second) => '$first un $second';

String _priceEachLv(String price) => '$price par vietu';

String _perGuestPriceLv(String price) => '$price par viesi';

String _addTableForLv(int count) => 'Pievienot galdu, viesi: $count';

String _atThisTableLv(int min, int max) => 'Pie šī galda: $min–$max';

String _wholeTableNoteLv(String guests) => '$guests. Neviens cits šeit nesēž.';

String _keepGuestsLv(String guests) => 'Paturēt: $guests';

String _changeGuestsLv(String guests) => 'Mainīt: $guests';

String _ticketCountLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => '$count biļešu',
  PickerPluralCategory.one => '$count biļete',
  _ => '$count biļetes',
};

String _findBestSeatsLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Atrast $count labāko vietu',
      PickerPluralCategory.one => 'Atrast $count labāko vietu',
      _ => 'Atrast $count labākās vietas',
    };

String _reselectSeatsLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Izvēlēties tās vēlreiz',
      PickerPluralCategory.one => 'Izvēlēties to vēlreiz',
      _ => 'Izvēlēties tās vēlreiz',
    };

String _seatsFreeLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => '$count vietu',
  PickerPluralCategory.one => '$count vieta',
  _ => '$count vietas',
};

String _seatsLeftInSectionLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Atlikušas $count vietu',
      PickerPluralCategory.one => 'Atlikusi $count vieta',
      _ => 'Atlikušas $count vietas',
    };

String _holdLapsedStillFreeLv(int count) => switch (pickerPluralCategory(
  'lv',
  count,
)) {
  PickerPluralCategory.zero =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom. Šīs vietas joprojām ir brīvas.',
  PickerPluralCategory.one =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom. Šī vieta joprojām ir brīva.',
  _ =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom. Šīs vietas joprojām ir brīvas.',
};

String _holdLapsedSomeTakenLv(int count) => switch (pickerPluralCategory(
  'lv',
  count,
)) {
  PickerPluralCategory.zero =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un $count no šīm vietām jau ir aizņemtas. Pārējās joprojām ir brīvas.',
  PickerPluralCategory.one =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un $count no šīm vietām jau ir aizņemta. Pārējās joprojām ir brīvas.',
  _ =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un $count no šīm vietām jau ir aizņemtas. Pārējās joprojām ir brīvas.',
};

String _holdLapsedAllTakenLv(int count) => switch (pickerPluralCategory(
  'lv',
  count,
)) {
  PickerPluralCategory.zero =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un šīs vietas jau ir aizņemtas.',
  PickerPluralCategory.one =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un šī vieta jau ir aizņemta.',
  _ =>
    'Jūsu rezervējums beidzās, kamēr bijāt prom, un šīs vietas jau ir aizņemtas.',
};

String _accessibleSectionsLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => '$count sektori',
      PickerPluralCategory.one => '$count sektors',
      _ => '$count sektori',
    };

String _placesAvailableLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Pašlaik pieejamas $count vietas',
      PickerPluralCategory.one => 'Pašlaik pieejama $count vieta',
      _ => 'Pašlaik pieejamas $count vietas',
    };

String _removeTicketsLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Noņemt $count biļetes',
      PickerPluralCategory.one => 'Noņemt $count biļeti',
      _ => 'Noņemt $count biļetes',
    };

String _holdMinutesLeftLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Atlikušas $count minūtes',
      PickerPluralCategory.one => 'Atlikusi $count minūte',
      _ => 'Atlikušas $count minūtes',
    };

String _holdSecondsLeftLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Atlikušas $count sekundes',
      PickerPluralCategory.one => 'Atlikusi $count sekunde',
      _ => 'Atlikušas $count sekundes',
    };

String _holdLapsedBodyLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Tās bija rezervētas uz $count minūtēm.',
      PickerPluralCategory.one => 'Tās bija rezervētas uz $count minūti.',
      _ => 'Tās bija rezervētas uz $count minūtēm.',
    };

String _seatsNotRecoveredLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => '$count vietas neizdevās atgūt',
      PickerPluralCategory.one => '$count vietu neizdevās atgūt',
      _ => '$count vietas neizdevās atgūt',
    };

String _activeFiltersLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => '$count filtri',
      PickerPluralCategory.one => '$count filtrs',
      _ => '$count filtri',
    };

String _accessibilityFiltersActiveLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => '$count pieejamības filtri ir ieslēgti',
      PickerPluralCategory.one => '$count pieejamības filtrs ir ieslēgts',
      _ => '$count pieejamības filtri ir ieslēgti',
    };

String _onlyLeftLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => 'Atlikušas $count vietu',
  PickerPluralCategory.one => 'Atlikusi $count vieta',
  _ => 'Atlikušas $count vietas',
};

String _maintenancePausedLv(int count) => switch (pickerPluralCategory(
  'lv',
  count,
)) {
  PickerPluralCategory.zero =>
    'Rezervēšana ir apturēta apkopes dēļ. Mēģiniet vēlreiz pēc aptuveni $count minūtēm.',
  PickerPluralCategory.one =>
    'Rezervēšana ir apturēta apkopes dēļ. Mēģiniet vēlreiz pēc aptuveni $count minūtes.',
  _ =>
    'Rezervēšana ir apturēta apkopes dēļ. Mēģiniet vēlreiz pēc aptuveni $count minūtēm.',
};

String _addSeatsLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => 'Pievienot $count vietu',
  PickerPluralCategory.one => 'Pievienot $count vietu',
  _ => 'Pievienot $count vietas',
};

String _removeSeatsLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => 'Noņemt $count vietu',
  PickerPluralCategory.one => 'Noņemt $count vietu',
  _ => 'Noņemt $count vietas',
};

String _soldTogetherLv(int count) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Šīs $count vietas pārdod kopā.',
      PickerPluralCategory.one => 'Šo $count vietu pārdod kopā.',
      _ => 'Šīs $count vietas pārdod kopā.',
    };

String _guestCountLv(int count) => switch (pickerPluralCategory('lv', count)) {
  PickerPluralCategory.zero => '$count viesu',
  PickerPluralCategory.one => '$count viesis',
  _ => '$count viesi',
};

String _salesCloseHeldLv(int count) => switch (pickerPluralCategory(
  'lv',
  count,
)) {
  PickerPluralCategory.zero =>
    'Jūsu $count vietas joprojām tiek turētas jums. Pabeidziet maksājumu, lai tās paturētu.',
  PickerPluralCategory.one =>
    'Jūsu $count vieta joprojām tiek turēta jums. Pabeidziet maksājumu, lai to paturētu.',
  _ =>
    'Jūsu $count vietas joprojām tiek turētas jums. Pabeidziet maksājumu, lai tās paturētu.',
};

String _addTicketsForLv(int count, String price) =>
    switch (pickerPluralCategory('lv', count)) {
      PickerPluralCategory.zero => 'Pievienot $count biļešu · $price',
      PickerPluralCategory.one => 'Pievienot $count biļeti · $price',
      _ => 'Pievienot $count biļetes · $price',
    };

String _continueWithTotalLv(String money) => 'Turpināt \u00b7 $money';

/// The `lv` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsLv = SeatLayerPickerStrings(
  close: 'Aizvērt',
  overview: 'Norises vieta',
  backToVenue: 'Atpakaļ uz norises vietu',
  cancel: 'Atcelt',
  select: 'Izvēlēties',
  removeSeat: 'Noņemt vietu',
  viewFromHere: 'Skats no šejienes',
  openVenue360: 'Atvērt norises vietu 360°',
  recentre: 'Atkal centrēt uz skatuvi',
  viewFromYourSeat: 'skats no jūsu vietas',
  emptyTrayHint:
      'Pieskarieties vietai plānā vai ļaujiet mums izvēlēties labākās pieejamās jums.',
  anyTicketType: 'Jebkurš biļetes veids',
  anyVenueZone: 'Jebkura zona',
  bestSeats: 'Labākās vietas',
  showLess: 'Rādīt mazāk',
  undo: 'Atsaukt',
  holdAndCheckout: 'Rezervēt vietas un maksāt',
  poweredBy: 'Darbojas ar SeatLayer',
  testMode: 'Testa režīms',
  accessibility: 'Pieejamības un krāsu iestatījumi',
  accessibilityTitle: 'Pieejamības un krāsu iestatījumi',
  fitVenue: 'Rādīt visu norises vietu',
  fitWholeVenue: 'Rādīt visu norises vietu',
  loading: 'Ielādējam vietu plānu…',
  errorMessage: 'Vietu plāns neielādējās',
  retry: 'Mēģināt vēlreiz',
  accessRefresh: 'Pārlādēt',
  noSeatsSelected: 'Nav izvēlēta neviena vieta',
  findBestSeatsCta: 'Atrast labākās vietas',
  organizerNote: 'Organizatora piezīme',
  accessiblePhysicalSeat: 'Pieejama fiziska vieta',
  emptyWheelchairSpace: 'Brīva ratiņkrēsla vieta',
  findSeatsTogether: 'Atrast vietas blakus',
  aboutBestSeats: 'Par blakus esošu vietu atrašanu',
  closestGroupChosenInstantly: 'Tuvākā pieejamā grupa, izvēlēta uzreiz.',
  hideLimitedView: 'Paslēpt vietas ar ierobežotu skatu',
  colorblindSafe: 'Daltoniķiem draudzīgas krāsas',
  notAvailable: 'Nav pieejams',
  viewGroupTitle: 'SKATS',
  restrictedView: 'Ierobežots skats',
  obstructedView: 'Aizsegts skats',
  premiumSeat: 'Premium vieta',
  continueWord: 'Turpināt',
  allFloors: 'Visi līmeņi',
  levelsAndAreas: 'Līmeņi un zonas',
  levels: 'Līmeņi',
  areas: 'Zonas',
  previousSection: 'Iepriekšējais sektors',
  nextSection: 'Nākamais sektors',
  addSeat: 'Pievienot vietu',
  added: 'Pievienots',
  sectionWord: 'Sektors',
  rowWord: 'Rinda',
  seatWord: 'Vieta',
  seeItIn3D: 'Skatīt 3D',
  viewFromThisSeat: 'Skats no šīs vietas',
  allPrices: 'Visas cenas',
  ticketPrices: 'Biļešu cenas',
  seatCategories: 'Vietu kategorijas',
  free: 'Bez maksas',
  yourSeats: 'Jūsu vietas',
  ticketType: 'Biļetes veids',
  tierCompanionGuidance: 'Nepieciešama blakus esošā ratiņkrēsla vieta',
  findingBestSeats: 'Meklējam labākās vietas…',
  findSeats: 'Atrast vietas',
  expandCart: 'Atvērt biļešu paneli',
  collapseCart: 'Sakļaut biļešu paneli',
  continueToCheckout: 'Turpināt uz maksājumu',
  secureMore: 'Nodrošināt vairāk',
  selectSeats: 'Izvēlēties vietas',
  pickYourSeats: 'Izvēlieties savas vietas',
  salesClosedPill: 'Pārdošana slēgta',
  salesClosedCta: 'Pārdošana slēgta',
  confirmOrCancelSeat: 'Apstipriniet vai atceliet šo vietu',
  securingSeats: 'Nodrošinām jūsu vietas…',
  openingCheckout: 'Atveram drošo maksājumu…',
  testModeExplained:
      'Rezervācijas šeit nav īstas, un neviena karte netiek apmaksāta',
  displayOptions: 'Attēlojuma iestatījumi',
  companionSeatsNote: 'Blakus esošās pavadoņa vietas paliek izvēlamas',
  zoomIn: 'Tuvināt',
  zoomOut: 'Tālināt',
  rotateVenue: 'Velciet, lai pagrieztu norises vietu',
  moveVenue: 'Velciet, lai pārvietotu norises vietu',
  mapView: 'Plāns',
  flat2dMap: 'Plakans 2D plāns',
  interactive3dVenueView: 'Interaktīvs norises vietas 3D skats',
  venueView: 'Norises vietas skats',
  listView: 'Saraksts',
  chooseFromList: 'Izvēlēties vietas no saraksta',
  holdLapsedTitle: 'Jūsu vietas tika atbrīvotas',
  salesClosed: 'Pārdošana slēgta',
  salesClosedCopy: 'Biļešu pārdošana šim pasākumam ir beigusies.',
  salesClosedToast: 'Pārdošana šim pasākumam ir slēgta.',
  salesNotOpenPill: 'Pārdošana vēl nav sākusies',
  salesNotOpenCopy: 'Biļetes uz šo pasākumu vēl nav pārdošanā.',
  salesCloseTitle: 'Tiešsaistes tirdzniecība ir slēgta',
  salesCloseVenue: 'Biļetes joprojām var iegādāties norises vietas kasē.',
  salesCloseSwitch:
      'Tiešsaistes tirdzniecība tikko slēgta. Sēdvietu plāns tagad ir tikai apskatei.',
  salesCloseTap: 'Vietas nevar izvēlēties: tiešsaistes tirdzniecība ir slēgta',
  eventEndedTitle: 'Šis pasākums ir beidzies',
  eventEndedToast: 'Šis pasākums ir beidzies.',
  soldOutEyebrow: 'Šis pasākums',
  soldOutTitle: 'Izpārdots',
  soldOutCopy: 'Šim pasākumam pašlaik nav pieejamu numurētu vietu.',
  holdExpired:
      'Jūsu rezervācija beidzās. Vietas tika atbrīvotas. Izvēlieties no jauna.',
  addingEllipsis: 'Pievienojam…',
  moreTimeAdded: 'Pievienots laiks. Jūsu vietas joprojām ir rezervētas.',
  couldNotAddMoreTime:
      'Neizdevās pievienot laiku. Dodieties uz maksājumu tagad.',
  seatsJustTaken:
      'Viena vai vairākas vietas tikko tika aizņemtas. Izvēlieties no jauna.',
  ticketTypeSoldOut: 'Šis biļešu veids ir izpārdots. Mēģiniet citu veidu.',
  seatsNoLongerAvailableTryAnother:
      'Šīs vietas vairs nav pieejamas. Mēģiniet citu daudzumu vai biļetes veidu.',
  companionPairRequired:
      'Katrai pavadoņa biļetei izvēlieties blakus esošo ratiņkrēsla vietu.',
  ticketOptionNotApplicable:
      'Šis biļetes variants izvēlētajai vietai nav pieejams.',
  maintenancePausedShortly:
      'Rezervēšana uz dažām minūtēm ir apturēta apkopes dēļ. Mēģiniet vēlreiz pēc brīža.',
  guestsOnly: 'Šis pasākums ir paredzēts ielūgtajiem viesiem.',
  guestChoiceClosed: 'Vietu izvēle pašlaik nav atvērta.',
  maxOneTicketForOrder: 'Šim pasūtījumam varat izvēlēties līdz 1 biļetei.',
  tooManyAttempts:
      'Pārāk daudz mēģinājumu. Uzgaidiet brīdi un mēģiniet vēlreiz.',
  seatHeldForRenewal:
      'Viena no šīm vietām tiek turēta abonementa īpašniekam, kurš to vēl var pagarināt. Izvēlieties citu vietu.',
  seatUnavailable: 'Šī vieta nav pieejama.',
  eventUnavailable: 'Pašlaik šeit nevar rezervēt biļetes.',
  savedSeatsNotRestored:
      'Jūsu iepriekšējās vietas neizdevās atjaunot. Lūdzu, izvēlieties vēlreiz.',
  allSetTitle: 'Viss ir gatavs',
  confirmedAndOnWay: 'apstiprināts. Apstiprinājums jau ceļā.',
  backToMap: 'Atpakaļ uz plānu',
  back: 'Atpakaļ',
  mapDidNotLoad: 'Vietu plāns neielādējās',
  checkConnection: 'Pārbaudiet savienojumu un mēģiniet vēlreiz.',
  offline: 'Jūs esat bezsaistē',
  backOnline: 'Atkal tiešsaistē',
  stillHeld: 'Jūsu vietas joprojām ir rezervētas.',
  updating: 'Atjauninām…',
  takingLonger: 'Tas aizņem ilgāk nekā parasti. Lūdzu, uzgaidiet…',
  loadingTakingLonger:
      'Vietu plāns ielādējas ilgāk nekā parasti. Lūdzu, uzgaidiet…',
  couldNotReachCheckout: 'Neizdevās sasniegt maksājumu.',
  accessPausedTitle: 'Šīs vietas pašlaik ir rezervētas',
  accessPausedCopy:
      'Organizators ir apturējis šo izvēli. Mēģiniet vēlreiz pēc dažām minūtēm.',
  accessRevokedTitle: 'Šī piekļuves saite vairs nav aktīva',
  accessRevokedCopy:
      'Palūdziet jaunu saiti tam, kas to jums nosūtīja, lai turpinātu rezervēt šīs vietas.',
  accessUnverifiedTitle: 'Neizdevās pārbaudīt jūsu piekļuvi',
  accessUnverifiedCopy:
      'Joprojām varat iegādāties visu, kas rādīts kā pieejams. Par piekļuvi pārējam sazinieties ar to, kas jums nosūtīja saiti.',
  generalAdmission: 'Nenumurētas vietas',
  numberOfGuests: 'Viesu skaits',
  chooseGuestsCopy:
      'Izvēlieties, cik viesu sēdēs kopā. Šis galds tiek rezervēts tikai jūsu kompānijai.',
  fewerGuests: 'Mazāk viesu',
  moreGuests: 'Vairāk viesu',
  selectTable: 'Izvēlēties galdu',
  updateTable: 'Atjaunināt galdu',
  removeWord: 'Noņemt',
  floorWord: 'Stāvs',
  totalWord: 'Kopā',
  adjustSelection: 'Pielāgot vietu izvēli',
  backToSeatMap: 'Atpakaļ uz vietu plānu',
  chooseSeats: 'Izvēlieties savas vietas',
  chooseTickets: 'Izvēlieties biļetes',
  placeWord: 'VIETA',
  guestsWord: 'Viesi',
  tableWord: 'Galds',
  ticketWord: 'Biļete',
  passport: 'Vietas profils',
  venue3D: '3D',
  venueZone: 'Norises vietas zona',
  venueMapHint:
      'Vietas izvēlas ar vadīklām ap plānu: cenu joslu virs tā, sektoru vadīklām zem tā un biļešu paneli apakšā.',
  previousSeat: 'Iepriekšējā vieta',
  nextSeat: 'Nākamā vieta',
  orbitMode: 'Pagriezt norises vietu',
  panMode: 'Pārvietot norises vietu',
  openInteractive3dVenue: 'Atvērt interaktīvu norises vietas 3D skatu',
  showSeatsFor: 'RĀDĪT PIEMĒROTĀS VIETAS',
  accessJumpFirstSection: 'Pāriet uz pirmo sektoru',
  accessJumpNextSection: 'Pāriet uz nākamo sektoru',
  fewerTickets: 'Mazāk biļešu',
  moreTickets: 'Vairāk biļešu',
  addTickets: 'Pievienot biļetes',
  noSelectableSeats: 'Pašlaik nav pieejamu vietu, ko izvēlēties.',
  confirmYourTickets: 'Apstiprināt biļetes',
  seatsSecuredOpeningCheckout: 'Vietas nodrošinātas. Atveram maksājumu…',
  holdInCheckoutTitle: 'Jūsu vietas jau ir maksājuma procesā',
  holdInCheckoutBody:
      'Pabeidziet maksājumu, lai tās paturētu. Lai izvēlētos citas vietas, vispirms atbrīvojiet šīs — tās atgriezīsies pārdošanā.',
  releaseAndChangeSeats: 'Atbrīvot un mainīt vietas',
  holdAlreadyHeldTitle: 'Jūsu vietas jau ir rezervētas',
  holdAlreadyHeldBody: 'Turpiniet uz maksājumu, lai tās paturētu.',
  accessExpiredTitle: 'Jūsu vietu izvēles sesija ir beigusies',
  accessExpiredCopy:
      'Pārlādējiet vietu plānu, lai turpinātu. Vietas, kas jau ir jūsu grozā, paliek rezervētas, līdz beidzas taimeris.',
  dismissError: 'Aizvērt kļūdas paziņojumu',
  testModeLong: 'Testa režīms · nekas netiek rezervēts',
  seatRemoved: 'Biļete noņemta',
  reloadSeatMap: 'Pārlādēt vietu plānu',
  seatsTogether: 'Vietas blakus',
  moreSeats: 'Vairāk vietu',
  fewerSeats: 'Mazāk vietu',
  lookAround: 'Paskatīties apkārt',
  aisleSeat: 'Vieta pie ejas',
  entrance: 'Ieeja',
  resale: 'Tālākpārdošana',
  resaleHolder: 'Šīs vietas īpašnieks to pārdod.',
  howManyTickets: 'Cik biļešu?',
  bookWholeArea: 'Rezervēt visu zonu',
  bookWord: 'Rezervēt',
  addTable: 'Pievienot galdu',
  wholeTable: 'Viss galds',
  removeTable: 'Noņemt galdu',
  changeWord: 'Mainīt',
  accessNeeds: <String, String>{
    'wheelchair': 'Ratiņkrēsla vieta',
    'companion': 'Pavadoņa vieta',
    'semi-ambulatory': 'Ierobežota kustība',
    'designated-aisle': 'Eja / pārsēšanās',
    'step-free': 'Bez pakāpieniem',
    'hearing': 'Dzirdes atbalsts',
    'cart': 'Tiešraides subtitri',
    'sign-language': 'Zīmju valoda',
    'low-vision': 'Vājredzība',
    'sensory-friendly': 'Sensori draudzīga',
    'plus-size': 'Platāka vieta',
    'lift-armrest': 'Paceļams roku balsts',
  },
  boothTypes: <String, String>{
    'inline': 'Rindas stends · 1 atvērta mala',
    'corner': 'Stūra stends · 2 atvērtas malas',
    'peninsula': 'Pussalas stends · 3 atvērtas malas',
    'island': 'Salas stends · 4 atvērtas malas',
  },
  seatsLeft: _seatsLeftLv,
  moreCount: _moreCountLv,
  addMinutes: _addMinutesLv,
  fromPrice: _fromPriceLv,
  sightline: _sightlineLv,
  secureMoreAndCheckout: _secureMoreAndCheckoutLv,
  accessFreeCount: _accessFreeCountLv,
  seatJustTakenByAnother: _seatJustTakenByAnotherLv,
  labelNoLongerAvailable: _labelNoLongerAvailableLv,
  labelsNoLongerAvailable: _labelsNoLongerAvailableLv,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherLv,
  maxTicketsForOrder: _maxTicketsForOrderLv,
  couldNotRemoveLabel: _couldNotRemoveLabelLv,
  peekSecured: _peekSecuredLv,
  venueMap: _venueMapLv,
  accessibleStep: _accessibleStepLv,
  chooseMinMaxGuests: _chooseMinMaxGuestsLv,
  chooseMore: _chooseMoreLv,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeLv,
  accessNeedWithCount: _accessNeedWithCountLv,
  rowSeat: _rowSeatLv,
  rowSeats: _rowSeatsLv,
  placeSeat: _placeSeatLv,
  placeSeats: _placeSeatsLv,
  seatAlone: _seatAloneLv,
  seatsAlone: _seatsAloneLv,
  seatRange: _seatRangeLv,
  listPair: _listPairLv,
  listMiddle: _listMiddleLv,
  listLast: _listLastLv,
  priceEach: _priceEachLv,
  perGuestPrice: _perGuestPriceLv,
  addTableFor: _addTableForLv,
  atThisTable: _atThisTableLv,
  wholeTableNote: _wholeTableNoteLv,
  keepGuests: _keepGuestsLv,
  changeGuests: _changeGuestsLv,
  ticketCount: _ticketCountLv,
  findBestSeats: _findBestSeatsLv,
  reselectSeats: _reselectSeatsLv,
  seatsFree: _seatsFreeLv,
  seatsLeftInSection: _seatsLeftInSectionLv,
  holdLapsedStillFree: _holdLapsedStillFreeLv,
  holdLapsedSomeTaken: _holdLapsedSomeTakenLv,
  holdLapsedAllTaken: _holdLapsedAllTakenLv,
  accessibleSections: _accessibleSectionsLv,
  placesAvailable: _placesAvailableLv,
  removeTickets: _removeTicketsLv,
  holdMinutesLeft: _holdMinutesLeftLv,
  holdSecondsLeft: _holdSecondsLeftLv,
  holdLapsedBody: _holdLapsedBodyLv,
  seatsNotRecovered: _seatsNotRecoveredLv,
  activeFilters: _activeFiltersLv,
  accessibilityFiltersActive: _accessibilityFiltersActiveLv,
  onlyLeft: _onlyLeftLv,
  maintenancePaused: _maintenancePausedLv,
  addSeats: _addSeatsLv,
  removeSeats: _removeSeatsLv,
  soldTogether: _soldTogetherLv,
  guestCount: _guestCountLv,
  salesCloseHeld: _salesCloseHeldLv,
  addTicketsFor: _addTicketsForLv,
  continueWithTotal: _continueWithTotalLv,
);
