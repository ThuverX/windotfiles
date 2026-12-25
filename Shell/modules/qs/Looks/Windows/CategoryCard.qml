pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// A category of "All": three apps to start straight away, and the rest behind the fourth corner.
Item {
  id: root
  property var group: ({ label: "", apps: [] })
  readonly property bool folded: group.apps.length > 4
  required property var start
  signal opened
  implicitHeight: width + 32

  NBox {
    width: parent.width
    height: width
    Grid {
      id: grid
      readonly property real cell: (parent.width - 24) / 2
      anchors.centerIn: parent
      columns: 2
      Repeater {
        model: root.folded ? 3 : root.group.apps.length
        NPlate {
          id: slot
          required property int index
          readonly property var entry: root.group.apps[index]
          width: grid.cell
          height: grid.cell
          onClicked: root.start.launch(entry)
          onRightClicked: mouse => root.start.appMenu(entry, slot, mouse)
          Image {
            anchors.centerIn: parent
            width: 32
            height: 32
            source: Apps.icon(slot.entry)
            sourceSize: Qt.size(64, 64)
            asynchronous: true
            mipmap: true
          }
        }
      }
      NPlate {
        visible: root.folded
        width: grid.cell
        height: grid.cell
        onClicked: root.opened()
        Grid {
          anchors.centerIn: parent
          columns: 2
          spacing: 6
          Repeater {
            model: root.folded ? Math.min(4, root.group.apps.length - 3) : 0
            Image {
              required property int index
              width: 16
              height: 16
              source: Apps.icon(root.group.apps[index + 3])
              sourceSize: Qt.size(32, 32)
              asynchronous: true
              mipmap: true
            }
          }
        }
      }
    }
  }
  NText {
    y: root.width + 4
    width: parent.width
    height: 20
    horizontalAlignment: Text.AlignHCenter
    text: root.group.label
    pointSize: Style.fontSizeS
  }
}
