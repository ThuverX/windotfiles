import QtQuick 6.10
import qs.Commons
import qs.Data

// One app: pinned, running, or a group of windows. `model` is the row of waku's TaskbarModel.
TaskbarItem {
  id: root
  required property var model
  active: model.active || Starter.starting[model.uniqueId] === true    // at once, before there is a window
  running: model.running
  onRunningChanged: if (running)
    Starter.arrived(TaskPins.pinOfWindow(model) || model.uniqueId)
  stacked: model.windowCount > 1
  attention: model.flashing

  // Going to an app and leaving it both mean that you saw what was new there.
  readonly property bool front: model.active
  onFrontChanged: Pings.seen(model)

  // Expressive: a new button opens up between the others. waku makes one for a pin that starts to run too,
  // but there the button was already.
  property real grown: 1
  width: cell * grown
  scale: 0.4 + 0.6 * grown
  opacity: grown
  Component.onCompleted: {
    if (running)
      Starter.arrived(TaskPins.pinOfWindow(model) || model.uniqueId);
    if (Style.expressive && TaskPins.pinOfWindow(model) === "")
      growing.start();
  }
  NumberAnimation {
    id: growing
    target: root
    property: "grown"
    from: 0
    to: 1
    duration: Style.ms(360)
    easing.type: Easing.OutCubic
  }

  // Some windows have no icon of their own; Start may know the app.
  Image {
    visible: icon.status === Image.Error
    anchors.centerIn: parent
    width: icon.width
    height: width
    source: visible ? Apps.iconFor(root.model) : ""
    sourceSize: Qt.size(64, 64)
    mipmap: true
  }
  Image {
    id: icon
    anchors.centerIn: parent
    width: Math.min(Style.taskbarIcon, root.side - 6)
    height: width
    source: root.model.iconUrl
    cache: false
    smooth: true
    mipmap: true
  }
  Ping {
    anchors.horizontalCenter: icon.right
    anchors.verticalCenter: icon.top
    anchors.verticalCenterOffset: 2
    z: 1
    count: Pings.of(root.model)
    dot: root.model.flashing && !root.model.active && Settings.pings
  }
  // Download and copy progress fills the button from the left, as Windows draws it.
  Rectangle {
    readonly property bool busy: root.model.progressState === "indeterminate"
    visible: root.model.progressState !== "none"
    x: 1
    y: 1
    z: -1
    height: parent.height - 2
    width: (parent.width - 2) * (busy ? 1 : root.model.progress)
    radius: Style.control - 1
    color: root.model.progressState === "error" ? "#66e81123" : root.model.progressState === "paused" ? "#66ffb900" : "#5516c60c"
  }
}
