import QtQuick 6.10
import qs.Widgets
import qs.Data

// The picture of anything Start can open: an app's own icon, or a glyph for a page, folder, file or sum.
Item {
  id: root
  property var entry: null
  property int size: 32
  property alias glyphSize: glyph.pointSize
  property alias color: glyph.color
  property alias awake: glyph.awake
  width: size
  height: size
  Image {
    anchors.fill: parent
    source: Apps.icon(root.entry)
    sourceSize: Qt.size(root.size * 2, root.size * 2)
    asynchronous: true
    mipmap: true
  }
  NIcon {
    id: glyph
    anchors.centerIn: parent
    icon: root.entry && !Apps.isApp(root.entry) ? root.entry.glyph : ""
  }
}
