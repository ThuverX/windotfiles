import QtQuick 6.10
import waku
import qs.Commons
import qs.Widgets
import qs.Data

// The wallpaper picker. The windows clear away, the wallpaper fills the screen, and what you choose on
// the shelf becomes the wallpaper in front of you.
//   Left, Right, wheel   another one            Down, Up   open and close three more rows
//   type                 find by name           Enter      keep it; so does a click on the chosen one
//   Space, or a click on the wallpaper          hide everything and just look
//   Escape               clear the search, or leave the wallpaper as it was
//
// Windows fades a new wallpaper itself, late and over everything on the desktop, and Wallpaper Engine
// needs a moment to load. So once you chose, the picker drops behind your windows at once and stays there,
// just over the desktop, until that is over: you can go on, and never see the old one flash back.
PanelWindow {
  id: root
  property string kind: "all"
  property string query: ""
  property int current: 0
  property bool touched: false           // you chose something, so a late list must not move you
  property bool keeping: false
  property bool controls: false          // the shelf and the bar are up
  property bool shown: false             // the picker covers the desktop

  readonly property var everything: Walls.pictures.concat(Walls.moving)
  readonly property var walls: {
    const words = query.toLowerCase().split(/\s+/).filter(w => w !== "");
    return everything.filter(wall => (kind === "all" || wall.moving === (kind === "moving"))
      && words.every(word => wall.name.toLowerCase().includes(word)));
  }
  readonly property var chosen: walls[current] ?? null

  name: "win-wallpaper"
  visible: false
  property var on: null                  // the screen it is on
  screen: on ?? ScreenList.primary
  anchors.left: true
  anchors.right: true
  anchors.top: true
  anchors.bottom: true
  implicitHeight: screen ? screen.height : 1080
  exclusionMode: ExclusionMode.Ignore
  layer: keeping ? WlrLayer.Bottom : WlrLayer.Overlay
  keyboardFocus: keeping ? WlrKeyboardFocus.None : WlrKeyboardFocus.OnDemand
  dismissOnBlur: !keeping
  property bool atOnce: false
  hideDelay: atOnce ? 0 : Style.ms(320)
  color: "transparent"
  backdrop: Backdrop.None

  // ---- opening and closing
  property Connections _walls: Connections {
    target: Walls
    function onShowingChanged(): void {
      if (Walls.showing)
        root.begin();
    }
    function onApplied(): void {
      if (root.keeping)
        hold.restart();
    }
  }
  function begin(): void {
    // Still behind the windows from the last time. It has to go first, or waku does not give it the focus.
    if (visible) {
      const wanted = Walls.showing;
      atOnce = true;
      visible = false;
      atOnce = false;
      Walls.showing = wanted;
      return;                            // and that begins again
    }
    on = Walls.showing;
    kind = "all";
    query = "";
    keeping = false;
    touched = false;
    controls = false;
    shelf.expanded = false;
    find();
    visible = true;
    keys.forceActiveFocus();
    patience.restart();
  }
  // Nothing appears before the picture is there, or it has kept you waiting.
  function appear(): void {
    if (!visible || shown)
      return;
    patience.stop();
    shown = true;
    controls = true;
  }
  function leave(): void {
    visible = false;
  }
  onVisibleChanged: if (!visible) {
    shown = false;
    controls = false;
    settle.stop();
    hold.stop();
    giveUp.stop();
    keeping = false;
    Walls.showing = null;
  }

  // ---- choosing
  // Goes to the wallpaper you have now, or stays with the one you chose, after the list changed.
  function find(): void {
    const kept = touched && stage.wall ? walls.findIndex(w => w.path === stage.wall.path) : walls.findIndex(w => Walls.isNow(w));
    current = Math.max(0, kept);
    shelf.settle();
    const wall = walls[current];
    if (!wall)
      return;
    if (!stage.wall || !shown)
      stage.start(wall);
    else if (wall.path !== stage.wall.path)
      settle.restart();
  }
  onWallsChanged: Qt.callLater(refind)   // once the shelf has the new list too
  function refind(): void {
    if (visible && !keeping)
      find();
  }
  function pick(index: int): void {
    const next = Math.max(0, Math.min(walls.length - 1, index));
    if (keeping || walls.length === 0 || next === current)
      return;
    touched = true;
    current = next;
    settle.restart();
  }
  function shuffle(): void {
    if (walls.length > 1)
      pick((current + 1 + Math.floor(Math.random() * (walls.length - 1))) % walls.length);
  }
  // Turns the stage into the chosen one, out of its card.
  function turn(): void {
    if (!chosen || (stage.wall && chosen.path === stage.wall.path && !stage.next))
      return;
    const from = shelf.mapToItem(stage, shelf.centreOfCurrent());
    stage.show(chosen, from.x / width, from.y / height);
  }

  // ---- keeping
  function keep(): void {
    if (keeping || !chosen)
      return;
    if (Walls.isNow(chosen)) {
      leave();
      return;
    }
    if (settle.running) {
      settle.stop();
      turn();
    }
    keeping = true;
    controls = false;
    Walls.showing = null;                // so it can be asked for again
    giveUp.restart();
    Walls.keep(chosen);
  }

  property Timer _patience: Timer {
    id: patience
    interval: 700
    onTriggered: root.appear()
  }
  // Holding an arrow key runs along the shelf; the wallpaper follows once you slow down.
  property Timer _settle: Timer {
    id: settle
    interval: 130
    onTriggered: root.turn()
  }
  // From the moment the wallpaper is handed over until it is really there.
  property Timer _hold: Timer {
    id: hold
    interval: 1900
    onTriggered: stage.busy ? restart() : root.leave()
  }
  property Timer _giveUp: Timer {
    id: giveUp
    interval: 20000
    onTriggered: root.leave()
  }

  Item {
    anchors.fill: parent
    opacity: root.shown ? 1 : 0
    Behavior on opacity {
      NumberAnimation {
        duration: Style.ms(300)
        easing.type: Easing.InOutQuad
      }
    }
    WallStage {
      id: stage
      anchors.fill: parent
      onReadyChanged: if (ready)
        root.appear()
    }
    MouseArea {
      anchors.fill: parent
      onClicked: if (!root.keeping)
        root.controls = !root.controls
    }

    Item {
      id: panel
      property real up: root.controls ? 1 : 0
      width: parent.width
      height: shelf.height + 194
      y: parent.height - height * up
      opacity: Math.min(1, up * 1.4)
      visible: up > 0
      Behavior on up {
        NumberAnimation {
          duration: Style.ms(root.controls ? 420 : 240)
          easing.type: Easing.BezierSpline
          easing.bezierCurve: Style.decelerate
        }
      }
      // Enough of it to read on any picture
      readonly property color shade: Color.dark ? "#000000" : "#ffffff"
      Rectangle {
        anchors.fill: parent
        gradient: Gradient {
          GradientStop { position: 0; color: Qt.alpha(panel.shade, 0) }
          GradientStop { position: 0.3; color: Qt.alpha(panel.shade, 0.502) }
          GradientStop { position: 1; color: Qt.alpha(panel.shade, 0.878) }
        }
      }
      WallShelf {
        id: shelf
        y: 64
        width: parent.width
        walls: root.walls
        current: root.current
        onPicked: index => index === root.current ? root.keep() : root.pick(index)
      }
      WallBar {
        y: shelf.y + shelf.height + 34
        width: parent.width
        wall: root.chosen
        number: root.current + 1
        count: root.walls.length
        kind: root.kind
        query: root.query
        expanded: shelf.expanded
        roomForMore: shelf.rows > 1
        onKindPicked: kind => root.kind = kind
        onQueryCleared: root.query = ""
        onExpand: shelf.expanded = !shelf.expanded
        onShuffle: root.shuffle()
        onKeep: root.keep()
        onFolder: {
          root.leave();
          Walls.chooseFolder();
        }
      }
    }
    NText {
      anchors.horizontalCenter: parent.horizontalCenter
      y: parent.height - 80
      visible: root.keeping && root.chosen !== null && root.chosen.moving && !hold.running
      text: "Starting Wallpaper Engine\u2026"
      style: Text.Outline
      color: "#ffffff"
      styleColor: "#60000000"
    }

    WheelHandler {
      property int turned: 0
      onWheel: event => {
        turned += event.angleDelta.y !== 0 ? event.angleDelta.y : -event.angleDelta.x;
        const steps = Math.trunc(turned / 120);
        turned -= steps * 120;
        if (shelf.expanded)
          shelf.scrollBy(-steps);
        else
          root.pick(root.current - steps);
      }
    }
    Item {
      id: keys
      focus: true
      readonly property var steps: ({
          [Qt.Key_Left]: () => root.pick(root.current - 1),
          [Qt.Key_Right]: () => root.pick(root.current + 1),
          [Qt.Key_Down]: () => shelf.expanded ? root.pick(root.current + shelf.columns) : shelf.expanded = shelf.rows > 1,
          [Qt.Key_Up]: () => shelf.row > 0 && shelf.expanded ? root.pick(root.current - shelf.columns) : shelf.expanded = false,
          [Qt.Key_PageDown]: () => root.pick(root.current + shelf.columns * shelf.rowsShown),
          [Qt.Key_PageUp]: () => root.pick(root.current - shelf.columns * shelf.rowsShown),
          [Qt.Key_Home]: () => root.pick(0),
          [Qt.Key_End]: () => root.pick(root.walls.length - 1),
          [Qt.Key_Return]: () => root.keep(),
          [Qt.Key_Enter]: () => root.keep(),
          [Qt.Key_Backspace]: () => root.query = root.query.slice(0, -1),
          [Qt.Key_Escape]: () => root.query !== "" ? root.query = "" : root.leave()
        })
      Keys.onPressed: event => {
        const step = steps[event.key];
        event.accepted = true;
        if (step)
          step();
        else if (event.key === Qt.Key_Space && root.query === "")
          root.controls = !root.controls;
        else if (event.text >= " " && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier)) && !root.keeping)
          root.query += event.text;
        else
          event.accepted = false;
      }
    }
  }
}
