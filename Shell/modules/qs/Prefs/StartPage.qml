pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  Component.onCompleted: Folders.refresh()
  Heading {
    text: "Start menu"
  }
  Switch {
    text: "Open with the Windows key"
    sub: "Replaces the Windows Start menu. Win+1 to Win+9 open apps on this taskbar"
    key: "winKey"
  }
  Switch {
    text: "Show recent files"
    sub: "Shown in the Start menu and in search"
    key: "recommended"
  }
  Switch {
    text: "Phone panel"
    sub: Phone.connected ? "Connected to " + Phone.name : "Requires Phone Link, with \"Show mobile device in Start\" turned on in Windows"
    key: "phone"
  }
  Option {
    enabled: Settings.phone
    text: "Phone panel background"
    sub: Settings.phonePicture !== "" ? Settings.phonePicture.replace(/^.*[\\/]/, "") : "Uses the phone's wallpaper"
    Row {
      spacing: 10
      NButton {
        visible: Settings.phonePicture !== ""
        text: "Use phone wallpaper"
        onClicked: Settings.set("phonePicture", "")
      }
      NButton {
        text: "Choose picture"
        icon: "picture"
        onClicked: Phone.choosePicture()
      }
    }
  }
  Choice {
    text: "Size"
    sub: Look.windows ? "Sets how many pinned apps fit in a row" : "Only available with the Windows style"
    enabled: Look.windows
    key: "large"
    model: [{ text: "Small", value: false }, { text: "Large", value: true }]
  }
  Heading {
    text: "Folders"
  }
  Repeater {
    model: Folders.all.length
    Option {
      id: row
      required property int index
      readonly property var folder: Folders.all[index]
      text: folder.text
      sub: folder.gone ? "Not found: " + folder.path : folder.path
      Row {
        spacing: 10
        NButton {
          visible: row.folder.own
          text: "Reset"
          onClicked: Folders.put(row.folder.text, "")
        }
        NButton {
          accent: row.folder.gone
          text: "Change"
          icon: "folder-open"
          onClicked: Folders.choose(row.folder.text)
        }
        NToggle {
          anchors.verticalCenter: parent.verticalCenter
          checked: !Settings.folderHidden.includes(row.folder.text)
          onToggled: on => Settings.hide("folderHidden", row.folder.text, !on)
        }
      }
    }
  }
  Heading {
    text: "Search"
  }
  Switch {
    text: "Include Windows settings"
    sub: "For example Bluetooth or Display"
    key: "findSettings"
  }
  Switch {
    text: "Include folders"
    key: "findFolders"
  }
  Switch {
    text: "Include files"
    sub: "Searches file names in locations indexed by Windows"
    key: "findFiles"
  }
  Option {
    enabled: Settings.findFiles
    text: "Indexed locations"
    sub: "Additional drives may need to be added"
    NButton {
      text: "Open in Windows"
      onClicked: {
        Controls.settings("cortana-windowssearch");
        Panels.closeAll();
      }
    }
  }
  Switch {
    text: "Calculations and conversions"
    sub: "For example 12*8, 5 mi, 72 F or time in Tokyo"
    key: "findAnswers"
  }
  Switch {
    text: "Include web results"
    sub: "Shown below all other results. Press Ctrl+Enter to search the web directly"
    key: "findWeb"
  }
  Choice {
    text: "Search engine"
    enabled: Settings.findWeb
    key: "web"
    model: Web.engines
  }
  Switch {
    text: "Search suggestions"
    sub: "Sends what you type in the Start menu to " + Web.engine.text
    enabled: Settings.findWeb
    key: "webSuggest"
  }
  Option {
    text: "Website shortcuts"
    sub: "Start with yt, maps, w, img, gh, r or steam. For example: yt lofi"
  }
}
