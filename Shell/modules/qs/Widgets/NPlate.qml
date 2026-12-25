pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// The one hit surface everything clickable is made of (Octalia had this written out again in every
// button): a rounded plate that fades in on hover and dims on press. Children sit on top of it.
Item {
  id: root
  property bool active: false            // drawn as selected or open
  property real radius: Style.control
  property color colorIdle: "transparent"
  property color colorHover: Color.subtleHover
  property color colorPressed: Color.subtlePressed
  property color colorActive: Color.plateActive
  property color stroke: "transparent"
  readonly property alias hovering: mouse.containsMouse
  readonly property alias pressed: mouse.pressed
  property alias acceptedButtons: mouse.acceptedButtons
  default property alias content: holder.data

  property NSorter sorter: null           // set these two to let it be dragged into another place
  property int place: -1
  readonly property bool held: sorter !== null && place >= 0 && sorter.from === place

  readonly property bool pressable: true
  function press(): void {
    clicked({ x: width / 2, y: height / 2, modifiers: 0, button: Qt.LeftButton });
  }
  signal clicked(var mouse)
  signal rightClicked(var mouse)
  signal middleClicked(var mouse)
  // A double click is two clicks, unless this is set: then the second comes as doubleClicked.
  property bool doubles: false
  signal doubleClicked(var mouse)
  signal entered
  signal exited
  signal wheel(int delta)

  opacity: enabled ? 1 : 0.4

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: mouse.pressed ? root.colorPressed : root.active ? root.colorActive : mouse.containsMouse ? root.colorHover : root.colorIdle
    border.width: 1
    border.color: root.stroke
    Behavior on color {
      ColorAnimation {
        duration: Style.animationFast
      }
    }
  }
  // Expressive: a press spreads from where you put it.
  Loader {
    id: ripple
    property point from: Qt.point(0, 0)
    anchors.fill: parent
    active: false
    sourceComponent: NRipple {
      radius: root.radius
      from: ripple.from
      ink: root.colorIdle.a > 0.5 && root.colorIdle.hslLightness > 0.6 ? "#000000" : "#ffffff"
      onDone: ripple.active = false
    }
  }
  Item {
    id: holder
    anchors.fill: parent
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    property point grabbed: Qt.point(0, 0)    // in the window: the plate itself moves while you drag
    property bool dragged: false
    preventStealing: root.held
    onPressed: event => {
      dragged = false;
      grabbed = mapToItem(null, event.x, event.y);
      if (Style.expressive) {
        ripple.active = false;
        ripple.from = Qt.point(event.x, event.y);
        ripple.active = true;
      }
    }
    onPositionChanged: event => {
      if (!pressed || !root.sorter || root.place < 0 || !(event.buttons & Qt.LeftButton))
        return;
      const at = mapToItem(null, event.x, event.y);
      const x = at.x - grabbed.x, y = at.y - grabbed.y;
      if (!dragged && Math.abs(x) + Math.abs(y) > 10) {
        dragged = true;
        root.sorter.start(root.place);
      }
      if (dragged)
        root.sorter.drag(x, y);
    }
    onReleased: if (dragged)
      root.sorter.drop()
    onCanceled: if (dragged)
      root.sorter.cancel()
    onEntered: root.entered()
    onExited: root.exited()
    onClicked: event => {
      if (!dragged)
        send(event);
    }
    function send(event: var): void {
      if (event.button === Qt.RightButton)
        root.rightClicked(event);
      else if (event.button === Qt.MiddleButton)
        root.middleClicked(event);
      else
        root.clicked(event);
    }
    // Qt sends no `clicked` for the second one
    onDoubleClicked: event => {
      if (root.doubles)
        root.doubleClicked(event);
      else
        send(event);
    }
    onWheel: event => {
      root.wheel(event.angleDelta.y);
      event.accepted = false;
    }
  }
}
