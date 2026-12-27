// GENERATED — do not edit.
//
// Source: design/locale_strings.json (no)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftNo(int count) => '$count igjen';

String _moreCountNo(int count) => '+$count flere';

String _addMinutesNo(int minutes) => '+$minutes min';

String _fromPriceNo(String money) => 'Fra $money';

String _sightlineNo(String metres) => '≈ $metres m til scenen';

String _secureMoreAndCheckoutNo(int count) => 'Sikre $count til og betal';

String _accessFreeCountNo(int count) => '$count ledige';

String _seatJustTakenByAnotherNo(String label) =>
    'Plass $label ble nettopp tatt av en annen kjøper.';

String _labelNoLongerAvailableNo(String label) =>
    '$label er ikke lenger ledig. Velg en annen plass.';

String _labelsNoLongerAvailableNo(String labels) =>
    '$labels er ikke lenger ledige. Velg en annen gruppe.';

String _couldNotFindSeatsTogetherNo(int count) =>
    'Vi fant ikke $count plasser ved siden av hverandre. Prøv færre plasser eller en annen billettype.';

String _maxTicketsForOrderNo(int count) =>
    'Du kan velge opptil $count billetter til denne bestillingen.';

String _couldNotRemoveLabelNo(String label) =>
    'Kunne ikke fjerne $label. Reservasjonen din er uendret.';

String _peekSecuredNo(int count, String total) =>
    '✓ $count sikret · $total. Du blir ikke belastet ennå';

String _venueMapNo(String venue) => 'Setekart for $venue';

String _accessibleStepNo(int index, int total) => '$index av $total';

String _chooseMinMaxGuestsNo(int min, int max) =>
    'Velg mellom $min og $max gjester.';

String _chooseMoreNo(int count) => 'Velg $count til';

String _seatsHeldForNeedMoreTimeNo(String time) =>
    'Plassene dine er reservert i $time. Trenger du mer tid?';

String _accessNeedWithCountNo(String need, int count) => '$need · $count';

String _rowSeatNo(String row, String seat) => 'Rad $row, plass $seat';

String _rowSeatsNo(String row, String seats) => 'Rad $row, sete $seats';

String _placeSeatNo(String place, String seat) => '$place, plass $seat';

String _placeSeatsNo(String place, String seats) => '$place, sete $seats';

String _seatAloneNo(String seat) => 'Plass $seat';

String _seatsAloneNo(String seats) => 'Sete $seats';

String _seatRangeNo(String from, String to) => '$from til $to';

String _listPairNo(String first, String second) => '$first og $second';

String _listMiddleNo(String first, String second) => '$first, $second';

String _listLastNo(String first, String second) => '$first og $second';

String _priceEachNo(String price) => '$price per plass';

String _perGuestPriceNo(String price) => '$price per gjest';

String _addTableForNo(int count) => 'Legg til bord for $count';

String _atThisTableNo(int min, int max) => '$min til $max ved dette bordet';

String _wholeTableNoteNo(String guests) => '$guests. Ingen andre sitter her.';

String _keepGuestsNo(String guests) => 'Behold $guests';

String _changeGuestsNo(String guests) => 'Endre til $guests';

String _ticketCountNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => '$count billett',
  _ => '$count billetter',
};

String _findBestSeatsNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'Finn $count beste plass',
      _ => 'Finn $count beste plasser',
    };

String _reselectSeatsNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'Velg den på nytt',
      _ => 'Velg dem på nytt',
    };

String _seatsFreeNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => '$count plass',
  _ => '$count plasser',
};

String _seatsLeftInSectionNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count plass igjen',
      _ => '$count plasser igjen',
    };

String _holdLapsedStillFreeNo(int count) => switch (pickerPluralCategory(
  'no',
  count,
)) {
  PickerPluralCategory.one =>
    'Reservasjonen din utløp mens du var borte. Plassen er fortsatt ledig.',
  _ =>
    'Reservasjonen din utløp mens du var borte. Plassene er fortsatt ledige.',
};

String _holdLapsedSomeTakenNo(int count) => switch (pickerPluralCategory(
  'no',
  count,
)) {
  PickerPluralCategory.one =>
    'Reservasjonen din utløp mens du var borte, og $count av plassene er blitt tatt. Resten er fortsatt ledige.',
  _ =>
    'Reservasjonen din utløp mens du var borte, og $count av plassene er blitt tatt. Resten er fortsatt ledige.',
};

String _holdLapsedAllTakenNo(int count) => switch (pickerPluralCategory(
  'no',
  count,
)) {
  PickerPluralCategory.one =>
    'Reservasjonen din utløp mens du var borte, og plassen er blitt tatt.',
  _ => 'Reservasjonen din utløp mens du var borte, og plassene er blitt tatt.',
};

String _accessibleSectionsNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count seksjon',
      _ => '$count seksjoner',
    };

String _placesAvailableNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count plass ledig nå',
      _ => '$count plasser ledige nå',
    };

String _removeTicketsNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'Fjern $count billett',
      _ => 'Fjern $count billetter',
    };

String _holdMinutesLeftNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count minutt igjen',
      _ => '$count minutter igjen',
    };

String _holdSecondsLeftNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count sekund igjen',
      _ => '$count sekunder igjen',
    };

String _holdLapsedBodyNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'De var reservert i $count minutt.',
      _ => 'De var reservert i $count minutter.',
    };

String _seatsNotRecoveredNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count plass kunne ikke reserveres igjen',
      _ => '$count plasser kunne ikke reserveres igjen',
    };

String _activeFiltersNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count filter',
      _ => '$count filtre',
    };

String _accessibilityFiltersActiveNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => '$count tilgjengelighetsfilter er aktivt',
      _ => '$count tilgjengelighetsfiltre er aktive',
    };

String _onlyLeftNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => '$count plass igjen',
  _ => '$count plasser igjen',
};

String _maintenancePausedNo(int count) => switch (pickerPluralCategory(
  'no',
  count,
)) {
  PickerPluralCategory.one =>
    'Bestilling er satt på pause på grunn av vedlikehold. Prøv igjen om cirka $count minutt.',
  _ =>
    'Bestilling er satt på pause på grunn av vedlikehold. Prøv igjen om cirka $count minutter.',
};

String _addSeatsNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => 'Legg til $count plass',
  _ => 'Legg til $count plasser',
};

String _removeSeatsNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => 'Fjern $count plass',
  _ => 'Fjern $count plasser',
};

String _soldTogetherNo(int count) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'Denne $count plassen selges samlet.',
      _ => 'Disse $count plassene selges samlet.',
    };

String _guestCountNo(int count) => switch (pickerPluralCategory('no', count)) {
  PickerPluralCategory.one => '$count gjest',
  _ => '$count gjester',
};

String _salesCloseHeldNo(int count) => switch (pickerPluralCategory(
  'no',
  count,
)) {
  PickerPluralCategory.one =>
    'Din $count plass er fortsatt holdt av til deg. Fullfør betalingen for å beholde den.',
  _ =>
    'Dine $count plasser er fortsatt holdt av til deg. Fullfør betalingen for å beholde dem.',
};

String _addTicketsForNo(int count, String price) =>
    switch (pickerPluralCategory('no', count)) {
      PickerPluralCategory.one => 'Legg til $count billett · $price',
      _ => 'Legg til $count billetter · $price',
    };

String _continueWithTotalNo(String money) => 'Fortsett \u00b7 $money';

/// The `no` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsNo = SeatLayerPickerStrings(
  close: 'Lukk',
  overview: 'Spillested',
  backToVenue: 'Tilbake til arenaen',
  cancel: 'Avbryt',
  select: 'Velg',
  removeSeat: 'Fjern plass',
  viewFromHere: 'Utsikt herfra',
  openVenue360: 'Åpne arenaen i 360°',
  recentre: 'Sentrer på scenen igjen',
  viewFromYourSeat: 'utsikt fra plassen din',
  emptyTrayHint:
      'Trykk på en plass på kartet, eller la oss velge de beste ledige for deg.',
  anyTicketType: 'Hvilken som helst billettype',
  anyVenueZone: 'Hvilken som helst sone',
  bestSeats: 'Beste plassene',
  showLess: 'Vis mindre',
  undo: 'Angre',
  holdAndCheckout: 'Reserver plasser og betal',
  poweredBy: 'Drevet av SeatLayer',
  testMode: 'Testmodus',
  accessibility: 'Tilgjengelighet og farger',
  accessibilityTitle: 'Tilgjengelighet og farger',
  fitVenue: 'Vis hele stedet',
  fitWholeVenue: 'Vis hele stedet',
  loading: 'Laster setekartet…',
  errorMessage: 'Setekartet ble ikke lastet',
  retry: 'Prøv igjen',
  accessRefresh: 'Last på nytt',
  noSeatsSelected: 'Ingen plasser valgt',
  findBestSeatsCta: 'Finn de beste plassene',
  organizerNote: 'Melding fra arrangøren',
  accessiblePhysicalSeat: 'Tilgjengelig fysisk plass',
  emptyWheelchairSpace: 'Ledig rullestolplass',
  findSeatsTogether: 'Finn plasser ved siden av hverandre',
  aboutBestSeats: 'Om å finne plasser sammen',
  closestGroupChosenInstantly: 'Nærmeste ledige gruppe, valgt med én gang.',
  hideLimitedView: 'Skjul plasser med begrenset sikt',
  colorblindSafe: 'Fargeblindvennlige farger',
  notAvailable: 'Ikke tilgjengelig',
  viewGroupTitle: 'VISNING',
  restrictedView: 'Begrenset sikt',
  obstructedView: 'Blokkert sikt',
  premiumSeat: 'Premiumplass',
  continueWord: 'Fortsett',
  allFloors: 'Alle nivåer',
  levelsAndAreas: 'Nivåer og områder',
  levels: 'Nivåer',
  areas: 'Soner',
  previousSection: 'Forrige seksjon',
  nextSection: 'Neste seksjon',
  addSeat: 'Legg til plass',
  added: 'Lagt til',
  sectionWord: 'Seksjon',
  rowWord: 'Rad',
  seatWord: 'Plass',
  seeItIn3D: 'Se den i 3D',
  viewFromThisSeat: 'Utsikt fra denne plassen',
  allPrices: 'Alle priser',
  ticketPrices: 'Billettpriser',
  seatCategories: 'Plasskategorier',
  free: 'Gratis',
  yourSeats: 'Plassene dine',
  ticketType: 'Billettype',
  tierCompanionGuidance: 'Krever den tilstøtende rullestolplassen',
  findingBestSeats: 'Finner de beste plassene…',
  findSeats: 'Finn plasser',
  expandCart: 'Åpne billettpanelet',
  collapseCart: 'Slå sammen billettpanelet',
  continueToCheckout: 'Fortsett til betaling',
  secureMore: 'Sikre flere',
  selectSeats: 'Velg plasser',
  pickYourSeats: 'Velg plassene dine',
  salesClosedPill: 'Salget er stengt',
  salesClosedCta: 'Salget er stengt',
  confirmOrCancelSeat: 'Bekreft eller avbryt denne plassen',
  securingSeats: 'Sikrer plassene dine…',
  openingCheckout: 'Åpner sikker betaling…',
  testModeExplained:
      'Bestillinger her er ikke ekte, og ingen kort blir belastet',
  displayOptions: 'Visningsalternativer',
  companionSeatsNote: 'Ledsagerplassene ved siden av kan fortsatt velges',
  zoomIn: 'Zoom inn',
  zoomOut: 'Zoom ut',
  rotateVenue: 'Dra for å rotere stedet',
  moveVenue: 'Dra for å flytte stedet',
  mapView: 'Kart',
  flat2dMap: 'Flatt 2D-kart',
  interactive3dVenueView: 'Interaktiv 3D-visning av arenaen',
  venueView: 'Arenavisning',
  listView: 'Liste',
  chooseFromList: 'Velg plasser fra en liste',
  holdLapsedTitle: 'Plassene dine ble frigitt',
  salesClosed: 'Salget er stengt',
  salesClosedCopy: 'Billettsalget til dette arrangementet er avsluttet.',
  salesClosedToast: 'Salget til dette arrangementet er stengt.',
  salesNotOpenPill: 'Salget har ikke åpnet ennå',
  salesNotOpenCopy:
      'Billetter til dette arrangementet er ikke lagt ut for salg ennå.',
  salesCloseTitle: 'Nettsalget er stengt',
  salesCloseVenue: 'Du kan fortsatt kjøpe billetter i billettluken på stedet.',
  salesCloseSwitch:
      'Nettsalget ble akkurat stengt. Salkartet er nå bare til visning.',
  salesCloseTap: 'Plasser kan ikke velges: nettsalget er stengt',
  eventEndedTitle: 'Dette arrangementet er over',
  eventEndedToast: 'Dette arrangementet er over.',
  soldOutEyebrow: 'Dette arrangementet',
  soldOutTitle: 'Utsolgt',
  soldOutCopy:
      'Det er ingen nummererte plasser ledige til dette arrangementet akkurat nå.',
  holdExpired:
      'Reservasjonen din har utløpt. Plassene ble frigitt. Velg på nytt.',
  addingEllipsis: 'Legger til…',
  moreTimeAdded: 'Mer tid lagt til. Plassene dine er fortsatt reservert.',
  couldNotAddMoreTime: 'Kunne ikke legge til mer tid. Gå til betaling nå.',
  seatsJustTaken: 'Én eller flere plasser ble nettopp tatt. Velg på nytt.',
  ticketTypeSoldOut: 'Den billettypen er utsolgt. Prøv en annen billettype.',
  seatsNoLongerAvailableTryAnother:
      'De plassene er ikke lenger ledige. Prøv et annet antall eller en annen billettype.',
  companionPairRequired:
      'Velg den tilstøtende rullestolplassen til hver ledsagerbillett.',
  ticketOptionNotApplicable:
      'Det billettvalget er ikke tilgjengelig for den valgte plassen.',
  maintenancePausedShortly:
      'Bestilling er satt på pause i noen minutter på grunn av vedlikehold. Prøv igjen om litt.',
  guestsOnly: 'Dette arrangementet er for inviterte gjester.',
  guestChoiceClosed: 'Plassvalget er ikke åpent akkurat nå.',
  maxOneTicketForOrder: 'Du kan velge opptil 1 billett til denne bestillingen.',
  tooManyAttempts: 'For mange forsøk. Vent litt og prøv igjen.',
  seatHeldForRenewal:
      'Én av disse plassene er holdt av til en sesongkortinnehaver som fortsatt kan fornye den. Velg en annen plass.',
  seatUnavailable: 'Denne plassen er ikke tilgjengelig.',
  eventUnavailable: 'Det kan ikke bestilles billetter her akkurat nå.',
  savedSeatsNotRestored:
      'De tidligere setene dine kunne ikke gjenopprettes. Velg på nytt.',
  allSetTitle: 'Da er alt klart',
  confirmedAndOnWay: 'bekreftet. En bekreftelse er på vei.',
  backToMap: 'Tilbake til kartet',
  back: 'Tilbake',
  mapDidNotLoad: 'Setekartet ble ikke lastet',
  checkConnection: 'Sjekk tilkoblingen og prøv igjen.',
  offline: 'Du er frakoblet',
  backOnline: 'Tilkoblet igjen',
  stillHeld: 'Plassene dine er fortsatt reservert.',
  updating: 'Oppdaterer…',
  takingLonger: 'Dette tar lengre tid enn vanlig. Vent litt…',
  loadingTakingLonger: 'Setekartet bruker lengre tid på å laste. Vent litt…',
  couldNotReachCheckout: 'Fikk ikke kontakt med kassen.',
  accessPausedTitle: 'Disse plassene er sperret akkurat nå',
  accessPausedCopy:
      'Arrangøren har satt dette utvalget på pause. Prøv igjen om noen minutter.',
  accessRevokedTitle: 'Denne tilgangslenken er ikke lenger aktiv',
  accessRevokedCopy:
      'Be den som sendte deg hit om en ny lenke for å fortsette å bestille disse plassene.',
  accessUnverifiedTitle: 'Vi klarte ikke å bekrefte tilgangen din',
  accessUnverifiedCopy:
      'Du kan fortsatt bestille alt som vises som ledig. Kontakt den som sendte deg hit for tilgang til resten.',
  generalAdmission: 'Fri plassering',
  numberOfGuests: 'Antall gjester',
  chooseGuestsCopy:
      'Velg hvor mange gjester som skal sitte sammen. Bordet reserveres utelukkende for selskapet ditt.',
  fewerGuests: 'Færre gjester',
  moreGuests: 'Flere gjester',
  selectTable: 'Velg bord',
  updateTable: 'Oppdater bordet',
  removeWord: 'Fjern',
  floorWord: 'Etasje',
  totalWord: 'Totalt',
  adjustSelection: 'Juster plassvalget',
  backToSeatMap: 'Tilbake til setekartet',
  chooseSeats: 'Velg plassene dine',
  chooseTickets: 'Velg billetter',
  placeWord: 'PLASS',
  guestsWord: 'Gjester',
  tableWord: 'Bord',
  ticketWord: 'Billett',
  passport: 'Plassprofil',
  venue3D: '3D',
  venueZone: 'Sone',
  venueMapHint:
      'Plasser velges med kontrollene rundt kartet: prislinjen over det, seksjonskontrollene under det og billettpanelet nederst.',
  previousSeat: 'Forrige plass',
  nextSeat: 'Neste plass',
  orbitMode: 'Roter arenaen',
  panMode: 'Flytt arenaen',
  openInteractive3dVenue: 'Åpne interaktiv 3D-visning av arenaen',
  showSeatsFor: 'VIS PLASSER FOR',
  accessJumpFirstSection: 'Gå til den første seksjonen',
  accessJumpNextSection: 'Gå til neste seksjon',
  fewerTickets: 'Færre billetter',
  moreTickets: 'Flere billetter',
  addTickets: 'Legg til billetter',
  noSelectableSeats: 'Ingen plasser kan velges akkurat nå.',
  confirmYourTickets: 'Bekreft billettene dine',
  seatsSecuredOpeningCheckout: 'Plassene er sikret. Åpner betaling…',
  holdInCheckoutTitle: 'Plassene dine er allerede i betalingen',
  holdInCheckoutBody:
      'Fullfør betalingen for å beholde dem. Vil du velge andre plasser, må du frigi disse først — de legges ut for salg igjen.',
  releaseAndChangeSeats: 'Frigi og bytt plasser',
  holdAlreadyHeldTitle: 'Plassene dine er allerede reservert',
  holdAlreadyHeldBody: 'Fortsett til betaling for å beholde dem.',
  accessExpiredTitle: 'Økten din er utløpt',
  accessExpiredCopy:
      'Last inn setekartet på nytt for å fortsette. Plasser som allerede ligger i handlekurven din, forblir reservert til tiden er ute.',
  dismissError: 'Lukk feilmelding',
  testModeLong: 'Testmodus · ingenting bestilles',
  seatRemoved: 'Billett fjernet',
  reloadSeatMap: 'Last inn setekartet på nytt',
  seatsTogether: 'Plasser ved siden av hverandre',
  moreSeats: 'Flere plasser',
  fewerSeats: 'Færre plasser',
  lookAround: 'Se deg rundt',
  aisleSeat: 'Gangplass',
  entrance: 'Inngang',
  resale: 'Videresalg',
  resaleHolder: 'Innehaveren av denne plassen selger den.',
  howManyTickets: 'Hvor mange billetter?',
  bookWholeArea: 'Book hele området',
  bookWord: 'Book',
  addTable: 'Legg til bord',
  wholeTable: 'Hele bordet',
  removeTable: 'Fjern bord',
  changeWord: 'Endre',
  accessNeeds: <String, String>{
    'wheelchair': 'Rullestolplass',
    'companion': 'Ledsagerplass',
    'semi-ambulatory': 'Nedsatt bevegelighet',
    'designated-aisle': 'Gang / overflytting',
    'step-free': 'Trinnfri',
    'hearing': 'Teleslynge',
    'cart': 'Direkteteksting',
    'sign-language': 'Tegnspråk',
    'low-vision': 'Svaksynt',
    'sensory-friendly': 'Sansevennlig',
    'plus-size': 'Ekstra bred',
    'lift-armrest': 'Oppfellbart armlene',
  },
  boothTypes: <String, String>{
    'inline': 'Rekkestand · 1 åpen side',
    'corner': 'Hjørnestand · 2 åpne sider',
    'peninsula': 'Halvøystand · 3 åpne sider',
    'island': 'Øystand · 4 åpne sider',
  },
  seatsLeft: _seatsLeftNo,
  moreCount: _moreCountNo,
  addMinutes: _addMinutesNo,
  fromPrice: _fromPriceNo,
  sightline: _sightlineNo,
  secureMoreAndCheckout: _secureMoreAndCheckoutNo,
  accessFreeCount: _accessFreeCountNo,
  seatJustTakenByAnother: _seatJustTakenByAnotherNo,
  labelNoLongerAvailable: _labelNoLongerAvailableNo,
  labelsNoLongerAvailable: _labelsNoLongerAvailableNo,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherNo,
  maxTicketsForOrder: _maxTicketsForOrderNo,
  couldNotRemoveLabel: _couldNotRemoveLabelNo,
  peekSecured: _peekSecuredNo,
  venueMap: _venueMapNo,
  accessibleStep: _accessibleStepNo,
  chooseMinMaxGuests: _chooseMinMaxGuestsNo,
  chooseMore: _chooseMoreNo,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeNo,
  accessNeedWithCount: _accessNeedWithCountNo,
  rowSeat: _rowSeatNo,
  rowSeats: _rowSeatsNo,
  placeSeat: _placeSeatNo,
  placeSeats: _placeSeatsNo,
  seatAlone: _seatAloneNo,
  seatsAlone: _seatsAloneNo,
  seatRange: _seatRangeNo,
  listPair: _listPairNo,
  listMiddle: _listMiddleNo,
  listLast: _listLastNo,
  priceEach: _priceEachNo,
  perGuestPrice: _perGuestPriceNo,
  addTableFor: _addTableForNo,
  atThisTable: _atThisTableNo,
  wholeTableNote: _wholeTableNoteNo,
  keepGuests: _keepGuestsNo,
  changeGuests: _changeGuestsNo,
  ticketCount: _ticketCountNo,
  findBestSeats: _findBestSeatsNo,
  reselectSeats: _reselectSeatsNo,
  seatsFree: _seatsFreeNo,
  seatsLeftInSection: _seatsLeftInSectionNo,
  holdLapsedStillFree: _holdLapsedStillFreeNo,
  holdLapsedSomeTaken: _holdLapsedSomeTakenNo,
  holdLapsedAllTaken: _holdLapsedAllTakenNo,
  accessibleSections: _accessibleSectionsNo,
  placesAvailable: _placesAvailableNo,
  removeTickets: _removeTicketsNo,
  holdMinutesLeft: _holdMinutesLeftNo,
  holdSecondsLeft: _holdSecondsLeftNo,
  holdLapsedBody: _holdLapsedBodyNo,
  seatsNotRecovered: _seatsNotRecoveredNo,
  activeFilters: _activeFiltersNo,
  accessibilityFiltersActive: _accessibilityFiltersActiveNo,
  onlyLeft: _onlyLeftNo,
  maintenancePaused: _maintenancePausedNo,
  addSeats: _addSeatsNo,
  removeSeats: _removeSeatsNo,
  soldTogether: _soldTogetherNo,
  guestCount: _guestCountNo,
  salesCloseHeld: _salesCloseHeldNo,
  addTicketsFor: _addTicketsForNo,
  continueWithTotal: _continueWithTotalNo,
);
