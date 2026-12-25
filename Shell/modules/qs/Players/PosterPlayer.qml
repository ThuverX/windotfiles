pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets

// The title as large as it goes, and the title is the progress bar: it fills up line by line, in the
// order you read it. Point at the letters to see where a click would take you: they light up halfway to
// there, and the time says when that is.
PlayerStyle {
  id: root
  implicitWidth: 460
  implicitHeight: 124 + block.height + 92

  readonly property int measure: width - 56
  // Words, put together into at most four lines that are about equally long.
  readonly property var rows: {
    const words = S.Media.title.toUpperCase().split(/\s+/).filter(w => w);
    const most = Math.max(9, Math.ceil(words.join(" ").length / 4));
    const out = [];
    for (const word of words) {
      if (out.length > 0 && out[out.length - 1].length + 1 + word.length <= most)
        out[out.length - 1] += " " + word;
      else
        out.push(word);
    }
    return out.length <= 4 ? out : out.slice(0, 3).concat([out.slice(3).join(" ")]);
  }

  NCoverWash {
    anchors.fill: parent
    dim: 0.62
  }
  PlayerRow {
    style: root
    x: 28
    y: 24
    width: parent.width - 56
    NTextSlide {
      width: parent.width - app.width - 12
      height: 32
      text: S.Media.artist
      color: "#ffffff"
      family: Look.now.head
      pointSize: Style.fontSizeL
    }
    PlayerApp {
      id: app
      anchors.right: parent.right
    }
  }
  Column {
    id: block
    x: 28
    y: 78
    width: root.measure
    property real at: drag.pressed ? drag.target : S.Media.duration > 0 ? root.part : 1
    // The place you point at; without one, the place the song is
    readonly property real aim: drag.containsMouse ? drag.target : at
    // Evenly, while waku only tells once a second. All lines share it, so they fill in order.
    Behavior on at {
      enabled: root.moving && !drag.pressed
      NumberAnimation {
        duration: 1000
      }
    }
    Repeater {
      id: lines
      model: root.rows
      Item {
        id: line
        required property string modelData
        required property int index
        // How much of this line lies before a place in the song
        function share(place: real): real {
          return Math.max(0, Math.min(1, place * root.rows.length - index));
        }
        // As wide as the panel, but no taller than leaves room for the others
        readonly property real pixels: Math.min(root.measure / Math.max(0.1, rule.advanceWidth / 100), 250 / root.rows.length, 112)
        width: root.measure
        height: Math.round(pixels * 0.92)
        property real late: 0
        TextMetrics {
          id: rule
          font: under.font
          text: line.modelData
        }
        transform: Translate {
          x: line.late * (line.index % 2 ? 1 : -1) * root.width
        }
        // Lines come in from both sides
        SequentialAnimation {
          running: root.moving
          PropertyAction {
            target: line
            property: "late"
            value: 1
          }
          PauseAnimation {
            duration: Style.ms(line.index * 70)
          }
          NumberAnimation {
            target: line
            property: "late"
            to: 0
            duration: Style.ms(520)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Style.decelerate
          }
        }
        component Letters: Text {
          text: line.modelData
          textFormat: Text.PlainText
          font.family: "Shell Wide"
          font.pixelSize: 100
          renderType: Text.CurveRendering
          transformOrigin: Item.TopLeft
          scale: line.pixels / 100
          y: (line.height - height * scale) / 2
          color: "#ffffff"
        }
        Letters {
          id: under
          opacity: 0.24
        }
        // Bright up to the song or the pointer, whichever comes first; halfway bright between the two
        Item {
          clip: true
          height: parent.height
          width: under.width * under.scale * line.share(Math.max(block.at, block.aim))
          Letters {
            opacity: 0.42
          }
        }
        Item {
          clip: true
          height: parent.height
          width: under.width * under.scale * line.share(Math.min(block.at, block.aim))
          Letters {}
        }
      }
    }
  }
  MouseArea {
    id: drag
    property real target: 0
    anchors.fill: block
    enabled: S.Media.duration > 0
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: aim(mouseX, mouseY)
    function aim(x: real, y: real): void {
      let top = 0;
      for (let i = 0; i < lines.count; ++i) {
        const line = lines.itemAt(i) as Item;
        if (y < top + line.height || i === lines.count - 1) {
          target = Math.max(0, Math.min(1, (i + Math.max(0, Math.min(1, x / width))) / lines.count));
          return;
        }
        top += line.height;
      }
    }
    onPressed: mouse => aim(mouse.x, mouse.y)
    onPositionChanged: mouse => aim(mouse.x, mouse.y)
    onReleased: S.Media.seek(target * S.Media.duration)
  }
  PlayerRow {
    style: root
    x: 28
    y: root.implicitHeight - 72
    width: parent.width - 56
    order: 1
    NText {
      visible: S.Media.duration > 0
      height: 44
      text: Format.duration(drag.containsMouse || drag.pressed ? drag.target * S.Media.duration : S.Media.position)
      family: Look.now.num
      pointSize: Style.fontSizeXL
      color: drag.containsMouse && !drag.pressed ? "#b0ffffff" : "#ffffff"
    }
    NSongKeys {
      anchors.horizontalCenter: parent.horizontalCenter
      play: 44
      keycaps: Look.now.keycaps
    }
    NText {
      visible: S.Media.duration > 0
      anchors.right: parent.right
      height: 44
      text: Format.duration(S.Media.duration)
      family: Look.now.num
      pointSize: Style.fontSizeXL
      color: "#90ffffff"
    }
  }
}
