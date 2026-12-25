import QtQuick 6.10
import qs.Commons
import qs.Widgets

// One of a few things to choose from, as a picture with its name.
NPlate {
  id: root
  required property string picture        // a file in assets, without .jpg; "" for a card that draws its own
  required property string text
  required property bool mine            // the one in use
  property int margin: 10
  property real ratio: 9 / 16             // of the picture
  readonly property int nameHeight: 24
  height: frame.height + 2 * margin + nameHeight + 7
  radius: 8
  active: mine
  property alias drawing: frame.content
  NRounded {
    id: frame
    x: root.margin
    y: root.margin
    width: parent.width - 2 * root.margin
    height: Math.round(width * root.ratio)
    radius: 6
    Image {
      anchors.fill: parent
      source: root.picture === "" ? "" : "../../../assets/" + root.picture + ".jpg"
      sourceSize.width: 2 * root.width
      asynchronous: true
      fillMode: Image.PreserveAspectCrop
    }
  }
  NText {
    x: root.margin + 2
    y: frame.y + frame.height + 5
    height: root.nameHeight
    text: root.text
    font.weight: root.mine ? 700 : 400
  }
  NIcon {
    anchors.right: parent.right
    anchors.rightMargin: root.margin + 4
    y: frame.y + frame.height + 5
    height: root.nameHeight
    icon: root.mine ? "check" : ""
    pointSize: Style.fontSizeM
    color: Color.accent
  }
}
