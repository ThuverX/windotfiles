pragma Singleton
import QtQuick 6.10
import qs.Commons
import "Answers.js" as Answers
import "Finder.js" as Finder

// Answers in the search field: sums, units and time. All worked out here, nothing is asked of the internet.
QtObject {
  // The answer as a search result, or null
  function to(text: string): var {
    if (!Settings.findAnswers)
      return null;
    const total = Finder.sum(text);
    const found = total !== null ? { name: total, copy: total } : Answers.time(text, Date.now(), -new Date().getTimezoneOffset(), Format.twelveHours) ?? Answers.units(text);
    return found ? { id: "answer", name: found.name, kind: "Copy", glyph: "document", copy: found.copy } : null;
  }
}
