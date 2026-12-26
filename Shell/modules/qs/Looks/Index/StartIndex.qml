pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Index: the back pages of a book. Every app at once, in columns, as words. Typing does not reshuffle
// anything: what matches stays bright where it is and the rest steps back, so places become habit.
StartBase {
  id: root
  readonly property int rows: Math.floor((panelHeight - 96 - 60) / 24)
  readonly property int columnWidth: 178
  panelWidth: Math.min((screen ? screen.width : 1920) - 24, 6 * columnWidth + 48)
  panelHeight: Math.min(680, (screen ? screen.height : 1080) - Style.above - 12)
  anchors.left: true
  margins.left: 0
  // The first word of the list is the heading
  pinSpot: place => Qt.point(Math.floor((place + 1) / rows) * columnWidth, (place + 1) % rows * 24)
  query: field.text
  onReset: {
    field.reset();
    pages.contentX = 0;
  }
  readonly property var bright: {
    const map = {};
    for (const h of hits)
      map[h.id] = true;
    return map;
  }
  // One long list of words and letters. A letter never ends a column.
  readonly property var words: {
    const out = [{ head: "Pinned" }].concat(Pins.apps.map(app => ({ app: app })));
    while (out.length % rows !== 0)
      out.push({});
    for (const group of Apps.letters) {
      if (out.length % rows !== 0)
        out.push({});
      if (out.length % rows === rows - 1)
        out.push({});
      out.push({ head: group.label });
      for (const app of group.apps)
        out.push({ app: app });
    }
    return out;
  }

  StartField {
    id: field
    start: root
    x: 26
    y: 20
    width: 560
    height: 56
    icon: false
    family: "Shell Serif"
    pointSize: 27
    placeholder: "Find\u2026"
  }
  NText {
    visible: root.searching
    anchors.right: parent.right
    anchors.rightMargin: 28
    y: 38
    text: root.chosen ? Apps.isApp(root.chosen) ? "Enter opens " + root.chosen.name : root.chosen.kind + ":  " + root.chosen.name : "Nothing found"
    color: Color.textSecondary
  }
  Flickable {
    id: pages
    x: 24
    y: 90
    width: parent.width - 48
    height: root.rows * 24
    contentWidth: Math.ceil(root.words.length / root.rows) * root.columnWidth
    boundsBehavior: Flickable.StopAtBounds
    acceptedButtons: Qt.NoButton
    clip: true
    WheelHandler {
      onWheel: event => {
        slide.to = Math.max(0, Math.min(pages.contentWidth - pages.width, (slide.running ? slide.to : pages.contentX) - event.angleDelta.y / 120 * root.columnWidth));
        slide.restart();
      }
    }
    NumberAnimation {
      id: slide
      target: pages
      property: "contentX"
      duration: Style.ms(240)
      easing.type: Easing.OutCubic
    }
    // Bring a match into view when it is on a later page
    Connections {
      target: root
      function onChosenChanged(): void {
        if (!root.chosen)
          return;
        const at = root.words.findIndex(w => w.app && w.app.id === root.chosen.id);
        const x = Math.floor(at / root.rows) * root.columnWidth;
        if (at >= 0 && (x < pages.contentX || x + root.columnWidth > pages.contentX + pages.width)) {
          slide.to = Math.max(0, Math.min(pages.contentWidth - pages.width, x));
          slide.restart();
        }
      }
    }
    Repeater {
      model: root.words
      Item {
        id: word
        required property var modelData
        required property int index
        readonly property var app: modelData.app ?? null
        readonly property bool best: root.searching && root.chosen !== null && app !== null && app.id === root.chosen.id
        x: Math.floor(index / root.rows) * root.columnWidth
        y: (index % root.rows) * 24
        width: root.columnWidth - 10
        height: 24
        z: plate.held ? 1 : 0
        transform: NShift {
          sorter: plate.sorter
          place: plate.place
        }
        NText {
          visible: word.modelData.head !== undefined
          height: 24
          text: word.modelData.head ?? ""
          family: "Shell Serif"
          pointSize: 15
          color: Color.accent
          opacity: root.searching ? 0.25 : 1
        }
        NPlate {
          id: plate
          visible: word.app !== null
          x: -6
          width: parent.width
          height: 24
          radius: 3
          active: word.best
          colorActive: Color.accent
          sorter: !root.searching && word.index <= Pins.apps.length ? root.sorter : null
          place: word.index - 1
          onClicked: root.launch(word.app)
          onRightClicked: mouse => root.appMenu(word.app, plate, mouse)
          Image {
            x: 5
            y: 4
            width: 16
            height: 16
            visible: plate.hovering || word.best
            source: visible ? Apps.icon(word.app) : ""
            sourceSize: Qt.size(32, 32)
            mipmap: true
          }
          NText {
            x: plate.hovering || word.best ? 27 : 6
            width: parent.width - x - 4
            height: parent.height
            text: word.app ? word.app.name : ""
            pointSize: 9.75
            color: word.best ? Color.accentText : Color.text
            opacity: root.searching && !root.bright[word.app ? word.app.id : ""] ? 0.18 : 1
            Behavior on x {
              NumberAnimation {
                duration: Style.ms(120)
                easing.type: Easing.OutCubic
              }
            }
          }
        }
      }
    }
  }
  // What was found besides apps, the web last
  Item {
    id: others
    visible: root.searching
    x: 18
    y: parent.height - 48
    width: parent.width - 36 - tools.width
    height: 32
    Row {
      spacing: 2
      Repeater {
        model: root.hits.length
        NPlate {
          id: other
          required property int index
          readonly property var entry: root.hits[index] ?? null
          readonly property bool fits: x + width <= others.width
          visible: entry !== null && !Apps.isApp(entry)
          width: Math.min(260, naming.implicitWidth + 20)
          height: 32
          opacity: fits ? 1 : 0
          enabled: fits
          active: root.current === index
          colorActive: Color.accent
          onClicked: root.launch(entry)
          NText {
            id: naming
            x: 10
            width: parent.width - 20
            height: parent.height
            text: other.entry ? other.entry.name : ""
            pointSize: 9.75
            color: other.active ? Color.accentText : other.entry?.suggested ? Color.textSecondary : Color.text
          }
        }
      }
    }
  }
  // Everything else, also as words
  Row {
    visible: !root.searching
    x: 18
    y: parent.height - 48
    spacing: 2
    Repeater {
      model: Folders.shown.slice(0, 4).map(f => ({ text: f.text, on: true, run: () => Folders.open(f) })).concat([{ gap: true }], Controls.toggles.map(t => ({ text: t.text, on: t.on, id: t.id, run: () => Controls.toggle(t.id) })))
      NPlate {
        id: say
        required property var modelData
        width: modelData.gap ? 24 : saying.implicitWidth + 20
        height: 32
        enabled: !modelData.gap
        onClicked: modelData.run()
        onRightClicked: mouse => {
          if (modelData.id)
            root.switchMenu(modelData.id, say, mouse);
        }
        NText {
          id: saying
          anchors.centerIn: parent
          text: say.modelData.text ?? ""
          pointSize: 9.75
          color: say.modelData.on ? Color.text : Color.dark ? Color.textDisabled : Color.textTertiary
          font.strikeout: say.modelData.on === false
        }
      }
    }
    NPlate {
      width: loud.implicitWidth + 20
      height: 32
      onClicked: S.AudioOutput.muted = !S.AudioOutput.muted
      onWheel: delta => Controls.nudgeVolume(delta)
      NText {
        id: loud
        anchors.centerIn: parent
        text: S.AudioOutput.muted ? "Muted" : "Volume " + S.AudioOutput.volume
        pointSize: 9.75
      }
    }
  }
  Row {
    id: tools
    anchors.right: parent.right
    anchors.rightMargin: 18
    y: parent.height - 48
    NPlate {
      width: set.implicitWidth + 20
      height: 32
      onClicked: root.settings("")
      NText {
        id: set
        anchors.centerIn: parent
        text: "Settings"
        pointSize: 9.75
      }
    }
    NPlate {
      id: power
      width: off.implicitWidth + 20
      height: 32
      onClicked: root.powerMenu(power)
      NText {
        id: off
        anchors.centerIn: parent
        text: "Power"
        pointSize: 9.75
      }
    }
  }
}
