pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Window 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// Right end of the taskbar: hidden icons, tray icons, network and sound, clock, show desktop.
// `full` is false on the other monitors, which show the clock only, as Windows does.
Row {
  id: root
  property var bar: null
  property bool full: true
  readonly property alias chevronItem: chevron
  height: Style.taskbar

  function count(repeater: var): int {
    let n = 0;
    for (let i = 0; i < repeater.count; ++i)
      if (repeater.itemAt(i) && !repeater.itemAt(i).off)
        ++n;
    return n;
  }
  property int hiddenCount: 0
  onHiddenCountChanged: if (hiddenCount === 0 && Panels.open === "tray")
    Panels.closeAll()

  Component.onCompleted: S.Systray.setFilter(false, [])
  // Another screen can become the main one
  readonly property bool ready: full && trayPins !== null
  onReadyChanged: if (ready)
    Panels.trayPins = trayPins
  S.TrayPins {
    id: trayPins
    icons: S.Systray.icons
    window: root.Window.window
  }
  // Counts the hidden icons without drawing them; the flyout draws its own.
  Repeater {
    id: counter
    model: root.full ? trayPins.unpinned : null
    delegate: Item {
      required property var model
      readonly property bool off: model.hidden === true
      visible: false
      onOffChanged: Qt.callLater(() => root.hiddenCount = root.count(counter))
    }
    onItemAdded: Qt.callLater(() => root.hiddenCount = root.count(counter))
    onItemRemoved: Qt.callLater(() => root.hiddenCount = root.count(counter))
  }

  NPlate {
    id: chevron
    anchors.verticalCenter: parent.verticalCenter
    visible: root.hiddenCount > 0
    width: 24
    height: Style.taskbarButton
    active: Panels.open === "tray"
    colorHover: Color.plateHover
    colorPressed: Color.platePressed
    onClicked: Panels.toggle("tray", root.bar.screen)
    NIcon {
      anchors.centerIn: parent
      icon: "chevron-up"
      pointSize: Style.fontSizeS
      rotation: Panels.open === "tray" ? 180 : 0
      Behavior on rotation {
        NumberAnimation {
          duration: Style.animationNormal
        }
      }
    }
    Tooltip {
      text: "Show hidden icons"
    }
  }
  Repeater {
    model: root.full ? trayPins.pinned : null
    delegate: TrayIcon {
      anchors.verticalCenter: parent ? parent.verticalCenter : undefined
      pins: trayPins
    }
  }

  // The language you type in, when there is more than one
  NPlate {
    id: language
    visible: root.full && Settings.language && Helper.language !== ""
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(32, spoken.implicitWidth + 16)
    height: Style.taskbarButton
    colorHover: Color.plateHover
    colorPressed: Color.platePressed
    onClicked: Controls.nextLanguage()
    NText {
      id: spoken
      anchors.centerIn: parent
      text: Helper.language.toUpperCase()
      pointSize: Style.fontSizeS
    }
    Tooltip {
      text: Helper.languageName + "\nClick for the next one"
    }
  }
  NPlate {
    id: quick
    visible: root.full
    anchors.verticalCenter: parent.verticalCenter
    width: icons.implicitWidth + 16
    height: Style.taskbarButton
    active: Panels.open === "quick"
    colorHover: Color.plateHover
    colorPressed: Color.platePressed
    stroke: hovering || active ? Color.plateStroke : "transparent"
    onClicked: Panels.toggle("quick", root.bar.screen)
    onWheel: delta => Controls.nudgeVolume(delta)
    Row {
      id: icons
      anchors.centerIn: parent
      spacing: 8
      NIcon {
        icon: Controls.netIcon
        awake: quick.hovering
      }
      NIcon {
        icon: Controls.volumeIcon
        awake: quick.hovering
      }
      NIcon {
        visible: Power.available
        icon: Power.icon
        color: Power.low ? Color.attention : Color.text
      }
      NText {
        visible: Power.available && Settings.batteryNumber
        anchors.verticalCenter: parent.verticalCenter
        text: Power.percent + "%"
        pointSize: Style.fontSizeS
      }
    }
    Tooltip {
      text: (S.Network.ssid || (S.Network.kind === "ethernet" ? "Ethernet" : "Not connected")) + "\nSpeakers: " + (S.AudioOutput.muted ? "muted" : S.AudioOutput.volume + "%") + (Power.available ? "\nBattery: " + Power.text : "")
    }
  }

  // An app uses the microphone or the camera
  NPlate {
    id: inUse
    readonly property bool mic: Helper.usesMic.length > 0
    readonly property bool camera: Helper.usesCamera.length > 0
    visible: root.full && Settings.inUse && (mic || camera)
    anchors.verticalCenter: parent.verticalCenter
    width: dots.width + 14
    height: Style.taskbarButton
    colorHover: Color.plateHover
    colorPressed: Color.platePressed
    onClicked: Controls.goTo(camera ? "privacy-webcam" : "privacy-microphone")
    component Dot: Rectangle {
      width: 7
      height: 7
      radius: 3.5
    }
    Row {
      id: dots
      anchors.centerIn: parent
      spacing: 4
      Dot {
        visible: inUse.mic
        color: Color.listening
      }
      Dot {
        visible: inUse.camera
        color: Color.watching
      }
    }
    Tooltip {
      text: (inUse.mic ? ["Microphone in use by " + Helper.usesMic.join(", ")] : []).concat(inUse.camera ? ["Camera in use by " + Helper.usesCamera.join(", ")] : []).join("\n")
    }
  }

  NPlate {
    id: clockPlate
    anchors.verticalCenter: parent.verticalCenter
    width: clockRow.implicitWidth + 16
    height: Style.taskbarButton
    active: Panels.open === "calendar"
    colorHover: Color.plateHover
    colorPressed: Color.platePressed
    stroke: hovering || active ? Color.plateStroke : "transparent"
    onClicked: Panels.toggle("calendar", root.bar.screen)
    Row {
      id: clockRow
      anchors.centerIn: parent
      spacing: 8
      ClockFace {
        id: face
        room: Style.taskbarButton + 2
        anchors.verticalCenter: parent.verticalCenter
      }
      NIcon {
        visible: root.full
        anchors.verticalCenter: parent.verticalCenter
        icon: S.ControlCenter.dndActive ? "dnd" : "bell"
        awake: clockPlate.hovering
        color: S.Notifications.unread && !S.ControlCenter.dndActive ? Color.accent : Color.text
      }
    }
    Tooltip {
      text: face.now.toLocaleDateString(Qt.locale(), Locale.LongFormat)
    }
  }

  // Show desktop: the sliver in the corner
  Item {
    id: end
    readonly property bool pressable: enabled      // for the strip under a floating bar
    function press(): void {
      Panels.closeAll();
      Controls.showDesktop();
    }
    width: Style.inset > 0 ? 10 : 14
    height: parent.height
    enabled: Settings.corner
    Rectangle {
      anchors.centerIn: parent
      width: 1
      height: 16
      color: Color.strongStroke
      visible: corner.containsMouse
    }
    MouseArea {
      id: corner
      anchors.fill: parent
      hoverEnabled: true
      onClicked: end.press()
    }
  }
}
