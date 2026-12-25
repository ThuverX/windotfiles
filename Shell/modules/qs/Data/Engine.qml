pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import waku

// Wallpaper Engine: what is installed, what is showing, and the commands it takes. Everything goes
// through tools/engine.ps1, except the quick commands, which only work while it runs anyway.
QtObject {
  id: root
  property string exe: ""                // "" when it is not installed
  property bool running: false
  property var items: []                 // [{ path, name, type, preview }], the newest first
  property var playlists: []
  property string now: ""                // the folder of the wallpaper it shows, or ""
  readonly property bool available: exe !== ""
  readonly property bool showing: running && now !== ""
  signal opened                          // the wallpaper asked for has been handed over

  readonly property string script: Quickshell.shellPath("tools/engine.ps1")
  readonly property var powershell: ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", script]

  // The folder a wallpaper is in: the one thing its project and what Wallpaper Engine plays share.
  function folderOf(path: string): string {
    return path.replace(/\\/g, "/").replace(/\/[^\/]*$/, "").toLowerCase();
  }
  function refresh(): void {
    reader.running = true;
  }
  function open(path: string): void {
    running = true;
    now = folderOf(path);
    opener.command = powershell.concat(["-Open", path, "-Monitors", String(ScreenList.screens.length)]);
    opener.running = true;
  }
  function openPlaylist(name: string): void {
    opener.command = powershell.concat(["-Playlist", name, "-Monitors", String(ScreenList.screens.length)]);
    opener.running = true;
  }
  // Takes its wallpaper away, so that the one of Windows can be seen.
  function close(): void {
    now = "";
    control(["closeWallpaper"]);
  }
  // pause, play, mute, unmute or nextWallpaper: these are for every screen by themselves
  function control(command: var): void {
    if (available && running)
      Quickshell.execDetached([exe, "-control"].concat(command));
  }

  property Process reader: Process {
    command: root.powershell
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const found = JSON.parse(text);
          root.exe = found.exe;
          root.running = found.running;
          root.playlists = found.playlists;
          root.now = found.now.length > 0 ? root.folderOf(found.now[0]) : "";
          root.items = found.items;      // last: who sees a new list may ask which one is showing
        } catch (e) {
          console.warn("win11: could not read the Wallpaper Engine library:", e);
        }
      }
    }
  }
  property Process opener: Process {
    stdout: StdioCollector {
      onStreamFinished: root.opened()
    }
  }
}
