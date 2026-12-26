pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

Item {
  id: root
  Component.onCompleted: Walls.refresh()
  Column {
    id: options
    x: 28
    y: 14
    width: parent.width - 56
    Heading {
      text: "Wallpaper"
    }
    Option {
      text: "Folder"
      sub: Walls.folder
      Row {
        spacing: 8
        NButton {
          visible: Settings.wallFolder !== ""
          text: "Use default"
          onClicked: Settings.set("wallFolder", "")
        }
        NButton {
          text: "Choose folder"
          icon: "folder-open"
          onClicked: Walls.chooseFolder()
        }
      }
    }
    Choice {
      text: "Change automatically"
      key: "wallEvery"
      model: [{ text: "Never", value: 0 }, { text: "10 minutes", value: 600 }, { text: "Hourly", value: 3600 }, { text: "Daily", value: 86400 }]
    }
    Switch {
      text: "Apply to lock screen"
      sub: "Takes effect the next time the wallpaper changes"
      key: "wallLock"
    }
    Option {
      text: Walls.pictures.length === 1 ? "1 picture" : Walls.pictures.length + " pictures"
      Row {
        spacing: 8
        NButton {
          enabled: Walls.pictures.length > 1
          text: "Random"
          icon: "refresh"
          onClicked: Walls.surprise()
        }
        NButton {
          accent: true
          enabled: Walls.pictures.length + Walls.moving.length > 0
          text: "Browse"
          icon: "picture"
          onClicked: Walls.show(Panels.screen)
        }
      }
    }
    Option {
      visible: Engine.available
      text: "Wallpaper Engine"
      sub: Engine.items.length + " wallpapers installed" + (Engine.running ? "" : ". Not running")
      Row {
        spacing: 8
        Repeater {
          model: [
            { text: "Pause", command: "pause" },
            { text: "Play", command: "play" },
            { text: "Next", command: "nextWallpaper" },
            { text: "Mute", command: "mute" },
            { text: "Unmute", command: "unmute" }
          ]
          NButton {
            required property var modelData
            enabled: Engine.running
            text: modelData.text
            onClicked: Engine.control([modelData.command])
          }
        }
      }
    }
    Option {
      visible: Engine.playlists.length > 0
      text: "Playlist"
      Row {
        spacing: 8
        Repeater {
          model: Engine.playlists.slice(0, 5)
          NButton {
            required property string modelData
            enabled: Engine.running
            text: modelData
            onClicked: Engine.openPlaylist(modelData)
          }
        }
      }
    }
  }
  GridView {
    id: grid
    x: 22
    y: options.y + options.height + 6
    width: parent.width - 44
    height: parent.height - y
    cellWidth: Math.floor(width / 4)
    cellHeight: Math.round(cellWidth * 9 / 16) + 4
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    model: Walls.pictures
    delegate: NPlate {
      id: card
      required property var modelData
      readonly property bool now: Walls.isNow(modelData)
      width: grid.cellWidth
      height: grid.cellHeight
      radius: 8
      colorIdle: now ? Color.accent : "transparent"
      colorHover: now ? Color.accent : Color.subtleHover
      onClicked: Walls.keep(modelData)
      NRounded {
        x: 5
        y: 5
        width: parent.width - 10
        height: parent.height - 10
        radius: 6
        Image {
          anchors.fill: parent
          source: Walls.thumb(card.modelData, 360)
          asynchronous: true
          fillMode: Image.PreserveAspectCrop
        }
      }
    }
  }
  NScrollRail {
    target: grid
    anchors.right: parent.right
    anchors.rightMargin: 4
    y: grid.y
    height: grid.height
  }
}
