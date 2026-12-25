pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// What you see while typing: matches on the left, the chosen one with its actions on the right.
Item {
  id: root
  required property var start
  readonly property var results: start.hits
  readonly property int current: start.current
  readonly property var chosen: start.chosen
  // The rest, under a heading each: more of this PC, then the web
  readonly property var sections: [
    { title: "More results", from: 1, count: Math.max(0, start.own.length - 1) },
    { title: "Web", from: Math.max(1, start.own.length), count: Math.max(0, results.length - Math.max(1, start.own.length)) }
  ].filter(section => section.count > 0)
  readonly property var first: results.length > 0 ? results[0] : null
  function kindOf(entry: var): string {
    return !entry ? "" : Apps.isApp(entry) ? "App" : entry.kind;
  }

  NText {
    visible: root.results.length === 0
    anchors.centerIn: parent
    text: "Nothing found"
    color: Color.textSecondary
  }
  Item {
    visible: root.results.length > 0
    x: 32
    width: 320
    height: parent.height
    NText {
      x: 12
      height: 32
      text: "Best match"
      pointSize: Style.fontSizeS
      font.weight: Style.fontWeightSemiBold
    }
    NPlate {
      id: best
      y: 32
      width: parent.width
      height: 64
      active: root.current === 0
      colorActive: Color.plateHover
      onClicked: root.start.launch(root.first)
      onRightClicked: mouse => root.start.appMenu(root.first, best, mouse)
      EntryIcon {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        entry: root.first
        glyphSize: 15
      }
      NText {
        x: 56
        y: 13
        width: parent.width - 64
        height: 20
        text: root.first ? root.first.name : ""
        font.weight: Style.fontWeightSemiBold
      }
      NText {
        x: 56
        y: 33
        height: 18
        text: root.kindOf(root.first)
        pointSize: Style.fontSizeS
        color: Color.textSecondary
      }
    }
    Column {
      y: 104
      width: parent.width
      Repeater {
        model: root.sections
        Column {
          id: section
          required property var modelData
          width: parent.width
          NText {
            x: 12
            height: 32
            text: section.modelData.title
            pointSize: Style.fontSizeS
            font.weight: Style.fontWeightSemiBold
          }
          Repeater {
            model: section.modelData.count
            AppRow {
              required property int index
              readonly property int at: section.modelData.from + index
              width: section.width
              entry: root.results[at] ?? null
              active: root.current === at
              start: root.start
            }
          }
        }
      }
    }
  }
  NBox {
    visible: root.chosen !== null
    x: 368
    width: parent.width - x - 32
    height: parent.height - 16
    EntryIcon {
      anchors.horizontalCenter: parent.horizontalCenter
      y: 32
      size: 64
      entry: root.chosen
      glyphSize: 33
      color: Color.accent
    }
    NText {
      y: 108
      width: parent.width
      height: 28
      horizontalAlignment: Text.AlignHCenter
      text: root.chosen ? root.chosen.name : ""
      pointSize: Style.fontSizeXL
      font.weight: Style.fontWeightSemiBold
    }
    NText {
      y: 136
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      text: root.kindOf(root.chosen)
      pointSize: Style.fontSizeS
      color: Color.textSecondary
    }
    NDivider {
      y: 176
    }
    Column {
      x: 12
      y: 188
      width: parent.width - 24
      Repeater {
        model: root.start.actions(root.chosen)
        NPlate {
          id: act
          required property var modelData
          width: parent.width
          height: 36
          onClicked: modelData.run()
          NIcon {
            x: 12
            height: parent.height
            icon: act.modelData.icon
          }
          NText {
            x: 44
            height: parent.height
            text: act.modelData.text
            pointSize: Style.fontSizeS
          }
        }
      }
    }
  }
}
