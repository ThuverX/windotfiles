pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// A level made of little blocks, as on a display.
Row {
  id: root
  property int count: 14
  property real value: 0                 // 0 to 1
  property real blockWidth: 4
  property int blockHeight: 7
  property color ink: Color.lcd
  property color off: "#26331b"
  spacing: 2
  Repeater {
    model: root.count
    Rectangle {
      required property int index
      width: root.blockWidth
      height: root.blockHeight
      color: index < root.value * root.count ? root.ink : root.off
    }
  }
}
