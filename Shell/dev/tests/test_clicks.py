"""Clicking and pressing faster than anybody should: it opens once, closes once, and nothing is left hanging.

    python dev/tests/test_clicks.py
"""
import random

from bench import ShellCase, main, plain

FAREWELL = 1200    # the longest a menu to shut down takes to go


class Clicks(ShellCase):
    def tearDown(self) -> None:
        self.desk.hidePowerMenu()
        self.desk.closeAll()
        self.wait(500)
        super().tearDown()

    def menu(self) -> dict:
        return plain(self.desk.powerMenu(False))

    def test_shutdown_menus_do_it_once(self) -> None:
        for style in plain(self.desk.powerMenus()):
            if style == "menu":
                continue                        # at the button; see below
            with self.subTest(style=style):
                self.desk.change("powerMenu", style)
                self.wait(100)
                self.desk.powerMenu(True)
                self.wait(700)
                since = len(self.done())
                while self.menu()["current"] != 4:
                    self.key("Right")
                self.key(*["Return"] * 8)
                self.wait(FAREWELL)
                self.assertEqual([line for line in self.done(since) if line.startswith("ACTION")], ["ACTION shutdown"])
                self.assertFalse(self.menu()["visible"])

    def test_shutdown_menus_do_nothing_by_accident(self) -> None:
        for style in plain(self.desk.powerMenus()):
            with self.subTest(style=style):
                self.desk.change("powerMenu", style)
                self.wait(100)
                since = len(self.done())
                self.desk.powerMenu(True)
                self.key("Return", "Return")
                self.wait(600)
                self.key("Return")                  # nothing is chosen yet
                self.wait(100)
                self.key("Right", "Escape", "Return")
                self.wait(500)
                self.assertEqual(self.done(since), [])
                self.assertFalse(self.menu()["visible"])

    def test_shutdown_menu_opening_and_closing_all_the_time(self) -> None:
        for style in plain(self.desk.powerMenus()):
            with self.subTest(style=style):
                self.desk.change("powerMenu", style)
                for pause in (0, 20, 60, 150, 20, 0):
                    self.desk.powerMenu(True)
                    self.wait(pause)
                    self.desk.hidePowerMenu()
                    self.wait(pause)
                self.wait(500)
                self.assertFalse(self.menu()["visible"])
                self.desk.powerMenu(True)
                self.wait(600)
                self.assertTrue(self.menu()["visible"])
                self.desk.hidePowerMenu()
                self.wait(300)

    def test_another_style_while_the_menu_is_open(self) -> None:
        self.desk.powerMenu(True)
        for style in plain(self.desk.powerMenus()) * 2:
            self.desk.change("powerMenu", style)
            self.wait(40)
        self.assertTrue(self.menu()["visible"])

    def test_settings_tabs_and_pages(self) -> None:
        self.desk.toggle("settings")
        self.wait(500)
        dice = random.Random(4)
        tabs = ("General", "Start menu", "Taskbar", "Clock", "Tray", "Media player", "Shutdown")
        for _ in range(60):
            page = dice.choice(("look", "look", "wallpaper", "taskbar", "start", "quick", "clock", "sound", "network", "power", "system"))
            self.desk.settingsPage(page)
            if page == "look":
                self.wait(20)
                place = plain(self.desk.word("settings", dice.choice(tabs)))
                if place:
                    self.click(place, 2)
            self.wait(dice.choice((0, 10, 40)))
        self.assertEqual(self.desk.openPanel(), "settings")

    def test_panels_over_each_other(self) -> None:
        panels = ("start", "quick", "calendar", "tray", "music", "settings")
        dice = random.Random(9)
        for pause in (0, 15, 50):
            for _ in range(40):
                self.desk.toggle(dice.choice(panels))
                self.wait(pause)
        self.desk.closeAll()
        self.wait(600)
        self.assertEqual(plain(self.desk.shown()), [], "nothing stays on the screen")

    def test_volume_keys_held_down(self) -> None:
        for step, end in ((1, 100), (-1, 0)):
            for _ in range(70):
                self.desk.helperSays(f"volume {step}")
            self.wait(100)
            self.assertEqual(plain(self.desk.level())["volume"], end)
        self.desk.restore("AudioOutput")
        self.wait(2400)
        self.assertEqual(plain(self.desk.level())["now"], "")

    def test_volume_popup_leaves_panels_alone(self) -> None:
        for panel in ("start", "quick", "calendar"):
            self.desk.toggle(panel)
            self.wait(400)
            self.desk.helperSays("volume 1")
            self.wait(300)
            self.assertEqual(self.desk.openPanel(), panel)
            self.desk.toggle(panel)
            self.wait(300)

    def test_looks_changing_all_the_time(self) -> None:
        looks = plain(self.desk.looks())
        for panel in ("start", "settings", "quick"):
            self.desk.toggle(panel)
            for look in looks * 2:
                self.desk.setLook(look)
                self.wait(25)
            self.desk.closeAll()
            self.wait(200)
        self.desk.setLook("axis")


if __name__ == "__main__":
    main()
