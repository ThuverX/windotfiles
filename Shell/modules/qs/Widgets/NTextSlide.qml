pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data

// A line of text that can change. The old text leaves and the new one arrives: sideways, in the
// direction you skipped songs, or upwards when it is `rolling`.
Item {
  id: root
  property string text: ""
  property string family: Style.font
  property real pointSize: Style.fontSizeM
  property int weight: Style.fontWeightRegular
  property color color: Color.text
  property int horizontalAlignment: Text.AlignLeft
  property int delay: 0
  property real distance: 28
  property bool rolling: false
  property bool moves: true              // false changes it at once
  property string before: ""
  property string now: ""
  property real at: 1
  readonly property real textWidth: arriving.implicitWidth
  implicitWidth: arriving.implicitWidth
  implicitHeight: arriving.implicitHeight
  clip: rolling

  Component.onCompleted: now = text
  onTextChanged: {
    if (now === "" || !visible || !moves) {
      now = text;
      return;
    }
    before = now;
    now = text;
    at = 0;
    move.restart();
  }
  SequentialAnimation {
    id: move
    PauseAnimation {
      duration: Style.ms(root.delay)
    }
    NumberAnimation {
      target: root
      property: "at"
      from: 0
      to: 1
      duration: Style.ms(380)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  component Line: NText {
    width: root.width
    height: root.height
    family: root.family
    pointSize: root.pointSize
    font.weight: root.weight
    color: root.color
    horizontalAlignment: root.horizontalAlignment
  }
  Line {
    visible: root.at < 1
    text: root.before
    x: root.rolling ? 0 : -Player.direction * root.distance * root.at
    y: root.rolling ? -height * root.at : 0
    opacity: Math.max(0, 1 - root.at * 2)
  }
  Line {
    id: arriving
    text: root.now
    x: root.rolling ? 0 : Player.direction * root.distance * (1 - root.at)
    y: root.rolling ? height * (1 - root.at) : 0
    opacity: root.at
  }
}
