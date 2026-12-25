pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// The files you opened last, as many as there is room for.
NReveal {
  id: root
  required property var start
  property real room: 180                // how high it may get
  property real topPadding: 0
  readonly property int rowHeight: 36
  on: start.shown
  order: 7
  dx: -26
  dy: 0
  width: start.rightWidth
  Column {
    visible: Recent.files.length > 0
    y: root.topPadding
    width: root.width
    NText {
      x: 4
      height: root.rowHeight
      text: "recent"
      family: Look.now.head
      pointSize: 15
    }
    Repeater {
      model: Recent.files.slice(0, Math.max(0, Math.min(4, Math.floor(root.room / root.rowHeight) - 1)))
      NPlate {
        id: row
        required property var modelData
        width: parent.width
        height: root.rowHeight
        onClicked: root.start.openFile(modelData)
        onHoveringChanged: root.start.hint = hovering ? modelData.path : ""
        NIcon {
          x: 8
          height: parent.height
          icon: Recent.icon(row.modelData.name)
          pointSize: Style.fontSizeM
          color: Color.textSecondary
        }
        NText {
          x: 38
          width: parent.width - 140
          height: parent.height
          text: row.modelData.name
          pointSize: Style.fontSizeS
          elide: Text.ElideMiddle
        }
        NText {
          anchors.right: parent.right
          anchors.rightMargin: 8
          height: parent.height
          text: Recent.ago(row.modelData.time)
          pointSize: Style.fontSizeS
          color: Color.textTertiary
        }
      }
    }
  }
}
