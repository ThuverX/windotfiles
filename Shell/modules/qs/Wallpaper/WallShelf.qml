pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// The wallpapers to choose from. Closed it is one row that slides past the middle, where the chosen
// one stands wide open. Opened (`expanded`) the row becomes the first of a grid with three more rows
// under it, which scrolls.
//
// There can be thousands, so only `poolSize` cards exist. Each takes whichever wallpaper of the window
// [from, from + poolSize) has its number, so a card keeps its wallpaper for as long as it is near.
Item {
  id: root
  property var walls: []
  property int current: 0
  property bool expanded: false
  signal picked(int index)

  // ---- the row
  readonly property int narrow: 84
  readonly property int wide: 336
  readonly property int tall: 196
  readonly property int gap: 10
  property real spot: 0                  // `current`, on its way there

  // ---- the grid
  readonly property int margin: 48
  readonly property int columns: Math.max(3, Math.round((width - 2 * margin) / 226))
  readonly property real cellWidth: (width - 2 * margin + gap) / columns
  readonly property real cellHeight: Math.round((cellWidth - gap) * 9 / 16) + gap
  readonly property int rowsShown: 4
  readonly property int rows: Math.ceil(walls.length / columns)
  readonly property real scrollMax: Math.max(0, (rows - rowsShown) * cellHeight)
  readonly property int row: Math.floor(current / columns)
  property real scroll: 0

  property real open: expanded ? 1 : 0   // 0 the row, 1 the grid
  readonly property int ringRoom: 4      // the frame around the chosen one must not be cut off
  height: mix(tall + 8, rowsShown * cellHeight - gap + 2 * ringRoom)
  clip: true
  Behavior on open {
    NumberAnimation {
      duration: Style.ms(380)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  function mix(row: real, grid: real): real {
    return row + (grid - row) * open;
  }

  // ---- which wallpapers have a card
  readonly property int poolSize: 28 + columns * (rowsShown + 2)
  readonly property int from: (open > 0 ? Math.floor(scroll / cellHeight) * columns : Math.round(spot)) - 14

  // Jumps, for a new list or a new filter.
  function settle(): void {
    glide.stop();
    roll.stop();
    spot = current;
    scroll = scrollFor(row);
  }
  // The scroll position that puts a row at the top, as far as that goes.
  function scrollFor(row: int): real {
    return Math.max(0, Math.min(scrollMax, row * cellHeight));
  }
  function scrollTo(y: real): void {
    roll.to = Math.max(0, Math.min(scrollMax, y));
    roll.restart();
  }
  function scrollBy(rows: real): void {
    scrollTo((roll.running ? roll.to : scroll) + rows * cellHeight);
  }
  onExpandedChanged: {
    // Both start from the row the chosen one is in, so it is always among the cards that exist
    roll.stop();
    if (open === 0 || row * cellHeight < scroll || row * cellHeight > scroll + (rowsShown - 1) * cellHeight)
      scroll = scrollFor(row);
    spot = current;
  }
  onCurrentChanged: {
    if (!expanded) {
      // A long way: start close by instead of racing past everything
      if (Math.abs(current - spot) > 7)
        spot = current - 7 * Math.sign(current - spot);
      glide.to = current;
      glide.restart();
      return;
    }
    spot = current;
    // `row` may not know about the new one yet
    const top = Math.floor(current / columns) * cellHeight;
    const at = roll.running ? roll.to : scroll;
    if (top < at)
      scrollTo(top);
    else if (top > at + (rowsShown - 1) * cellHeight)
      scrollTo(top - (rowsShown - 1) * cellHeight);
  }
  // The middle of the chosen card, in this item
  function centreOfCurrent(): point {
    if (!expanded)
      return Qt.point(width / 2, tall / 2);
    const at = roll.running ? roll.to : scroll;
    return Qt.point(margin + (current % columns + 0.5) * cellWidth, (row + 0.5) * cellHeight - at);
  }

  NumberAnimation {
    id: glide
    target: root
    property: "spot"
    duration: Style.ms(340)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }
  NumberAnimation {
    id: roll
    target: root
    property: "scroll"
    duration: Style.ms(260)
    easing.type: Easing.OutCubic
  }

  Repeater {
    model: root.poolSize
    WallCard {
      id: card
      required property int index
      readonly property int number: root.from + (((index - root.from) % root.poolSize) + root.poolSize) % root.poolSize
      readonly property bool here: number === root.current

      // In the row: `off` places from the middle, and the nearer the wider
      readonly property real off: number - root.spot
      readonly property real near: Math.max(0, 1 - Math.abs(off))
      readonly property real rowWidth: root.narrow + (root.wide - root.narrow) * near
      readonly property real rowX: root.width / 2 + off * (root.narrow + root.gap) + Math.max(-1, Math.min(1, off)) * (root.wide - root.narrow) / 2 - rowWidth / 2
      readonly property bool inRow: rowX + rowWidth > 0 && rowX < root.width

      // In the grid
      readonly property real gridX: root.margin + number % root.columns * root.cellWidth
      readonly property real gridY: root.ringRoom + Math.floor(number / root.columns) * root.cellHeight - root.scroll

      // Those that were not in the row come up from below it
      visible: number >= 0 && number < root.walls.length && (root.open > 0 || inRow)
      wall: number >= 0 && number < root.walls.length ? root.walls[number] : null
      x: inRow ? root.mix(rowX, gridX) : gridX
      y: inRow ? root.mix((1 - near) * 8, gridY) : gridY + (1 - root.open) * root.cellHeight
      width: inRow ? root.mix(rowWidth, root.cellWidth - root.gap) : root.cellWidth - root.gap
      height: inRow ? root.mix(root.tall, root.cellHeight - root.gap) : root.cellHeight - root.gap
      full: Qt.size(Math.max(width, root.mix(root.wide, 0)), height)
      opacity: inRow ? 1 : root.open
      dim: root.mix((1 - near) * 0.34, here ? 0 : 0.22)
      ring: here ? root.open : 0
      chosen: here && (root.expanded || near > 0.98)
      onClicked: root.picked(number)
    }
  }

  // How far down the grid you are; drag it to go fast
  MouseArea {
    id: rail
    anchors.right: parent.right
    width: 28
    height: parent.height
    visible: root.open > 0 && root.scrollMax > 0
    opacity: root.open
    hoverEnabled: true
    preventStealing: true
    function seek(y: real): void {
      roll.stop();
      root.scroll = Math.max(0, Math.min(1, (y - thumb.height / 2) / (height - thumb.height))) * root.scrollMax;
    }
    onPressed: mouse => seek(mouse.y)
    onPositionChanged: mouse => {
      if (pressed)
        seek(mouse.y);
    }
    Rectangle {
      id: thumb
      anchors.horizontalCenter: parent.horizontalCenter
      width: rail.containsMouse || rail.pressed ? 6 : 3
      height: Math.max(36, parent.height * root.rowsShown / Math.max(root.rowsShown, root.rows))
      y: (parent.height - height) * root.scroll / Math.max(1, root.scrollMax)
      radius: width / 2
      color: Color.over("#b0ffffff")
    }
  }
}
