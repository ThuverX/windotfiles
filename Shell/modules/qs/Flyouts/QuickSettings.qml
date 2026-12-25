pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// Behind the network and sound icons: the song, the switches, brightness and volume.
Flyout {
  id: root
  key: "quick"
  readonly property int sliders: S.ControlCenter.brightnessAvailable ? 2 : 1
  panelWidth: 360
  readonly property bool song: Player.here && Settings.quickSong
  // Names, not the switches themselves: those change with every press, and would rebuild the tiles.
  readonly property var shownTiles: ["network", "bluetooth", "dnd", "dark", "mic", "access"].concat(Power.available ? ["power", "airplane"] : []).filter(id => !Settings.quickHidden.includes(id))
  readonly property int tileRows: Math.ceil(shownTiles.length / 3)
  readonly property int musicHeight: song ? 116 : 0
  panelHeight: musicHeight + 24 + tileRows * 84 + 12 + sliders * 44 + 12 + 48
  anchors.right: true
  margins.right: Math.round(Math.max(Look.bar.key === "windows" ? 12 : Math.max(8, Style.inset), Panels.rightEdge))
  onOpening: S.ControlCenter.refresh()
  menu: MenuWindow {
    grabs: false
  }

  function settings(page: string): void {
    Controls.settings(page);
    Panels.closeAll();
  }

  Item {
    anchors.fill: parent
    Rectangle {
      width: parent.width
      height: parent.height - 48
      color: Color.layer
    }
    NMusicCard {
      visible: root.song
      keycaps: Look.tray.trayKeys
      x: 16
      y: 16
      width: parent.width - 32
    }
    Grid {
      id: tiles
      x: 24
      y: 24 + root.musicHeight
      columns: 3
      columnSpacing: 12
      Repeater {
        model: root.shownTiles
        delegate: QuickTile {
          id: tile
          required property string modelData
          readonly property var entry: Controls.allToggles.find(t => t.id === modelData)
          icon: entry?.icon ?? ""
          text: entry?.text ?? ""
          on: entry?.on ?? false
          onClicked: Controls.toggle(modelData)
          onRightClicked: mouse => root.switchMenu(modelData, tile, mouse)
        }
      }
    }
    Column {
      x: 16
      y: tiles.y + root.tileRows * 84 + 12
      width: parent.width - 32
      Item {
        visible: S.ControlCenter.brightnessAvailable
        width: parent.width
        height: 44
        NIcon {
          width: 40
          height: parent.height
          icon: "brightness"
        }
        NSlider {
          x: 48
          y: 6
          width: parent.width - 96
          from: 0
          to: 100
          value: S.ControlCenter.brightness
          onMoved: S.ControlCenter.setBrightness(Math.round(value))
        }
      }
      Item {
        width: parent.width
        height: 44
        NIconButton {
          y: 2
          baseSize: 40
          icon: Controls.volumeIcon
          onClicked: S.AudioOutput.muted = !S.AudioOutput.muted
        }
        NFader {
          visible: Look.tray.trayKeys
          x: 48
          y: 2
          width: parent.width - 96
          value: S.AudioOutput.volume / 100
          onMoved: value => S.AudioOutput.volume = Math.round(value * 100)
        }
        NSlider {
          visible: !Look.tray.trayKeys
          x: 48
          y: 6
          width: parent.width - 96
          from: 0
          to: 100
          value: S.AudioOutput.volume
          onMoved: S.AudioOutput.volume = Math.round(value)
        }
        NIconButton {
          anchors.right: parent.right
          y: 2
          baseSize: 40
          iconSize: Style.fontSizeS
          icon: "chevron-right"
          onClicked: root.settings("sound")
        }
      }
    }
    Item {
      anchors.bottom: parent.bottom
      width: parent.width
      height: 48
      NDivider {}
      NPlate {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: battery.implicitWidth + 24
        height: 32
        visible: Power.available
        onClicked: Controls.goTo("shell:power")
        Row {
          id: battery
          anchors.centerIn: parent
          spacing: 8
          NIcon {
            icon: Power.icon
            color: Power.low ? Color.attention : Color.text
          }
          NText {
            text: Power.text
            pointSize: Style.fontSizeS
          }
        }
      }
      NIconButton {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        icon: "settings"
        onClicked: root.settings("")
      }
    }
  }
}
