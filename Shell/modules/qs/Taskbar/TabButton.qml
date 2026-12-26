import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// Index: a window as a labelled tab. The one in front is lighter and has a line along the top.
Item {
  id: root
  required property var model
  property int cell: 180
  readonly property bool narrow: cell < 80
  readonly property bool pressable: true
  readonly property alias plate: surface
  property alias sorter: surface.sorter
  property alias place: surface.place
  z: surface.held ? 1 : 0
  transform: NShift {
    sorter: root.sorter
    place: root.place
  }
  signal clicked
  signal rightClicked
  signal middleClicked
  signal entered
  signal exited
  function press(): void {
    clicked();
  }
  readonly property bool running: model.running
  readonly property bool front: model.active
  onFrontChanged: Pings.seen(model)
  onRunningChanged: arrive()
  Component.onCompleted: arrive()
  function arrive(): void {
    if (running)
      Starter.arrived(TaskPins.pinOfWindow(model) || model.uniqueId);
  }
  width: running && !narrow ? cell : 36
  height: Style.taskbar
  Behavior on width {
    NumberAnimation {
      duration: Style.enter
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  NPlate {
    id: surface
    anchors.fill: parent
    anchors.rightMargin: 1
    radius: 0
    active: root.model.active || root.model.flashing || Starter.starting[root.model.uniqueId] === true
    colorHover: Color.over("#12ffffff")
    colorActive: root.model.flashing ? "#55e81123" : Color.over("#20ffffff")
    onClicked: root.clicked()
    onRightClicked: root.rightClicked()
    onMiddleClicked: root.middleClicked()
    onEntered: root.entered()
    onExited: root.exited()
    Rectangle {
      width: parent.width
      height: 2
      visible: root.model.active
      color: Color.accent
    }
    Rectangle {
      anchors.bottom: parent.bottom
      visible: root.model.progressState !== "none"
      width: parent.width * root.model.progress
      height: 2
      color: root.model.progressState === "error" ? "#e81123" : "#7ad17a"
    }
    Ping {
      x: 18
      y: parent.height / 2 - 14
      z: 1
      count: Pings.of(root.model)
      dot: root.model.flashing && !root.model.active && Settings.pings
    }
    Image {
      x: 10
      anchors.verticalCenter: parent.verticalCenter
      width: 16
      height: 16
      source: root.model.iconUrl
      cache: false
      mipmap: true
      opacity: root.model.minimized ? 0.5 : 1
    }
    NText {
      visible: root.width > 80
      x: 34
      width: parent.width - 42
      height: parent.height
      text: root.model.title
      pointSize: Style.fontSizeS
      color: root.model.active ? Color.text : Color.textSecondary
    }
  }
}
