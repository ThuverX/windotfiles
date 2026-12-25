import QtQuick 6.10
import qs.Commons

// Brings its content in once `on` turns true: a short slide with a fade, `order` steps after the
// first. Clicks work from the first moment; only the picture is still on its way.
Item {
  id: root
  property bool on: true
  property int order: 0
  property real dx: 0
  property real dy: 18
  property int step: 22
  property real at: 0
  readonly property real reach: Style.expressive ? 2.4 : 1
  default property alias content: holder.data
  implicitWidth: holder.childrenRect.width
  implicitHeight: holder.childrenRect.height

  onOnChanged: {
    run.stop();
    if (on && Style.lively && Style.enter > 0) {
      at = 0;
      run.start();
    } else {
      at = 1;
    }
  }
  Component.onCompleted: at = 1

  SequentialAnimation {
    id: run
    PauseAnimation {
      duration: Math.min(9, root.order) * root.step * (Style.expressive ? 1.8 : 1)
    }
    NumberAnimation {
      target: root
      property: "at"
      from: 0
      to: 1
      duration: Style.enter + (Style.expressive ? Style.ms(260) : 80)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  Item {
    id: holder
    width: root.width
    height: root.height
    x: (1 - root.at) * root.dx * root.reach
    y: (1 - root.at) * root.dy * root.reach
    scale: Style.expressive ? 0.88 + 0.12 * root.at : 1
    opacity: Math.min(1, root.at * 1.6)
  }
}
