pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import qs.Commons
import qs.Data

// Stream's day: midnight to midnight along the top of the taskbar, filled up to now. The marks are
// the files you opened today and the notifications that came in.
Item {
  id: root
  property var bar: null
  property real inset: 0
  height: 5
  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
  readonly property real now: (clock.date.getHours() * 60 + clock.date.getMinutes()) / 1440
  function span(x: real): real {
    return x * width;
  }
  Rectangle {
    anchors.fill: parent
    height: 3
    color: Color.over("#14ffffff")
  }
  Rectangle {
    width: root.span(root.now)
    height: 3
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: Color.backing("#304a78") }
      GradientStop { position: 0.55; color: Color.backing("#7f8fd0") }
      GradientStop { position: 1; color: Color.accent }
    }
  }
  Repeater {
    model: Recent.today
    Rectangle {
      required property var modelData
      x: root.span(modelData.at) - 1.5
      width: 3
      height: 7
      radius: 1.5
      color: Color.text
    }
  }
  Rectangle {
    x: root.span(root.now) - 4
    y: -2
    width: 8
    height: 8
    radius: 4
    color: Color.accent
  }
}
