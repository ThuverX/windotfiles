pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// The Windows 11 Start menu (25H2): one page that scrolls through Pinned, Recommended and All.
StartBase {
  id: root
  readonly property int columns: Settings.large ? 8 : 6
  readonly property int cards: Settings.large ? 4 : 3
  readonly property int perRow: Settings.large ? 3 : 2
  property bool allPins: false
  property bool allRecent: false
  property var category: null            // the opened category, or null

  panelWidth: columns * 96 + 64
  panelHeight: Math.min(820, (screen ? screen.height : 1080) - Style.above - 12)
  anchors.left: !Look.centered
  margins.left: Look.centered ? 0 : 12

  pinSpot: gridSpot(columns, 96, 84)
  // The first is large, and there are headings over the rest
  room: Math.min(12, 1 + Math.floor((panelHeight - 316) / 40))
  query: search.text
  onReset: {
    search.text = "";
    allPins = false;
    allRecent = false;
    category = null;
    scroll.contentY = 0;
    search.input.forceActiveFocus();
  }

  Item {
    id: page0
    anchors.fill: parent

    Rectangle {
      width: parent.width
      height: parent.height - 64
      color: Color.layer
    }

    NSearchField {
      id: search
      x: 32
      y: 32
      z: 1
      width: parent.width - 64
      placeholder: "Search for apps"
      input.onAccepted: if (root.searching)
        root.launch(root.chosen)
      input.Keys.onPressed: event => {
        event.accepted = (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && (event.modifiers & Qt.ControlModifier) !== 0;
        if (event.accepted)
          root.searchWeb();
      }
      input.Keys.onDownPressed: root.move(1)
      input.Keys.onUpPressed: root.move(-1)
    }

    Item {
      id: body
      y: 84
      width: parent.width
      height: parent.height - y - 64
      clip: true

      SearchPage {
        visible: root.searching
        anchors.fill: parent
        start: root
      }

      // One category, opened from its card
      Item {
        visible: !root.searching && root.category !== null
        anchors.fill: parent
        NPlate {
          x: 32
          width: 32
          height: 32
          onClicked: root.category = null
          NIcon {
            anchors.centerIn: parent
            icon: "back"
          }
        }
        NText {
          x: 76
          height: 32
          text: root.category ? root.category.label : ""
          font.weight: Style.fontWeightSemiBold
        }
        Flickable {
          y: 44
          width: parent.width
          height: parent.height - y
          contentHeight: folder.height + 16
          boundsBehavior: Flickable.StopAtBounds
          clip: true
          Flow {
            id: folder
            x: 32
            width: parent.width - 64
            Repeater {
              model: root.category ? root.category.apps : []
              AppTile {
                required property var modelData
                entry: modelData
                start: root
              }
            }
          }
        }
      }

      Flickable {
        id: scroll
        visible: !root.searching && root.category === null
        anchors.fill: parent
        contentHeight: page.height + 24
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: page
          width: scroll.width

          SectionHeader {
            text: "Pinned"
            action: Pins.apps.length <= 2 * root.columns ? "" : root.allPins ? "Show less" : "Show all"
            onClicked: root.allPins = !root.allPins
          }
          Item {
            width: parent.width
            height: Math.min(pinned.implicitHeight, root.allPins ? 1e6 : 168)
            clip: true
            Behavior on height {
              NumberAnimation {
                duration: Style.animationSlow
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Style.decelerate
              }
            }
            Flow {
              id: pinned
              x: 32
              width: parent.width - 64
              Repeater {
                model: Pins.apps
                AppTile {
                  required property var modelData
                  required property int index
                  entry: modelData
                  start: root
                  sorter: root.sorter
                  place: index
                }
              }
            }
          }

          Item {
            width: 1
            height: 16
            visible: recommended.visible
          }
          SectionHeader {
            visible: recommended.visible
            text: "Recommended"
            action: Recent.files.length <= 2 * root.perRow ? "" : root.allRecent ? "Show less" : "Show all"
            onClicked: root.allRecent = !root.allRecent
          }
          Flow {
            id: recommended
            visible: Settings.recommended && Recent.files.length > 0
            x: 32
            width: parent.width - 64
            Repeater {
              model: Recent.files.slice(0, root.allRecent ? 18 : 2 * root.perRow)
              RecentRow {
                required property var modelData
                width: recommended.width / root.perRow
                file: modelData
                onClicked: {
                  root.openFile(modelData);
                }
              }
            }
          }

          Item {
            width: 1
            height: 16
          }
          SectionHeader {
            id: allHeader
            text: "All"
            action: "View: " + ({ category: "Category", grid: "Name grid", list: "Name list" })[Pins.view]
            actionIcon: "chevron-down"
            onClicked: root.popup(allHeader, allHeader.width - 48 - 168, 32, [
              { text: "Category", checked: Pins.view === "category", action: () => Pins.setView("category") },
              { text: "Name grid", checked: Pins.view === "grid", action: () => Pins.setView("grid") },
              { text: "Name list", checked: Pins.view === "list", action: () => Pins.setView("list") }
            ], false)
          }
          Loader {
            x: 32
            width: parent.width - 64
            sourceComponent: Pins.view === "grid" ? gridView : Pins.view === "list" ? listView : categoryView
          }
        }
      }

      NScrollRail {
        visible: scroll.visible
        target: scroll
        anchors.right: parent.right
        height: parent.height
      }
    }

    // Footer: you on the left, power on the right
    Item {
      anchors.bottom: parent.bottom
      width: parent.width
      height: 64
      NDivider {}
      NPlate {
        id: account
        x: 52
        anchors.verticalCenter: parent.verticalCenter
        width: userName.implicitWidth + 68
        height: 40
        onClicked: root.popup(account, 0, 0, [
          { text: "Change account settings", icon: "user", action: () => root.settings("yourinfo") },
          { separator: true },
          { text: "Lock", icon: "lock", action: () => { S.ControlCenter.requestAction("lock"); Panels.closeAll(); } }
        ], true)
        Rectangle {
          x: 8
          anchors.verticalCenter: parent.verticalCenter
          width: 32
          height: 32
          radius: 16
          color: Color.control
          NIcon {
            anchors.centerIn: parent
            visible: avatar.status !== Image.Ready
            icon: "user"
          }
          Image {
            id: avatar
            anchors.fill: parent
            source: S.ControlCenter.avatarUrl
            sourceSize: Qt.size(64, 64)
            mipmap: true
          }
        }
        NText {
          id: userName
          x: 52
          height: parent.height
          text: S.ControlCenter.userName
          pointSize: Style.fontSizeS
        }
      }
      NPlate {
        id: power
        anchors.right: parent.right
        anchors.rightMargin: 52
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        onClicked: root.powerMenu(power)
        NIcon {
          anchors.centerIn: parent
          icon: "power"
        }
        Tooltip {
          text: "Power"
        }
      }
    }

  }

  Component {
    id: categoryView
    Grid {
      columns: root.cards
      columnSpacing: 16
      rowSpacing: 12
      leftPadding: 16
      Repeater {
        model: Apps.categories
        CategoryCard {
          required property var modelData
          width: Math.floor((root.panelWidth - 64 - 32 - (root.cards - 1) * 16) / root.cards)
          height: implicitHeight
          group: modelData
          start: root
          onOpened: root.category = modelData
        }
      }
    }
  }
  Component {
    id: gridView
    Column {
      Repeater {
        model: Apps.letters
        Column {
          id: letter
          required property var modelData
          width: parent.width
          NText {
            x: 32
            height: 32
            text: letter.modelData.label
            pointSize: Style.fontSizeS
            font.weight: Style.fontWeightSemiBold
          }
          Flow {
            width: parent.width
            Repeater {
              model: letter.modelData.apps
              AppTile {
                required property var modelData
                entry: modelData
                start: root
              }
            }
          }
        }
      }
    }
  }
  Component {
    id: listView
    Column {
      Repeater {
        model: Apps.letters
        Column {
          id: section
          required property var modelData
          width: parent.width
          NText {
            x: 32
            height: 32
            text: section.modelData.label
            pointSize: Style.fontSizeS
            font.weight: Style.fontWeightSemiBold
          }
          Repeater {
            model: section.modelData.apps
            AppRow {
              required property var modelData
              x: 20
              width: parent.width - 40
              entry: modelData
              start: root
            }
          }
        }
      }
    }
  }
}
