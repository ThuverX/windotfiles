pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// Finds an accent colour in the wallpaper, when you asked for that. The last one is kept in the
// settings, so the shell starts in the right colour.
QtObject {
  id: root
  readonly property bool wanted: Settings.accent === "wallpaper"
  // Of a moving wallpaper the preview; until Wallpaper Engine has answered, nothing is known.
  readonly property string picture: Engine.showing ? (Engine.items.find(i => Engine.folderOf(i.path) === Engine.now)?.preview ?? "") : S.Wallpapers.current
  readonly property string wish: wanted ? picture : ""
  onWishChanged: look()
  function start(): void {
    look();
  }
  function look(): void {
    if (wish !== "")
      S.ColorScheme.fromImage(wish, "vibrant", true);
  }
  property Connections finder: Connections {
    target: S.ColorScheme
    function onFromImageFinished(path: string, scheme: var): void {
      if (root.wanted && scheme.valid)
        Settings.set("wallAccent", String(scheme.colors.primary));
    }
    function onFromImageFailed(path: string, error: string): void {
      console.warn("win11: no colour from", path, error);
    }
  }
}
