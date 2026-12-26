pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// A long horizontal fader. Click anywhere on it, drag, or scroll.
Item {
  id: root
  property real value: 0                 // 0 to 1
  property color tint: Color.accent
  readonly property alias hovering: grab.containsMouse
  readonly property real travel: width - 26
  signal moved(real value)
  implicitHeight: 40

  Repeater {
    model: 21
    Rectangle {
      required property int index
      x: 13 + index * root.travel / 20
      y: root.height / 2 + 13
      width: 1
      height: index % 5 === 0 ? 7 : 4
      color: index % 5 === 0 ? Color.over("#80ffffff") : Color.over("#38ffffff")
    }
  }
  Rectangle {
    x: 9
    y: (root.height - height) / 2
    width: parent.width - 18
    height: 6
    radius: 3
    color: "#050608"
    Rectangle {
      width: 4 + root.travel * root.value
      height: parent.height
      radius: 3
      color: root.tint
    }
  }
  Rectangle {
    x: root.travel * root.value + 2
    y: (root.height - height) / 2
    width: 22
    height: 28
    radius: 4
    color: grab.pressed ? "#ffffff" : grab.containsMouse ? "#f1ede4" : "#ddd9d0"
    Rectangle {
      anchors.centerIn: parent
      width: 2
      height: 18
      color: "#3a3c42"
    }
  }
  MouseArea {
    id: grab
    anchors.fill: parent
    hoverEnabled: true
    preventStealing: true
    function set(x: real): void {
      root.moved(Math.max(0, Math.min(1, (x - 13) / root.travel)));
    }
    onPressed: mouse => set(mouse.x)
    onPositionChanged: mouse => {
      if (pressed)
        set(mouse.x);
    }
    onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.02 : -0.02))))
  }
}
