pragma Singleton
import QtQuick 6.10
import qs.Commons
import "WebWords.js" as WebWords

// Searching the web from Start, and what the search engine suggests while you type. Only with "The web" and
// "Suggestions" on in the settings, and only once you stop typing for a moment, are your words sent.
QtObject {
  id: root
  readonly property var engines: WebWords.engines
  readonly property var engine: engines.find(e => e.value === Settings.web) ?? engines[0]
  readonly property string language: /^[a-z]{2}(?=_)/.exec(Qt.locale().name)?.[0] ?? "en"
  property var found: ({ words: "", list: [] })       // the last answer

  function rows(text: string, room: int): var {
    return Settings.findWeb && text.trim() !== "" ? WebWords.rows(text, engine, language, found, room) : [];
  }
  // The other places to look for the same words, for beside a result
  function elsewhere(entry: var): var {
    return WebWords.sites.filter(site => site.more).map(site => ({ text: WebWords.name(site, engine), icon: site.icon, url: WebWords.url(site, entry.web, engine, language) })).filter(site => site.text !== entry.place);
  }

  // ---- asking for suggestions
  property string _wanted: ""            // the words the next answer has to be for
  property var _asking: null             // the request that is on its way
  property var _known: ({})              // earlier answers, by the address they came from
  function suggest(text: string): void {
    const words = WebWords.split(text).words;
    _wait.stop();
    _wanted = Settings.findWeb && Settings.webSuggest && WebWords.mayAsk(words) ? words : "";
    if (_wanted === "")
      found = { words: "", list: [] };
    else if (_known[_address()])
      found = { words: _wanted, list: _known[_address()] };
    else
      _wait.restart();
  }
  // Start closed: what was not sent yet stays here.
  function stop(): void {
    _wait.stop();
  }
  function _address(): string {
    return engine.suggest.replace("{language}", language) + encodeURIComponent(_wanted);
  }
  property Timer _wait: Timer {
    interval: 140
    onTriggered: root._ask()
  }
  function _ask(): void {
    const words = _wanted, address = _address();
    if (_asking)
      _asking.abort();
    const request = new XMLHttpRequest();
    _asking = request;
    request.onreadystatechange = () => {
      if (request.readyState !== XMLHttpRequest.DONE || request !== root._asking)
        return;
      root._asking = null;
      // Without internet there are simply no suggestions.
      if (request.status !== 200)
        return;
      const list = WebWords.read(request.responseText);
      if (Object.keys(root._known).length > 200)
        root._known = {};
      root._known[address] = list;
      if (words === root._wanted)
        root.found = { words: words, list: list };
    };
    request.open("GET", address);
    request.send();
  }
}
