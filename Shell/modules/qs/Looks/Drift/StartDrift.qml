pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Drift: everything you need most is at the bottom, where the mouse already is. Search and power sit
// right above the taskbar, your pins above those, all apps next, and recent files at the far end.
StartBase {
  id: root
  readonly property int columns: 7
  panelWidth: columns * 96 + 40
  panelHeight: Math.min(760, (screen ? screen.height : 1080) - Style.above - 12)
  anchors.left: !Look.centered
  margins.left: Look.centered ? 0 : 12
  pinSpot: gridSpot(columns, 96, 84)
  room: panelHeight < 700 ? 6 : 8
  query: field.text
  onReset: {
    field.reset();
    apps.contentY = 0;
  }

  NReveal {
    on: root.shown
    order: 5
    x: 20
    y: 18
    width: parent.width - 40
    height: 56
    visible: !root.searching && Recent.files.length > 0
    Row {
      spacing: 8
      Repeater {
        model: Recent.files.slice(0, 3)
        RecentRow {
          required property var modelData
          width: (root.panelWidth - 40 - 16) / 3
          file: modelData
          onClicked: root.openFile(modelData)
        }
      }
    }
  }
  NReveal {
    on: root.shown
    order: 3
    visible: !root.searching
    x: 20
    y: Recent.files.length > 0 ? 86 : 18
    width: parent.width - 40
    height: pins.y - y - 8
    Flickable {
      id: apps
      width: parent.width
      height: parent.height
      contentHeight: letters.height
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      Column {
        id: letters
        width: parent.width
        Repeater {
          model: Apps.letters
          Item {
            id: group
            required property var modelData
            width: parent.width
            height: tiles.height
            NText {
              x: 8
              width: 28
              height: 44
              text: group.modelData.label
              font.weight: Look.now.strong
              color: Color.textTertiary
            }
            Flow {
              id: tiles
              x: 40
              width: parent.width - 40
              Repeater {
                model: group.modelData.apps
                AppRow {
                  required property var modelData
                  width: Math.floor(tiles.width / 3)
                  height: 44
                  entry: modelData
                  start: root
                }
              }
            }
          }
        }
      }
    }
  }
  NScrollRail {
    visible: !root.searching
    target: apps
    anchors.right: parent.right
    y: 86
    height: pins.y - y - 8
  }

  // Pins
  Rectangle {
    id: pins
    visible: !root.searching
    x: 12
    width: parent.width - 24
    height: 184
    y: parent.height - height - 72
    radius: 8
    color: Color.layer
    NReveal {
      on: root.shown
      order: 1
      x: 8
      y: 8
      width: parent.width - 16
      height: 168
      clip: true
      Flow {
        width: parent.width
        Repeater {
          model: Pins.apps.slice(0, 2 * root.columns)
          AppTile {
            required property var modelData
            required property int index
            active: root.pin === index
            entry: modelData
            sorter: root.sorter
            place: index
            start: root
          }
        }
      }
    }
  }
  ChosenCard {
    visible: root.searching && root.chosen !== null
    start: root
    width: parent.width
    height: hits.y
  }
  Hits {
    id: hits
    visible: root.searching
    start: root
    x: 12
    width: parent.width - 24
    y: parent.height - root.room * rowHeight - 72
  }

  // The row nearest the taskbar
  Rectangle {
    x: 12
    y: parent.height - 60
    width: parent.width - 24 - 3 * 48
    height: 48
    radius: 8
    color: Color.input
    StartField {
      id: field
      start: root
      anchors.fill: parent
      placeholder: "Search"
      onArrow: (dx, dy) => root.walk(dx, dy, root.columns, Pins.apps.slice(0, 2 * root.columns))
      onEnter: root.openPin(Pins.apps.slice(0, 2 * root.columns))
    }
  }
  Row {
    anchors.right: parent.right
    anchors.rightMargin: 12
    y: parent.height - 60
    Repeater {
      model: [
        { icon: "folder", run: item => Folders.open(Folders.downloads) },
        { icon: "settings", run: item => root.settings("") },
        { icon: "power", run: item => root.powerMenu(item) }
      ]
      NIconButton {
        id: tool
        required property var modelData
        baseSize: 48
        icon: modelData.icon
        onClicked: modelData.run(tool)
      }
    }
  }
}
