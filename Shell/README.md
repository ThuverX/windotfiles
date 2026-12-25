# win11

A taskbar, Start menu and panels for Windows 11, running on [waku](https://github.com/JanDeDobbeleer/waku).
Dark, no tiling, ten looks. The base widgets come from the Octalia port.

## Install

    powershell -ExecutionPolicy Bypass -File .\setup.ps1

This gets waku if it is not there yet, starts the shell and has it start with Windows. Wallpaper Engine is optional.

| | |
|---|---|
| `.\start.ps1` | starts it; the Windows taskbar is hidden while it runs |
| `.\start.ps1 -Trial` | next to the normal taskbar, changes nothing |
| `.\stop.ps1` | stops it and brings the Windows taskbar back |
| `.\reload.ps1` | loads changed files into the running shell |
| `.\reload.ps1 -Zip <path>` | installs a new version; settings stay |

If something looks wrong, see `logs\waku.log`.

## Using it

- **Start**: the Windows key. Type to search apps, settings, folders and files; the web is always last. Ctrl+Enter goes straight to the web.
- **Answers**: `12*8`, `5 mi`, `72 F`, `time in Tokyo`.
- **Sites**: `yt lofi` searches YouTube. Also `maps`, `img`, `w` (Wikipedia), `gh` (GitHub), `r` (Reddit) and `steam`.
- **Settings**: right-click the taskbar, Taskbar settings.
- **Pins**: right-click an app to pin it, drag to move it.
- **Taskbar**: Win+1 to Win+9 open its apps. Hover for previews, right-click for more, scroll on the sound icon for volume.
- **Looks**: Settings, Look. Start, the taskbar, the clock and the tray can each have their own.
- **Wallpaper**: right-click the taskbar, Change wallpaper.

## More than one device

Settings and pins are in `settings`, so they come along with this folder. Settings, System says what each device keeps to itself.
A `git pull` counts at once, also while the shell runs.

The files in `settings` can name your apps, folders and devices. Look at them before you make this public.

## What goes online

Only what you type in Start, to the search engine you chose, for suggestions. Not sums, paths, addresses or e-mail addresses.
Settings, Start and search, Suggestions turns it off.

`tools/helper` is a small program that `start.ps1` builds on your PC, for the Windows key and for starting again after a crash.
It sees keys go by to know when the Windows key is tapped alone, and keeps none of them.

## Changing it

`python dev/desk.py` runs the shell on a pretend desktop and `python dev/check.py` tests it. Both need `pip install pyside6`.

## Licences

Octalia is MIT, see `LICENSE-octalia`. The Windows Start logo is from the start12 port (MIT). The typefaces are Archivo, Geist,
Geist Mono, Figtree and Instrument Serif, fixed to one weight and renamed; their licences (OFL) are in `assets/fonts`.
