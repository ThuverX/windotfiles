pragma Singleton
import QtQuick

QtObject {
  id: r
  signal toastAdded(var toast)
  property QtObject notifications: QtObject {
    property var values: []
  }
  function add(app, aumid) {
    const toast = { id: 1000 + notifications.values.length, appName: app, aumid: aumid };
    toastAdded(toast);
    notifications.values = [toast].concat(notifications.values);
  }
}
