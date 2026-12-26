pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// The time, and five large tiles under it.
Item {
  id: root
  required property var menu
  readonly property int tile: Math.min(168, (width - 160) / 5 - 16)
  property date now: new Date()
  Timer {
    interval: 1000
    repeat: true
    running: root.menu.visible
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }
  NText {
    anchors.horizontalCenter: parent.horizontalCenter
    y: row.y - 190
    height: 120
    text: Format.time(root.now, false)
    family: Look.now.head
    font.weight: Look.now.strong
    pointSize: 66
    opacity: root.menu.up
  }
  Row {
    id: row
    anchors.horizontalCenter: parent.horizontalCenter
    y: (parent.height - height) / 2 + 40
    spacing: 16
    Repeater {
      model: Session.actions.length
      PowerTile {
        id: tile
        menu: root.menu
        width: root.tile
        height: root.tile
        radius: 14
        transform: Translate {
          y: 40 * (1 - tile.come)
        }
        NIcon {
          anchors.horizontalCenter: parent.horizontalCenter
          y: parent.height * 0.2
          height: parent.height * 0.36
          icon: tile.action.icon
          awake: tile.chosen
          pointSize: 28
          color: tile.ink
        }
        NText {
          y: parent.height * 0.64
          width: parent.width
          height: 28
          horizontalAlignment: Text.AlignHCenter
          text: tile.action.text
          pointSize: Style.fontSizeL
          font.weight: Style.fontWeightSemiBold
          color: tile.ink
        }
      }
    }
  }
  PowerWarning {
    menu: root.menu
    anchors.horizontalCenter: parent.horizontalCenter
    y: row.y + row.height + 36
  }
}
