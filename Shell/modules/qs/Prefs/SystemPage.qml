pragma ComponentBehavior: Bound
import QtQuick 6.10
import Quickshell
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  id: root
  readonly property string folder: Quickshell.shellPath("settings").replace(/\//g, "\\")
  property bool sure: false
  // "text scale, 5m ago"
  function said(step: var): string {
    const names = step.keys.map(change => change.key.replace(/([A-Z])/g, " $1").toLowerCase());
    return names.slice(0, 3).join(", ") + (names.length > 3 ? " and " + (names.length - 3) + " more" : "") + "  \u00b7  " + Recent.ago(step.at / 1000);
  }
  property double askedAt: 0
  Component.onCompleted: Helper.askAutostart()
  Heading {
    text: "General"
  }
  Option {
    text: "Start with Windows"
    sub: "Also restarts the shell automatically after a crash"
    NToggle {
      checked: Helper.autostart
      onToggled: on => Helper.setAutostart(on)
    }
  }
  Heading {
    text: "Performance"
  }
  S.Cpu {
    id: cpu
  }
  S.Memory {
    id: memory
  }
  NMeter {
    width: parent.width
    height: 48
    text: "Processor"
    value: cpu.percent / 100
  }
  NMeter {
    width: parent.width
    height: 48
    text: "Memory"
    value: memory.percent / 100
  }
  Choice {
    text: "High usage warning"
    sub: "Usage meters turn red above this level"
    key: "warnAt"
    model: [{ text: "70%", value: 0.7 }, { text: "80%", value: 0.8 }, { text: "90%", value: 0.9 }]
  }
  Option {
    text: "Usage by app"
    NButton {
      text: "Open Task Manager"
      icon: "task-manager"
      onClicked: {
        Starter.open("taskmgr.exe");
        Panels.closeAll();
      }
    }
  }
  Heading {
    text: "Device-specific settings"
  }
  Option {
    text: Settings.deviceName
    sub: "Turn on a category to keep it on this device only. All other settings are shared"
  }
  Repeater {
    model: Settings.groups
    Option {
      id: group
      required property var modelData
      text: modelData.text
      sub: modelData.sub
      NToggle {
        checked: Settings.own.includes(group.modelData.key)
        onToggled: on => Settings.setOwn(group.modelData.key, on)
      }
    }
  }
  Heading {
    text: "Undo and reset"
  }
  Option {
    text: "Undo last change"
    sub: Settings.last === null ? "No recent changes" : root.said(Settings.last)
    NButton {
      enabled: Settings.last !== null
      text: "Undo"
      icon: "back"
      onClicked: Settings.undo()
    }
  }
  Option {
    text: "Settings location"
    sub: root.folder
    NButton {
      text: "Open folder"
      icon: "folder-open"
      onClicked: {
        Starter.open(root.folder);
        Panels.closeAll();
      }
    }
  }
  Option {
    text: "Reset all settings"
    sub: "Restores the default settings. Pinned apps and appearance are kept"
    NButton {
      accent: root.sure
      text: root.sure ? "Confirm reset" : "Reset"
      onClicked: {
        // A double click is not an answer
        if (root.sure && Date.now() - root.askedAt < 600)
          return;
        if (root.sure)
          Settings.reset();
        root.sure = !root.sure;
        root.askedAt = Date.now();
      }
    }
  }
  Heading {
    text: "About"
  }
  NWordmark {
    height: 34
  }
  Item {
    width: 1
    height: 12
  }
  Option {
    text: "waku version"
    sub: Version.text
  }
}
