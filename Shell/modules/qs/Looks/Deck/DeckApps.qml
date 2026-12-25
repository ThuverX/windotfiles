pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Pages of apps, with their names as large words above them. Click a word, press Tab, or walk off the
// side of the grid with the arrow keys.
//
// With `slides` the word you are in always stands in the same place and the others move past it (Axis);
// without, the words stay put (Deck, Console), which suits two.
Item {
  id: root
  required property var start
  required property var groups           // [{ text, apps, pins }]; no `apps` means every app, by letter
  property bool slides: false
  Component.onCompleted: start.pinSpot = start.gridSpot(columns, cellWidth, cellHeight)
  property int page: 0
  readonly property int columns: 4
  readonly property var apps: groups[page]?.apps ?? null
  readonly property int cellWidth: 96
  readonly property int cellHeight: 88

  function reset(): void {
    page = 0;
    for (const sheet of Array.from(pages.children))
      if (sheet.rewind)
        sheet.rewind();
  }
  function turn(to: int): void {
    page = Math.max(0, Math.min(groups.length - 1, to));
    start.pin = -1;
  }
  function nextPage(step: int): void {
    turn((page + step + groups.length) % groups.length);
  }
  function openChosen(): void {
    if (apps)
      start.openPin(apps);
  }
  // The arrow keys: through the grid, and off its side into the next group
  function walk(dx: int, dy: int): void {
    if (!apps) {
      if (dx !== 0)
        turn(page + dx);
      else
        letters.scrollBy(dy * 40);
      return;
    }
    const pin = start.pin;
    const atSide = pin >= 0 && (dx > 0 ? pin % columns === columns - 1 || pin === apps.length - 1 : dx < 0 && pin % columns === 0);
    const next = page + dx;
    if (atSide && next >= 0 && next < groups.length) {
      turn(next);
      if (apps)
        start.pin = 0;
    } else {
      start.walk(dx, dy, columns, apps);
    }
  }
  // The page with every app; there is at most one
  property var letters: ({ scrollBy: () => {} })

  // ---- the words
  Item {
    width: parent.width
    height: 44
    clip: true
    WheelHandler {
      property int turned: 0
      onWheel: event => {
        turned += event.angleDelta.y;
        if (Math.abs(turned) >= 120) {
          root.turn(root.page - Math.sign(turned));
          turned = 0;
        }
      }
    }
    Row {
      id: strip
      // Where the word you are in stands; later pages leave room for the way back
      readonly property int spot: root.slides && root.page > 0 ? 50 : 26
      readonly property Item at: words.count > root.page ? words.itemAt(root.page) : null
      readonly property real moved: root.slides && at ? at.x : 0
      x: spot - moved
      spacing: 18
      Behavior on x {
        enabled: root.start.shown
        NumberAnimation {
          duration: Style.ms(260)
          easing.type: Easing.BezierSpline
          easing.bezierCurve: Style.decelerate
        }
      }
      Repeater {
        id: words
        model: root.groups.length
        NText {
          id: word
          required property int index
          readonly property int away: index - root.page
          // Words that slid past, or that would be cut off, are left out
          readonly property bool fits: !root.slides || (away >= 0 && strip.spot + x - strip.moved + width < root.width)
          text: root.groups[index]?.text ?? ""
          family: Look.now.head
          pointSize: 25
          opacity: fits ? 1 : 0
          color: away === 0 ? Color.text : over.containsMouse ? Color.textSecondary : Qt.alpha(Color.text, Math.abs(away) === 1 ? 0.36 : 0.2)
          Behavior on color {
            ColorAnimation {
              duration: Style.ms(160)
            }
          }
          Behavior on opacity {
            NumberAnimation {
              duration: Style.ms(120)
            }
          }
          MouseArea {
            id: over
            anchors.fill: parent
            enabled: word.fits
            hoverEnabled: true
            onClicked: root.turn(word.index)
          }
        }
      }
    }
    NIconButton {
      visible: root.slides && root.page > 0
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      baseSize: 32
      icon: "chevron-left"
      onClicked: root.turn(root.page - 1)
    }
  }

  // ---- the pages, side by side; they slide as one
  Item {
    y: 58
    width: parent.width
    height: parent.height - y
    clip: true
    Item {
      id: pages
      x: -root.page * root.width
      height: parent.height
      Behavior on x {
        enabled: root.start.shown
        NumberAnimation {
          duration: Style.ms(320)
          easing.type: Easing.BezierSpline
          easing.bezierCurve: Style.decelerate
        }
      }
      Repeater {
        model: root.groups.length
        Loader {
          id: sheet
          required property int index
          readonly property var apps: root.groups[index]?.apps ?? null
          x: index * root.width
          width: root.width
          height: pages.height
          sourceComponent: apps ? grid : list
          function rewind(): void {
            sheet.item.contentY = 0;
          }
        }
      }
    }
  }
  Component {
    id: grid
    Flickable {
      id: view
      readonly property int page: parent.index
      readonly property var apps: parent.apps
      readonly property bool pins: root.groups[page]?.pins === true
      contentHeight: Math.ceil(apps.length / root.columns) * root.cellHeight
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      Repeater {
        model: view.apps.length
        NReveal {
          id: pin
          required property int index
          readonly property bool here: root.page === view.page && root.start.pin === index
          on: root.start.shown
          order: Math.floor(index / root.columns) + 1
          x: 16 + index % root.columns * root.cellWidth
          y: Math.floor(index / root.columns) * root.cellHeight
          width: root.cellWidth
          height: root.cellHeight
          z: tile.held ? 1 : 0
          // Keep the one the arrow keys are on in sight
          onHereChanged: if (here)
            view.contentY = Math.max(0, Math.min(y, Math.max(view.contentY, y + height - view.height)))
          AppTile {
            id: tile
            start: root.start
            sorter: view.pins ? root.start.sorter : null
            place: pin.index
            active: pin.here
            entry: view.apps[pin.index] ?? null
          }
        }
      }
      NScrollRail {
        parent: view
        target: view
        anchors.right: parent.right
        anchors.rightMargin: 4
        height: parent.height
      }
    }
  }
  Component {
    id: list
    Flickable {
      id: every
      contentHeight: column.height
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      function scrollBy(distance: real): void {
        contentY = Math.max(0, Math.min(contentHeight - height, contentY + distance));
      }
      Component.onCompleted: root.letters = every
      Column {
        id: column
        x: 16
        width: every.width - 32
        Repeater {
          model: Apps.letters
          Column {
            id: section
            required property var modelData
            width: parent.width
            NText {
              x: 12
              height: 40
              text: section.modelData.label.toLowerCase()
              family: Look.now.head
              pointSize: 15
              color: Color.accent
            }
            Repeater {
              model: section.modelData.apps
              AppRow {
                required property var modelData
                start: root.start
                width: section.width
                entry: modelData
              }
            }
          }
        }
      }
      NScrollRail {
        parent: every
        target: every
        anchors.right: parent.right
        anchors.rightMargin: 4
        height: parent.height
      }
    }
  }
}
