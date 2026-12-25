import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// The app the song comes from. A click brings it to the front.
NPlate {
  id: root
  visible: Player.app !== ""
  width: name.implicitWidth + 44
  height: 32
  colorIdle: "#59000000"
  colorHover: "#8c000000"
  colorPressed: "#b3000000"
  onClicked: {
    Player.openApp();
    Panels.closeAll();
  }
  NText {
    id: name
    x: 12
    height: parent.height
    text: Player.app
    pointSize: Style.fontSizeS
    color: "#ffffff"
  }
  NIcon {
    anchors.right: parent.right
    anchors.rightMargin: 10
    height: parent.height
    icon: "new-window"
    pointSize: Style.fontSizeS
    color: "#ffffff"
    awake: root.hovering
  }
}
