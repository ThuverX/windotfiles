pragma Singleton
import QtQuick 6.10
import Quickshell
import waku.services as S
import qs.Commons

// What is pinned to Start and which view "All" uses, saved in settings\win11_start.json.
// Until you pin something it holds the apps you start most.
QtObject {
  id: root
  property var suggested: []             // the apps you start most, until you pin something
  readonly property var ids: Array.isArray(file.values.ids) ? file.values.ids : suggested
  readonly property string view: ["category", "grid", "list"].includes(file.values.view) ? file.values.view : "category"
  readonly property var apps: S.AppsService.count === 0 ? [] : ids.map(id => S.AppsService.byId(id)).filter(e => e)

  function has(id: string): bool {
    return ids.indexOf(id) >= 0;
  }
  function toggle(id: string): void {
    save(has(id) ? ids.filter(x => x !== id) : ids.concat([id]));
  }
  function toFront(id: string): void {
    save([id].concat(ids.filter(x => x !== id)));
  }
  // Puts the app at one place of `apps` at another. Pins of apps that are not on this device have no place there.
  function move(from: int, to: int): void {
    const id = apps[from].id, other = apps[to].id;
    const rest = ids.filter(x => x !== id);
    rest.splice(rest.indexOf(other) + (from < to ? 1 : 0), 0, id);
    save(rest);
  }
  function setView(next: string): void {
    file.put(Object.assign({}, file.values, { ids: ids, view: next }));
  }
  function save(next: var): void {
    file.put(Object.assign({}, file.values, { ids: next }));
  }

  readonly property bool ready: S.AppsService.ready
  onReadyChanged: suggest()
  function suggest(): void {
    if (ready && file.fresh)
      suggested = S.AppsService.search("", 16).map(e => e.id);
  }
  property Store file: Store {
    path: Quickshell.shellPath("settings/win11_start.json")
    before: Quickshell.env("LOCALAPPDATA") + "/waku/win11_start.json"
  }
  Component.onCompleted: {
    file.load();
    suggest();
  }
}
