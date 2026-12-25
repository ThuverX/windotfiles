import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A setting you slide, with its reading
Option {
  id: root
  property real value: 0
  property real from: 0
  property real to: 100
  property string reading: Math.round(value) + "%"
  signal moved(real value)
  Row {
    spacing: 14
    NSlider {
      id: slider
      width: 260
      from: root.from
      to: root.to
      value: root.value
      onMoved: root.moved(value)
    }
    NText {
      width: 48
      height: slider.height
      horizontalAlignment: Text.AlignRight
      text: root.reading
      family: Look.now.num
    }
  }
}
