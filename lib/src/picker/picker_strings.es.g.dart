// GENERATED — do not edit.
//
// Source: design/locale_strings.json (es)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftEs(int count) => '$count libres';

String _moreCountEs(int count) => '+$count más';

String _addMinutesEs(int minutes) => '+$minutes min';

String _fromPriceEs(String money) => 'Desde $money';

String _sightlineEs(String metres) => '≈ $metres m al escenario';

String _secureMoreAndCheckoutEs(int count) => 'Asegurar $count más y pagar';

String _accessFreeCountEs(int count) => '$count libres';

String _seatJustTakenByAnotherEs(String label) =>
    'El asiento $label acaba de ser tomado por otro comprador.';

String _labelNoLongerAvailableEs(String label) =>
    '$label ya no está disponible. Elige otro asiento.';

String _labelsNoLongerAvailableEs(String labels) =>
    '$labels ya no están disponibles. Elige otro grupo.';

String _couldNotFindSeatsTogetherEs(int count) =>
    'No pudimos encontrar $count asientos juntos. Prueba con menos asientos u otro tipo de entrada.';

String _maxTicketsForOrderEs(int count) =>
    'Puedes seleccionar hasta $count entradas para este pedido.';

String _couldNotRemoveLabelEs(String label) =>
    'No se pudo quitar $label. Tu retención no ha cambiado.';

String _peekSecuredEs(int count, String total) =>
    '✓ $count asegurados · $total. Aún no se te cobrará nada';

String _venueMapEs(String venue) => 'Mapa de asientos de $venue';

String _accessibleStepEs(int index, int total) => '$index de $total';

String _chooseMinMaxGuestsEs(int min, int max) =>
    'Elige entre $min y $max invitados.';

String _chooseMoreEs(int count) => 'Elige $count más';

String _seatsHeldForNeedMoreTimeEs(String time) =>
    'Tus asientos están retenidos durante $time. ¿Necesitas más tiempo?';

String _accessNeedWithCountEs(String need, int count) => '$need · $count';

String _rowSeatEs(String row, String seat) => 'Fila $row, asiento $seat';

String _rowSeatsEs(String row, String seats) => 'Fila $row, asientos $seats';

String _placeSeatEs(String place, String seat) => '$place, asiento $seat';

String _placeSeatsEs(String place, String seats) => '$place, asientos $seats';

String _seatAloneEs(String seat) => 'Asiento $seat';

String _seatsAloneEs(String seats) => 'Asientos $seats';

String _seatRangeEs(String from, String to) => 'del $from al $to';

String _listPairEs(String first, String second) => '$first y $second';

String _listMiddleEs(String first, String second) => '$first, $second';

String _listLastEs(String first, String second) => '$first y $second';

String _priceEachEs(String price) => '$price por asiento';

String _perGuestPriceEs(String price) => '$price por invitado';

String _addTableForEs(int count) => 'Añadir mesa para $count';

String _atThisTableEs(int min, int max) => 'De $min a $max en esta mesa';

String _wholeTableNoteEs(String guests) =>
    '$guests. No se sienta nadie más aquí.';

String _keepGuestsEs(String guests) => 'Mantener $guests';

String _changeGuestsEs(String guests) => 'Cambiar a $guests';

String _ticketCountEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => '$count entrada',
  PickerPluralCategory.many => '$count entradas',
  _ => '$count entradas',
};

String _findBestSeatsEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Buscar $count mejor asiento',
      PickerPluralCategory.many => 'Buscar $count mejores asientos',
      _ => 'Buscar $count mejores asientos',
    };

String _reselectSeatsEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Seleccionarla de nuevo',
      PickerPluralCategory.many => 'Seleccionarlas de nuevo',
      _ => 'Seleccionarlas de nuevo',
    };

String _seatsFreeEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => '$count asiento',
  PickerPluralCategory.many => '$count asientos',
  _ => '$count asientos',
};

String _seatsLeftInSectionEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => '$count asiento disponible',
      PickerPluralCategory.many => '$count asientos disponibles',
      _ => '$count asientos disponibles',
    };

String _holdLapsedStillFreeEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one =>
        'Tu reserva caducó mientras no estabas. Esa plaza sigue libre.',
      PickerPluralCategory.many =>
        'Tu reserva caducó mientras no estabas. Esas plazas siguen libres.',
      _ => 'Tu reserva caducó mientras no estabas. Esas plazas siguen libres.',
    };

String _holdLapsedSomeTakenEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one =>
    'Tu reserva caducó mientras no estabas y $count de esas plazas ya está ocupada. El resto siguen libres.',
  PickerPluralCategory.many =>
    'Tu reserva caducó mientras no estabas y $count de esas plazas ya están ocupadas. El resto siguen libres.',
  _ =>
    'Tu reserva caducó mientras no estabas y $count de esas plazas ya están ocupadas. El resto siguen libres.',
};

String _holdLapsedAllTakenEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one =>
    'Tu reserva caducó mientras no estabas y esa plaza ya está ocupada.',
  PickerPluralCategory.many =>
    'Tu reserva caducó mientras no estabas y esas plazas ya están ocupadas.',
  _ => 'Tu reserva caducó mientras no estabas y esas plazas ya están ocupadas.',
};

String _accessibleSectionsEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => '$count sección',
      PickerPluralCategory.many => '$count de secciones',
      _ => '$count secciones',
    };

String _placesAvailableEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one => '$count plaza disponible en este momento',
  PickerPluralCategory.many => '$count de plazas disponibles en este momento',
  _ => '$count plazas disponibles en este momento',
};

String _removeTicketsEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Quitar $count entrada',
      PickerPluralCategory.many => 'Quitar $count de entradas',
      _ => 'Quitar $count entradas',
    };

String _holdMinutesLeftEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Queda $count minuto',
      PickerPluralCategory.many => 'Quedan $count de minutos',
      _ => 'Quedan $count minutos',
    };

String _holdSecondsLeftEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Queda $count segundo',
      PickerPluralCategory.many => 'Quedan $count de segundos',
      _ => 'Quedan $count segundos',
    };

String _holdLapsedBodyEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Estuvieron retenidos durante $count minuto.',
      PickerPluralCategory.many =>
        'Estuvieron retenidos durante $count de minutos.',
      _ => 'Estuvieron retenidos durante $count minutos.',
    };

String _seatsNotRecoveredEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one => '$count asiento no se pudo recuperar',
  PickerPluralCategory.many => '$count de asientos no se pudieron recuperar',
  _ => '$count asientos no se pudieron recuperar',
};

String _activeFiltersEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => '$count filtro',
      PickerPluralCategory.many => '$count de filtros',
      _ => '$count filtros',
    };

String _accessibilityFiltersActiveEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => '$count filtro de accesibilidad activo',
      PickerPluralCategory.many => '$count de filtros de accesibilidad activos',
      _ => '$count filtros de accesibilidad activos',
    };

String _onlyLeftEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => '$count asiento disponible',
  PickerPluralCategory.many => '$count asientos disponibles',
  _ => '$count asientos disponibles',
};

String _maintenancePausedEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one =>
    'La reserva está en pausa por mantenimiento. Vuelve a intentarlo en aproximadamente $count minuto.',
  PickerPluralCategory.many =>
    'La reserva está en pausa por mantenimiento. Vuelve a intentarlo en aproximadamente $count minutos.',
  _ =>
    'La reserva está en pausa por mantenimiento. Vuelve a intentarlo en aproximadamente $count minutos.',
};

String _addSeatsEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => 'Añadir $count asiento',
  PickerPluralCategory.many => 'Añadir $count asientos',
  _ => 'Añadir $count asientos',
};

String _removeSeatsEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => 'Quitar $count asiento',
  PickerPluralCategory.many => 'Quitar $count asientos',
  _ => 'Quitar $count asientos',
};

String _soldTogetherEs(int count) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Este $count asiento se vende junto.',
      PickerPluralCategory.many => 'Estos $count asientos se venden juntos.',
      _ => 'Estos $count asientos se venden juntos.',
    };

String _guestCountEs(int count) => switch (pickerPluralCategory('es', count)) {
  PickerPluralCategory.one => '$count invitado',
  PickerPluralCategory.many => '$count invitados',
  _ => '$count invitados',
};

String _salesCloseHeldEs(int count) => switch (pickerPluralCategory(
  'es',
  count,
)) {
  PickerPluralCategory.one =>
    'Tu $count asiento sigue reservado para ti. Termina el pago para conservarlo.',
  PickerPluralCategory.many =>
    'Tus $count asientos siguen reservados para ti. Termina el pago para conservarlos.',
  _ =>
    'Tus $count asientos siguen reservados para ti. Termina el pago para conservarlos.',
};

String _addTicketsForEs(int count, String price) =>
    switch (pickerPluralCategory('es', count)) {
      PickerPluralCategory.one => 'Añadir $count entrada · $price',
      PickerPluralCategory.many => 'Añadir $count entradas · $price',
      _ => 'Añadir $count entradas · $price',
    };

String _continueWithTotalEs(String money) => 'Continuar \u00b7 $money';

/// The `es` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsEs = SeatLayerPickerStrings(
  close: 'Cerrar',
  overview: 'Recinto',
  backToVenue: 'Volver al recinto',
  cancel: 'Cancelar',
  select: 'Seleccionar',
  removeSeat: 'Quitar asiento',
  viewFromHere: 'Vista desde aquí',
  openVenue360: 'Abrir vista 360° del recinto',
  recentre: 'Volver a centrar en el escenario',
  viewFromYourSeat: 'vista desde tu asiento',
  emptyTrayHint:
      'Toca un asiento en el mapa, o deja que elijamos los mejores disponibles por ti.',
  anyTicketType: 'Cualquier tipo de entrada',
  anyVenueZone: 'Cualquier zona del recinto',
  bestSeats: 'Mejores asientos',
  showLess: 'Mostrar menos',
  undo: 'Deshacer',
  holdAndCheckout: 'Retener asientos y pagar',
  poweredBy: 'Con la tecnología de SeatLayer',
  testMode: 'Modo de prueba',
  accessibility: 'Opciones de accesibilidad y color',
  accessibilityTitle: 'Opciones de accesibilidad y color',
  fitVenue: 'Mostrar todo el recinto',
  fitWholeVenue: 'Mostrar todo el recinto',
  loading: 'Cargando el mapa de asientos…',
  errorMessage: 'El mapa de asientos no se pudo cargar',
  retry: 'Intentar de nuevo',
  accessRefresh: 'Recargar',
  noSeatsSelected: 'Ningún asiento seleccionado',
  findBestSeatsCta: 'Buscar los mejores asientos',
  organizerNote: 'Nota del organizador',
  accessiblePhysicalSeat: 'Asiento físico accesible',
  emptyWheelchairSpace: 'Espacio vacío para silla de ruedas',
  findSeatsTogether: 'Buscar asientos juntos',
  aboutBestSeats: 'Sobre encontrar asientos juntos',
  closestGroupChosenInstantly:
      'El grupo disponible más cercano, elegido al instante.',
  hideLimitedView: 'Ocultar asientos con visibilidad limitada',
  colorblindSafe: 'Colores para daltónicos',
  notAvailable: 'No disponible',
  viewGroupTitle: 'VISTA',
  restrictedView: 'Visibilidad restringida',
  obstructedView: 'Visibilidad obstruida',
  premiumSeat: 'Asiento premium',
  continueWord: 'Continuar',
  allFloors: 'Todos los niveles',
  levelsAndAreas: 'Niveles y zonas',
  levels: 'Niveles',
  areas: 'Zonas',
  previousSection: 'Sección anterior',
  nextSection: 'Sección siguiente',
  addSeat: 'Añadir asiento',
  added: 'Añadido',
  sectionWord: 'Sección',
  rowWord: 'Fila',
  seatWord: 'Asiento',
  seeItIn3D: 'Verlo en 3D',
  viewFromThisSeat: 'Vista desde este asiento',
  allPrices: 'Todos los precios',
  ticketPrices: 'Precios de entradas',
  seatCategories: 'Categorías de asientos',
  free: 'Gratis',
  yourSeats: 'Tus asientos',
  ticketType: 'Tipo de entrada',
  tierCompanionGuidance: 'Requiere la plaza accesible contigua',
  findingBestSeats: 'Buscando los mejores asientos…',
  findSeats: 'Buscar asientos',
  expandCart: 'Abrir el panel de entradas',
  collapseCart: 'Contraer el panel de entradas',
  continueToCheckout: 'Continuar al pago',
  secureMore: 'Asegurar más',
  selectSeats: 'Seleccionar asientos',
  pickYourSeats: 'Elige tus asientos',
  salesClosedPill: 'Las ventas están cerradas',
  salesClosedCta: 'Venta cerrada',
  confirmOrCancelSeat: 'Confirma o cancela este asiento',
  securingSeats: 'Asegurando tus asientos…',
  openingCheckout: 'Abriendo el pago seguro…',
  testModeExplained:
      'Las reservas aquí no son reales y no se cobra ninguna tarjeta',
  displayOptions: 'Opciones de visualización',
  companionSeatsNote:
      'Las plazas de acompañante contiguas siguen siendo seleccionables',
  zoomIn: 'Acercar',
  zoomOut: 'Alejar',
  rotateVenue: 'Arrastra para girar el recinto',
  moveVenue: 'Arrastra para mover el recinto',
  mapView: 'Mapa',
  flat2dMap: 'Mapa plano 2D',
  interactive3dVenueView: 'Vista 3D interactiva del recinto',
  venueView: 'Vista del recinto',
  listView: 'Lista',
  chooseFromList: 'Elegir asientos de una lista',
  holdLapsedTitle: 'Tus asientos se han liberado',
  salesClosed: 'Las ventas están cerradas',
  salesClosedCopy: 'La venta de entradas para este evento ha finalizado.',
  salesClosedToast: 'Las ventas de este evento están cerradas.',
  salesNotOpenPill: 'La venta aún no ha empezado',
  salesNotOpenCopy: 'Las entradas para este evento aún no están a la venta.',
  salesCloseTitle: 'La venta en línea ha cerrado',
  salesCloseVenue:
      'Todavía puedes comprar entradas en la taquilla del recinto.',
  salesCloseSwitch:
      'La venta en línea acaba de cerrar. El mapa de asientos ahora es solo de consulta.',
  salesCloseTap: 'No se pueden elegir asientos: la venta en línea ha cerrado',
  eventEndedTitle: 'Este evento ha terminado',
  eventEndedToast: 'Este evento ha terminado.',
  soldOutEyebrow: 'Este evento',
  soldOutTitle: 'Agotado',
  soldOutCopy:
      'No hay asientos reservados disponibles actualmente para este evento.',
  holdExpired:
      'Tu retención expiró. Los asientos fueron liberados. Elige de nuevo.',
  addingEllipsis: 'Añadiendo…',
  moreTimeAdded: 'Se añadió más tiempo. Tus asientos siguen retenidos.',
  couldNotAddMoreTime: 'No se pudo añadir más tiempo. Dirígete al pago ahora.',
  seatsJustTaken: 'Se acaban de ocupar uno o más asientos. Vuelve a elegir.',
  ticketTypeSoldOut:
      'Ese tipo de entrada está agotado. Prueba con otro tipo de entrada.',
  seatsNoLongerAvailableTryAnother:
      'Esos asientos ya no están disponibles. Prueba otra cantidad o tipo de entrada.',
  companionPairRequired:
      'Selecciona la plaza accesible contigua con cada entrada de acompañante.',
  ticketOptionNotApplicable:
      'Esa opción de entrada no está disponible para el asiento seleccionado.',
  maintenancePausedShortly:
      'La reserva está en pausa unos minutos por mantenimiento. Vuelve a intentarlo en breve.',
  guestsOnly: 'Este evento es para invitados.',
  guestChoiceClosed: 'La elección de asientos no está abierta ahora.',
  maxOneTicketForOrder: 'Puedes seleccionar hasta 1 entrada para este pedido.',
  tooManyAttempts:
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.',
  seatHeldForRenewal:
      'Uno de estos asientos está reservado para un abonado que todavía puede renovarlo. Elige otro asiento.',
  seatUnavailable: 'Este asiento no está disponible.',
  eventUnavailable: 'Ahora mismo no se pueden reservar entradas aquí.',
  savedSeatsNotRestored:
      'No se han podido recuperar tus asientos anteriores. Vuelve a elegirlos.',
  allSetTitle: 'Todo listo',
  confirmedAndOnWay: 'confirmados. Una confirmación está en camino.',
  backToMap: 'Volver al mapa',
  back: 'Atrás',
  mapDidNotLoad: 'El mapa de asientos no se pudo cargar',
  checkConnection: 'Comprueba tu conexión e inténtalo de nuevo.',
  offline: 'Estás sin conexión',
  backOnline: 'Conexión restablecida',
  stillHeld: 'Tus asientos siguen retenidos.',
  updating: 'Actualizando…',
  takingLonger: 'Esto está tardando más de lo normal. Espera, por favor…',
  loadingTakingLonger:
      'El mapa de asientos está tardando más en cargar. Espera, por favor…',
  couldNotReachCheckout: 'No se pudo conectar con el pago.',
  accessPausedTitle: 'Estos asientos están retenidos en este momento',
  accessPausedCopy:
      'El organizador ha pausado esta selección. Inténtalo de nuevo en unos minutos.',
  accessRevokedTitle: 'Este enlace de acceso ya no está activo',
  accessRevokedCopy:
      'Pide a quien te envió aquí un nuevo enlace para seguir reservando estos asientos.',
  accessUnverifiedTitle: 'No pudimos verificar tu acceso',
  accessUnverifiedCopy:
      'Aún puedes reservar todo lo que aparezca como disponible. Contacta a quien te envió este enlace para acceder al resto.',
  generalAdmission: 'Entrada general',
  numberOfGuests: 'Número de invitados',
  chooseGuestsCopy:
      'Elige cuántos invitados se sentarán juntos. Esta mesa está reservada en exclusiva para tu grupo.',
  fewerGuests: 'Menos invitados',
  moreGuests: 'Más invitados',
  selectTable: 'Seleccionar mesa',
  updateTable: 'Actualizar mesa',
  removeWord: 'Quitar',
  floorWord: 'Piso',
  totalWord: 'Total',
  adjustSelection: 'Ajusta la selección de asientos',
  backToSeatMap: 'Volver al mapa de asientos',
  chooseSeats: 'Elige tus asientos',
  chooseTickets: 'Elige entradas',
  placeWord: 'PLAZA',
  guestsWord: 'Invitados',
  tableWord: 'Mesa',
  ticketWord: 'Entrada',
  passport: 'Ficha del asiento',
  venue3D: '3D',
  venueZone: 'Zona del recinto',
  venueMapHint:
      'Los asientos se eligen con los controles alrededor del mapa: la barra de precios encima, los controles de sección debajo y el panel de entradas al pie.',
  previousSeat: 'Asiento anterior',
  nextSeat: 'Asiento siguiente',
  orbitMode: 'Girar recinto',
  panMode: 'Mover recinto',
  openInteractive3dVenue: 'Abrir el recinto 3D interactivo',
  showSeatsFor: 'MOSTRAR ASIENTOS PARA',
  accessJumpFirstSection: 'Ir a la primera sección',
  accessJumpNextSection: 'Ir a la sección siguiente',
  fewerTickets: 'Menos entradas',
  moreTickets: 'Más entradas',
  addTickets: 'Añadir entradas',
  noSelectableSeats:
      'No hay asientos seleccionables disponibles en este momento.',
  confirmYourTickets: 'Confirma tus entradas',
  seatsSecuredOpeningCheckout: 'Asientos asegurados. Abriendo el pago…',
  holdInCheckoutTitle: 'Tus asientos ya están en el pago',
  holdInCheckoutBody:
      'Termina el pago para conservarlos. Para elegir otros asientos, libera primero estos — vuelven a estar a la venta.',
  releaseAndChangeSeats: 'Liberar y cambiar asientos',
  holdAlreadyHeldTitle: 'Tus asientos ya están retenidos',
  holdAlreadyHeldBody: 'Continúa al pago para conservarlos.',
  accessExpiredTitle: 'Tu sesión de asientos ha caducado',
  accessExpiredCopy:
      'Recarga el mapa de asientos para continuar. Los asientos que ya están en tu carrito siguen retenidos hasta que termine el temporizador.',
  dismissError: 'Cerrar mensaje de error',
  testModeLong: 'Modo de prueba · no reserva nada',
  seatRemoved: 'Entrada eliminada',
  reloadSeatMap: 'Recargar el mapa de asientos',
  seatsTogether: 'Asientos juntos',
  moreSeats: 'Más asientos',
  fewerSeats: 'Menos asientos',
  lookAround: 'Mirar alrededor',
  aisleSeat: 'Asiento de pasillo',
  entrance: 'Entrada',
  resale: 'Reventa',
  resaleHolder: 'El titular de este asiento lo vende.',
  howManyTickets: '¿Cuántas entradas?',
  bookWholeArea: 'Reservar toda la zona',
  bookWord: 'Reservar',
  addTable: 'Añadir mesa',
  wholeTable: 'La mesa completa',
  removeTable: 'Quitar mesa',
  changeWord: 'Cambiar',
  accessNeeds: <String, String>{
    'wheelchair': 'Espacio para silla de ruedas',
    'companion': 'Asiento de acompañante',
    'semi-ambulatory': 'Movilidad reducida',
    'designated-aisle': 'Pasillo / transferencia',
    'step-free': 'Sin escalones',
    'hearing': 'Escucha asistida',
    'cart': 'Subtítulos en directo',
    'sign-language': 'Lengua de signos',
    'low-vision': 'Baja visión',
    'sensory-friendly': 'Sensorialmente amable',
    'plus-size': 'Talla grande',
    'lift-armrest': 'Reposabrazos abatible',
  },
  boothTypes: <String, String>{
    'inline': 'Stand en línea · 1 lado abierto',
    'corner': 'Stand en esquina · 2 lados abiertos',
    'peninsula': 'Stand en península · 3 lados abiertos',
    'island': 'Stand isla · 4 lados abiertos',
  },
  seatsLeft: _seatsLeftEs,
  moreCount: _moreCountEs,
  addMinutes: _addMinutesEs,
  fromPrice: _fromPriceEs,
  sightline: _sightlineEs,
  secureMoreAndCheckout: _secureMoreAndCheckoutEs,
  accessFreeCount: _accessFreeCountEs,
  seatJustTakenByAnother: _seatJustTakenByAnotherEs,
  labelNoLongerAvailable: _labelNoLongerAvailableEs,
  labelsNoLongerAvailable: _labelsNoLongerAvailableEs,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherEs,
  maxTicketsForOrder: _maxTicketsForOrderEs,
  couldNotRemoveLabel: _couldNotRemoveLabelEs,
  peekSecured: _peekSecuredEs,
  venueMap: _venueMapEs,
  accessibleStep: _accessibleStepEs,
  chooseMinMaxGuests: _chooseMinMaxGuestsEs,
  chooseMore: _chooseMoreEs,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeEs,
  accessNeedWithCount: _accessNeedWithCountEs,
  rowSeat: _rowSeatEs,
  rowSeats: _rowSeatsEs,
  placeSeat: _placeSeatEs,
  placeSeats: _placeSeatsEs,
  seatAlone: _seatAloneEs,
  seatsAlone: _seatsAloneEs,
  seatRange: _seatRangeEs,
  listPair: _listPairEs,
  listMiddle: _listMiddleEs,
  listLast: _listLastEs,
  priceEach: _priceEachEs,
  perGuestPrice: _perGuestPriceEs,
  addTableFor: _addTableForEs,
  atThisTable: _atThisTableEs,
  wholeTableNote: _wholeTableNoteEs,
  keepGuests: _keepGuestsEs,
  changeGuests: _changeGuestsEs,
  ticketCount: _ticketCountEs,
  findBestSeats: _findBestSeatsEs,
  reselectSeats: _reselectSeatsEs,
  seatsFree: _seatsFreeEs,
  seatsLeftInSection: _seatsLeftInSectionEs,
  holdLapsedStillFree: _holdLapsedStillFreeEs,
  holdLapsedSomeTaken: _holdLapsedSomeTakenEs,
  holdLapsedAllTaken: _holdLapsedAllTakenEs,
  accessibleSections: _accessibleSectionsEs,
  placesAvailable: _placesAvailableEs,
  removeTickets: _removeTicketsEs,
  holdMinutesLeft: _holdMinutesLeftEs,
  holdSecondsLeft: _holdSecondsLeftEs,
  holdLapsedBody: _holdLapsedBodyEs,
  seatsNotRecovered: _seatsNotRecoveredEs,
  activeFilters: _activeFiltersEs,
  accessibilityFiltersActive: _accessibilityFiltersActiveEs,
  onlyLeft: _onlyLeftEs,
  maintenancePaused: _maintenancePausedEs,
  addSeats: _addSeatsEs,
  removeSeats: _removeSeatsEs,
  soldTogether: _soldTogetherEs,
  guestCount: _guestCountEs,
  salesCloseHeld: _salesCloseHeldEs,
  addTicketsFor: _addTicketsForEs,
  continueWithTotal: _continueWithTotalEs,
);
