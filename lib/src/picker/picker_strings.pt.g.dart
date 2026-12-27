// GENERATED — do not edit.
//
// Source: design/locale_strings.json (pt)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftPt(int count) => 'Restam $count';

String _moreCountPt(int count) => '+$count mais';

String _addMinutesPt(int minutes) => '+$minutes min';

String _fromPricePt(String money) => 'Desde $money';

String _sightlinePt(String metres) => '≈ $metres m até ao palco';

String _secureMoreAndCheckoutPt(int count) => 'Garantir mais $count e pagar';

String _accessFreeCountPt(int count) => '$count livres';

String _seatJustTakenByAnotherPt(String label) =>
    'O lugar $label acabou de ser ocupado por outro comprador.';

String _labelNoLongerAvailablePt(String label) =>
    '$label já não está disponível. Escolha outro lugar.';

String _labelsNoLongerAvailablePt(String labels) =>
    '$labels já não estão disponíveis. Escolha outro grupo.';

String _couldNotFindSeatsTogetherPt(int count) =>
    'Não encontrámos $count lugares juntos. Tente menos lugares ou outro tipo de bilhete.';

String _maxTicketsForOrderPt(int count) =>
    'Pode selecionar até $count bilhetes nesta encomenda.';

String _couldNotRemoveLabelPt(String label) =>
    'Não foi possível remover $label. A sua reserva mantém-se.';

String _peekSecuredPt(int count, String total) =>
    '✓ $count garantidos · $total. Ainda não foi cobrado nada';

String _venueMapPt(String venue) => 'Mapa de lugares de $venue';

String _accessibleStepPt(int index, int total) => '$index de $total';

String _chooseMinMaxGuestsPt(int min, int max) =>
    'Escolhe entre $min e $max convidados.';

String _chooseMorePt(int count) => 'Escolhe mais $count';

String _seatsHeldForNeedMoreTimePt(String time) =>
    'Os teus lugares estão reservados durante $time. Precisas de mais tempo?';

String _accessNeedWithCountPt(String need, int count) => '$need · $count';

String _rowSeatPt(String row, String seat) => 'Fila $row, lugar $seat';

String _rowSeatsPt(String row, String seats) => 'Fila $row, lugares $seats';

String _placeSeatPt(String place, String seat) => '$place, lugar $seat';

String _placeSeatsPt(String place, String seats) => '$place, lugares $seats';

String _seatAlonePt(String seat) => 'Lugar $seat';

String _seatsAlonePt(String seats) => 'Lugares $seats';

String _seatRangePt(String from, String to) => '$from a $to';

String _listPairPt(String first, String second) => '$first e $second';

String _listMiddlePt(String first, String second) => '$first, $second';

String _listLastPt(String first, String second) => '$first e $second';

String _priceEachPt(String price) => '$price por lugar';

String _perGuestPricePt(String price) => '$price por convidado';

String _addTableForPt(int count) => 'Adicionar mesa para $count';

String _atThisTablePt(int min, int max) => 'De $min a $max nesta mesa';

String _wholeTableNotePt(String guests) =>
    '$guests. Mais ninguém se senta aqui.';

String _keepGuestsPt(String guests) => 'Manter $guests';

String _changeGuestsPt(String guests) => 'Mudar para $guests';

String _ticketCountPt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => '$count bilhete',
  PickerPluralCategory.many => '$count bilhetes',
  _ => '$count bilhetes',
};

String _findBestSeatsPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Encontrar $count melhor lugar',
      PickerPluralCategory.many => 'Encontrar os $count melhores lugares',
      _ => 'Encontrar os $count melhores lugares',
    };

String _reselectSeatsPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Selecioná-lo novamente',
      PickerPluralCategory.many => 'Selecioná-los novamente',
      _ => 'Selecioná-los novamente',
    };

String _seatsFreePt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => '$count lugar',
  PickerPluralCategory.many => '$count lugares',
  _ => '$count lugares',
};

String _seatsLeftInSectionPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Resta $count lugar',
      PickerPluralCategory.many => 'Restam $count lugares',
      _ => 'Restam $count lugares',
    };

String _holdLapsedStillFreePt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one =>
    'A sua reserva expirou enquanto esteve ausente. Esse lugar continua livre.',
  PickerPluralCategory.many =>
    'A sua reserva expirou enquanto esteve ausente. Esses lugares continuam livres.',
  _ =>
    'A sua reserva expirou enquanto esteve ausente. Esses lugares continuam livres.',
};

String _holdLapsedSomeTakenPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one =>
    'A sua reserva expirou enquanto esteve ausente e $count desses lugares já foi ocupado. Os restantes continuam livres.',
  PickerPluralCategory.many =>
    'A sua reserva expirou enquanto esteve ausente e $count desses lugares já foram ocupados. Os restantes continuam livres.',
  _ =>
    'A sua reserva expirou enquanto esteve ausente e $count desses lugares já foram ocupados. Os restantes continuam livres.',
};

String _holdLapsedAllTakenPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one =>
    'A sua reserva expirou enquanto esteve ausente e esse lugar já foi ocupado.',
  PickerPluralCategory.many =>
    'A sua reserva expirou enquanto esteve ausente e esses lugares já foram ocupados.',
  _ =>
    'A sua reserva expirou enquanto esteve ausente e esses lugares já foram ocupados.',
};

String _accessibleSectionsPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => '$count setor',
      PickerPluralCategory.many => '$count de setores',
      _ => '$count setores',
    };

String _placesAvailablePt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one => '$count lugar disponível neste momento',
  PickerPluralCategory.many => '$count de lugares disponíveis neste momento',
  _ => '$count lugares disponíveis neste momento',
};

String _removeTicketsPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Remover $count bilhete',
      PickerPluralCategory.many => 'Remover $count de bilhetes',
      _ => 'Remover $count bilhetes',
    };

String _holdMinutesLeftPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Falta $count minuto',
      PickerPluralCategory.many => 'Faltam $count de minutos',
      _ => 'Faltam $count minutos',
    };

String _holdSecondsLeftPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Falta $count segundo',
      PickerPluralCategory.many => 'Faltam $count de segundos',
      _ => 'Faltam $count segundos',
    };

String _holdLapsedBodyPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Estiveram reservados durante $count minuto.',
      PickerPluralCategory.many =>
        'Estiveram reservados durante $count de minutos.',
      _ => 'Estiveram reservados durante $count minutos.',
    };

String _seatsNotRecoveredPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one => '$count lugar não pôde ser recuperado',
  PickerPluralCategory.many => '$count de lugares não puderam ser recuperados',
  _ => '$count lugares não puderam ser recuperados',
};

String _activeFiltersPt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => '$count filtro',
      PickerPluralCategory.many => '$count de filtros',
      _ => '$count filtros',
    };

String _accessibilityFiltersActivePt(int count) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => '$count filtro de acessibilidade ativo',
      PickerPluralCategory.many => '$count de filtros de acessibilidade ativos',
      _ => '$count filtros de acessibilidade ativos',
    };

String _onlyLeftPt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => 'Resta $count lugar',
  PickerPluralCategory.many => 'Restam $count lugares',
  _ => 'Restam $count lugares',
};

String _maintenancePausedPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one =>
    'A reserva está em pausa para manutenção. Tente novamente em cerca de $count minuto.',
  PickerPluralCategory.many =>
    'A reserva está em pausa para manutenção. Tente novamente em cerca de $count minutos.',
  _ =>
    'A reserva está em pausa para manutenção. Tente novamente em cerca de $count minutos.',
};

String _addSeatsPt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => 'Adicionar $count lugar',
  PickerPluralCategory.many => 'Adicionar $count lugares',
  _ => 'Adicionar $count lugares',
};

String _removeSeatsPt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => 'Remover $count lugar',
  PickerPluralCategory.many => 'Remover $count lugares',
  _ => 'Remover $count lugares',
};

String _soldTogetherPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one => 'Este $count lugar é vendido em conjunto.',
  PickerPluralCategory.many => 'Estes $count lugares são vendidos em conjunto.',
  _ => 'Estes $count lugares são vendidos em conjunto.',
};

String _guestCountPt(int count) => switch (pickerPluralCategory('pt', count)) {
  PickerPluralCategory.one => '$count convidado',
  PickerPluralCategory.many => '$count convidados',
  _ => '$count convidados',
};

String _salesCloseHeldPt(int count) => switch (pickerPluralCategory(
  'pt',
  count,
)) {
  PickerPluralCategory.one =>
    'O seu $count lugar continua reservado para si. Conclua o pagamento para o manter.',
  PickerPluralCategory.many =>
    'Os seus $count lugares continuam reservados para si. Conclua o pagamento para os manter.',
  _ =>
    'Os seus $count lugares continuam reservados para si. Conclua o pagamento para os manter.',
};

String _addTicketsForPt(int count, String price) =>
    switch (pickerPluralCategory('pt', count)) {
      PickerPluralCategory.one => 'Adicionar $count bilhete · $price',
      PickerPluralCategory.many => 'Adicionar $count bilhetes · $price',
      _ => 'Adicionar $count bilhetes · $price',
    };

String _continueWithTotalPt(String money) => 'Continuar \u00b7 $money';

/// The `pt` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsPt = SeatLayerPickerStrings(
  close: 'Fechar',
  overview: 'Recinto',
  backToVenue: 'Voltar ao recinto',
  cancel: 'Cancelar',
  select: 'Selecionar',
  removeSeat: 'Remover lugar',
  viewFromHere: 'Vista daqui',
  openVenue360: 'Abrir o recinto em 360°',
  recentre: 'Voltar a centrar no palco',
  viewFromYourSeat: 'vista do seu lugar',
  emptyTrayHint:
      'Toque num lugar no mapa, ou deixe-nos escolher os melhores disponíveis para si.',
  anyTicketType: 'Qualquer tipo de bilhete',
  anyVenueZone: 'Qualquer zona do recinto',
  bestSeats: 'Melhores lugares',
  showLess: 'Mostrar menos',
  undo: 'Anular',
  holdAndCheckout: 'Reservar lugares e pagar',
  poweredBy: 'Com tecnologia SeatLayer',
  testMode: 'Modo de teste',
  accessibility: 'Opções de acessibilidade e cor',
  accessibilityTitle: 'Opções de acessibilidade e cor',
  fitVenue: 'Mostrar todo o recinto',
  fitWholeVenue: 'Mostrar todo o recinto',
  loading: 'A carregar o mapa de lugares…',
  errorMessage: 'O mapa de lugares não carregou',
  retry: 'Tentar de novo',
  accessRefresh: 'Recarregar',
  noSeatsSelected: 'Nenhum lugar selecionado',
  findBestSeatsCta: 'Encontrar os melhores lugares',
  organizerNote: 'Nota do organizador',
  accessiblePhysicalSeat: 'Lugar físico acessível',
  emptyWheelchairSpace: 'Espaço para cadeira de rodas vazio',
  findSeatsTogether: 'Procurar lugares juntos',
  aboutBestSeats: 'Sobre encontrar lugares juntos',
  closestGroupChosenInstantly:
      'O grupo disponível mais próximo, escolhido num instante.',
  hideLimitedView: 'Ocultar lugares com vista limitada',
  colorblindSafe: 'Cores adaptadas a daltonismo',
  notAvailable: 'Indisponível',
  viewGroupTitle: 'VISTA',
  restrictedView: 'Vista limitada',
  obstructedView: 'Vista obstruída',
  premiumSeat: 'Lugar premium',
  continueWord: 'Continuar',
  allFloors: 'Todos os níveis',
  levelsAndAreas: 'Níveis e áreas',
  levels: 'Níveis',
  areas: 'Zonas',
  previousSection: 'Setor anterior',
  nextSection: 'Setor seguinte',
  addSeat: 'Adicionar lugar',
  added: 'Adicionado',
  sectionWord: 'Setor',
  rowWord: 'Fila',
  seatWord: 'Lugar',
  seeItIn3D: 'Ver em 3D',
  viewFromThisSeat: 'Vista deste lugar',
  allPrices: 'Todos os preços',
  ticketPrices: 'Preços dos bilhetes',
  seatCategories: 'Categorias de lugares',
  free: 'Grátis',
  yourSeats: 'Os seus lugares',
  ticketType: 'Tipo de bilhete',
  tierCompanionGuidance: 'Requer o lugar adjacente para cadeira de rodas',
  findingBestSeats: 'A procurar os melhores lugares…',
  findSeats: 'Procurar lugares',
  expandCart: 'Abrir o painel de bilhetes',
  collapseCart: 'Recolher o painel de bilhetes',
  continueToCheckout: 'Continuar para o pagamento',
  secureMore: 'Garantir mais',
  selectSeats: 'Selecionar lugares',
  pickYourSeats: 'Escolha os seus lugares',
  salesClosedPill: 'Vendas encerradas',
  salesClosedCta: 'Vendas encerradas',
  confirmOrCancelSeat: 'Confirmar ou cancelar este lugar',
  securingSeats: 'A garantir os seus lugares…',
  openingCheckout: 'A abrir o pagamento seguro…',
  testModeExplained: 'As reservas aqui não são reais e nenhum cartão é cobrado',
  displayOptions: 'Opções de visualização',
  companionSeatsNote:
      'Os lugares de acompanhante ao lado continuam selecionáveis',
  zoomIn: 'Ampliar',
  zoomOut: 'Reduzir',
  rotateVenue: 'Arraste para rodar o recinto',
  moveVenue: 'Arraste para mover o recinto',
  mapView: 'Mapa',
  flat2dMap: 'Mapa 2D plano',
  interactive3dVenueView: 'Vista 3D interativa do recinto',
  venueView: 'Vista do recinto',
  listView: 'Lista',
  chooseFromList: 'Escolher lugares numa lista',
  holdLapsedTitle: 'Os seus lugares foram libertados',
  salesClosed: 'Vendas encerradas',
  salesClosedCopy: 'A venda de bilhetes para este evento terminou.',
  salesClosedToast: 'As vendas para este evento estão encerradas.',
  salesNotOpenPill: 'As vendas ainda não começaram',
  salesNotOpenCopy: 'Os bilhetes para este evento ainda não estão à venda.',
  salesCloseTitle: 'As vendas online terminaram',
  salesCloseVenue: 'Ainda pode comprar bilhetes na bilheteira do local.',
  salesCloseSwitch:
      'As vendas online acabaram de terminar. O mapa de lugares agora é só para consulta.',
  salesCloseTap: 'Não é possível escolher lugares: as vendas online terminaram',
  eventEndedTitle: 'Este evento terminou',
  eventEndedToast: 'Este evento terminou.',
  soldOutEyebrow: 'Este evento',
  soldOutTitle: 'Esgotado',
  soldOutCopy:
      'Não há lugares marcados disponíveis para este evento neste momento.',
  holdExpired:
      'A sua reserva expirou. Os lugares foram libertados. Escolha de novo.',
  addingEllipsis: 'A adicionar…',
  moreTimeAdded: 'Mais tempo adicionado. Os seus lugares continuam reservados.',
  couldNotAddMoreTime:
      'Não foi possível adicionar mais tempo. Segue já para o pagamento.',
  seatsJustTaken:
      'Um ou mais lugares acabaram de ser ocupados. Escolha de novo.',
  ticketTypeSoldOut:
      'Esse tipo de bilhete está esgotado. Tente outro tipo de bilhete.',
  seatsNoLongerAvailableTryAnother:
      'Esses lugares já não estão disponíveis. Tente outra quantidade ou tipo de bilhete.',
  companionPairRequired:
      'Selecione o lugar adjacente para cadeira de rodas com cada bilhete de acompanhante.',
  ticketOptionNotApplicable:
      'Essa opção de bilhete não está disponível para o lugar selecionado.',
  maintenancePausedShortly:
      'A reserva está em pausa por alguns minutos para manutenção. Tente novamente em breve.',
  guestsOnly: 'Este evento é para convidados.',
  guestChoiceClosed: 'A escolha de lugares não está aberta agora.',
  maxOneTicketForOrder: 'Pode selecionar até 1 bilhete nesta encomenda.',
  tooManyAttempts:
      'Demasiadas tentativas. Aguarde um momento e tente novamente.',
  seatHeldForRenewal:
      'Um destes lugares está guardado para um titular de bilhete de temporada que ainda o pode renovar. Escolha outro lugar.',
  seatUnavailable: 'Este lugar não está disponível.',
  eventUnavailable: 'De momento, não é possível reservar bilhetes aqui.',
  savedSeatsNotRestored:
      'Não foi possível recuperar os seus lugares anteriores. Escolha novamente.',
  allSetTitle: 'Está tudo pronto',
  confirmedAndOnWay: 'confirmado. A confirmação vai a caminho.',
  backToMap: 'Voltar ao mapa',
  back: 'Voltar',
  mapDidNotLoad: 'O mapa de lugares não carregou',
  checkConnection: 'Verifique a sua ligação e tente de novo.',
  offline: 'Está sem ligação',
  backOnline: 'Ligação restabelecida',
  stillHeld: 'Os seus lugares continuam reservados.',
  updating: 'A atualizar…',
  takingLonger: 'Está a demorar mais do que o habitual. Aguarde…',
  loadingTakingLonger:
      'O mapa de lugares está a demorar mais a carregar. Aguarde…',
  couldNotReachCheckout: 'Não foi possível contactar o pagamento.',
  accessPausedTitle: 'Estes lugares estão retidos neste momento',
  accessPausedCopy:
      'O organizador pausou esta seleção. Tente de novo dentro de alguns minutos.',
  accessRevokedTitle: 'Esta ligação de acesso já não está ativa',
  accessRevokedCopy:
      'Para continuar a reservar estes lugares, peça uma nova ligação a quem lhe enviou esta.',
  accessUnverifiedTitle: 'Não conseguimos verificar o seu acesso',
  accessUnverifiedCopy:
      'Pode na mesma reservar tudo o que aparece como disponível. Para ter acesso ao resto, contacte quem lhe enviou esta ligação.',
  generalAdmission: 'Entrada geral',
  numberOfGuests: 'Número de convidados',
  chooseGuestsCopy:
      'Escolha quantos convidados se sentam juntos. Esta mesa fica reservada em exclusivo para o seu grupo.',
  fewerGuests: 'Menos convidados',
  moreGuests: 'Mais convidados',
  selectTable: 'Selecionar mesa',
  updateTable: 'Atualizar mesa',
  removeWord: 'Remover',
  floorWord: 'Piso',
  totalWord: 'Total',
  adjustSelection: 'Ajustar a seleção de lugares',
  backToSeatMap: 'Voltar ao mapa de lugares',
  chooseSeats: 'Escolhe os teus lugares',
  chooseTickets: 'Escolhe bilhetes',
  placeWord: 'LUGAR',
  guestsWord: 'Convidados',
  tableWord: 'Mesa',
  ticketWord: 'Bilhete',
  passport: 'Ficha do lugar',
  venue3D: '3D',
  venueZone: 'Zona do recinto',
  venueMapHint:
      'Os lugares escolhem-se com os controlos à volta do mapa: a barra de preços por cima, os controlos de setor por baixo e o painel de bilhetes no fundo.',
  previousSeat: 'Lugar anterior',
  nextSeat: 'Lugar seguinte',
  orbitMode: 'Rodar recinto',
  panMode: 'Mover recinto',
  openInteractive3dVenue: 'Abrir o recinto 3D interativo',
  showSeatsFor: 'MOSTRAR LUGARES PARA',
  accessJumpFirstSection: 'Ir para o primeiro setor',
  accessJumpNextSection: 'Ir para o setor seguinte',
  fewerTickets: 'Menos bilhetes',
  moreTickets: 'Mais bilhetes',
  addTickets: 'Adicionar bilhetes',
  noSelectableSeats: 'De momento, não há lugares selecionáveis disponíveis.',
  confirmYourTickets: 'Confirma os teus bilhetes',
  seatsSecuredOpeningCheckout: 'Lugares garantidos. A abrir o pagamento…',
  holdInCheckoutTitle: 'Os teus lugares já estão no pagamento',
  holdInCheckoutBody:
      'Conclui o pagamento para os manter. Para escolher outros lugares, liberta primeiro estes — voltam à venda.',
  releaseAndChangeSeats: 'Libertar e mudar de lugares',
  holdAlreadyHeldTitle: 'Os teus lugares já estão reservados',
  holdAlreadyHeldBody: 'Continua para o pagamento para os manter.',
  accessExpiredTitle: 'A tua sessão de lugares expirou',
  accessExpiredCopy:
      'Recarrega o mapa de lugares para continuar. Os lugares que já estão no teu carrinho continuam reservados até o temporizador terminar.',
  dismissError: 'Fechar o erro',
  testModeLong: 'Modo de teste · não reserva nada',
  seatRemoved: 'Bilhete removido',
  reloadSeatMap: 'Recarregar o mapa de lugares',
  seatsTogether: 'Lugares juntos',
  moreSeats: 'Mais lugares',
  fewerSeats: 'Menos lugares',
  lookAround: 'Olhar em volta',
  aisleSeat: 'Lugar no corredor',
  entrance: 'Entrada',
  resale: 'Revenda',
  resaleHolder: 'O titular deste lugar está a vendê-lo.',
  howManyTickets: 'Quantos bilhetes?',
  bookWholeArea: 'Reservar toda a área',
  bookWord: 'Reservar',
  addTable: 'Adicionar mesa',
  wholeTable: 'A mesa inteira',
  removeTable: 'Remover mesa',
  changeWord: 'Alterar',
  accessNeeds: <String, String>{
    'wheelchair': 'Espaço para cadeira de rodas',
    'companion': 'Lugar de acompanhante',
    'semi-ambulatory': 'Mobilidade reduzida',
    'designated-aisle': 'Corredor / transferência',
    'step-free': 'Sem degraus',
    'hearing': 'Apoio à audição',
    'cart': 'Legendagem em direto',
    'sign-language': 'Língua gestual',
    'low-vision': 'Baixa visão',
    'sensory-friendly': 'Sensorialmente adaptado',
    'plus-size': 'Tamanho grande',
    'lift-armrest': 'Apoio de braço rebatível',
  },
  boothTypes: <String, String>{
    'inline': 'Stand em linha · 1 lado aberto',
    'corner': 'Stand de esquina · 2 lados abertos',
    'peninsula': 'Stand península · 3 lados abertos',
    'island': 'Stand ilha · 4 lados abertos',
  },
  seatsLeft: _seatsLeftPt,
  moreCount: _moreCountPt,
  addMinutes: _addMinutesPt,
  fromPrice: _fromPricePt,
  sightline: _sightlinePt,
  secureMoreAndCheckout: _secureMoreAndCheckoutPt,
  accessFreeCount: _accessFreeCountPt,
  seatJustTakenByAnother: _seatJustTakenByAnotherPt,
  labelNoLongerAvailable: _labelNoLongerAvailablePt,
  labelsNoLongerAvailable: _labelsNoLongerAvailablePt,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherPt,
  maxTicketsForOrder: _maxTicketsForOrderPt,
  couldNotRemoveLabel: _couldNotRemoveLabelPt,
  peekSecured: _peekSecuredPt,
  venueMap: _venueMapPt,
  accessibleStep: _accessibleStepPt,
  chooseMinMaxGuests: _chooseMinMaxGuestsPt,
  chooseMore: _chooseMorePt,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimePt,
  accessNeedWithCount: _accessNeedWithCountPt,
  rowSeat: _rowSeatPt,
  rowSeats: _rowSeatsPt,
  placeSeat: _placeSeatPt,
  placeSeats: _placeSeatsPt,
  seatAlone: _seatAlonePt,
  seatsAlone: _seatsAlonePt,
  seatRange: _seatRangePt,
  listPair: _listPairPt,
  listMiddle: _listMiddlePt,
  listLast: _listLastPt,
  priceEach: _priceEachPt,
  perGuestPrice: _perGuestPricePt,
  addTableFor: _addTableForPt,
  atThisTable: _atThisTablePt,
  wholeTableNote: _wholeTableNotePt,
  keepGuests: _keepGuestsPt,
  changeGuests: _changeGuestsPt,
  ticketCount: _ticketCountPt,
  findBestSeats: _findBestSeatsPt,
  reselectSeats: _reselectSeatsPt,
  seatsFree: _seatsFreePt,
  seatsLeftInSection: _seatsLeftInSectionPt,
  holdLapsedStillFree: _holdLapsedStillFreePt,
  holdLapsedSomeTaken: _holdLapsedSomeTakenPt,
  holdLapsedAllTaken: _holdLapsedAllTakenPt,
  accessibleSections: _accessibleSectionsPt,
  placesAvailable: _placesAvailablePt,
  removeTickets: _removeTicketsPt,
  holdMinutesLeft: _holdMinutesLeftPt,
  holdSecondsLeft: _holdSecondsLeftPt,
  holdLapsedBody: _holdLapsedBodyPt,
  seatsNotRecovered: _seatsNotRecoveredPt,
  activeFilters: _activeFiltersPt,
  accessibilityFiltersActive: _accessibilityFiltersActivePt,
  onlyLeft: _onlyLeftPt,
  maintenancePaused: _maintenancePausedPt,
  addSeats: _addSeatsPt,
  removeSeats: _removeSeatsPt,
  soldTogether: _soldTogetherPt,
  guestCount: _guestCountPt,
  salesCloseHeld: _salesCloseHeldPt,
  addTicketsFor: _addTicketsForPt,
  continueWithTotal: _continueWithTotalPt,
);
