import QtQuick 6.10
import qs.Commons

// The standard Windows button; `accent` fills it with your accent colour.
NPlate {
  id: root
  property string text: ""
  property string icon: ""
  property string trailingIcon: ""
  property bool accent: false
  property real fontSize: Style.fontSizeM
  readonly property color ink: accent ? Color.accentText : Color.text

  colorIdle: accent ? Color.accent : Color.control
  colorHover: accent ? Qt.alpha(Color.accent, 0.9) : Color.controlHover
  colorPressed: accent ? Qt.alpha(Color.accent, 0.8) : Color.controlPressed
  stroke: accent ? "transparent" : Color.controlStroke
  implicitWidth: row.implicitWidth + 22
  implicitHeight: 32

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 8
    NIcon {
      anchors.verticalCenter: parent.verticalCenter
      icon: root.icon
      pointSize: root.fontSize
      color: root.ink
    }
    NText {
      anchors.verticalCenter: parent.verticalCenter
      visible: text !== ""
      text: root.text
      pointSize: root.fontSize
      color: root.ink
    }
    NIcon {
      anchors.verticalCenter: parent.verticalCenter
      icon: root.trailingIcon
      pointSize: 6
      color: root.ink
    }
  }
}
