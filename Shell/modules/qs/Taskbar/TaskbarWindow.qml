pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import qs.Commons
import qs.Widgets
import qs.Data

// The taskbar of one screen: flush with the edge, floating, or only as wide as it needs to be.
PanelWindow {
  id: root
  property bool full: true               // the primary one, with the tray
  property var previews: null
  readonly property bool floating: Style.inset > 0
  readonly property bool hug: Look.bar.hug
  readonly property bool centered: Look.centered

  // waku rounds the corners of every blurred window. A flush taskbar has square ones, so the window
  // runs 8 px past the screen on each free side and the rounding falls outside.
  readonly property int bleed: floating ? 0 : 8
  readonly property int bleedLeft: neighbour(-1) ? 0 : bleed
  readonly property int bleedRight: neighbour(1) ? 0 : bleed
  function neighbour(side: int): bool {
    if (!screen)
      return false;
    for (const other of ScreenList.screens) {
      const touches = side < 0 ? other.x + other.width === screen.x : other.x === screen.x + screen.width;
      if (touches && other.y < screen.y + screen.height && other.y + other.height > screen.y)
        return true;
    }
    return false;
  }
  readonly property int screenWidth: screen ? screen.width : 1920
  readonly property real originX: hug ? (screenWidth - implicitWidth) / 2 : floating ? Style.inset : -bleedLeft
  // The centre of an item, in the coordinates of this screen.
  function centreOf(item: Item): real {
    return itemRect(item).x + item.width / 2 + originX;
  }

  name: "taskbar"
  anchors.left: !hug
  anchors.right: !hug
  anchors.bottom: true
  margins.left: floating ? Style.inset : -bleedLeft
  margins.right: floating ? Style.inset : -bleedRight
  margins.bottom: floating ? Style.inset : -bleed
  implicitWidth: Math.round(hugWidth)
  implicitHeight: Style.taskbar + bleed
  exclusionMode: ExclusionMode.Normal
  // waku adds the bottom margin to this. Windows end up clear of Style.taskbarSpace, or reach one pixel
  // behind a flush taskbar, so that no rounding on a scaled screen can leave a line of wallpaper.
  exclusiveZone: Style.taskbar + (floating ? Style.inset : bleed - 1)
  color: "transparent"
  backdrop: Backdrop.Blur
  readonly property real rightEdge: hug ? (screenWidth - hugWidth) / 2 : 0
  onRightEdgeChanged: if (full)
    Panels.rightEdge = rightEdge
  property real hugWidth: middle.width + tray.width + 32
  Behavior on hugWidth {
    enabled: root.hug
    NumberAnimation {
      duration: Style.enter
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }

  // Changing the layer makes waku raise the window without giving it the focus.
  layer: WlrLayer.Top
  property Connections _panels: Connections {
    target: Panels
    function onRaiseTaskbar(): void {
      root.layer = root.layer === WlrLayer.Top ? WlrLayer.Overlay : WlrLayer.Top;
    }
  }

  property EdgeStrip _edge: EdgeStrip {
    visible: root.floating
    screen: root.screen
    offset: root.originX
    strip: content
  }
  property BarMenus _menus: BarMenus {
    id: menus
    screen: root.screen
  }

  Item {
    anchors.fill: parent
    NCoverWash {
      anchors.fill: parent
      visible: Look.bar.key === "cover" && Player.here
      pale: !Color.dark
      dim: pale ? 0.6 : 0.35
    }
    NAcrylic {
      anchors.fill: parent
      tint: Color.taskbarGlass
      tintOpacity: Look.bar.key === "cover" && Player.here ? 0.25 : Look.bar.glassTint
    }
    Rectangle {
      visible: Look.bar.key === "windows"
      width: parent.width
      height: 1
      color: Color.dark ? "#14ffffff" : "#14000000"
    }

    Item {
      id: content
      x: root.bleedLeft
      width: parent.width - root.bleedLeft - root.bleedRight
      height: Style.taskbar

      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
          Panels.closeAll();
          if (mouse.button === Qt.RightButton)
            Panels.menuRequested(root.screen, mouse.x + root.originX + root.bleedLeft, menus.taskbar());
        }
      }
      DayLine {
        visible: Look.bar.dayLine
        width: parent.width
        bar: root
      }

      Row {
        id: middle
        // Centred on the screen, and pushed left when it would run into the tray.
        x: {
          if (root.hug)
            return 8;
          if (root.centered)
            return Math.max(4, Math.min((content.width - width) / 2, tray.x - width - 8));
          if (root.floating)
            return 6;
          return Look.bar.apps === "tab" ? 0 : 4;
        }
        height: Style.taskbar
        Behavior on x {
          enabled: !root.hug
          NumberAnimation {
            duration: Style.enter
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Style.decelerate
          }
        }

        Row {
          id: lead
          height: parent.height
          TaskbarItem {
            id: start
            cell: Look.mark === "index" ? 66 : Style.taskbarCell + (Look.bar.key === "windows" ? 0 : 4)
            wide: Look.mark === "index"
            keycap: Look.bar.apps === "key" || Look.bar.startKey
            cap: Color.accent
            active: Panels.open === "start" && Panels.screen === root.screen
            onClicked: Panels.toggle("start", root.screen)
            onRightClicked: {
              Panels.closeAll();
              Panels.menuRequested(root.screen, root.centreOf(start), menus.start());
            }
            StartMark {
              anchors.centerIn: parent
              open: start.active
              keycap: start.keycap
              hot: start.plate.hovering
            }
            Tooltip {
              text: "Start"
            }
          }
          Item {
            visible: Look.bar.search
            width: 228
            height: parent.height
            SearchBox {
              anchors.centerIn: parent
              bar: root
            }
          }
          TaskbarItem {
            visible: Look.bar.taskView
            onClicked: {
              Panels.closeAll();
              Controls.taskView();
            }
            NIcon {
              anchors.centerIn: parent
              icon: "task-view"
              pointSize: 15
            }
            Tooltip {
              text: "Task view"
            }
          }
        }
        AppStrip {
          bar: root
          previews: root.previews
          room: (root.hug ? root.screenWidth - 160 : content.width) - tray.width - lead.width - 40
        }
      }

      Row {
        id: tray
        anchors.right: parent.right
        anchors.rightMargin: root.floating ? 4 : 0
        height: parent.height
        spacing: 4
        MusicChip {
          anchors.verticalCenter: parent.verticalCenter
          visible: root.full && Look.bar.music && Settings.song && hasMusicNow
          readonly property bool hasMusicNow: Player.here
          most: root.hug ? 120 : 160
          bar: root
        }
        TrayArea {
          id: area
          bar: root
          full: root.full
        }
      }
    }
  }

  // The hidden-icons flyout opens over the chevron.
  readonly property real chevronCentre: {
    // itemRect does not say when it changes; these do.
    void [tray.x, area.x, implicitWidth];
    return centreOf(area.chevronItem);
  }
  readonly property int hiddenIcons: area.hiddenCount
}
