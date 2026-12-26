pragma Singleton
import QtQuick 6.10
import waku.services as S
import qs.Commons

// The popup for volume and brightness: which of the two it shows now. Flyouts/LevelWindow draws it.
QtObject {
  id: root
  property string now: ""                // "volume" or "brightness", "" for none
  property bool held: false              // you are pointing at it
  function show(kind: string): void {
    // These two show it already
    if (!Settings.levelPopup || Panels.open === "quick" || Panels.open === "settings")
      return;
    now = kind;
    going.restart();
  }
  onHeldChanged: if (now !== "")
    going.restart()

  readonly property bool volume: now !== "brightness"
  readonly property int value: volume ? S.AudioOutput.volume : S.ControlCenter.brightness
  function set(level: int): void {
    if (volume)
      S.AudioOutput.volume = level;
    else
      S.ControlCenter.setBrightness(level);
  }
  onValueChanged: if (now !== "")
    going.restart()

  property Timer _going: Timer {
    id: going
    interval: 1800
    onTriggered: if (root.held)
      restart();
    else
      root.now = ""
  }
  // The keys. Windows does not get to see those for the volume, so its own popup stays away.
  property Connections _keys: Connections {
    target: Helper
    function onVolumePressed(step: int): void {
      if (step === 0)
        S.AudioOutput.muted = !S.AudioOutput.muted;
      else {
        if (step > 0)
          S.AudioOutput.muted = false;
        Controls.nudgeVolume(step);
      }
      root.show("volume");
    }
    function onBrightnessPressed(): void {
      root.show("brightness");
    }
  }
}
