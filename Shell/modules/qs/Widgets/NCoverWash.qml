import QtQuick 6.10
import QtQuick.Effects
import waku.services as S
import qs.Commons

// The cover of what is playing, blown up, blurred and darkened: a background that changes with the
// music. A new cover fades in over the old one.
Item {
  id: root
  property real dim: 0.45
  property bool pale: false              // lightened instead, for dark words
  clip: true
  readonly property string source: S.Media.thumbnailUrl
  property string before: ""             // the cover it comes from
  Component.onCompleted: before = source    // so a new panel does not start dark
  onSourceChanged: if (fresh.status === Image.Ready)
    before = String(fresh.source)

  component Art: Image {
    anchors.fill: parent
    sourceSize: Qt.size(96, 96)
    fillMode: Image.PreserveAspectCrop
  }
  Item {
    id: art
    anchors.fill: parent
    visible: false
    layer.enabled: true
    Art {
      source: root.before
    }
    Art {
      id: fresh
      source: root.source
      onSourceChanged: fade.restart()
      NumberAnimation on opacity {
        id: fade
        from: 0
        to: 1
        duration: Style.ms(600)
      }
    }
  }
  MultiEffect {
    anchors.fill: parent
    anchors.margins: -40
    source: art
    visible: root.source !== ""
    blurEnabled: true
    blur: 1
    blurMax: 64
    blurMultiplier: 1.4
    saturation: 0.25
    autoPaddingEnabled: false
  }
  Rectangle {
    anchors.fill: parent
    color: root.pale ? Qt.rgba(1, 1, 1, root.dim) : Qt.rgba(0, 0, 0, root.dim)
  }
}
