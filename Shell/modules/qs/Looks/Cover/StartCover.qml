pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Cover: the song is the wallpaper of the whole sheet. Title and artist set like a record sleeve,
// your apps underneath. With nothing playing it greets you instead.
StartBase {
  id: root
  readonly property int columns: 7
  readonly property int hero: 268
  panelWidth: columns * 100 + 56
  room: 7
  panelHeight: Math.min(720, (screen ? screen.height : 1080) - Style.above - 12)
  lags: false
  pinSpot: gridSpot(columns, 100, 88)
  query: field.text
  onReset: {
    field.reset();
    grid.contentY = 0;
  }
  readonly property string hello: {
    const h = new Date().getHours();
    return h < 5 ? "Still up" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening";
  }

  NCoverWash {
    anchors.fill: parent
    visible: Player.here
    dim: 0.42
  }
  Rectangle {
    y: root.hero
    width: parent.width
    height: parent.height - y
    color: Player.here ? "#59000000" : Color.layer
  }

  // The sleeve
  Item {
    visible: Player.here
    x: 28
    y: 28
    width: parent.width - 56
    height: root.hero - 56
    NReveal {
      on: root.shown
      dy: 30
      width: parent.height
      height: parent.height
      NRounded {
        anchors.fill: parent
        radius: 6
        Rectangle {
          anchors.fill: parent
          color: Color.control
        }
        Image {
          anchors.fill: parent
          source: S.Media.thumbnailUrl
          sourceSize: Qt.size(512, 512)
          fillMode: Image.PreserveAspectCrop
        }
      }
    }
    Item {
      x: parent.height + 28
      width: parent.width - x
      height: parent.height
      NReveal {
        on: root.shown
        order: 2
        dx: -20
        dy: 0
        width: parent.width
        height: 134
        Column {
          y: -6
          width: parent.width
          spacing: 4
          NText {
            width: parent.width
            text: S.Media.title
            family: "Shell Serif"
            pointSize: S.Media.title.length > 22 ? 27 : 39
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            lineHeight: 0.9
          }
          NText {
            width: parent.width
            text: S.Media.artist + (S.Media.album ? "  \u2013  " + S.Media.album : "")
            pointSize: Style.fontSizeL
            color: "#d8ffffff"
          }
        }
      }
      Row {
        y: parent.height - 78
        x: -8
        spacing: 6
        NIconButton {
          anchors.verticalCenter: parent.verticalCenter
          baseSize: 40
          icon: "media-prev"
          enabled: S.Media.canPrevious
          onClicked: Player.previous()
        }
        NPlate {
          width: 48
          height: 48
          radius: 24
          colorIdle: Color.accent
          colorHover: "#ffffff"
          colorPressed: "#d0ffffff"
          onClicked: S.Media.playPause()
          NIcon {
            anchors.centerIn: parent
            icon: S.Media.playing ? "media-pause" : "media-play"
            pointSize: 15
            color: Color.accentText
          }
        }
        NIconButton {
          anchors.verticalCenter: parent.verticalCenter
          baseSize: 40
          icon: "media-next"
          enabled: S.Media.canNext
          onClicked: Player.next()
        }
      }
      Item {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 18
        visible: S.Media.duration > 0
        NText {
          anchors.bottom: parent.bottom
          text: Format.duration(S.Media.position)
          pointSize: Style.fontSizeS
        }
        NText {
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          text: Format.duration(S.Media.duration)
          pointSize: Style.fontSizeS
          color: "#b0ffffff"
        }
        Rectangle {
          x: 44
          anchors.verticalCenter: parent.verticalCenter
          anchors.verticalCenterOffset: 2
          width: parent.width - 88
          height: seek.containsMouse ? 5 : 3
          radius: height / 2
          color: "#40ffffff"
          Rectangle {
            width: parent.width * Math.min(1, S.Media.position / Math.max(1, S.Media.duration))
            height: parent.height
            radius: height / 2
            color: Color.accent
          }
        }
        MouseArea {
          id: seek
          x: 44
          width: parent.width - 88
          height: parent.height
          hoverEnabled: true
          onClicked: mouse => S.Media.seek(S.Media.duration * mouse.x / width)
        }
      }
    }
  }
  // Nothing playing
  Item {
    visible: !Player.here
    x: 36
    width: parent.width - 72
    height: root.hero
    NText {
      y: 78
      text: root.hello
      family: "Shell Serif"
      pointSize: 45
      color: Color.accent
    }
    NText {
      x: 3
      y: 150
      text: new Date().toLocaleDateString(Qt.locale(), "dddd d MMMM")
      pointSize: Style.fontSizeL
      color: Color.textSecondary
    }
  }

  Item {
    y: root.hero
    width: parent.width
    height: parent.height - y
    StartField {
      id: field
      start: root
      x: 18
      y: 14
      width: parent.width - 36 - 144
      placeholder: "Search"
      family: "Shell Serif"
      pointSize: 16.5
      onArrow: (dx, dy) => root.walk(dx, dy, root.columns, Pins.apps)
      onEnter: root.openPin(Pins.apps)
    }
    Row {
      anchors.right: parent.right
      anchors.rightMargin: 18
      y: 14
      NIconButton {
        baseSize: 44
        icon: "folder"
        onClicked: Folders.open(Folders.downloads)
      }
      NIconButton {
        baseSize: 44
        icon: "settings"
        onClicked: root.settings("")
      }
      NIconButton {
        id: power
        baseSize: 44
        icon: "power"
        onClicked: root.powerMenu(power)
      }
    }
    Flickable {
      id: grid
      visible: !root.searching
      x: 28
      y: 68
      width: parent.width - 56
      height: parent.height - y - 8
      contentHeight: shelf.height + 16
      boundsBehavior: Flickable.StopAtBounds
      clip: true
      Column {
        id: shelf
        width: parent.width
        Flow {
          width: parent.width
          Repeater {
            model: Pins.apps
            NReveal {
              id: pin
              required property var modelData
              required property int index
              on: root.shown
              order: 3 + index % root.columns
              width: 100
              height: 88
              z: tile.held ? 1 : 0
              AppTile {
                id: tile
                width: 100
                sorter: root.sorter
                place: pin.index
                active: root.pin === pin.index
                entry: pin.modelData
                start: root
              }
            }
          }
        }
        NText {
          x: 8
          height: 56
          text: "Everything else"
          family: "Shell Serif"
          pointSize: 18
          color: Color.accent
        }
        Flow {
          width: parent.width
          Repeater {
            model: Apps.all.filter(app => !Pins.has(app.id))
            AppRow {
              required property var modelData
              width: Math.floor(shelf.width / 3)
              height: 44
              entry: modelData
              start: root
            }
          }
        }
      }
    }
    NScrollRail {
      visible: !root.searching
      target: grid
      anchors.right: parent.right
      anchors.rightMargin: 6
      y: 68
      height: grid.height
    }
    Hits {
      visible: root.searching
      start: root
      x: 20
      y: 68
      width: parent.width - 40
    }
  }
}
