pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Cross: groups run across, their contents run down, and the arrow keys take you anywhere. The place
// you look at stays still and the lists move under it. The mouse works too: click a group or a row,
// scroll to go down the list.
StartBase {
  id: root
  property int column: 0
  property var places: ({})              // where you were in each group
  readonly property int item: places[column] ?? 0
  readonly property real axis: Math.round((screen ? screen.width : 1920) * 0.3)
  readonly property int step: 132
  readonly property int shelf: 128       // the row of groups
  panelWidth: (screen ? screen.width : 1920) + 16
  panelHeight: 520
  room: 8
  anchors.left: true
  margins.left: -8
  // Under the chosen one the list is even; it and the one above it stand apart
  pinSpot: place => Qt.point(0, rowY(place - item) + (place === item ? 34 : 24))
  function rowY(off: int): int {
    return off < 0 ? shelf - 48 - 52 : shelf + 64 + (off === 0 ? 0 : 74 + (off - 1) * 52);
  }
  query: field.text
  onReset: {
    field.reset();
    column = 1;
    places = {};
  }

  readonly property var glyphs: ({ "Developer Tools": "run", Games: "games", Creativity: "edit", Entertainment: "video", Social: "user", Productivity: "document", "Utilities & Tools": "settings", Other: "all-apps" })
  function appItem(entry: var): var {
    return { text: entry.name, sub: "", image: Apps.icon(entry), entry: entry, run: () => launch(entry) };
  }
  readonly property var groups: {
    const out = [{
      text: "System", icon: "power", items: Controls.toggles.map(t => ({ text: t.text, sub: t.on ? "On" : "Off", icon: t.icon, id: t.id, run: () => Controls.toggle(t.id) })).concat([
        { text: "Settings", sub: "", icon: "settings", run: () => settings("") },
        { text: "Lock", sub: "", icon: "lock", run: () => { S.ControlCenter.requestAction("lock"); Panels.closeAll(); } },
        { text: "Sleep", sub: "", icon: "sleep", run: () => { S.ControlCenter.requestAction("sleep"); Panels.closeAll(); } },
        { text: "Restart", sub: S.ControlCenter.pendingAction === "restart" ? "Again to confirm" : "", icon: "restart", run: () => ask("restart") },
        { text: "Shut down", sub: S.ControlCenter.pendingAction === "shutdown" ? "Again to confirm" : "", icon: "power", run: () => ask("shutdown") }
      ])
    }, { text: "Pinned", icon: "pin", items: Pins.apps.map(app => Object.assign({ pin: true }, appItem(app))) }];
    if (Recent.files.length > 0)
      out.push({ text: "Recent", icon: "document", items: Recent.files.slice(0, 12).map(f => ({ text: f.name, sub: Recent.ago(f.time), icon: Recent.icon(f.name), run: () => openFile(f) })) });
    out.push({ text: "Folders", icon: "folder", items: Folders.shown.map(f => ({ text: f.text, sub: "", icon: f.icon, run: () => Folders.open(f) })) });
    for (const c of Apps.categories)
      out.push({ text: c.label, icon: glyphs[c.label] ?? "all-apps", items: c.apps.map(appItem) });
    return out;
  }
  readonly property var items: groups.length > column ? groups[column].items : []

  function ask(id: string): void {
    if (Controls.confirm(id))
      Panels.closeAll();
  }
  function goTo(i: int): void {
    const next = Object.assign({}, places);
    next[column] = Math.max(0, Math.min(items.length - 1, i));
    places = next;
  }
  function across(d: int): void {
    column = Math.max(0, Math.min(groups.length - 1, column + d));
  }

  // Slow light, so the sheet is not one flat colour
  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0; color: Color.backing("#00101830") }
      GradientStop { position: 1; color: Color.backing("#66152a5c") }
    }
  }
  WheelHandler {
    enabled: !root.searching
    property int left: 0
    onWheel: event => {
      left += event.angleDelta.y;
      if (Math.abs(left) >= 120) {
        root.goTo(root.item - Math.sign(left));
        left = 0;
      }
    }
  }

  Item {
    visible: !root.searching
    anchors.fill: parent
    // Groups
    Repeater {
      model: root.groups.length
      NPlate {
        id: group
        required property int index
        readonly property bool here: index === root.column
        readonly property var info: root.groups[index]
        x: root.axis + (index - root.column) * root.step - (index < root.column ? 40 : 0) - width / 2
        y: root.shelf - 48
        width: 112
        height: 96
        radius: 8
        opacity: here ? 1 : 0.7
        Behavior on x {
          NumberAnimation {
            duration: Style.ms(240)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Style.decelerate
          }
        }
        onClicked: root.column = index
        NIcon {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 14
          height: 40
          icon: group.info ? group.info.icon : ""
          pointSize: 25
          awake: group.here
          scale: group.here ? 1.15 : 0.9
          Behavior on scale {
            NumberAnimation {
              duration: Style.ms(200)
              easing.type: Easing.OutCubic
            }
          }
        }
        NText {
          y: 66
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          text: group.info ? group.info.text : ""
          pointSize: Style.fontSizeS
          font.weight: group.here ? 700 : 400
        }
      }
    }
    // The items of this group
    Item {
      id: list
      anchors.fill: parent
      clip: true
      Repeater {
        model: root.items.length
        NPlate {
          id: line
          required property int index
          readonly property int off: index - root.item
          readonly property bool here: off === 0
          readonly property var info: root.items[index]
          visible: off >= -1 && off < 7
          x: root.axis - 34
          y: root.rowY(off)
          z: held ? 1 : 0
          sorter: info && info.pin ? root.sorter : null
          place: index
          transform: NShift {
            sorter: line.sorter
            place: line.index
          }
          width: Math.max(320, label.implicitWidth + 110)
          height: here ? 68 : 48
          opacity: off < 0 ? 0.35 : here ? 1 : Math.max(0.5, 0.9 - off * 0.08)
          active: here
          colorActive: "#1affffff"
          Behavior on y {
            NumberAnimation {
              duration: Style.ms(200)
              easing.type: Easing.BezierSpline
              easing.bezierCurve: Style.decelerate
            }
          }
          onClicked: {
            root.goTo(index);
            info.run();
          }
          onRightClicked: mouse => {
            if (info.entry)
              root.appMenu(info.entry, line, mouse);
            else if (info.id)
              root.switchMenu(info.id, line, mouse);
          }
          Image {
            anchors.horizontalCenter: parent.left
            anchors.horizontalCenterOffset: 34
            anchors.verticalCenter: parent.verticalCenter
            width: line.here ? 44 : 28
            height: width
            source: line.info && line.info.image ? line.info.image : ""
            sourceSize: Qt.size(96, 96)
            mipmap: true
          }
          NIcon {
            visible: !!line.info && !line.info.image
            anchors.horizontalCenter: parent.left
            anchors.horizontalCenterOffset: 34
            anchors.verticalCenter: parent.verticalCenter
            icon: line.info && line.info.icon ? line.info.icon : ""
            pointSize: line.here ? 22 : 14
            awake: line.here
          }
          NText {
            id: label
            x: 72
            y: line.here && line.info && line.info.sub ? 11 : 0
            height: line.here && line.info && line.info.sub ? 26 : parent.height
            text: line.info ? line.info.text : ""
            pointSize: line.here ? 15 : Style.fontSizeM
            font.weight: line.here ? 700 : 400
          }
          NText {
            visible: line.here && !!line.info && line.info.sub !== ""
            x: 72
            y: 37
            text: line.info ? line.info.sub : ""
            pointSize: Style.fontSizeS
            color: Color.textSecondary
          }
        }
      }
    }
  }
  Hits {
    visible: root.searching
    start: root
    x: root.axis - 60
    y: 96
    width: 620
  }
  StartField {
    id: field
    start: root
    x: root.panelWidth - width - 40
    y: 20
    width: 300
    placeholder: "Type to search"
    onArrow: (dx, dy) => dx !== 0 ? root.across(dx) : root.goTo(root.item + dy)
    onEnter: if (root.items.length > root.item)
      root.items[root.item].run()
  }
}
