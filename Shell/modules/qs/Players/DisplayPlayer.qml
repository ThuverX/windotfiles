pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets

// The front of a hi-fi set: the title runs over a display of dots, with real keys and a fader. Paused,
// the time blinks.
PlayerStyle {
  id: root
  implicitWidth: 500
  implicitHeight: 268
  readonly property color ink: Color.lcd

  Rectangle {
    anchors.fill: parent
    color: "#1b1c1f"
  }
  Rectangle {
    id: screen
    x: 20
    y: 20
    width: parent.width - 40
    height: 138
    radius: 6
    color: "#0d120b"

    // 110 by 17 dots; the text is drawn that small and the shader makes a dot of every pixel.
    Item {
      id: small
      width: 110
      height: 17
      visible: false
      clip: true
      layer.enabled: true
      layer.smooth: false
      layer.textureSize: Qt.size(110, 17)
      Text {
        id: words
        readonly property bool runs: implicitWidth > small.width
        property real shift: 0
        readonly property bool go: runs && root.moving
        x: Math.round(runs ? -shift : 0)
        y: Math.round((17 - height) / 2)
        text: S.Media.title + (S.Media.artist ? "  \u2013  " + S.Media.artist : "") + "      "
        textFormat: Text.PlainText
        font.family: "Segoe UI"
        font.weight: 600
        font.pixelSize: 14
        renderType: Text.NativeRendering
        color: "#ffffff"
        // An animation keeps the width it started with, so it starts again for another text.
        onGoChanged: start()
        onImplicitWidthChanged: start()
        Component.onCompleted: start()
        function start(): void {
          running.stop();
          shift = 0;
          if (go) {
            running.to = implicitWidth;
            running.duration = implicitWidth * 42;
            running.start();
          }
        }
        NumberAnimation {
          id: running
          target: words
          property: "shift"
          loops: Animation.Infinite
          from: 0
        }
      }
      Text {
        visible: words.runs
        x: words.x + Math.round(words.implicitWidth)
        y: words.y
        text: words.text
        textFormat: Text.PlainText
        font: words.font
        renderType: Text.NativeRendering
        color: "#ffffff"
      }
    }
    ShaderEffect {
      x: 10
      y: 12
      width: 440
      height: 68
      property var source: small
      property vector2d dots: Qt.vector2d(110, 17)
      property color ink: root.ink
      property real on: Math.min(1, root.arrive * 1.5)
      fragmentShader: "../../../assets/shaders/dots.frag.qsb"
    }
    NText {
      id: time
      x: 12
      y: 88
      height: 22
      text: Format.duration(S.Media.position)
      family: "Shell Mono"
      pointSize: 13
      color: root.ink
      opacity: root.playing || !root.moving || blink.on ? 1 : 0.15
      Timer {
        id: blink
        property bool on: true
        running: !root.playing && root.moving
        interval: 600
        repeat: true
        onTriggered: on = !on
      }
    }
    NText {
      anchors.horizontalCenter: parent.horizontalCenter
      y: 88
      height: 22
      text: root.playing ? "PLAY" : "PAUSE"
      family: "Shell Mono"
      pointSize: Style.fontSizeS
      color: Color.lcdDim
    }
    NText {
      anchors.right: parent.right
      anchors.rightMargin: 12
      y: 88
      height: 22
      text: S.AudioOutput.muted ? "MUTED" : "VOL " + S.AudioOutput.volume
      family: "Shell Mono"
      pointSize: Style.fontSizeS
      color: Color.lcdDim
    }
    // Where the song is, in blocks
    NSegmentBar {
      id: blocks
      visible: S.Media.duration > 0
      x: 12
      y: 118
      count: 62
      blockWidth: 5
      blockHeight: 9
      value: seek.pressed ? seek.mouseX / seek.width : root.part
      ink: root.ink
    }
    MouseArea {
      id: seek
      enabled: S.Media.duration > 0
      anchors.fill: blocks
      anchors.margins: -5
      onReleased: S.Media.seek(Math.max(0, Math.min(1, mouseX / width)) * S.Media.duration)
    }
  }
  PlayerRow {
    style: root
    x: 20
    y: 176
    width: parent.width - 40
    NSongKeys {
      keycaps: true
      play: 60
    }
    NFader {
      x: 236
      y: 12
      width: parent.width - x
      tint: root.ink
      value: S.AudioOutput.volume / 100
      onMoved: value => S.AudioOutput.volume = Math.round(value * 100)
    }
  }
}
