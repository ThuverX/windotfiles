import QtQuick 6.10
import qs.Commons
import qs.Widgets

Item {
  id: root
  property string text: ""
  property string action: ""
  property string actionIcon: ""
  signal clicked
  width: parent.width
  height: 40
  NText {
    x: 48
    height: 32
    text: root.text
    font.weight: Style.fontWeightSemiBold
  }
  NButton {
    anchors.right: parent.right
    anchors.rightMargin: 48
    y: 4
    implicitHeight: 24
    fontSize: Style.fontSizeS
    visible: root.action !== ""
    text: root.action
    trailingIcon: root.actionIcon
    onClicked: root.clicked()
  }
}
