pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A station board that flips to what is leaving. The last column says what to look out for.
Item {
  id: root
  required property var menu
  readonly property int cell: Math.min(42, (width - 292) / 28)
  readonly property string hour: Qt.formatTime(new Date(), "HH:mm")
  readonly property var remarks: ({ lock: "APPS STAY ON", sleep: "BACK SOON" })
  property bool full: false              // the letters are on it
  function remark(action: var): string {
    if (!action.ends)
      return remarks[action.id];
    return menu.windows === 0 ? "ON TIME" : menu.windows + (menu.windows < 10 ? " STILL OPEN" : " OPEN");
  }
  Connections {
    target: root.menu
    function onVisibleChanged(): void {
      if (root.menu.visible)
        root.full = true;
      else
        emptied.restart();
    }
  }
  Component.onCompleted: full = menu.visible
  Timer {
    id: emptied
    interval: 400
    onTriggered: root.full = root.menu.visible
  }
  signal tick
  Timer {
    interval: Math.max(16, Style.ms(70))
    repeat: true
    running: root.menu.visible
    onTriggered: root.tick()
  }
  Item {
    id: board
    width: root.cell * 28 + 232
    height: 5 * 84 + 100
    anchors.horizontalCenter: parent.horizontalCenter
    y: (parent.height - height) / 2 - 80 * (1 - root.menu.up)
    opacity: root.menu.up
    Rectangle {
      anchors.fill: parent
      radius: 14
      color: "#101115"
    }
    MouseArea {
      anchors.fill: parent
    }
    Repeater {
      model: [{ text: "Time", at: 0 }, { text: "Leaving", at: 6 }, { text: "Remarks", at: 16 }]
      NText {
        required property var modelData
        x: 44 + modelData.at * (root.cell + 3)
        y: 18
        height: 36
        text: modelData.text
        color: "#8f929b"
      }
    }
    Column {
      x: 24
      y: 62
      Repeater {
        model: Session.actions.length
        PowerTile {
          id: tile
          menu: root.menu
          readonly property string line: root.hour + " " + action.text.toUpperCase().padEnd(10) + root.remark(action).padEnd(12).slice(0, 12)
          readonly property bool warns: action.ends === true && root.menu.windows > 0
          width: board.width - 48
          height: 84
          come: 1
          colorIdle: chosen ? Qt.alpha(tone, 0.24) : "transparent"
          colorPressed: colorIdle
          Row {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Repeater {
              model: 28
              FlapCell {
                id: flap
                required property int index
                width: root.cell
                height: 60
                wait: tile.index * 3 + Math.floor(index / 3)
                wanted: root.menu.doing >= 0 && root.menu.doing !== tile.index ? " " : root.full ? tile.line[index] ?? " " : " "
                ink: index >= 16 && tile.warns ? "#ffb224" : tile.chosen ? "#ffffff" : "#d9d6cc"
                Connections {
                  target: root
                  function onTick(): void {
                    flap.step();
                  }
                }
              }
            }
          }
          Row {                          // two lamps that take turns
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            visible: tile.action.ends === true
            Repeater {
              model: 2
              Rectangle {
                id: lamp
                required property int index
                width: 14
                height: 14
                radius: 7
                color: Color.error
                opacity: 0.16
                SequentialAnimation on opacity {
                  running: tile.chosen && root.menu.visible && Style.speed > 0
                  loops: Animation.Infinite
                  onRunningChanged: if (!running)
                    lamp.opacity = 0.16
                  NumberAnimation { to: lamp.index ? 0.16 : 1; duration: 160 }
                  PauseAnimation { duration: 300 }
                  NumberAnimation { to: lamp.index ? 1 : 0.16; duration: 160 }
                  PauseAnimation { duration: 300 }
                }
              }
            }
          }
        }
      }
    }
  }
  PowerWarning {
    menu: root.menu
    anchors.horizontalCenter: parent.horizontalCenter
    y: board.y + board.height + 24
  }
}
