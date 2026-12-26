part of 'picker_strings.dart';

// The English sentences that take a value: what each function field of
// [SeatLayerPickerStrings] says when neither the host nor a locale gives it.

/// The sentences below take a value, so unlike every other default they
/// cannot be one `SeatLayerStringTokens` constant used as-is. Some
/// substitute a number into one sentence; the counted ones pick a form by
/// the English plural rule, the same `pickerPluralCategory` path every
/// translated locale chooses by. The wording still lives in
/// `design/tokens.json` — the other SDK ports read the same sentences — and
/// only the choosing happens here.
String _english(int count, String one, String other) =>
    (pickerPluralCategory('en', count) == PickerPluralCategory.one
            ? one
            : other)
        .replaceAll('{count}', '$count')
        .replaceAll('{n}', '$count');

String _defaultAccessFreeCount(int count) =>
    SeatLayerStringTokens.accessFreeCount.replaceAll('{count}', '$count');

String _defaultAccessibleStep(int index, int total) =>
    SeatLayerStringTokens.accessibleStep
        .replaceAll('{index}', '$index')
        .replaceAll('{total}', '$total');

String _defaultAccessibleSections(int count) => _english(
      count,
      SeatLayerStringTokens.accessibleSectionsOne,
      SeatLayerStringTokens.accessibleSectionsOther,
    );

String _defaultActiveFilters(int count) => _english(
      count,
      SeatLayerStringTokens.activeFiltersOne,
      SeatLayerStringTokens.activeFiltersOther,
    );

String _defaultAccessibilityFiltersActive(int count) => _english(
      count,
      SeatLayerStringTokens.accessibilityFiltersActiveOne,
      SeatLayerStringTokens.accessibilityFiltersActiveOther,
    );

String _defaultAccessNeedWithCount(String need, int count) =>
    SeatLayerStringTokens.accessNeedWithCount
        .replaceAll('{need}', need)
        .replaceAll('{count}', '$count');

String _defaultHoldLapsedBody(int count) => _english(
      count,
      SeatLayerStringTokens.holdLapsedBodyOne,
      SeatLayerStringTokens.holdLapsedBodyOther,
    );

String _defaultSeatsNotRecovered(int count) => _english(
      count,
      SeatLayerStringTokens.seatsNotRecoveredOne,
      SeatLayerStringTokens.seatsNotRecoveredOther,
    );

String _defaultReselectSeats(int count) => _english(
      count,
      SeatLayerStringTokens.reselectSeatsOne,
      SeatLayerStringTokens.reselectSeatsOther,
    );

String _defaultTicketCount(int count) =>
    _english(count, '{count} ticket', '{count} tickets');

String _defaultChooseMore(int count) =>
    SeatLayerStringTokens.chooseMore.replaceAll('{count}', '$count');

String _defaultRemoveTickets(int count) => _english(
      count,
      SeatLayerStringTokens.removeTicketsOne,
      SeatLayerStringTokens.removeTicketsOther,
    );

String _defaultSeatsLeft(int count) => '$count left';

String _defaultSeatsLeftInSection(int count) => _english(
      count,
      SeatLayerStringTokens.seatsLeftInSectionOne,
      SeatLayerStringTokens.seatsLeftInSectionOther,
    );

String _defaultOnlyLeft(int count) => _english(
      count,
      SeatLayerStringTokens.onlyLeftOne,
      SeatLayerStringTokens.onlyLeftOther,
    );

String _defaultSeatsFree(int count) =>
    _english(count, '{count} seat', '{count} seats');

String _defaultFromPrice(String money) => 'From $money';

String _defaultContinueWithTotal(String money) => 'Continue · $money';

String _defaultFindBestSeats(int count) => _english(
      count,
      SeatLayerStringTokens.findBestSeatsOne,
      SeatLayerStringTokens.findBestSeatsOther,
    );

String _defaultMoreCount(int count) => '+$count more';

String _defaultAddMinutes(int minutes) =>
    SeatLayerStringTokens.addMinutes.replaceAll('{count}', '$minutes');

String _defaultSecureMoreAndCheckout(int count) =>
    SeatLayerStringTokens.secureMoreAndCheckout.replaceAll('{count}', '$count');

String _defaultPeekSecured(int count, String total) =>
    SeatLayerStringTokens.peekSecured
        .replaceAll('{count}', '$count')
        .replaceAll('{total}', total);

String _defaultHeldFor(String clock) => clock;

String _defaultSeatIdentity(List<String> parts) => parts.join(' · ');

String _defaultSightline(String metres) =>
    SeatLayerStringTokens.sightline.replaceAll('{m}', metres);

String _defaultHoldLapsedStillFree(int count) => _english(
      count,
      SeatLayerStringTokens.holdLapsedStillFreeOne,
      SeatLayerStringTokens.holdLapsedStillFreeOther,
    );

String _defaultHoldLapsedSomeTaken(int count) => _english(
      count,
      SeatLayerStringTokens.holdLapsedSomeTakenOne,
      SeatLayerStringTokens.holdLapsedSomeTakenOther,
    );

String _defaultHoldLapsedAllTaken(int count) => _english(
      count,
      SeatLayerStringTokens.holdLapsedAllTakenOne,
      SeatLayerStringTokens.holdLapsedAllTakenOther,
    );

String _defaultSeatsHeldForNeedMoreTime(String time) =>
    SeatLayerStringTokens.seatsHeldForNeedMoreTime.replaceAll('{time}', time);

String _defaultSeatJustTakenByAnother(String label) =>
    SeatLayerStringTokens.seatJustTakenByAnother.replaceAll('{label}', label);

String _defaultLabelNoLongerAvailable(String label) =>
    SeatLayerStringTokens.labelNoLongerAvailable.replaceAll('{labels}', label);

String _defaultLabelsNoLongerAvailable(String labels) =>
    SeatLayerStringTokens.labelsNoLongerAvailable
        .replaceAll('{labels}', labels);

String _defaultCouldNotFindSeatsTogether(int count) =>
    SeatLayerStringTokens.couldNotFindSeatsTogether
        .replaceAll('{count}', '$count');

String _defaultMaxTicketsForOrder(int count) =>
    SeatLayerStringTokens.maxTicketsForOrder.replaceAll('{count}', '$count');

String _defaultCouldNotRemoveLabel(String label) =>
    SeatLayerStringTokens.couldNotRemoveLabel.replaceAll('{label}', label);

String _defaultMaintenancePaused(int minutes) => _english(
      minutes,
      SeatLayerStringTokens.maintenancePausedOne,
      SeatLayerStringTokens.maintenancePausedOther,
    );

String _defaultChooseMinMaxGuests(int min, int max) =>
    SeatLayerStringTokens.chooseMinMaxGuests
        .replaceAll('{min}', '$min')
        .replaceAll('{max}', '$max');

String _defaultPlacesAvailable(int count) => _english(
      count,
      SeatLayerStringTokens.placesAvailableOne,
      SeatLayerStringTokens.placesAvailableOther,
    );

String _defaultVenueMap(String venue) =>
    SeatLayerStringTokens.venueMap.replaceAll('{venue}', venue);

String _defaultHoldMinutesLeft(int count) => _english(
      count,
      SeatLayerStringTokens.holdMinutesLeftOne,
      SeatLayerStringTokens.holdMinutesLeftOther,
    );

String _defaultHoldSecondsLeft(int count) => _english(
      count,
      SeatLayerStringTokens.holdSecondsLeftOne,
      SeatLayerStringTokens.holdSecondsLeftOther,
    );

String _defaultRowSeat(String row, String seat) => SeatLayerStringTokens.rowSeat
    .replaceAll('{row}', row)
    .replaceAll('{seat}', seat);

String _defaultRowSeats(String row, String seats) =>
    SeatLayerStringTokens.rowSeats
        .replaceAll('{row}', row)
        .replaceAll('{seats}', seats);

String _defaultPlaceSeat(String place, String seat) =>
    SeatLayerStringTokens.placeSeat
        .replaceAll('{place}', place)
        .replaceAll('{seat}', seat);

String _defaultPlaceSeats(String place, String seats) =>
    SeatLayerStringTokens.placeSeats
        .replaceAll('{place}', place)
        .replaceAll('{seats}', seats);

String _defaultSeatAlone(String seat) =>
    SeatLayerStringTokens.seatAlone.replaceAll('{seat}', seat);

String _defaultSeatsAlone(String seats) =>
    SeatLayerStringTokens.seatsAlone.replaceAll('{seats}', seats);

String _defaultSeatRange(String from, String to) =>
    SeatLayerStringTokens.seatRange
        .replaceAll('{from}', from)
        .replaceAll('{to}', to);

String _defaultListPair(String first, String second) =>
    _joined(SeatLayerStringTokens.listPair, first, second);

String _defaultListMiddle(String first, String second) =>
    _joined(SeatLayerStringTokens.listMiddle, first, second);

String _defaultListLast(String first, String second) =>
    _joined(SeatLayerStringTokens.listLast, first, second);

String _joined(String pattern, String first, String second) =>
    pattern.replaceAll('{first}', first).replaceAll('{second}', second);

String _defaultPriceEach(String price) =>
    SeatLayerStringTokens.priceEach.replaceAll('{price}', price);

String _defaultAddSeats(int count) => _english(
      count,
      SeatLayerStringTokens.addSeatsOne,
      SeatLayerStringTokens.addSeatsOther,
    );

String _defaultRemoveSeats(int count) => _english(
      count,
      SeatLayerStringTokens.removeSeatsOne,
      SeatLayerStringTokens.removeSeatsOther,
    );

String _defaultSoldTogether(int count) => _english(
      count,
      SeatLayerStringTokens.soldTogetherOne,
      SeatLayerStringTokens.soldTogetherOther,
    );

String _defaultGuestCount(int count) => _english(
      count,
      SeatLayerStringTokens.guestCountOne,
      SeatLayerStringTokens.guestCountOther,
    );

String _defaultSalesCloseHeld(int count) => _english(
      count,
      SeatLayerStringTokens.salesCloseHeldOne,
      SeatLayerStringTokens.salesCloseHeldOther,
    );

String _defaultAddTicketsFor(int count, String price) => _english(
      count,
      SeatLayerStringTokens.addTicketsForOne,
      SeatLayerStringTokens.addTicketsForOther,
    ).replaceAll('{price}', price);

String _defaultPerGuestPrice(String price) =>
    SeatLayerStringTokens.perGuestPrice.replaceAll('{price}', price);

String _defaultAddTableFor(int count) =>
    SeatLayerStringTokens.addTableFor.replaceAll('{count}', '$count');

String _defaultAtThisTable(int min, int max) =>
    SeatLayerStringTokens.atThisTable
        .replaceAll('{min}', '$min')
        .replaceAll('{max}', '$max');

String _defaultWholeTableNote(String guests) =>
    SeatLayerStringTokens.wholeTableNote.replaceAll('{guests}', guests);

String _defaultKeepGuests(String guests) =>
    SeatLayerStringTokens.keepGuests.replaceAll('{guests}', guests);

String _defaultChangeGuests(String guests) =>
    SeatLayerStringTokens.changeGuests.replaceAll('{guests}', guests);
