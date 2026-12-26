pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Data
import qs.Widgets

// Like the lock screen: your wallpaper with nothing over it, the time low on the left, and plain words on the right.
Item {
  id: root
  required property var menu
  readonly property var order: [2, 0, 1, 3, 4]
  // A moving wallpaper has no large picture. Then it is the blurred desktop.
  readonly property string wall: Engine.showing ? "" : Walls.url(S.Wallpapers.current)
  property date now: new Date()
  Timer {
    interval: 1000
    repeat: true
    running: root.menu.visible
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }
  Item {
    anchors.fill: parent
    anchors.margins: -root.menu.bleed
    opacity: root.menu.up
    clip: true
    Image {
      anchors.fill: parent
      source: root.menu.visible || root.menu.up > 0 ? root.wall : ""
      sourceSize.width: root.menu.wide
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      scale: 1.08 - 0.08 * root.menu.up
    }
    Rectangle {
      id: shade
      anchors.fill: parent
      property color low: root.menu.danger ? "#e0300a10" : "#c0000000"
      Behavior on low {
        ColorAnimation {
          duration: Style.animationNormal
        }
      }
      gradient: Gradient {
        GradientStop {
          position: 0.2
          color: Qt.alpha(shade.low, 0)
        }
        GradientStop {
          position: 0.62
          color: Qt.alpha(shade.low, shade.low.a * 0.85)
        }
        GradientStop {
          position: 1
          color: shade.low
        }
      }
    }
  }
  Column {
    x: 72
    y: parent.height - height - 64 + 60 * (1 - root.menu.up)
    opacity: root.menu.up
    NText {
      height: 170
      text: Format.time(root.now, false)
      family: Look.now.head
      font.weight: Look.now.strong
      pointSize: 104
      color: "#ffffff"
    }
    NText {
      height: 44
      text: root.now.toLocaleDateString(Qt.locale(), Locale.LongFormat)
      pointSize: 18
      color: "#ffffff"
    }
    NText {
      height: 36
      text: root.menu.windows > 0 ? root.menu.stillOpen : "Nothing is open any more"
      pointSize: Style.fontSizeL
      color: "#ffffff"
      opacity: root.menu.danger ? 1 : 0.65
    }
  }
  Column {
    x: parent.width - width - 72
    y: parent.height - height - 64
    Repeater {
      model: root.order
      PowerTile {
        id: tile
        required property int modelData
        index: modelData
        menu: root.menu
        width: 320
        height: 60
        colorIdle: "transparent"
        colorPressed: "transparent"
        transform: Translate {
          x: 60 * (1 - tile.come)
        }
        NText {
          width: parent.width
          height: parent.height
          horizontalAlignment: Text.AlignRight
          text: tile.action.text
          family: Look.now.head
          font.weight: Look.now.strong
          pointSize: 24
          color: "#ffffff"
          opacity: tile.chosen ? 1 : 0.55
          Behavior on opacity {
            NumberAnimation {
              duration: Style.animationFast
            }
          }
        }
      }
    }
  }
}
