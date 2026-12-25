pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// The month in the notification centre: header, week days, six weeks, today in the accent colour.
Item {
  id: root
  property date today: new Date()
  property int offset: 0                 // months from this one
  readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
  readonly property int lead: (first.getDay() - Format.firstDayOfWeek + 7) % 7
  readonly property bool weeks: Settings.weekNumbers
  readonly property int cell: weeks ? 40 : 44
  implicitHeight: 48 + 40 + 6 * 40

  NText {
    x: 16
    height: 48
    text: root.first.toLocaleDateString(Qt.locale(), "MMMM yyyy")
    font.weight: Style.fontWeightSemiBold
  }
  Row {
    anchors.right: parent.right
    anchors.rightMargin: 8
    y: 8
    NIconButton {
      icon: "chevron-up"
      iconSize: 7.5
      onClicked: root.offset--
    }
    NIconButton {
      icon: "chevron-down"
      iconSize: 7.5
      onClicked: root.offset++
    }
  }
  Column {
    visible: root.weeks
    x: 10
    y: 88
    Repeater {
      model: 6
      NText {
        required property int index
        width: 26
        height: 40
        horizontalAlignment: Text.AlignHCenter
        text: Format.weekOfThursday(new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.lead + index * 7 + (4 - Format.firstDayOfWeek + 7) % 7))
        pointSize: Style.fontSizeXS
        color: Color.textTertiary
      }
    }
  }
  Grid {
    x: root.weeks ? 40 : (root.width - width) / 2
    y: 48
    columns: 7
    Repeater {
      model: 7
      NText {
        required property int index
        width: root.cell
        height: 40
        horizontalAlignment: Text.AlignHCenter
        text: Qt.locale().dayName((index + Format.firstDayOfWeek) % 7, Locale.ShortFormat).substring(0, 2)
        pointSize: Style.fontSizeS
        font.weight: Style.fontWeightSemiBold
      }
    }
    Repeater {
      model: 42
      Item {
        id: cell
        required property int index
        readonly property date day: new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.lead + index)
        readonly property bool isToday: day.toDateString() === root.today.toDateString()
        width: root.cell
        height: 40
        NPlate {
          anchors.centerIn: parent
          width: 36
          height: 36
          radius: 18
          colorIdle: cell.isToday ? Color.accent : "transparent"
          colorHover: cell.isToday ? Qt.alpha(Color.accent, 0.9) : Color.subtleHover
          NText {
            anchors.centerIn: parent
            text: cell.day.getDate()
            pointSize: Style.fontSizeS
            color: cell.isToday ? Color.accentText : cell.day.getMonth() === root.first.getMonth() ? Color.text : Color.textTertiary
          }
        }
      }
    }
  }
}
