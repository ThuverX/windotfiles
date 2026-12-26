pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A terminal: type the first letters of a command, or point at one. In the end the tube goes out.
Item {
  id: root
  required property var menu
  readonly property var commands: ({ lock: "Keeps everything open", sleep: "Wakes where you left off", logout: "Closes your apps", restart: "Closes your apps, and comes back", shutdown: "Closes your apps, and turns off" })
  readonly property var names: Object.keys(commands)
  readonly property int size: 17
  property string typed: ""
  property int shown: 0                  // letters of the text that are there
  readonly property string word: menu.current >= 0 ? names[menu.current] : typed

  // From the keyboard, through PowerMenu. True when it was for this.
  function type(text: string, back: bool): bool {
    if (back)
      typed = typed.slice(0, -1);
    else if (/^[a-z]$/i.test(text))
      typed = (names.some(n => n.startsWith(typed + text.toLowerCase())) ? typed : "") + text.toLowerCase();
    else
      return false;
    menu.point(typed === "" ? -1 : names.findIndex(n => n.startsWith(typed)));
    return true;
  }
  Connections {
    target: root.menu
    function onVisibleChanged(): void {
      if (root.menu.visible) {
        root.typed = "";
        typing.restart();
      }
    }
  }
  Component.onCompleted: typing.restart()
  NumberAnimation {
    id: typing
    target: root
    property: "shown"
    from: 0
    to: 330
    duration: Style.ms(700)
  }
  // The first letters of a line that begins at `from`
  function part(text: string, from: int): string {
    return text.slice(0, Math.max(0, shown - from));
  }
  component Line: NText {
    height: 44
    family: "Shell Mono"
    pointSize: root.size
  }
  Rectangle {
    anchors.fill: parent
    anchors.margins: -root.menu.bleed
    color: Color.dark ? "#07080b" : "#fafafc"
    opacity: root.menu.end > 0 ? 1 : 0.8 * root.menu.up
  }
  Item {
    id: tube
    anchors.fill: parent
    opacity: root.menu.up
    transform: Scale {
      origin.x: root.width / 2
      origin.y: root.height / 2
      yScale: Math.max(0.003, 1 - root.menu.end / 0.45)
      xScale: root.menu.end < 0.5 ? 1 : Math.max(0, 1 - (root.menu.end - 0.5) / 0.4)
    }
    Column {
      x: root.width * 0.14
      anchors.verticalCenter: parent.verticalCenter
      width: root.width * 0.72
      Line {
        text: root.part("What now? Type it, or point at it.", 0)
        color: Color.textSecondary
      }
      Item {
        width: 1
        height: 22
      }
      Repeater {
        model: Session.actions.length
        PowerTile {
          id: tile
          menu: root.menu
          width: parent.width
          height: 50
          radius: 4
          come: 1
          colorIdle: chosen ? tone : "transparent"
          Line {
            x: 14
            height: parent.height
            text: root.part(root.names[tile.index], 34 + tile.index * 48)
            color: tile.chosen ? tile.ink : tile.action.ends ? Color.error : Color.accent
          }
          Line {
            x: 250
            height: parent.height
            text: root.part(root.commands[root.names[tile.index]], 46 + tile.index * 48)
            color: tile.chosen ? tile.ink : Color.textSecondary
          }
        }
      }
      Item {
        width: 1
        height: 22
      }
      Row {
        spacing: 12
        opacity: root.shown > 290 ? 1 : 0
        Line {
          text: "\u203a"
          color: Color.accent
        }
        Line {
          text: root.word
        }
        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: 13
          height: 28
          color: Color.text
          SequentialAnimation on opacity {
            running: root.menu.visible && Style.speed > 0
            loops: Animation.Infinite
            PauseAnimation { duration: 520 }
            PropertyAction { value: 0 }
            PauseAnimation { duration: 420 }
            PropertyAction { value: 1 }
          }
        }
      }
      Line {
        text: root.menu.warning === "" ? "" : "! " + root.menu.warning
        color: Color.error
      }
    }
    Rectangle {                          // what is left of the picture is white
      anchors.fill: parent
      color: "#ffffff"
      opacity: Math.min(1, root.menu.end * 2.4)
    }
  }
}
