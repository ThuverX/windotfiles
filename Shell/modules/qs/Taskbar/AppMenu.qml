import QtQuick 6.10
import waku.services as S
import qs.Data

// The right-click menu of an app on the taskbar, and that of one window in its preview. `source` is the
// TaskbarModel a row comes from.
QtObject {
  id: root
  property var source: null

  function short(name: string): string {
    return name.length > 40 ? name.slice(0, 26).trim() + " \u2026 " + name.slice(-10) : name;
  }
  // The app itself, as Start knows it; the button only knows its windows.
  function entryOf(row: var): var {
    return S.AppsService.heuristicLookup(String(row.exe ?? "").replace(/\.exe$/i, "")) ?? S.AppsService.heuristicLookup(row.title);
  }

  function another(row: var): void {
    Starter.another(row.uniqueId, entryOf(row));
  }

  // `home` is the id of its pin, when waku does not see that it is pinned.
  function app(row: var, home: string): var {
    const index = row.index;
    const entry = entryOf(row);
    const items = Recent.openedWith(row.exe).slice(0, 5).map(file => ({
          text: short(file.name),
          icon: Recent.icon(file.name),
          action: () => Starter.open(file.path)
        }));
    if (items.length > 0)
      items.push({ separator: true });

    if (Player.isFrom(row.exe)) {
      items.push({ text: S.Media.playing ? "Pause" : "Play", icon: S.Media.playing ? "media-pause" : "media-play", action: () => S.Media.playPause() });
      items.push({ text: "Next song", icon: "media-next", enabled: S.Media.canNext, action: () => Player.next() });
      items.push({ separator: true });
    }
    items.push({ text: row.running ? "Open new window" : row.title, icon: "new-window", enabled: !row.running || !!entry, action: () => row.running ? another(row) : source.launch(index) });
    if (entry) {
      items.push({ text: "Run as administrator", icon: "shield", action: () => S.AppsService.launchAsAdmin(entry.id) });
      items.push({ text: "Open file location", icon: "folder-open", action: () => S.AppsService.openLocation(entry.id) });
    }
    const pinned = row.pinned || home !== "";
    items.push({ text: pinned ? "Unpin from taskbar" : "Pin to taskbar", icon: pinned ? "unpin" : "pin", action: () => home !== "" ? TaskPins.unpinAsked(home) : source.togglePin(index) });
    if (row.running) {
      items.push({ separator: true });
      items.push({ text: "End task", icon: "task-manager", action: () => Helper.endTask(row.hwnd) });
      items.push({ text: row.windowCount > 1 ? "Close all windows" : "Close window", icon: "close", action: () => source.closeAll(index) });
    }
    return items;
  }

  // `others` are the rows of the app's other windows.
  function window(row: var, others: var): var {
    const items = [
      { text: "Close window", icon: "close", action: () => source.closeWindow(row.index) }
    ];
    if (others.length > 0)
      items.push({ text: others.length === 1 ? "Close the other window" : "Close the other " + others.length, icon: "window", action: () => others.slice().sort((a, b) => b - a).forEach(index => source.closeWindow(index)) });
    items.push({ separator: true });
    items.push({ text: "End task", icon: "task-manager", action: () => Helper.endTask(row.hwnd) });
    return items;
  }
}
