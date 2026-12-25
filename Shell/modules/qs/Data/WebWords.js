.pragma library
// What to make of words that are meant for the web. Data/Web.qml does the asking.

// Search engines, with where each has its pictures and its maps. They give suggestions as ["words", ["suggestion", …]].
const engines = [
  { text: "Google", value: "https://www.google.com/search?q=", suggest: "https://suggestqueries.google.com/complete/search?client=firefox&ie=utf-8&oe=utf-8&hl={language}&q=",
    images: "https://www.google.com/search?udm=2&q=", maps: "https://www.google.com/maps/search/?api=1&query=" },
  { text: "Bing", value: "https://www.bing.com/search?q=", suggest: "https://www.bing.com/osjson.aspx?query=",
    images: "https://www.bing.com/images/search?q=", maps: "https://www.bing.com/maps?q=" },
  { text: "DuckDuckGo", value: "https://duckduckgo.com/?q=", suggest: "https://duckduckgo.com/ac/?type=list&q=",
    images: "https://duckduckgo.com/?iax=images&ia=images&q=", maps: "https://duckduckgo.com/?iaxm=maps&q=" }
];

// Places with a search of their own: "yt lofi" goes straight there. `more` are also offered beside any search.
// The ones with a `part` are of the search engine you chose.
const sites = [
  { words: ["yt", "youtube"], text: "YouTube", value: "https://www.youtube.com/results?search_query=", icon: "video", more: true },
  { words: ["maps"], text: "Maps", part: "maps", icon: "globe", more: true },
  { words: ["w", "wiki"], text: "Wikipedia", value: "https://{language}.wikipedia.org/w/index.php?search=", icon: "document", more: true },
  { words: ["img"], text: "Images", part: "images", icon: "picture" },
  { words: ["gh", "github"], text: "GitHub", value: "https://github.com/search?type=repositories&q=", icon: "globe" },
  { words: ["r", "reddit"], text: "Reddit", value: "https://www.reddit.com/search/?q=", icon: "message" },
  { words: ["steam"], text: "Steam", value: "https://store.steampowered.com/search/?term=", icon: "games" }
];

// Endings of addresses people type. Without a list "notes.txt" would be a website too.
const endings = /\.(com|net|org|io|dev|app|gg|tv|me|co|ai|info|edu|gov|xyz|eu|nl|be|de|fr|uk|es|it|pl|se|no|dk|fi|at|ch|ie|us|ca|au|nz|jp|kr|in|br)$/i;

// The address in what was typed, or ""
function address(text) {
  const parts = /^(https?:\/\/)?([a-z0-9][a-z0-9.-]*)(:\d{1,5})?([\/?#]\S*)?$/i.exec(text.trim());
  if (!parts)
    return "";
  const local = parts[2].toLowerCase() === "localhost";
  if (!parts[1] && !local && !endings.test(parts[2]))
    return "";
  return parts[1] ? text.trim() : (local ? "http://" : "https://") + text.trim();
}

// The site that was named first and the words for it: { site, words }, with `site` null when there is none
function split(text) {
  const parts = /^(\S+)\s+(\S.*)$/.exec(text.trim());
  const site = parts ? sites.find(s => s.words.includes(parts[1].toLowerCase())) : undefined;
  return site ? { site: site, words: parts[2] } : { site: null, words: text.trim() };
}

// "YouTube", or "Bing Maps"
function name(place, engine) {
  return place.part ? engine.text + " " + place.text : place.text;
}
function url(place, words, engine, language) {
  return (place.part ? engine[place.part] : place.value).replace("{language}", language) + encodeURIComponent(words);
}

// Whether a search engine may see this: not what looks like a path, an address, a sum or a pasted text.
function mayAsk(words) {
  return words.length > 1 && words.length <= 80 && !/^([a-z]:)?[\\\/]|^[a-z]:$|:\/\/|@/i.test(words) && !/^[-+*\/^%().,=\dx\s]+$/i.test(words) && address(words) === "";
}

// The suggestions in an answer, in order. Anything unexpected is no suggestions.
function read(answer) {
  try {
    const list = JSON.parse(answer)[1];
    return Array.isArray(list) ? list.filter(s => typeof s === "string" && s.trim() !== "") : [];
  } catch (e) {
    return [];
  }
}

// What there is to show for `text`, at most `room` rows: an address, the site that was named, the search itself,
// then suggestions. `found` is the last answer: { words, list }.
function rows(text, engine, language, found, room) {
  const asked = split(text);
  const row = (id, title, glyph, place, words) => ({ id: id, name: title, kind: "Web", glyph: glyph, web: words, url: url(place, words, engine, language), place: name(place, engine) });
  const out = [];
  const to = address(text);
  if (to !== "")
    out.push({ id: "web address", name: to.replace(/^https?:\/\//, ""), kind: "Web", glyph: "globe", web: text.trim(), url: to, place: "" });
  if (asked.site)
    out.push(row("web site", name(asked.site, engine) + ": " + asked.words, asked.site.icon, asked.site, asked.words));
  out.push(row("web", "Search " + engine.text + " for \u201c" + text.trim() + "\u201d", "globe", engine, text.trim()));
  // While the next answer is on its way, the ones that still fit stay.
  const typed = asked.words.toLowerCase();
  const fits = found.list.filter(s => s.toLowerCase() !== typed && (found.words === asked.words || s.toLowerCase().startsWith(typed)));
  for (const words of Array.from(new Set(fits)))
    out.push(Object.assign(row("web " + words, words, "search", asked.site ?? engine, words), { suggested: true }));
  return out.slice(0, room);
}
