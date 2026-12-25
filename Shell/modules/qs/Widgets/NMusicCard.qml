pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Data

// What is playing, over its own blurred cover. Click the line to jump in the song.
Item {
  id: root
  property real radius: Style.overlay
  property int cover: 72
  property int pad: 14
  property real titleSize: Style.fontSizeL
  property bool keycaps: false           // hardware keys instead of flat buttons
  readonly property bool small: width < 400
  signal hint(string text)
  implicitHeight: cover + 2 * pad
  visible: Player.here

  NRounded {
    anchors.fill: parent
    radius: root.radius
    NCoverWash {
      anchors.fill: parent
    }
  }
  NRounded {
    id: art
    x: root.pad
    y: root.pad
    width: root.cover
    height: root.cover
    radius: Style.control
    NCover {
      anchors.fill: parent
    }
  }
  Item {
    x: art.x + art.width + root.pad
    y: root.pad
    width: root.width - x - root.pad
    height: root.cover
    NTextSlide {
      width: root.small ? parent.width : parent.width - keys.width - 8
      text: S.Media.title
      color: "#ffffff"
      family: Look.now.head
      pointSize: root.titleSize
      weight: Look.now.strong
    }
    NTextSlide {
      y: root.titleSize * 1.75
      width: parent.width - keys.width - 8
      text: S.Media.artist
      pointSize: Style.fontSizeS
      color: "#d0ffffff"
      delay: 50
    }
    NSongKeys {
      id: keys
      keycaps: root.keycaps
      small: root.small
      anchors.right: parent.right
      play: root.small ? 32 : 40
      // In a narrow card the title has the whole width, and the keys are beside the artist.
      y: root.small ? root.titleSize * 1.75 : Math.max(0, (parent.height - 14 - height) / 2 - 2)
      onHint: text => root.hint(text)
    }
    NSongLine {
      anchors.bottom: parent.bottom
      anchors.bottomMargin: -5
      width: parent.width
    }
  }
}
