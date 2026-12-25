pragma Singleton
import QtQuick 6.10
import qs.Commons

// The version of waku. It updates itself, so this says when that happened, and which one your other devices have: if
// the shell acts up on one of them, that is the first thing to look at.
QtObject {
  id: root
  readonly property string here: Helper.waku
  readonly property var elsewhere: Object.keys(Settings.wakuVersions).filter(name => name !== Settings.deviceName).map(name => ({ name: name, version: Settings.wakuVersions[name] }))
  readonly property string text: {
    if (here === "")
      return "Not known";
    const others = elsewhere.filter(device => device.version !== here).map(device => device.version + " on " + device.name);
    return here + (others.length > 0 ? " here, " + others.join(", ") : elsewhere.length > 0 ? ", the same on your other devices" : "");
  }
  onHereChanged: if (here !== "") {
    const last = Settings.wakuVersions[Settings.deviceName];
    if (last && last !== here)
      Notices.show({ id: "waku", icon: "refresh", title: "waku was updated to " + here, text: "It was " + last + ". Look out for anything odd", action: () => Controls.goTo("shell:system") });
    if (last !== here)
      _works.restart();
  }
  // It counts as working after a while
  property Timer _works: Timer {
    interval: 60000
    onTriggered: Settings.set("wakuVersions", Object.assign({}, Settings.wakuVersions, { [Settings.deviceName]: root.here }))
  }
}
