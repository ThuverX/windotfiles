pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A narrow bar from the top of the screen with only icons. The one you point at says what it is.
Item {
  id: root
  required property var menu
  readonly property int high: 64
  readonly property rect area: Qt.rect((menu.wide - 480) / 2, 16 - (high + 24) * (1 - menu.up), 480, high)
  NAcrylic {
    anchors.fill: parent
    tint: Color.menuGlass
  }
  Row {
    anchors.centerIn: parent
    spacing: 6
    Repeater {
      model: Session.actions.length
      PowerTile {
        id: tile
        menu: root.menu
        width: chosen ? 62 + name.implicitWidth : 48
        height: 48
        radius: 24
        come: 1
        clip: true
        colorIdle: chosen ? tone : "transparent"
        Behavior on width {
          NumberAnimation {
            duration: Style.ms(200)
            easing.type: Easing.OutCubic
          }
        }
        NIcon {
          width: 48
          height: parent.height
          icon: tile.action.icon
          pointSize: 14
          color: tile.ink
        }
        NText {
          id: name
          x: 44
          height: parent.height
          text: tile.action.text + (tile.action.ends && root.menu.windows > 0 ? "  \u00b7  " + root.menu.windows + " still open" : "")
          color: tile.ink
          opacity: tile.chosen ? 1 : 0
        }
      }
    }
  }
}
