"""What the scripts beside the QML work out: sums, units, web addresses, the phone's card, and joining the settings and
pins of two devices. They know nothing of the shell, so this is quick.

    python dev/tests/test_words.py
"""
import json
import re
import unittest

from bench import PROJECT, conflict

from PySide6.QtCore import QCoreApplication
from PySide6.QtQml import QJSEngine


class Words(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.app = QCoreApplication.instance() or QCoreApplication([])

    def load(self, name: str):
        """A function that runs a line of JavaScript with this script loaded."""
        engine = QJSEngine()
        source = (PROJECT / "modules/qs/Data" / name).read_text(encoding="utf-8").replace(".pragma library", "")
        source = re.sub(r"^const ", "var ", source, flags=re.M)      # or the tests cannot see them
        result = engine.evaluate(source, name)
        self.assertFalse(result.isError(), f"{name}: {result.toString()}")
        return lambda code: json.loads(engine.evaluate(f"JSON.stringify({code}) ?? 'null'").toString())

    def same(self, what: str, got, wanted) -> None:
        with self.subTest(what):
            self.assertEqual(got, wanted)

    def test_sums_and_settings(self) -> None:
        ask = self.load("Finder.js")
        sums = {
            "12*8": "96", "1+2*3": "7", "(1+2)*3": "9", "2^3^2": "512", "-2^2": "-4", "10%": None, "50*10%": "5",
            "0,1+0,2": "0.3", "=5": "5", "6/0": None, "3 x 4": "12", "7-": None, "(2": None,
            "2024-12-25": None, "1/2/2024": None, "7": None, "notepad": None, "": None,
        }
        for text, answer in sums.items():
            self.same(f"sum {text!r}", ask(f"sum({json.dumps(text)})"), answer)
        pages = {"wallpaper": "shell:picker", "week numbers": "shell:clock", "taskbar": "shell:taskbar", "night": "nightlight", "accent": "shell:look", "dark mode": "shell:look", "reset": "shell:system"}
        for text, page in pages.items():
            found = ask(f"settings({json.dumps(text)}).map(p => p.page)")
            self.same(f"the first settings page for {text!r}", found[0] if found else None, page)
        self.same("nonsense finds no page", ask("settings('qqq')"), [])

    def test_phone(self) -> None:
        ask = self.load("PhoneCard.js")
        link = {"type": "Action.OpenUrl", "url": "ms-phone:messages"}
        words = lambda *texts: [{"type": "TextBlock", "text": text} for text in texts]
        card = {"speak": "私の - Pixel - PC に接続しました", "backgroundImage": {"url": "ms-appdata:///local/wall.png"}, "body": [
            {"type": "Image", "url": "ms-appx:///b.png", "tooltip": "バッテリー 残量 55%"},
            {"type": "Column", "selectAction": link, "items": words("メッセージ")},
            {"type": "Container", "selectAction": {**link, "url": "ms-phone:photos/1"}, "items": [{"type": "Image", "url": "ms-appdata:///local/a b/1.jpg"}, *words("New", "photo")]},
            {"type": "Container", "selectAction": {**link, "url": "file:///C:/Windows/calc.exe"}, "items": words("Calls")},
            {"type": "Container", "isVisible": False, "selectAction": link, "items": words("Not", "shown")},
            {"type": "Container", "selectAction": {**link, "url": "ms-phone:remoting?notificationId=1"}, "items": words("Bank")},
        ]}
        found = ask(f"read({json.dumps(json.dumps(card))}, 'C:\\\\Phone')")
        self.same("the phone's name and battery", (found["name"], found["connected"], found["battery"]), ("私の - Pixel", True, 55))
        self.same("ways into Phone Link", found["links"], {"messages": "ms-phone:messages"})
        self.same("what happened on the phone", [(event["title"], event["picture"]) for event in found["recent"]], [("New", "file:///C:/Phone/a b/1.jpg")])
        self.same("what the card is drawn on", found["wallpaper"], "file:///C:/Phone/wall.png")
        pair = {"type": "ImageSet", "images": [{"type": "Image", "url": "data:image/png;base64,iVBORicon"}, {"type": "Image", "url": "data:image/png;base64,/9j/logo"}]}
        drawn = {**card, "body": [{"type": "Column", "selectAction": {**link, "url": "ms-phone:remoting"}, "items": [pair]}, *card["body"]]}
        self.same("the wallpaper on the small phone", ask(f"read({json.dumps(json.dumps(drawn))}, '').wallpaper"), "data:image/png;base64,/9j/logo")
        for gone in ({**card, "speak": "Pixel - Disconnected"}, {**card, "body": card["body"][1:]}):
            self.same("a phone that is away", ask(f"read({json.dumps(json.dumps(gone))}, '').connected"), False)
        for odd in ("{}", "[]", '{"body": null, "speak": 3}', '{"body": [null, 1, {"selectAction": {}, "items": "x"}]}'):
            self.same(f"the card {odd}", ask(f"read({json.dumps(odd)}, '').links"), {})

    def test_units(self) -> None:
        ask = self.load("Answers.js")
        answers = {"5 mi": "8.04672", "72 F": "22.2222", "72 f in c": "22.2222", "10 in to cm": "25.4", "10 in cm": "25.4", "2,5 kg to lb": "5.51156", "100 km/h in mph": "62.1371", "1.5 GB in MB": "1500",
                   "6'": "1.8288", "0 c in f": "32", "-40 c in f": "-40", "3 h in min": "180", "20 m2 in ft2": "215.278", "1.000,5 g in kg": "1.0005", "5 mi in kg": None, "5": None, "7 zip": None, "3 d": None,
                   "2 g": None, "notepad": None, "10 cm": None, "5 mi to": None, "": None}
        for text, wanted in answers.items():
            self.same(f"units, {text!r}", (ask(f"units({json.dumps(text)})") or {}).get("copy"), wanted)

    def test_web(self) -> None:
        ask = self.load("WebWords.js")
        addresses = {"github.com": "https://github.com", "github.com/a?b=c": "https://github.com/a?b=c", "http://nas:5000/x": "http://nas:5000/x", "localhost:3000": "http://localhost:3000",
                     "notes.txt": "", "photoshop.exe": "", "c:": "", "steam": "", "a b.com": "", "1.5": "", "file:///c:/x": "", "javascript:alert(1)": "", "": ""}
        for text, wanted in addresses.items():
            self.same(f"the address in {text!r}", ask(f"address({json.dumps(text)})"), wanted)
        may = {"steam": True, "caf\u00e9 & bar": True, "s": False, "12*8": False, "C:\\Users\\me": False, "\\\\nas\\x": False, "me@example.com": False, "https://x.y/z": False, "github.com": False, "a" * 200: False}
        for text, wanted in may.items():
            self.same(f"whether a search engine may see {text[:20]!r}", ask(f"mayAsk({json.dumps(text)})"), wanted)
        for odd in ("", "null", "{}", "[1]", '["a", "b"]', "<html>"):
            self.same(f"suggestions in {odd!r}", ask(f"read({json.dumps(odd)})"), [])
        self.same("suggestions", ask("""read('["a", ["b", 3, "", "c"], [], {}]')"""), ["b", "c"])
        rows = lambda text, engine, list_, room=9: ask(f"rows({json.dumps(text)}, engines[{engine}], 'nl', {{ words: split({json.dumps(text)}).words, list: {json.dumps(list_)} }}, {room}).map(r => [r.name, r.url])")
        self.same("the search itself, then suggestions", rows("a&b", 0, ["A&B", "a&b c", "a&b c"]),
               [["Search Google for \u201ca&b\u201d", "https://www.google.com/search?q=a%26b"], ["a&b c", "https://www.google.com/search?q=a%26b%20c"]])
        self.same("a site that was named", rows("YT lofi", 2, ["lofi girl"], 3)[0::2], [["YouTube: lofi", "https://www.youtube.com/results?search_query=lofi"], ["lofi girl", "https://www.youtube.com/results?search_query=lofi%20girl"]])
        self.same("maps and pictures are of the engine you chose", [rows(f"{word} x", engine, [])[0][0] for word in ("maps", "img") for engine in range(3)],
               ["Google Maps: x", "Bing Maps: x", "DuckDuckGo Maps: x", "Google Images: x", "Bing Images: x", "DuckDuckGo Images: x"])
        self.same("Wikipedia in your language", rows("w fiets", 0, [])[0][1], "https://nl.wikipedia.org/w/index.php?search=fiets")

    def test_two_devices(self) -> None:
        ask = self.load("../Commons/Merge.js")
        base = {"a": 1, "b": 2, "gone": 3, "list": [1, 2, 3], "both": [1]}
        mine = {"a": 9, "b": 2, "gone": 3, "list": [1, 2, 3], "both": [1, 5]}
        theirs = {"a": 1, "b": 7, "list": [3, 1], "both": [1, 6], "new": True}
        self.same("two devices changed the settings", ask(f"merge({json.dumps(base)}, {json.dumps(mine)}, {json.dumps(theirs)})"), {"a": 9, "b": 7, "list": [3, 1], "both": [1, 5, 6], "new": True})
        text = '{\n' + conflict('  "ids": [\n    "x",\n    "y"\n  ],\n', '  "ids": [\n    "x",\n    "z"\n  ],\n  "view": "list",\n') + '  "z": 1\n}\n'
        self.same("a file git could not merge", ask(f"read({json.dumps(text)})"), {"values": {"ids": ["x", "y", "z"], "view": "list", "z": 1}, "conflict": True})
        self.same("the same with Windows' line ends", ask(f"read({json.dumps(text.replace(chr(10), chr(13) + chr(10)))}).values.ids"), ["x", "y", "z"])
        for odd in ("", "{", "[]", "null", "3", "<<<<<<< HEAD\n{\n"):
            self.same(f"the settings file {odd!r}", ask(f"read({json.dumps(odd)})"), None)

    def test_pins(self) -> None:
        ask = self.load("PinList.js")
        pins = lambda names: json.dumps([{"id": "path:" + name, "shortcut": "", "entry": ""} for name in names.split()])
        joined = lambda *lists: " ".join(pin["id"][5:] for pin in ask(f"join({', '.join(map(pins, lists))})"))
        # The shared list, what is pinned here, and what was before
        self.same("a pin of an app that is only elsewhere stays in its place", joined("A B C D", "A C D", "A C D"), "A B C D")
        self.same("also when you move the others", joined("A B C D", "D A C", "A C D"), "D A B C")
        self.same("unpinning takes it off the list", joined("A B C", "A C", "A B C"), "A C")
        self.same("a new pin goes on it", joined("A B", "A N", "A"), "A B N")
        self.same("the last one unpinned", joined("A B", "", "A B"), "")
        pin = lambda name, shortcut, entry: {"id": name, "shortcut": shortcut, "entry": entry}
        alike = lambda a, b: ask(f"same({json.dumps(a)}, {json.dumps(b)})")
        self.same("one app on two devices", [alike(pin("path:D:/s.exe", "", "Steam/Steam"), other) for other in (
            pin("path:C:/s.exe", "", "Steam/Steam"), pin("path:C:/s.exe", "C:\\\\User Pinned\\\\Steam.lnk", ""), pin("path:C:/s.exe", "", ""), pin("aumid:x", "", "Steam/Steam Support"))], [True, True, False, False])
        self.same("the order of the list", ask(f"order({pins('C B A')}, {pins('A X C')})"), ["path:C", "path:A", "path:X"])

    def test_categories(self) -> None:
        ask = self.load("Categories.js")
        names = ["Discord", "WhatsApp", "Telegram", "Steam", "Xbox", "Minecraft Launcher", "Something Else"]
        apps = json.dumps([{"name": name} for name in names])
        groups = {group["label"]: len(group["apps"]) for group in ask(f"group({apps})")}
        self.same("categories", groups, {"Games": 3, "Social": 3, "Other": 1})
        self.same("every app is under a letter", ask(f"letters({apps}).reduce((n, group) => n + group.apps.length, 0)"), len(names))

    def test_time_elsewhere(self) -> None:
        """The time elsewhere against the real tables, every six hours for three years."""
        ask = self.load("Answers.js")
        from datetime import datetime, timedelta, timezone
        from zoneinfo import ZoneInfo

        zones = {"london": "Europe/London", "amsterdam": "Europe/Amsterdam", "athens": "Europe/Athens", "istanbul": "Europe/Istanbul", "dubai": "Asia/Dubai", "india": "Asia/Kolkata", "bangkok": "Asia/Bangkok",
                 "singapore": "Asia/Singapore", "tokyo": "Asia/Tokyo", "adelaide": "Australia/Adelaide", "brisbane": "Australia/Brisbane", "sydney": "Australia/Sydney", "auckland": "Pacific/Auckland",
                 "sao paulo": "America/Sao_Paulo", "lima": "America/Lima", "new york": "America/New_York", "mexico city": "America/Mexico_City", "chicago": "America/Chicago", "denver": "America/Denver",
                 "phoenix": "America/Phoenix", "los angeles": "America/Los_Angeles", "anchorage": "America/Anchorage", "honolulu": "Pacific/Honolulu", "johannesburg": "Africa/Johannesburg", "utc": "UTC"}
        moments = [datetime(2026, 1, 1, tzinfo=timezone.utc) + timedelta(hours=6 * step) for step in range(4 * 365 * 3)]
        stamps = json.dumps([int(moment.timestamp() * 1000) for moment in moments])
        for name, zone in zones.items():
            wanted = [int(moment.astimezone(ZoneInfo(zone)).utcoffset().total_seconds() // 60) for moment in moments]
            found = ask(f"{stamps}.map(now => offset(places.find(p => p.names.includes('{name}')), now))")
            self.same(f"the time in {name}", next((str(m) for m, a, b in zip(moments, wanted, found) if a != b), "right"), "right")
        now = int(datetime(2026, 12, 25, 22, 30, tzinfo=timezone.utc).timestamp() * 1000)
        said = {"time in Tokyo": "07:30 tomorrow in Tokyo", "new york time": "17:30 in new york", "tijd in Londen": "22:30 in Londen", "15:00 new york": "15:00 in new york is 21:00 here",
                "3pm in Los Angeles": "15:00 in Los Angeles is 00:00 tomorrow here", "time in nowhere": None, "3 new york": None, "real time": None, "25:00 tokyo": None}
        for text, wanted in said.items():
            self.same(f"time, {text!r}", (ask(f"time({json.dumps(text)}, {now}, 60, false)") or {}).get("name"), wanted)
        self.same("with twelve hours", ask(f"time('time in tokyo', {now}, 60, true).copy"), "7:30 AM")


if __name__ == "__main__":
    unittest.main()
