import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A tile of the right side. It slides in from the left, `order` steps after the first.
NReveal {
  id: root
  property color fill: Color.over("#12ffffff")
  default property alias inside: box.data
  dx: -26
  dy: 0
  Rectangle {
    id: box
    width: root.width
    height: root.height
    radius: Style.control
    color: root.fill
  }
}
