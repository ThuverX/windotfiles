pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// The battery, on a device that has one: how full, how long still, when to say something, and what is left out to
// make it last.
QtObject {
  id: root
  readonly property bool available: battery.available
  readonly property int percent: battery.percent
  readonly property bool charging: available && battery.charging
  readonly property bool plugged: battery.plugged || battery.charging
  readonly property bool low: available && !plugged && percent <= 10
  readonly property string icon: (charging ? "charging-" : "battery-") + Math.max(0, Math.min(10, Math.round(percent / 10)))
  readonly property string left: {
    const minutes = Math.round(battery.timeRemaining / 60);
    if (plugged || minutes <= 0 || minutes > 48 * 60)
      return "";
    return minutes < 60 ? minutes + " min" : Math.floor(minutes / 60) + " h" + (minutes % 60 ? " " + minutes % 60 + " min" : "");
  }
  readonly property string text: percent + "%" + (charging ? ", charging" : plugged ? ", plugged in" : left !== "" ? ", " + left + " left" : "")
  property S.Battery battery: S.Battery {}

  // Shorter animations, and none that only play. Everything still works the same.
  readonly property bool saving: available && !plugged && Settings.batterySaves
  property Binding _calm: Binding {
    target: Settings
    property: "calm"
    value: root.saving
  }

  // ---- warnings, each once until it is charged again
  readonly property var levels: [20, 10, 5]
  property int warned: 101               // the last level there was a warning for
  // Later, when all that changed at the same time is in
  onPercentChanged: Qt.callLater(watch)
  onPluggedChanged: Qt.callLater(watch)
  onAvailableChanged: Qt.callLater(watch)
  function watch(): void {
    if (!available || plugged || percent > levels[0] + 2) {
      warned = 101;
      Notices.drop("battery");
      return;
    }
    const level = levels.filter(l => percent <= l).pop();
    if (level === undefined || level >= warned)
      return;
    warned = level;
    if (Settings.batteryWarns)
      Notices.show({ id: "battery", icon: icon, title: percent + "% battery left", text: (left !== "" ? "About " + left + ". " : "") + "Time to plug it in", urgent: level <= 10, action: () => Controls.goTo("shell:power") });
  }
}
