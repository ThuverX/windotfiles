"""How long the shell takes to start and to open its panels.

    python dev/speed.py          on a normal PC
    python dev/speed.py odd      with 350 apps and a lot of everything

Prints milliseconds of work until the first picture of a panel: the first time it opens and later on. This
computer draws without a graphics card, so compare the numbers with each other, not with a real PC.
"""
import statistics
import sys
import time

import desk as desk_module
from PySide6.QtGui import QGuiApplication
from PySide6.QtTest import QTest

PANELS = ("quick", "calendar", "tray", "music", "looks", "settings")


def main() -> int:
    app = QGuiApplication([])  # noqa: F841
    began = time.perf_counter()
    view = desk_module.open_desk()
    desk = view.rootObject()
    desk.drawPlainly()
    if len(sys.argv) > 1:
        desk.world(sys.argv[1])
    problem = desk.load()
    if problem:
        print(problem)
        return 1
    print(f"starting the shell {(time.perf_counter() - began) * 1000:5.0f} ms")
    view.show()
    QTest.qWait(1500)

    def open_and_close(name: str) -> tuple[float, float]:
        """The work in the click itself, and up to and including the first picture."""
        start = time.perf_counter()
        desk.toggle(name)
        clicked = time.perf_counter()
        view.grabWindow()
        drawn = time.perf_counter()
        QTest.qWait(450)
        desk.toggle(name)
        QTest.qWait(450)
        return (clicked - start) * 1000, (drawn - start) * 1000

    def measure(label: str, name: str) -> None:
        first = open_and_close(name)
        later = [open_and_close(name) for _ in range(3)]
        click, shown = (statistics.median(run[i] for run in later) for i in (0, 1))
        print(f"{label:18} first {first[0]:5.0f} / {first[1]:5.0f} ms   later {click:5.0f} / {shown:5.0f} ms")

    print("                   work in the click / until drawn")
    looks = desk.looks()
    for look in looks.toVariant() if hasattr(looks, "toVariant") else looks:
        start = time.perf_counter()
        desk.setLook(look)
        change = (time.perf_counter() - start) * 1000
        QTest.qWait(500)
        measure(f"start, {look}", "start")
        print(f"{'':18} changing to this look {change:5.0f} ms")
        desk.toggle("start")
        QTest.qWait(500)
        typed = []
        for letter in "some pro":
            start = time.perf_counter()
            QTest.keyClick(view, letter)
            view.grabWindow()
            typed.append((time.perf_counter() - start) * 1000)
            QTest.qWait(60)
        print(f"{'':18} a typed letter {statistics.median(typed):5.0f} ms, at most {max(typed):5.0f} ms")
        desk.toggle("start")
        QTest.qWait(500)
    for name in PANELS:
        measure(name, name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
