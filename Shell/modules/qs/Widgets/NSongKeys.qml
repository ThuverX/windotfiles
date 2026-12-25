pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Data

// Previous, play and next: flat buttons, or key caps in the looks that have those.
Row {
  id: root
  property bool keycaps: false
  property bool small: false
  property int play: 40                  // the size of the middle button
  signal hint(string text)
  spacing: keycaps ? (small ? 5 : 8) : Math.max(0, (play - 40) / 2)

  readonly property var keys: [
    { icon: "media-prev", tip: "PREVIOUS SONG", on: S.Media.canPrevious, run: () => Player.previous() },
    { icon: S.Media.playing ? "media-pause" : "media-play", tip: S.Media.playing ? "PAUSE" : "PLAY", on: true, run: () => S.Media.playPause() },
    { icon: "media-next", tip: "NEXT SONG", on: S.Media.canNext, run: () => Player.next() }
  ]
  Repeater {
    model: 3
    Item {
      id: key
      required property int index
      readonly property var entry: root.keys[index]
      readonly property bool middle: index === 1
      anchors.verticalCenter: parent ? parent.verticalCenter : undefined
      width: root.keycaps ? cap.width : flat.width
      height: root.keycaps ? cap.height : flat.height
      NKeyCap {
        id: cap
        visible: root.keycaps
        width: root.small ? (key.middle ? 36 : 28) : key.middle ? root.play + 16 : root.play + 4
        height: root.small ? 34 : root.play + 4
        iconSize: root.small ? Style.fontSizeM : Style.fontSizeL
        cap: key.middle ? "#e4dfd4" : "#2d3037"
        ink: key.middle ? "#1b1c1f" : "#f3f1ec"
        enabled: key.entry.on
        icon: key.entry.icon
        tip: key.entry.tip
        onHint: text => root.hint(text)
        onClicked: key.entry.run()
      }
      NPlate {
        id: flat
        visible: !root.keycaps
        width: key.middle ? root.play : root.play * 0.8
        height: width
        // Round when it waits, squarer while it plays
        radius: key.middle && S.Media.playing ? width * 0.32 : width / 2
        colorIdle: key.middle ? "#ffffff" : "transparent"
        colorHover: key.middle ? "#e8ffffff" : "#24ffffff"
        colorPressed: key.middle ? "#c0ffffff" : "#18ffffff"
        enabled: key.entry.on
        scale: pressed ? 0.94 : 1
        onClicked: key.entry.run()
        Behavior on radius {
          NumberAnimation {
            duration: Style.ms(260)
            easing.type: Easing.OutCubic
          }
        }
        Behavior on scale {
          NumberAnimation {
            duration: Style.ms(110)
            easing.type: Easing.OutCubic
          }
        }
        NIcon {
          anchors.centerIn: parent
          icon: key.entry.icon
          awake: flat.hovering
          pointSize: key.middle ? root.play * 0.3 : root.play * 0.26
          color: key.middle ? "#101010" : "#ffffff"
        }
      }
    }
  }
}
