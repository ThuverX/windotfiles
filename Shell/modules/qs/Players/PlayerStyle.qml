import QtQuick 6.10
import waku.services as S
import qs.Commons

// What a style of the music panel starts from. MusicFlyout loads one and takes its size from
// `implicitWidth` and `implicitHeight`; opening, keys and the wheel are done there.
Item {
  id: root
  required property var panel            // the MusicFlyout
  readonly property bool playing: S.Media.playing
  readonly property real part: S.Media.duration > 0 ? Math.min(1, S.Media.position / S.Media.duration) : 0
  // For what keeps moving while a song plays: not when the panel is closed, or animations are off
  readonly property bool moving: (panel.visible || panel.slide > 0) && Style.speed > 0
  readonly property real arrive: panel.arrive
}
