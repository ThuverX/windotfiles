pragma Singleton
import QtQuick 6.10
import Quickshell
import waku.services as S
import qs.Commons
import "Categories.js" as Categories
import "Finder.js" as Finder

// Every app in the Start Menu, from waku's catalogue, in the orders the views need.
QtObject {
  readonly property bool ready: S.AppsService.ready
  readonly property var all: {
    if (S.AppsService.count === 0)
      return [];
    return Array.from(S.AppsService.applications.values).filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name));
  }
  readonly property var categories: Categories.group(all)
  readonly property var letters: Categories.letters(all)

  function icon(entry: var): string {
    return entry && entry.glyph === undefined ? Quickshell.iconPath(entry.icon, true) : "";
  }
  // The icon of an app by what its button on the taskbar knows
  function iconFor(row: var): string {
    return icon(S.AppsService.heuristicLookup(String(row.exe ?? "").replace(/\.exe$/i, "")) ?? S.AppsService.heuristicLookup(row.title));
  }
  function byId(id: string): var {
    return S.AppsService.byId(id);
  }
  // Answers first, then apps, settings pages, folders, recent files and other files, at most `room` of them. Anything that is
  // not an app has a `glyph` instead of an icon and says what `kind` it is. The web is in Data/Web.
  function search(query: string, room: int): var {
    const q = query.trim();
    if (q === "")
      return [];
    const answer = Answers.to(q);
    const recent = Finder.named(q, Recent.files.map(f => ({ id: "file:" + f.path, name: f.name, glyph: Recent.icon(f.name), path: f.path })), "Recent file");
    const files = Files.named(q).filter(f => !recent.some(r => r.path.toLowerCase() === f.path.toLowerCase()));
    return (answer ? [answer] : []).concat(Starter.rank(S.AppsService.search(q, 8), q), Finder.settings(q).filter(p => Settings.findSettings || p.page.startsWith("shell")),
                      Finder.named(q, !Settings.findFolders ? [] : Folders.shown.map(f => ({ id: "dir:" + f.path, name: f.text, glyph: f.icon, folder: f })), "Folder"),
                      recent, files.map(f => ({ id: "file:" + f.path, name: f.name, kind: f.folder ? "Folder" : "File", glyph: f.folder ? "folder" : Recent.icon(f.name), path: f.path }))).slice(0, room);
  }
  function isApp(entry: var): bool {
    return !!entry && entry.glyph === undefined;
  }
}
