<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/kade-dark.svg">
    <img src="assets/brand/kade.svg" alt="Kade" height="84">
  </picture>
</p>

<p align="center">
  A desktop shell for Windows 11: taskbar, Start menu, panels and settings in ten styles.<br>
  Built with QML on <a href="https://github.com/JanDeDobbeleer/waku">waku</a>.
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#configuration">Configuration</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#development">Development</a>
</p>

![The Kade desktop with the Start menu open](assets/readme/start.jpg)

Kade replaces the Windows taskbar and Start menu while it runs, and puts them back when it stops. Windows keep
behaving like normal windows; there is no tiling.

## Features

- **Ten styles.** Start, the taskbar, the clock, the tray, the media player and the shutdown menu can each use their own.
- **Search.** Apps, settings, folders and files first, web suggestions last. It also calculates, converts units and tells the time elsewhere.
- **Taskbar.** Window previews, notification badges, pinned apps you can drag, and a dot when an app uses the microphone or camera.
- **Media player.** Seven designs, with cover art, seeking and volume.
- **Wallpapers.** A full-screen picker for your pictures and, if installed, Wallpaper Engine.
- **Colors.** Dark and light mode follow Windows. The accent color can follow the wallpaper.
- **Phone.** Messages, photos and file sharing next to Start while a phone is connected through Phone Link.
- **Dependable.** Restarts by itself after a crash, and the last settings change can be undone.

| Settings | Light mode |
|---|---|
| ![Appearance settings](assets/readme/settings.jpg) | ![Start menu in light mode](assets/readme/light.jpg) |
| **Media player** | **Wallpaper picker** |
| ![Media player](assets/readme/music.jpg) | ![Wallpaper picker](assets/readme/wallpaper.jpg) |

<details>
<summary><b>All ten Start menu styles</b></summary>

| | | |
|---|---|---|
| ![Axis](assets/starts/axis.jpg)<br>Axis (default) | ![Windows](assets/starts/windows.jpg)<br>Windows | ![Drift](assets/starts/drift.jpg)<br>Drift |
| ![Deck](assets/starts/deck.jpg)<br>Deck | ![Console](assets/starts/console.jpg)<br>Console | ![Cover](assets/starts/cover.jpg)<br>Cover |
| ![Stream](assets/starts/stream.jpg)<br>Stream | ![Cross](assets/starts/cross.jpg)<br>Cross | ![Keys](assets/starts/keys.jpg)<br>Keys |
| ![Index](assets/starts/index.jpg)<br>Index | | |

</details>

## Installation

Requires Windows 11. Wallpaper Engine and Phone Link are optional.

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

This installs waku if it is missing (it asks first), starts Kade and sets it to start with Windows.

To try it without changing anything, get waku first and run `.\start.ps1 -Trial`. Kade then runs next to the
normal taskbar.

## Usage

| Command | |
|---|---|
| `.\start.ps1` | Start, or restart |
| `.\stop.ps1` | Stop, and restore the Windows taskbar |
| `.\reload.ps1` | Load changed files into the running shell |
| `.\start.ps1 -Autostart off` | Do not start with Windows |

If Windows blocks the scripts, put `powershell -ExecutionPolicy Bypass -File` in front, as in the installation.

| Action | |
|---|---|
| <kbd>Win</kbd> | Open Start; type to search |
| <kbd>Ctrl</kbd>+<kbd>Enter</kbd> in Start | Search the web directly |
| <kbd>Win</kbd>+<kbd>1</kbd> to <kbd>9</kbd> | Open an app on the taskbar |
| Right-click the taskbar | Settings and wallpaper |
| Right-click an app | Pin, close and more |
| Scroll on the sound icon | Change the volume |

Start also understands:

| Type | For |
|---|---|
| `12*8`, `5 mi`, `72 F` | Sums and unit conversion |
| `time in Tokyo` | The time elsewhere |
| `yt lofi` | YouTube; also `maps`, `img`, `w` (Wikipedia), `gh` (GitHub), `r` (Reddit) and `steam` |

## Configuration

Everything is in the settings: right-click the taskbar and choose **Appearance settings** or **Taskbar settings**.

Settings and pinned apps are saved in the `settings` folder, so they travel with this folder, for example in a
dotfiles repository. Changes from a `git pull` apply at once. Under **Settings, System** you choose what each
device keeps to itself, such as sizes on a laptop.

Kade writes its current colors to `%LOCALAPPDATA%\waku\win11_colors.json`, so other programs, such as a prompt, can match.

## Privacy

- Only what you type in Start goes online, to the search engine you chose, for suggestions. Sums, paths, web addresses and
  e-mail addresses are not sent. Turn it off under **Settings, Start and search, Search suggestions**.
- A small helper, built on your own PC from [`tools/helper`](tools/helper), handles the Windows and volume keys, crash
  recovery and the microphone and camera dot. It sees key presses to know when the Windows key is tapped alone, and
  stores none.
- The `settings` folder can contain the names of your apps, folders and devices. Check it before publishing.

## Troubleshooting

| Problem | Try |
|---|---|
| Something looks wrong | `logs\waku.log` shows errors |
| The Windows taskbar did not come back | Run `.\stop.ps1` |
| A setting made things worse | **Settings, System, Undo last change** |

## Development

```
shell.qml          Entry point
modules/qs/        The shell: Commons, Data and Widgets below; Taskbar, Start, Flyouts, Prefs and Looks on top
tools/             Scripts and the helper that talk to Windows
assets/            Fonts, shaders, pictures and the logo
dev/               A pretend desktop and the tests
```

Kade can run on a pretend desktop, without waku and on any system:

```powershell
pip install pyside6
python dev/desk.py              # run it; add a style, such as deck
python dev/check.py             # all tests, takes a while
python dev/check.py lint        # only the code check
python dev/shake.py normal 60   # click at random for a minute
```

On Linux without a screen, use `xvfb-run`. The unit tests in `dev/tests` can also run one by one.

## Credits

- [waku](https://github.com/JanDeDobbeleer/waku) by Jan De Dobbeleer runs the shell.
- The base widgets come from the Octalia port (MIT, see [`LICENSE-octalia`](LICENSE-octalia)), and the Windows Start logo from the start12 port (MIT).
- The typefaces are Archivo, Geist, Geist Mono, Figtree and Instrument Serif, fixed to one weight and renamed. Their
  licenses (OFL) are in [`assets/fonts`](assets/fonts).
