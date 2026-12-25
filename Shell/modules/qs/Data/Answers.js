.pragma library
// Answers to small questions in the search field: units and time. Sums are in Finder.js.

// ---- units: by kind, how many of the first one goes into each
const kinds = [
  { m: 1, mm: 0.001, cm: 0.01, km: 1000, "in": 0.0254, ft: 0.3048, yd: 0.9144, mi: 1609.344, nmi: 1852 },
  { kg: 1, mg: 0.000001, g: 0.001, t: 1000, oz: 0.028349523125, lb: 0.45359237, st: 6.35029318 },
  { l: 1, ml: 0.001, cl: 0.01, dl: 0.1, tsp: 0.00492892159375, tbsp: 0.01478676478125, floz: 0.0295735295625, cup: 0.2365882365, pt: 0.473176473, qt: 0.946352946, gal: 3.785411784 },
  { "m/s": 1, "km/h": 1 / 3.6, mph: 0.44704, kn: 1852 / 3600 },
  { MB: 1, kB: 0.001, GB: 1000, TB: 1000000, MiB: 1.048576, KiB: 0.001024, GiB: 1073.741824, TiB: 1099511.627776, Mbit: 0.125, Gbit: 125 },
  { s: 1, ms: 0.001, min: 60, h: 3600, days: 86400, weeks: 604800, years: 31557600 },
  { "m\u00b2": 1, "cm\u00b2": 0.0001, "km\u00b2": 1000000, ha: 10000, "ft\u00b2": 0.09290304, acre: 4046.8564224 },
  { kJ: 1, kcal: 4.184, kWh: 3600 },
  { kW: 1, W: 0.001, hp: 0.745699872, pk: 0.73549875 },
  { bar: 1, psi: 0.0689475729, kPa: 0.01 }
];
const spelled = {
  inch: "in", inches: "in", "\"": "in", foot: "ft", feet: "ft", "'": "ft", yard: "yd", yards: "yd", mile: "mi", miles: "mi", mijl: "mi", mijlen: "mi", meter: "m", meters: "m", kilometer: "km", kilometers: "km",
  gram: "g", grams: "g", kilo: "kg", kilos: "kg", ounce: "oz", ounces: "oz", lbs: "lb", pound: "lb", pounds: "lb", ton: "t", stone: "st",
  liter: "l", liters: "l", litre: "l", litres: "l", gallon: "gal", gallons: "gal", cups: "cup", pint: "pt", pints: "pt", "fl oz": "floz",
  kmh: "km/h", kph: "km/h", "km/u": "km/h", kmu: "km/h", knots: "kn", knot: "kn",
  sec: "s", seconds: "s", second: "s", minutes: "min", minute: "min", mins: "min", hour: "h", hours: "h", hr: "h", uur: "h", day: "days", dagen: "days", dag: "days", week: "weeks", year: "years",
  m2: "m\u00b2", cm2: "cm\u00b2", km2: "km\u00b2", ft2: "ft\u00b2", sqft: "ft\u00b2", sqm: "m\u00b2", hectare: "ha", acres: "acre", cal: "kcal",
  "\u00b0c": "C", c: "C", celsius: "C", "\u00b0f": "F", f: "F", fahrenheit: "F", k: "K", kelvin: "K"
};
// What to turn it into when you do not say so. Only units nobody types by accident.
const usual = { "in": "cm", ft: "m", yd: "m", mi: "km", lb: "kg", oz: "g", st: "kg", gal: "l", floz: "ml", mph: "km/h", F: "C", kn: "km/h", hp: "kW", psi: "bar", acre: "ha" };

function unit(word) {
  const small = word.toLowerCase();
  if (spelled[small])
    return spelled[small];
  for (const kind of kinds)
    for (const name in kind)
      if (name === word || name.toLowerCase() === small)
        return name;
  return "";
}
function number(text) {
  // The last comma or point is the decimal one, as in sums
  const at = Math.max(text.lastIndexOf(","), text.lastIndexOf("."));
  const digits = part => part.replace(/[.,]/g, "");
  const value = at < 0 ? text : digits(text.slice(0, at)) + "." + digits(text.slice(at + 1));
  return value === "" || isNaN(value) ? NaN : Number(value);
}
function tidy(value) {
  const rounded = Number(value.toPrecision(6));
  return Math.abs(rounded) >= 1e15 || (rounded !== 0 && Math.abs(rounded) < 1e-6) ? rounded.toExponential(3) : String(rounded);
}
function convert(value, from, to) {
  if ("CFK".includes(from) && "CFK".includes(to)) {
    const celsius = from === "C" ? value : from === "F" ? (value - 32) / 1.8 : value - 273.15;
    return to === "C" ? celsius : to === "F" ? celsius * 1.8 + 32 : celsius + 273.15;
  }
  const kind = kinds.find(k => from in k && to in k);
  return kind ? value * kind[from] / kind[to] : NaN;
}
// "5 mi", "10 in to cm", "72 F in C"
function units(text) {
  const parts = /^(-?[\d.,]+)\s*([a-z\u00b0"'\u00b2\/]+2?)(?:\s+(?:in|to|as|naar)\s+|\s+|\s*=\s*)?([a-z\u00b0\u00b2\/]+2?)?$/i.exec(text);
  if (!parts)
    return null;
  const from = unit(parts[2]), to = parts[3] ? unit(parts[3]) : usual[from] ?? "";
  const value = from === "" || to === "" || from === to ? NaN : convert(number(parts[1]), from, to);
  if (!isFinite(value))
    return null;
  const said = tidy(value);
  return { name: said + ("CF".includes(to) ? " \u00b0" : " ") + to, copy: said };
}

// ---- time: minutes from UTC in winter, and when the clocks change
const places = [
  { names: ["utc", "gmt", "reykjavik", "iceland"], at: 0 },
  { names: ["london", "londen", "uk", "england", "dublin", "ireland", "lisbon", "lissabon", "portugal"], at: 0, rule: "eu" },
  { names: ["amsterdam", "netherlands", "brussels", "belgium", "paris", "parijs", "france", "berlin", "berlijn", "germany", "madrid", "spain", "rome", "italy", "vienna", "zurich", "switzerland", "prague", "warsaw", "poland", "budapest", "copenhagen", "denmark", "oslo", "norway", "stockholm", "sweden"], at: 60, rule: "eu" },
  { names: ["athens", "athene", "greece", "helsinki", "finland", "kyiv", "kiev", "ukraine", "bucharest", "romania"], at: 120, rule: "eu" },
  { names: ["johannesburg", "cape town", "south africa"], at: 120 },
  { names: ["istanbul", "turkey", "moscow", "moskou", "nairobi", "kenya"], at: 180 },
  { names: ["dubai", "abu dhabi"], at: 240 },
  { names: ["delhi", "new delhi", "mumbai", "bangalore", "india"], at: 330 },
  { names: ["bangkok", "thailand", "jakarta", "hanoi", "vietnam"], at: 420 },
  { names: ["singapore", "hong kong", "beijing", "peking", "shanghai", "china", "taipei", "taiwan", "manila", "philippines", "kuala lumpur", "perth"], at: 480 },
  { names: ["tokyo", "tokio", "osaka", "japan", "seoul", "korea", "south korea"], at: 540 },
  { names: ["adelaide"], at: 570, rule: "au" },
  { names: ["brisbane"], at: 600 },
  { names: ["sydney", "melbourne", "canberra"], at: 600, rule: "au" },
  { names: ["auckland", "wellington", "new zealand"], at: 720, rule: "nz" },
  { names: ["sao paulo", "rio", "rio de janeiro", "brazil", "buenos aires", "argentina"], at: -180 },
  { names: ["bogota", "colombia", "lima", "peru"], at: -300 },
  { names: ["new york", "nyc", "boston", "washington", "miami", "atlanta", "toronto", "montreal"], at: -300, rule: "us" },
  { names: ["mexico city"], at: -360 },
  { names: ["chicago", "dallas", "houston", "austin", "texas"], at: -360, rule: "us" },
  { names: ["denver"], at: -420, rule: "us" },
  { names: ["phoenix", "arizona"], at: -420 },
  { names: ["los angeles", "la", "san francisco", "seattle", "las vegas", "vancouver", "california"], at: -480, rule: "us" },
  { names: ["anchorage", "alaska"], at: -540, rule: "us" },
  { names: ["honolulu", "hawaii"], at: -600 }
];
// The day of a month a Sunday falls on: the first (1), the second (2) or the last (0)
function sunday(year, month, which) {
  if (which === 0) {
    const last = new Date(Date.UTC(year, month + 1, 0));
    return last.getUTCDate() - last.getUTCDay();
  }
  return 1 + (7 - new Date(Date.UTC(year, month, 1)).getUTCDay()) % 7 + 7 * (which - 1);
}
function offset(place, now) {
  const year = new Date(now + place.at * 60000).getUTCFullYear();
  // A moment that is written in the winter time of that place
  const when = (month, which, minutes) => Date.UTC(year, month, sunday(year, month, which), 0, minutes) - place.at * 60000;
  let summer = false;
  if (place.rule === "eu")
    summer = now >= when(2, 0, 60 + place.at) && now < when(9, 0, 60 + place.at);
  else if (place.rule === "us")
    summer = now >= when(2, 2, 120) && now < when(10, 1, 60);
  else if (place.rule === "au")
    summer = now < when(3, 1, 120) || now >= when(9, 1, 120);
  else if (place.rule === "nz")
    summer = now < when(3, 1, 120) || now >= when(8, 0, 120);
  return place.at + (summer ? 60 : 0);
}
function clock(minutes, twelve) {
  const m = ((minutes % 1440) + 1440) % 1440, h = Math.floor(m / 60), rest = String(m % 60).padStart(2, "0");
  return twelve ? (h % 12 || 12) + ":" + rest + (h < 12 ? " AM" : " PM") : String(h).padStart(2, "0") + ":" + rest;
}
// "time in Tokyo", "Tokyo time", "15:00 New York" (what that is here). `here` is minutes from UTC.
function time(text, now, here, twelve) {
  const find = name => places.find(place => place.names.includes(name.trim().toLowerCase()));
  const asked = /^(?:what )?(?:time|tijd|clock)(?: is it)? in (.+)$/i.exec(text) ?? /^(.+) time$/i.exec(text);
  if (asked) {
    const place = find(asked[1]);
    if (!place)
      return null;
    const there = new Date(now + offset(place, now) * 60000), mine = new Date(now + here * 60000);
    const days = Math.round((Date.UTC(there.getUTCFullYear(), there.getUTCMonth(), there.getUTCDate()) - Date.UTC(mine.getUTCFullYear(), mine.getUTCMonth(), mine.getUTCDate())) / 86400000);
    const said = clock(there.getUTCHours() * 60 + there.getUTCMinutes(), twelve);
    return { name: said + (days > 0 ? " tomorrow" : days < 0 ? " yesterday" : "") + " in " + asked[1].trim(), copy: said };
  }
  const given = /^(\d{1,2})(?::(\d\d))?\s*(am|pm)?\s+(?:in\s+)?([a-z][a-z ]+)$/i.exec(text);
  const place = given && (given[2] || given[3]) ? find(given[4]) : null;
  if (!place || Number(given[1]) > 23 || Number(given[2] ?? 0) > 59)
    return null;
  const hour = given[3] ? Number(given[1]) % 12 + (/pm/i.test(given[3]) ? 12 : 0) : Number(given[1]);
  const minutes = hour * 60 + Number(given[2] ?? 0) - offset(place, now) + here;
  const said = clock(minutes, twelve);
  return { name: clock(hour * 60 + Number(given[2] ?? 0), twelve) + " in " + given[4].trim() + " is " + said + (minutes >= 1440 ? " tomorrow" : minutes < 0 ? " yesterday" : "") + " here", copy: said };
}
