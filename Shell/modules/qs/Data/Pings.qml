pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// How many things wait for you in an app, for its button on the taskbar. waku does not pass on the badges
// that apps draw themselves, so this counts: the number many apps put before their window title,
// "(3) WhatsApp", or else the notifications that came since you last used the app.
QtObject {
  id: root
  property var fresh: []                 // { id, app, aumid }, the ones you have not looked at

  // `row` is the app's row in a TaskbarModel.
  function of(row: var): int {
    if (!Settings.pings || row.active)
      return 0;
    const counted = /^\s*[([](\d{1,3})\+?[)\]]/.exec(row.title);
    return counted ? Number(counted[1]) : fresh.filter(toast => isFrom(toast, row)).length;
  }
  function seen(row: var): void {
    if (fresh.some(toast => isFrom(toast, row)))
      fresh = fresh.filter(toast => !isFrom(toast, row));
  }
  function isFrom(toast: var, row: var): bool {
    if (toast.aumid !== "" && String(row.uniqueId).toLowerCase() === "aumid:" + toast.aumid.toLowerCase())
      return true;
    // "Discord Canary" is DiscordCanary.exe
    const app = TaskPins.plain(toast.app);
    return app !== "" && (app === TaskPins.plain(String(row.exe ?? "").replace(/\.exe$/i, "")) || app === TaskPins.plain(row.title));
  }

  property Connections _feed: Connections {
    target: S.NotificationFeed
    function onToastAdded(toast: var): void {
      root.fresh = root.fresh.concat([{ id: toast.id, app: toast.appName, aumid: toast.aumid }]);
    }
  }
  // Dismissed ones no longer wait.
  property Connections _list: Connections {
    target: S.NotificationFeed.notifications
    function onValuesChanged(): void {
      const there = Array.from(S.NotificationFeed.notifications.values).map(toast => toast.id);
      if (root.fresh.some(toast => !there.includes(toast.id)))
        root.fresh = root.fresh.filter(toast => there.includes(toast.id));
    }
  }
}
