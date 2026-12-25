.pragma library
// Reads the card that Phone Link draws beside Microsoft's Start. It is an Adaptive Card
// (adaptivecards.io) and nowhere documented, so nothing here counts on where something is in it: it looks
// for texts, pictures and links, and works out what they are.

// What a link leads to, by words in its address or else its title. A notification opens on the phone's
// screen too, but that is not the way to the screen itself.
const ways = [
  { key: "messages", icon: "message", words: /messag|sms|chat|conversation/i },
  { key: "calls", icon: "phone", words: /call|dial/i },
  { key: "photos", icon: "picture", words: /photo|gallery|image/i },
  { key: "screen", icon: "cellphone", words: /screen|mirror|remoting(?!.*notificationid)/i },
  { key: "send", icon: "send", words: /send|share|transfer/i }
];
const allowed = /^(ms-phone|ms-yourphone|ms-settings|https):/i;

// Words for a phone that is out of reach
const away = /disconnect|not connected|offline|niet verbonden|verbroken/i;

// { name, connected, battery, wallpaper, links: { messages: url, photos: url … }, recent: [{ title, body, picture, url }] }
// The card is in the language of Windows, so a phone counts as connected when its battery is known.
// `folder` is the LocalState folder of Phone Link, where pictures on the card can be.
function read(text, folder) {
  const card = JSON.parse(text);
  const out = { name: "", connected: false, battery: -1, wallpaper: "", links: {}, recent: [] };

  // "Pixel 9 - Connected to your PC"
  const said = String(card.speak ?? "");
  const cut = said.lastIndexOf(" - ");
  out.name = (cut > 0 ? said.slice(0, cut) : said).trim();
  const state = cut > 0 ? said.slice(cut + 3).trim() : "";

  const blocks = [];
  walk(card, blocks, null, folder, false);
  const charge = everything(card).map(t => t.match(/(\d{1,3})\s?%/)).find(m => m && Number(m[1]) <= 100);
  if (charge)
    out.battery = Number(charge[1]);
  out.connected = out.battery >= 0 && !away.test(state);
  out.wallpaper = wallpaper(blocks) || (backgrounds(card).map(url => place(url, folder)).find(url => url !== "") ?? "");

  // Some ways in are in a menu that is folded away, so those count too, after what you can see.
  for (const block of blocks.filter(b => !b.hidden).concat(blocks.filter(b => b.hidden))) {
    const texts = block.texts.filter(t => t !== out.name && t !== state && !/^\d{1,3}\s?%$/.test(t));
    const way = ways.find(w => w.words.test(block.url)) ?? ways.find(w => w.words.test(block.title));
    const picture = block.pictures[0] ?? "";
    // A name and nothing else is a button. More than that, or a photo, is something that happened.
    const photo = texts.length === 0 && way?.key === "photos" && picture !== "" && out.links.photos !== undefined;
    if (texts.length <= 1 && !photo) {
      if (way && out.links[way.key] === undefined)
        out.links[way.key] = block.url;
    } else if (!block.hidden) {
      out.recent.push({ title: texts[0] ?? "", body: texts.slice(1).join("  \u00b7  "), picture: picture, url: block.url, icon: way?.icon ?? "bell" });
    }
  }
  return out;
}

// Every text a person could see or hear, for the battery
function everything(node) {
  if (typeof node !== "object" || node === null)
    return [];
  const own = Array.isArray(node) ? [] : ["text", "altText", "tooltip", "title"].map(k => node[k]).filter(t => typeof t === "string");
  return own.concat(...Object.values(node).map(everything));
}

// The small phone on the card is two pictures: the wallpaper as a JPEG, and the frame of a phone over it. A
// click on it opens the screen of the phone.
function wallpaper(blocks) {
  const screen = ways.find(way => way.key === "screen").words;
  const pictures = [].concat(...blocks.filter(b => !b.hidden && b.texts.length === 0 && screen.test(b.url)).map(b => b.pictures));
  return pictures.find(url => /^data:image\/[\w+.-]+;base64,\/9j\//.test(url)) ?? "";
}

// The pictures the card is drawn on, the whole card first
function backgrounds(node) {
  if (typeof node !== "object" || node === null)
    return [];
  const own = Array.isArray(node) ? undefined : node.backgroundImage?.url ?? node.backgroundImage;
  return (typeof own === "string" ? [own] : []).concat(...Object.values(node).map(backgrounds));
}

// Collects the parts that lead somewhere, with the texts and pictures in them.
function walk(node, blocks, inside, folder, hidden) {
  if (typeof node !== "object" || node === null)
    return;
  if (Array.isArray(node)) {
    node.forEach(child => walk(child, blocks, inside, folder, hidden));
    return;
  }
  hidden = hidden || node.isVisible === false || node.type === "Action.ShowCard";
  let block = inside;
  const link = /^Action\./.test(node.type) ? node : node.selectAction;
  if (link && allowed.test(link.url)) {
    block = { url: link.url, title: String(link.title ?? ""), texts: [], pictures: [], hidden: hidden };
    blocks.push(block);
  }
  if (block && node.type === "TextBlock" && String(node.text ?? "").trim() !== "")
    block.texts.push(node.text.trim());
  if (block && node.type === "Image") {
    const picture = place(String(node.url ?? ""), folder);
    if (picture !== "" && (picture.startsWith("data:") || !/icon|glyph|logo/i.test(node.url)))
      block.pictures.push(picture);
  }
  for (const key of ["body", "items", "columns", "images", "actions", "card"])
    walk(node[key], blocks, block, folder, hidden);
}

// The address of a picture as Qt wants it; "" for one only Phone Link itself can open
function place(url, folder) {
  if (/^(data:image|file:)/i.test(url))
    return url.replace(/\\/g, "/");
  if (/^[a-z]:[\\/]/i.test(url))
    return "file:///" + url.replace(/\\/g, "/").replace(/#/g, "%23");
  if (/^[\w .\/\\-]+\.(png|jpe?g|webp|bmp)$/i.test(url))
    return "file:///" + (folder + "/StartMenu/" + url).replace(/\\/g, "/");
  const local = url.match(/^ms-appdata:\/\/[^/]*\/local\/([^?]+)/i);
  return local ? "file:///" + (folder + "/" + local[1]).replace(/\\/g, "/") : "";
}
