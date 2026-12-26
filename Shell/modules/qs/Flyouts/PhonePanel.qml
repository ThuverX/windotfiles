pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Effects
import waku
import qs.Commons
import qs.Data
import qs.Widgets

// The phone, beside Start while it is connected: its battery, ways into Phone Link, and what happened on it,
// over the phone's own wallpaper. A window without focus, so Start stays open while you use it; it comes and goes with Start.
PanelWindow {
  id: root
  required property Flyout start
  readonly property int space: 12
  readonly property int panelWidth: 296
  readonly property real screenWidth: start.screen ? start.screen.width : 1920
  readonly property real screenHeight: start.screen ? start.screen.height : 1080
  readonly property real rightOf: start.originX + start.panelWidth + space
  // To the right of Start, else to the left, else on top of it
  readonly property string side: rightOf + panelWidth + space <= screenWidth ? "right" : start.originX - space - panelWidth >= space ? "left" : "top"
  readonly property bool onTop: side === "top"
  readonly property real highest: screenHeight - Style.above - space - (onTop ? start.panelHeight + space : 0)
  readonly property int panelHeight: Math.min(highest, onTop ? 440 : Math.max(440, start.panelHeight))
  readonly property bool fits: panelHeight >= 300
  readonly property int tuck: onTop ? 0 : start.tuck
  // Expressive: it comes up a little behind Start, and what is on it follows.
  readonly property real rise: Style.expressive ? start.slide * start.slide : start.slide
  readonly property bool shown: visible && rise > 0.08
  property real arrive: 1
  onShownChanged: if (shown && Style.expressive)
    settle.restart()
  property NumberAnimation _settle: NumberAnimation {
    id: settle
    target: root
    property: "arrive"
    from: 0
    to: 1
    duration: Style.ms(900)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }

  name: "win-phone"
  screen: start.screen
  visible: start.visible && fits && Phone.connected
  anchors.left: true
  anchors.bottom: true
  margins.left: Math.round(side === "right" ? rightOf : side === "left" ? start.originX - space - panelWidth : screenWidth - panelWidth - space)
  margins.bottom: Math.round(onTop ? start.margins.bottom + start.implicitHeight + space : start.restingGap - tuck - (1 - rise) * start.drop(panelHeight))
  implicitWidth: panelWidth
  implicitHeight: panelHeight + tuck
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: WlrKeyboardFocus.None
  hideDelay: Style.leave
  color: "transparent"
  backdrop: Backdrop.Blur
  onBackingWindowVisibleChanged: if (backingWindowVisible)
    Qt.callLater(() => Panels.raiseTaskbar())

  function go(url: string): void {
    Phone.open(url);
    Panels.closeAll();
  }

  Item {
    anchors.fill: parent
    clip: true
    NAcrylic {
      anchors.fill: parent
      tint: root.start.glass
    }
    // The wallpaper, blurred. It is blurred once; Expressive only makes that picture larger and smaller.
    Item {
      id: wall
      anchors.fill: parent
      visible: false
      layer.enabled: true
      layer.textureSize: Qt.size(width / 2, height / 2)
      Image {
        id: picture
        anchors.fill: parent
        source: Phone.wallpaper
        sourceSize.height: 320
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: if (status === Image.Error)
          Phone.cannotShow(String(source))
      }
    }
    MultiEffect {
      // Part of the glass, so the colour of the theme and what is behind the panel come through
      opacity: Style.tint(0.4)
      scale: 1.3 - 0.3 * root.arrive
      anchors.fill: parent
      anchors.margins: -48
      source: wall
      visible: picture.status === Image.Ready
      blurEnabled: true
      blur: 1
      blurMax: 64
      saturation: 0.2
      autoPaddingEnabled: false
    }
    Rectangle {
      anchors.fill: parent
      visible: picture.status === Image.Ready
      gradient: Gradient {
        GradientStop {
          position: 0
          color: Color.dark ? "#40000000" : "#a0ffffff"
        }
        GradientStop {
          position: 1
          color: Color.dark ? "#70000000" : "#c0ffffff"
        }
      }
    }

    // ---- the phone itself
    NReveal {
      id: head
      on: root.shown
      x: 18
      y: 20
      width: parent.width - 36
      height: 104
      Rectangle {
        id: body
        width: 52
        height: 104
        radius: 11
        color: "#0c0c0e"
        border.color: "#50ffffff"
        NRounded {
          anchors.fill: parent
          anchors.margins: 3
          radius: 8
          Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Color.accent, 0.35)
          }
          Image {
            anchors.fill: parent
            source: Phone.wallpaper
            sourceSize.height: 220
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }
        }
        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 8
          width: 5
          height: 5
          radius: 3
          color: "#0c0c0e"
        }
        // The phone shows its screen, live, in a window of Phone Link.
        NPlate {
          anchors.fill: parent
          radius: body.radius
          colorHover: "#2effffff"
          colorPressed: "#14ffffff"
          onClicked: root.go(Phone.screen)
        }
      }
      Column {
        anchors.verticalCenter: parent.verticalCenter
        x: 68
        width: parent.width - x
        spacing: 8
        NText {
          width: parent.width
          text: Phone.name
          family: Look.now.head
          pointSize: Style.fontSizeXL
          font.weight: Look.now.strong
          wrapMode: Text.Wrap
          maximumLineCount: 2
        }
        Row {
          spacing: 8
          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            height: 5
            radius: 3
            color: Color.over("#40ffffff")
            Rectangle {
              width: parent.width * Phone.battery / 100 * root.arrive
              height: parent.height
              radius: 3
              color: Phone.battery <= 20 ? "#ff8f6b" : Color.accent
            }
          }
          NText {
            text: Phone.battery + "%"
            pointSize: Style.fontSizeS
          }
        }
      }
    }

    // ---- ways in
    Row {
      id: links
      readonly property real cell: (root.panelWidth - 28 - 2 * spacing) / 3
      x: 14
      y: head.y + head.height + 20
      spacing: 6
      Repeater {
        model: Phone.links
        NReveal {
          id: way
          required property var modelData
          required property int index
          on: root.shown
          order: 1 + index
          width: links.cell
          height: 66
          NPlate {
            id: key
            anchors.fill: parent
            colorIdle: Color.over("#1fffffff")
            colorHover: Color.over("#33ffffff")
            onClicked: root.go(way.modelData.url)
            NIcon {
              y: 12
              anchors.horizontalCenter: parent.horizontalCenter
              icon: way.modelData.icon
              pointSize: Style.fontSizeXL
              awake: key.hovering
            }
            NText {
              y: 40
              width: parent.width
              leftPadding: 4
              rightPadding: 4
              horizontalAlignment: Text.AlignHCenter
              text: way.modelData.text
              pointSize: Style.fontSizeS
            }
          }
        }
      }
    }

    // ---- what happened on it
    ListView {
      id: recent
      x: 8
      y: links.y + links.height + 14
      width: parent.width - 16
      height: Math.max(0, root.panelHeight - 10 - y)
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      model: Phone.recent
      delegate: NReveal {
        id: event
        required property var modelData
        required property int index
        on: root.shown
        order: 4 + index
        width: recent.width
        height: 54
        NPlate {
          anchors.fill: parent
          colorHover: Color.over("#26ffffff")
          onClicked: root.go(event.modelData.url)
          NRounded {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 6
            Rectangle {
              anchors.fill: parent
              color: Color.over("#26ffffff")
            }
            NIcon {
              anchors.centerIn: parent
              icon: event.modelData.icon
            }
            Image {
              anchors.fill: parent
              source: event.modelData.picture
              sourceSize: Qt.size(68, 68)
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
            }
          }
          Column {
            anchors.verticalCenter: parent.verticalCenter
            x: 54
            width: parent.width - x - 10
            NText {
              width: parent.width
              text: event.modelData.title || "New photo"
            }
            NText {
              width: parent.width
              visible: text !== ""
              text: Settings.noteText ? event.modelData.body : ""
              pointSize: Style.fontSizeS
              color: Color.textSecondary
            }
          }
        }
      }
    }
    // On its way out nothing in it can be pressed any more.
    MouseArea {
      anchors.fill: parent
      visible: !root.visible
      acceptedButtons: Qt.AllButtons
    }
  }
}
