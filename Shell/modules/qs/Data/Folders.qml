pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons

// Your own folders, where they really are: the place you chose in the settings, or else the one
// Windows has, which is not always in your user folder.
QtObject {
  id: root
  property var known: ({})               // from Windows, by name
  property var missing: []               // paths with nothing there
  readonly property var all: [
    { text: "Desktop", icon: "desktop" },
    { text: "Downloads", icon: "download" },
    { text: "Documents", icon: "document" },
    { text: "Pictures", icon: "picture" },
    { text: "Videos", icon: "video" },
    { text: "Music", icon: "music" }
  ].map(f => {
    const own = Settings.folderPaths[f.text];
    const path = own ?? known[f.text] ?? Quickshell.env("USERPROFILE") + "\\" + f.text;
    return { text: f.text, icon: f.icon, path: path, own: own !== undefined, gone: missing.includes(path) };
  })
  readonly property var shown: all.filter(f => !Settings.folderHidden.includes(f.text))
  readonly property var downloads: all[1]
  Component.onCompleted: refresh()

  function refresh(): void {
    reader.command = ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("tools/folders.ps1")].concat(Object.values(Settings.folderPaths));
    reader.running = true;
  }
  // A folder that is not there cannot open, so this leads to where you can say where it is.
  function open(folder: var): void {
    if (!folder.gone) {
      Starter.open(folder.path);
      Panels.closeAll();
      return;
    }
    Panels.page = "start";
    Panels.swap("settings");
  }

  // ---- choosing one yourself
  property string asking: ""
  function choose(name: string): void {
    asking = name;
    dialog.ask();
  }
  function put(name: string, path: string): void {
    const next = Object.assign({}, Settings.folderPaths);
    if (path === "")
      delete next[name];
    else
      next[name] = path;
    Settings.set("folderPaths", next);
    refresh();
  }
  property FolderDialog dialog: FolderDialog {
    onChosen: path => {
      root.put(root.asking, path);
      // The dialog took the focus, so the panel closed
      Panels.page = "start";
      Panels.swap("settings");
    }
  }

  property Process reader: Process {
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const said = JSON.parse(text);
          root.known = said.folders;
          root.missing = said.missing;
        } catch (e) {
          console.warn("win11: could not ask Windows where your folders are:", e);
        }
      }
    }
  }
}
