pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Console's display: the search line, one line about what Enter does or what you point at, and how
// busy the PC is.
Rectangle {
  id: root
  required property var start
  property alias field: field
  readonly property string line: {
    const chosen = start.chosen;
    if (start.searching)
      return !chosen ? "NOTHING FOUND" : chosen.copy !== undefined ? "= " + chosen.name + "   ENTER COPIES" : "ENTER \u2192 " + chosen.name.toUpperCase();
    if (start.hint !== "")
      return start.hint;
    const notes = Controls.notes;
    if (notes.length > 0)
      return notes.length + (notes.length === 1 ? " MESSAGE   " : " MESSAGES   ") + (notes[0].app + ": " + notes[0].title).toUpperCase();
    return new Date().toLocaleDateString(Qt.locale(), "dddd d MMMM").toUpperCase();
  }
  height: 88
  radius: Style.overlay
  color: "#10160f"
  StartField {
    id: field
    start: root.start
    x: 20
    y: 6
    width: parent.width - 200
    height: 50
    icon: false
    family: "Shell Mono"
    pointSize: 19.5
    ink: Color.lcd
    placeholder: "SEARCH"
    input.placeholderTextColor: "#7f9b57"
    input.selectionColor: Color.lcd
    input.selectedTextColor: root.color
  }
  NText {
    x: 20
    y: 57
    width: parent.width - 200
    height: 18
    text: root.line
    family: "Shell Mono"
    pointSize: 9
    color: "#86a35c"
  }
  S.Cpu {
    id: cpu
  }
  S.Memory {
    id: memory
  }
  Column {
    anchors.right: parent.right
    anchors.rightMargin: 20
    y: 14
    spacing: 10
    Repeater {
      model: [{ name: "CPU", value: cpu.percent }, { name: "MEM", value: memory.percent }]
      Item {
        id: gauge
        required property var modelData
        width: bars.width
        height: 25
        NText {
          height: 14
          text: gauge.modelData.name
          family: "Shell Mono"
          pointSize: 8.25
          color: "#86a35c"
        }
        NText {
          anchors.right: parent.right
          height: 14
          text: Math.round(gauge.modelData.value) + "%"
          family: "Shell Mono"
          pointSize: 8.25
          color: Color.lcd
        }
        NSegmentBar {
          id: bars
          y: 17
          count: 22
          value: gauge.modelData.value / 100
        }
      }
    }
  }
}
