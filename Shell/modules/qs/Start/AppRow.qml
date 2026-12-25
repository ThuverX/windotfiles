import QtQuick 6.10
import qs.Commons
import qs.Widgets

// An app in a list: icon and name.
NPlate {
  id: root
  required property var start            // the StartBase it is in
  property var entry: null
  z: held ? 1 : 0
  transform: NShift {
    sorter: root.sorter
    place: root.place
  }
  height: 40
  colorActive: Color.plateHover
  onClicked: start.launch(entry)
  onRightClicked: mouse => start.appMenu(entry, root, mouse)
  EntryIcon {
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    entry: root.entry
    size: 24
  }
  NText {
    x: 48
    width: parent.width - 60
    height: parent.height
    text: root.entry ? root.entry.name : ""
    pointSize: Style.fontSizeS
  }
}
