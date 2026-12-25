pragma Singleton
import QtQuick 6.10
import Quickshell
import waku.services as S
import qs.Commons

// The switches and actions every look shares, so each one only has to draw them.
QtObject {
  id: root
  readonly property bool wired: S.Network.kind === "ethernet"
  readonly property string netName: wired ? "Ethernet" : S.Network.ssid || "Wi-Fi"
  readonly property string netIcon: {
    if (wired)
      return "ethernet";
    if (S.Network.kind !== "wifi")
      return "no-network";
    const s = S.Network.signalPercent;
    return s > 75 ? "wifi-4" : s > 50 ? "wifi-3" : s > 25 ? "wifi-2" : "wifi-1";
  }
  readonly property string volumeIcon: {
    const v = S.AudioOutput.volume;
    return S.AudioOutput.muted || !S.AudioOutput.available ? "volume-mute" : v > 66 ? "volume-3" : v > 33 ? "volume-2" : v > 0 ? "volume-1" : "volume-0";
  }
  // Every switch, with the page of the settings it belongs to; quick settings shows them all, the looks
  // only the first four.
  readonly property var toggles: allToggles.slice(0, 4)
  readonly property var allToggles: [
    { id: "network", page: "shell:network", icon: wired ? "ethernet" : "wifi-4", text: netName, on: wired || S.Network.wifiEnabled },
    { id: "bluetooth", page: "shell:network", icon: "bluetooth", text: S.Bluetooth.connectedCount > 0 ? S.Bluetooth.connectedNames[0] : "Bluetooth", on: S.Bluetooth.radioOn },
    { id: "dnd", page: "shell:quick", icon: "dnd", text: "Do not disturb", on: S.ControlCenter.dndActive },
    { id: "mic", page: "shell:sound", icon: S.AudioInput.muted ? "mic-off" : "mic", text: S.AudioInput.muted ? "Mic muted" : "Microphone", on: S.AudioInput.available && !S.AudioInput.muted },
    { id: "dark", page: "colors", icon: "dark-mode", text: "Dark mode", on: S.ControlCenter.darkMode },
    { id: "access", page: "easeofaccess", icon: "accessibility", text: "Accessibility", on: false }
  ].concat(!Power.available ? [] : [
    { id: "power", page: "shell:power", icon: "speed", text: mode?.name ?? "Power mode", on: mode !== undefined && mode === modes[modes.length - 1] },
    { id: "airplane", page: "network-airplanemode", icon: "airplane", text: "Airplane mode", on: airplane }
  ])
  readonly property var modes: S.ControlCenter.powerModeAvailable ? Array.from(S.ControlCenter.powerModes) : []
  readonly property var mode: modes.find(m => m.active)

  // Wi-Fi and Bluetooth both off. Windows lets nobody else at its own airplane mode; this does the same for those two.
  readonly property bool airplane: S.Network.wifiAvailable && !S.Network.wifiEnabled && !(S.Bluetooth.available && S.Bluetooth.radioOn)
  property var _before: ({ wifi: true, bluetooth: false })
  function toggleAirplane(): void {
    if (airplane) {
      S.Network.setWifiEnabled(_before.wifi);
      if (S.Bluetooth.available)
        S.Bluetooth.setRadio(_before.bluetooth);
      return;
    }
    _before = { wifi: S.Network.wifiEnabled, bluetooth: S.Bluetooth.radioOn };
    S.Network.setWifiEnabled(false);
    if (S.Bluetooth.available)
      S.Bluetooth.setRadio(false);
  }

  function toggle(id: string): void {
    if (id === "network") {
      if (wired || !S.Network.wifiAvailable)
        settings("network");
      else
        S.Network.setWifiEnabled(!S.Network.wifiEnabled);
    } else if (id === "bluetooth") {
      if (S.Bluetooth.available)
        S.Bluetooth.setRadio(!S.Bluetooth.radioOn);
      else
        settings("bluetooth");
    } else if (id === "dnd") {
      S.ControlCenter.toggleDnd();
    } else if (id === "mic") {
      S.AudioInput.muted = !S.AudioInput.muted;
    } else if (id === "dark") {
      S.ControlCenter.toggleTheme();
    } else if (id === "power") {
      if (modes.length > 0)
        S.ControlCenter.setPowerMode(modes[(modes.indexOf(mode) + 1) % modes.length].id);
      else
        goTo("shell:power");
    } else if (id === "airplane") {
      toggleAirplane();
    } else if (id === "access") {
      settings("easeofaccess");
    }
  }
  property bool awake: false             // keeps the PC from going to sleep, until the shell stops

  function nudgeVolume(delta: int): void {
    S.AudioOutput.volume = Math.max(0, Math.min(100, S.AudioOutput.volume + (delta > 0 ? 1 : -1) * Settings.volumeStep));
  }
  // For what has to be clicked twice. True once it is done; a double click counts as one.
  property double _askedAt: 0
  function confirm(id: string): bool {
    if (S.ControlCenter.pendingAction === id && Date.now() - _askedAt < 600)
      return false;
    const done = S.ControlCenter.requestAction(id);
    if (!done)
      _askedAt = Date.now();
    return done;
  }
  function settings(page: string): void {
    Starter.open("ms-settings:" + page);
  }
  // To a page of our own settings ("shell:sound") or of Windows' ("display"), away from the panel you are in
  function goTo(page: string): void {
    if (page === "" || page.startsWith("shell")) {
      Panels.page = page.split(":")[1] ?? "look";
      Panels.swap("settings");
      return;
    }
    settings(page);
    Panels.closeAll();
  }
  function openFolder(path: string): void {
    Starter.open(path.replace(/%(\w+)%/g, (all, name) => Quickshell.env(name) || all));
  }

  function showDesktop(): void {
    Helper.press("D");
  }
  function taskView(): void {
    Helper.press("Tab");
  }
  function nextLanguage(): void {
    Helper.press("Space");
  }
  function runDialog(): void {
    Helper.press("R");
  }

  // Notifications, without what they say if you hid that
  readonly property var notes: Settings.noteText ? S.Notifications.items : Array.from(S.Notifications.items).map(n => ({ id: n.id, app: n.app, title: "New message", body: "", time: n.time }))
}
