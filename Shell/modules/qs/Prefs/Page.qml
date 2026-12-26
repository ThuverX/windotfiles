import QtQuick 6.10
import qs.Commons
import qs.Widgets

// One page: a column of options that scrolls when it is long, under a `header` that stays.
Item {
  id: root
  default property alias options: list.data
  property alias header: fixed.data
  function toTop(): void {
    view.contentY = 0;
  }
  Item {
    id: fixed
    x: 28
    width: parent.width - 56
    height: childrenRect.height
  }
  Flickable {
    id: view
    x: 28
    y: fixed.height
    width: parent.width - 56
    height: parent.height - y
    contentHeight: list.height + 36
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    Column {
      id: list
      y: 14 + 70 * late
      width: view.width
      opacity: 1 - late
      // Expressive: a page rises into place
      property real late: 0
      NumberAnimation on late {
        running: Style.expressive
        from: 1
        to: 0
        duration: Style.ms(480)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Style.decelerate
      }
    }
  }
  NScrollRail {
    target: view
    anchors.right: parent.right
    anchors.rightMargin: 4
    y: view.y
    height: view.height
  }
}
