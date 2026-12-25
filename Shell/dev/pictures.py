"""Draws the pictures to choose a look from again, after a look changed.

    python dev/pictures.py                  on Windows
    python dev/pictures.py icons.ttf        elsewhere, with a font that has the icons of Segoe Fluent Icons

It writes assets/starts, assets/bars and assets/trays. The clocks need none: the settings draw those live.
"""
import sys
from pathlib import Path

import desk as desk_module
from PySide6.QtCore import QRect, Qt
from PySide6.QtGui import QFont, QFontDatabase, QGuiApplication, QImage, QPainter
from PySide6.QtTest import QTest

ASSETS = desk_module.PROJECT / "assets"


def main() -> int:
    app = QGuiApplication([])  # noqa: F841
    if len(sys.argv) > 1:
        families = QFontDatabase.applicationFontFamilies(QFontDatabase.addApplicationFont(sys.argv[1]))
        QFont.insertSubstitution("Segoe Fluent Icons", families[0])
    view = desk_module.open_desk()
    desk = view.rootObject()
    problem = desk.load()
    if problem:
        print(problem)
        return 1
    view.show()
    QTest.qWait(1500)
    desk.change("phone", False)

    def value(answer):
        return answer.toVariant() if hasattr(answer, "toVariant") else answer

    def picture(panel: str) -> tuple[QImage, QRect]:
        """The screen with that panel open, and where the panel is."""
        desk.toggle(panel)
        QTest.qWait(1300)
        image, place = view.grabWindow(), desk.panelRect(panel).toRect()
        desk.toggle(panel)
        QTest.qWait(500)
        return image, place

    def save(image: QImage, folder: str, name: str, width: int) -> None:
        path = ASSETS / folder / f"{name}.jpg"
        path.parent.mkdir(exist_ok=True)
        image.scaledToWidth(width, Qt.TransformationMode.SmoothTransformation).save(str(path), "jpg", 88)
        print(path.relative_to(ASSETS.parent))

    choices = value(desk.lookChoices())
    for look in value(desk.looks()):
        desk.setLook(look)
        QTest.qWait(500)
        image, place = picture("start")
        # The panel with some room around it, as 16 to 9; of a very wide one the left part
        height = place.height() + 40
        width = height * 16 // 9
        left = max(0, min(1920 - width, place.x() - 20 if place.width() > width else place.center().x() - width // 2))
        save(image.copy(QRect(left, max(0, min(1080 - height, place.y() - 20)), width, height)), "starts", look, 480)

    desk.setLook("axis")
    for bar in choices["bars"]:
        desk.chooseLook("barLook", bar)
        QTest.qWait(700)
        start = value(desk.middle("StartMark")).toPoint()
        save(view.grabWindow().copy(QRect(max(0, start.x() - 60), 1080 - 84, 640, 84)), "bars", bar, 740)

    desk.setLook("axis")
    for tray in choices["trays"]:
        desk.chooseLook("trayLook", tray)
        QTest.qWait(300)
        hidden, at = picture("tray")
        quick, beside = picture("quick")
        # Both panels next to each other, on the wallpaper between them
        out = QImage(720, 405, QImage.Format.Format_RGB32)
        painter = QPainter(out)
        painter.drawImage(0, 0, quick.copy(QRect(1920 - 720, 1036 - 405, 720, 405)))
        painter.drawImage(0, 0, hidden.copy(QRect(at.center().x() - 160, 1036 - 405, 320, 405)))
        painter.drawImage(330, 0, quick.copy(QRect(beside.x() - 10, beside.y() - 10, 390, 405)))
        painter.end()
        save(out, "trays", tray, 480)
    return 0


if __name__ == "__main__":
    sys.exit(main())
