/// Pushing a card down to be rid of it: how far it follows the finger, and
/// when letting go is an answer. Not exported.
library;

/// How far down the card has to be pushed before letting go cancels.
///
/// Far enough that a thumb resting on the card while the map settles cannot
/// reach it, and short enough to be one comfortable flick.
const double _dismissDrag = 72;

/// A downward flick this fast cancels however short it was.
///
/// Points per second. A deliberate flick clears it easily; the drift at the
/// end of a slow, reconsidered drag does not.
const double _dismissVelocity = 700;

/// How far the card actually moves when it has been pushed [drag] points.
///
/// One to one until the card is far enough down to let go of, and a third of
/// that afterwards. Upward it barely moves at all: there is nothing above the
/// card to drag it towards.
double pickerCardPushed(double drag) {
  if (drag <= 0) return drag / 6;
  if (drag <= _dismissDrag) return drag;
  return _dismissDrag + ((drag - _dismissDrag) / 3);
}

/// Whether a card let go of after [drag] points, at [velocity], leaves.
bool pickerCardPushedAway(double drag, double velocity) =>
    drag >= _dismissDrag || velocity >= _dismissVelocity;
