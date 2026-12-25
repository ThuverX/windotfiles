import QtQuick 6.10
import qs.Commons

// Lets you drag things into another order, whatever way they are laid out. Give every item a place (a
// number) and say where the middle of a place is with `spot`. An NPlate with `sorter` and `place` picks
// an item up; `transform: NShift { … }` on the item moves it along and makes the others give way. When
// you let go, `moved` asks for the new order.
QtObject {
  id: root
  property int count: 0
  property var spot: place => Qt.point(0, 0)
  property var allowed: (from, to) => true
  signal moved(int from, int to)
  signal started

  property int from: -1                  // the place of the item you hold, or -1
  property int to: -1                    // where it would land
  property point pull: Qt.point(0, 0)    // how far you pulled it
  property bool moves: false             // others glide out of the way; not when the new order arrives
  readonly property bool holding: from >= 0

  function start(place: int): void {
    if (home.running)
      land();
    pull = Qt.point(0, 0);
    to = place;
    from = place;
    moves = true;
    started();
  }
  function drag(x: real, y: real): void {
    if (!holding || home.running)
      return;
    pull = Qt.point(x, y);
    const start = spot(from);
    let best = from, least = Infinity;
    for (let i = 0; i < count; ++i) {
      if (!allowed(from, i))
        continue;
      const at = spot(i);
      const far = Math.pow(at.x - start.x - x, 2) + Math.pow(at.y - start.y - y, 2);
      if (far < least) {
        least = far;
        best = i;
      }
    }
    to = best;
  }
  // Lets the item glide to its place first, and only then changes the order.
  function drop(): void {
    if (!holding)
      return;
    const start = spot(from), end = spot(to);
    home.from = pull;
    home.to = Qt.point(end.x - start.x, end.y - start.y);
    home.restart();
  }
  function cancel(): void {
    home.stop();
    moves = false;
    from = to = -1;
  }
  function land(): void {
    const was = from, now = to;
    cancel();
    if (was !== now && was >= 0)
      moved(was, now);
  }
  // How far an item is from its own place at the moment
  function shift(place: int): point {
    if (!holding || place < 0)
      return Qt.point(0, 0);
    if (place === from)
      return pull;
    const now = from < place && place <= to ? place - 1 : to <= place && place < from ? place + 1 : place;
    if (now === place)
      return Qt.point(0, 0);
    const there = spot(now), here = spot(place);
    return Qt.point(there.x - here.x, there.y - here.y);
  }

  property PropertyAnimation home: PropertyAnimation {
    target: root
    property: "pull"
    duration: Style.ms(150)
    easing.type: Easing.OutCubic
    onFinished: root.land()
  }
}
