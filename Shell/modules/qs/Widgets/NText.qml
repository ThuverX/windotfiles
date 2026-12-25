import QtQuick 6.10
import qs.Commons

Text {
  id: root
  property string family: Style.font
  property real pointSize: Style.fontSizeM
  property bool richTextEnabled: false
  property bool markdownTextEnabled: false

  opacity: enabled ? 1.0 : 0.6
  font.family: root.family
  font.pointSize: Math.max(1, root.pointSize * Settings.textScale)
  font.weight: Style.fontWeightRegular
  color: Color.text
  elide: Text.ElideRight
  wrapMode: Text.NoWrap
  verticalAlignment: Text.AlignVCenter
  textFormat: richTextEnabled ? Text.RichText : markdownTextEnabled ? Text.MarkdownText : Text.PlainText
}
