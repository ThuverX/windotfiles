import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A setting: its name, a line about it, and the control on the right.
Item {
  id: root
  property string text: ""
  property string sub: ""
  default property alias control: side.data
  width: parent ? parent.width : 0
  height: 56
  Column {
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width - side.width - 24
    NText {
      width: parent.width
      height: 21
      text: root.text
    }
    NText {
      visible: root.sub !== ""
      width: parent.width
      height: 17
      text: root.sub
      pointSize: Style.fontSizeS
      color: Color.textSecondary
    }
  }
  Item {
    id: side
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: childrenRect.width
    height: childrenRect.height
  }
}
