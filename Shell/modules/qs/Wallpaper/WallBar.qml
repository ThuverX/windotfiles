pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// The row under the shelf: what you are looking at on the left, which ones to show in the middle, and
// what to do on the right.
Item {
  id: root
  property var wall: null
  property int number: 0
  property int count: 0
  property string query: ""
  property string kind: "all"            // "all", "pictures" or "moving"
  property bool expanded: false
  property bool roomForMore: false       // whether there is a second row to open
  signal kindPicked(string kind)
  signal queryCleared
  signal expand
  signal folder
  signal shuffle
  signal keep
  height: 60

  Column {
    x: 48
    width: middle.x - x - 24
    NText {
      width: parent.width
      height: 34
      text: root.wall ? root.wall.name : root.query !== "" ? "Nothing called that" : "No wallpapers here"
      family: Look.now.head
      pointSize: 17
      font.weight: Look.now.strong
    }
    NText {
      width: parent.width
      height: 20
      text: !root.wall ? "" : root.number + " of " + root.count + (Walls.isNow(root.wall) ? "  \u2013  the one you have" : root.wall.moving ? "  \u2013  moves once you keep it" : "")
      pointSize: Style.fontSizeS
      color: Color.textSecondary
    }
  }

  Row {
    id: middle
    x: Math.round(parent.width / 2 - more.x - more.width / 2)   // the arrow stands in the very middle
    y: 8
    spacing: 12
    NSegments {
      visible: Engine.items.length > 0
      implicitHeight: 38
      model: [{ text: "All", value: "all" }, { text: "Pictures", value: "pictures" }, { text: "Wallpaper Engine", value: "moving" }]
      value: root.kind
      onPicked: value => root.kindPicked(value)
    }
    NPlate {
      id: more
      width: 56
      height: 38
      enabled: root.roomForMore || root.expanded
      colorIdle: Color.over("#24ffffff")
      colorHover: Color.over("#38ffffff")
      onClicked: root.expand()
      NIcon {
        anchors.centerIn: parent
        icon: "chevron-down"
        pointSize: Style.fontSizeM
        rotation: root.expanded ? 180 : 0
        Behavior on rotation {
          NumberAnimation {
            duration: Style.ms(240)
            easing.type: Easing.OutCubic
          }
        }
      }
    }
    // Typing anywhere fills it, so it is a display rather than a field
    Rectangle {
      width: 240
      height: 38
      radius: Style.control + 2
      color: Color.over("#24ffffff")
      NIcon {
        x: 12
        height: parent.height
        icon: "search"
        color: Color.textSecondary
      }
      NText {
        x: 40
        width: parent.width - 74
        height: parent.height
        text: root.query === "" ? "Type to find" : root.query
        elide: Text.ElideLeft
        color: root.query === "" ? Color.textSecondary : Color.text
      }
      NIconButton {
        visible: root.query !== ""
        anchors.right: parent.right
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter
        baseSize: 28
        iconSize: 7.5
        icon: "close"
        onClicked: root.queryCleared()
      }
    }
  }

  Row {
    anchors.right: parent.right
    anchors.rightMargin: 48
    y: 8
    spacing: 8
    NButton {
      height: 38
      text: "Folder"
      icon: "folder-open"
      onClicked: root.folder()
    }
    NButton {
      height: 38
      text: "Shuffle"
      icon: "refresh"
      enabled: root.count > 1
      onClicked: root.shuffle()
    }
    NButton {
      height: 38
      accent: true
      enabled: root.wall !== null
      text: root.wall && Walls.isNow(root.wall) ? "Done" : "Keep this one"
      icon: "check"
      onClicked: root.keep()
    }
  }
}
