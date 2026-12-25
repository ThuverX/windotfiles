import QtQuick 6.10
import qs.Widgets

// Only what you need, and out of the way.
PlayerStyle {
  implicitWidth: 400
  implicitHeight: 128
  NMusicCard {
    anchors.fill: parent
    cover: 100
    radius: 0
  }
}
