pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  id: root
  Component.onCompleted: S.ControlCenter.refresh()
  function windows(page: string): void {
    Controls.settings(page);
    Panels.closeAll();
  }
  Heading {
    visible: Power.available
    text: "Battery"
  }
  Option {
    visible: Power.available
    text: Power.text
    sub: Power.battery.healthSupported ? "Battery health: " + Math.round(Power.battery.healthPercentage) + "%" : ""
    NIcon {
      icon: Power.icon
      pointSize: 18
      color: Power.low ? Color.attention : Color.text
    }
  }
  Switch {
    visible: Power.available
    text: "Show percentage on the taskbar"
    key: "batteryNumber"
  }
  Switch {
    visible: Power.available
    text: "Low battery notifications"
    sub: "Shown at 20%, 10% and 5%"
    key: "batteryWarns"
  }
  Switch {
    visible: Power.available
    text: "Reduce animations on battery power"
    sub: "Uses the Normal animation level and turns off animated icons"
    key: "batterySaves"
  }
  Heading {
    text: "Power"
  }
  Option {
    text: "Keep awake"
    sub: "Prevents sleep and keeps the display on until you turn this off or restart the shell"
    NToggle {
      checked: Controls.awake
      onToggled: on => Controls.awake = on
    }
  }
  Option {
    visible: S.ControlCenter.powerModeAvailable
    text: "Power mode"
    NSegments {
      readonly property var modes: Array.from(S.ControlCenter.powerModes)
      model: modes.map(m => ({ text: m.name, value: m.id }))
      value: modes.find(m => m.active)?.id ?? null
      onPicked: value => S.ControlCenter.setPowerMode(value)
    }
  }
  Option {
    visible: plans.count > 1
    text: "Power plan"
    sub: S.ControlCenter.powerPlanName
  }
  Repeater {
    id: plans
    model: S.ControlCenter.powerPlans
    Line {
      required property var modelData
      visible: plans.count > 1
      icon: "power"
      text: modelData.name
      on: modelData.active
      sub: on ? "In use" : ""
      does: on ? "" : "Select"
      onClicked: if (!on)
        S.ControlCenter.setPowerPlan(modelData.id)
    }
  }
  Option {
    text: "Screen and sleep timeouts"
    NButton {
      text: "Open in Windows"
      onClicked: root.windows("powersleep")
    }
  }
  Heading {
    text: "Display"
  }
  Level {
    visible: S.ControlCenter.brightnessAvailable
    text: "Brightness"
    value: S.ControlCenter.brightness
    onMoved: value => S.ControlCenter.setBrightness(Math.round(value))
  }
  Level {
    visible: S.ControlCenter.contrastAvailable
    text: "Contrast"
    value: S.ControlCenter.contrast
    onMoved: value => S.ControlCenter.setContrast(Math.round(value))
  }
  Option {
    text: "Night light"
    NButton {
      text: "Open in Windows"
      onClicked: root.windows("nightlight")
    }
  }
  Option {
    text: "Resolution, scale and arrangement"
    NButton {
      text: "Open in Windows"
      onClicked: root.windows("display")
    }
  }
}
