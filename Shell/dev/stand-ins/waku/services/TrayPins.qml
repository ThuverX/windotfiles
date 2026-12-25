import QtQuick
import waku

QtObject {
  id: r
  property var icons
  property var window
  component I: ListModel {}
  function row(i) {
    return {
      id: i,
      tooltip: ({
                  4: "Discord",
                  5: "Spotify",
                  6: "Steam",
                  11: "ShareX 17.0",
                  18: "WhatsApp - 2 new",
                  19: "Telegram",
                  25: "OBS Studio"
                })[i],
      iconUrl: Qt.resolvedUrl("../../../pictures/" + i + ".png"),
      hidden: false
    };
  }
  property ListModel pinned: I {}
  property ListModel unpinned: I {}
  Component.onCompleted: {
    [5].forEach(i => pinned.append(row(i)));
    [4, 6, 11, 18, 19, 25].forEach(i => unpinned.append(row(i)));
  }
  function isPinned(i) {
    return i === 5;
  }
  function setPinned(i, b) {
    Desk.log("PIN" + " " + i, b);
  }
}
