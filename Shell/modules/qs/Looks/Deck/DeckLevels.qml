import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// Volume, and how busy the PC is.
Row {
  id: root
  required property var start
  readonly property int half: 2 * start.unit + start.gutter
  spacing: start.gutter
  DeckTile {
    on: root.start.shown
    order: 4
    width: root.half
    height: 104
    NText {
      x: 14
      y: 6
      text: S.AudioOutput.muted ? "mute" : S.AudioOutput.volume
      family: Look.now.num
      pointSize: 30
    }
    NIconButton {
      anchors.right: parent.right
      anchors.rightMargin: 8
      y: 8
      icon: Controls.volumeIcon
      onClicked: S.AudioOutput.muted = !S.AudioOutput.muted
    }
    NSlider {
      x: 14
      y: 64
      width: parent.width - 28
      from: 0
      to: 100
      value: S.AudioOutput.volume
      onMoved: S.AudioOutput.volume = Math.round(value)
    }
  }
  DeckTile {
    on: root.start.shown
    order: 5
    width: root.half
    height: 104
    S.Cpu {
      id: cpu
    }
    S.Memory {
      id: memory
    }
    NMeter {
      x: 14
      y: 12
      width: parent.width - 28
      text: "Processor"
      value: cpu.percent / 100
    }
    NMeter {
      x: 14
      y: 58
      width: parent.width - 28
      text: "Memory"
      value: memory.percent / 100
    }
  }
}
