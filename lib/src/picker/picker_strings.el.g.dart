// GENERATED — do not edit.
//
// Source: design/locale_strings.json (el)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_plural_rules.dart';
import 'picker_strings.dart';

String _seatsLeftEl(int count) => 'Απομένουν $count';

String _moreCountEl(int count) => '+$count ακόμη';

String _addMinutesEl(int minutes) => '+$minutes λεπτά';

String _fromPriceEl(String money) => 'Από $money';

String _sightlineEl(String metres) => '≈ $metres m από τη σκηνή';

String _secureMoreAndCheckoutEl(int count) =>
    'Εξασφαλίστε $count ακόμη και πληρώστε';

String _accessFreeCountEl(int count) => '$count ελεύθερες';

String _seatJustTakenByAnotherEl(String label) =>
    'Η θέση $label μόλις καταλήφθηκε από άλλον αγοραστή.';

String _labelNoLongerAvailableEl(String label) =>
    'Το $label δεν είναι πλέον διαθέσιμο. Επιλέξτε άλλη θέση.';

String _labelsNoLongerAvailableEl(String labels) =>
    'Τα $labels δεν είναι πλέον διαθέσιμα. Επιλέξτε άλλη ομάδα.';

String _couldNotFindSeatsTogetherEl(int count) =>
    'Δεν βρήκαμε $count θέσεις μαζί. Δοκιμάστε λιγότερες θέσεις ή άλλον τύπο εισιτηρίου.';

String _maxTicketsForOrderEl(int count) =>
    'Μπορείτε να επιλέξετε έως $count εισιτήρια για αυτή την παραγγελία.';

String _couldNotRemoveLabelEl(String label) =>
    'Δεν ήταν δυνατή η αφαίρεση του $label. Η κράτησή σας παραμένει ως έχει.';

String _peekSecuredEl(int count, String total) =>
    '✓ $count εξασφαλίστηκαν · $total. Δεν θα χρεωθείτε ακόμη';

String _venueMapEl(String venue) => 'Χάρτης θέσεων για $venue';

String _accessibleStepEl(int index, int total) => '$index από $total';

String _chooseMinMaxGuestsEl(int min, int max) =>
    'Επιλέξτε από $min έως $max καλεσμένους.';

String _chooseMoreEl(int count) => 'Επιλέξτε $count ακόμη';

String _seatsHeldForNeedMoreTimeEl(String time) =>
    'Οι θέσεις σας είναι δεσμευμένες για $time. Χρειάζεστε περισσότερο χρόνο;';

String _accessNeedWithCountEl(String need, int count) => '$need · $count';

String _rowSeatEl(String row, String seat) => 'Σειρά $row, θέση $seat';

String _rowSeatsEl(String row, String seats) => 'Σειρά $row, θέσεις $seats';

String _placeSeatEl(String place, String seat) => '$place, θέση $seat';

String _placeSeatsEl(String place, String seats) => '$place, θέσεις $seats';

String _seatAloneEl(String seat) => 'Θέση $seat';

String _seatsAloneEl(String seats) => 'Θέσεις $seats';

String _seatRangeEl(String from, String to) => '$from έως $to';

String _listPairEl(String first, String second) => '$first και $second';

String _listMiddleEl(String first, String second) => '$first, $second';

String _listLastEl(String first, String second) => '$first και $second';

String _priceEachEl(String price) => '$price ανά θέση';

String _perGuestPriceEl(String price) => '$price ανά καλεσμένο';

String _addTableForEl(int count) => 'Προσθήκη τραπεζιού για $count';

String _atThisTableEl(int min, int max) => '$min έως $max σε αυτό το τραπέζι';

String _wholeTableNoteEl(String guests) =>
    '$guests. Κανείς άλλος δεν κάθεται εδώ.';

String _keepGuestsEl(String guests) => 'Διατήρηση: $guests';

String _changeGuestsEl(String guests) => 'Αλλαγή: $guests';

String _ticketCountEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => '$count εισιτήριο',
  _ => '$count εισιτήρια',
};

String _findBestSeatsEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Βρείτε $count καλύτερη θέση',
      _ => 'Βρείτε τις $count καλύτερες θέσεις',
    };

String _reselectSeatsEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Επιλέξτε την ξανά',
      _ => 'Επιλέξτε τις ξανά',
    };

String _seatsFreeEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => '$count θέση',
  _ => '$count θέσεις',
};

String _seatsLeftInSectionEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Απομένει $count θέση',
      _ => 'Απομένουν $count θέσεις',
    };

String _holdLapsedStillFreeEl(int count) => switch (pickerPluralCategory(
  'el',
  count,
)) {
  PickerPluralCategory.one =>
    'Η κράτησή σας έληξε όσο λείπατε. Αυτή η θέση είναι ακόμη ελεύθερη.',
  _ =>
    'Η κράτησή σας έληξε όσο λείπατε. Αυτές οι θέσεις είναι ακόμη ελεύθερες.',
};

String _holdLapsedSomeTakenEl(int count) => switch (pickerPluralCategory(
  'el',
  count,
)) {
  PickerPluralCategory.one =>
    'Η κράτησή σας έληξε όσο λείπατε και $count από αυτές τις θέσεις έχει ήδη κρατηθεί. Οι υπόλοιπες είναι ακόμη ελεύθερες.',
  _ =>
    'Η κράτησή σας έληξε όσο λείπατε και $count από αυτές τις θέσεις έχουν ήδη κρατηθεί. Οι υπόλοιπες είναι ακόμη ελεύθερες.',
};

String _holdLapsedAllTakenEl(int count) => switch (pickerPluralCategory(
  'el',
  count,
)) {
  PickerPluralCategory.one =>
    'Η κράτησή σας έληξε όσο λείπατε και αυτή η θέση έχει ήδη κρατηθεί.',
  _ =>
    'Η κράτησή σας έληξε όσο λείπατε και αυτές οι θέσεις έχουν ήδη κρατηθεί.',
};

String _accessibleSectionsEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => '$count τμήμα',
      _ => '$count τμήματα',
    };

String _placesAvailableEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => '$count θέση διαθέσιμη αυτή τη στιγμή',
      _ => '$count θέσεις διαθέσιμες αυτή τη στιγμή',
    };

String _removeTicketsEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Αφαίρεση $count εισιτηρίου',
      _ => 'Αφαίρεση $count εισιτηρίων',
    };

String _holdMinutesLeftEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Απομένει $count λεπτό',
      _ => 'Απομένουν $count λεπτά',
    };

String _holdSecondsLeftEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Απομένει $count δευτερόλεπτο',
      _ => 'Απομένουν $count δευτερόλεπτα',
    };

String _holdLapsedBodyEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Ήταν δεσμευμένες για $count λεπτό.',
      _ => 'Ήταν δεσμευμένες για $count λεπτά.',
    };

String _seatsNotRecoveredEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => '$count θέση δεν ήταν δυνατό να ανακτηθεί',
      _ => '$count θέσεις δεν ήταν δυνατό να ανακτηθούν',
    };

String _activeFiltersEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => '$count φίλτρο',
      _ => '$count φίλτρα',
    };

String _accessibilityFiltersActiveEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => '$count ενεργό φίλτρο προσβασιμότητας',
      _ => '$count ενεργά φίλτρα προσβασιμότητας',
    };

String _onlyLeftEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => 'Απομένει $count θέση',
  _ => 'Απομένουν $count θέσεις',
};

String _maintenancePausedEl(int count) => switch (pickerPluralCategory(
  'el',
  count,
)) {
  PickerPluralCategory.one =>
    'Οι κρατήσεις έχουν διακοπεί προσωρινά για συντήρηση. Δοκιμάστε ξανά σε περίπου $count λεπτό.',
  _ =>
    'Οι κρατήσεις έχουν διακοπεί προσωρινά για συντήρηση. Δοκιμάστε ξανά σε περίπου $count λεπτά.',
};

String _addSeatsEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => 'Προσθήκη $count θέσης',
  _ => 'Προσθήκη $count θέσεων',
};

String _removeSeatsEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => 'Αφαίρεση $count θέσης',
  _ => 'Αφαίρεση $count θέσεων',
};

String _soldTogetherEl(int count) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Αυτή η $count θέση πωλείται μαζί.',
      _ => 'Αυτές οι $count θέσεις πωλούνται μαζί.',
    };

String _guestCountEl(int count) => switch (pickerPluralCategory('el', count)) {
  PickerPluralCategory.one => '$count καλεσμένος',
  _ => '$count καλεσμένοι',
};

String _salesCloseHeldEl(int count) => switch (pickerPluralCategory(
  'el',
  count,
)) {
  PickerPluralCategory.one =>
    'Η $count θέση σας εξακολουθεί να κρατείται για εσάς. Ολοκληρώστε την πληρωμή για να την κρατήσετε.',
  _ =>
    'Οι $count θέσεις σας εξακολουθούν να κρατούνται για εσάς. Ολοκληρώστε την πληρωμή για να τις κρατήσετε.',
};

String _addTicketsForEl(int count, String price) =>
    switch (pickerPluralCategory('el', count)) {
      PickerPluralCategory.one => 'Προσθήκη $count εισιτηρίου · $price',
      _ => 'Προσθήκη $count εισιτηρίων · $price',
    };

String _continueWithTotalEl(String money) => 'Συνέχεια \u00b7 $money';

/// The `el` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsEl = SeatLayerPickerStrings(
  close: 'Κλείσιμο',
  overview: 'Χώρος',
  backToVenue: 'Επιστροφή στον χώρο',
  cancel: 'Ακύρωση',
  select: 'Επιλογή',
  removeSeat: 'Αφαίρεση θέσης',
  viewFromHere: 'Θέα από εδώ',
  openVenue360: 'Άνοιγμα του χώρου σε 360°',
  recentre: 'Επανακεντράρισμα στη σκηνή',
  viewFromYourSeat: 'θέα από τη θέση σας',
  emptyTrayHint:
      'Πατήστε μια θέση στον χάρτη ή αφήστε μας να επιλέξουμε τις καλύτερες διαθέσιμες για εσάς.',
  anyTicketType: 'Οποιοσδήποτε τύπος εισιτηρίου',
  anyVenueZone: 'Οποιαδήποτε ζώνη',
  bestSeats: 'Καλύτερες θέσεις',
  showLess: 'Εμφάνιση λιγότερων',
  undo: 'Αναίρεση',
  holdAndCheckout: 'Κράτηση θέσεων και πληρωμή',
  poweredBy: 'Με την υποστήριξη του SeatLayer',
  testMode: 'Δοκιμαστική λειτουργία',
  accessibility: 'Επιλογές προσβασιμότητας και χρωμάτων',
  accessibilityTitle: 'Επιλογές προσβασιμότητας και χρωμάτων',
  fitVenue: 'Εμφάνιση όλου του χώρου',
  fitWholeVenue: 'Εμφάνιση όλου του χώρου',
  loading: 'Φόρτωση χάρτη θέσεων…',
  errorMessage: 'Ο χάρτης θέσεων δεν φορτώθηκε',
  retry: 'Δοκιμάστε ξανά',
  accessRefresh: 'Ανανέωση',
  noSeatsSelected: 'Δεν επιλέχθηκαν θέσεις',
  findBestSeatsCta: 'Βρείτε τις καλύτερες θέσεις',
  organizerNote: 'Σημείωση διοργανωτή',
  accessiblePhysicalSeat: 'Προσβάσιμη φυσική θέση',
  emptyWheelchairSpace: 'Κενή θέση αναπηρικού αμαξιδίου',
  findSeatsTogether: 'Βρείτε θέσεις μαζί',
  aboutBestSeats: 'Σχετικά με την εύρεση θέσεων μαζί',
  closestGroupChosenInstantly:
      'Η πλησιέστερη διαθέσιμη ομάδα, επιλεγμένη αμέσως.',
  hideLimitedView: 'Απόκρυψη θέσεων με περιορισμένη θέα',
  colorblindSafe: 'Χρώματα φιλικά προς την αχρωματοψία',
  notAvailable: 'Μη διαθέσιμο',
  viewGroupTitle: 'ΠΡΟΒΟΛΗ',
  restrictedView: 'Περιορισμένη θέα',
  obstructedView: 'Θέα με εμπόδιο',
  premiumSeat: 'Θέση premium',
  continueWord: 'Συνέχεια',
  allFloors: 'Όλα τα επίπεδα',
  levelsAndAreas: 'Επίπεδα και περιοχές',
  levels: 'Επίπεδα',
  areas: 'Ζώνες',
  previousSection: 'Προηγούμενο τμήμα',
  nextSection: 'Επόμενο τμήμα',
  addSeat: 'Προσθήκη θέσης',
  added: 'Προστέθηκε',
  sectionWord: 'Τμήμα',
  rowWord: 'Σειρά',
  seatWord: 'Θέση',
  seeItIn3D: 'Δείτε το σε 3D',
  viewFromThisSeat: 'Θέα από αυτή τη θέση',
  allPrices: 'Όλες οι τιμές',
  ticketPrices: 'Τιμές εισιτηρίων',
  seatCategories: 'Κατηγορίες θέσεων',
  free: 'Δωρεάν',
  yourSeats: 'Οι θέσεις σας',
  ticketType: 'Τύπος εισιτηρίου',
  tierCompanionGuidance: 'Απαιτεί τη διπλανή θέση αναπηρικού αμαξιδίου',
  findingBestSeats: 'Αναζήτηση των καλύτερων θέσεων…',
  findSeats: 'Εύρεση θέσεων',
  expandCart: 'Άνοιγμα πίνακα εισιτηρίων',
  collapseCart: 'Σύμπτυξη πίνακα εισιτηρίων',
  continueToCheckout: 'Συνέχεια στην πληρωμή',
  secureMore: 'Εξασφαλίστε περισσότερες',
  selectSeats: 'Επιλογή θέσεων',
  pickYourSeats: 'Επιλέξτε τις θέσεις σας',
  salesClosedPill: 'Οι πωλήσεις έκλεισαν',
  salesClosedCta: 'Οι πωλήσεις έκλεισαν',
  confirmOrCancelSeat: 'Επιβεβαιώστε ή ακυρώστε αυτή τη θέση',
  securingSeats: 'Εξασφαλίζουμε τις θέσεις σας…',
  openingCheckout: 'Άνοιγμα ασφαλούς πληρωμής…',
  testModeExplained:
      'Οι κρατήσεις εδώ δεν είναι πραγματικές και δεν χρεώνεται καμία κάρτα',
  displayOptions: 'Επιλογές εμφάνισης',
  companionSeatsNote: 'Οι διπλανές θέσεις συνοδού παραμένουν επιλέξιμες',
  zoomIn: 'Μεγέθυνση',
  zoomOut: 'Σμίκρυνση',
  rotateVenue: 'Σύρετε για περιστροφή του χώρου',
  moveVenue: 'Σύρετε για μετακίνηση του χώρου',
  mapView: 'Χάρτης',
  flat2dMap: 'Επίπεδος χάρτης 2D',
  interactive3dVenueView: 'Διαδραστική προβολή 3D του χώρου',
  venueView: 'Προβολή χώρου',
  listView: 'Λίστα',
  chooseFromList: 'Επιλογή θέσεων από λίστα',
  holdLapsedTitle: 'Οι θέσεις σας αποδεσμεύτηκαν',
  salesClosed: 'Οι πωλήσεις έκλεισαν',
  salesClosedCopy: 'Η πώληση εισιτηρίων για αυτή την εκδήλωση ολοκληρώθηκε.',
  salesClosedToast: 'Οι πωλήσεις για αυτή την εκδήλωση έχουν κλείσει.',
  salesNotOpenPill: 'Οι πωλήσεις δεν έχουν ξεκινήσει ακόμη',
  salesNotOpenCopy:
      'Τα εισιτήρια για αυτή την εκδήλωση δεν έχουν βγει ακόμη σε πώληση.',
  salesCloseTitle: 'Οι διαδικτυακές πωλήσεις έκλεισαν',
  salesCloseVenue:
      'Μπορείτε ακόμη να αγοράσετε εισιτήρια από το ταμείο του χώρου.',
  salesCloseSwitch:
      'Οι διαδικτυακές πωλήσεις μόλις έκλεισαν. Ο χάρτης θέσεων είναι πλέον μόνο για προβολή.',
  salesCloseTap:
      'Δεν μπορείτε να επιλέξετε θέσεις: οι διαδικτυακές πωλήσεις έκλεισαν',
  eventEndedTitle: 'Αυτή η εκδήλωση έχει τελειώσει',
  eventEndedToast: 'Αυτή η εκδήλωση έχει τελειώσει.',
  soldOutEyebrow: 'Αυτή η εκδήλωση',
  soldOutTitle: 'Εξαντλήθηκε',
  soldOutCopy:
      'Δεν υπάρχουν αυτή τη στιγμή διαθέσιμες αριθμημένες θέσεις για αυτή την εκδήλωση.',
  holdExpired: 'Η κράτησή σας έληξε. Οι θέσεις αποδεσμεύτηκαν. Επιλέξτε ξανά.',
  addingEllipsis: 'Προσθήκη…',
  moreTimeAdded: 'Προστέθηκε χρόνος. Οι θέσεις σας παραμένουν δεσμευμένες.',
  couldNotAddMoreTime:
      'Δεν ήταν δυνατή η προσθήκη χρόνου. Προχωρήστε τώρα στην πληρωμή.',
  seatsJustTaken:
      'Μία ή περισσότερες θέσεις μόλις καταλήφθηκαν. Επιλέξτε ξανά.',
  ticketTypeSoldOut:
      'Αυτός ο τύπος εισιτηρίου εξαντλήθηκε. Δοκιμάστε άλλον τύπο.',
  seatsNoLongerAvailableTryAnother:
      'Αυτές οι θέσεις δεν είναι πλέον διαθέσιμες. Δοκιμάστε άλλη ποσότητα ή τύπο εισιτηρίου.',
  companionPairRequired:
      'Επιλέξτε τη διπλανή θέση αναπηρικού αμαξιδίου με κάθε εισιτήριο συνοδού.',
  ticketOptionNotApplicable:
      'Αυτή η επιλογή εισιτηρίου δεν είναι διαθέσιμη για την επιλεγμένη θέση.',
  maintenancePausedShortly:
      'Οι κρατήσεις έχουν διακοπεί για λίγα λεπτά λόγω συντήρησης. Δοκιμάστε ξανά σε λίγο.',
  guestsOnly: 'Αυτή η εκδήλωση είναι για προσκεκλημένους.',
  guestChoiceClosed: 'Η επιλογή θέσεων δεν είναι ανοιχτή αυτή τη στιγμή.',
  maxOneTicketForOrder:
      'Μπορείτε να επιλέξετε έως 1 εισιτήριο για αυτή την παραγγελία.',
  tooManyAttempts: 'Πολλές προσπάθειες. Περιμένετε λίγο και δοκιμάστε ξανά.',
  seatHeldForRenewal:
      'Μία από αυτές τις θέσεις κρατείται για κάτοχο εισιτηρίου διαρκείας που μπορεί ακόμη να την ανανεώσει. Επιλέξτε άλλη θέση.',
  seatUnavailable: 'Αυτή η θέση δεν είναι διαθέσιμη.',
  eventUnavailable: 'Δεν είναι δυνατή η κράτηση εισιτηρίων εδώ αυτή τη στιγμή.',
  savedSeatsNotRestored:
      'Δεν ήταν δυνατή η επαναφορά των προηγούμενων θέσεών σας. Επιλέξτε ξανά.',
  allSetTitle: 'Όλα έτοιμα',
  confirmedAndOnWay: 'επιβεβαιώθηκε. Η επιβεβαίωση είναι καθ\' οδόν.',
  backToMap: 'Επιστροφή στον χάρτη',
  back: 'Πίσω',
  mapDidNotLoad: 'Ο χάρτης θέσεων δεν φορτώθηκε',
  checkConnection: 'Ελέγξτε τη σύνδεσή σας και δοκιμάστε ξανά.',
  offline: 'Είστε εκτός σύνδεσης',
  backOnline: 'Ξανά σε σύνδεση',
  stillHeld: 'Οι θέσεις σας παραμένουν δεσμευμένες.',
  updating: 'Ενημέρωση…',
  takingLonger: 'Αυτό αργεί περισσότερο από το συνηθισμένο. Περιμένετε…',
  loadingTakingLonger: 'Ο χάρτης θέσεων αργεί να φορτώσει. Περιμένετε…',
  couldNotReachCheckout: 'Δεν ήταν δυνατή η σύνδεση με το ταμείο.',
  accessPausedTitle: 'Αυτές οι θέσεις είναι δεσμευμένες αυτή τη στιγμή',
  accessPausedCopy:
      'Ο διοργανωτής έχει διακόψει προσωρινά αυτή την επιλογή. Δοκιμάστε ξανά σε λίγα λεπτά.',
  accessRevokedTitle: 'Αυτός ο σύνδεσμος πρόσβασης δεν είναι πλέον ενεργός',
  accessRevokedCopy:
      'Ζητήστε από όποιον σας έστειλε εδώ έναν νέο σύνδεσμο για να συνεχίσετε να κρατάτε αυτές τις θέσεις.',
  accessUnverifiedTitle: 'Δεν μπορέσαμε να επαληθεύσουμε την πρόσβασή σας',
  accessUnverifiedCopy:
      'Μπορείτε ακόμη να αγοράσετε ό,τι εμφανίζεται ως διαθέσιμο. Επικοινωνήστε με όποιον σας έστειλε εδώ για πρόσβαση στα υπόλοιπα.',
  generalAdmission: 'Μη αριθμημένες θέσεις',
  numberOfGuests: 'Αριθμός καλεσμένων',
  chooseGuestsCopy:
      'Επιλέξτε πόσοι καλεσμένοι θα καθίσουν μαζί. Αυτό το τραπέζι κρατείται αποκλειστικά για την παρέα σας.',
  fewerGuests: 'Λιγότεροι καλεσμένοι',
  moreGuests: 'Περισσότεροι καλεσμένοι',
  selectTable: 'Επιλογή τραπεζιού',
  updateTable: 'Ενημέρωση τραπεζιού',
  removeWord: 'Αφαίρεση',
  floorWord: 'Όροφος',
  totalWord: 'Σύνολο',
  adjustSelection: 'Προσαρμογή επιλογής θέσεων',
  backToSeatMap: 'Επιστροφή στον χάρτη θέσεων',
  chooseSeats: 'Επιλέξτε τις θέσεις σας',
  chooseTickets: 'Επιλέξτε εισιτήρια',
  placeWord: 'ΘΕΣΗ',
  guestsWord: 'Καλεσμένοι',
  tableWord: 'Τραπέζι',
  ticketWord: 'Εισιτήριο',
  passport: 'Προφίλ θέσης',
  venue3D: '3D',
  venueZone: 'Ζώνη χώρου',
  venueMapHint:
      'Οι θέσεις επιλέγονται με τα στοιχεία ελέγχου γύρω από τον χάρτη: τη γραμμή τιμών από πάνω, τα στοιχεία ελέγχου τμημάτων από κάτω και τον πίνακα εισιτηρίων στο κάτω μέρος.',
  previousSeat: 'Προηγούμενη θέση',
  nextSeat: 'Επόμενη θέση',
  orbitMode: 'Περιστροφή χώρου',
  panMode: 'Μετακίνηση χώρου',
  openInteractive3dVenue: 'Άνοιγμα διαδραστικού χώρου 3D',
  showSeatsFor: 'ΕΜΦΑΝΙΣΗ ΘΕΣΕΩΝ ΓΙΑ',
  accessJumpFirstSection: 'Μετάβαση στο πρώτο τμήμα',
  accessJumpNextSection: 'Μετάβαση στο επόμενο τμήμα',
  fewerTickets: 'Λιγότερα εισιτήρια',
  moreTickets: 'Περισσότερα εισιτήρια',
  addTickets: 'Προσθήκη εισιτηρίων',
  noSelectableSeats:
      'Δεν υπάρχουν διαθέσιμες θέσεις για επιλογή αυτή τη στιγμή.',
  confirmYourTickets: 'Επιβεβαιώστε τα εισιτήριά σας',
  seatsSecuredOpeningCheckout: 'Οι θέσεις εξασφαλίστηκαν. Άνοιγμα πληρωμής…',
  holdInCheckoutTitle: 'Οι θέσεις σας βρίσκονται ήδη στην πληρωμή',
  holdInCheckoutBody:
      'Ολοκληρώστε την πληρωμή για να τις κρατήσετε. Για να επιλέξετε άλλες θέσεις, αποδεσμεύστε πρώτα αυτές — επιστρέφουν προς πώληση.',
  releaseAndChangeSeats: 'Αποδέσμευση και αλλαγή θέσεων',
  holdAlreadyHeldTitle: 'Οι θέσεις σας είναι ήδη δεσμευμένες',
  holdAlreadyHeldBody: 'Συνεχίστε στην πληρωμή για να τις κρατήσετε.',
  accessExpiredTitle: 'Η συνεδρία επιλογής θέσεων έληξε',
  accessExpiredCopy:
      'Φορτώστε ξανά τον χάρτη θέσεων για να συνεχίσετε. Οι θέσεις που είναι ήδη στο καλάθι σας παραμένουν δεσμευμένες μέχρι να μηδενιστεί το χρονόμετρο.',
  dismissError: 'Κλείσιμο σφάλματος',
  testModeLong: 'Δοκιμαστική λειτουργία · καμία πραγματική κράτηση',
  seatRemoved: 'Το εισιτήριο αφαιρέθηκε',
  reloadSeatMap: 'Επαναφόρτωση χάρτη θέσεων',
  seatsTogether: 'Θέσεις δίπλα-δίπλα',
  moreSeats: 'Περισσότερες θέσεις',
  fewerSeats: 'Λιγότερες θέσεις',
  lookAround: 'Κοιτάξτε γύρω',
  aisleSeat: 'Θέση στον διάδρομο',
  entrance: 'Είσοδος',
  resale: 'Μεταπώληση',
  resaleHolder: 'Ο κάτοχος αυτής της θέσης την πουλά.',
  howManyTickets: 'Πόσα εισιτήρια;',
  bookWholeArea: 'Κράτηση όλου του χώρου',
  bookWord: 'Κράτηση',
  addTable: 'Προσθήκη τραπεζιού',
  wholeTable: 'Ολόκληρο το τραπέζι',
  removeTable: 'Αφαίρεση τραπεζιού',
  changeWord: 'Αλλαγή',
  accessNeeds: <String, String>{
    'wheelchair': 'Θέση αμαξιδίου',
    'companion': 'Θέση συνοδού',
    'semi-ambulatory': 'Περιορισμένη κινητικότητα',
    'designated-aisle': 'Διάδρομος / μετακίνηση',
    'step-free': 'Χωρίς σκαλιά',
    'hearing': 'Υποβοήθηση ακοής',
    'cart': 'Ζωντανοί υπότιτλοι',
    'sign-language': 'Νοηματική γλώσσα',
    'low-vision': 'Χαμηλή όραση',
    'sensory-friendly': 'Αισθητηριακά φιλική',
    'plus-size': 'Μεγαλύτερο μέγεθος',
    'lift-armrest': 'Ανασηκούμενο μπράτσο',
  },
  boothTypes: <String, String>{
    'inline': 'Γραμμικό περίπτερο · 1 ανοιχτή πλευρά',
    'corner': 'Γωνιακό περίπτερο · 2 ανοιχτές πλευρές',
    'peninsula': 'Χερσονησιακό περίπτερο · 3 ανοιχτές πλευρές',
    'island': 'Νησιωτικό περίπτερο · 4 ανοιχτές πλευρές',
  },
  seatsLeft: _seatsLeftEl,
  moreCount: _moreCountEl,
  addMinutes: _addMinutesEl,
  fromPrice: _fromPriceEl,
  sightline: _sightlineEl,
  secureMoreAndCheckout: _secureMoreAndCheckoutEl,
  accessFreeCount: _accessFreeCountEl,
  seatJustTakenByAnother: _seatJustTakenByAnotherEl,
  labelNoLongerAvailable: _labelNoLongerAvailableEl,
  labelsNoLongerAvailable: _labelsNoLongerAvailableEl,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherEl,
  maxTicketsForOrder: _maxTicketsForOrderEl,
  couldNotRemoveLabel: _couldNotRemoveLabelEl,
  peekSecured: _peekSecuredEl,
  venueMap: _venueMapEl,
  accessibleStep: _accessibleStepEl,
  chooseMinMaxGuests: _chooseMinMaxGuestsEl,
  chooseMore: _chooseMoreEl,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeEl,
  accessNeedWithCount: _accessNeedWithCountEl,
  rowSeat: _rowSeatEl,
  rowSeats: _rowSeatsEl,
  placeSeat: _placeSeatEl,
  placeSeats: _placeSeatsEl,
  seatAlone: _seatAloneEl,
  seatsAlone: _seatsAloneEl,
  seatRange: _seatRangeEl,
  listPair: _listPairEl,
  listMiddle: _listMiddleEl,
  listLast: _listLastEl,
  priceEach: _priceEachEl,
  perGuestPrice: _perGuestPriceEl,
  addTableFor: _addTableForEl,
  atThisTable: _atThisTableEl,
  wholeTableNote: _wholeTableNoteEl,
  keepGuests: _keepGuestsEl,
  changeGuests: _changeGuestsEl,
  ticketCount: _ticketCountEl,
  findBestSeats: _findBestSeatsEl,
  reselectSeats: _reselectSeatsEl,
  seatsFree: _seatsFreeEl,
  seatsLeftInSection: _seatsLeftInSectionEl,
  holdLapsedStillFree: _holdLapsedStillFreeEl,
  holdLapsedSomeTaken: _holdLapsedSomeTakenEl,
  holdLapsedAllTaken: _holdLapsedAllTakenEl,
  accessibleSections: _accessibleSectionsEl,
  placesAvailable: _placesAvailableEl,
  removeTickets: _removeTicketsEl,
  holdMinutesLeft: _holdMinutesLeftEl,
  holdSecondsLeft: _holdSecondsLeftEl,
  holdLapsedBody: _holdLapsedBodyEl,
  seatsNotRecovered: _seatsNotRecoveredEl,
  activeFilters: _activeFiltersEl,
  accessibilityFiltersActive: _accessibilityFiltersActiveEl,
  onlyLeft: _onlyLeftEl,
  maintenancePaused: _maintenancePausedEl,
  addSeats: _addSeatsEl,
  removeSeats: _removeSeatsEl,
  soldTogether: _soldTogetherEl,
  guestCount: _guestCountEl,
  salesCloseHeld: _salesCloseHeldEl,
  addTicketsFor: _addTicketsForEl,
  continueWithTotal: _continueWithTotalEl,
);
