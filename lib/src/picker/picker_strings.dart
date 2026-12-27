import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import 'picker_plural_rules.dart';
import 'picker_strings_locales.g.dart';
import 'picker_tokens.g.dart';

part 'picker_strings_defaults.dart';

/// Every buyer-facing string the native picker chrome renders.
///
/// The map itself is localized by the runtime through
/// [SeatLayerPickerOptions.languages]; this covers the Flutter-side chrome the
/// runtime never sees. Each entry is a function so a host can interpolate its
/// own translation, and every one of them has an English default, so a host
/// that overrides nothing still gets a complete interface.
@immutable
class SeatLayerPickerStrings {
  /// Creates a string table; every field defaults to the English wording.
  const SeatLayerPickerStrings({
    this.close = SeatLayerStringTokens.close,
    this.chooseSeats = SeatLayerStringTokens.chooseSeats,
    this.overview = SeatLayerStringTokens.overview,
    this.allFloors = SeatLayerStringTokens.allFloors,
    this.levelsAndAreas = SeatLayerStringTokens.levelsAndAreas,
    this.levels = SeatLayerStringTokens.levels,
    this.areas = SeatLayerStringTokens.areas,
    this.previousSection = SeatLayerStringTokens.previousSection,
    this.nextSection = SeatLayerStringTokens.nextSection,
    this.backToVenue = SeatLayerStringTokens.backToVenue,
    this.cancel = SeatLayerStringTokens.cancel,
    this.select = SeatLayerStringTokens.select,
    this.addSeat = SeatLayerStringTokens.addSeat,
    this.removeSeat = SeatLayerStringTokens.removeSeat,
    this.added = SeatLayerStringTokens.added,
    this.sectionWord = SeatLayerStringTokens.sectionWord,
    this.rowWord = SeatLayerStringTokens.rowWord,
    this.seatWord = SeatLayerStringTokens.seatWord,
    this.placeWord = SeatLayerStringTokens.placeWord,
    this.guestsWord = SeatLayerStringTokens.guestsWord,
    this.tableWord = SeatLayerStringTokens.tableWord,
    this.viewFromHere = SeatLayerStringTokens.viewFromHere,
    this.sightline = _defaultSightline,
    this.passport = SeatLayerStringTokens.passport,
    this.venue3D = SeatLayerStringTokens.venue3D,
    this.seeItIn3D = SeatLayerStringTokens.seeItIn3D,
    this.viewFromThisSeat = SeatLayerStringTokens.viewFromThisSeat,
    this.openVenue360 = SeatLayerStringTokens.openVenue360,
    this.previousSeat = SeatLayerStringTokens.previousSeat,
    this.nextSeat = SeatLayerStringTokens.nextSeat,
    this.recentre = SeatLayerStringTokens.recentre,
    this.viewFromYourSeat = SeatLayerStringTokens.viewFromYourSeat,
    this.chooseTickets = SeatLayerStringTokens.chooseTickets,
    this.emptyTrayHint = SeatLayerStringTokens.emptyTrayHint,
    this.anyTicketType = SeatLayerStringTokens.anyTicketType,
    this.anyVenueZone = SeatLayerStringTokens.anyVenueZone,
    this.allPrices = SeatLayerStringTokens.allPrices,
    this.ticketPrices = SeatLayerStringTokens.ticketPrices,
    this.seatCategories = SeatLayerStringTokens.seatCategories,
    this.free = SeatLayerStringTokens.free,
    this.yourSeats = SeatLayerStringTokens.yourSeats,
    this.ticketType = SeatLayerStringTokens.ticketType,
    this.tierCompanionGuidance = SeatLayerStringTokens.tierCompanionGuidance,
    this.premiumSeat = SeatLayerStringTokens.premiumSeat,
    this.restrictedView = SeatLayerStringTokens.restrictedView,
    this.obstructedView = SeatLayerStringTokens.obstructedView,
    this.organizerNote = SeatLayerStringTokens.organizerNote,
    this.emptyWheelchairSpace = SeatLayerStringTokens.emptyWheelchairSpace,
    this.accessiblePhysicalSeat = SeatLayerStringTokens.accessiblePhysicalSeat,
    this.notAvailable = SeatLayerStringTokens.notAvailable,
    this.viewGroupTitle = SeatLayerStringTokens.viewGroupTitle,
    this.venueZone = SeatLayerStringTokens.venueZone,
    this.fewerTickets = SeatLayerStringTokens.fewerTickets,
    this.moreTickets = SeatLayerStringTokens.moreTickets,
    this.bestSeats = SeatLayerStringTokens.bestSeats,
    this.findSeatsTogether = SeatLayerStringTokens.findSeatsTogether,
    this.aboutBestSeats = SeatLayerStringTokens.aboutBestSeats,
    this.closestGroupChosenInstantly =
        SeatLayerStringTokens.closestGroupChosenInstantly,
    this.findingBestSeats = SeatLayerStringTokens.findingBestSeats,
    this.findSeats = SeatLayerStringTokens.findSeats,
    this.showLess = SeatLayerStringTokens.showLess,
    this.expandCart = SeatLayerStringTokens.expandCart,
    this.collapseCart = SeatLayerStringTokens.collapseCart,
    this.undo = SeatLayerStringTokens.undo,
    this.holdAndCheckout = SeatLayerStringTokens.holdAndCheckout,
    this.continueToCheckout = SeatLayerStringTokens.continueToCheckout,
    this.secureMore = SeatLayerStringTokens.secureMore,
    this.selectSeats = SeatLayerStringTokens.selectSeats,
    this.noSeatsSelected = SeatLayerStringTokens.noSeatsSelected,
    this.findBestSeatsCta = SeatLayerStringTokens.findBestSeatsCta,
    this.pickYourSeats = SeatLayerStringTokens.pickYourSeats,
    this.salesClosedPill = SeatLayerStringTokens.salesClosedPill,
    String? seatsSecuredOpeningCheckout,
    this.secureMoreAndCheckout = _defaultSecureMoreAndCheckout,
    this.peekSecured = _defaultPeekSecured,
    this.continueWord = SeatLayerStringTokens.continueWord,
    this.salesClosedCta = SeatLayerStringTokens.salesClosedCta,
    this.confirmOrCancelSeat = SeatLayerStringTokens.confirmOrCancelSeat,
    this.confirmYourTickets = SeatLayerStringTokens.confirmYourTickets,
    this.securingSeats = SeatLayerStringTokens.securingSeats,
    String? openingCheckout,
    this.adjustSelection = SeatLayerStringTokens.adjustSelection,
    this.chooseMore = _defaultChooseMore,
    this.removeTickets = _defaultRemoveTickets,
    this.poweredBy = SeatLayerStringTokens.poweredBy,
    this.testMode = SeatLayerStringTokens.testMode,
    this.testModeLong = SeatLayerStringTokens.testModeLong,
    this.testModeExplained = SeatLayerStringTokens.testModeExplained,
    this.accessibility = SeatLayerStringTokens.accessibility,
    this.displayOptions = SeatLayerStringTokens.displayOptions,
    this.companionSeatsNote = SeatLayerStringTokens.companionSeatsNote,
    this.accessFreeCount = _defaultAccessFreeCount,
    this.accessibleStep = _defaultAccessibleStep,
    this.accessibleSections = _defaultAccessibleSections,
    this.activeFilters = _defaultActiveFilters,
    this.accessibilityFiltersActive = _defaultAccessibilityFiltersActive,
    this.accessJumpFirstSection = SeatLayerStringTokens.accessJumpFirstSection,
    this.accessJumpNextSection = SeatLayerStringTokens.accessJumpNextSection,
    this.fitVenue = SeatLayerStringTokens.fitVenue,
    this.fitWholeVenue = SeatLayerStringTokens.fitWholeVenue,
    this.zoomIn = SeatLayerStringTokens.zoomIn,
    this.zoomOut = SeatLayerStringTokens.zoomOut,
    this.rotateVenue = SeatLayerStringTokens.rotateVenue,
    this.moveVenue = SeatLayerStringTokens.moveVenue,
    this.orbitMode = SeatLayerStringTokens.orbitMode,
    this.panMode = SeatLayerStringTokens.panMode,
    this.showSeatsFor = SeatLayerStringTokens.showSeatsFor,
    this.dismissError = SeatLayerStringTokens.dismissError,
    this.backToSeatMap = SeatLayerStringTokens.backToSeatMap,
    this.openInteractive3dVenue = SeatLayerStringTokens.openInteractive3dVenue,
    this.floorWord = SeatLayerStringTokens.floorWord,
    this.totalWord = SeatLayerStringTokens.totalWord,
    this.ticketWord = SeatLayerStringTokens.ticketWord,
    this.mapView = SeatLayerStringTokens.mapView,
    this.flat2dMap = SeatLayerStringTokens.flat2dMap,
    this.interactive3dVenueView = SeatLayerStringTokens.interactive3dVenueView,
    this.venueView = SeatLayerStringTokens.venueView,
    this.listView = SeatLayerStringTokens.listView,
    this.chooseFromList = SeatLayerStringTokens.chooseFromList,
    this.seatRemoved = SeatLayerStringTokens.seatRemoved,
    this.loading = SeatLayerStringTokens.loading,
    this.errorMessage = SeatLayerStringTokens.errorMessage,
    this.retry = SeatLayerStringTokens.retry,
    this.accessRefresh = SeatLayerStringTokens.accessRefresh,
    this.accessibilityTitle = SeatLayerStringTokens.accessibilityTitle,
    this.hideLimitedView = SeatLayerStringTokens.hideLimitedView,
    this.colorblindSafe = SeatLayerStringTokens.colorblindSafe,
    this.holdLapsedTitle = SeatLayerStringTokens.holdLapsedTitle,
    this.holdInCheckoutTitle = SeatLayerStringTokens.holdInCheckoutTitle,
    this.holdInCheckoutBody = SeatLayerStringTokens.holdInCheckoutBody,
    this.releaseAndChangeSeats = SeatLayerStringTokens.releaseAndChangeSeats,
    this.holdAlreadyHeldTitle = SeatLayerStringTokens.holdAlreadyHeldTitle,
    this.holdAlreadyHeldBody = SeatLayerStringTokens.holdAlreadyHeldBody,
    this.accessNeeds = defaultAccessNeeds,
    this.accessNeedWithCount = _defaultAccessNeedWithCount,
    this.holdLapsedBody = _defaultHoldLapsedBody,
    this.reselectSeats = _defaultReselectSeats,
    this.seatsNotRecovered = _defaultSeatsNotRecovered,
    this.ticketCount = _defaultTicketCount,
    this.seatsLeft = _defaultSeatsLeft,
    this.seatsLeftInSection = _defaultSeatsLeftInSection,
    this.onlyLeft = _defaultOnlyLeft,
    this.seatsFree = _defaultSeatsFree,
    this.fromPrice = _defaultFromPrice,
    this.continueWithTotal = _defaultContinueWithTotal,
    this.findBestSeats = _defaultFindBestSeats,
    this.moreCount = _defaultMoreCount,
    this.heldFor = _defaultHeldFor,
    this.seatIdentity = _defaultSeatIdentity,
    this.salesClosed = SeatLayerStringTokens.salesClosed,
    this.salesClosedCopy = SeatLayerStringTokens.salesClosedCopy,
    this.salesClosedToast = SeatLayerStringTokens.salesClosedToast,
    this.salesNotOpenPill = SeatLayerStringTokens.salesNotOpenPill,
    this.salesNotOpenCopy = SeatLayerStringTokens.salesNotOpenCopy,
    this.salesCloseTitle = SeatLayerStringTokens.salesCloseTitle,
    this.salesCloseVenue = SeatLayerStringTokens.salesCloseVenue,
    this.salesCloseSwitch = SeatLayerStringTokens.salesCloseSwitch,
    this.salesCloseTap = SeatLayerStringTokens.salesCloseTap,
    this.eventEndedTitle = SeatLayerStringTokens.eventEndedTitle,
    this.eventEndedToast = SeatLayerStringTokens.eventEndedToast,
    this.soldOutEyebrow = SeatLayerStringTokens.soldOutEyebrow,
    this.soldOutTitle = SeatLayerStringTokens.soldOutTitle,
    this.soldOutCopy = SeatLayerStringTokens.soldOutCopy,
    this.holdExpired = SeatLayerStringTokens.holdExpired,
    this.addTime = SeatLayerStringTokens.addTime,
    this.addMinutes = _defaultAddMinutes,
    this.addingEllipsis = SeatLayerStringTokens.addingEllipsis,
    this.moreTimeAdded = SeatLayerStringTokens.moreTimeAdded,
    this.couldNotAddMoreTime = SeatLayerStringTokens.couldNotAddMoreTime,
    this.seatsJustTaken = SeatLayerStringTokens.seatsJustTaken,
    this.ticketTypeSoldOut = SeatLayerStringTokens.ticketTypeSoldOut,
    this.seatsNoLongerAvailableTryAnother =
        SeatLayerStringTokens.seatsNoLongerAvailableTryAnother,
    this.companionPairRequired = SeatLayerStringTokens.companionPairRequired,
    this.ticketOptionNotApplicable =
        SeatLayerStringTokens.ticketOptionNotApplicable,
    this.maintenancePausedShortly =
        SeatLayerStringTokens.maintenancePausedShortly,
    this.guestsOnly = SeatLayerStringTokens.guestsOnly,
    this.guestChoiceClosed = SeatLayerStringTokens.guestChoiceClosed,
    this.maxOneTicketForOrder = SeatLayerStringTokens.maxOneTicketForOrder,
    this.tooManyAttempts = SeatLayerStringTokens.tooManyAttempts,
    this.seatHeldForRenewal = SeatLayerStringTokens.seatHeldForRenewal,
    this.seatUnavailable = SeatLayerStringTokens.seatUnavailable,
    this.eventUnavailable = SeatLayerStringTokens.eventUnavailable,
    this.savedSeatsNotRestored = SeatLayerStringTokens.savedSeatsNotRestored,
    this.labelNoLongerAvailable = _defaultLabelNoLongerAvailable,
    this.labelsNoLongerAvailable = _defaultLabelsNoLongerAvailable,
    this.couldNotFindSeatsTogether = _defaultCouldNotFindSeatsTogether,
    this.maxTicketsForOrder = _defaultMaxTicketsForOrder,
    this.couldNotRemoveLabel = _defaultCouldNotRemoveLabel,
    this.maintenancePaused = _defaultMaintenancePaused,
    this.allSetTitle = SeatLayerStringTokens.allSetTitle,
    this.confirmedAndOnWay = SeatLayerStringTokens.confirmedAndOnWay,
    this.backToMap = SeatLayerStringTokens.backToMap,
    this.back = SeatLayerStringTokens.back,
    this.mapDidNotLoad = SeatLayerStringTokens.mapDidNotLoad,
    this.checkConnection = SeatLayerStringTokens.checkConnection,
    this.offline = SeatLayerStringTokens.offline,
    this.backOnline = SeatLayerStringTokens.backOnline,
    this.stillHeld = SeatLayerStringTokens.stillHeld,
    this.updating = SeatLayerStringTokens.updating,
    this.takingLonger = SeatLayerStringTokens.takingLonger,
    this.loadingTakingLonger = SeatLayerStringTokens.loadingTakingLonger,
    this.couldNotReachCheckout = SeatLayerStringTokens.couldNotReachCheckout,
    this.accessPausedTitle = SeatLayerStringTokens.accessPausedTitle,
    this.accessPausedCopy = SeatLayerStringTokens.accessPausedCopy,
    this.accessRevokedTitle = SeatLayerStringTokens.accessRevokedTitle,
    this.accessRevokedCopy = SeatLayerStringTokens.accessRevokedCopy,
    this.accessExpiredTitle = SeatLayerStringTokens.accessExpiredTitle,
    this.accessExpiredCopy = SeatLayerStringTokens.accessExpiredCopy,
    this.accessUnverifiedTitle = SeatLayerStringTokens.accessUnverifiedTitle,
    this.accessUnverifiedCopy = SeatLayerStringTokens.accessUnverifiedCopy,
    this.reloadSeatMap = SeatLayerStringTokens.reloadSeatMap,
    this.noSelectableSeats = SeatLayerStringTokens.noSelectableSeats,
    this.numberOfGuests = SeatLayerStringTokens.numberOfGuests,
    this.chooseGuestsCopy = SeatLayerStringTokens.chooseGuestsCopy,
    this.fewerGuests = SeatLayerStringTokens.fewerGuests,
    this.moreGuests = SeatLayerStringTokens.moreGuests,
    this.selectTable = SeatLayerStringTokens.selectTable,
    this.updateTable = SeatLayerStringTokens.updateTable,
    this.removeWord = SeatLayerStringTokens.removeWord,
    this.generalAdmission = SeatLayerStringTokens.generalAdmission,
    this.addTickets = SeatLayerStringTokens.addTickets,
    this.holdLapsedStillFree = _defaultHoldLapsedStillFree,
    this.holdLapsedSomeTaken = _defaultHoldLapsedSomeTaken,
    this.holdLapsedAllTaken = _defaultHoldLapsedAllTaken,
    this.seatsHeldForNeedMoreTime = _defaultSeatsHeldForNeedMoreTime,
    this.seatJustTakenByAnother = _defaultSeatJustTakenByAnother,
    this.chooseMinMaxGuests = _defaultChooseMinMaxGuests,
    this.placesAvailable = _defaultPlacesAvailable,
    this.venueMap = _defaultVenueMap,
    this.venueMapHint = SeatLayerStringTokens.venueMapHint,
    this.holdMinutesLeft = _defaultHoldMinutesLeft,
    this.holdSecondsLeft = _defaultHoldSecondsLeft,
    this.rowSeat = _defaultRowSeat,
    this.rowSeats = _defaultRowSeats,
    this.placeSeat = _defaultPlaceSeat,
    this.placeSeats = _defaultPlaceSeats,
    this.seatAlone = _defaultSeatAlone,
    this.seatsAlone = _defaultSeatsAlone,
    this.seatRange = _defaultSeatRange,
    this.listPair = _defaultListPair,
    this.listMiddle = _defaultListMiddle,
    this.listLast = _defaultListLast,
    this.seatsTogether = SeatLayerStringTokens.seatsTogether,
    this.moreSeats = SeatLayerStringTokens.moreSeats,
    this.fewerSeats = SeatLayerStringTokens.fewerSeats,
    this.priceEach = _defaultPriceEach,
    this.addSeats = _defaultAddSeats,
    this.removeSeats = _defaultRemoveSeats,
    this.resale = SeatLayerStringTokens.resale,
    this.resaleHolder = SeatLayerStringTokens.resaleHolder,
    this.soldTogether = _defaultSoldTogether,
    this.lookAround = SeatLayerStringTokens.lookAround,
    this.aisleSeat = SeatLayerStringTokens.aisleSeat,
    this.entrance = SeatLayerStringTokens.entrance,
    this.howManyTickets = SeatLayerStringTokens.howManyTickets,
    this.bookWholeArea = SeatLayerStringTokens.bookWholeArea,
    this.bookWord = SeatLayerStringTokens.bookWord,
    this.addTable = SeatLayerStringTokens.addTable,
    this.wholeTable = SeatLayerStringTokens.wholeTable,
    this.removeTable = SeatLayerStringTokens.removeTable,
    this.changeWord = SeatLayerStringTokens.changeWord,
    this.guestCount = _defaultGuestCount,
    this.salesCloseHeld = _defaultSalesCloseHeld,
    this.addTicketsFor = _defaultAddTicketsFor,
    this.perGuestPrice = _defaultPerGuestPrice,
    this.addTableFor = _defaultAddTableFor,
    this.atThisTable = _defaultAtThisTable,
    this.wholeTableNote = _defaultWholeTableNote,
    this.keepGuests = _defaultKeepGuests,
    this.changeGuests = _defaultChangeGuests,
    this.boothTypes = defaultBoothTypes,
  })  : seatsSecuredOpeningCheckout = seatsSecuredOpeningCheckout ??
            SeatLayerStringTokens.seatsSecuredOpeningCheckout,
        openingCheckout =
            openingCheckout ?? SeatLayerStringTokens.openingCheckout,
        // Wording a host gave for the hand-off before the second sentence
        // existed still wins, unless it gave that sentence too.
        _handoffKeepsOpeningCheckout =
            openingCheckout != null && seatsSecuredOpeningCheckout == null;

  /// The defaults for [locale], falling back to English.
  ///
  /// The wording comes from the SeatLayer runtime's own dictionaries, so the
  /// drawn map and the native chrome around it say the same things in the same
  /// words. Forty-three locales are translated; anything else, and any single
  /// string the runtime has no equivalent for, keeps the English default.
  ///
  /// This is a starting point, never a ceiling: the result is an ordinary
  /// [SeatLayerPickerStrings], so a host overrides any entry the usual way.
  ///
  /// ```dart
  /// options: SeatLayerPickerOptions(
  ///   strings: SeatLayerPickerStrings.forLocale(Localizations.localeOf(context)),
  /// )
  /// ```
  static SeatLayerPickerStrings forLocale(Locale locale) {
    for (final tag in localeNames(locale)) {
      final match = seatLayerPickerStringsByLocale[tag];
      if (match != null) return match;
    }
    return const SeatLayerPickerStrings();
  }

  /// The dictionary names [locale] could be, most specific first.
  @internal
  static Iterable<String> localeNames(Locale locale) sync* {
    final language = locale.languageCode;
    final script = locale.scriptCode;
    if (script != null) yield '$language-$script';
    final country = locale.countryCode;
    if (country != null) yield '$language-$country';
    // Chinese is the one language the runtime splits by script rather than by
    // region, and a bare `zh` is Simplified far more often than not.
    if (script == null && language == 'zh') {
      yield country == 'TW' || country == 'HK' || country == 'MO'
          ? 'zh-Hant'
          : 'zh-Hans';
    }
    yield language;
    // Norwegian Bokmål devices report `nb`; the runtime's Norwegian
    // dictionary is Bokmål, filed under the macrolanguage `no`.
    if (language == 'nb') yield 'no';
  }

  /// Tooltip on the header's dismiss control.
  final String close;

  /// Header fallback when the event has no name yet.
  final String chooseSeats;

  /// Dock-bar action returning the map to the venue overview.
  final String overview;

  /// Floor-strip chip that puts every floor of the venue on screen at once.
  ///
  /// The one string here the SeatLayer runtime has no dictionary entry for, so
  /// it keeps its English wording in every locale until one exists. A host
  /// that ships a multi-floor venue outside English should override it.
  final String allFloors;

  /// The level button over the 3D view, where the venue has both levels and
  /// zones to go to.
  final String levelsAndAreas;

  /// The level button where the 3D view has levels only, and the title of the
  /// levels in its list.
  final String levels;

  /// The level button where the 3D view has zones only, and the title of the
  /// zones in its list.
  final String areas;

  /// Tooltip on the dock bar's previous-section step.
  final String previousSection;

  /// Tooltip on the dock bar's next-section step.
  final String nextSection;

  /// 3D chrome action returning to the seat map.
  final String backToVenue;

  /// Confirm-card dismissal.
  final String cancel;

  /// Confirm-card acceptance, for hosts that still render their own card.
  ///
  /// The SDK's card says [addSeat]: it names the thing the press does, where
  /// "Select" named the state the seat was already in when the card opened.
  final String select;

  /// Confirm-card acceptance: "Add seat".
  final String addSeat;

  /// What [addSeat] becomes when the card is asking the opposite question.
  ///
  /// A second tap on a seat already in the cart raises the SAME card over it,
  /// with this word where the acceptance was. It is the runtime's own
  /// `picker.removeSeat`, so the two pickers say it the same way in every
  /// locale the runtime translates.
  final String removeSeat;

  /// What [addSeat] becomes for the moment after it is pressed.
  final String added;

  /// Eyebrow over the confirm card's section cell.
  ///
  /// The SeatLayer runtime has no dictionary entry for the four bare place
  /// words below, so they keep their English wording in every locale until one
  /// exists. A host shipping outside English should override them.
  final String sectionWord;

  /// Eyebrow over the confirm card's row cell, where the chart authored none.
  final String rowWord;

  /// Eyebrow over the confirm card's seat cell.
  final String seatWord;

  /// Eyebrow over the seat cell of a booth, whose seats are places.
  final String placeWord;

  /// "Guests" — the seat card's word over a table's party size.
  final String guestsWord;

  /// "Table" — the seat card's word over a table's name.
  final String tableWord;

  /// Confirm-card pill opening the seat-view photo.
  final String viewFromHere;

  /// "≈ 7 m to stage" — how far the seat is from the stage, on the photo
  /// strip. The figure arrives already rounded from the runtime.
  final String Function(String metres) sightline;

  /// The word on the 3D card's confidence teaser, naming what pressing it
  /// opens. The web hard-codes this one; there is no runtime dictionary key
  /// for it, so it is an English default here until the runtime adds one.
  final String passport;

  /// Short 3D label, on surfaces with no room for a sentence.
  final String venue3D;

  /// Confirm-card action opening the venue 3D scene.
  final String seeItIn3D;

  /// Confirm-card action inside the 3D scene, where the venue is already up
  /// and the only place left to look from is the seat itself.
  final String viewFromThisSeat;

  /// 3D chrome action opening the full venue panorama.
  final String openVenue360;

  /// What a companion ticket requires, where the tier does not say itself.
  final String tierCompanionGuidance;

  /// Confirm-card badge on a seat the organizer has marked as premium.
  final String premiumSeat;

  /// Confirm-card notice title for a seat sold with a restricted view.
  final String restrictedView;

  /// Seat-note row title for a seat with something in the way.
  ///
  /// Its own row, beside [restrictedView] rather than instead of it: a seat
  /// behind both a rail and a pillar used to report only the rail.
  final String obstructedView;

  /// Seat-note row title for the organizer's own sentence about a seat.
  ///
  /// Only drawn where the sentence belongs to no other row. Where the seat
  /// also carries a view restriction or a premium mark, the sentence sits
  /// under THAT row, because that is what the organizer is explaining.
  final String organizerNote;

  /// Seat-note row title for a wheelchair space with no fixed chair in it.
  final String emptyWheelchairSpace;

  /// Seat-note row title for an accessible place that does have a chair.
  final String accessiblePhysicalSeat;

  /// One word for a seat nobody can take tonight.
  ///
  /// The legend says it about the grey the map paints, and the seat card says
  /// it about a seat that is already gone. It used to be "None left" in one
  /// place and something else again in the other; one unavailability deserves
  /// one word.
  ///
  /// The accessibility sheet no longer uses it: a provision the venue has and
  /// has sold out of reads `0` in the same count column every other row
  /// carries a figure in, and the dimmed switch beside it is what says it
  /// cannot be had. The row itself still stays, because "this venue has no
  /// wheelchair spaces" and "its wheelchair spaces are taken" are different
  /// facts.
  final String notAvailable;

  /// Heading over the two switches that change how the map is drawn.
  final String viewGroupTitle;

  /// Tooltip on the 3D chrome's previous-seat step.
  final String previousSeat;

  /// Tooltip on the 3D chrome's next-seat step.
  final String nextSeat;

  /// Tooltip on the 3D chrome's recentre control.
  final String recentre;

  /// Trailing clause of the 3D caption chip.
  final String viewFromYourSeat;

  /// Peek label while the cart is empty and no price is known.
  final String chooseTickets;

  /// Screen-reader hint describing how to fill an empty cart.
  final String emptyTrayHint;

  /// Best-seats category selector placeholder.
  final String anyTicketType;

  /// Best-seats zone selector placeholder.
  final String anyVenueZone;

  /// The price legend's way out of a category filter.
  ///
  /// Drawn as the rail's first chip while a filter is on, and gone again once
  /// it is off, because a phone-width rail has no room for a chip that says
  /// what is already true.
  final String allPrices;

  /// The wide panel's heading over the price list.
  ///
  /// Drawn as given, never upper-cased in code.
  final String ticketPrices;

  /// The same heading where every ticket is free: the list then names the
  /// categories and prints no price.
  final String seatCategories;

  /// What an amount of 0 reads, unless the app formats amounts itself.
  final String free;

  /// The wide panel's heading over the buyer's seats and the best-seats card.
  ///
  /// Drawn as given, never upper-cased in code.
  final String yourSeats;

  /// Best-seats category selector name.
  final String ticketType;

  /// Best-seats zone selector name.
  final String venueZone;

  /// Tooltip on the quantity stepper's decrement.
  final String fewerTickets;

  /// Tooltip on the quantity stepper's increment.
  final String moreTickets;

  /// Name of the best-seats feature.
  final String bestSeats;

  /// The best-seats card's own title, on one line.
  ///
  /// SHORT on purpose. "Find the closest seats together" is a sentence, and in
  /// a 300-point column it wrapped onto a second line above a card whose whole
  /// point is that it is compact. The card's button still says what pressing
  /// it will do, and it counts the tickets while it is at it.
  final String findSeatsTogether;

  /// The best-seats card's ⓘ, as a screen reader names it.
  final String aboutBestSeats;

  /// The one line behind that ⓘ.
  final String closestGroupChosenInstantly;

  /// What the best-seats action says while it is searching.
  final String findingBestSeats;

  /// The collapsed cart's shortcut into the best-seats form.
  ///
  /// Two words, because it sits on a pill beside the cheapest price on a
  /// phone-width bar.
  final String findSeats;

  /// Collapses an expanded dense ticket list.
  final String showLess;

  /// The collapsed cart sheet's chevron, which opens it.
  final String expandCart;

  /// The same chevron once the sheet is open.
  final String collapseCart;

  /// Action reversing a ticket removal.
  final String undo;

  /// Cart-sheet footer call to action.
  final String holdAndCheckout;

  /// The same call to action once a hold already exists and nothing is
  /// pending: the seats are secured, so the button offers the till rather
  /// than offering to secure them again.
  final String continueToCheckout;

  /// The collapsed pill's wording while a hold exists and more seats are
  /// still waiting to join it.
  ///
  /// Two words, because it shares a 44 pt pill with the total.
  final String secureMore;

  /// The footer call to action with an empty cart: the one thing left to do.
  final String selectSeats;

  /// The foot's total line while the cart is empty.
  final String noSeatsSelected;

  /// The phone foot's primary button while the cart is empty: the door into
  /// the best-seats form.
  ///
  /// Not [findBestSeats], which counts the tickets it is about to find — this
  /// one opens the form that asks how many.
  final String findBestSeatsCta;

  /// The empty peek line where the chart has no price to quote.
  final String pickYourSeats;

  /// The collapsed peek line on an event that has stopped selling.
  ///
  /// A sentence rather than the footer's two words, because the peek line is
  /// prose where the footer is a button.
  final String salesClosedPill;

  /// The book button's second busy state: the hold has succeeded and the
  /// host's checkout is opening.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  ///
  /// A strings object built with [openingCheckout] and without this one draws
  /// [openingCheckout] in that state instead, so wording set for the hand-off
  /// before this sentence existed keeps showing.
  final String seatsSecuredOpeningCheckout;

  /// The wide layout's call to action, beside a total it does not repeat.
  final String continueWord;

  /// The call to action on an event that is no longer selling.
  ///
  /// One of the six sentences the checkout call to action wears INSTEAD of its
  /// own label whenever it cannot be pressed. A grey button that says
  /// "Hold seats & checkout" states only that nothing will happen; these say
  /// why, so the buyer knows what to do about it.
  final String salesClosedCta;

  /// The call to action while a seat's confirm card is still unanswered.
  ///
  /// The seat is already in the runtime's selection, so the button would
  /// otherwise look live behind a card that is still asking about it.
  final String confirmOrCancelSeat;

  /// The same sentence for a table or general-admission quantity prompt, where
  /// the buyer is answering for tickets rather than for one named seat.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String confirmYourTickets;

  /// The call to action while the runtime is creating the hold.
  final String securingSeats;

  /// The call to action while the host is opening its checkout.
  ///
  /// The hold exists and has been handed over; the button stays down until the
  /// host's screen is up, because a second press would buy nothing and read as
  /// a failure.
  final String openingCheckout;

  final bool _handoffKeepsOpeningCheckout;

  /// The call to action on a selection the event's own rules reject, where
  /// nothing more specific can be said than that it has to change.
  ///
  /// "Adjust seat selection", in the runtime dictionary's own wording.
  final String adjustSelection;

  /// Not drawn. Kept because a host may still be passing it.
  final String poweredBy;

  /// Badge shown on a test event.
  final String testMode;

  /// The same badge where there is room to say what test mode means.
  ///
  /// The SeatLayer runtime has no dictionary entry for the long form, so it
  /// keeps its English wording in every locale until one exists.
  final String testModeLong;

  /// No longer drawn. Still accepted, so a set of your own strings compiles.
  final String testModeExplained;

  /// Tooltip on the accessibility map control.
  final String accessibility;

  /// The same control's name on a chart that authors no access provisions at
  /// all, where the only thing behind it is how the map is drawn.
  final String displayOptions;

  /// The note under a wheelchair row on a chart that also authors companion
  /// places, so a buyer knows the seat beside them is still theirs to take.
  final String companionSeatsNote;

  /// "12 free" — how many seats with this provision are still available.
  final String Function(int count) accessFreeCount;

  /// "2 of 6" — where the accessible-section tour has got to.
  ///
  /// Native-only. The web menu's popover sits over the map and steps the
  /// camera with the menu still open, so it never has to say which stop it is
  /// on; a phone closes the sheet to reveal the map and does, which is why
  /// this sentence exists here and in no runtime dictionary.
  final String Function(int index, int total) accessibleStep;

  /// "6 sections" — how many sections hold a matching free space, said before
  /// the buyer has taken the first step of the tour.
  ///
  /// Native-only, for the same reason as [accessibleStep].
  final String Function(int count) accessibleSections;

  /// "2 filters" — the label of the wide accessibility control while any
  /// filter is on.
  ///
  /// Counted: every locale draws its own plural form; a host can override it.
  final String Function(int count) activeFilters;

  /// "2 accessibility filters active" — the tooltip and accessible name of
  /// the round accessibility control while any filter is on.
  ///
  /// Counted: every locale draws its own plural form; a host can override it.
  final String Function(int count) accessibilityFiltersActive;

  /// The accessible name of the sheet's count chip, which starts the tour.
  ///
  /// Native-only, for the same reason as [accessibleStep].
  final String accessJumpFirstSection;

  /// The accessible name of the map's stepper pill, which continues the tour.
  ///
  /// Native-only, for the same reason as [accessibleStep].
  final String accessJumpNextSection;

  /// Tooltip on the fit-to-screen map control.
  final String fitVenue;

  /// Name of the phone's third map disc, which puts the whole venue on screen
  /// from wherever the buyer is.
  ///
  /// Deliberately not [fitVenue]: that one is the wide rail's fit-to-screen,
  /// and this one leaves a framed section as well as fitting, so the two read
  /// differently in the sentence a screen reader speaks.
  final String fitWholeVenue;

  /// Tooltip on the zoom-in map control, which a phone only draws when the
  /// host asks for the pair back: pinch is the gesture.
  final String zoomIn;

  /// Tooltip on the zoom-out map control, which a phone draws once the map is
  /// deep enough to have somewhere to come back from.
  final String zoomOut;

  /// Tooltip on the 3D navigation-mode control while one finger rotates the
  /// venue, which is what the control would change it to.
  final String rotateVenue;

  /// The same control's tooltip while one finger moves the venue instead.
  final String moveVenue;

  /// The rotate half of the 3D scene's labelled Rotate / Move pair.
  final String orbitMode;

  /// The move half of the 3D scene's labelled Rotate / Move pair.
  final String panMode;

  /// The heading over the access provisions in the accessibility sheet,
  /// drawn in capitals like every group heading.
  final String showSeatsFor;

  /// The accessible name of the close control on an error banner.
  final String dismissError;

  /// The Map/3D disc's name while the 3D scene is up.
  ///
  /// Taken from the runtime dictionary where it carries this sentence; a
  /// locale whose dictionary does not yet draws the English default.
  final String backToSeatMap;

  /// The Map/3D disc's name while the flat map is up.
  final String openInteractive3dVenue;

  /// The floor picker's hint before a floor is chosen.
  final String floorWord;

  /// The word over the amount in the compact total.
  final String totalWord;

  /// The wide seat card's price band where the seat names no category.
  final String ticketWord;

  /// Label of the map half of the Map/3D control.
  final String mapView;

  /// Tooltip on the map half of the Map/3D control.
  final String flat2dMap;

  /// Tooltip on the 3D half of the Map/3D control.
  final String interactive3dVenueView;

  /// What the Map/3D control as a whole is called to a screen reader.
  final String venueView;

  /// The half of the view switch that shows the sections, rows and seats as a
  /// list.
  final String listView;

  /// What that half is called to a screen reader.
  final String chooseFromList;

  /// Message announced after a ticket is removed.
  final String seatRemoved;

  /// Shown while the seat map is still loading.
  final String loading;

  /// Shown when the seat map could not be loaded.
  final String errorMessage;

  /// The action that tries a failed load again.
  final String retry;

  /// "Refresh" — re-bootstrap the buyer session in place.
  ///
  /// Its own word, not [retry]: that one is the paused screen's "Try again",
  /// and one string cannot carry two verbs.
  final String accessRefresh;

  /// Title of the accessibility and view sheet.
  final String accessibilityTitle;

  /// The sheet's switch hiding seats with a limited view.
  final String hideLimitedView;

  /// The sheet's switch for a colourblind-safe palette.
  final String colorblindSafe;

  /// Told to the buyer once, when their hold has lapsed server-side.
  ///
  /// Stated as a fact rather than an apology or a warning: the seats are gone,
  /// and the next line says what can be done about it.
  final String holdLapsedTitle;

  /// The buyer came back from checkout and tried to change their seats.
  ///
  /// The hold belongs to the host from the moment it is handed off, and the
  /// runtime refuses to grow or shrink it from the picker
  /// (`hold_owned_by_host`, `hold_selection_mismatch`). Said as a state with
  /// a way out, never as the runtime's own words.
  final String holdInCheckoutTitle;

  /// What finishing means and what releasing costs, in one line.
  final String holdInCheckoutBody;

  /// The way out: give the held seats back and pick again.
  final String releaseAndChangeSeats;

  /// A hold the picker itself owns is already open (`hold_already_active`).
  final String holdAlreadyHeldTitle;

  /// Where to go from there.
  final String holdAlreadyHeldBody;

  /// Names for the access needs the runtime can filter by, by wire key.
  ///
  /// A key the runtime reports and this map does not name is drawn under its
  /// own wire key rather than hidden, so a need added on the runtime side is
  /// still reachable before this table catches up.
  final Map<String, String> accessNeeds;

  /// The English name of every access need the runtime filters by.
  static const Map<String, String> defaultAccessNeeds = <String, String>{
    'wheelchair': SeatLayerStringTokens.accessWheelchair,
    'companion': SeatLayerStringTokens.accessCompanion,
    'semi-ambulatory': SeatLayerStringTokens.accessSemiAmbulatory,
    'designated-aisle': SeatLayerStringTokens.accessDesignatedAisle,
    'step-free': SeatLayerStringTokens.accessStepFree,
    'hearing': SeatLayerStringTokens.accessHearing,
    'cart': SeatLayerStringTokens.accessCart,
    'sign-language': SeatLayerStringTokens.accessSignLanguage,
    'low-vision': SeatLayerStringTokens.accessLowVision,
    'sensory-friendly': SeatLayerStringTokens.accessSensoryFriendly,
    'plus-size': SeatLayerStringTokens.accessPlusSize,
    'lift-armrest': SeatLayerStringTokens.accessLiftArmrest,
  };

  /// "Wheelchair · 12" — one access need and how many free seats offer it.
  ///
  /// Only used when the runtime reports counts; a need with none free is drawn
  /// under its bare name and disabled instead, because "Wheelchair · 0" reads
  /// as a filter worth trying.
  final String Function(String need, int count) accessNeedWithCount;

  /// "They were held for 15 minutes." — the window that has just closed.
  final String Function(int minutes) holdLapsedBody;

  /// The action that takes the lapsed seats back, where they are still free.
  ///
  /// "Select it again" / "Select them again", counted on the seats the action
  /// would RE-TAKE rather than on the seats that lapsed. Those differ: three
  /// seats lapse, one is still free, and the button offers back exactly one.
  final String Function(int count) reselectSeats;

  /// "2 could not be recovered", after a partial re-selection.
  final String Function(int count) seatsNotRecovered;

  /// "1 ticket" / "6 tickets".
  final String Function(int count) ticketCount;

  /// "Choose 2 more" — a selection the event's rules will accept once that
  /// many further places are picked.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String Function(int count) chooseMore;

  /// "Remove 1 ticket" / "Remove 3 tickets" — counted on the tickets the
  /// buyer has to give up, not on the ones they may keep.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String Function(int count) removeTickets;

  /// "74 left" — a section with some seats already sold.
  final String Function(int count) seatsLeft;

  /// "99 seats left" — the same count with the word it is counting, which is
  /// what the dock says while it has the width for it.
  final String Function(int count) seatsLeftInSection;

  /// "8 seats left" — the same count, once it is small enough to be a reason
  /// to decide now rather than a fact about the section.
  ///
  /// Counted, in the same words as [seatsLeftInSection]: the count says what
  /// it counts in every locale.
  final String Function(int count) onlyLeft;

  /// "74 seats" — a section with nothing sold yet, and the seats of one row in
  /// the cart.
  final String Function(int count) seatsFree;

  /// "From $45".
  final String Function(String money) fromPrice;

  /// "Continue · $320".
  final String Function(String money) continueWithTotal;

  /// "Find 2 best seats".
  final String Function(int count) findBestSeats;

  /// "+6 more".
  final String Function(int count) moreCount;

  /// "Secure 2 more & checkout" — a hold that is about to grow.
  final String Function(int count) secureMoreAndCheckout;

  /// "\u2713 3 secured \u00b7 \u20ac285. You won\u2019t be charged yet".
  ///
  /// The collapsed line for the moment between the hold landing and the host's
  /// checkout appearing. It says the money is safe before the buyer has to
  /// trust a screen they have not seen yet.
  final String Function(int count, String total) peekSecured;

  /// "14:59", read out as a remaining hold time.
  final String Function(String clock) heldFor;

  /// "Stalls D · Row D · Seat 1", assembled from the parts that exist.
  final String Function(List<String> parts) seatIdentity;

  /// "Sales are closed" — the neutral header pill, and the tray statement's
  /// first line, once the event stops selling.
  ///
  /// Never accent-coloured anywhere it appears: this is a fact about the
  /// event, not a warning about the buyer's own booking.
  final String salesClosed;

  /// "Ticket sales for this event have ended." — the sentence under it.
  final String salesClosedCopy;

  /// "Sales are closed for this event." — the answer to a tap that would have
  /// changed the cart.
  final String salesClosedToast;

  /// "Sales haven't opened yet": an event whose sale is still to come.
  final String salesNotOpenPill;

  /// "Tickets for this event aren't on sale yet.": the sentence under it.
  final String salesNotOpenCopy;

  /// "Online sales have closed": an event that is still to come but no longer
  /// sold online.
  final String salesCloseTitle;

  /// "You can still buy tickets at the venue box office.": the sentence under
  /// it, where the box office sells on.
  final String salesCloseVenue;

  /// "Online sales just closed. The seat map is now view-only.": said once,
  /// when it happens while the picker is open.
  final String salesCloseSwitch;

  /// "Seats can’t be picked: online sales have closed": a press on the map is
  /// given back.
  final String salesCloseTap;

  /// "This event has ended": over the event's own date.
  final String eventEndedTitle;

  /// "This event has ended.": said once, when it happens while the picker is
  /// open.
  final String eventEndedToast;

  /// "This event" — the sold-out overlay's eyebrow, when the chart names no
  /// brand or event of its own.
  final String soldOutEyebrow;

  /// "Sold out" — every seated category is at zero and the chart has no
  /// standing areas to fall back on.
  final String soldOutTitle;

  /// "No reserved seats are currently available for this event."
  ///
  /// Informational: the picker offers no waitlist, so the sentence does not
  /// promise one.
  final String soldOutCopy;

  /// "Your hold expired and the seats were released. Pick again."
  ///
  /// The plain telling, used when a refresh cannot explain the lapse in more
  /// detail; [holdLapsedStillFree] and its siblings replace it when it can.
  final String holdExpired;

  /// "Add time" — the button on the "Need more time?" prompt.
  ///
  /// Superseded by [addMinutes] on the prompt itself, which names the amount.
  /// Kept because a host may still be passing it.
  final String addTime;

  /// "+5 min" — what one tap of the extend control adds, named on the button.
  final String Function(int minutes) addMinutes;

  /// "Adding…" — the same button while the extension is in flight.
  final String addingEllipsis;

  /// "More time added. Your seats are still held."
  final String moreTimeAdded;

  /// "Couldn’t add more time. Please head to checkout now."
  final String couldNotAddMoreTime;

  /// "One or more seats were just taken. Please pick again." — a conflict the
  /// runtime could not attribute to one named seat.
  final String seatsJustTaken;

  /// "A-12 is no longer available. Choose another seat." — a refused hold that
  /// names one seat.
  final String Function(String label) labelNoLongerAvailable;

  /// "A-12, A-13 are no longer available. Choose another group."
  final String Function(String labels) labelsNoLongerAvailable;

  /// "We couldn’t find 4 seats together. Try fewer seats or another ticket
  /// type."
  final String Function(int count) couldNotFindSeatsTogether;

  /// "That ticket type is sold out. Try another ticket type." — Best Available.
  final String ticketTypeSoldOut;

  /// "Those seats are no longer available. Try another quantity or ticket
  /// type." — Best Available, any other refusal.
  final String seatsNoLongerAvailableTryAnother;

  /// "Select the adjacent wheelchair place with each companion ticket."
  final String companionPairRequired;

  /// "That ticket choice is not available for the selected seat."
  final String ticketOptionNotApplicable;

  /// "Couldn’t remove A-12. Your hold is unchanged."
  final String Function(String label) couldNotRemoveLabel;

  /// "Booking is paused for maintenance. Please try again in about 5 minutes."
  final String Function(int minutes) maintenancePaused;

  /// The same pause when the server does not say how long.
  final String maintenancePausedShortly;

  /// "This event is for invited guests."
  final String guestsOnly;

  /// "Seat choice isn’t open right now."
  final String guestChoiceClosed;

  /// "You can select up to 4 tickets for this order."
  final String Function(int count) maxTicketsForOrder;

  /// The same for one ticket.
  final String maxOneTicketForOrder;

  /// "Too many attempts. Wait a moment and try again."
  final String tooManyAttempts;

  /// "One of these seats is kept for a season ticket holder who can still renew
  /// it. Choose another seat."
  final String seatHeldForRenewal;

  /// "This seat isn’t available." — a seat that is not sold here.
  final String seatUnavailable;

  /// "Tickets can’t be booked here right now."
  final String eventUnavailable;

  /// "Your earlier seats could not be restored. Please choose again."
  final String savedSeatsNotRestored;

  /// "You’re all set" — the booked overlay's title.
  final String allSetTitle;

  /// "confirmed. A confirmation is on its way." — the rest of the sentence
  /// that begins with the ticket count.
  final String confirmedAndOnWay;

  /// "Back to map" — the way out of the booked overlay.
  final String backToMap;

  /// The way back from a look in 3D to the list it began on.
  final String back;

  /// "The seat map didn’t load" — the failure card's title.
  final String mapDidNotLoad;

  /// "Check your connection and try again." — the line under it.
  final String checkConnection;

  /// "You’re offline" — the connection status while the device has no network.
  final String offline;

  /// "Back online" — the connection status for a moment after an outage.
  final String backOnline;

  /// "Your seats are still held." — the status's second line while a hold the server confirmed has time left.
  final String stillHeld;

  /// "Updating…" — the connection status while the line comes back.
  final String updating;

  /// "This is taking longer than usual. Please wait…" — by the button, from ten seconds into a press without an answer.
  final String takingLonger;

  /// "The seat map is taking longer to load. Please wait…" — the status from eight seconds into a slow opening.
  final String loadingTakingLonger;

  /// "Couldn’t reach checkout." — by the button when the server failed a press.
  final String couldNotReachCheckout;

  /// "These seats are on hold right now" — access paused by the organizer.
  final String accessPausedTitle;

  /// The sentence under [accessPausedTitle].
  final String accessPausedCopy;

  /// "This access link is no longer active" — access revoked.
  final String accessRevokedTitle;

  /// The sentence under [accessRevokedTitle].
  final String accessRevokedCopy;

  /// "Your seat session has expired" — the buyer's token is gone or the
  /// provider could not answer for it.
  final String accessExpiredTitle;

  /// The sentence under [accessExpiredTitle].
  final String accessExpiredCopy;

  /// "We couldn’t verify your access" — every other access failure.
  final String accessUnverifiedTitle;

  /// The sentence under [accessUnverifiedTitle].
  final String accessUnverifiedCopy;

  /// "Reload seat map" — the access panel's action where reloading is what
  /// would actually help.
  final String reloadSeatMap;

  /// "No selectable seats are currently available." — the empty view.
  final String noSelectableSeats;

  /// "Number of guests" — the table dialog's quantity label.
  final String numberOfGuests;

  /// The table dialog's explanation of what a party booking means.
  final String chooseGuestsCopy;

  /// Tooltip on the guest stepper's decrement.
  final String fewerGuests;

  /// Tooltip on the guest stepper's increment.
  final String moreGuests;

  /// "Select table" — taking a table that is not in the cart yet.
  final String selectTable;

  /// "Update table" — changing the party size of one already in it.
  final String updateTable;

  /// "Remove" — giving the table back.
  final String removeWord;

  /// "General admission" — a standing area the chart did not name.
  final String generalAdmission;

  /// "Add tickets" — confirming a standing quantity.
  final String addTickets;

  /// "Your hold ended while you were away. Those seats are still free."
  ///
  /// Counted on the seats the buyer can still take back, which is what the
  /// following action offers them.
  final String Function(int count) holdLapsedStillFree;

  /// "…and 2 of those seats have been taken. The rest are still free."
  ///
  /// Counted on the seats that are GONE — the number the sentence names is
  /// the loss, not the remainder.
  final String Function(int count) holdLapsedSomeTaken;

  /// "Your hold ended while you were away, and those seats have been taken."
  final String Function(int count) holdLapsedAllTaken;

  /// "Your seats are held for 0:48. Need more time?"
  final String Function(String time) seatsHeldForNeedMoreTime;

  /// "Seat D-14 was just taken by another buyer."
  final String Function(String label) seatJustTakenByAnother;

  /// "Choose between 2 and 8 guests."
  final String Function(int min, int max) chooseMinMaxGuests;

  /// "120 places currently available".
  final String Function(int count) placesAvailable;

  /// "Royal Albert Hall seat map" — what a screen reader calls the drawn map.
  ///
  /// The map is one node to assistive technology: the runtime draws its seats
  /// on a canvas inside a web view and cannot yet expose one node per
  /// seat. Naming it after
  /// the venue at least says what the unexplorable region *is*.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String Function(String venue) venueMap;

  /// The hint that goes with [venueMap]: where the controls that pick a seat
  /// are, given that the map itself cannot be explored by touch.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String venueMapHint;

  /// "12 minutes left" — the hold countdown, spoken.
  ///
  /// The pill draws `m:ss`, which a screen reader would read as a time of day
  /// or as two bare numbers. This is announced instead, and only at the minute
  /// marks, so a live region does not speak once a second.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String Function(int count) holdMinutesLeft;

  /// "45 seconds left" — the same countdown inside its last minute, where the
  /// buyer is owed every second.
  ///
  /// The SeatLayer runtime has no dictionary entry for this one, so it keeps
  /// its English wording in every locale until one exists.
  final String Function(int count) holdSecondsLeft;

  /// "Row D, seat 3": one seat, as the seat card's title says it.
  final String Function(String row, String seat) rowSeat;

  /// "Row D, seats 3 to 5": several seats of one row, as the title of the seat
  /// card says them.
  final String Function(String row, String seats) rowSeats;

  /// "Box B, seat 3": one seat of a place whose name carries its own word.
  final String Function(String place, String seat) placeSeat;

  /// "Box B, seats 3 and 4".
  final String Function(String place, String seats) placeSeats;

  /// "Seat 3": a seat in a place without rows.
  final String Function(String seat) seatAlone;

  /// "Seats 3 and 4".
  final String Function(String seats) seatsAlone;

  /// "3 to 5": three or more seat numbers that follow each other.
  final String Function(String from, String to) seatRange;

  /// "3 and 4": a list of two.
  final String Function(String first, String second) listPair;

  /// "3, 5": what stands so far in a longer list, and the next entry.
  final String Function(String first, String second) listMiddle;

  /// "3, 5, and 7": a longer list and its last entry.
  final String Function(String first, String second) listLast;

  /// "Seats together": the line on the seat card that asks how many seats next
  /// to each other the buyer wants.
  final String seatsTogether;

  /// The button on that line which adds a seat.
  final String moreSeats;

  /// The button on that line which takes one away.
  final String fewerSeats;

  /// "€60 each": what one of several seats costs.
  final String Function(String price) priceEach;

  /// "Add 3 seats": the seat card's button for several seats.
  final String Function(int count) addSeats;

  /// "Remove 2 seats": the same button for seats in the cart that are sold
  /// only together.
  final String Function(int count) removeSeats;

  /// "Resale": a seat that its holder sells on.
  final String resale;

  /// "The holder of this seat is selling it.": what [resale] means on the card
  /// of one seat.
  final String resaleHolder;

  /// "These 2 seats are sold together.": seats of one holder that are bought
  /// together or not at all.
  final String Function(int count) soldTogether;

  /// "Look around": the button on the seat card that opens the 3D view from
  /// the seat.
  final String lookAround;

  /// "Aisle seat": a seat at the end of its row.
  final String aisleSeat;

  /// "Entrance": the word before the name of the way in to a seat.
  final String entrance;

  /// "How many tickets?": the line on the card of a standing area with the
  /// number the buyer wants.
  final String howManyTickets;

  /// "Book the whole area": the button for an area that is sold whole.
  final String bookWholeArea;

  /// "Book": the button for an area that one party takes, with its guests.
  final String bookWord;

  /// "Add table": the button for a table that is sold whole.
  final String addTable;

  /// "The whole table": the line over [wholeTableNote].
  final String wholeTable;

  /// "Remove table": takes a table out of the cart.
  final String removeTable;

  /// "Change": opens the card of a table in the cart, for another number of
  /// guests.
  final String changeWord;

  /// "1 guest" / "4 guests".
  final String Function(int count) guestCount;

  /// "Your 2 seats are still held for you. Finish paying to keep them.": under
  /// [salesCloseTitle], for a buyer who holds seats.
  final String Function(int count) salesCloseHeld;

  /// "Add 2 tickets · €50": the button on the card of a standing area, with
  /// what the tickets cost together.
  final String Function(int count, String price) addTicketsFor;

  /// "€25 per guest": the price of an area that one party takes.
  final String Function(String price) perGuestPrice;

  /// "Add table for 4": the button for a table and its guests.
  final String Function(int count) addTableFor;

  /// "2 to 6 at this table": how many guests a table takes.
  final String Function(int min, int max) atThisTable;

  /// "6 guests. Nobody else sits here.": what it means that a table is sold
  /// whole; [guestCount] has the first words.
  final String Function(String guests) wholeTableNote;

  /// "Keep 4 guests": closes the card of a table in the cart as it was;
  /// [guestCount] has the number.
  final String Function(String guests) keepGuests;

  /// "Change to 5 guests": gives a table in the cart another number of guests;
  /// [guestCount] has the number.
  final String Function(String guests) changeGuests;

  /// What each kind of booth is, by the key the runtime reports it under.
  ///
  /// A kind this map does not name is not mentioned.
  final Map<String, String> boothTypes;

  /// The English name of every kind of booth.
  static const Map<String, String> defaultBoothTypes = <String, String>{
    'inline': SeatLayerStringTokens.boothTypeInline,
    'corner': SeatLayerStringTokens.boothTypeCorner,
    'peninsula': SeatLayerStringTokens.boothTypePeninsula,
    'island': SeatLayerStringTokens.boothTypeIsland,
  };
}

/// The words on the book button while the host's checkout opens.
///
/// [SeatLayerPickerStrings.seatsSecuredOpeningCheckout], unless the strings
/// were built with [SeatLayerPickerStrings.openingCheckout] and without it.
String seatLayerCheckoutHandoffWords(SeatLayerPickerStrings strings) =>
    strings._handoffKeepsOpeningCheckout
        ? strings.openingCheckout
        : strings.seatsSecuredOpeningCheckout;

/// [word] as a screen reader should say it.
///
/// The English locale writes "PLACE" in capitals because the seat card draws
/// its cell headings upper-cased; a screen reader given the capitals may read
/// them out letter by letter, so the English word is spoken in the default's
/// own case. Any other word is spoken as written.
String seatLayerSpokenWord(String word) =>
    word == SeatLayerStringTokens.placeWord.toUpperCase()
        ? SeatLayerStringTokens.placeWord
        : word;
