// GENERATED — do not edit.
//
// Source: design/locale_strings.json (sr)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftSr(int count) => 'Преостало $count';

String _moreCountSr(int count) => '+$count више';

String _addMinutesSr(int minutes) => '+$minutes мин';

String _fromPriceSr(String money) => 'Од $money';

String _sightlineSr(String metres) => '≈ $metres m до бине';

String _secureMoreAndCheckoutSr(int count) => 'Обезбеди још $count и плати';

String _accessFreeCountSr(int count) => 'Слободних: $count';

String _seatJustTakenByAnotherSr(String label) =>
    'Место $label управо је заузео други купац.';

String _labelNoLongerAvailableSr(String label) =>
    '$label више није доступно. Изаберите друго место.';

String _labelsNoLongerAvailableSr(String labels) =>
    '$labels више нису доступна. Изаберите другу групу.';

String _couldNotFindSeatsTogetherSr(int count) =>
    'Нисмо пронашли $count места једно уз друго. Покушајте са мање места или другом врстом улазнице.';

String _maxTicketsForOrderSr(int count) =>
    'За ову поруџбину можете изабрати највише $count улазница.';

String _couldNotRemoveLabelSr(String label) =>
    'Нисмо могли да уклонимо $label. Резервација је непромењена.';

String _peekSecuredSr(int count, String total) =>
    '✓ $count обезбеђено · $total. Још вас нећемо теретити';

String _venueMapSr(String venue) => 'План места – $venue';

String _accessibleStepSr(int index, int total) => '$index од $total';

String _chooseMinMaxGuestsSr(int min, int max) =>
    'Изаберите између $min и $max гостију.';

String _chooseMoreSr(int count) => 'Изабери још $count';

String _seatsHeldForNeedMoreTimeSr(String time) =>
    'Ваша места су резервисана још $time. Треба вам више времена?';

String _accessNeedWithCountSr(String need, int count) => '$need · $count';

String _rowSeatSr(String row, String seat) => 'Ред $row, место $seat';

String _rowSeatsSr(String row, String seats) => 'Ред $row, седишта $seats';

String _placeSeatSr(String place, String seat) => '$place, место $seat';

String _placeSeatsSr(String place, String seats) => '$place, седишта $seats';

String _seatAloneSr(String seat) => 'Место $seat';

String _seatsAloneSr(String seats) => 'Седишта $seats';

String _seatRangeSr(String from, String to) => 'од $from до $to';

String _listPairSr(String first, String second) => '$first и $second';

String _listMiddleSr(String first, String second) => '$first, $second';

String _listLastSr(String first, String second) => '$first и $second';

String _priceEachSr(String price) => '$price по месту';

String _perGuestPriceSr(String price) => '$price по госту';

String _addTableForSr(int count) => 'Додај сто за $count';

String _atThisTableSr(int min, int max) => '$min до $max за овим столом';

String _wholeTableNoteSr(String guests) => '$guests. Нико други не седи овде.';

String _keepGuestsSr(String guests) => 'Задржи: $guests';

String _changeGuestsSr(String guests) => 'Промени: $guests';

String _ticketCountSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => '$count улазница',
  PickerPluralCategory.few => '$count улазнице',
  _ => '$count улазница',
};

String _findBestSeatsSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Пронађи $count најбоље место',
      PickerPluralCategory.few => 'Пронађи $count најбоља места',
      _ => 'Пронађи $count најбољих места',
    };

String _reselectSeatsSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Изаберите га поново',
      PickerPluralCategory.few => 'Изаберите их поново',
      _ => 'Изаберите их поново',
    };

String _seatsFreeSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => '$count место',
  PickerPluralCategory.few => '$count места',
  _ => '$count места',
};

String _seatsLeftInSectionSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Преостало $count место',
      PickerPluralCategory.few => 'Преостала $count места',
      _ => 'Преостало $count места',
    };

String _holdLapsedStillFreeSr(int count) => switch (pickerPluralCategory(
  'sr',
  count,
)) {
  PickerPluralCategory.one =>
    'Ваша резервација је истекла док вас није било. То место је и даље слободно.',
  PickerPluralCategory.few =>
    'Ваша резервација је истекла док вас није било. Та места су и даље слободна.',
  _ =>
    'Ваша резервација је истекла док вас није било. Та места су и даље слободна.',
};

String _holdLapsedSomeTakenSr(int count) => switch (pickerPluralCategory(
  'sr',
  count,
)) {
  PickerPluralCategory.one =>
    'Ваша резервација је истекла док вас није било, а $count тих места је већ заузето. Остала су и даље слободна.',
  PickerPluralCategory.few =>
    'Ваша резервација је истекла док вас није било, а $count тих места су већ заузета. Остала су и даље слободна.',
  _ =>
    'Ваша резервација је истекла док вас није било, а $count тих места је већ заузето. Остала су и даље слободна.',
};

String _holdLapsedAllTakenSr(int count) => switch (pickerPluralCategory(
  'sr',
  count,
)) {
  PickerPluralCategory.one =>
    'Ваша резервација је истекла док вас није било, а то место је већ заузето.',
  PickerPluralCategory.few =>
    'Ваша резервација је истекла док вас није било, а та места су већ заузета.',
  _ =>
    'Ваша резервација је истекла док вас није било, а та места су већ заузета.',
};

String _accessibleSectionsSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => '$count сектор',
      PickerPluralCategory.few => '$count сектора',
      _ => '$count сектора',
    };

String _placesAvailableSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Тренутно је доступно $count место',
      PickerPluralCategory.few => 'Тренутно су доступна $count места',
      _ => 'Тренутно је доступно $count места',
    };

String _removeTicketsSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Уклони $count улазницу',
      PickerPluralCategory.few => 'Уклони $count улазнице',
      _ => 'Уклони $count улазница',
    };

String _holdMinutesLeftSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Преостао је $count минут',
      PickerPluralCategory.few => 'Преостала су $count минута',
      _ => 'Преостало је $count минута',
    };

String _holdSecondsLeftSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Преостала је $count секунда',
      PickerPluralCategory.few => 'Преостале су $count секунде',
      _ => 'Преостало је $count секунди',
    };

String _holdLapsedBodySr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Била су резервисана $count минут.',
      PickerPluralCategory.few => 'Била су резервисана $count минута.',
      _ => 'Била су резервисана $count минута.',
    };

String _seatsNotRecoveredSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => '$count место није могло да се врати',
      PickerPluralCategory.few => '$count места нису могла да се врате',
      _ => '$count места није могло да се врати',
    };

String _activeFiltersSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => '$count филтер',
      PickerPluralCategory.few => '$count филтера',
      _ => '$count филтера',
    };

String _accessibilityFiltersActiveSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => '$count активан филтер приступачности',
      PickerPluralCategory.few => '$count активна филтера приступачности',
      _ => '$count активних филтера приступачности',
    };

String _onlyLeftSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => 'Преостало $count место',
  PickerPluralCategory.few => 'Преостала $count места',
  _ => 'Преостало $count места',
};

String _maintenancePausedSr(int count) => switch (pickerPluralCategory(
  'sr',
  count,
)) {
  PickerPluralCategory.one =>
    'Резервација је паузирана због одржавања. Покушајте поново за отприлике $count минут.',
  PickerPluralCategory.few =>
    'Резервација је паузирана због одржавања. Покушајте поново за отприлике $count минута.',
  _ =>
    'Резервација је паузирана због одржавања. Покушајте поново за отприлике $count минута.',
};

String _addSeatsSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => 'Додај $count место',
  PickerPluralCategory.few => 'Додај $count места',
  _ => 'Додај $count места',
};

String _removeSeatsSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => 'Уклони $count место',
  PickerPluralCategory.few => 'Уклони $count места',
  _ => 'Уклони $count места',
};

String _soldTogetherSr(int count) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Ово $count место продаје се заједно.',
      PickerPluralCategory.few => 'Ова $count места продају се заједно.',
      _ => 'Ових $count места продаје се заједно.',
    };

String _guestCountSr(int count) => switch (pickerPluralCategory('sr', count)) {
  PickerPluralCategory.one => '$count гост',
  PickerPluralCategory.few => '$count госта',
  _ => '$count гостију',
};

String _salesCloseHeldSr(int count) => switch (pickerPluralCategory(
  'sr',
  count,
)) {
  PickerPluralCategory.one =>
    'Ваше $count место је и даље резервисано за вас. Завршите плаћање да бисте га задржали.',
  PickerPluralCategory.few =>
    'Ваша $count места су и даље резервисана за вас. Завршите плаћање да бисте их задржали.',
  _ =>
    'Ваших $count места је и даље резервисано за вас. Завршите плаћање да бисте их задржали.',
};

String _addTicketsForSr(int count, String price) =>
    switch (pickerPluralCategory('sr', count)) {
      PickerPluralCategory.one => 'Додај $count улазницу · $price',
      PickerPluralCategory.few => 'Додај $count улазнице · $price',
      _ => 'Додај $count улазница · $price',
    };

String _continueWithTotalSr(String money) => 'Настави \u00b7 $money';

/// The `sr` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsSr = SeatLayerPickerStrings(
  close: 'Затвори',
  overview: 'Локација',
  backToVenue: 'Назад на објекат',
  cancel: 'Откажи',
  select: 'Изабери',
  removeSeat: 'Уклони место',
  viewFromHere: 'Поглед одавде',
  openVenue360: 'Отвори објекат у 360°',
  recentre: 'Поново центрирај на бину',
  viewFromYourSeat: 'поглед са вашег места',
  emptyTrayHint:
      'Додирните место на плану или препустите нама да изаберемо најбоља доступна.',
  anyTicketType: 'Било која врста улазнице',
  anyVenueZone: 'Било која зона објекта',
  bestSeats: 'Најбоља места',
  showLess: 'Прикажи мање',
  undo: 'Опозови',
  holdAndCheckout: 'Резервиши места и плати',
  poweredBy: 'Покреће SeatLayer',
  testMode: 'Тест режим',
  accessibility: 'Приступачност и боје',
  accessibilityTitle: 'Приступачност и боје',
  fitVenue: 'Прикажи цело место одржавања',
  fitWholeVenue: 'Прикажи цело место одржавања',
  loading: 'Учитавање плана места…',
  errorMessage: 'План места се није учитао',
  retry: 'Покушај поново',
  accessRefresh: 'Освежи',
  noSeatsSelected: 'Нема изабраних места',
  findBestSeatsCta: 'Пронађи најбоља места',
  organizerNote: 'Напомена организатора',
  accessiblePhysicalSeat: 'Приступачно физичко место',
  emptyWheelchairSpace: 'Слободно место за инвалидска колица',
  findSeatsTogether: 'Пронађи места једно уз друго',
  aboutBestSeats: 'О проналажењу седишта једно уз друго',
  closestGroupChosenInstantly: 'Најближа доступна група, изабрана одмах.',
  hideLimitedView: 'Сакриј места са ограниченим погледом',
  colorblindSafe: 'Боје прилагођене далтонизму',
  notAvailable: 'Није доступно',
  viewGroupTitle: 'ПРИКАЗ',
  restrictedView: 'Ограничен поглед',
  obstructedView: 'Заклоњен поглед',
  premiumSeat: 'Премијум место',
  continueWord: 'Настави',
  allFloors: 'Сви нивои',
  levelsAndAreas: 'Нивои и области',
  levels: 'Нивои',
  areas: 'Зоне',
  previousSection: 'Претходни сектор',
  nextSection: 'Следећи сектор',
  addSeat: 'Додај место',
  added: 'Додато',
  sectionWord: 'Сектор',
  rowWord: 'Ред',
  seatWord: 'Место',
  seeItIn3D: 'Погледај у 3D-у',
  viewFromThisSeat: 'Поглед са овог места',
  allPrices: 'Све цене',
  ticketPrices: 'Цене улазница',
  seatCategories: 'Категорије места',
  free: 'Бесплатно',
  yourSeats: 'Ваша места',
  ticketType: 'Врста улазнице',
  tierCompanionGuidance: 'Захтева суседно место за инвалидска колица',
  findingBestSeats: 'Тражимо најбоља места…',
  findSeats: 'Пронађи места',
  expandCart: 'Отвори панел улазница',
  collapseCart: 'Скупи панел улазница',
  continueToCheckout: 'Настави на плаћање',
  secureMore: 'Обезбеди још',
  selectSeats: 'Изабери места',
  pickYourSeats: 'Изаберите своја места',
  salesClosedPill: 'Продаја је затворена',
  salesClosedCta: 'Продаја је затворена',
  confirmOrCancelSeat: 'Потврдите или откажите ово место',
  securingSeats: 'Обезбеђујемо ваша места…',
  openingCheckout: 'Отварамо безбедно плаћање…',
  testModeExplained: 'Резервације овде нису стварне и картица се не наплаћује',
  displayOptions: 'Опције приказа',
  companionSeatsNote: 'Суседна места за пратњу остају доступна за избор',
  zoomIn: 'Приближи',
  zoomOut: 'Удаљи',
  rotateVenue: 'Превуците да ротирате место одржавања',
  moveVenue: 'Превуците да померите место одржавања',
  mapView: 'План',
  flat2dMap: 'Равни 2D план',
  interactive3dVenueView: 'Интерактивни 3D приказ објекта',
  venueView: 'Приказ објекта',
  listView: 'Списак',
  chooseFromList: 'Изабери места са списка',
  holdLapsedTitle: 'Ваша места су ослобођена',
  salesClosed: 'Продаја је затворена',
  salesClosedCopy: 'Продаја улазница за овај догађај је завршена.',
  salesClosedToast: 'Продаја за овај догађај је затворена.',
  salesNotOpenPill: 'Продаја још није почела',
  salesNotOpenCopy: 'Улазнице за овај догађај још нису у продаји.',
  salesCloseTitle: 'Онлајн продаја је затворена',
  salesCloseVenue:
      'Улазнице и даље можете купити на благајни на месту догађаја.',
  salesCloseSwitch:
      'Онлајн продаја је управо затворена. План седења је сада само за преглед.',
  salesCloseTap: 'Места не могу да се изаберу: онлајн продаја је затворена',
  eventEndedTitle: 'Овај догађај је завршен',
  eventEndedToast: 'Овај догађај је завршен.',
  soldOutEyebrow: 'Овај догађај',
  soldOutTitle: 'Распродато',
  soldOutCopy: 'Тренутно нема доступних нумерисаних места за овај догађај.',
  holdExpired:
      'Ваша резервација је истекла. Места су ослобођена. Изаберите поново.',
  addingEllipsis: 'Додавање…',
  moreTimeAdded: 'Додато је време. Ваша места су и даље резервисана.',
  couldNotAddMoreTime: 'Није било могуће додати време. Идите одмах на плаћање.',
  seatsJustTaken: 'Једно или више места је управо заузето. Изаберите поново.',
  ticketTypeSoldOut:
      'Та врста улазнице је распродата. Покушајте са другом врстом.',
  seatsNoLongerAvailableTryAnother:
      'Та места више нису доступна. Покушајте са другом количином или врстом улазнице.',
  companionPairRequired:
      'Уз сваку улазницу за пратиоца изаберите суседно место за инвалидска колица.',
  ticketOptionNotApplicable:
      'Та врста улазнице није доступна за изабрано место.',
  maintenancePausedShortly:
      'Резервација је паузирана на неколико минута због одржавања. Покушајте поново ускоро.',
  guestsOnly: 'Овај догађај је за позване госте.',
  guestChoiceClosed: 'Избор места тренутно није отворен.',
  maxOneTicketForOrder: 'За ову поруџбину можете изабрати највише 1 улазницу.',
  tooManyAttempts: 'Превише покушаја. Сачекајте тренутак и покушајте поново.',
  seatHeldForRenewal:
      'Једно од ових места чува се за власника сезонске улазнице који још може да је обнови. Изаберите друго место.',
  seatUnavailable: 'Ово место није доступно.',
  eventUnavailable: 'Улазнице се тренутно не могу резервисати овде.',
  savedSeatsNotRestored:
      'Ваша претходна места није било могуће вратити. Изаберите поново.',
  allSetTitle: 'Све је спремно',
  confirmedAndOnWay: 'потврђено. Потврда је на путу.',
  backToMap: 'Назад на план',
  back: 'Назад',
  mapDidNotLoad: 'План места се није учитао',
  checkConnection: 'Проверите везу и покушајте поново.',
  offline: 'Нисте повезани',
  backOnline: 'Поново сте повезани',
  stillHeld: 'Ваша места су и даље резервисана.',
  updating: 'Ажурирање…',
  takingLonger: 'Ово траје дуже него обично. Сачекајте тренутак…',
  loadingTakingLonger:
      'Учитавање плана места траје дуже него обично. Сачекајте тренутак…',
  couldNotReachCheckout: 'Није могуће повезати се са наплатом.',
  accessPausedTitle: 'Ова места су тренутно блокирана',
  accessPausedCopy:
      'Организатор је паузирао овај избор. Покушајте поново за неколико минута.',
  accessRevokedTitle: 'Овај линк за приступ више није активан',
  accessRevokedCopy:
      'Затражите нови линк од особе која вам га је послала да наставите да резервишете ова места.',
  accessUnverifiedTitle: 'Нисмо могли да потврдимо ваш приступ',
  accessUnverifiedCopy:
      'И даље можете купити све што је приказано као доступно. За приступ осталом обратите се особи која вам је послала линк.',
  generalAdmission: 'Ненумерисана места',
  numberOfGuests: 'Број гостију',
  chooseGuestsCopy:
      'Изаберите колико гостију седи заједно. Овај сто се резервише искључиво за ваше друштво.',
  fewerGuests: 'Мање гостију',
  moreGuests: 'Више гостију',
  selectTable: 'Изабери сто',
  updateTable: 'Ажурирај сто',
  removeWord: 'Уклони',
  floorWord: 'Спрат',
  totalWord: 'Укупно',
  adjustSelection: 'Прилагоди избор места',
  backToSeatMap: 'Назад на план места',
  chooseSeats: 'Изаберите своја места',
  chooseTickets: 'Изаберите улазнице',
  placeWord: 'МЕСТО',
  guestsWord: 'Гости',
  tableWord: 'Сто',
  ticketWord: 'Улазница',
  passport: 'Профил места',
  venue3D: '3D',
  venueZone: 'Зона објекта',
  venueMapHint:
      'Места се бирају контролама око плана: траком са ценама изнад њега, контролама сектора испод њега и панелом улазница на дну.',
  previousSeat: 'Претходно место',
  nextSeat: 'Следеће место',
  orbitMode: 'Ротирај објекат',
  panMode: 'Помери објекат',
  openInteractive3dVenue: 'Отвори интерактивни 3D приказ објекта',
  showSeatsFor: 'ПРИКАЖИ МЕСТА ЗА',
  accessJumpFirstSection: 'Иди на први сектор',
  accessJumpNextSection: 'Иди на следећи сектор',
  fewerTickets: 'Мање улазница',
  moreTickets: 'Више улазница',
  addTickets: 'Додај улазнице',
  noSelectableSeats: 'Тренутно нема доступних места за избор.',
  confirmYourTickets: 'Потврди улазнице',
  seatsSecuredOpeningCheckout: 'Места су обезбеђена. Отварамо плаћање…',
  holdInCheckoutTitle: 'Плаћање ваших места је већ у току',
  holdInCheckoutBody:
      'Завршите плаћање да бисте их задржали. Да бисте изабрали друга места, прво ослободите ова — враћају се у продају.',
  releaseAndChangeSeats: 'Ослободи и промени места',
  holdAlreadyHeldTitle: 'Ваша места су већ резервисана',
  holdAlreadyHeldBody: 'Наставите на плаћање да бисте их задржали.',
  accessExpiredTitle: 'Ваша сесија избора места је истекла',
  accessExpiredCopy:
      'Поново учитајте план места да бисте наставили. Места која су већ у вашој корпи остају резервисана док тајмер не истекне.',
  dismissError: 'Затвори обавештење о грешци',
  testModeLong: 'Тест режим · ништа се не резервише',
  seatRemoved: 'Улазница уклоњена',
  reloadSeatMap: 'Поново учитај план места',
  seatsTogether: 'Места једно уз друго',
  moreSeats: 'Више места',
  fewerSeats: 'Мање места',
  lookAround: 'Погледај око себе',
  aisleSeat: 'Место уз пролаз',
  entrance: 'Улаз',
  resale: 'Препродаја',
  resaleHolder: 'Власник овог места га продаје.',
  howManyTickets: 'Колико улазница?',
  bookWholeArea: 'Резервиши целу зону',
  bookWord: 'Резервиши',
  addTable: 'Додај сто',
  wholeTable: 'Цео сто',
  removeTable: 'Уклони сто',
  changeWord: 'Промени',
  accessNeeds: <String, String>{
    'wheelchair': 'Место за колица',
    'companion': 'Место за пратњу',
    'semi-ambulatory': 'Ограничена покретљивост',
    'designated-aisle': 'Пролаз / преседање',
    'step-free': 'Без степеница',
    'hearing': 'Помоћ при слушању',
    'cart': 'Титлови уживо',
    'sign-language': 'Знаковни језик',
    'low-vision': 'Слабовидост',
    'sensory-friendly': 'Чулно прилагођено',
    'plus-size': 'Шире место',
    'lift-armrest': 'Наслон који се подиже',
  },
  boothTypes: <String, String>{
    'inline': 'Линијски штанд · 1 отворена страна',
    'corner': 'Угаони штанд · 2 отворене стране',
    'peninsula': 'Полуострвски штанд · 3 отворене стране',
    'island': 'Острвски штанд · 4 отворене стране',
  },
  seatsLeft: _seatsLeftSr,
  moreCount: _moreCountSr,
  addMinutes: _addMinutesSr,
  fromPrice: _fromPriceSr,
  sightline: _sightlineSr,
  secureMoreAndCheckout: _secureMoreAndCheckoutSr,
  accessFreeCount: _accessFreeCountSr,
  seatJustTakenByAnother: _seatJustTakenByAnotherSr,
  labelNoLongerAvailable: _labelNoLongerAvailableSr,
  labelsNoLongerAvailable: _labelsNoLongerAvailableSr,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherSr,
  maxTicketsForOrder: _maxTicketsForOrderSr,
  couldNotRemoveLabel: _couldNotRemoveLabelSr,
  peekSecured: _peekSecuredSr,
  venueMap: _venueMapSr,
  accessibleStep: _accessibleStepSr,
  chooseMinMaxGuests: _chooseMinMaxGuestsSr,
  chooseMore: _chooseMoreSr,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeSr,
  accessNeedWithCount: _accessNeedWithCountSr,
  rowSeat: _rowSeatSr,
  rowSeats: _rowSeatsSr,
  placeSeat: _placeSeatSr,
  placeSeats: _placeSeatsSr,
  seatAlone: _seatAloneSr,
  seatsAlone: _seatsAloneSr,
  seatRange: _seatRangeSr,
  listPair: _listPairSr,
  listMiddle: _listMiddleSr,
  listLast: _listLastSr,
  priceEach: _priceEachSr,
  perGuestPrice: _perGuestPriceSr,
  addTableFor: _addTableForSr,
  atThisTable: _atThisTableSr,
  wholeTableNote: _wholeTableNoteSr,
  keepGuests: _keepGuestsSr,
  changeGuests: _changeGuestsSr,
  ticketCount: _ticketCountSr,
  findBestSeats: _findBestSeatsSr,
  reselectSeats: _reselectSeatsSr,
  seatsFree: _seatsFreeSr,
  seatsLeftInSection: _seatsLeftInSectionSr,
  holdLapsedStillFree: _holdLapsedStillFreeSr,
  holdLapsedSomeTaken: _holdLapsedSomeTakenSr,
  holdLapsedAllTaken: _holdLapsedAllTakenSr,
  accessibleSections: _accessibleSectionsSr,
  placesAvailable: _placesAvailableSr,
  removeTickets: _removeTicketsSr,
  holdMinutesLeft: _holdMinutesLeftSr,
  holdSecondsLeft: _holdSecondsLeftSr,
  holdLapsedBody: _holdLapsedBodySr,
  seatsNotRecovered: _seatsNotRecoveredSr,
  activeFilters: _activeFiltersSr,
  accessibilityFiltersActive: _accessibilityFiltersActiveSr,
  onlyLeft: _onlyLeftSr,
  maintenancePaused: _maintenancePausedSr,
  addSeats: _addSeatsSr,
  removeSeats: _removeSeatsSr,
  soldTogether: _soldTogetherSr,
  guestCount: _guestCountSr,
  salesCloseHeld: _salesCloseHeldSr,
  addTicketsFor: _addTicketsForSr,
  continueWithTotal: _continueWithTotalSr,
);
