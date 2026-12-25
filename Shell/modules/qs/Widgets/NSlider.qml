import QtQuick 6.10
import QtQuick.Controls.Basic
import qs.Commons

// The Windows slider: a 4 px track and a round thumb whose dot grows under the pointer and shrinks
// when pressed.
Slider {
  id: root
  property color fillColor: Color.accent
  property var cutoutColor
  property bool snapAlways: true
  property real heightRatio: 0.7
  implicitHeight: 32
  implicitWidth: 200
  padding: 0
  hoverEnabled: true

  background: Rectangle {
    y: (root.height - height) / 2
    width: root.width
    height: 4
    radius: 2
    color: Color.strongStroke
    Rectangle {
      width: root.visualPosition * (root.width - 20) + 10
      height: 4
      radius: 2
      color: root.fillColor
    }
  }
  handle: Rectangle {
    x: root.visualPosition * (root.width - width)
    y: (root.height - height) / 2
    width: 20
    height: 20
    radius: 10
    color: Color.knob
    border.width: 1
    border.color: Color.controlStroke
    Rectangle {
      anchors.centerIn: parent
      width: 12
      height: 12
      radius: 6
      color: root.fillColor
      scale: root.pressed ? 0.83 : root.hovered ? 1.17 : 1
      Behavior on scale {
        NumberAnimation {
          duration: Style.animationNormal
          easing.type: Easing.BezierSpline
          easing.bezierCurve: Style.decelerate
        }
      }
    }
  }
}
