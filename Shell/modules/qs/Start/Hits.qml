pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// Search results as plain rows, the first one ready for Enter. How many is up to `room` of the StartBase.
Item {
  id: root
  required property var start
  property int rowHeight: 48
  readonly property int count: start.hits.length
  implicitHeight: Math.max(1, count) * rowHeight
  NText {
    visible: root.start.searching && root.count === 0
    height: root.rowHeight
    x: 12
    text: "Nothing found for \u201c" + root.start.query + "\u201d"
    color: Color.textSecondary
  }
  Repeater {
    model: root.count
    NPlate {
      id: row
      required property int index
      readonly property var entry: root.start.hits[index] ?? null
      readonly property bool app: Apps.isApp(entry)
      y: index * root.rowHeight
      width: root.width
      height: root.rowHeight
      active: root.start.current === index
      onClicked: root.start.launch(entry)
      onRightClicked: mouse => root.start.appMenu(entry, row, mouse)
      EntryIcon {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        size: 28
        entry: row.entry
        awake: row.active
        color: row.entry?.suggested ? Color.textSecondary : Color.accent
      }
      NText {
        x: 54
        width: parent.width - x - 16 - (says.visible ? says.width + 12 : 0)
        height: parent.height
        text: row.entry ? row.entry.name : ""
      }
      NText {
        id: says
        visible: row.active || (!row.app && !row.entry?.suggested)
        anchors.right: parent.right
        anchors.rightMargin: 16
        height: parent.height
        text: row.app || row.entry?.suggested ? "Enter" : row.entry ? row.entry.kind : ""
        pointSize: Style.fontSizeS
        color: Color.textTertiary
      }
    }
  }
}
