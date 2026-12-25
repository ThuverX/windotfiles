import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// Volume: the number to read, the fader to move, the key to mute.
DeckTile {
  id: root
  required property var start
  readonly property bool muted: S.AudioOutput.muted
  on: start.shown
  order: 4
  width: start.rightWidth
  height: 72
  NText {
    x: 16
    width: 70
    height: parent.height
    text: root.muted ? "mute" : S.AudioOutput.volume
    family: Look.now.num
    pointSize: 30
    color: root.muted ? Color.textTertiary : Color.text
  }
  NFader {
    x: 86
    y: 14
    width: parent.width - 86 - 72
    height: 40
    tint: root.muted ? "#5a5d64" : Color.accent
    value: S.AudioOutput.volume / 100
    onMoved: value => {
      S.AudioOutput.volume = Math.round(value * 100);
      S.AudioOutput.muted = false;
    }
    onHoveringChanged: root.start.hint = hovering ? "VOLUME   CLICK, DRAG OR SCROLL" : ""
  }
  NKeyCap {
    x: parent.width - 60
    y: 14
    width: 46
    height: 42
    icon: Controls.volumeIcon
    tip: root.muted ? "SOUND ON" : "MUTE"
    onHint: text => root.start.hint = text
    onClicked: S.AudioOutput.muted = !root.muted
  }
}
