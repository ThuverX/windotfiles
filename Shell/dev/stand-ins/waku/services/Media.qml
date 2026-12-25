pragma Singleton
import QtQuick

QtObject {
  id: r
  property bool available: true
  property string title: "Slow Weather"
  property string artist: "Paper Lanterns"
  property string album: "Low Tide"
  property string sourceName: "Spotify"
  property string thumbnailUrl: Qt.resolvedUrl("../../../pictures/cover.png")
  property bool playing: true
  property double position: 74
  property double duration: 231
  property bool canPrevious: true
  property bool canPlayPause: true
  property bool canNext: true
  function playPause() {
    playing = !playing;
  }
  function next() {
    position = 0;
    title = "Harbour Lights";
    thumbnailUrl = Qt.resolvedUrl("../../../pictures/cover2.png");
  }
  function previous() {
    position = 0;
    title = "Slow Weather";
    thumbnailUrl = Qt.resolvedUrl("../../../pictures/cover.png");
  }
  function seek(s) {
    position = s;
  }
  property Timer t: Timer {
    running: r.playing
    interval: 1000
    repeat: true
    onTriggered: r.position += 1
  }
}
