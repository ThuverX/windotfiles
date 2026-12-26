pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// The whole screen is the buttons: what you do most is the largest. They slide in from their own side.
Item {
  id: root
  required property var menu
  readonly property var order: [4, 3, 1, 0, 2]
  readonly property int gap: 12
  // Where each is, as parts of the screen, and the side it comes from
  readonly property var places: ({
      shutdown: { x: 0, y: 0, w: 0.5, h: 1, dx: -1, dy: 0 },
      restart: { x: 0.5, y: 0, w: 0.5, h: 0.5, dx: 0, dy: -1 },
      sleep: { x: 0.5, y: 0.5, w: 0.28, h: 0.5, dx: 0, dy: 1 },
      lock: { x: 0.78, y: 0.5, w: 0.22, h: 0.28, dx: 1, dy: 0 },
      signOut: { x: 0.78, y: 0.78, w: 0.22, h: 0.22, dx: 1, dy: 0 }
    })
  Item {
    id: field
    anchors.fill: parent
    anchors.margins: 24
    Repeater {
      model: root.order
      PowerTile {
        id: tile
        required property int modelData
        readonly property var spot: root.places[action.id]
        readonly property bool main: action.id === "shutdown"
        readonly property int edge: Math.min(48, height * 0.16)
        index: modelData
        menu: root.menu
        come: root.menu.up
        x: Math.round(spot.x * (field.width + root.gap))
        y: Math.round(spot.y * (field.height + root.gap))
        width: Math.round(spot.w * (field.width + root.gap)) - root.gap
        height: Math.round(spot.h * (field.height + root.gap)) - root.gap
        radius: 16
        transform: Translate {
          x: 160 * tile.spot.dx * (1 - tile.come)
          y: 160 * tile.spot.dy * (1 - tile.come)
        }
        NIcon {
          x: tile.edge
          y: tile.edge
          icon: tile.action.icon
          awake: tile.chosen
          pointSize: tile.main ? 64 : tile.spot.h === 0.5 ? 34 : 22
          color: tile.ink
        }
        Column {
          x: tile.edge
          y: parent.height - height - tile.edge
          width: parent.width - 2 * tile.edge
          spacing: 14
          Row {
            visible: tile.main && root.menu.windows > 0
            spacing: 10
            Repeater {
              model: tile.main ? root.menu.tasks : null
              Image {
                required property var model
                visible: model.running
                width: 28
                height: 28
                source: model.iconUrl
                cache: false
                mipmap: true
              }
            }
          }
          NText {
            visible: tile.main && root.menu.windows > 0
            text: root.menu.stillOpen
            pointSize: Style.fontSizeL
            color: tile.ink
            opacity: 0.75
          }
          NText {
            width: parent.width
            text: tile.action.text
            family: Look.now.head
            font.weight: Look.now.strong
            pointSize: tile.main ? 52 : tile.spot.h === 0.5 ? 26 : 17
            color: tile.ink
          }
        }
      }
    }
  }
}
