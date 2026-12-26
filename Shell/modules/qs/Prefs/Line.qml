import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A device or network you can press: icon, name, what it is doing, and what a press does.
NPlate {
  id: root
  property string icon: ""
  property string text: ""
  property string sub: ""
  property string does: ""
  property bool on: false
  width: parent ? parent.width : 0
  height: 48
  colorIdle: on ? Color.over("#1affffff") : "transparent"
  NIcon {
    x: 14
    height: parent.height
    icon: root.icon
    awake: root.hovering
    color: root.on ? Color.accent : Color.text
  }
  NText {
    x: 48
    width: parent.width - 48 - tail.width - 28
    height: parent.height
    text: root.text
    font.weight: root.on ? 700 : 400
  }
  NText {
    id: tail
    anchors.right: parent.right
    anchors.rightMargin: 14
    height: parent.height
    text: root.hovering && root.does !== "" ? root.does : root.sub
    pointSize: Style.fontSizeS
    color: root.hovering && root.does !== "" ? Color.accent : Color.textSecondary
  }
}
