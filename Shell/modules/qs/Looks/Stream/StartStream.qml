pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Stream: your day in order. Files you opened and messages that came in share one line in time, the
// newest at the top, so "that thing from this morning" is found by when, not by where.
StartBase {
  id: root
  property string show: "all"            // "all", "files" or "notes"
  panelWidth: 820
  panelHeight: Math.min(740, (screen ? screen.height : 1080) - Style.above - 12)
  anchors.left: !Look.centered
  margins.left: Look.centered ? 0 : 12
  pinSpot: gridSpot(1, 0, 42)
  query: field.text
  onReset: {
    field.reset();
    show = "all";
    stream.contentY = 0;
  }
  function clockOf(date: date): string {
    return Format.time(date, false);
  }
  // Files and notifications as one list of { day, time, title, sub, icon, run }
  readonly property var moments: {
    const now = new Date();
    const today = now.toDateString();
    const yesterday = new Date(now.getTime() - 86400000).toDateString();
    const out = [];
    if (show !== "notes")
      for (const f of Recent.files) {
        const d = new Date(f.time * 1000);
        const day = d.toDateString();
        out.push({ at: f.time, day: day === today ? "Today" : day === yesterday ? "Yesterday" : d.toLocaleDateString(Qt.locale(), "dddd d MMMM"), time: clockOf(d), title: f.name, sub: "", icon: Recent.icon(f.name), file: f });
      }
    if (show !== "files")
      for (const n of Controls.notes) {
        const hm = /^(\d\d?):(\d\d)$/.exec(n.time);
        const d = new Date(now);
        if (hm)
          d.setHours(Number(hm[1]), Number(hm[2]), 0);
        out.push({ at: hm ? d.getTime() / 1000 : 0, day: hm ? "Today" : "Earlier", time: n.time, title: n.title, sub: n.app + (n.body ? "  \u2013  " + n.body : ""), icon: "bell", note: n.id });
      }
    out.sort((a, b) => b.at - a.at);
    return out.map((m, i) => Object.assign(m, { first: i === 0 || out[i - 1].day !== m.day }));
  }

  // ---- left: the stream
  Item {
    id: day
    width: 530
    height: parent.height
    NText {
      x: 28
      y: 20
      text: new Date().toLocaleDateString(Qt.locale(), "dddd")
      pointSize: 24
      font.weight: 700
    }
    NText {
      x: 28
      y: 58
      text: new Date().toLocaleDateString(Qt.locale(), "d MMMM yyyy")
      color: Color.textSecondary
    }
    Row {
      anchors.right: parent.right
      anchors.rightMargin: 16
      y: 28
      Repeater {
        model: [{ key: "all", text: "All" }, { key: "files", text: "Files" }, { key: "notes", text: "Messages" }]
        NPlate {
          id: pick
          required property var modelData
          width: word.implicitWidth + 24
          height: 32
          active: root.show === modelData.key
          onClicked: root.show = modelData.key
          NText {
            id: word
            anchors.centerIn: parent
            text: pick.modelData.text
            pointSize: Style.fontSizeS
            color: pick.active ? Color.text : Color.textSecondary
          }
        }
      }
    }
    Flickable {
      id: stream
      y: 100
      width: parent.width
      height: parent.height - y
      contentHeight: moments.height + 24
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      Column {
        id: moments
        width: parent.width
        Repeater {
          model: root.moments
          NReveal {
            id: moment
            required property var modelData
            required property int index
            on: root.shown
            order: index
            dy: -14
            width: moments.width
            height: (modelData.first ? 44 : 0) + (modelData.sub ? 60 : 44)
            NText {
              visible: moment.modelData.first
              x: 100
              height: 40
              text: moment.modelData.day
              font.weight: 700
              color: moment.modelData.day === "Today" ? Color.accent : Color.text
            }
            Item {
              y: moment.modelData.first ? 44 : 0
              width: parent.width
              height: moment.height - y
              // The thread
              Rectangle {
                x: 83
                y: moment.index === 0 ? parent.height / 2 : moment.modelData.first ? -44 : 0
                width: 2
                height: parent.height - (moment.index === root.moments.length - 1 ? parent.height / 2 : 0) - y
                color: Color.over("#22ffffff")
              }
              Rectangle {
                x: 84 - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: row.hovering ? 12 : 8
                height: width
                radius: width / 2
                color: moment.modelData.note !== undefined ? Color.accent : Color.text
                Behavior on width {
                  NumberAnimation {
                    duration: Style.ms(140)
                    easing.type: Easing.OutCubic
                  }
                }
              }
              NText {
                width: 66
                height: parent.height
                horizontalAlignment: Text.AlignRight
                text: moment.modelData.time
                pointSize: Style.fontSizeS
                color: Color.textSecondary
              }
              NPlate {
                id: row
                x: 100
                width: parent.width - 116
                height: parent.height
                onClicked: {
                  if (moment.modelData.file)
                    root.openFile(moment.modelData.file);
                  else {
                    S.Notifications.activate(moment.modelData.note);
                    Panels.closeAll();
                  }
                }
                NIcon {
                  x: 12
                  height: parent.height
                  icon: moment.modelData.icon
                  awake: row.hovering
                  color: Color.textSecondary
                }
                NText {
                  x: 44
                  y: moment.modelData.sub ? 10 : 0
                  width: parent.width - 56
                  height: moment.modelData.sub ? 20 : parent.height
                  text: moment.modelData.title
                  elide: Text.ElideMiddle
                }
                NText {
                  visible: moment.modelData.sub !== ""
                  x: 44
                  y: 31
                  width: parent.width - 56
                  text: moment.modelData.sub
                  pointSize: Style.fontSizeS
                  color: Color.textSecondary
                }
              }
            }
          }
        }
      }
    }
    NScrollRail {
      target: stream
      anchors.right: parent.right
      y: 100
      height: parent.height - 108
    }
    NText {
      visible: root.moments.length === 0
      x: 100
      y: 120
      text: "Nothing yet today"
      color: Color.textSecondary
    }
  }

  // ---- right: apps
  Rectangle {
    x: day.width
    width: parent.width - x
    height: parent.height
    color: Color.layer
    StartField {
      id: field
      start: root
      x: 6
      y: 18
      width: parent.width - 12
      placeholder: "Search"
      onArrow: (dx, dy) => root.walk(dx, dy, 1, Pins.apps)
      onEnter: root.openPin(Pins.apps)
    }
    Hits {
      visible: root.searching
      start: root
      x: 8
      y: 76
      width: parent.width - 16
    }
    Flickable {
      id: apps
      visible: !root.searching
      y: 76
      width: parent.width
      height: parent.height - y - 64
      contentHeight: column.height
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      Column {
        id: column
        x: 8
        width: parent.width - 20
        Repeater {
          model: Pins.apps
          AppRow {
            required property var modelData
            required property int index
            width: parent.width
            height: 42
            active: root.pin === index
            entry: modelData
            sorter: root.sorter
            place: index
            start: root
          }
        }
        NText {
          x: 14
          height: 44
          text: "All apps"
          font.weight: 700
          color: Color.textSecondary
        }
        Repeater {
          model: Apps.all
          AppRow {
            required property var modelData
            width: parent.width
            entry: modelData
            start: root
          }
        }
      }
    }
    NScrollRail {
      visible: !root.searching
      target: apps
      anchors.right: parent.right
      y: 76
      height: apps.height
    }
    Row {
      x: 12
      y: parent.height - 54
      NIconButton {
        baseSize: 44
        icon: "folder"
        onClicked: Folders.open(Folders.downloads)
      }
      NIconButton {
        baseSize: 44
        icon: "settings"
        onClicked: root.settings("")
      }
    }
    NIconButton {
      id: power
      anchors.right: parent.right
      anchors.rightMargin: 12
      y: parent.height - 54
      baseSize: 44
      icon: "power"
      onClicked: root.powerMenu(power)
    }
  }
}
