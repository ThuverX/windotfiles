pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// Network, Bluetooth, quiet and microphone, filled when on.
Row {
  id: root
  required property var start
  spacing: start.gutter
  Repeater {
    model: Controls.toggles
    DeckTile {
      id: tile
      required property var modelData
      required property int index
      readonly property bool lit: modelData.on
      on: root.start.shown
      order: 2 + index
      width: root.start.unit
      height: 88
      fill: "transparent"
      NPlate {
        id: face
        anchors.fill: parent
        radius: Style.control
        colorIdle: tile.lit ? Color.accent : Color.over("#12ffffff")
        colorHover: tile.lit ? Qt.lighter(Color.accent, 1.12) : Color.over("#1fffffff")
        colorPressed: tile.lit ? Qt.darker(Color.accent, 1.15) : Color.over("#0dffffff")
        onClicked: Controls.toggle(tile.modelData.id)
        onRightClicked: mouse => root.start.switchMenu(tile.modelData.id, face, mouse)
        NIcon {
          x: 12
          y: 12
          icon: tile.modelData.icon
          pointSize: 15
          awake: face.hovering
          color: tile.lit ? Color.accentText : Color.text
        }
        NText {
          x: 12
          y: 60
          width: parent.width - 20
          text: tile.modelData.text
          pointSize: Style.fontSizeS
          color: tile.lit ? Color.accentText : Color.text
        }
      }
    }
  }
}
