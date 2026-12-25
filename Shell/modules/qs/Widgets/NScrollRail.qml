import QtQuick 6.10
import qs.Commons

// A scroll bar for any Flickable, with smooth wheel scrolling: a thin line that widens under the
// pointer. Put it beside the Flickable; it takes the wheel for it.
Item {
  id: root
  property Flickable target: null
  readonly property real range: target ? Math.max(0, target.contentHeight - target.height) : 0
  width: 12
  opacity: range > 1 ? 1 : 0

  function roll(delta: real): void {
    if (range < 1)
      return;
    const from = glide.running ? glide.to : target.contentY;
    glide.to = Math.max(0, Math.min(range, from - delta));
    glide.restart();
  }
  NumberAnimation {
    id: glide
    target: root.target
    property: "contentY"
    duration: Style.ms(220)
    easing.type: Easing.OutCubic
  }
  WheelHandler {
    parent: root.target
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => root.roll(event.angleDelta.y)
  }
  Binding {
    target: root.target
    property: "acceptedButtons"
    value: Qt.NoButton
  }
  Rectangle {
    anchors.right: parent.right
    anchors.rightMargin: 3
    width: rail.containsMouse || rail.pressed ? 6 : 2
    radius: width / 2
    height: Math.max(32, root.height * (root.target ? root.target.visibleArea.heightRatio : 1))
    y: (root.height - height) * (root.target ? root.target.contentY / Math.max(1, root.range) : 0)
    color: Color.scrollThumb
    opacity: 0.7
    Behavior on width {
      NumberAnimation {
        duration: Style.ms(120)
      }
    }
  }
  MouseArea {
    id: rail
    anchors.fill: parent
    enabled: root.range > 1
    hoverEnabled: true
    function seek(y: real): void {
      glide.stop();
      root.target.contentY = Math.max(0, Math.min(1, (y - 16) / Math.max(1, height - 32))) * root.range;
    }
    onPressed: mouse => seek(mouse.y)
    onPositionChanged: mouse => {
      if (pressed)
        seek(mouse.y);
    }
  }
}
