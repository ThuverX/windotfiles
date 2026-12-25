pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// Deck's switches as keys with a lamp.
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
      on: root.start.shown
      order: 2 + index
      width: root.start.unit
      height: 72
      fill: "transparent"
      NKeyCap {
        id: key
        width: parent.width
        height: parent.height - 3
        lamp: true
        lit: tile.modelData.on
        tip: tile.modelData.text.toUpperCase() + (lit ? "  ON" : "  OFF")
        onHint: text => root.start.hint = text
        onClicked: Controls.toggle(tile.modelData.id)
        onRightClicked: mouse => root.start.switchMenu(tile.modelData.id, key, mouse)
        NIcon {
          x: 12
          y: 11
          icon: tile.modelData.icon
          pointSize: 14
          awake: key.hovering
          color: key.ink
        }
        NText {
          x: 12
          y: 43
          width: parent.width - 20
          text: tile.modelData.text
          pointSize: Style.fontSizeS
          color: key.ink
        }
      }
    }
  }
}
