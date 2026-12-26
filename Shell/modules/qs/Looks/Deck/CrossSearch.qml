pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Search as a cross. The kinds of result run across, the results of one kind run down, and where the
// two meet stays still. What you can do with the result there is on the right.
//   Up, Down: another result.   Left, Right: another kind.   Tab: another action.   Enter: do it.
Item {
  id: root
  required property var start
  readonly property real axis: 176       // the place that stays still
  readonly property int shelf: 178       // middle of the row of kinds
  property int column: 0
  property int row: 0
  property int act: 0

  readonly property var groups: {
    const hits = start.hits;
    const all = hits.map((e, i) => i);
    const of = kind => all.filter(i => (Apps.isApp(hits[i]) ? "App" : hits[i].kind) === kind);
    return [
      { text: "best", icon: "search", rows: all },
      { text: "apps", icon: "all-apps", rows: of("App") },
      { text: "settings", icon: "settings", rows: of("Settings") },
      { text: "folders", icon: "folder", rows: of("Folder") },
      { text: "files", icon: "document", rows: of("Recent file").concat(of("File")) },
      { text: "web", icon: "globe", rows: of("Web") }
    ].filter(g => g.rows.length > 0);
  }
  readonly property var rows: groups.length > column ? groups[column].rows : []
  readonly property int count: rows.length
  readonly property var entry: start.chosen
  readonly property var actions: start.actions(entry)

  function reset(): void {
    column = 0;
    pick(0);
  }
  function pick(i: int): void {
    row = Math.max(0, Math.min(count - 1, i));
    act = 0;
    start.current = count > 0 ? rows[row] : 0;
    start.mark();
  }
  // True when there was somewhere to go
  function across(step: int): bool {
    const next = column + step;
    if (next < 0 || next >= groups.length)
      return false;
    column = next;
    pick(0);
    return true;
  }
  function nextAction(step: int): void {
    if (actions.length > 0)
      act = (act + step + actions.length) % actions.length;
  }
  function go(): void {
    if (actions.length > act)
      actions[act].run();
  }
  // Results can still arrive while you look (files, suggestions)
  onGroupsChanged: {
    if (column >= groups.length)
      column = 0;
    const at = start.marked === "" ? -1 : rows.findIndex(i => start.hits[i].id === start.marked), doing = act;
    pick(at >= 0 ? at : row);
    if (at >= 0)
      act = doing;
  }

  component Glide: NumberAnimation {
    duration: Style.ms(200)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }

  WheelHandler {
    property int left: 0
    onWheel: event => {
      left += event.angleDelta.y;
      if (Math.abs(left) >= 120) {
        root.pick(root.row - Math.sign(left));
        left = 0;
      }
    }
  }

  // ---- across: the kinds
  Repeater {
    model: root.groups.length
    NPlate {
      id: kind
      required property int index
      readonly property bool here: index === root.column
      readonly property var info: root.groups[index]
      x: root.axis + (index - root.column) * 104 - width / 2
      y: root.shelf - 42
      width: 96
      height: 84
      opacity: here ? 1 : 0.6
      onClicked: root.across(index - root.column)
      Behavior on x {
        Glide {}
      }
      NIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 10
        height: 36
        icon: kind.info ? kind.info.icon : ""
        pointSize: 23
        awake: kind.here
        color: kind.here ? Color.accent : Color.text
        scale: kind.here ? 1.12 : 0.88
        Behavior on scale {
          Glide {}
        }
      }
      NText {
        y: 54
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: kind.info ? kind.info.text : ""
        family: Look.now.head
        pointSize: Style.fontSizeS
      }
    }
  }

  // ---- down: the results
  Item {
    width: 560
    height: parent.height
    clip: true
    Repeater {
      model: root.count
      NPlate {
        id: line
        required property int index
        readonly property int off: index - root.row
        readonly property bool here: off === 0
        readonly property var entry: root.start.hits[root.rows[index]] ?? null
        visible: off >= -1 && off < 7
        x: root.axis - 36
        y: off < 0 ? root.shelf - 42 - 56 : root.shelf + 58 + (here ? 0 : 80 + (off - 1) * 50)
        width: 410
        height: here ? 72 : 46
        opacity: off < 0 ? 0.4 : here ? 1 : Math.max(0.5, 0.92 - off * 0.08)
        active: here
        colorActive: Color.over("#1affffff")
        Behavior on y {
          Glide {}
        }
        onClicked: root.start.launch(entry)
        onRightClicked: mouse => root.start.appMenu(entry, line, mouse)
        EntryIcon {
          x: 36 - width / 2
          anchors.verticalCenter: parent.verticalCenter
          size: line.here ? 44 : 28
          entry: line.entry
          glyphSize: line.here ? 22 : 14
          awake: line.here
          color: line.here ? Color.accent : Color.text
        }
        NText {
          x: 76
          y: line.here ? 13 : 0
          width: parent.width - 90
          height: line.here ? 28 : parent.height
          text: line.entry ? line.entry.name : ""
          family: line.here ? Look.now.head : Look.now.text
          pointSize: line.here ? 14 : Style.fontSizeM
        }
        NText {
          visible: line.here
          x: 76
          y: 41
          text: !line.entry ? "" : Apps.isApp(line.entry) ? "App" : line.entry.kind === "Copy" ? "Answer" : line.entry.kind
          pointSize: Style.fontSizeS
          color: Color.textSecondary
        }
      }
    }
  }

  // ---- what you can do with it, level with the result
  Column {
    x: 588
    y: root.shelf + 58
    width: parent.width - x - 20
    spacing: 4
    Repeater {
      model: root.actions.length
      NPlate {
        id: action
        required property int index
        readonly property var info: root.actions[index] ?? null
        readonly property bool here: index === root.act
        width: parent.width
        height: 48
        colorIdle: here ? Color.accent : Color.over("#12ffffff")
        colorHover: here ? Qt.lighter(Color.accent, 1.08) : Color.over("#1fffffff")
        onClicked: info.run()
        NIcon {
          x: 16
          height: parent.height
          icon: action.info ? action.info.icon : ""
          awake: action.hovering || action.here
          color: action.here ? Color.accentText : Color.accent
        }
        NText {
          x: 50
          width: parent.width - 110
          height: parent.height
          text: action.info ? action.info.text : ""
          color: action.here ? Color.accentText : Color.text
        }
        NText {
          anchors.right: parent.right
          anchors.rightMargin: 16
          height: parent.height
          text: action.here ? "Enter" : action.index === (root.act + 1) % root.actions.length ? "Tab" : ""
          pointSize: Style.fontSizeS
          color: action.here ? Qt.alpha(Color.accentText, 0.7) : Color.textTertiary
        }
      }
    }
  }
}
