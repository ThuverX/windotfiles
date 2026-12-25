pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons
import "PhoneCard.js" as PhoneCard

// The phone you linked with Phone Link, for the panel beside Start. Phone Link writes down what
// Microsoft's Start shows of it, wallpaper included, and that file is read here. Nothing else of Phone Link is.
QtObject {
  id: root
  readonly property bool wanted: Settings.phone
  readonly property string folder: Quickshell.env("LOCALAPPDATA") + "\\Packages\\Microsoft.YourPhone_8wekyb3d8bbwe\\LocalState"
  property var card: null
  readonly property bool connected: wanted && card !== null && card.connected

  readonly property string name: card?.name || "Your phone"
  // Your own choice, or else that of the phone
  readonly property string wallpaper: [address(Settings.phonePicture), card?.wallpaper ?? ""].find(w => w !== "" && !broken.includes(w)) ?? ""
  function address(path: string): string {
    return path === "" ? "" : "file:///" + path.replace(/\\/g, "/").replace(/%/g, "%25").replace(/#/g, "%23");
  }
  function choosePicture(): void {
    chooser.ask();
  }
  property FolderDialog chooser: FolderDialog {
    picture: true
    onChosen: path => {
      Settings.set("phonePicture", path);
      // The dialog took the focus, so the panel closed
      Panels.page = "start";
      Panels.swap("settings");
    }
  }
  property var broken: []
  function cannotShow(picture: string): void {
    console.warn("win11: this wallpaper of the phone cannot be shown:", picture.slice(0, 200));
    broken = broken.concat([picture]);
  }
  readonly property int battery: card?.battery ?? -1
  // The three buttons, and what a click on the phone does. An address the card does not have opens Phone Link.
  readonly property var links: [
    { key: "messages", icon: "message", text: "Messages" },
    { key: "photos", icon: "picture", text: "Photos" },
    { key: "send", icon: "send", text: "Send files" }
  ].map(link => Object.assign({ url: card?.links[link.key] ?? "ms-phone:" }, link))
  readonly property string screen: card?.links.screen ?? "ms-phone:remoting"
  readonly property var recent: card?.recent ?? []

  function open(url: string): void {
    Starter.open(url);
  }

  // ---- the card
  property FileView _file: FileView {
    path: root.wanted ? root.folder + "\\StartMenu\\StartMenuCompanion.json" : ""
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoadFailed: root.card = null
    onLoaded: {
      // Halfway through being written it makes no sense; what was there stays until the next change.
      try {
        root.card = PhoneCard.read(text(), root.folder);
      } catch (e) {
        console.info("win11: the card of Phone Link could not be read this time:", e);
      }
    }
  }
}
