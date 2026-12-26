pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Flyouts

// Styles to choose from, as pictures.
Grid {
  id: root
  required property var options          // each with a key, and a label or text
  required property string used          // the key of the one in use
  property string pictures: ""           // their folder in assets, unless they draw themselves
  property Component drawing: null       // made with `look`, the option it is of
  property real ratio: 9 / 16
  signal picked(string key)
  x: -6
  columns: 4
  bottomPadding: 8
  Repeater {
    model: root.options
    PictureCard {
      id: card
      required property var modelData
      width: 740 / root.columns
      margin: 6
      ratio: root.ratio
      picture: root.pictures === "" ? "" : root.pictures + "/" + modelData.key
      text: modelData.label ?? modelData.text
      mine: modelData.key === root.used
      onClicked: root.picked(modelData.key)
      drawing: Loader {
        anchors.fill: parent
        Component.onCompleted: if (root.drawing)
          sourceComponent = root.drawing
        onLoaded: item.look = card.modelData
      }
    }
  }
}
