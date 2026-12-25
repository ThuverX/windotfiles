pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Data

// The cover of the song. A new one slides in from the side you skipped to and pushes the old one out.
Item {
  id: root
  property int pixels: 256               // how large the picture is read
  readonly property string source: S.Media.thumbnailUrl
  property bool second: false            // which of the two pictures is in front
  property real at: 1                    // 0 the old cover, 1 the new one
  property bool waiting: false
  property bool settled: false
  clip: true

  onSourceChanged: {
    if (!settled)
      return;
    waiting = true;
    const back = second ? one : two;
    back.source = source;
    look(back);
  }
  Component.onCompleted: {
    one.source = source;
    settled = true;
  }
  // Turns to the other picture as soon as that one is there. Kept pictures are there at once.
  function look(back: Image): void {
    if (!waiting || back.status === Image.Loading || back === (second ? two : one))
      return;
    waiting = false;
    second = !second;
    move.restart();
  }
  function place(front: bool): real {
    return front ? Player.direction * (1 - at) * width : -Player.direction * at * width * 0.35;
  }

  NumberAnimation {
    id: move
    target: root
    property: "at"
    from: 0
    to: 1
    duration: Style.ms(520)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }
  Rectangle {
    anchors.fill: parent
    color: "#26ffffff"
    NIcon {
      anchors.centerIn: parent
      icon: "music"
      pointSize: Math.max(8, root.width * 0.16)
      color: "#a0ffffff"
    }
  }
  component Picture: Image {
    width: root.width
    height: root.height
    sourceSize: Qt.size(root.pixels, root.pixels)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    onStatusChanged: root.look(this)
  }
  Picture {
    id: one
    x: root.place(!root.second)
    z: root.second ? 0 : 1
    visible: !root.second || root.at < 1
  }
  Picture {
    id: two
    x: root.place(root.second)
    z: root.second ? 1 : 0
    visible: root.second || root.at < 1
  }
}
