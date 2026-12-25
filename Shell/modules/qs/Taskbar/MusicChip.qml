import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// What is playing, on the bar: click for the player, scroll for volume, middle-click to pause. The
// line at the bottom is how far the song is.
NPlate {
  id: root
  property var bar: null
  property int most: 130
  readonly property bool twoLines: Style.taskbar >= 40 && Look.bar.bar >= 44
  readonly property int textWidth: Math.min(most, Math.ceil(Math.max(title.textWidth, twoLines ? artist.textWidth : 0)))
  readonly property int art: Math.min(32, Style.taskbarButton - 10)
  visible: Player.here
  width: art + 10 + (textWidth > 0 ? textWidth + 10 : 0) + 4
  height: Style.taskbarButton
  active: Panels.open === "music"
  colorHover: Color.plateHover
  colorPressed: Color.platePressed
  onClicked: {
    Panels.musicAt = bar.centreOf(root);
    Panels.toggle("music", bar.screen);
  }
  onMiddleClicked: S.Media.playPause()
  onWheel: delta => Controls.nudgeVolume(delta)
  NRounded {
    x: 6
    anchors.verticalCenter: parent.verticalCenter
    width: root.art
    height: root.art
    radius: 5
    opacity: S.Media.playing ? 1 : 0.55
    Behavior on opacity {
      NumberAnimation {
        duration: Style.ms(200)
      }
    }
    NCover {
      anchors.fill: parent
      pixels: 96
    }
  }
  Item {
    visible: root.textWidth > 0
    x: root.art + 14
    anchors.verticalCenter: parent.verticalCenter
    width: root.textWidth
    height: root.twoLines ? 31 : 16
    clip: true
    NTextSlide {
      id: title
      width: parent.width
      height: 16
      text: S.Media.title
      pointSize: Style.fontSizeS
      distance: 16
    }
    NTextSlide {
      id: artist
      y: 16
      width: parent.width
      height: 15
      visible: root.twoLines
      text: S.Media.artist
      pointSize: Style.fontSizeXS
      color: Color.textSecondary
      distance: 16
      delay: 40
    }
  }
  Rectangle {
    visible: S.Media.duration > 0
    x: 6
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 1
    width: (parent.width - 12) * Math.min(1, S.Media.position / Math.max(1, S.Media.duration))
    height: 2
    radius: 1
    color: Color.accent
    opacity: S.Media.playing ? 0.9 : 0.35
  }
}
