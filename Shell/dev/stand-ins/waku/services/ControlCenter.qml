pragma Singleton
import QtQuick
import waku

QtObject {
  id: r
  property bool darkMode: true
  property bool dndActive: false
  property bool brightnessAvailable: false
  property int brightness: 60
  property string userName: "You"
  property string avatarUrl: ""
  property string pendingAction: ""
  property bool contrastAvailable: false
  property int contrast: 50
  function setContrast(v) {
    contrast = v;
  }
  property bool powerModeAvailable: true
  property string powerPlanName: "Balanced"
  property var powerModes: [
    {
      id: "e",
      name: "Best efficiency",
      active: false
    },
    {
      id: "b",
      name: "Balanced",
      active: true
    },
    {
      id: "p",
      name: "Best performance",
      active: false
    }
  ]
  function setPowerMode(i) {
    powerModes = powerModes.map(m => ({
      id: m.id,
      name: m.name,
      active: m.id === i
    }));
    return true;
  }
  property var powerPlans: [
    {
      id: "x",
      name: "Balanced",
      active: true
    }
  ]
  function setPowerPlan(i) {
    return true;
  }
  function refresh() {
  }
  function toggleDnd() {
    dndActive = !dndActive;
  }
  function toggleTheme() {
    darkMode = !darkMode;
  }
  function setBrightness(v) {
    brightness = v;
  }
  function cancelAction() {
    pendingAction = "";
  }
  function requestAction(id) {
    if (["lock", "sleep"].includes(id) || pendingAction === id) {
      Desk.log("ACTION" + " " + id);
      pendingAction = "";
      return true;
    }
    pendingAction = id;
    return false;
  }
}
