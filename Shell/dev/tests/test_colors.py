"""Whether you can read everything: on any wallpaper, with any accent colour, in every look.

    python dev/tests/test_colors.py
"""
import tempfile
from pathlib import Path

from bench import ShellCase, contrast, main, plain

LARGE = 2.9       # what large text, icons and bars need
READABLE = 4.5    # what text needs


class Colors(ShellCase):
    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        from PySide6.QtGui import QColor, QImage
        cls.folder = tempfile.TemporaryDirectory()
        cls.walls = {}
        for name, shades in {"white": ["#ffffff"], "black": ["#000000"], "yellow": ["#ffff00"], "stripes": ["#ffffff", "#000000"]}.items():
            picture = QImage(480, 270, QImage.Format.Format_RGB32)
            for x in range(480):
                for y in range(270):
                    picture.setPixelColor(x, y, QColor(shades[x // 6 % len(shades)]))
            cls.walls[name] = str(Path(cls.folder.name, name + ".png"))
            picture.save(cls.walls[name])

    @staticmethod
    def clear(text: dict, behind) -> tuple:
        """The contrast of words on this colour, that colour, and what the words come down to on it."""
        from PySide6.QtGui import QColor
        ink = text["color"]
        cover = ink.alphaF() * text["seen"]
        shown = QColor.fromRgbF(*(min(1, getattr(ink, part)() * cover + getattr(behind, part)() * (1 - cover)) for part in ("redF", "greenF", "blueF")))
        return contrast(shown, behind), behind, shown

    def hard_to_read(self, panel: str) -> list:
        """What is written in a panel, with less contrast to what is right beside it than it needs."""
        screen = self.view.grabWindow()
        found = []
        for text in plain(self.desk.texts(panel)):
            y = int(text["y"] + text["height"] / 2)
            # Icons swing when you point at them, so for those there is a second place to look
            places = [x for x in (int(text["x"]) - gap for gap in ((5, 9) if text["icon"] else (2,))) if 0 <= x < screen.width()]
            # The next headings of Axis are dim on purpose
            if text["seen"] < 0.5 or text["text"] in ("all", "code") or not places or not 0 <= y < screen.height():
                continue
            tries = [self.clear(text, screen.pixelColor(x, y)) for x in places]
            clear, behind, shown = max(tries, key=lambda found: found[0])
            if clear < LARGE:
                found.append((round(clear, 1), text["text"][:24], behind.name(), shown.name()))
        return sorted(found)

    def colors(self) -> dict:
        """As they are without the wallpaper shining through."""
        from PySide6.QtGui import QColor
        return {name: QColor(QColor(shade).rgb()) for name, shade in plain(self.desk.colors()).items()}

    def tearDown(self) -> None:
        self.desk.closeAll()
        self.desk.hidePowerMenu()
        self.desk.become("ControlCenter", {"darkMode": True})
        self.wait(500)
        super().tearDown()

    def test_every_wallpaper(self) -> None:
        self.wallpapers()

    def test_every_wallpaper_in_light_mode(self) -> None:
        self.desk.become("ControlCenter", {"darkMode": False})
        self.wallpapers()

    def test_players_and_shutdown_menus(self) -> None:
        for dark in (True, False):
            self.desk.become("ControlCenter", {"darkMode": dark})
            for wall, path in self.walls.items():
                self.desk.become("Wallpapers", {"current": path})
                for look in ("axis", "console", "cross"):
                    self.desk.setLook(look)
                    for style in plain(self.desk.players()):
                        with self.subTest(dark=dark, wall=wall, look=look, player=style):
                            self.desk.change("player", style)
                            self.desk.toggle("music")
                            self.wait(450)
                            found = self.hard_to_read("music")
                            self.desk.toggle("music")
                            self.wait(200)
                            self.assertEqual(found, [])
                    if look != "axis":
                        continue
                    for style in plain(self.desk.powerMenus()):
                        with self.subTest(dark=dark, wall=wall, menu=style):
                            self.desk.change("powerMenu", style)
                            self.desk.powerMenu(True)
                            self.wait(900)
                            found = self.hard_to_read("power")
                            self.key("Left")
                            self.wait(350)
                            found += self.hard_to_read("power")
                            self.desk.hidePowerMenu()
                            self.wait(350)
                            self.assertEqual(found, [])

    def test_wallpaper_picker(self) -> None:
        for dark in (True, False):
            for wall, path in self.walls.items():
                with self.subTest(dark=dark, wall=wall):
                    self.desk.become("ControlCenter", {"darkMode": dark})
                    self.desk.become("Wallpapers", {"current": path})
                    self.desk.pickWallpaper()
                    self.wait(2000)
                    found = self.hard_to_read("wallpaper")
                    self.key("Escape", "Escape")
                    self.wait(900)
                    self.assertEqual(found, [])

    def test_volume_popup(self) -> None:
        for dark in (True, False):
            for wall, path in self.walls.items():
                for look in plain(self.desk.looks()):
                    with self.subTest(dark=dark, wall=wall, look=look):
                        self.desk.become("ControlCenter", {"darkMode": dark})
                        self.desk.become("Wallpapers", {"current": path})
                        self.desk.setLook(look)
                        self.desk.helperSays("volume 1")
                        self.wait(500)
                        self.assertEqual(self.hard_to_read("level"), [])
        self.wait(2200)

    def wallpapers(self) -> None:
        for wall, path in self.walls.items():
            self.desk.become("Wallpapers", {"current": path})
            for look in plain(self.desk.looks()):
                self.desk.setLook(look)
                for panel in ("start", "quick", "calendar", "settings"):
                    with self.subTest(wall=wall, look=look, panel=panel):
                        self.desk.toggle(panel)
                        self.wait(450)
                        found = self.hard_to_read(panel)
                        self.desk.toggle(panel)
                        self.wait(120)
                        self.assertEqual(found, [])

    def test_accents(self) -> None:
        """Those of Windows can be anything; a wallpaper can come up with anything too."""
        self.desk.setLook("axis")
        for dark in (True, False):
            self.desk.become("ControlCenter", {"darkMode": dark})
            self.accents(dark)

    def accents(self, dark: bool) -> None:
        from PySide6.QtGui import QColor
        shades = ["#000000", "#ffffff", "#808080", "#0000ff", "#ffff00", "#2b0000", "#00ff00", "#ff00ff"]
        shades += [QColor.fromHslF(hue / 12, 0.9, light / 10).name() for hue in range(12) for light in range(1, 10)]
        for way in ("chosen", "windows"):
            if way == "windows":
                self.desk.change("accent", "windows")
            for shade in shades:
                with self.subTest(dark=dark, way=way, shade=shade):
                    if way == "windows":
                        self.desk.windowsAccent(shade)
                    else:
                        self.desk.change("accent", shade)
                    now = self.colors()
                    self.assertGreaterEqual(contrast(now["accent"], now["ink"]), READABLE)
                    self.assertGreaterEqual(contrast(now["accent"], now["menu"]), LARGE)
        self.desk.change("accent", "look")

    def test_every_look_is_readable_by_itself(self) -> None:
        for dark in (True, False):
            self.desk.become("ControlCenter", {"darkMode": dark})
            for look in plain(self.desk.looks()):
                with self.subTest(dark=dark, look=look):
                    self.desk.setLook(look)
                    now = self.colors()
                    self.assertGreaterEqual(contrast(now["accent"], now["ink"]), READABLE)
                    self.assertGreaterEqual(contrast(now["accent"], now["menu"]), LARGE)


if __name__ == "__main__":
    main()
