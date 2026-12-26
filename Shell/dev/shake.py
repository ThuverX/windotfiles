"""Clicks, drags, scrolls and types all over the shell at random, and reports what goes wrong.

    python dev/shake.py                    two minutes on a normal PC
    python dev/shake.py bare 300 7         five minutes on another PC (normal, bare, odd, small, portrait or laptop), seed 7

It says what was done just before each problem. With the same seed it does the same again.
"""
import random
import re
import sys
import time

import desk as desk_module  # noqa: F401  (sets Qt up)
from PySide6.QtCore import QPoint, QPointF, Qt, qInstallMessageHandler
from PySide6.QtGui import QGuiApplication, QWheelEvent
from PySide6.QtTest import QTest

NOISE = re.compile(r"propagateSizeHints|XDG_RUNTIME_DIR|QStandardPaths|libpng|font|Populating|dconf|occurs outside target|could not be read as|Cannot open: file:///nowhere", re.I)
PANELS = ("start", "quick", "calendar", "tray", "music", "settings")
MOTIONS = ("off", "normal", "expressive")


def memory() -> int:
    """What this program uses, in MB."""
    with open("/proc/self/status") as status:
        return int(re.search(r"VmRSS:\s+(\d+)", status.read()).group(1)) // 1024


def main() -> int:
    world = sys.argv[1] if len(sys.argv) > 1 else "normal"
    seconds = int(sys.argv[2]) if len(sys.argv) > 2 else 120
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    dice = random.Random(seed)
    app = QGuiApplication([])  # noqa: F841
    done: list[str] = []
    problems: dict[str, str] = {}

    def hear(kind, context, message) -> None:
        if not NOISE.search(message) and message not in problems:
            problems[message] = " > ".join(done[-6:])

    qInstallMessageHandler(hear)
    view = desk_module.open_desk()
    desk = view.rootObject()
    desk.drawPlainly()
    desk.world(world)
    problem = desk.load()
    if problem:
        print(problem)
        return 1
    view.show()
    QTest.qWait(800)
    size = desk.screenSize()
    looks = desk.looks()
    looks = looks.toVariant() if hasattr(looks, "toVariant") else looks
    menus = desk.powerMenus()
    menus = menus.toVariant() if hasattr(menus, "toVariant") else menus
    pages = ("look", "taskbar", "start", "quick", "clock", "sound", "network", "power", "wallpaper", "system")
    styles = ("cover", "card", "record", "cassette", "poster", "display", "compact")

    def spot() -> QPoint:
        # Often on the taskbar, because that is where most things are
        y = size.height() - 22 if dice.random() < 0.25 else dice.randrange(int(size.height()))
        return QPoint(dice.randrange(int(size.width())), int(y))

    def click(button=Qt.MouseButton.LeftButton) -> None:
        at = spot()
        done.append(f"{'right-' if button != Qt.MouseButton.LeftButton else ''}click {at.x()},{at.y()}")
        QTest.mouseMove(view, at)
        QTest.qWait(15)
        QTest.mouseClick(view, button, Qt.KeyboardModifier.NoModifier, at)

    def hammer() -> None:
        at = spot()
        done.append(f"fast clicks {at.x()},{at.y()}")
        for _ in range(dice.randrange(1, 4)):
            QTest.mouseDClick(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, at)
            QTest.qWait(dice.choice((0, 30, 90)))

    def drag() -> None:
        a, b = spot(), spot()
        done.append(f"drag {a.x()},{a.y()} to {b.x()},{b.y()}")
        QTest.mousePress(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, a)
        for step in range(1, 7):
            QTest.mouseMove(view, a + (b - a) * step / 6)
            QTest.qWait(12)
        QTest.mouseRelease(view, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, b)

    def scroll() -> None:
        at = QPointF(spot())
        turn = dice.choice((-120, 120))
        done.append(f"scroll {turn} at {at.x():.0f},{at.y():.0f}")
        QGuiApplication.sendEvent(view, QWheelEvent(at, at, QPoint(), QPoint(0, turn), Qt.MouseButton.NoButton, Qt.KeyboardModifier.NoModifier, Qt.ScrollPhase.NoScrollPhase, False))

    def key() -> None:
        name = dice.choice(("Left", "Right", "Up", "Down", "Tab", "Return", "Escape", "Backspace", "Space", "Home", "End", "PageUp", "PageDown"))
        done.append(name)
        QTest.keyClick(view, getattr(Qt.Key, "Key_" + name))

    def type_text() -> None:
        text = dice.choice(("no", "12*8", "zz", "wall", "a", "((", "2024-", "\\", "%"))
        done.append(f"type {text}")
        for letter in text:
            QTest.keyClick(view, letter)

    def panel() -> None:
        name = dice.choice(PANELS)
        done.append(f"open {name}")
        desk.toggle(name)

    def change() -> None:
        name, value = dice.choice((
            ("look", dice.choice(looks)), ("motion", dice.choice(MOTIONS)), ("theme", dice.choice(("system", "light", "dark"))), ("powerMenu", dice.choice(menus)), ("player", dice.choice(styles)), ("size", dice.choice((-1, 0, 1))),
            ("textScale", dice.choice((0.92, 1, 1.1))), ("backing", dice.choice(("same", "triadic", "look", "neutral"))), ("seconds", dice.random() < 0.5),
            ("weekNumbers", dice.random() < 0.5), ("panelGap", dice.random() < 0.5), ("recommended", dice.random() < 0.5), ("large", dice.random() < 0.5),
            ("phone", dice.random() < 0.7), ("clockRolls", dice.random() < 0.5), ("song", dice.random() < 0.5), ("quickSong", dice.random() < 0.5)))
        done.append(f"{name} = {value}")
        desk.change(name, value)

    choices = desk.lookChoices()
    choices = choices.toVariant() if hasattr(choices, "toVariant") else choices

    def part() -> None:
        which, keys = dice.choice((("barLook", choices["bars"]), ("clockLook", choices["clocks"]), ("trayLook", choices["trays"]), ("look", looks)))
        key = dice.choice(keys)
        done.append(f"{which} = {key}")
        desk.chooseLook(which, key)

    def page() -> None:
        name = dice.choice(pages)
        done.append(f"page {name}")
        desk.settingsPage(name)

    def picker() -> None:
        done.append("wallpaper picker")
        desk.pickWallpaper()

    acts = [click] * 10 + [lambda: click(Qt.MouseButton.RightButton)] * 3 + [hammer] * 4 + [drag] * 4 + [scroll] * 3 + [key] * 6 + [type_text] * 2 + [panel] * 6 + [change] * 2 + [part] * 2 + [page] * 2 + [picker]
    end = time.time() + seconds
    before = memory()
    count = 0
    while time.time() < end:
        dice.choice(acts)()
        QTest.qWait(dice.choice((5, 20, 60, 250)))
        for name in desk.tooLarge().toVariant() if hasattr(desk.tooLarge(), "toVariant") else desk.tooLarge():
            problems.setdefault(f"larger than the screen: {name}", " > ".join(done[-6:]))
        count += 1
    qInstallMessageHandler(None)
    print(f"{world}, seed {seed}: {count} things done, memory {before} to {memory()} MB")
    for message, story in problems.items():
        print(f"  {message}\n    after {story}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
