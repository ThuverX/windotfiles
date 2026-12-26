pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// A few choices side by side, one of them filled. `model` is [{ text, value }].
Rectangle {
  id: root
  property var model: []
  property var value: null
  signal picked(var value)
  implicitWidth: row.width + 6
  implicitHeight: 34
  radius: Style.control + 2
  color: Color.over("#14ffffff")
  opacity: enabled ? 1 : 0.4
  Row {
    id: row
    x: 3
    y: 3
    Repeater {
      model: root.model.length
      NPlate {
        id: part
        required property int index
        readonly property var info: root.model[index]
        readonly property bool here: info.value === root.value
        width: label.implicitWidth + 28
        height: 28
        opacity: 1
        colorIdle: here ? Color.accent : "transparent"
        colorHover: here ? Color.accent : Color.subtleHover
        onClicked: root.picked(info.value)
        NText {
          id: label
          anchors.centerIn: parent
          text: part.info.text
          pointSize: Style.fontSizeS
          color: part.here ? Color.accentText : Color.text
        }
      }
    }
  }
}
