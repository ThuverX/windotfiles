pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// The cover fills the top and melts into the rest. Expressive: it steps back to a smaller picture
// when you pause.
PlayerStyle {
  id: root
  implicitWidth: 380
  implicitHeight: S.Media.duration > 0 ? 572 : 528

  property real stand: S.Media.playing || !Style.expressive ? 0 : 1    // 0 the cover fills the top, 1 it is a small picture
  Behavior on stand {
    NumberAnimation {
      duration: Style.ms(480)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }

  NCoverWash {
    anchors.fill: parent
    dim: 0.5
  }
  Item {
    id: art
    readonly property real edge: root.stand
    x: edge * 50
    y: edge * 34
    width: root.width - 2 * x
    height: width
    scale: 1.22 - 0.22 * root.arrive
    transformOrigin: Item.Top
    layer.enabled: true
    layer.smooth: true
    layer.effect: ShaderEffect {
      property real radius: art.edge * 12
      property real melt: 1 - art.edge
      property vector2d size: Qt.vector2d(art.width, art.height)
      fragmentShader: "../../../assets/shaders/cover.frag.qsb"
    }
    NCover {
      anchors.fill: parent
      pixels: 640
    }
  }
  PlayerApp {
    x: root.width - width - 10
    y: 10
    opacity: root.arrive
  }

  PlayerRow {
    style: root
    x: 28
    width: root.width - 56
    y: 338
    order: 0
    NTextSlide {
      width: parent.width
      text: S.Media.title
      color: "#ffffff"
      family: Look.now.head
      pointSize: Style.fontSizeXL
      weight: Look.now.strong
    }
    NTextSlide {
      y: 32
      width: parent.width
      text: [S.Media.artist, S.Media.album].filter(t => t).join("  \u00b7  ")
      color: "#d0ffffff"
      delay: 60
    }
  }
  PlayerRow {
    style: root
    x: 28
    width: root.width - 56
    y: 408
    order: 1
    NSongLine {
      width: parent.width
      times: true
    }
  }
  PlayerRow {
    style: root
    x: 28
    width: root.width - 56
    y: root.height - 122
    order: 2
    NSongKeys {
      anchors.horizontalCenter: parent.horizontalCenter
      play: 56
      keycaps: Look.now.keycaps
    }
  }
  PlayerRow {
    style: root
    x: 28
    width: root.width - 56
    y: root.height - 50
    order: 3
    NIconButton {
      x: -8
      icon: Controls.volumeIcon
      colorFg: "#ffffff"
      onClicked: S.AudioOutput.muted = !S.AudioOutput.muted
    }
    NSlider {
      x: 36
      width: parent.width - 36
      fillColor: "#ffffff"
      from: 0
      to: 100
      value: S.AudioOutput.volume
      onMoved: S.AudioOutput.volume = Math.round(value)
    }
  }
}
