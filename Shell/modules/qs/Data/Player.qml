pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// What is playing. waku knows the song; this adds what every player in the shell needs on top: which
// way the last change went, so covers and titles can slide along with it, and which app it is.
QtObject {
  id: root
  readonly property bool here: S.Media.available && S.Media.title !== ""
  property int direction: 1              // 1 forward, -1 back

  function next(): void {
    direction = 1;
    S.Media.next();
  }
  function previous(): void {
    direction = -1;
    S.Media.previous();
  }
  function skip(seconds: real): void {
    S.Media.seek(Math.max(0, Math.min(S.Media.duration, S.Media.position + seconds)));
  }

  // ---- the styles of the music panel: a file in qs/Players and a line here
  readonly property var styles: [
    { key: "cover", text: "Cover", file: "CoverPlayer.qml" },
    { key: "card", text: "Card", file: "CardPlayer.qml" },
    { key: "record", text: "Record", file: "RecordPlayer.qml" },
    { key: "cassette", text: "Cassette", file: "CassettePlayer.qml" },
    { key: "poster", text: "Poster", file: "PosterPlayer.qml" },
    { key: "display", text: "Display", file: "DisplayPlayer.qml" },
    { key: "compact", text: "Compact", file: "CompactPlayer.qml" }
  ]
  readonly property var style: styles.find(s => s.key === Settings.player) ?? styles[0]

  // ---- the app it comes from
  readonly property string app: String(S.Media.sourceName ?? "").replace(/\.exe$/i, "")
  function isFrom(exe: string): bool {
    const name = String(exe).replace(/\.exe$/i, "").toLowerCase();
    return here && name.length > 2 && app.toLowerCase().includes(name);
  }
  // Brings the app to the front; one that already runs is not started twice.
  function openApp(): void {
    const entry = S.AppsService.heuristicLookup(app);
    if (entry)
      S.AppsService.launch(entry.id);
  }
}
