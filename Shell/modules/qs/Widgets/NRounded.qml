pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Effects

// Rounds the corners of whatever is inside, pictures included.
Item {
  id: root
  property real radius: 8
  default property alias content: inner.data
  Item {
    id: inner
    anchors.fill: parent
    layer.enabled: true
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: mask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1
    }
  }
  Rectangle {
    id: mask
    anchors.fill: parent
    radius: root.radius
    antialiasing: true
    visible: false
    layer.enabled: true
  }
}
