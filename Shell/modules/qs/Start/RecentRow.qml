import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

NPlate {
  id: root
  property var file: ({})
  height: 56
  Rectangle {
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    width: 32
    height: 32
    radius: Style.control
    color: Color.control
    NIcon {
      anchors.centerIn: parent
      icon: Recent.icon(root.file.name ?? "")
    }
  }
  NText {
    x: 56
    y: 10
    width: parent.width - 68
    height: 18
    text: root.file.name ?? ""
    pointSize: Style.fontSizeS
    elide: Text.ElideMiddle
  }
  NText {
    x: 56
    y: 28
    width: parent.width - 68
    height: 18
    text: Recent.ago(root.file.time ?? 0)
    pointSize: Style.fontSizeS
    color: Color.textSecondary
  }
}
