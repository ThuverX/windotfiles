import QtQuick 6.10
import qs.Commons

// A light that spreads over a plate from the point you pressed, once.
ShaderEffect {
  id: root
  property real radius: 0
  property point from: Qt.point(0, 0)
  property color ink: "#ffffff"
  property real at
  property vector2d size: Qt.vector2d(width, height)
  signal done
  fragmentShader: "../../../assets/shaders/ripple.frag.qsb"
  NumberAnimation on at {
    from: 0
    to: 1
    duration: Style.ms(520)
    easing.type: Easing.OutCubic
    onFinished: root.done()
  }
}
