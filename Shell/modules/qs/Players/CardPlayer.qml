pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Effects
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// The cover as a card you could pick up: it leans towards the pointer, and turns over to the next
// song.
PlayerStyle {
  id: root
  implicitWidth: 340
  implicitHeight: 492

  readonly property string cover: S.Media.thumbnailUrl
  property string front: cover           // what the card shows; the new cover from halfway the turn
  property real turn: 0
  onCoverChanged: if (moving)
    turning.restart()
  else
    front = cover

  SequentialAnimation {
    id: turning
    NumberAnimation {
      target: root
      property: "turn"
      from: 0
      to: 90 * Player.direction
      duration: Style.ms(230)
      easing.type: Easing.InQuad
    }
    ScriptAction {
      script: root.front = root.cover
    }
    NumberAnimation {
      target: root
      property: "turn"
      from: -90 * Player.direction
      to: 0
      duration: Style.ms(420)
      easing.type: Easing.OutCubic
    }
  }
  HoverHandler {
    id: pointer
  }
  // -1 to 1, from the middle of the card
  readonly property bool pointed: pointer.hovered && Style.speed > 0
  property real leanX: pointed ? Math.max(-1, Math.min(1, (pointer.point.position.x - width / 2) / 170)) : 0
  property real leanY: pointed ? Math.max(-1, Math.min(1, (pointer.point.position.y - 170) / 170)) : 0
  Behavior on leanX {
    SmoothedAnimation {
      velocity: -1
      duration: Style.ms(180)
    }
  }
  Behavior on leanY {
    SmoothedAnimation {
      velocity: -1
      duration: Style.ms(180)
    }
  }

  NCoverWash {
    anchors.fill: parent
    dim: 0.42
  }
  Item {
    id: card
    x: 38
    y: 40
    width: 264
    height: 264
    scale: (root.playing ? 1 : 0.92) * (0.7 + 0.3 * root.arrive)
    Behavior on scale {
      enabled: root.arrive === 1
      NumberAnimation {
        duration: Style.ms(320)
        easing.type: Easing.OutCubic
      }
    }
    transform: [
      Rotation {
        origin.x: 132
        origin.y: 132
        axis: Qt.vector3d(0, 1, 0)
        angle: root.turn + root.leanX * 13
      },
      Rotation {
        origin.x: 132
        origin.y: 132
        axis: Qt.vector3d(1, 0, 0)
        angle: -root.leanY * 13
      }
    ]
    RectangularShadow {
      anchors.fill: parent
      offset: Qt.vector2d(-root.leanX * 12, 14 - root.leanY * 8)
      radius: 12
      blur: 34
      color: "#80000000"
    }
    NRounded {
      anchors.fill: parent
      radius: 12
      Rectangle {
        anchors.fill: parent
        color: "#303236"
        NIcon {
          anchors.centerIn: parent
          icon: "music"
          pointSize: 36
          color: "#a0ffffff"
        }
      }
      Image {
        anchors.fill: parent
        source: root.front
        sourceSize: Qt.size(528, 528)
        fillMode: Image.PreserveAspectCrop
      }
      // Light that slides over it as it leans
      Rectangle {
        x: -parent.width * 0.5 + (root.leanX + 1) * parent.width * 0.3 + root.turn * 3
        y: -parent.height * 0.5
        width: parent.width * 0.7
        height: parent.height * 2
        rotation: 24
        opacity: 0.16 + 0.1 * Math.abs(root.leanX) + Math.abs(root.turn) / 300
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0; color: "#00ffffff" }
          GradientStop { position: 0.5; color: "#ffffff" }
          GradientStop { position: 1; color: "#00ffffff" }
        }
      }
    }
  }
  PlayerRow {
    style: root
    x: 24
    y: 334
    width: parent.width - 48
    NTextSlide {
      width: parent.width
      text: S.Media.title
      color: "#ffffff"
      family: Look.now.head
      pointSize: Style.fontSizeXL
      weight: Look.now.strong
      horizontalAlignment: Text.AlignHCenter
    }
    NTextSlide {
      y: 30
      width: parent.width
      text: S.Media.artist
      color: "#d0ffffff"
      horizontalAlignment: Text.AlignHCenter
      delay: 60
    }
  }
  PlayerRow {
    style: root
    x: 24
    y: 402
    width: parent.width - 48
    order: 1
    NSongLine {
      width: parent.width
    }
  }
  PlayerRow {
    style: root
    x: 24
    y: 430
    width: parent.width - 48
    order: 2
    NSongKeys {
      anchors.horizontalCenter: parent.horizontalCenter
      play: 44
      keycaps: Look.now.keycaps
    }
  }
}
