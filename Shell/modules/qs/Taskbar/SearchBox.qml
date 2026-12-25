import QtQuick 6.10
import qs.Commons
import qs.Widgets

// The search pill. It opens Start with the cursor in its search field.
NPlate {
  id: root
  property var bar: null
  width: 220
  height: 34
  radius: 17
  colorIdle: Color.dark ? "#0fffffff" : "#b3ffffff"
  colorHover: Color.dark ? "#1affffff" : "#e6ffffff"
  colorPressed: Color.dark ? "#0affffff" : "#80ffffff"
  stroke: Color.plateStroke
  acceptedButtons: Qt.LeftButton
  onClicked: Panels.toggle("start", bar.screen)
  NIcon {
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    icon: "search"
    color: Color.text
  }
  NText {
    x: 38
    anchors.verticalCenter: parent.verticalCenter
    text: "Search"
    color: Color.textSecondary
  }
}
