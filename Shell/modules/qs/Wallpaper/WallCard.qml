pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// A wallpaper on the shelf. The chosen one plays, if it is a moving one with a moving preview.
Item {
  id: root
  property var wall: null
  property bool chosen: false
  property real dim: 0                   // 0 to 1, how much it steps back
  property real ring: 0                  // 0 to 1, how much of the frame around the chosen one shows
  property size full: Qt.size(width, height)  // the picture's size; a narrow card shows its middle
  readonly property bool plays: chosen && wall !== null && wall.moving && /\.gif$/i.test(wall.picture)
  signal clicked

  Rectangle {
    anchors.fill: parent
    anchors.margins: -3
    radius: 12
    color: Color.accent
    opacity: root.ring
    visible: opacity > 0
  }
  NRounded {
    anchors.fill: parent
    radius: 10
    Rectangle {
      anchors.fill: parent
      color: "#1c1f28"
    }
    NText {
      visible: root.wall !== null && root.wall.picture === ""
      anchors.centerIn: parent
      width: parent.width - 16
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      maximumLineCount: 3
      text: root.wall ? root.wall.name : ""
      pointSize: Style.fontSizeS
      color: Color.textSecondary
    }
    Image {
      id: still
      anchors.centerIn: parent
      width: root.full.width
      height: root.full.height
      source: root.wall ? Walls.thumb(root.wall, 480) : ""
      asynchronous: true
      fillMode: Image.PreserveAspectCrop
    }
    Loader {
      anchors.fill: still
      active: root.plays
      sourceComponent: AnimatedImage {
        source: Walls.url(root.wall.picture)
        playing: visible                 // or it goes on while the picker is closed
        cache: false
        fillMode: Image.PreserveAspectCrop
      }
    }
    Rectangle {
      anchors.fill: parent
      color: "#000000"
      opacity: over.containsMouse ? 0 : root.dim
      Behavior on opacity {
        NumberAnimation {
          duration: Style.ms(120)
        }
      }
    }
    // The sign of a moving one
    Rectangle {
      visible: root.wall !== null && root.wall.moving
      x: 8
      y: parent.height - height - 8
      width: 20
      height: 20
      radius: 10
      color: "#a0000000"
      NIcon {
        anchors.centerIn: parent
        icon: "media-play"
        pointSize: 6.75
        color: "#ffffff"
      }
    }
  }
  MouseArea {
    id: over
    anchors.fill: parent
    hoverEnabled: true
    onClicked: root.clicked()
  }
}
