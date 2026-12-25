pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Taskbar

// The hidden tray icons, behind the chevron: Windows' grid, or a list you can
// read, with the program's name next to its icon.
Flyout {
  id: root
  key: "tray"
  property real centre: 0                // where the chevron is, on its screen
  property int count: 1
  readonly property bool named: Look.tray.trayList
  readonly property int columns: named ? 1 : Math.min(5, Math.max(1, count))
  readonly property int cellWidth: named ? 236 : 40
  panelWidth: columns * cellWidth + (named ? 16 : 8)
  panelHeight: Math.ceil(Math.max(1, count) / columns) * 40 + (named ? 16 : 8)
  anchors.left: true
  margins.left: Math.round(Math.min(centre - panelWidth / 2, (screen ? screen.width : 1920) - panelWidth - 12))
  glass: Color.menuGlass

  Grid {
    x: root.named ? 8 : 4
    y: x
    columns: root.columns
    Repeater {
      model: Panels.trayPins ? Panels.trayPins.unpinned : null
      delegate: TrayIcon {
        pins: Panels.trayPins
        named: root.named
        width: hiddenIcon ? 0 : root.cellWidth
        height: hiddenIcon ? 0 : 40
        onUsed: Panels.closeAll()
      }
    }
  }
}
