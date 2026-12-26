pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// Half of the screen is a list, the other half says large what it does.
Item {
  id: root
  required property var menu
  readonly property var order: [4, 3, 1, 0, 2]
  readonly property var tells: ({
      lock: "Everything stays open. You need your password to come back.",
      sleep: "Everything stays open. The PC uses almost no power.",
      signOut: "Closes your apps and goes back to the sign-in screen.",
      restart: "Closes your apps and starts Windows again.",
      shutdown: "Closes your apps and turns the PC off."
    })
  readonly property int edge: Math.round(width * 0.4)

  Rectangle {
    id: side
    x: -root.menu.bleed - (root.edge + root.menu.bleed) * (1 - root.menu.up)
    y: -root.menu.bleed
    width: root.edge + root.menu.bleed
    height: root.height + 2 * root.menu.bleed
    color: Color.backing("#14161d")
    MouseArea {
      anchors.fill: parent             // beside a choice, but not beside the menu
    }
    Column {
      x: 56 + root.menu.bleed
      anchors.verticalCenter: parent.verticalCenter
      width: root.edge - 112
      spacing: 6
      Repeater {
        model: root.order
        PowerTile {
          id: tile
          required property int modelData
          index: modelData
          menu: root.menu
          width: parent.width
          height: 84
          radius: 12
          colorIdle: chosen ? tone : "transparent"
          NIcon {
            x: 28
            height: parent.height
            icon: tile.action.icon
            awake: tile.chosen
            pointSize: 20
            color: tile.ink
          }
          NText {
            x: 84
            height: parent.height
            text: tile.action.text
            pointSize: 18
            font.weight: Style.fontWeightSemiBold
            color: tile.ink
          }
        }
      }
    }
  }
  // What is shown, one step behind the choice: the old one leaves before the new one comes
  Item {
    id: about
    property int shown: -1               // nothing chosen yet: what is still open
    property real seen: 1
    readonly property var action: Session.actions[shown] ?? null
    x: root.edge + 96
    width: root.width - x - 96
    height: root.height
    opacity: root.menu.up
    transform: Translate {
      id: shift
    }
    Column {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      spacing: 20
      opacity: about.seen
      NIcon {
        visible: about.action !== null
        icon: about.action?.icon ?? "power"
        pointSize: 84
        color: about.action?.ends ? Color.error : Color.accent
      }
      NText {
        width: parent.width
        text: about.action?.text ?? (root.menu.windows > 0 ? root.menu.stillOpen : "Nothing is open any more")
        wrapMode: Text.WordWrap
        family: Look.now.head
        font.weight: Look.now.strong
        pointSize: 60
      }
      NText {
        width: parent.width
        wrapMode: Text.WordWrap
        text: root.tells[about.action?.id] ?? ""
        pointSize: 18
        color: Color.textSecondary
      }
      PowerWarning {
        menu: root.menu
      }
    }
  }
  Connections {
    target: root.menu
    function onCurrentChanged(): void {
      swap.restart();
    }
  }
  SequentialAnimation {
    id: swap
    NumberAnimation {
      target: about
      property: "seen"
      to: 0
      duration: Style.ms(90)
    }
    ScriptAction {
      script: about.shown = root.menu.current
    }
    ParallelAnimation {
      NumberAnimation {
        target: about
        property: "seen"
        to: 1
        duration: Style.ms(220)
      }
      NumberAnimation {
        target: shift
        property: "y"
        from: 28
        to: 0
        duration: Style.ms(280)
        easing.type: Easing.OutCubic
      }
    }
  }
}
