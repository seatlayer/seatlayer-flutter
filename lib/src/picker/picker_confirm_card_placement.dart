// Where the seat card sits over the map, and what of the map it stands on.
//
// Split out of `picker_confirm_card.dart`. Both rules are pure — a card size,
// a map size, the chrome above and below — so they are decided once here and
// tested directly.
part of 'picker_confirm_card.dart';

/// The gap between the fixed sheet and the nearest seat the runtime should
/// keep clear of it.
///
/// The web widget's `NARROW_CONFIRM_SEAT_GAP`: the band the buyer is meant to
/// read the map in ends this far above the sheet's top edge, so a seat framed
/// into it is never pressed against the card asking about it.
const double seatLayerConfirmCardSeatGap =
    SeatLayerSizeTokens.confirmCardSeatGap;

/// Where the card rests: the daylight between its bottom edge and the foot of
/// the map.
const double seatLayerConfirmCardRestInset =
    SeatLayerSizeTokens.confirmCardRestInset;

/// The closest the card may come to the top of the map.
const double seatLayerConfirmCardTopInset =
    SeatLayerSizeTokens.confirmCardTopInset;

/// The strip the card leaves free above itself, under the map's top chrome:
/// two hit targets, where `picker.frameSeat` puts the seat it asks about.
const double seatLayerConfirmCardSeatStrip =
    SeatLayerSizeTokens.minimumHitTarget * 2;

/// The share of the screen a card may take where no map gives it a room.
const double seatLayerConfirmCardMaxHeightShare = .72;

/// How tall a seat card may be over a map [mapHeight] tall.
///
/// The map less its top chrome and its dock, less the seat strip and the
/// card's rest inset, so the card never covers the seat it asks about.
/// Returns null for a map not measured yet.
double? seatLayerConfirmCardRoom({
  required double mapHeight,
  double topInset = 0,
  double bottomInset = 0,
}) {
  if (!(mapHeight > 0)) return null;
  return math.max(
    0,
    mapHeight -
        math.max(0, topInset) -
        math.max(0, bottomInset) -
        seatLayerConfirmCardSeatStrip -
        seatLayerConfirmCardRestInset,
  );
}

/// How tall the card may be in [room]: the room itself, unless the parts that
/// never scroll ([fixed]: the seat's name, its band, the photograph and the
/// answers) and one note row need more, so a tiny map still shows one note.
double seatLayerConfirmCardMaxHeight({
  required double room,
  required double fixed,
  required double? firstNoteRow,
  required bool hasNotes,
}) {
  final floor =
      hasNotes ? firstNoteRow ?? 0 : SeatLayerSizeTokens.minimumHitTarget;
  return math.max(room, fixed + floor);
}

/// Hands the seat card the room the map leaves it. Not exported.
class SeatLayerConfirmCardRoomScope extends InheritedWidget {
  /// Gives the card below [room] points.
  const SeatLayerConfirmCardRoomScope({
    super.key,
    required this.room,
    required super.child,
  });

  /// The room, or null before the map has a height.
  final double? room;

  /// The room above [context], if any.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SeatLayerConfirmCardRoomScope>()
      ?.room;

  @override
  bool updateShouldNotify(SeatLayerConfirmCardRoomScope oldWidget) =>
      oldWidget.room != room;
}

/// Where the card's top edge belongs over a [area]-sized map.
///
/// **One home, and the map moves instead.** The phone card is a fixed bottom
/// sheet: it rests [restInset] above the foot of the map the chrome has left,
/// on every tap, so Cancel and Add seat are under the same pixels every time.
/// Nothing about the tapped seat is read here.
///
/// The card used to move to the seat — first tracking its y, then choosing
/// between two homes. On a 956 pt phone that read badly: the seat is a small
/// ring in a small hole and the card is at the foot of a tall map, so the two
/// halves of one question were up to 600 pt apart and the buyer had to hunt
/// for the seat they had just tapped. Keeping the seat and the card together
/// is the MAP's job now — see [seatLayerConfirmSheetBand], which tells the
/// runtime what the sheet covers so its framing aims at the band above it.
///
/// [topInset] and [bottomInset] are the bands the picker's own chrome stands
/// on: the map the card lives over is what is left between them, so the card
/// never slides behind the dock or under the floor strip.
double seatLayerConfirmCardTop({
  required Size card,
  required Size area,
  double topInset = 0,
  double bottomInset = 0,
  double restInset = seatLayerConfirmCardRestInset,
  double headroom = seatLayerConfirmCardTopInset,
}) {
  final foot = area.height - bottomInset;
  final ceiling = topInset + headroom;
  return math.max(ceiling, foot - restInset - card.height);
}

/// What the raised sheet covers, as a bottom viewport inset for the runtime.
///
/// The runtime frames every fit and every focus glide INSIDE the insets the
/// host reports, so this is what moves the map out from under the card: a
/// sheet the runtime has not been told about is a sheet the venue is framed
/// underneath. Measured from the foot of the map surface — the same box the
/// canvas fills — up to [seatGap] above the card's top edge, so the clear
/// band ends in daylight rather than against the card's own shadow.
///
/// Returns 0 when the sheet would leave no band at all: a host short enough
/// that the card fills it has nowhere to put the seat, and an inset taller
/// than the viewport would ask the runtime to frame into nothing. Mirrors the
/// web widget's own guard on the same number.
double seatLayerConfirmSheetBand({
  required double cardTop,
  required Size area,
  double topInset = 0,
  double seatGap = seatLayerConfirmCardSeatGap,
}) {
  final band = area.height - cardTop + seatGap;
  if (area.height - topInset - band <= 0) return 0;
  return band;
}

/// The gap between the two answers, and between the 3D square and `Cancel`.
const double seatLayerAnswerGap = 8;

/// What `Cancel` adds to its word: 12 either side.
const double seatLayerCancelChrome = 24;

/// What the primary answer adds to its word: 12 either side, and the
/// 16-point tick with 7 before the word.
const double seatLayerPrimaryChrome = 47;

/// How far the primary answer's word may shrink before the answers stack.
const double seatLayerPrimaryMinimumScale = .7;

/// How the seat card lays out its two answers in a row [available] wide.
///
/// `Cancel` takes its 34% of the row, or the width its own word needs where
/// that is more, so it never prints as "Can…". The primary answer takes the
/// rest, and its word may shrink to 70%. Where even that does not fit, the
/// answers stack: the primary answer on top, then `Cancel` with the 3D square
/// in front of it. Word widths are at the size the card draws them.
({bool stacked, double cancelWidth}) seatLayerAnswerLayout({
  required double available,
  required double reservedFor3d,
  required double cancelLabel,
  required double primaryLabel,
}) {
  final cancel = math.max(
    available * _cancelShare,
    cancelLabel.ceilToDouble() + seatLayerCancelChrome,
  );
  final room = available - reservedFor3d - seatLayerAnswerGap - cancel;
  final primary = primaryLabel.ceilToDouble() * seatLayerPrimaryMinimumScale +
      seatLayerPrimaryChrome;
  return (stacked: room < primary, cancelWidth: cancel);
}
