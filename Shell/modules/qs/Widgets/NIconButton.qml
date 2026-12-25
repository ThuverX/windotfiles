import QtQuick 6.10
import qs.Commons

NPlate {
  id: root
  property string icon: ""
  property real baseSize: 32
  property real iconSize: Style.fontSizeL
  property color colorBg: "transparent"
  property color colorBgHover: Color.subtleHover
  property color colorFg: Color.text
  property color colorFgHover: Color.text
  colorIdle: colorBg
  colorHover: colorBgHover
  implicitWidth: baseSize
  implicitHeight: baseSize
  NIcon {
    anchors.centerIn: parent
    icon: root.icon
    pointSize: root.iconSize
    awake: root.hovering
    color: root.hovering ? root.colorFgHover : root.colorFg
  }
}
