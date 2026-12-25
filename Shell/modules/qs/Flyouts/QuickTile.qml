import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A quick settings button: 96 by 48 with the label below, filled with the accent colour when on.
Item {
  id: root
  property string icon: ""
  property string text: ""
  property bool on: false
  signal clicked
  signal rightClicked(var mouse)
  width: 96
  height: 84

  NKeyCap {
    id: key
    visible: Look.tray.trayKeys
    width: parent.width
    height: 45
    lamp: true
    lit: root.on
    icon: root.icon
    onClicked: root.clicked()
    onRightClicked: mouse => root.rightClicked(mouse)
  }
  NPlate {
    visible: !Look.tray.trayKeys
    width: parent.width
    height: 48
    colorIdle: root.on ? Color.accent : Color.control
    colorHover: root.on ? Qt.alpha(Color.accent, 0.9) : Color.controlHover
    colorPressed: root.on ? Qt.alpha(Color.accent, 0.8) : Color.controlPressed
    stroke: root.on ? "transparent" : Color.controlStroke
    onClicked: root.clicked()
    onRightClicked: mouse => root.rightClicked(mouse)
    id: plate
    NIcon {
      awake: plate.hovering
      anchors.centerIn: parent
      icon: root.icon
      color: root.on ? Color.accentText : Color.text
    }
  }
  NText {
    y: 54
    width: parent.width
    text: root.text
    pointSize: Style.fontSizeS
    horizontalAlignment: Text.AlignHCenter
  }
}
