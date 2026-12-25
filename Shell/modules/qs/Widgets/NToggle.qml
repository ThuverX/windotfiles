import QtQuick 6.10
import qs.Commons

// The Windows switch, 40 by 20, with a knob that swells on hover and stretches while pressed.
Item {
  id: root
  property bool checked: false
  property string label: ""
  signal toggled(bool checked)
  implicitWidth: 40 + (label === "" ? 0 : text.implicitWidth + 12)
  implicitHeight: 20
  opacity: enabled ? 1 : 0.4

  Rectangle {
    id: track
    width: 40
    height: 20
    radius: 10
    color: root.checked ? Color.accent : mouse.containsMouse ? Color.controlHover : Color.input
    border.width: 1
    border.color: root.checked ? Color.accent : Color.strongStroke
    Rectangle {
      y: (parent.height - height) / 2
      height: mouse.containsMouse ? 14 : 12
      width: mouse.pressed ? 17 : height
      radius: height / 2
      x: root.checked ? parent.width - width - (mouse.containsMouse ? 3 : 4) : (mouse.containsMouse ? 3 : 4)
      color: root.checked ? Color.accentText : Color.textSecondary
      Behavior on x {
        NumberAnimation {
          duration: Style.animationNormal
          easing.type: Easing.OutCubic
        }
      }
      Behavior on width {
        NumberAnimation {
          duration: Style.animationFast
        }
      }
    }
  }
  NText {
    id: text
    x: 52
    height: 20
    text: root.label
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    onClicked: root.toggled(!root.checked)
  }
}
