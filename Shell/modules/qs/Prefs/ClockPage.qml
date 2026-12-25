import QtQuick 6.10
import qs.Commons

Page {
  Heading {
    text: "Clock"
  }
  Choice {
    text: "Hours"
    key: "hours"
    model: [{ text: "As Windows", value: "windows" }, { text: "24", value: "24" }, { text: "12", value: "12" }]
  }
  Switch {
    text: "Seconds"
    key: "seconds"
  }
  Switch {
    text: "Animate the clock"
    sub: !Style.expressive ? "Only with expressive animations, under Look" : Settings.seconds ? "Not while it shows seconds" : "It rolls to the next minute"
    enabled: Style.expressive && !Settings.seconds
    key: "clockRolls"
  }
  Heading {
    text: "Calendar"
  }
  Choice {
    text: "The week starts on"
    key: "weekStart"
    model: [{ text: "As Windows", value: -1 }, { text: "Monday", value: 1 }, { text: "Sunday", value: 0 }]
  }
  Switch {
    text: "Week numbers"
    key: "weekNumbers"
  }
}
