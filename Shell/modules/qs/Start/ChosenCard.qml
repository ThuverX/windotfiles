import QtQuick 6.10
import qs.Commons
import qs.Widgets

// The result Enter would open, large, with what else you can do with it.
Item {
  id: root
  required property var start
  readonly property var entry: start.chosen
  readonly property var actions: start.actions(entry)
  EntryIcon {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height / 2 - 120
    size: 88
    entry: root.entry
    glyphSize: 48
    color: Color.accent
  }
  NText {
    y: parent.height / 2 - 14
    width: parent.width
    horizontalAlignment: Text.AlignHCenter
    text: root.entry ? root.entry.name : ""
    family: Look.now.head
    pointSize: Style.fontSizeXXL
    font.weight: Look.now.strong
  }
  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height / 2 + 44
    spacing: 8
    Repeater {
      // One action needs no button: that is Enter
      model: root.actions.length > 1 ? root.actions : []
      NButton {
        required property var modelData
        text: modelData.short
        icon: modelData.icon
        fontSize: Style.fontSizeS
        onClicked: modelData.run()
      }
    }
  }
}
