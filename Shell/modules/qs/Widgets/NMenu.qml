pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// The rows of a Windows menu. `model` is a list of { text, icon, action, enabled, separator, checked, danger }.
Item {
  id: root
  property var model: []
  property bool checkable: model.some(row => row.checked !== undefined)
  signal triggered(var row)
  // Worked out from the rows, not from the layout, which settles a frame too late to place a window.
  implicitWidth: model.reduce((w, row) => Math.max(w, row.separator ? 0 : Math.ceil(metrics.advanceWidth(row.text)) + 76), 160)
  implicitHeight: model.reduce((h, row) => h + (row.separator ? 9 : 32), 8)

  FontMetrics {
    id: metrics
    font.family: Style.font
    font.pointSize: Style.fontSizeS
  }

  Column {
    id: column
    x: 4
    y: 4
    width: root.width - 8

    Repeater {
      model: root.model
      delegate: Item {
        id: cell
        required property var modelData
        readonly property bool line: modelData.separator === true
        width: column.width
        height: line ? 9 : 32
        required property int index
        opacity: 1 - late
        transform: Translate {
          y: -18 * cell.late
        }
        // Expressive: the rows come down one after another
        property real late: 0
        SequentialAnimation {
          running: Style.expressive
          PropertyAction {
            target: cell
            property: "late"
            value: 1
          }
          PauseAnimation {
            duration: Style.ms(22 * Math.min(cell.index, 12))
          }
          NumberAnimation {
            target: cell
            property: "late"
            to: 0
            duration: Style.ms(300)
            easing.type: Easing.OutCubic
          }
        }

        NDivider {
          visible: cell.line
          x: -4
          y: 4
          width: parent.width + 8
        }
        NPlate {
          id: row
          visible: !cell.line
          anchors.fill: parent
          enabled: cell.modelData.enabled !== false
          acceptedButtons: Qt.LeftButton
          onClicked: root.triggered(cell.modelData)
          NIcon {
            awake: row.hovering
            x: 12
            width: 16
            height: parent.height
            icon: root.checkable ? (cell.modelData.checked ? "check" : "") : (cell.modelData.icon ?? "")
            pointSize: Style.fontSizeL
            color: cell.modelData.danger ? Color.error : Color.text
          }
          NText {
            x: 40
            height: parent.height
            width: parent.width - 52
            text: cell.modelData.text ?? ""
            color: cell.modelData.danger ? Color.error : Color.text
            pointSize: Style.fontSizeS
          }
        }
      }
    }
  }
}
