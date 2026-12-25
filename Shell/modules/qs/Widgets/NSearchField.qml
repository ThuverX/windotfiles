import QtQuick 6.10
import QtQuick.Controls.Basic
import qs.Commons

// The pill-shaped search field at the top of Start.
Rectangle {
  id: root
  property alias text: input.text
  property alias placeholder: input.placeholderText
  property alias input: input
  implicitHeight: 36
  radius: height / 2
  color: Color.input
  border.width: 1
  border.color: Color.controlStroke

  NIcon {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    icon: "search"
    pointSize: Style.fontSizeM
    color: Color.textSecondary
  }
  TextField {
    id: input
    anchors.fill: parent
    leftPadding: 42
    rightPadding: 42
    topPadding: 0
    bottomPadding: 0
    verticalAlignment: TextInput.AlignVCenter
    background: null
    color: Color.text
    placeholderTextColor: Color.textSecondary
    selectionColor: Color.accent
    selectedTextColor: Color.accentText
    selectByMouse: true
    font.family: Style.font
    font.pointSize: Style.fontSizeM
  }
  NIconButton {
    anchors.right: parent.right
    anchors.rightMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    baseSize: 24
    iconSize: 7.5
    radius: 12
    icon: "close"
    visible: input.text !== ""
    onClicked: input.clear()
  }
}
