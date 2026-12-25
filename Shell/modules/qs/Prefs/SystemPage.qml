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
    text: "Load"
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
    text: "Turn red above"
    sub: "The meters here and in Start"
    key: "warnAt"
    model: [{ text: "70%", value: 0.7 }, { text: "80%", value: 0.8 }, { text: "90%", value: 0.9 }]
  }
  Option {
    text: "What is using it"
    NButton {
      text: "Task Manager"
      icon: "task-manager"
      onClicked: {
        Starter.open("taskmgr.exe");
        Panels.closeAll();
      }
    }
  }
  Heading {
    text: "The shell"
  }
  Option {
    text: "Start with Windows"
    sub: "And start again by itself after a crash"
    NToggle {
      checked: Helper.autostart
      onToggled: on => Helper.setAutostart(on)
    }
  }
  Option {
    text: "waku"
    sub: Version.text
  }
  Heading {
    text: "Only for this device"
  }
  Option {
    text: Settings.deviceName
    sub: "What is off is the same on all devices that share your dotfiles. Folders and pictures are always apart"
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
    text: "These settings"
  }
  Option {
    text: "Take the last change back"
    sub: Settings.last === null ? "Nothing changed yet" : root.said(Settings.last)
    NButton {
      enabled: Settings.last !== null
      text: "Undo"
      icon: "back"
      onClicked: Settings.undo()
    }
  }
  Option {
    text: "Where they are kept"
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
    text: "Start over"
    sub: "Everything in this panel back to how it came. Your pins and the look stay"
    NButton {
      accent: root.sure
      text: root.sure ? "Click again to reset" : "Reset"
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
}
