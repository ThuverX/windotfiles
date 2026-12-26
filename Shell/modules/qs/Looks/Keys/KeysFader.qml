pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// An upright fader with its name below. Click, drag or scroll.
Item {
  id: root
  property real value: 0
  property string name: ""
  property color tint: Color.accent
  readonly property string reading: name + " " + Math.round(value * 100)
  signal moved(real value)
  signal hint(string text)               // for the display
  width: 52
  NText {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - 18
    text: root.name
    family: "Shell Mono"
    pointSize: 7.5
    color: Color.dark ? "#a49e92" : "#6b665c"
  }
  Repeater {
    model: 11
    Rectangle {
      required property int index
      x: index % 5 === 0 ? 2 : 6
      y: 14 + index * (root.height - 62) / 10
      width: index % 5 === 0 ? 10 : 6
      height: 1
      color: "#6b665c"
    }
  }
  Rectangle {
    id: slot
    x: 27
    y: 6
    width: 6
    height: parent.height - 46
    radius: 3
    color: "#12110f"
    Rectangle {
      anchors.bottom: parent.bottom
      width: parent.width
      height: parent.height * root.value
      radius: 3
      color: root.tint
    }
  }
  Rectangle {
    x: 14
    y: 6 + (slot.height - 16) * (1 - root.value)
    width: 32
    height: 18
    radius: 4
    color: grab.pressed ? "#efeae0" : "#ddd7ca"
    Rectangle {
      anchors.centerIn: parent
      width: 24
      height: 2
      color: "#3b3935"
    }
  }
  MouseArea {
    id: grab
    anchors.fill: parent
    anchors.bottomMargin: 24
    hoverEnabled: true
    onContainsMouseChanged: root.hint(containsMouse ? root.reading : "")
    function set(y: real): void {
      root.moved(Math.max(0, Math.min(1, 1 - (y - 14) / (slot.height - 16))));
      root.hint(root.reading);
    }
    onPressed: mouse => set(mouse.y)
    onPositionChanged: mouse => {
      if (pressed)
        set(mouse.y);
    }
    onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.02 : -0.02))))
  }
}
