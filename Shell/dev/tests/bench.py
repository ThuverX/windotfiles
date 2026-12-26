"""What the tests share: the shell on the pretend desktop of dev/desk.py, with hands to click and eyes to read the screen."""
import json
import os
import re
import sys
import unittest
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT / "dev"))

# Said by the system it runs on, not by the shell
NOISE = re.compile(r"propagateSizeHints|XDG_RUNTIME_DIR|QStandardPaths|libpng|font|Populating|dconf", re.I)


def conflict(ours: str, theirs: str) -> str:
    """Two versions of a file as git leaves them when it cannot merge."""
    return f"<<<<<<< HEAD\n{ours}=======\n{theirs}>>>>>>> laptop\n"


def plain(answer):
    return answer.toVariant() if hasattr(answer, "toVariant") else answer


def light(color) -> float:
    def part(value: float) -> float:
        return value / 12.92 if value <= 0.03928 else ((value + 0.055) / 1.055) ** 2.4
    return 0.2126 * part(color.redF()) + 0.7152 * part(color.greenF()) + 0.0722 * part(color.blueF())


def contrast(one, other) -> float:
    """1 for the same colour, 21 for black on white. Text needs 4.5 to be easy to read, icons and bars 3."""
    a, b = sorted((light(one), light(other)))
    return (b + 0.05) / (a + 0.05)


class ShellCase(unittest.TestCase):
    """Loads the shell once for all tests of a class. A test fails too when the shell complains while it runs."""

    @classmethod
    def setUpClass(cls) -> None:
        from desk import open_desk
        from PySide6.QtCore import qInstallMessageHandler
        from PySide6.QtGui import QGuiApplication

        cls.app = QGuiApplication.instance() or QGuiApplication([])
        cls.complaints = []
        qInstallMessageHandler(lambda kind, context, message: None if NOISE.search(message) else cls.complaints.append(message))
        cls.view = open_desk()
        cls.desk = cls.view.rootObject()
        problem = cls.desk.load()
        assert problem == "", problem
        cls.view.show()
        cls.wait(900)

    def setUp(self) -> None:
        self.complaints.clear()

    def tearDown(self) -> None:
        said = list(dict.fromkeys(self.complaints))
        self.assertEqual(said, [], "the shell complained")

    # ---- hands
    @staticmethod
    def wait(ms: int = 300) -> None:
        from PySide6.QtTest import QTest
        QTest.qWait(ms)

    def click(self, at, times: int = 1, button=None, pause: int = 0) -> None:
        """`times` in a row, as fast as Windows would report them."""
        from PySide6.QtCore import QPoint, Qt
        from PySide6.QtTest import QTest
        at = at if isinstance(at, QPoint) else at.toPoint()
        QTest.mouseMove(self.view, at - QPoint(7, 3))
        self.wait(15)
        QTest.mouseMove(self.view, at)
        self.wait(15)
        for _ in range(times):
            QTest.mouseClick(self.view, button or Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier, at)
            if pause:
                self.wait(pause)

    def key(self, *names: str) -> None:
        from PySide6.QtCore import Qt
        from PySide6.QtTest import QTest
        for name in names:
            QTest.keyClick(self.view, getattr(Qt.Key, "Key_" + name))

    # ---- eyes
    def word(self, panel: str, text: str):
        """Where these words are in a panel; fails when they are not there."""
        at = plain(self.desk.word(panel, text))
        self.assertIsNotNone(at, f"{text!r} is not in {panel}")
        return at

    def sensible(self) -> None:
        """No text shows what only a program should see."""
        odd = [text["text"] for text in plain(self.desk.texts("")) if re.search(r"\b(undefined|NaN|null|Infinity|\[object)", text["text"])]
        self.assertEqual(odd, [])

    def done(self, since: int = 0) -> list[str]:
        """What Windows was asked to do."""
        return plain(self.desk.done())[since:]

    def saved(self, name: str) -> dict:
        return json.loads(self.desk.saved(name) or "{}")


def main() -> None:
    result = unittest.main(exit=False).result
    sys.stderr.flush()
    os._exit(0 if result.wasSuccessful() else 1)      # Qt takes its time to close a scene that is still moving
