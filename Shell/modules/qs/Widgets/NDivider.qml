import QtQuick 6.10
import qs.Commons

Rectangle {
  property bool vertical: false
  width: vertical ? 1 : parent.width
  height: vertical ? parent.height : 1
  color: Color.divider
}
