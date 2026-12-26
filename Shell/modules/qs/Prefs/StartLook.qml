pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Taskbar

// The Start menu, and the icon of its button.
Column {
  Styles {
    options: Array.from(Look.all)
    used: Look.now.key
    pictures: "starts"
    onPicked: key => Look.choose("look", key)
  }
  Heading {
    text: "Start button"
  }
  Option {
    text: "Match the Start menu style"
    sub: "Uses the icon that belongs to the selected style"
    NToggle {
      checked: Settings.startMark === "look"
      onToggled: on => Settings.set("startMark", on ? "look" : Look.mark)
    }
  }
  Grid {
    x: -6
    columns: 9
    bottomPadding: 8
    Repeater {
      model: Look.marks
      NPlate {
        id: card
        required property var modelData
        width: 82
        height: 84
        radius: 8
        active: Look.mark === modelData.key
        onClicked: Settings.set("startMark", modelData.key)
        StartMark {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 30 - height / 2
          mark: card.modelData.key
          hot: card.hovering
        }
        NText {
          y: 56
          width: parent.width
          text: card.modelData.text
          pointSize: Style.fontSizeS
          horizontalAlignment: Text.AlignHCenter
          color: card.active ? Color.text : Color.textSecondary
        }
      }
    }
  }
}
