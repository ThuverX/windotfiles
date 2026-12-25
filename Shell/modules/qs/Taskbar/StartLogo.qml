pragma ComponentBehavior: Bound
import QtQuick 6.10

// The Start button's four panes, from the start12 port (MIT).
Item {
  id: root
  property int size: 24
  readonly property real pane: (size - 2) / 2
  implicitWidth: size
  implicitHeight: size
  Repeater {
    model: 4
    Rectangle {
      required property int index
      x: (index % 2) * (root.pane + 2)
      y: Math.floor(index / 2) * (root.pane + 2)
      width: root.pane
      height: root.pane
      radius: 1
      gradient: Gradient {
        GradientStop {
          position: 0
          color: "#5cc8ff"
        }
        GradientStop {
          position: 1
          color: "#1485f0"
        }
      }
    }
  }
}
