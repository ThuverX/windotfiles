import QtQuick 6.10
import qs.Commons
import qs.Widgets

// The mark on an app that wants you: a number, or only a dot when nobody knows how many.
Rectangle {
  id: root
  property int count: 0
  property bool dot: false
  readonly property bool on: count > 0 || dot
  width: count > 0 ? Math.max(height, number.implicitWidth + 7) : height
  height: count > 0 ? 15 : 9
  radius: height / 2
  color: Color.attention
  visible: scale > 0
  scale: on ? 1 : 0
  Behavior on scale {
    NumberAnimation {
      duration: Style.ms(180)
      easing.type: Easing.OutCubic
    }
  }
  NText {
    id: number
    anchors.centerIn: parent
    visible: root.count > 0
    text: root.count > 99 ? "99+" : root.count
    pointSize: 7.5
    font.weight: 700
    color: "#ffffff"
  }
}
