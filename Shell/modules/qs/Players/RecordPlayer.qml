pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets

// A record that comes out of its sleeve to play, turning at 33 rpm. Paused, it slows down and goes
// back in; another song puts it away first.
PlayerStyle {
  id: root
  implicitWidth: 460
  implicitHeight: S.Media.duration > 0 ? 432 : 392

  readonly property string cover: S.Media.thumbnailUrl
  property string sleeve: cover
  property bool changing: false
  property real out: playing && !changing ? 1 : 0.16
  Behavior on out {
    NumberAnimation {
      duration: Style.ms(root.changing ? 240 : 620)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  onCoverChanged: {
    if (!moving) {
      sleeve = cover;
      return;
    }
    changing = true;
    away.restart();
  }
  SequentialAnimation {
    id: away
    PauseAnimation {
      duration: Style.ms(230)
    }
    ScriptAction {
      script: {
        root.sleeve = root.cover;
        root.changing = false;
      }
    }
  }
  PlayerMotor {
    id: motor
    style: root
  }

  NCoverWash {
    anchors.fill: parent
    dim: 0.55
  }
  Item {
    id: stage
    x: 30
    y: 30
    width: 236
    height: 236
    opacity: root.arrive
    transform: Translate {
      x: -60 * (1 - root.arrive)
    }
    Image {
      id: label
      visible: false
      width: 128
      height: 128
      source: root.sleeve
      sourceSize: Qt.size(128, 128)
      fillMode: Image.PreserveAspectCrop
      layer.enabled: true
    }
    ShaderEffect {
      x: 6 + root.out * 158
      y: 6
      width: 224
      height: 224
      property var source: label
      property real angle: motor.angle * Math.PI / 180
      property real pixel: 1 / width
      fragmentShader: "../../../assets/shaders/record.frag.qsb"
    }
    // The shadow of the sleeve on the record
    Rectangle {
      x: parent.width
      width: 14
      height: parent.height
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#70000000" }
        GradientStop { position: 1; color: "#00000000" }
      }
    }
    Rectangle {
      anchors.fill: parent
      color: "#303236"
    }
    NCover {
      anchors.fill: parent
      pixels: 480
    }
  }
  PlayerRow {
    style: root
    x: 30
    y: 288
    width: parent.width - 60
    NTextSlide {
      width: parent.width - keys.width - 16
      text: S.Media.title
      color: "#ffffff"
      family: Look.now.head
      pointSize: Style.fontSizeXL
      weight: Look.now.strong
    }
    NTextSlide {
      y: 32
      width: parent.width - keys.width - 16
      text: S.Media.artist
      color: "#d0ffffff"
      delay: 60
    }
    NSongKeys {
      id: keys
      anchors.right: parent.right
      y: 6
      play: 46
      keycaps: Look.now.keycaps
    }
  }
  PlayerRow {
    style: root
    x: 30
    y: 368
    width: parent.width - 60
    order: 1
    NSongLine {
      width: parent.width
      times: true
    }
  }
}
