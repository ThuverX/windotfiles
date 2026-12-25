pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Effects
import qs.Commons
import qs.Data

// The wallpaper that fills the picker, and how one turns into the next: it opens like a lens.
// Two pictures take turns; one is in front, the other loads behind it.
Item {
  id: root
  property var wall: null                // what you see, or what it is turning into
  readonly property bool ready: front.ready
  readonly property bool busy: change.running || rush.running || waiting || next !== null

  property var next: null                // asked for while still busy: { wall, x, y }
  property bool waiting: false           // for the picture behind to load
  property bool swapped: false
  readonly property Picture front: swapped ? second : first
  readonly property Picture behind: swapped ? first : second

  // Shows a wallpaper at once.
  function start(wall: var): void {
    change.stop();
    rush.stop();
    next = null;
    waiting = false;
    lens.at = 0;
    root.wall = wall;
    front.wall = wall;
    behind.wall = null;
  }
  // Turns into another one, from a point of the screen (0 to 1).
  function show(wall: var, x: real, y: real): void {
    next = { wall: wall, x: x, y: y };
    if (change.running)
      rush.restart();
    else if (!rush.running)
      begin();
  }
  function begin(): void {
    wall = next.wall;
    lens.origin = Qt.point(next.x, next.y);
    next = null;
    waiting = true;
    behind.wall = wall;
    open();
  }
  function open(): void {
    if (!waiting || !behind.settled)
      return;
    waiting = false;
    if (behind.ready)
      change.restart();
    else
      finish();                          // a picture that cannot be read: stay with this one
  }
  function finish(): void {
    if (lens.at >= 1) {
      swapped = !swapped;
      lens.at = 0;
    }
    if (next !== null) {
      begin();
      return;
    }
    behind.wall = null;                  // one large picture in memory is enough
  }

  component Picture: Item {
    id: picture
    property var wall: null
    readonly property bool soft: wall !== null && wall.moving
    readonly property bool ready: image.status === Image.Ready
    readonly property bool settled: ready || image.status === Image.Error || (wall !== null && wall.picture === "")
    onSettledChanged: root.open()
    // The one behind has to be drawn too, or the lens has nothing to show
    anchors.fill: parent
    z: root.front === picture ? 1 : 0
    visible: ready
    layer.enabled: true
    // Moving ones only have a small preview; large, it looks better out of focus than coarse
    Item {
      anchors.fill: parent
      layer.enabled: picture.soft
      layer.effect: MultiEffect {
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 40
        blur: 0.7
      }
      Image {
        id: image
        anchors.fill: parent
        asynchronous: true
        cache: false
        source: picture.wall ? Walls.url(picture.wall.picture) : ""
        fillMode: Image.PreserveAspectCrop
        // Enough for a picture that is taller or wider than the screen; 0 is its own size
        sourceSize.width: picture.soft ? 0 : Math.ceil(root.width * Screen.devicePixelRatio * 1.34)
      }
    }
  }
  Picture {
    id: first
  }
  Picture {
    id: second
  }

  ShaderEffect {
    id: lens
    property real at: 0
    property real aspect: width / Math.max(1, height)
    property point origin: Qt.point(0.5, 0.5)
    property var from: root.front
    property var to: root.behind
    anchors.fill: parent
    z: 2
    visible: at > 0
    blending: false
    fragmentShader: Qt.resolvedUrl("../../../assets/shaders/wall.frag.qsb")
  }
  NumberAnimation {
    id: change
    target: lens
    property: "at"
    from: 0
    to: 1
    duration: Style.ms(900)
    onFinished: root.finish()
  }
  // Something else was asked for: get this one over with
  NumberAnimation {
    id: rush
    target: lens
    property: "at"
    to: 1
    duration: Style.ms(130)
    onStarted: change.stop()
    onFinished: root.finish()
  }
}
