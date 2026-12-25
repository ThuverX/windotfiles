pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// Notifications above, calendar below.
Flyout {
  id: root
  key: "calendar"
  readonly property int listHeight: S.Notifications.count === 0 ? 96 : Math.min(360, 56 + S.Notifications.count * 84)
  panelWidth: 334
  panelHeight: listHeight + 48 + month.implicitHeight + 8
  anchors.right: true
  margins.right: Math.round(Math.max(Look.bar.key === "windows" ? 12 : Math.max(8, Style.inset), Panels.rightEdge))
  onOpening: {
    month.offset = 0;
    S.Notifications.refresh();
  }

  Item {
    anchors.fill: parent
    SystemClock {
      id: clock
      precision: SystemClock.Minutes
    }
    Item {
      width: parent.width
      height: root.listHeight
      NText {
        x: 16
        height: 48
        text: "Notifications"
        font.weight: Style.fontWeightSemiBold
      }
      NButton {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12
        implicitHeight: 24
        fontSize: Style.fontSizeS
        visible: S.Notifications.count > 0
        text: "Clear all"
        onClicked: S.Notifications.clear()
      }
      NText {
        visible: S.Notifications.count === 0
        y: 48
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: "No new notifications"
        pointSize: Style.fontSizeS
        color: Color.textSecondary
      }
      ListView {
        id: notes
        x: 12
        y: 48
        width: parent.width - 16
        height: parent.height - 56
        spacing: 4
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Controls.notes
        delegate: NPlate {
          id: note
          required property var modelData
          width: ListView.view.width - 8
          height: 80
          radius: Style.overlay
          colorIdle: Color.card
          colorHover: Color.controlHover
          onClicked: {
            S.Notifications.activate(modelData.id);
            Panels.closeAll();
          }
          NText {
            x: 12
            y: 8
            width: parent.width - 88
            text: note.modelData.app
            pointSize: Style.fontSizeS
            color: Color.textSecondary
          }
          NText {
            anchors.right: parent.right
            anchors.rightMargin: note.hovering ? 36 : 12
            y: 8
            text: note.modelData.time
            pointSize: Style.fontSizeS
            color: Color.textSecondary
          }
          NText {
            x: 12
            y: 28
            width: parent.width - 24
            text: note.modelData.title
            pointSize: Style.fontSizeS
            font.weight: Style.fontWeightSemiBold
          }
          NText {
            x: 12
            y: 48
            width: parent.width - 24
            text: note.modelData.body
            pointSize: Style.fontSizeS
            color: Color.textSecondary
          }
          NIconButton {
            parent: note
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: 4
            z: 2
            baseSize: 24
            iconSize: 6.75
            icon: "close"
            visible: note.hovering || hovering
            onClicked: S.Notifications.dismiss(note.modelData.id)
          }
        }
      }
      NScrollRail {
        target: notes
        anchors.right: parent.right
        y: 48
        height: notes.height
      }
    }
    Rectangle {
      y: root.listHeight
      width: parent.width
      height: parent.height - y
      color: Color.layer
      NDivider {}
      NText {
        x: 16
        height: 48
        text: clock.date.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
        pointSize: Style.fontSizeS
      }
      NDivider {
        y: 48
      }
      MonthGrid {
        id: month
        y: 48
        width: parent.width
        today: clock.date
      }
    }
  }
}
