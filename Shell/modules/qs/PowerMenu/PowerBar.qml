pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// The taskbar turns into the menu, and back. Nothing else on the screen changes.
Item {
  id: root
  required property var menu
  readonly property int past: Style.inset > 0 ? 0 : 8      // so that the round corners of the window do not show
  readonly property rect area: Qt.rect(Style.inset - past, menu.high - (Style.taskbar + Style.inset) * menu.up, menu.wide - 2 * Style.inset + 2 * past, Style.taskbar + past)
  Rectangle {
    anchors.fill: parent
    color: Color.backing("#14151a")
  }
  Item {
    x: root.past
    width: parent.width - 2 * root.past
    height: Style.taskbar
    NText {
      x: 24
      height: parent.height
      text: root.menu.windows > 0 ? root.menu.stillOpen : ""
      color: root.menu.danger ? Color.error : Color.textSecondary
    }
    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      height: parent.height
      Repeater {
        model: Session.actions.length
        PowerTile {
          id: tile
          menu: root.menu
          width: name.implicitWidth + 48
          height: parent.height
          radius: 0
          come: 1
          colorIdle: chosen ? tone : "transparent"
          NText {
            id: name
            anchors.centerIn: parent
            text: tile.action.text
            pointSize: Style.fontSizeL
            font.weight: Style.fontWeightSemiBold
            color: tile.ink
          }
        }
      }
    }
    NPlate {
      anchors.right: parent.right
      width: 110
      height: parent.height
      radius: 0
      onClicked: root.menu.visible = false
      NText {
        anchors.centerIn: parent
        text: "Cancel"
        color: Color.textSecondary
      }
    }
  }
}
