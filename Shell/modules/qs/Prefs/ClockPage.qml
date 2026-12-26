import QtQuick 6.10
import qs.Commons

Page {
  Heading {
    text: "Clock"
  }
  Choice {
    text: "Time format"
    key: "hours"
    model: [{ text: "Windows default", value: "windows" }, { text: "24-hour", value: "24" }, { text: "12-hour", value: "12" }]
  }
  Switch {
    text: "Show seconds"
    key: "seconds"
  }
  Switch {
    text: "Animate the clock"
    sub: !Style.expressive ? "Requires the Expressive animation level" : Settings.seconds ? "Not available while seconds are shown" : "Animates the digits when the time changes"
    enabled: Style.expressive && !Settings.seconds
    key: "clockRolls"
  }
  Heading {
    text: "Calendar"
  }
  Choice {
    text: "First day of the week"
    key: "weekStart"
    model: [{ text: "Windows default", value: -1 }, { text: "Monday", value: 1 }, { text: "Sunday", value: 0 }]
  }
  Switch {
    text: "Show week numbers"
    key: "weekNumbers"
  }
}
