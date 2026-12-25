import QtQuick 6.10
import qs.Commons
import qs.Widgets

// An app as a tile: 96 by 84, a 32 px icon, up to two lines of name.
NPlate {
  id: root
  required property var start            // the StartBase it is in
  property var entry: null
  z: held ? 1 : 0
  transform: NShift {
    sorter: root.sorter
    place: root.place
  }
  width: 96
  height: 84
  onClicked: start.launch(entry)
  onRightClicked: mouse => start.appMenu(entry, root, mouse)
  EntryIcon {
    anchors.horizontalCenter: parent.horizontalCenter
    y: 12
    entry: root.entry
    scale: root.pressed ? 0.85 : 1
    Behavior on scale {
      NumberAnimation {
        duration: Style.animationNormal
        easing.type: Easing.OutCubic
      }
    }
  }
  NText {
    x: 4
    y: 48
    width: parent.width - 8
    height: 32 * Math.max(1, Settings.textScale * 1.02)
    text: root.entry ? root.entry.name : ""
    pointSize: Style.fontSizeS
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignTop
    wrapMode: Text.WordWrap
    maximumLineCount: 2
    lineHeight: 0.95
  }
}
