pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  Component.onCompleted: Folders.refresh()
  Heading {
    text: "Start"
  }
  Switch {
    text: "Windows key"
    sub: "Opens this Start instead of Microsoft's, and Win+1 to Win+9 follow this taskbar"
    key: "winKey"
  }
  Switch {
    text: "Recent files"
    sub: "In Start and in search"
    key: "recommended"
  }
  Switch {
    text: "Your phone"
    sub: Phone.connected ? "Beside Start: " + Phone.name : "Beside Start while it is connected. Needs Phone Link, and \"Show mobile device in Start\" in Windows"
    key: "phone"
  }
  Option {
    enabled: Settings.phone
    text: "Behind your phone"
    sub: Settings.phonePicture !== "" ? Settings.phonePicture.replace(/^.*[\\/]/, "") : "The phone's own wallpaper"
    Row {
      spacing: 10
      NButton {
        visible: Settings.phonePicture !== ""
        text: "Its own"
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
    sub: Look.windows ? "How many pins fit in a row" : "Only in the Windows look"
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
          text: "As Windows"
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
    text: "Windows settings"
    sub: "Pages like Bluetooth and Display"
    key: "findSettings"
  }
  Switch {
    text: "Folders"
    key: "findFolders"
  }
  Switch {
    text: "Files"
    sub: "By name, everywhere Windows keeps an index"
    key: "findFiles"
  }
  Option {
    enabled: Settings.findFiles
    text: "Where Windows looks"
    sub: "Another drive is often not in the index until you add it"
    NButton {
      text: "Open in Windows"
      onClicked: {
        Controls.settings("cortana-windowssearch");
        Panels.closeAll();
      }
    }
  }
  Switch {
    text: "Answers"
    sub: "Sums, units and time, like 12*8, 5 mi, 72 F or time in Tokyo"
    key: "findAnswers"
  }
  Switch {
    text: "The web"
    sub: "Always below everything else. Ctrl+Enter goes straight there"
    key: "findWeb"
  }
  Choice {
    text: "Search the web with"
    enabled: Settings.findWeb
    key: "web"
    model: Web.engines
  }
  Switch {
    text: "Suggestions"
    sub: "What you type in Start is sent to " + Web.engine.text + " for these"
    enabled: Settings.findWeb
    key: "webSuggest"
  }
  Option {
    text: "Straight to a site"
    sub: "Begin with yt, maps, w, img, gh, r or steam, as in \u201cyt lofi\u201d"
  }
}
