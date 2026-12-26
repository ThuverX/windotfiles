"""Things that go away while you use them: headphones, the network, Bluetooth, a song, a battery, a screen.

    python dev/tests/test_devices.py
"""
from bench import ShellCase, main, plain

NO_SOUND = {"available": False, "volume": 0, "muted": False, "devices": [], "defaultDevice": ""}
NO_SONG = {"available": False, "title": "", "artist": "", "album": "", "sourceName": "", "thumbnailUrl": "", "playing": False, "position": 0, "duration": 0,
           "canNext": False, "canPrevious": False, "canPlayPause": False}
OFFLINE = {"kind": "none", "ssid": "", "signalPercent": 0, "networks": []}
WIRED = {"kind": "ethernet", "ssid": "", "signalPercent": 0, "networks": []}
NO_WIFI = {**OFFLINE, "wifiAvailable": False, "wifiEnabled": False, "vpnConnections": []}
NO_BLUETOOTH = {"available": False, "radioOn": False, "devices": [], "connectedCount": 0, "connectedNames": []}


class Devices(ShellCase):
    def lose(self, service: str, values: dict, times: int = 1) -> None:
        """Gone and back again, `times` times, with whatever is open."""
        for _ in range(times):
            self.desk.become(service, values)
            self.wait(60)
            self.sensible()
            self.desk.restore(service)
            self.wait(60)

    def everywhere(self, service: str, *states: dict) -> None:
        """Loses it in every look with Start open, and with each panel and page that shows it."""
        for look in plain(self.desk.looks()):
            with self.subTest(look=look):
                self.desk.setLook(look)
                for panel in ("start", "quick", "music"):
                    self.desk.toggle(panel)
                    self.wait(350)
                    for state in states:
                        self.lose(service, state)
                    self.desk.toggle(panel)
                    self.wait(150)
                self.assertEqual(list(dict.fromkeys(self.complaints)), [])
                self.complaints.clear()
        self.desk.setLook("axis")
        self.desk.toggle("settings")
        for page in ("sound", "network", "power", "system", "look"):
            with self.subTest(page=page):
                self.desk.settingsPage(page)
                self.wait(200)
                for state in states:
                    self.lose(service, state, 3)
                self.assertEqual(list(dict.fromkeys(self.complaints)), [])
                self.complaints.clear()
        self.desk.toggle("settings")

    def test_sound(self) -> None:
        self.everywhere("AudioOutput", NO_SOUND)

    def test_microphone(self) -> None:
        self.everywhere("AudioInput", NO_SOUND)

    def test_network(self) -> None:
        self.everywhere("Network", OFFLINE, WIRED, NO_WIFI)

    def test_bluetooth(self) -> None:
        self.everywhere("Bluetooth", NO_BLUETOOTH)

    def test_song(self) -> None:
        self.everywhere("Media", NO_SONG, {"duration": 0, "position": 500}, {"title": "\n", "artist": ""})

    def test_song_in_every_player(self) -> None:
        for style in plain(self.desk.players()):
            with self.subTest(style=style):
                self.desk.change("player", style)
                self.desk.toggle("music")
                self.wait(400)
                self.lose("Media", NO_SONG, 4)
                self.desk.toggle("music")
                self.wait(200)
                self.assertEqual(list(dict.fromkeys(self.complaints)), [])

    def test_app_stops_playing_while_its_volume_shows(self) -> None:
        self.desk.toggle("settings")
        self.desk.settingsPage("sound")
        self.wait(300)
        self.lose("AudioStreams", {"values": []}, 5)
        self.desk.toggle("settings")

    def test_volume_keys_without_sound(self) -> None:
        self.desk.become("AudioOutput", NO_SOUND)
        for line in ("volume 1", "volume -1", "volume 0", "volume 1"):
            self.desk.helperSays(line)
            self.wait(60)
        self.assertEqual(plain(self.desk.level())["now"], "volume")
        self.desk.restore("AudioOutput")

    def test_helper_that_crashes(self) -> None:
        self.wait(9500)                             # it has to have been up for a while
        self.desk.helperSays("using microphone Discord")
        self.desk.crashHelper()
        self.assertFalse(self.desk.helperRuns())
        self.assertEqual([list(plain(names)) for names in plain(self.desk.inUse())], [[], []], "nobody knows now")
        self.wait(1800)
        self.assertTrue(self.desk.helperRuns(), "it comes back")
        self.desk.crashHelper()
        self.wait(1800)
        self.assertFalse(self.desk.helperRuns(), "but not over and over")

    def test_battery(self) -> None:
        self.desk.toggle("quick")
        for state in ({"percent": 50, "charging": False, "plugged": False, "seconds": 3000}, None) * 4:
            self.desk.battery(state)
            self.wait(80)
        self.desk.toggle("quick")

    def test_screen_with_every_panel_on_it(self) -> None:
        for panel in ("start", "quick", "calendar", "tray", "music", "settings"):
            with self.subTest(panel=panel):
                self.desk.plug(True)
                self.wait(300)
                self.desk.toggleOn(panel, 1)
                self.wait(300)
                self.desk.plug(False)
                self.wait(300)
                self.assertEqual(len(plain(self.desk.bars())), 1)
                self.desk.closeAll()
                self.wait(200)
                self.desk.toggle(panel)
                self.wait(300)
                self.assertEqual(self.desk.openPanel(), panel, "it still opens on the screen that is left")
                self.desk.closeAll()
                self.wait(200)
        for screen in (True, False):
            self.desk.plug(True)
            self.wait(200)
            self.desk.powerMenuOn(1)
            self.wait(400)
            self.desk.plug(False)
            self.wait(300)
            self.desk.hidePowerMenu()
            self.wait(200)


if __name__ == "__main__":
    main()
