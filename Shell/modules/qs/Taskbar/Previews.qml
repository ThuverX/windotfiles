pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// The live window previews over a taskbar button. The pictures are drawn by Windows itself, on top of
// everything else in this window, so nothing of ours can lie over them. When an app has more windows
// than fit side by side, they become a list of titles.
PanelWindow {
  id: root
  property real centre: 0
  property var app: ({})                 // the button the pointer is on: { screen, x, uniqueId, hwnd, exe, windows }
  property var next: ({})
  property bool inside: false
  readonly property int screenWidth: screen ? screen.width : 1920
  readonly property int cardWidth: 224
  readonly property bool asList: app.windows > Math.floor((screenWidth - 32) / cardWidth)
  readonly property bool music: !asList && Player.isFrom(app.exe ?? "")

  visible: false
  anchors.left: true
  anchors.bottom: true
  margins.left: Math.round(Math.max(12, Math.min(centre - implicitWidth / 2, screenWidth - implicitWidth - 12)))
  margins.bottom: Style.above
  implicitWidth: Math.max(80, cards.implicitWidth + 8)
  implicitHeight: Math.min(cards.implicitHeight, 36 * 14) + 8 + (music ? 44 : 0)
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: WlrKeyboardFocus.None
  color: "transparent"
  backdrop: Backdrop.Blur

  property var button: null              // the taskbar button the pointer is on, or was last
  function pointAt(from: var, on: var, x: real, row: var): void {
    button = from;
    hiding.stop();
    next = { screen: on, x: x, uniqueId: row.uniqueId, hwnd: row.hwnd, exe: row.exe, windows: row.windowCount };
    // Moving along the bar with a preview already open switches at once.
    if (visible)
      apply();
    else
      showing.restart();
  }
  // Moving quickly from one button to the next, the first may report later than the second.
  function leave(from: var): void {
    if (from !== button)
      return;
    showing.stop();
    hiding.restart();
  }
  function dismiss(): void {
    showing.stop();
    visible = false;
  }
  function apply(): void {
    if (!visible && Style.expressive)
      arriving.restart();
    screen = next.screen;
    centre = next.x;
    app = next;
    list.contentY = 0;
    visible = true;
  }
  function belongs(row: var): bool {
    if (!row.running)
      return false;
    return app.uniqueId ? row.uniqueId === app.uniqueId : row.hwnd === app.hwnd;
  }
  function openMenu(card: Item, row: var): void {
    const others = [];
    for (let i = 0; i < repeater.count; ++i) {
      const other = repeater.itemAt(i);
      if (other && other !== card && belongs(other.model))
        others.push(i);
    }
    const x = margins.left + list.x + card.x + card.width / 2;
    dismiss();
    Panels.menuRequested(screen, x, menus.window(row, others));
  }

  property Timer _show: Timer {
    id: showing
    interval: 400
    onTriggered: root.apply()
  }
  property Timer _hide: Timer {
    id: hiding
    interval: 250
    onTriggered: if (!root.inside)
      root.visible = false
  }
  property AppMenu _menus: AppMenu {
    id: menus
    source: windows
  }

  Item {
    anchors.fill: parent
    NAcrylic {
      anchors.fill: parent
      tint: Color.menuGlass
    }
    HoverHandler {
      onHoveredChanged: {
        root.inside = hovered;
        if (!hovered)
          root.leave(root.button);
      }
    }
    S.TaskbarModel {
      id: windows
      service: S.TaskbarService
      window: root.backingWindow
      grouping: false
      showOnlyVisible: true
    }
    Flickable {
      id: list
      x: 4
      y: 4
      width: cards.implicitWidth
      height: parent.height - 8 - (root.music ? 44 : 0)
      contentHeight: cards.implicitHeight
      boundsBehavior: Flickable.StopAtBounds
      interactive: contentHeight > height
      clip: interactive
      Grid {
        id: cards
        columns: root.asList ? 1 : 99
        // Expressive: the cards come up from the button
        property real late: 0
        opacity: 1 - late
        transform: Translate {
          y: 50 * cards.late
        }
        NumberAnimation on late {
          id: arriving
          running: false
          from: 1
          to: 0
          duration: Style.ms(340)
          easing.type: Easing.OutCubic
        }
        Repeater {
          id: repeater
          model: windows
          delegate: NPlate {
            id: card
            required property var model
            visible: root.belongs(model)
            width: root.asList ? 340 : root.cardWidth
            height: root.asList ? 36 : 172
            active: root.asList && model.active
            onClicked: {
              if (!model.active)
                windows.activate(model.index);
              root.dismiss();
            }
            onMiddleClicked: windows.closeWindow(model.index)
            onRightClicked: root.openMenu(card, model)
            Image {
              x: 10
              y: 10
              width: 16
              height: 16
              source: card.model.iconUrl
              cache: false
              mipmap: true
            }
            NText {
              x: 34
              y: 2
              width: parent.width - 70
              height: 32
              text: card.model.title
              pointSize: Style.fontSizeS
            }
            WindowThumbnail {
              id: picture
              visible: !root.asList
              x: 8
              y: 36
              width: parent.width - 16
              height: parent.height - 44
              hwnd: card.model.hwnd
              active: root.visible && card.visible && !root.asList
            }
            // Windows keeps no picture of some minimized windows
            Image {
              visible: picture.visible && !picture.available
              x: (parent.width - width) / 2
              y: 78
              width: 48
              height: 48
              opacity: 0.8
              source: card.model.iconUrl
              cache: false
              mipmap: true
            }
            NIconButton {
              parent: card
              z: 2
              x: parent.width - width
              y: 2
              baseSize: 32
              iconSize: 7.5
              icon: "close"
              colorBgHover: Color.attention
              colorFgHover: "#ffffff"
              visible: card.hovering || hovering
              onClicked: windows.closeWindow(card.model.index)
            }
          }
        }
      }
    }
    NScrollRail {
      visible: list.interactive
      target: list
      anchors.right: parent.right
      height: parent.height
    }
    NSongKeys {
      visible: root.music
      anchors.horizontalCenter: parent.horizontalCenter
      y: parent.height - 44
      play: 36
    }
  }
}
