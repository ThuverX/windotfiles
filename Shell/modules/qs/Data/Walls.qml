pragma Singleton
import QtQuick 6.10
import Quickshell
import waku
import waku.services as S
import qs.Commons

// Every wallpaper there is: pictures from a folder, which waku sets, and moving ones, which Wallpaper
// Engine plays. Nothing happens to your wallpaper until you pick one or ask for a regular change.
QtObject {
  id: root
  readonly property string folder: Settings.wallFolder !== "" ? Settings.wallFolder : (Quickshell.env("SystemRoot") || "C:\\Windows") + "\\Web\\Wallpaper"
  readonly property var pictures: Array.from(S.Wallpapers.files).map(f => ({ path: f.path, name: nameOf(f.path), moving: false, picture: f.path }))
  readonly property var moving: Engine.items.map(i => ({ path: i.path, name: i.name, moving: true, picture: i.preview }))
  property bool ready: false             // waku knows our folder
  property var showing: null             // the screen the picker is on, or null
  signal applied                         // the wallpaper asked for is on its way to the screen

  function nameOf(path: string): string {
    return path.replace(/^.*[\\\/]/, "").replace(/\.[a-z]+$/i, "").replace(/[_-]+/g, " ");
  }
  function same(a: string, b: string): bool {
    const plain = p => p.replace(/\\/g, "/").toLowerCase();
    return plain(a) === plain(b);
  }
  function isNow(wall: var): bool {
    if (wall.moving)
      return Engine.showing && Engine.folderOf(wall.path) === Engine.now;
    return !Engine.showing && same(wall.path, S.Wallpapers.current);
  }

  // ---- pictures for Image: the whole one, and a small copy that waku keeps
  function url(path: string): string {
    return path === "" ? "" : "file:///" + encodeURI(path.replace(/\\/g, "/").replace(/^\/+/, "")).replace(/#/g, "%23").replace(/\?/g, "%3F");
  }
  function thumb(wall: var, width: int): string {
    // Previews of moving ones are small already, and often a GIF, which has no small copy
    return wall.moving ? url(wall.picture) : Thumbnails.url(wall.picture.replace(/\\/g, "/"), width);
  }

  // ---- doing things
  // When the shell starts. The library is read a little later, so it does not slow the start down.
  function start(): void {
    if (Settings.wallEvery > 0)
      apply();
    warmUp.start();
    WallColor.start();
  }
  function show(screen: var): void {
    Panels.closeAll();
    refresh();
    showing = screen ?? Panels.screen ?? ScreenList.primary;
  }
  function refresh(): void {
    apply();
    S.Wallpapers.refresh();
    Engine.refresh();
  }
  function keep(wall: var): void {
    if (wall.moving) {
      Engine.open(wall.path);
      return;
    }
    uncover();
    S.Wallpapers.setWallpaper(wall.path);
    applied();
  }
  function surprise(): void {
    uncover();
    S.Wallpapers.random();
  }
  // A moving wallpaper lies over the one of Windows.
  function uncover(): void {
    if (Engine.running)
      Engine.close();
  }
  function apply(): void {
    ready = true;
    S.Wallpapers.setLockScreen = Settings.wallLock;
    S.Wallpapers.configure(folder, "", "", Settings.wallEvery);
  }
  readonly property string wishes: [folder, Settings.wallEvery, Settings.wallLock].join("|")
  onWishesChanged: if (ready || Settings.wallEvery > 0)
    Qt.callLater(apply)

  function chooseFolder(): void {
    chooser.ask();
  }

  property Timer warmUp: Timer {
    interval: 8000
    onTriggered: Engine.refresh()
  }
  property Connections engine: Connections {
    target: Engine
    function onOpened(): void {
      root.applied();
    }
  }
  property FolderDialog chooser: FolderDialog {
    onChosen: path => {
      Settings.set("wallFolder", path);
      // The dialog took the focus, so the panel closed
      Panels.page = "wallpaper";
      Panels.swap("settings");
    }
  }
}
