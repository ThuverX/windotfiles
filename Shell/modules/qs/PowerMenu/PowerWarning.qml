import QtQuick 6.10
import qs.Commons
import qs.Widgets

// What you should know before you do it: only for what ends your session, and only when something is open.
Row {
  id: root
  required property var menu
  property color ink: Color.text
  property color sign: Color.error
  spacing: 10
  opacity: menu.warning === "" ? 0 : 1
  Behavior on opacity {
    NumberAnimation {
      duration: Style.animationNormal
    }
  }
  NIcon {
    height: 28
    icon: "warning"
    pointSize: Style.fontSizeL
    color: root.sign
  }
  NText {
    height: 28
    property string said: ""
    readonly property string now: root.menu.warning
    onNowChanged: if (now !== "")
      said = now                         // stays while it fades
    text: said
    color: root.ink
    pointSize: Style.fontSizeL
  }
}
