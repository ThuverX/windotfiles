import QtQuick 6.10
import qs.Commons

// A straight meter with its name and reading.
Item {
  id: root
  property string text: ""
  property string reading: Math.round(value * 100) + "%"
  property real value: 0
  property color fill: value > Settings.warnAt ? Color.error : Color.accent
  implicitHeight: 32
  NText {
    text: root.text
    pointSize: Style.fontSizeS
    color: Color.textSecondary
  }
  NText {
    anchors.right: parent.right
    text: root.reading
    family: Look.now.num
    pointSize: Style.fontSizeS
  }
  Rectangle {
    y: 23
    width: parent.width
    height: 4
    radius: 2
    color: Color.divider
    Rectangle {
      width: parent.width * Math.max(0, Math.min(1, root.value))
      height: 4
      radius: 2
      color: root.fill
      Behavior on width {
        NumberAnimation {
          duration: Style.ms(500)
          easing.type: Easing.OutCubic
        }
      }
    }
  }
}
