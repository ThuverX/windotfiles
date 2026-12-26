pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// Your folders, three to a row.
Grid {
  id: root
  required property var start
  columns: 3
  spacing: start.gutter
  Repeater {
    model: Folders.shown.slice(0, 6)
    DeckTile {
      id: folder
      required property var modelData
      required property int index
      on: root.start.shown
      order: 5 + Math.floor(index / 3)
      width: (root.start.rightWidth - 2 * root.spacing) / 3
      height: 48
      fill: "transparent"
      NPlate {
        id: face
        anchors.fill: parent
        colorIdle: Color.over("#12ffffff")
        colorHover: Color.over("#1fffffff")
        onClicked: Folders.open(folder.modelData)
        onHoveringChanged: root.start.hint = hovering ? "OPEN " + folder.modelData.text.toUpperCase() : ""
        NIcon {
          x: 14
          height: parent.height
          icon: folder.modelData.icon
          awake: face.hovering
          color: Color.accent
        }
        NText {
          x: 44
          height: parent.height
          text: folder.modelData.text
        }
      }
    }
  }
}
