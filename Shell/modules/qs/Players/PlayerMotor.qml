import QtQuick 6.10
import qs.Commons

// Turns while the song plays, and takes a moment to start and to stop, as a motor does.
Item {
  id: root
  required property PlayerStyle style
  property real speed: 200               // degrees a second; a record does 200
  property real angle: 0
  property real push: style.playing ? 1 : 0
  signal turned(real degrees)
  Behavior on push {
    NumberAnimation {
      duration: Style.ms(900)
      easing.type: Easing.InOutQuad
    }
  }
  FrameAnimation {
    running: root.style.moving && root.push > 0
    onTriggered: {
      const step = root.speed * root.push * Math.min(0.05, frameTime);
      root.angle = (root.angle + step) % 360;
      root.turned(step);
    }
  }
}
