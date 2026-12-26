pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// Locking, sleeping and shutting down, and the menu for it. One click does it: the menu is there to choose in.
QtObject {
  id: root
  // `ends`: it closes your apps
  readonly property var actions: [
    { id: "lock", text: "Lock", icon: "lock" },
    { id: "sleep", text: "Sleep", icon: "sleep" },
    { id: "signOut", text: "Sign out", icon: "signout", ends: true },
    { id: "restart", text: "Restart", icon: "restart", ends: true },
    { id: "shutdown", text: "Shut down", icon: "power", ends: true }
  ]
  // ---- the styles of the menu: a file in qs/PowerMenu, a picture in assets/power and a line here. `farewell` is how
  // long it takes to go once you chose, in milliseconds.
  readonly property var styles: [
    { key: "corner", text: "Popup", file: "PowerCorner.qml" },
    { key: "question", text: "Dialog", file: "PowerQuestion.qml" },
    { key: "panel", text: "Side panel", file: "PowerPanel.qml" },
    { key: "bar", text: "Taskbar", file: "PowerBar.qml" },
    { key: "drop", text: "Top bar", file: "PowerDrop.qml" },
    { key: "menu", text: "Context menu", file: "" },      // at the button; without one it is the popup
    { key: "full", text: "Clock and tiles", file: "PowerFull.qml" },
    { key: "welcome", text: "Lock screen", file: "PowerWelcome.qml" },
    { key: "windows", text: "Open windows", file: "PowerWindows.qml" },
    { key: "mosaic", text: "Mosaic", file: "PowerMosaic.qml" },
    { key: "half", text: "Split screen", file: "PowerHalf.qml" },
    { key: "switches", text: "Switches", file: "PowerSwitches.qml", farewell: 520 },
    { key: "sunset", text: "Sunset", file: "PowerSunset.qml", farewell: 700 },
    { key: "symbol", text: "Symbol", file: "PowerSymbol.qml", farewell: 420 },
    { key: "departures", text: "Departures", file: "PowerDepartures.qml", farewell: 700 },
    { key: "terminal", text: "Terminal", file: "PowerTerminal.qml", farewell: 480 }
  ]
  readonly property var style: styles.find(s => s.key === Settings.powerMenu) ?? styles[0]
  readonly property string file: style.file || "PowerCorner.qml"

  property var showing: null             // the screen the menu is on
  property real at: -1                   // where the button is on that screen, -1 without one
  function show(screen: var, x: real): void {
    const on = screen ?? Panels.screen;
    at = x;
    Panels.closeAll();
    showing = on;
  }
  function run(id: string): void {
    showing = null;
    Panels.closeAll();
    // waku wants to be asked twice for what ends your session. The choice in the menu was the first time.
    if (!S.ControlCenter.requestAction(id))
      S.ControlCenter.requestAction(id);
  }
}
