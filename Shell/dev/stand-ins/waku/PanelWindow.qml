// A window of the shell, drawn as an item on the Desk, with the blur, corners and shadow Windows gives it.
import QtQuick
import QtQuick.Effects

QtObject {
  id: w
  component A: QtObject {
    property bool left
    property bool right
    property bool top
    property bool bottom
  }
  component M: QtObject {
    property int left
    property int right
    property int top
    property int bottom
  }
  readonly property A anchors: A {}
  readonly property M margins: M {}
  property string name
  property var screen: ScreenList.primary
  property color color: "white"
  property bool visible: true
  property int implicitWidth: 100
  property int implicitHeight: 100
  readonly property int width: anchors.left && anchors.right ? (screen ?? ScreenList.primary).width - margins.left - margins.right :
                                                               implicitWidth

  readonly property int height: implicitHeight
  property int backdrop
  readonly property bool blurred: backdrop === 1 && !Desk.plain
  property int layer: 2
  property int keyboardFocus
  property int exclusionMode
  property int exclusiveZone
  property bool dismissOnBlur
  property bool dismissOnEscape
  property int hideDelay
  property bool backingWindowVisible: false
  property var backingWindow: null
  property alias contentItem: body
  default property alias data: body.data
  onVisibleChanged: sync()
  onLayerChanged: if (backingWindowVisible)
                    frame.z = layer < 2 ? 0 : ++Desk.top

  Component.onCompleted: {
    Desk.windows = Desk.windows.concat([w]);
    sync();
  }
  function sync() {
    if (visible) {
      t.stop();
      if (!backingWindowVisible) {
        frame.z = ++Desk.top;
        backingWindowVisible = true;
      }
    } else if (hideDelay > 0)
      t.restart();
    else
      backingWindowVisible = false;
  }
  function hit(x, y) {
    return x >= frame.x && x < frame.x + frame.width && y >= frame.y && y < frame.y + frame.height;
  }
  function itemRect(i) {
    const p = i.mapToItem(body, 0, 0);
    return Qt.rect(p.x, p.y, i.width, i.height);
  }
  property Timer _t: Timer {
    id: t
    interval: w.hideDelay
    onTriggered: w.backingWindowVisible = false
  }
  property Item _f: Item {
    id: frame
    parent: Desk.scene
    visible: w.backingWindowVisible
    width: w.width
    height: w.height
    x: w.anchors.left ? w.margins.left : w.anchors.right ? (w.screen ?? ScreenList.primary).width - w.margins.right - width : ((w.screen ?? ScreenList.primary).width - width) / 2
    y: (w.screen ?? ScreenList.primary).height - w.margins.bottom - height
    // what Windows does for a blurred window: blur, 8 px corners, a hairline and a shadow
    RectangularShadow {
      anchors.fill: parent
      radius: 8
      blur: 32
      offset.y: 8
      color: "#66000000"
      visible: w.blurred && !(w.name === "taskbar" && w.margins.bottom < 0)
    }
    ShaderEffectSource {
      id: src
      anchors.fill: parent
      sourceItem: w.blurred ? Desk.under : null
      visible: false
      sourceRect: Qt.rect(frame.x - 64, frame.y - 64, frame.width + 128, frame.height + 128)
      textureSize: Qt.size((frame.width + 128) / 4, (frame.height + 128) / 4)
    }
    Item {
      anchors.fill: parent
      clip: true
      layer.enabled: w.blurred
      layer.smooth: true
      layer.textureSize: Qt.size(Math.ceil(width * 1.6), Math.ceil(height * 1.6))
      layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: m
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
      }
      MultiEffect {
        visible: w.blurred
        x: -64
        y: -64
        width: frame.width + 128
        height: frame.height + 128
        source: src
        blurEnabled: true
        blur: 1
        blurMax: 64
        autoPaddingEnabled: false
      }
      Item {
        id: body
        anchors.fill: parent
      }
    }
    Rectangle {
      id: m
      anchors.fill: parent
      radius: 8
      antialiasing: true
      layer.enabled: w.blurred
      layer.textureSize: Qt.size(Math.ceil(width * 1.6), Math.ceil(height * 1.6))
      visible: false
    }
    Rectangle {
      anchors.fill: parent
      radius: 8
      visible: w.blurred
      color: "transparent"
      border.color: "#40757575"
      border.width: 1
    }
  }
}
