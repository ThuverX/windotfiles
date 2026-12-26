// Windows 11's taskbar and Start menu for waku, built from Octalia's base widgets. See README.md.
pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Flyouts
import qs.Data
import qs.PowerMenu
import qs.Prefs
import Quickshell.Wayland
import qs.Start
import qs.Taskbar
import qs.Wallpaper

ShellRoot {
  id: shell
  // The taskbar stays put behind maximized windows; only real fullscreen hides it.
  maximizedAutoHideEnabled: false
  // Windows behave like Windows: no tiling.
  Component.onCompleted: {
    S.Tiling.enabled = false;
    void Version.here;                   // it says something when waku was updated
    Walls.start();
  }

  property var primaryBar: null

  Variants {
    model: Settings.allMonitors ? ScreenList.screens : [ScreenList.primary]
    delegate: TaskbarWindow {
      id: bar
      required property var modelData
      screen: modelData
      full: modelData.primary
      previews: Settings.previews ? thumbs : null
      // Which screen is the main one can change
      Component.onCompleted: if (full)
        shell.primaryBar = bar
      onFullChanged: if (full)
        shell.primaryBar = bar
    }
  }

  Previews {
    id: thumbs
  }
  // One Start menu at a time: the one of the look in use.
  Loader {
    id: startMenu
    source: "modules/qs/Looks/" + Look.now.start
    onSourceChanged: if (Panels.open === "start")
      Panels.closeAll()
  }
  MusicFlyout {}
  SettingsFlyout {}
  WallPicker {}
  PowerMenu {}
  IdleInhibitor {
    enabled: Controls.awake
  }
  QuickSettings {}
  NoticeWindow {}
  LevelWindow {}
  CalendarFlyout {}
  TrayFlyout {
    centre: shell.primaryBar ? shell.primaryBar.chevronCentre : 0
    count: shell.primaryBar ? shell.primaryBar.hiddenIcons : 1
  }
  MenuWindow {
    id: menu
  }
  // wakuc call look set deck
  IpcHandler {
    target: "look"
    function set(name: string): string {
      Look.set(name);
      return Look.key;
    }
  }
  // wakuc call frames test, and half a minute later: wakuc call frames result
  FrameTest {
    id: frames
    start: startMenu.item as Flyout
  }
  IpcHandler {
    target: "frames"
    function test(): void {
      frames.run();
    }
    function result(): string {
      return frames.result;
    }
  }
  // wakuc call wallpaper pick
  IpcHandler {
    target: "wallpaper"
    function pick(): void {
      Walls.show(null);
    }
  }
  // A screen went away: so does what was open on it.
  Connections {
    target: ScreenList
    function onScreensChanged(): void {
      if (Panels.screen && !Array.from(ScreenList.screens).includes(Panels.screen)) {
        Panels.closeAll();
        Panels.screen = ScreenList.primary;
      }
    }
  }
  Connections {
    target: Helper
    function onStartPressed(): void {
      Session.showing = null;
      Panels.flip("start", ScreenList.primary);
    }
  }
  Connections {
    target: Panels
    function onMenuRequested(screen: var, x: real, model: var): void {
      menu.openAbove(screen, x, model);
    }
  }
}
