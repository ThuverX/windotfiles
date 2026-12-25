"""Checks the whole shell. Run it after every change; it takes about a minute.

    pip install pyside6
    python dev/check.py           all of it
    python dev/check.py logic     one part: lint, logic, scripts or shell

It ends with "All good", or with a list of what is wrong.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from urllib.parse import urlsplit

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent
problems: list[str] = []


def conflict(ours: str, theirs: str) -> str:
    """Two versions of a file as git leaves them when it cannot merge."""
    return f"<<<<<<< HEAD\n{ours}=======\n{theirs}>>>>>>> laptop\n"


def expect(what: str, got, wanted) -> None:
    if got != wanted:
        problems.append(f"{what}: expected {wanted!r}, got {got!r}")


# ---------------------------------------------------------------- lint
# Things Qt's linter cannot know: values that only exist while the shell runs.
LINT_IGNORE = re.compile(r"not declared as singleton|\[missing-property\]")


def check_lint() -> None:
    linter = shutil.which("pyside6-qmllint") or shutil.which("qmllint")
    if not linter:
        problems.append("lint: qmllint was not found")
        return
    files = [str(f.relative_to(PROJECT)) for f in [PROJECT / "shell.qml", *sorted((PROJECT / "modules").rglob("*.qml"))]]
    result = subprocess.run([linter, "-I", str(HERE / "stand-ins"), "-I", "modules", *files], cwd=PROJECT, capture_output=True, text=True)
    for line in (result.stdout + result.stderr).splitlines():
        if re.match(r"(Warning|Info|Error): \S+\.qml", line) and not LINT_IGNORE.search(line):
            problems.append("lint: " + line)
    # Every singleton and type has to be in its folder's qmldir, or waku will not find it.
    for listing in (PROJECT / "modules").rglob("qmldir"):
        listed = set(re.findall(r"(\w+\.qml)", listing.read_text()))
        there = {f.name for f in listing.parent.glob("*.qml")}
        for name in listed - there:
            problems.append(f"lint: {listing.relative_to(PROJECT)} lists {name}, which does not exist")
        # The pages of the settings are loaded by file name
        for name in there - listed:
            if not name.endswith("Page.qml"):
                problems.append(f"lint: {name} is missing from {listing.relative_to(PROJECT)}")


# ---------------------------------------------------------------- logic
def check_logic() -> None:
    from PySide6.QtCore import QCoreApplication
    from PySide6.QtQml import QJSEngine

    app = QCoreApplication.instance() or QCoreApplication([])
    engine = QJSEngine()

    def load(name: str) -> None:
        source = (PROJECT / "modules/qs/Data" / name).read_text(encoding="utf-8").replace(".pragma library", "")
        source = re.sub(r"^const ", "var ", source, flags=re.M)      # or the tests cannot see them
        result = engine.evaluate(source, name)
        if result.isError():
            problems.append(f"logic: {name}: {result.toString()}")

    def ask(code: str):
        return json.loads(engine.evaluate(f"JSON.stringify({code}) ?? 'null'").toString())

    load("Finder.js")
    sums = {
        "12*8": "96", "1+2*3": "7", "(1+2)*3": "9", "2^3^2": "512", "-2^2": "-4", "10%": None, "50*10%": "5",
        "0,1+0,2": "0.3", "=5": "5", "6/0": None, "3 x 4": "12", "7-": None, "(2": None,
        "2024-12-25": None, "1/2/2024": None, "7": None, "notepad": None, "": None,
    }
    for text, answer in sums.items():
        expect(f"logic: sum {text!r}", ask(f"sum({json.dumps(text)})"), answer)
    pages = {"wallpaper": "shell:picker", "week numbers": "shell:clock", "taskbar": "shell:taskbar", "night": "nightlight", "accent": "shell"}
    for text, page in pages.items():
        found = ask(f"settings({json.dumps(text)}).map(p => p.page)")
        expect(f"logic: the first settings page for {text!r}", found[0] if found else None, page)
    expect("logic: nonsense finds no page", ask("settings('qqq')"), [])

    load("PhoneCard.js")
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
    expect("logic: the phone's name and battery", (found["name"], found["connected"], found["battery"]), ("私の - Pixel", True, 55))
    expect("logic: ways into Phone Link", found["links"], {"messages": "ms-phone:messages"})
    expect("logic: what happened on the phone", [(event["title"], event["picture"]) for event in found["recent"]], [("New", "file:///C:/Phone/a b/1.jpg")])
    expect("logic: what the card is drawn on", found["wallpaper"], "file:///C:/Phone/wall.png")
    pair = {"type": "ImageSet", "images": [{"type": "Image", "url": "data:image/png;base64,iVBORicon"}, {"type": "Image", "url": "data:image/png;base64,/9j/logo"}]}
    drawn = {**card, "body": [{"type": "Column", "selectAction": {**link, "url": "ms-phone:remoting"}, "items": [pair]}, *card["body"]]}
    expect("logic: the wallpaper on the small phone", ask(f"read({json.dumps(json.dumps(drawn))}, '').wallpaper"), "data:image/png;base64,/9j/logo")
    for gone in ({**card, "speak": "Pixel - Disconnected"}, {**card, "body": card["body"][1:]}):
        expect("logic: a phone that is away", ask(f"read({json.dumps(json.dumps(gone))}, '').connected"), False)
    for odd in ("{}", "[]", '{"body": null, "speak": 3}', '{"body": [null, 1, {"selectAction": {}, "items": "x"}]}'):
        expect(f"logic: the card {odd}", ask(f"read({json.dumps(odd)}, '').links"), {})

    load("Answers.js")
    answers = {"5 mi": "8.04672", "72 F": "22.2222", "72 f in c": "22.2222", "10 in to cm": "25.4", "10 in cm": "25.4", "2,5 kg to lb": "5.51156", "100 km/h in mph": "62.1371", "1.5 GB in MB": "1500",
               "6'": "1.8288", "0 c in f": "32", "-40 c in f": "-40", "3 h in min": "180", "20 m2 in ft2": "215.278", "1.000,5 g in kg": "1.0005", "5 mi in kg": None, "5": None, "7 zip": None, "3 d": None,
               "2 g": None, "notepad": None, "10 cm": None, "5 mi to": None, "": None}
    for text, wanted in answers.items():
        expect(f"logic: units, {text!r}", (ask(f"units({json.dumps(text)})") or {}).get("copy"), wanted)
    check_clocks(ask)

    load("WebWords.js")
    addresses = {"github.com": "https://github.com", "github.com/a?b=c": "https://github.com/a?b=c", "http://nas:5000/x": "http://nas:5000/x", "localhost:3000": "http://localhost:3000",
                 "notes.txt": "", "photoshop.exe": "", "c:": "", "steam": "", "a b.com": "", "1.5": "", "file:///c:/x": "", "javascript:alert(1)": "", "": ""}
    for text, wanted in addresses.items():
        expect(f"logic: the address in {text!r}", ask(f"address({json.dumps(text)})"), wanted)
    may = {"steam": True, "caf\u00e9 & bar": True, "s": False, "12*8": False, "C:\\Users\\me": False, "\\\\nas\\x": False, "me@example.com": False, "https://x.y/z": False, "github.com": False, "a" * 200: False}
    for text, wanted in may.items():
        expect(f"logic: whether a search engine may see {text[:20]!r}", ask(f"mayAsk({json.dumps(text)})"), wanted)
    for odd in ("", "null", "{}", "[1]", '["a", "b"]', "<html>"):
        expect(f"logic: suggestions in {odd!r}", ask(f"read({json.dumps(odd)})"), [])
    expect("logic: suggestions", ask("""read('["a", ["b", 3, "", "c"], [], {}]')"""), ["b", "c"])
    rows = lambda text, engine, list_, room=9: ask(f"rows({json.dumps(text)}, engines[{engine}], 'nl', {{ words: split({json.dumps(text)}).words, list: {json.dumps(list_)} }}, {room}).map(r => [r.name, r.url])")
    expect("logic: the search itself, then suggestions", rows("a&b", 0, ["A&B", "a&b c", "a&b c"]),
           [["Search Google for \u201ca&b\u201d", "https://www.google.com/search?q=a%26b"], ["a&b c", "https://www.google.com/search?q=a%26b%20c"]])
    expect("logic: a site that was named", rows("YT lofi", 2, ["lofi girl"], 3)[0::2], [["YouTube: lofi", "https://www.youtube.com/results?search_query=lofi"], ["lofi girl", "https://www.youtube.com/results?search_query=lofi%20girl"]])
    expect("logic: maps and pictures are of the engine you chose", [rows(f"{word} x", engine, [])[0][0] for word in ("maps", "img") for engine in range(3)],
           ["Google Maps: x", "Bing Maps: x", "DuckDuckGo Maps: x", "Google Images: x", "Bing Images: x", "DuckDuckGo Images: x"])
    expect("logic: Wikipedia in your language", rows("w fiets", 0, [])[0][1], "https://nl.wikipedia.org/w/index.php?search=fiets")

    load("../Commons/Merge.js")
    base = {"a": 1, "b": 2, "gone": 3, "list": [1, 2, 3], "both": [1]}
    mine = {"a": 9, "b": 2, "gone": 3, "list": [1, 2, 3], "both": [1, 5]}
    theirs = {"a": 1, "b": 7, "list": [3, 1], "both": [1, 6], "new": True}
    expect("logic: two devices changed the settings", ask(f"merge({json.dumps(base)}, {json.dumps(mine)}, {json.dumps(theirs)})"), {"a": 9, "b": 7, "list": [3, 1], "both": [1, 5, 6], "new": True})
    text = '{\n' + conflict('  "ids": [\n    "x",\n    "y"\n  ],\n', '  "ids": [\n    "x",\n    "z"\n  ],\n  "view": "list",\n') + '  "z": 1\n}\n'
    expect("logic: a file git could not merge", ask(f"read({json.dumps(text)})"), {"values": {"ids": ["x", "y", "z"], "view": "list", "z": 1}, "conflict": True})
    expect("logic: the same with Windows' line ends", ask(f"read({json.dumps(text.replace(chr(10), chr(13) + chr(10)))}).values.ids"), ["x", "y", "z"])
    for odd in ("", "{", "[]", "null", "3", "<<<<<<< HEAD\n{\n"):
        expect(f"logic: the settings file {odd!r}", ask(f"read({json.dumps(odd)})"), None)
    load("PinList.js")
    pins = lambda names: json.dumps([{"id": "path:" + name, "shortcut": "", "entry": ""} for name in names.split()])
    joined = lambda *lists: " ".join(pin["id"][5:] for pin in ask(f"join({', '.join(map(pins, lists))})"))
    # The shared list, what is pinned here, and what was before
    expect("logic: a pin of an app that is only elsewhere stays in its place", joined("A B C D", "A C D", "A C D"), "A B C D")
    expect("logic: also when you move the others", joined("A B C D", "D A C", "A C D"), "D A B C")
    expect("logic: unpinning takes it off the list", joined("A B C", "A C", "A B C"), "A C")
    expect("logic: a new pin goes on it", joined("A B", "A N", "A"), "A B N")
    expect("logic: the last one unpinned", joined("A B", "", "A B"), "")
    pin = lambda name, shortcut, entry: {"id": name, "shortcut": shortcut, "entry": entry}
    alike = lambda a, b: ask(f"same({json.dumps(a)}, {json.dumps(b)})")
    expect("logic: one app on two devices", [alike(pin("path:D:/s.exe", "", "Steam/Steam"), other) for other in (
        pin("path:C:/s.exe", "", "Steam/Steam"), pin("path:C:/s.exe", "C:\\\\User Pinned\\\\Steam.lnk", ""), pin("path:C:/s.exe", "", ""), pin("aumid:x", "", "Steam/Steam Support"))], [True, True, False, False])
    expect("logic: the order of the list", ask(f"order({pins('C B A')}, {pins('A X C')})"), ["path:C", "path:A", "path:X"])

    load("Categories.js")
    names = ["Discord", "WhatsApp", "Telegram", "Steam", "Xbox", "Minecraft Launcher", "Something Else"]
    apps = json.dumps([{"name": name} for name in names])
    groups = {group["label"]: len(group["apps"]) for group in ask(f"group({apps})")}
    expect("logic: categories", groups, {"Games": 3, "Social": 3, "Other": 1})
    expect("logic: every app is under a letter", ask(f"letters({apps}).reduce((n, group) => n + group.apps.length, 0)"), len(names))
    del app


def check_clocks(ask) -> None:
    """The time elsewhere against the real tables, every six hours for three years."""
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
        expect(f"logic: the time in {name}", next((str(m) for m, a, b in zip(moments, wanted, found) if a != b), "right"), "right")
    now = int(datetime(2026, 12, 25, 22, 30, tzinfo=timezone.utc).timestamp() * 1000)
    said = {"time in Tokyo": "07:30 tomorrow in Tokyo", "new york time": "17:30 in new york", "tijd in Londen": "22:30 in Londen", "15:00 new york": "15:00 in new york is 21:00 here",
            "3pm in Los Angeles": "15:00 in Los Angeles is 00:00 tomorrow here", "time in nowhere": None, "3 new york": None, "real time": None, "25:00 tokyo": None}
    for text, wanted in said.items():
        expect(f"logic: time, {text!r}", (ask(f"time({json.dumps(text)}, {now}, 60, false)") or {}).get("name"), wanted)
    expect("logic: with twelve hours", ask(f"time('time in tokyo', {now}, 60, true).copy"), "7:30 AM")


# ---------------------------------------------------------------- scripts
def check_scripts() -> None:
    powershell = shutil.which("powershell") or shutil.which("pwsh")
    if not powershell:
        print("  (no PowerShell here, so the scripts were not checked)")
        return
    check_helper(powershell)
    check_engine(powershell)
    check_stop(powershell)
    check_start(powershell)
    check_files(powershell)
    for script in [*PROJECT.glob("*.ps1"), *PROJECT.glob("tools/**/*.ps1")]:
        parse = f"$e = $null; [void][Management.Automation.Language.Parser]::ParseFile('{script}', [ref]$null, [ref]$e); $e | ForEach-Object {{ $_.Message }}"
        said = subprocess.run([powershell, "-NoProfile", "-Command", parse], capture_output=True, text=True, env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"}).stdout.strip()
        expect(f"scripts: mistakes in {script.name}", said, "")
    with tempfile.TemporaryDirectory() as folder:
        steam, second = Path(folder, "Steam"), Path(folder, "Other drive")
        app = steam / "steamapps/common/wallpaper_engine"

        def project(where: Path, text: str, preview: bool = True) -> Path:
            where.mkdir(parents=True)
            (where / "project.json").write_text(text, encoding="utf-8")
            if preview:
                (where / "preview.gif").write_bytes(b"GIF89a")
            return where

        shop = "steamapps/workshop/content/431960"
        project(app / "projects/myprojects/own", '{"title": "My own", "type": "video", "preview": "preview.gif"}')
        first = project(steam / shop / "1", '{"title": "Zürich 夜", "type": "Scene", "preview": "preview.gif", "general": {"properties": {"type": {"type": "slider"}}}}')
        project(second / shop / "2", '{"title": "Second", "Title": "x", "type": "web"}', preview=False)
        project(steam / shop / "3", '{"title": "Broken", ')
        project(steam / shop / "4", '{"title": "A preset", "dependency": "1"}')
        (steam / shop / "5").mkdir()
        (app / "wallpaper64.exe").write_bytes(b"")
        escaped = [str(path).replace("\\", "\\\\") for path in (steam, second)]
        (steam / "steamapps/libraryfolders.vdf").write_text("".join(f'"path"\t\t"{path}"\n' for path in escaped))
        (app / "config.json").write_text(json.dumps({"me": {"general": {
            "playlists": [{"name": "Evenings"}],
            "wallpaperconfig": {"selectedwallpapers": {"Monitor0": {"file": str(first / "scene.pkg")}}},
        }}}))

        def read(where: Path) -> dict:
            result = subprocess.run([powershell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(PROJECT / "tools/engine.ps1"), "-Steam", str(where)],
                                    capture_output=True, env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"})
            try:
                return json.loads(result.stdout.decode("utf-8"))
            except ValueError:
                problems.append("scripts: engine.ps1: " + (result.stderr or result.stdout).decode("utf-8", "replace")[:400])
                return {}

        library = read(steam)
        if library:
            items = {item["name"]: item for item in library["items"]}
            expect("scripts: wallpapers found", sorted(items), ["My own", "Second", "Zürich 夜"])
            expect("scripts: a wallpaper without a preview", items["Second"]["preview"], "")
            expect("scripts: the type is in small letters", items["Zürich 夜"]["type"], "scene")
            expect("scripts: playlists", library["playlists"], ["Evenings"])
            expect("scripts: what is showing", [Path(path).name for path in library["now"]], ["scene.pkg"])
        expect("scripts: without Steam", read(Path(folder, "nowhere")).get("items"), [])


HELPER = """
$ErrorActionPreference = 'Stop'
Add-Type -Path '%s' -CompilerOptions '-langversion:5'
$win, $e, $three = 0x5B, 0x45, 0x33
function New-Key { New-Object Win11.WinKey }
$out = [ordered]@{}
$k = New-Key; [void]$k.Press($win, $false, $false); [void]$k.Press($win, $true, $false); $out.tap = "$($k.Release($win))"
$k = New-Key; [void]$k.Press($win, $false, $false); $out.combination = "$($k.Press($e, $true, $false)) $($k.Release($e)) $($k.Release($win))"
$k = New-Key; [void]$k.Press($win, $false, $false); $out.number = "$($k.Press($three, $true, $false)) $($k.Number) $($k.Press($three, $true, $false)) $($k.Release($three)) $($k.Release($win))"
$k = New-Key; [void]$k.Press($win, $false, $false); $out.shifted = "$($k.Press($three, $true, $true))"
$k = New-Key; $out.typing = "$($k.Press($three, $false, $false)) $($k.Release($three))"
$k = New-Key; [void]$k.Press($win, $false, $false); [void]$k.Press(0x4C, $true, $false); $out.afterLock = "$($k.Press($three, $false, $false)) $($k.Release($three))"
$k = New-Key; [void]$k.Press($win, $false, $true); $out.withCtrl = "$($k.Release($win))"
$p = New-Object Win11.Patience; $t = [DateTime]::UtcNow
$out.crashes = "$($p.Again($t)) $($p.Again($t.AddSeconds(5))) $($p.Again($t.AddSeconds(9)))"
$p = New-Object Win11.Patience
$out.crashesFarApart = "$($p.Again($t)) $($p.Again($t.AddMinutes(5))) $($p.Again($t.AddMinutes(9)))"
$out.version = [Win11.Shell]::Named('C:\\Program Files\\WindowsApps\\JanDeDobbeleer.waku_1.12.3.0_x64__abc\\waku.exe') + '|' + [Win11.Shell]::Named('D:\\waku_1.2_\\waku.exe')
$guard = [Win11.WinKey].Assembly.GetType('Win11.Guard')
$out.line = $guard.GetMethod('Join').Invoke($null, @([string[]]@('guard', '--a', 'X:\\my folder\\', 'say "hi"', ''), 1))
ConvertTo-Json $out
"""


def check_helper(powershell: str) -> None:
    with tempfile.TemporaryDirectory() as folder:
        script = Path(folder, "helper.ps1")
        script.write_text(HELPER % (PROJECT / "tools/helper/Helper.cs"), encoding="utf-8")
        result = subprocess.run([powershell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(script)],
                                capture_output=True, env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"})
    try:
        said = json.loads(result.stdout.decode("utf-8"))
    except ValueError:
        problems.append("scripts: the helper: " + (result.stderr or result.stdout).decode("utf-8", "replace")[:600])
        return
    wanted = {
        "tap": "Start", "combination": "Pass Pass Pass", "number": "App 3 Swallow Swallow Pass", "shifted": "Pass",
        "typing": "Pass Pass", "afterLock": "Pass Pass", "withCtrl": "Pass",
        "version": "1.12.3.0|",
        "crashes": "True True False", "crashesFarApart": "True True True",
        "line": '--a "X:\\\\my folder\\\\\\\\" "say \\"hi\\"" ""'.replace("\\\\", "\\"),
    }
    for name, answer in wanted.items():
        expect(f"scripts: the helper, {name}", said.get(name), answer)


# A pretend Wallpaper Engine with three screens that is slow, and loses what it is told while it is busy.
FAKE_ENGINE = """#!/bin/sh
cd "$(dirname "$0")"
verb=$2; shift 2
while [ $# -gt 0 ]; do case $1 in -file) file=$2;; -monitor) screen=$2;; esac; shift; done
case $verb in
  openWallpaper)
    echo "$screen" >> asked
    if [ -e busy ]; then exit 0; fi
    touch busy
    (sleep 0.6; echo "$(dirname "$file")/scene.pkg" > "screen$screen"; rm busy) > /dev/null 2>&1 &;;
  getWallpaper) cat "screen$screen" 2> /dev/null || echo "C:/old/scene.pkg";;
esac
"""


def check_engine(powershell: str) -> None:
    if os.name == "nt":
        return                               # the pretend one is a shell script
    with tempfile.TemporaryDirectory() as folder:
        app = Path(folder, "steamapps/common/wallpaper_engine")
        app.mkdir(parents=True)
        (app / "wallpaper64.exe").write_text(FAKE_ENGINE)
        (app / "wallpaper64.exe").chmod(0o755)
        shutil.copy(shutil.which("sleep"), Path(folder, "wallpaper64"))
        running = subprocess.Popen([str(Path(folder, "wallpaper64")), "60"])
        try:
            wanted = "C:/shop/123/project.json"
            result = subprocess.run([powershell, "-NoProfile", "-File", str(PROJECT / "tools/engine.ps1"), "-Steam", folder, "-Open", wanted, "-Monitors", "3"],
                                    capture_output=True, text=True, env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"})
            expect("scripts: engine.ps1 -Open ends well", result.stdout.strip(), "done")
            shown = [path.read_text().strip() if path.exists() else "" for path in (app / f"screen{n}" for n in range(3))]
            expect("scripts: a moving wallpaper reaches every screen", shown, ["C:/shop/123/scene.pkg"] * 3)
        finally:
            running.kill()
            running.wait()


def check_stop(powershell: str) -> None:
    """Whether every waku is asked to quit by the folder it runs from, not the one the script is in."""
    with tempfile.TemporaryDirectory() as folder:
        said = Path(folder, "said")
        control = Path(folder, "wakuc.exe")
        control.write_text(f'#!/bin/sh\necho "$*" >> {said}\n')
        control.chmod(0o755)
        lines = ('waku.exe --config-home "/old place/Shell" --no-tray', "waku.exe --config-home /old/Shell", "waku.exe")
        wakus = ",".join(f"[pscustomobject]@{{ ProcessId = 999999; ExecutablePath = '{folder}/waku.exe'; CommandLine = '{line}' }}" for line in lines)
        subprocess.run([powershell, "-NoProfile", "-Command",
                        f"function Get-CimInstance {{ if (\"$args\" -match 'waku.exe') {{ {wakus} }} }}; & '{PROJECT / 'stop.ps1'}'"],
                       env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"}, check=False)
        expect("scripts: every waku is asked to quit", said.read_text().splitlines() if said.exists() else [],
               ["--config-home /old place/Shell quit", "--config-home /old/Shell quit", "quit"])


def check_start(powershell: str) -> None:
    """Which waku the shell starts with Windows: never one in a folder that goes when waku updates itself."""
    with tempfile.TemporaryDirectory() as folder:
        alias = folder + r"\Microsoft\WindowsApps\waku.exe"
        versioned = r"C:\Program Files\WindowsApps\JanDeDobbeleer.waku_1.2.3.0_x64__abc\waku.exe"
        for found, there, wanted in ((versioned, True, alias), (versioned, False, versioned), (r"D:\waku\waku.exe", True, r"D:\waku\waku.exe")):
            mocks = (f"function Get-Process {{ [pscustomobject]@{{ Path = '{found}' }} }}; function Join-Path {{ $args -join '\\' }}; function Test-Path {{ ${str(there).lower()} }};"
                     "function Set-ItemProperty { Write-Output ('SET ' + $args[2]) }; function Get-ItemProperty { }; function New-Item { }; function Split-Path { };")
            script = (PROJECT / "start.ps1").read_text(encoding="utf-8").replace("& $build", "")
            copy = Path(folder, "start.ps1")
            copy.write_text(script, encoding="utf-8")
            said = subprocess.run([powershell, "-NoProfile", "-Command", f"{mocks} & '{copy}' -Autostart on"], capture_output=True, text=True,
                                  env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1", "LOCALAPPDATA": folder, "WAKU_EXE": ""}).stdout
            expect(f"scripts: started with Windows, {found[:12]} {there}", (re.search(r'guard "([^"]+)"', said) or [None, said])[1], wanted)


def check_files(powershell: str) -> None:
    asked = "tax 2025\nit's; DROP \"x\" --\n\u00e9t\u00e9\n***\n"
    result = subprocess.run([powershell, "-NoProfile", "-File", str(PROJECT / "tools/find-files.ps1"), "-Show"], input=asked.encode(), capture_output=True,
                            env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"}).stdout.decode()
    wanted = [["tax", "2025"], ["it", "s", "DROP", "x"], ["\u00e9t\u00e9"]]
    expect("scripts: what the index is asked", [re.findall(r"""CONTAINS\(System\.FileName, '"([^"']*)\*"'\)""", line) for line in result.splitlines()], wanted)
    result = subprocess.run([powershell, "-NoProfile", "-File", str(PROJECT / "tools/find-files.ps1")], input=b"tax\n***\n", capture_output=True,
                            env={**os.environ, "DOTNET_SYSTEM_GLOBALIZATION_INVARIANT": "1"}).stdout.decode()
    expect("scripts: without an index there is an answer too", [json.loads(line) for line in result.splitlines()], [{"words": "tax", "list": []}, {"words": "***", "list": []}])


# ---------------------------------------------------------------- shell
def check_shell() -> None:
    from PySide6.QtCore import QPoint, Qt, qInstallMessageHandler
    from PySide6.QtGui import QGuiApplication
    from PySide6.QtTest import QTest

    from desk import open_desk

    # Said by the system it runs on, not by the shell
    noise = re.compile(r"cannot be read, so it does not count|propagateSizeHints|XDG_RUNTIME_DIR|QStandardPaths|libpng|font|Populating|dconf", re.I)
    doing = "starting"

    def hear(kind, context, message) -> None:
        if not noise.search(message):
            problems.append(f"shell, {doing}: {message}")

    qInstallMessageHandler(hear)
    app = QGuiApplication.instance()
    if not isinstance(app, QGuiApplication):
        app = QGuiApplication([])

    def wait(ms: int = 350) -> None:
        QTest.qWait(ms)

    def value(answer):
        return answer.toVariant() if hasattr(answer, "toVariant") else answer

    view = open_desk()
    desk = view.rootObject()
    desk.drawPlainly()
    # A settings file somebody edited by hand: what makes no sense must not get through.
    # In the old place, from where they have to move to the folder of the shell
    desk.remember("waku/win11_settings.json", json.dumps({"look": "nonsense", "size": "big", "folderHidden": "Music", "seeThrough": None, "volumeStep": 5}))
    # This PC had another name the last time
    desk.remember("waku/win11_here.json", json.dumps({"device": "OLDNAME"}))
    desk.remember("OLDNAME.json", json.dumps({"own": ["sizes"], "volumeStep": 9, "textScale": 1.1}))
    on_bar = {"u27": "File Explorer", "u7": "Firefox", "u0": "Photoshop", "u4": "Discord", "u5": "Spotify", "u2": "Blender", "u3": "Obsidian"}
    desk.remember("taskbar_pinned.json", json.dumps({"pinned_apps": {key: {"title": title} for key, title in on_bar.items()}, "pinned_order": list(on_bar)}))
    problem = desk.load()
    if problem:
        problems.append("shell: it does not load: " + problem)
        return
    view.show()
    wait(800)
    for name, wanted in {"size": 0, "folderHidden": [], "seeThrough": 0.5, "volumeStep": 5}.items():
        expect(f"shell: the setting {name} from a damaged file", value(desk.setting(name)), wanted)

    expect("shell: a renamed PC keeps what was its own", (desk.setting("textScale"), json.loads(desk.saved("DESK.json") or "{}").get("textScale"), json.loads(desk.saved("waku/win11_here.json"))["device"]), (1.1, 1.1, "DESK"))
    desk.change("textScale", 1)

    def says(words: str) -> bool:
        return desk.says(words)

    def press(key) -> None:
        QTest.keyClick(view, key)
        wait(60)

    def drag(start, end) -> None:
        """Slowly enough to be a drag, a little past the end so the place there is clear."""
        QTest.mouseMove(view, start)
        QTest.mousePress(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, start)
        for step in range(1, 11):
            QTest.mouseMove(view, start + (end - start) * step / 10)
            wait(15)
        QTest.mouseRelease(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, end)
        wait(400)

    for look in value(desk.looks()):
        doing = f"dragging pins in look {look}"
        desk.setLook(look)
        wait()
        desk.toggle("start")
        wait(700)
        pins = value(desk.startPins())
        first, third = (value(desk.pinPlace(place)) for place in (0, 2))
        if first is None or third is None:
            problems.append(f"shell: there are no pins to drag in {look}")
        else:
            drag(first.toPoint(), third.toPoint())
            expect(f"shell: a pin moves in {look}", value(desk.startPins())[:3], [pins[1], pins[2], pins[0]])
            expect(f"shell: and that starts nothing in {look}", desk.openPanel(), "start")
        desk.toggle("start")
        wait(400)
        bar = value(desk.barPlaces())
        drag(QPoint(int(bar[1]["x"]), int(bar[1]["y"])), QPoint(int(bar[0]["x"]), int(bar[0]["y"])))
        now = [button["title"] for button in value(desk.barPlaces())]
        expect(f"shell: a button moves on the taskbar in {look}", now[:2], [bar[1]["title"], bar[0]["title"]])
    order = json.loads(desk.saved("win11_start.json"))["ids"]
    expect("shell: settings from the old place move along", json.loads(desk.saved("win11_settings.json") or "{}").get("folderHidden"), "Music")
    wait(3000)
    listed = lambda: [on_bar.get(pin["id"], pin["id"]) for pin in json.loads(desk.saved("win11_taskbar.json") or '{"pins": []}')["pins"]]
    expect("shell: the pins of the taskbar are in the list for your devices", listed(), list(on_bar.values()))
    expect("shell: without the names of the apps", [title for title in on_bar.values() if title in desk.saved("win11_taskbar.json")], [])
    expect("shell: the order of Start is saved", len(order) == len(pins) and order[0] != "a0", True)

    doing = "the phone beside Start"
    phone = value(desk.phone())
    expect("shell: what Phone Link says", phone, {"connected": True, "name": "Pixel 9", "battery": 78, "links": ["Messages", "Photos", "Send files"], "recent": 3, "wallpaper": "data:image/png;base64,/9j/"})
    desk.toggle("start")
    wait(600)
    QTest.mouseClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, value(desk.word("phone", "Messages")).toPoint())
    wait()
    expect("shell: Messages goes to Phone Link", "open ms-phone:messages?ref=StartMenu" in value(desk.done()), True)
    expect("shell: and Start closes", desk.openPanel(), "")
    desk.toggle("start")
    wait(600)
    QTest.mouseClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, value(desk.phonePicture()).toPoint())
    wait()
    expect("shell: the phone itself opens its screen", ("open ms-phone:remoting" in value(desk.done()), desk.openPanel()), (True, ""))
    desk.toggle("start")
    wait(600)
    expect("shell: three buttons, without Calls", (value(desk.word("phone", "Calls")), value(desk.word("phone", "Send files")) is not None), (None, True))
    desk.phoneLeaves()
    wait()
    expect("shell: it goes when the phone does", value(desk.word("phone", "Messages")), None)
    desk.phoneReturns()
    wait()
    expect("shell: and comes back", value(desk.word("phone", "Messages")) is not None, True)
    desk.toggle("start")
    wait()
    desk.change("phone", False)
    desk.toggle("start")
    wait(600)
    expect("shell: no phone if you do not want it", value(desk.word("phone", "Messages")), None)
    desk.toggle("start")
    wait()
    desk.change("phone", True)

    doing = "an app that was not started from its pin"
    desk.setLook("axis")
    desk.change("motion", "expressive")
    wait(400)
    before = [button["title"] for button in value(desk.barPlaces())]
    desk.runOtherwise("a tune - Obsidian", "Obsidian.exe")
    desk.runOtherwise("Something else", "else.exe")
    wait(60)
    now = [button["title"] for button in value(desk.barPlaces())]
    expect("shell: it takes the place of its pin", now, ["a tune - Obsidian" if title == "Obsidian" else title for title in before] + ["Something else"])
    expect("shell: without coming in as a new one", (desk.grownOf("a tune - Obsidian"), desk.grownOf("Something else") < 1), (1.0, True))
    desk.quit("a tune - Obsidian")
    desk.quit("Something else")
    wait(500)
    expect("shell: and the pin is back after it", [button["title"] for button in value(desk.barPlaces())], before)
    desk.change("motion", "normal")

    for look in ("axis", "keys", "index"):
        doing = f"pings in look {look}"
        desk.setLook(look)
        desk.tell("Photoshop", "active", True)
        wait(400)
        expect(f"shell: no pings to begin with in {look}", value(desk.pings()), [])
        desk.toast("Discord", "")
        desk.toast("Something", "u4x")
        desk.toast("Discord", "")
        desk.toast("Photoshop", "")          # in front, so you see it
        desk.tell("Spotify", "flashing", True)
        desk.tell("u7", "title", "(12) Firefox")
        wait(300)
        shown = value(desk.pings())
        expect(f"shell: numbers and a dot in {look}", sorted(map(str, shown)), ["12", "2", "dot"])
        desk.tell("Discord", "active", True)
        desk.tell("Discord", "active", False)
        desk.tell("Spotify", "flashing", False)
        desk.tell("u7", "title", "Firefox")
        desk.tell("Photoshop", "active", False)
        wait(300)
        expect(f"shell: gone once you looked in {look}", value(desk.pings()), [])

    doing = "the frame test"
    desk.testFrames()
    wait(33000)
    said = json.loads(desk.framesSaid() or "[]")
    expect("shell: the frame test measures everything", (len(said), all(way["moves"] > 3 and way["pictures"] > 0 for way in said), desk.openPanel()), (7, True, ""))
    expect("shell: and leaves the settings alone", (desk.setting("rise"), desk.setting("phone"), desk.setting("allMonitors")), ("full", True, True))

    doing = "a narrow second screen"
    expect("shell: what does not fit there opens on the main screen", (desk.toggleOnNarrow("quick"), desk.toggleOnNarrow("settings")), (720, 1920))
    wait(500)

    doing = "right-clicking a switch"

    def right_click(panel: str, words: str) -> None:
        at = value(desk.word(panel, words))
        if at is None:
            problems.append(f"shell: there is no {words} in {panel}")
            return
        QTest.mouseClick(view, Qt.MouseButton.RightButton, Qt.KeyboardModifier.NoModifier, at.toPoint() - QPoint(0, 34 if panel == "quick" else 0))
        wait(200)
        if not desk.has("NMenu"):
            problems.append(f"shell: a right-click on {words} in {panel} opens no menu")
            return
        choice = value(desk.middle("NMenu"))
        QTest.mouseClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, choice.toPoint())
        wait(500)

    for look, panel in (("axis", "start"), ("console", "start"), ("keys", "start"), ("index", "start"), ("axis", "quick"), ("keys", "quick")):
        desk.setLook(look)
        wait()
        # Keys has short names, and a fader that is called MIC too
        short = look == "keys" and panel == "start"
        for word, page in ({"QUIET": "quick", "BLUE": "network"} if short else {"Do not disturb": "quick", "Microphone": "sound"}).items():
            desk.toggle(panel)
            wait(700)
            right_click(panel, word)
            expect(f"shell: {word} in {panel}, {look}, leads to its settings", (desk.openPanel(), desk.settingsAt()), ("settings", page))
            desk.toggle("settings")
            wait(400)

    doing = "middle-clicking an app"
    desk.setLook("axis")
    wait()

    def middle_click(title: str) -> None:
        at = next(QPoint(int(button["x"]), int(button["y"])) for button in value(desk.barPlaces()) if button["title"] == title)
        QTest.mouseClick(view, Qt.MouseButton.MiddleButton, Qt.KeyboardModifier.NoModifier, at)
        wait(200)

    middle_click("Firefox")
    said = value(desk.done())
    expect("shell: the middle button opens another", ("new Firefox" in said, any(line.startswith("CLOSEALL") for line in said)), (True, False))
    desk.change("middleCloses", True)
    middle_click("Firefox")
    expect("shell: or closes it, if you want that", any(line.startswith("CLOSEALL") for line in value(desk.done())), True)
    desk.change("middleCloses", False)

    doing = "looks in four parts"
    choices = value(desk.lookChoices())
    expect("shell: only taskbars, clocks and trays that differ", {name: len(keys) for name, keys in choices.items()}, {"bars": 8, "clocks": 8, "trays": 3})
    before = value(desk.lookParts())
    desk.chooseLook("look", "keys")
    wait(400)
    expect("shell: another Start leaves the rest alone", value(desk.lookParts()), {**before, "start": "keys"})
    for number in range(8):
        parts = {"barLook": choices["bars"][number], "clockLook": choices["clocks"][(number + 3) % 8], "trayLook": choices["trays"][number % 3]}
        doing = f"the parts {parts}"
        for part, key in parts.items():
            desk.chooseLook(part, key)
        wait(300)
        now = value(desk.lookParts())
        expect("shell: every part is what you chose", (now["start"], now["bar"], now["clock"], now["tray"]), ("keys", *parts.values()))
        for panel in ("start", "tray", "quick", "calendar"):
            desk.toggle(panel)
            wait(300)
            desk.toggle(panel)
            wait(200)

    doing = "clicking fast"
    desk.setLook("axis")
    wait()

    def hammer(at, times: int) -> None:
        """Double clicks right after each other, as Windows would report fast clicking."""
        for _ in range(times):
            QTest.mouseDClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, at)
            wait(40)

    def times(line: str) -> int:
        return value(desk.done()).count(line)

    desk.toggle("start")
    wait(600)
    before = times("open D:/Downloads")
    hammer(value(desk.word("start", "Downloads")).toPoint(), 4)
    expect("shell: eight clicks on Downloads open it once", times("open D:/Downloads") - before, 1)
    wait(1200)
    places = {button["title"]: QPoint(int(button["x"]), int(button["y"])) for button in value(desk.barPlaces())}
    hammer(places["Blender"], 3)
    expect("shell: six clicks on a pin start it once", times("start Blender"), 1)
    wait(800)
    before = times("activate Blender")
    hammer(places["Blender"], 3)
    expect("shell: once it runs, every click counts", times("activate Blender") - before, 6)
    button = value(desk.middle("StartMark")).toPoint()
    for clicks, wanted in ((1, "start"), (1, ""), (2, ""), (1, "start"), (3, "")):
        for _ in range(clicks):
            QTest.mouseClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, button)
            wait(50)
        expect("shell: every click on Start counts", desk.openPanel(), wanted)
    wait(500)

    doing = "starting an app"
    desk.setLook("axis")
    desk.remember("a6.lnk", "L")
    desk.toggle("start")
    wait(500)
    for letter in "steam":
        QTest.keyClick(view, letter)
    wait(200)
    press(Qt.Key.Key_Return)
    wait()
    expect("shell: an app starts in the background", any(line.startswith("open ") and line.endswith("Programs\\a6.lnk") for line in value(desk.done())), True)
    expect("shell: that is counted", list(json.loads(desk.saved("waku/win11_uses.json") or "{}")), ["a6"])

    for look in value(desk.looks()):
        doing = f"look {look}"
        desk.setLook(look)
        wait()
        desk.toggle("start")
        wait(500)
        expect(f"shell: Start opens in {look}", desk.openPanel(), "start")
        for key in (Qt.Key.Key_Right, Qt.Key.Key_Down, Qt.Key.Key_Tab):
            press(key)
        for letters in ("no", "12*8", "qqqq"):
            for letter in letters:
                QTest.keyClick(view, letter)
            wait(120)
            press(Qt.Key.Key_Down)
            press(Qt.Key.Key_Right)
            for _ in letters:
                QTest.keyClick(view, Qt.Key.Key_End)
                QTest.keyClick(view, Qt.Key.Key_Backspace)
        desk.toggle("start")
        wait()
        for centred in (True, False):
            doing = f"the player in look {look}"
            desk.align(centred)
            wait(400)
            if not desk.has("MusicChip"):
                break                       # the Windows look has no song on its taskbar
            desk.press("MusicChip")
            wait(500)
            off = desk.offCentre("music", "MusicChip")
            # It stays 12 px from the edge of the screen, so it may be a little to the left there
            if off is None or not -70 < off < 3:
                problems.append(f"shell: in {look} the player opens {off} px beside the song")
            desk.press("MusicChip")
            wait(400)
        for panel in ("quick", "calendar", "tray", "music", "looks"):
            doing = f"{panel} in look {look}"
            desk.toggle(panel)
            wait(300)
            expect(f"shell: {panel} opens in {look}", desk.openPanel(), panel)
            desk.toggle(panel)
            wait(200)

    doing = "the Windows key"
    desk.helperSays("start")
    wait()
    expect("shell: the Windows key opens Start", desk.openPanel(), "start")
    wait()
    desk.helperSays("start")
    wait()
    expect("shell: and closes it", desk.openPanel(), "")
    desk.helperSays("app 4")
    wait()
    expect("shell: Win+4 goes to the fourth app", desk.front(), "Discord")

    doing = "show desktop"
    desk.showDesktop()
    wait()
    expect("shell: the corner asks for the desktop", any(line.endswith("press D") for line in value(desk.done())), True)

    doing = "your own folders"
    places = {folder["text"]: folder for folder in value(desk.folders())}
    expect("shell: a folder that was moved", places["Downloads"]["path"], "D:/Downloads")
    desk.openFolder("Downloads")
    wait()
    expect("shell: it opens there", any("D:/Downloads" in line for line in value(desk.done())), True)
    desk.toggle("start")
    wait()
    desk.openFolder("Videos")
    wait()
    expect("shell: a folder that is gone leads to the settings", desk.openPanel(), "settings")
    desk.toggle("settings")
    wait()

    doing = "pinning from Start"
    desk.setLook("axis")
    wait()
    desk.pinToBar("Steam")
    wait(600)
    expect("shell: with nothing to nudge waku with, the bar draws the pin itself", "+Steam" in value(desk.barTitles()), True)
    desk.takeOffBar("Discord")
    wait(900)
    titles = value(desk.barTitles())
    expect("shell: waku takes the pin over", ("Steam" in titles, "+Steam" in titles), (True, False))
    expect("shell: the window it used is as it was", any("Discord" in name for name in value(desk.barPins())), False)
    desk.pinToBar("Steam")
    wait(600)
    expect("shell: and unpinning from Start takes it off", [t for t in value(desk.barTitles()) if "Steam" in t], [])
    expect("shell: nothing stays behind in the file", sorted(value(desk.barPins())), sorted(set(on_bar) - {"u4"}))

    doing = "pinning two at once"
    for name in ("Steam", "Notepad", "Notepad"):
        desk.pinToBar(name)
    wait(900)
    expect("shell: two apps pinned right after each other both stay", sorted(pin.get("title") for pin in json.loads(desk.saved("taskbar_pinned.json"))["pinned_apps"].values() if pin.get("title") in ("Steam", "Notepad")), ["Notepad", "Steam"])
    for name in ("Steam", "Notepad"):
        desk.pinToBar(name)
        wait(600)

    doing = "sharing with another device"
    wait(1500)
    pins = json.loads(desk.saved("win11_taskbar.json"))["pins"]
    away = next(pin for pin in pins if pin["id"] == "u2")
    ghost = {"id": "path:C:/ghost.exe", "shortcut": "", "entry": "Ghost"}
    # With a name, as an older version wrote it
    steam = {"name": "Steam", "id": "path:D:/Games/steam.exe", "shortcut": "D:/nowhere.lnk", "entry": "a6"}
    others = [pin for pin in pins if pin != away]
    desk.pull("win11_taskbar.json", json.dumps({"pins": [others[1], ghost, steam, others[0], *others[2:]]}))
    wait(4000)
    titles = [title.lstrip("+") for title in value(desk.barTitles())]
    expect("shell: a pin taken off elsewhere goes here", away["id"] in value(desk.barPins()), False)
    expect("shell: a pin from elsewhere comes, by the name it has here", ("Steam" in titles, "path:C:/Apps/a6.exe" in value(desk.barPins())), (True, True))
    expect("shell: one of an app that is not here does not", any("ghost" in title.lower() for title in titles), False)
    expect("shell: the order comes along", value(desk.barPins())[:3], [others[1]["id"], "path:C:/Apps/a6.exe", others[0]["id"]])
    expect("shell: and old names go", '"name"' in desk.saved("win11_taskbar.json"), False)
    desk.pinToBar("Steam")
    wait(2500)
    ids = [pin["id"] for pin in json.loads(desk.saved("win11_taskbar.json"))["pins"]]
    expect("shell: and what happens here goes back, with the other device's pin kept", ids, [pin["id"] for pin in (others[1], ghost, others[0], *others[2:])])

    shared = lambda: json.loads(desk.saved("win11_settings.json"))
    device = lambda: json.loads(desk.saved("DESK.json"))
    expect("shell: folders of this device are in its own file", ("folderHidden" in shared(), "folderPaths" in shared()), (True, False))
    desk.change("size", 1)
    desk.change("hours", "24")
    wait(500)
    expect("shell: sizes are for this device, hours for all", (device().get("size"), shared().get("size"), shared().get("hours"), device().get("hours")), (1, "big", "24", None))
    desk.pull("win11_settings.json", json.dumps({**shared(), "hours": "12", "size": -1}))
    wait(400)
    expect("shell: what git brings counts at once, and sizes stay your own", (desk.setting("hours"), desk.setting("size")), ("12", 1))
    desk.change("seconds", True)
    desk.pull("win11_settings.json", json.dumps({**shared(), "weekNumbers": True}))
    wait(600)
    expect("shell: a change on both sides at once", (shared().get("seconds"), shared().get("weekNumbers")), (True, True))
    text = desk.saved("win11_settings.json")
    desk.pull("win11_settings.json", text.replace('  "weekNumbers": true', conflict('  "weekNumbers": true\n', '  "weekNumbers": true,\n  "weekStart": 1\n').rstrip("\n")))
    wait(700)
    expect("shell: a conflict of git is solved", (desk.setting("weekStart"), "<<<" in desk.saved("win11_settings.json"), shared().get("weekStart")), (1, False, 1))
    desk.pull("win11_settings.json", "{ half a fi")
    wait(400)
    expect("shell: half a file changes nothing", desk.setting("weekStart"), 1)
    desk.change("weekStart", 0)
    wait(500)

    doing = "on a laptop"
    desk.battery({"percent": 62, "charging": False, "plugged": False, "seconds": 7800})
    desk.change("motion", "expressive")
    wait(400)
    desk.toggle("quick")
    wait(700)
    expect("shell: the battery says how long it lasts", desk.word("quick", "62%, 2 h 10 min left") is not None, True)
    expect("shell: and there are two more switches", [desk.word("quick", words) is not None for words in ("Balanced", "Airplane mode")], [True, True])
    desk.toggle("quick")
    wait(400)
    before = value(desk.radios())
    desk.tick("airplane")
    expect("shell: airplane mode", (value(desk.radios())["wifi"], value(desk.radios())["bluetooth"]), (False, False))
    desk.tick("airplane")
    expect("shell: and back to how it was", value(desk.radios()), before)
    desk.tick("power")
    expect("shell: the next power mode", value(desk.radios())["mode"], "Best performance")
    expect("shell: calmer on the battery", desk.setting("calm"), True)
    for percent, wanted in ((21, ""), (20, "20% battery left"), (19, "20% battery left"), (10, "10% battery left")):
        desk.battery({"percent": percent, "charging": False, "plugged": False, "seconds": 1500})
        wait(200)
        expect(f"shell: the warning at {percent}%", desk.notice(), wanted)
    desk.battery({"percent": 11, "charging": True, "plugged": True, "seconds": -1})
    wait(300)
    expect("shell: plugged in, the warning goes and everything moves again", (desk.notice(), desk.setting("calm")), ("", False))
    desk.battery(None)
    desk.helperSays("language nl Dutch (Netherlands)")
    wait(200)
    expect("shell: the language you type in", desk.part("TrayArea") is not None and says("NL"), True)
    desk.helperSays("language")
    wait(200)
    expect("shell: not with only one", says("NL"), False)
    desk.undo()
    expect("shell: back to the animations from before", desk.setting("motion") != "expressive", True)
    desk.helperSays("waku 1.2.0.0")
    expect("shell: a first waku is nothing to report", desk.notice(), "")

    doing = "a second screen"
    for times in range(3):
        desk.plug(True)
        wait(400)
        expect("shell: a bar on both screens", [(bar["screen"], bar["full"]) for bar in value(desk.bars())], [("DISPLAY1", True), ("DISPLAY2", False)])
        desk.toggleOn("start", 1)
        wait(500)
        expect("shell: Start on the second one", desk.openPanel(), "start")
        desk.lead()
        wait(400)
        expect("shell: the other becomes the main one", [(bar["screen"], bar["full"]) for bar in value(desk.bars())], [("DISPLAY1", False), ("DISPLAY2", True)])
        desk.follow()
        wait(300)
        desk.plug(False)
        wait(500)
        expect("shell: unplugged, with Start open there", (desk.openPanel(), len(value(desk.bars()))), ("", 1))
        desk.toggle("tray")
        wait(400)
        desk.toggle("tray")
        wait(300)

    doing = "taking settings back"
    for step in (0.2, 0.4, 0.8):
        desk.change("seeThrough", step)
    desk.setLook("deck")
    desk.undo()
    expect("shell: the look is one step, all four parts of it", value(desk.lookParts())["start"] != "deck" and value(desk.lookParts())["tray"] != "deck", True)
    desk.undo()
    expect("shell: a slider too", desk.setting("seeThrough"), 0.5)
    desk.undo()
    expect("shell: and further back", desk.setting("weekStart"), 1)
    desk.change("hours", "24")
    desk.setOwn("bar", True)
    desk.change("song", False)
    wait(500)
    expect("shell: a group for this device alone", (device().get("song"), shared().get("song")), (False, None))
    desk.setOwn("bar", False)
    wait(500)
    expect("shell: and back to the shared one", (desk.setting("song"), "song" in device()), (True, False))
    for name in ("size", "seconds", "weekNumbers", "weekStart"):
        desk.change(name, {"size": 0, "weekStart": -1}.get(name, False))
    wait(500)

    doing = "searching the web"
    import engine
    hosts = {"https://www.google.com/search?q=": "suggestqueries.google.com", "https://www.bing.com/search?q=": "www.bing.com", "https://duckduckgo.com/?q=": "duckduckgo.com"}

    def listen(ms: int) -> None:
        # In short steps: during one long wait the pretend engine, which is Python too, cannot answer.
        for _ in range(ms // 20):
            wait(20)
            time.sleep(0.001)

    def search(words: str, pause: int = 900) -> list[str]:
        """Types it in Start, and gives the names of what is found."""
        engine.asked.clear()
        if desk.openPanel() != "start":
            desk.toggle("start")
            wait(600)
        for letter in words:
            QTest.keyClick(view, letter)
        listen(pause)
        return [hit["name"] for hit in value(desk.hits())]

    def leave() -> None:
        desk.toggle("start")
        wait(500)

    for number, (address, host) in enumerate(hosts.items()):
        desk.change("web", address)
        names = search("ste" + "abc"[number])
        expect(f"shell: suggestions come from the engine you chose, {host}", [urlsplit(asked).hostname for asked in engine.asked], [host])
        expect("shell: and they are there", any("near me" in name for name in names), True)
        QTest.keyClick(view, Qt.Key.Key_Return, Qt.KeyboardModifier.ControlModifier)
        wait(500)
        expect("shell: Ctrl+Enter searches with it", value(desk.done())[-1], f"open {address}ste{'abc'[number]}")
    for look in value(desk.looks()):
        desk.setLook(look)
        names = search("st")
        hits = value(desk.hits())
        expect(f"shell: in {look} the web is always last", [hit["web"] for hit in hits], sorted(hit["web"] for hit in hits))
        expect(f"shell: in {look} there is something of both", (hits[0]["web"], hits[-1]["web"]), (False, True))
        for _ in hits:
            press(Qt.Key.Key_Down)
        press(Qt.Key.Key_Return)
        wait(300)
        expect(f"shell: in {look} the arrows reach the last one", value(desk.done())[-1].startswith("open https://duckduckgo.com/?q=st%20"), True)
        if desk.openPanel() == "start":
            leave()
    desk.setLook("deck")
    for mood in ("refused", "broken"):
        engine.mood["answer"] = mood
        expect(f"shell: an engine that says nonsense ({mood})", search("wor" + mood)[-1], f"Search DuckDuckGo for \u201cwor{mood}\u201d")
        leave()
    engine.mood["answer"] = "slow"
    before = search("stea", 250)
    listen(1200)
    after = [hit["name"] for hit in value(desk.hits())]
    expect("shell: late suggestions move nothing", (after[:len(before)], len(after) > len(before)), (before, True))
    leave()
    engine.mood["answer"] = "normal"
    search("ste me@home")
    expect("shell: nothing private is sent", [asked for asked in engine.asked if "home" in asked], [])
    leave()
    desk.change("webSuggest", False)
    expect("shell: without suggestions nothing is asked", (len(search("quiet")), engine.asked), (1, []))
    leave()
    desk.change("webSuggest", True)
    desk.change("findWeb", False)
    expect("shell: without the web nothing is asked either", (search("zzzz"), engine.asked), ([], []))
    leave()
    desk.change("findWeb", True)
    names = search("tax")
    expect("shell: files from the index, before the web", names[:3], ["Taxes 2025.pdf", "Taxes 2024.pdf", "tax letter.docx"])
    leave()
    search("tax", 200)
    press(Qt.Key.Key_Down)
    on = value(desk.chosen())
    listen(900)
    expect("shell: the one you are on stays when files come in", (value(desk.chosen()), on.startswith("tax ") or "Search" in on), (on, True))
    leave()
    expect("shell: an answer comes first", search("5 mi")[0], "8.04672 km")
    leave()
    desk.setLook("axis")
    wait()

    doing = "the colour of the wallpaper"
    before = value(desk.setting("wallAccent"))
    desk.change("accent", "wallpaper")
    wait()
    after = value(desk.setting("wallAccent"))
    expect("shell: the accent comes from the wallpaper", after != before and after.startswith("#"), True)

    doing = "the colour behind things"
    for harmony in ("same", "analogous", "square", "triadic", "split", "complementary", "neutral", "look", "nonsense"):
        desk.change("backing", harmony)
        wait(60)
    desk.change("backing", "same")

    doing = "the signs of the Start button"
    for mark in value(desk.marks()):
        desk.change("startMark", mark)
        wait(80)
        desk.toggle("start")
        wait(150)
        desk.toggle("start")
        wait(350)

    doing = "expressive animations"
    desk.change("motion", "expressive")
    for panel in ("start", "quick", "calendar", "music", "looks", "settings"):
        desk.toggle(panel)
        wait(700)
        for key in (Qt.Key.Key_Space, Qt.Key.Key_Space, Qt.Key.Key_Right):
            press(key)
        desk.toggle(panel)
        wait(400)

    doing = "the styles of the player"
    desk.toggle("music")
    wait()
    source = (PROJECT / "modules/qs/Data/Player.qml").read_text(encoding="utf-8")
    for style in re.findall(r'\{ key: "(\w+)", text:', source):
        doing = f"the player as {style}"
        desk.change("player", style)
        wait(500)
        for key in (Qt.Key.Key_Right, Qt.Key.Key_PageDown, Qt.Key.Key_Space, Qt.Key.Key_Space, Qt.Key.Key_PageUp):
            press(key)
            wait(300)
    desk.toggle("music")
    wait()

    doing = "extreme settings"
    for name, choice in {"size": 1, "textScale": 1.1, "seeThrough": 1, "motion": "off", "seconds": True, "hours": "12", "weekNumbers": True, "accent": "#ffc857"}.items():
        desk.change(name, choice)
    wait(500)
    expect("shell: changed settings are saved", json.loads(desk.saved("win11_settings.json") or "{}").get("hours"), "12")

    desk.toggle("settings")
    source = (PROJECT / "modules/qs/Prefs/SettingsFlyout.qml").read_text(encoding="utf-8")
    for page in re.findall(r'\{ key: "(\w+)", file:', source):
        doing = f"settings page {page}"
        desk.settingsPage(page)
        wait(250)
    desk.toggle("settings")
    wait()

    doing = "the wallpaper picker"
    before = desk.wallpaper()
    desk.pickWallpaper()
    wait(1500)
    for key in (Qt.Key.Key_Right, Qt.Key.Key_Down, Qt.Key.Key_Down, Qt.Key.Key_Up, Qt.Key.Key_Up, Qt.Key.Key_Home, Qt.Key.Key_Right):
        press(key)
    wait(400)
    press(Qt.Key.Key_Escape)
    wait(500)
    expect("shell: Escape leaves the wallpaper alone", desk.wallpaper(), before)
    desk.pickWallpaper()
    wait(1500)
    for letter in "lights":
        QTest.keyClick(view, letter)
    wait(500)
    press(Qt.Key.Key_Return)
    expect("shell: the picker is out of the way at once", desk.picker(), "behind")
    desk.pickWallpaper()
    wait(200)
    expect("shell: and can be opened again right then", desk.picker(), "front")
    press(Qt.Key.Key_Escape)
    wait(600)
    expect("shell: and closed", desk.picker(), "gone")
    expect("shell: Enter keeps the picture that was found", Path(desk.wallpaper()).name, "Northern_lights.jpg")
    desk.pickWallpaper()
    wait(1500)
    for letter in "neon":
        QTest.keyClick(view, letter)
    wait(500)
    press(Qt.Key.Key_Return)
    wait(2600)
    expect("shell: the picker goes by itself", desk.picker(), "gone")
    opened = [line for line in value(desk.done()) if line.startswith("engine -Open")]
    expect("shell: Enter hands a moving one to Wallpaper Engine", len(opened), 1)
    doing = "closing"
    qInstallMessageHandler(None)


def main() -> int:
    parts = {"lint": check_lint, "logic": check_logic, "scripts": check_scripts, "shell": check_shell}
    chosen = sys.argv[1:] or list(parts)
    # The shell needs an application with windows, so that one is made before any other
    if "shell" in chosen:
        import desk  # noqa: F401  (sets Qt up)
        from PySide6.QtGui import QGuiApplication
        app = QGuiApplication([])  # noqa: F841
    for name in chosen:
        print(name, flush=True)
        parts[name]()
    if problems:
        print(f"\n{len(problems)} wrong:")
        for problem in dict.fromkeys(problems):
            print("  " + problem)
        return 1
    print("\nAll good")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    code = main()
    sys.stdout.flush()
    os._exit(code)      # Qt takes its time to close a scene that is still moving
