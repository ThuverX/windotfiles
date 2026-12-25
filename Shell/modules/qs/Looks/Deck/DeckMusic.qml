import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

// The song, or today's date when nothing plays.
DeckTile {
  id: root
  required property var start
  property alias keycaps: card.keycaps
  on: start.shown
  order: 1
  width: start.rightWidth
  height: start.unit + 8
  NMusicCard {
    id: card
    anchors.fill: parent
    radius: Style.control
    cover: root.height - 28
    onHint: text => root.start.hint = text
  }
  Item {
    visible: !Player.here
    anchors.fill: parent
    NText {
      x: 18
      y: 14
      text: new Date().toLocaleDateString(Qt.locale(), "dddd").toLowerCase()
      family: Look.now.head
      pointSize: 27
    }
    NText {
      x: 18
      y: 66
      text: new Date().toLocaleDateString(Qt.locale(), "d MMMM yyyy")
      color: Color.textSecondary
    }
  }
}
