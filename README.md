# MEOWPC X VIctory for Intel Arc A750 / A580

**For Intel Arc A750 / A580 (8 GB).** An Xbox Series X|S compatibility layer for Windows, set up for 8 GB Intel Arc
cards, with one-click setup.

**No game files are included. You need your own dump of a game you own.**

## What's new in v2

v2 puts two projects together:

| From | What you get |
| --- | --- |
| [Larp On Arc](https://git.gtahub.st/ArcVI/larp-on-arc) ver17 by Arc VI | The engine: runs without `SV_Barycentrics`, which A-series cards lack, shares command allocators, skips waits the card doesn't need, and works around Intel shader compiler hangs |
| MEOWPC X VIctory v1 | The easy part: checked downloads from Microsoft and Intel, drag and drop, remembered game path, shaders built before you play |
| New in v2 | Starting settings for 8 GB cards, a shader builder that makes its own list and fits itself to your memory and processor, and saves that survive updates |

On the same PC, v1 ran at 3-9 fps in the world. v2 ran at about **14 fps** (median of a 9-minute session, up to 22).

## Download

Get the zip from **[Releases](../../releases/latest)**. No compiling needed.

## How to use

1. Unzip it to a new folder with no spaces in the path, for example `C:\MEOWPC`.
2. Run **`SETUP.cmd`**. It downloads the Microsoft and Intel DLLs from their official sites (Agility SDK 1.620.2,
   DXC 1.9, XeSS 2.1.1) and checks each one's SHA-256.
3. Drag your `game_scarlett_master.exe` onto **`PREBUILD.cmd`**. The game opens once, **stays black**, and closes by
   itself. Then the shaders are built. This takes about 25 minutes on a Ryzen 7 5700X, and only needs doing once.
4. Run **`PLAY.cmd`**. Click the window if it waits at the start screen.

Optional: leave **`PREBUILD-ALL.cmd`** running while you're away. It builds every shader the game lists, so new places
freeze less. It can take 2 hours or more, and carries on where it stopped.

In the game: **F10** settings, **F9** performance overlay, **F7** first person, **Alt+Enter** full screen.

### Coming from v1?

Use a new folder. v2 is a different engine, so shaders are built again, and v1 saves aren't moved over. v1.0.1 stays
on the Releases page.

## What to expect

Tested on an Arc A750 8 GB, Ryzen 7 5700X, 32 GB RAM, Windows 11 and Intel driver 32.0.101.9175, with the Series S
profile, ray tracing off and the settings below:

- **About 14 fps** (median of 9 minutes in the opening of the game). Lighter scenes reach 18-22 fps. Busy ones
  (over 10,000 draws a frame) dropped to 1-8 fps.
- **Expect freezes.** The picture can stop for up to a minute in a new place while missing shaders are built. Give it
  time before closing it. Places you have already visited are smoother.
- The picture is soft: it renders at 640x368 and XeSS scales it to 1080p.
- The Intel driver refuses about 1-2% of the shaders, so some objects can be missing, flicker or look wrong.
- It uses several GB of disk space for shaders.

Longer play was not tested. `SETUP.cmd` and the game were tested; `PREBUILD.cmd`'s automatic first step (listing the
shaders) was not tested to the end. If it gets stuck, run `PLAY.cmd` once, wait a few minutes, close the game and run
`PREBUILD.cmd` again. The A580, A770, B570 and B580 are supported by the engine but were
not tested here.

## Settings

[`settings-arc-8gb.ini`](settings-arc-8gb.ini) is copied in the first time you start, and never replaces settings you
already have. Change anything with **F10**:

| If you want | Change |
| --- | --- |
| A sharper picture | Upscaler mode: performance, or balanced |
| Better textures (12 GB cards and up) | Texture detail: full |
| Ray tracing | Run `set MEOWPC_RT=1` in a command window, then `PLAY.cmd` from it |

Settings, saves and shaders are in `%LOCALAPPDATA%\MEOWPC`. Delete that folder to remove everything.

For the best speed, use the Windows **High performance** power plan and close browsers and overlays.

## Problems

- **Black screen:** it is building shaders. Run `PREBUILD.cmd` first.
- **Crash or freeze:** open an [issue](../../issues) with your card, your driver version and the newest file from the
  `logs` folder. Check the log for anything private first.

## Build from source

```powershell
cargo build --release --locked -p larp
```

Put `larp.exe` from `target\release` and the folder `target\shader-replace` beside the launchers, then run `SETUP.cmd`.
The engine's own documentation is in [README-larp-on-arc.md](README-larp-on-arc.md). The v1 source is at the `v1.0.1`
tag.

## License and credits

GPL-3.0-or-later, like everything it is made from. Most of the work here is other people's:

- **[Larp On Arc](https://git.gtahub.st/ArcVI/larp-on-arc)** by Arc VI (lezmox, Lima Stanier and others): the engine and
  nearly all of the Intel Arc work and speed.
- **[LarpCity `larp`](https://github.com/larpcity/larp)** and its contributors, which Larp On Arc is built on.
- **VIctory** by Marvisak and its contributors, which they all come from.
- **[MRSEEO/VIctory-Intel-Arc](https://github.com/MRSEEO/VIctory-Intel-Arc)**: the Arc A580 port and the launcher v1 came from.
- MEOWPC: the setup, launchers, shader builder and 8 GB settings.

This is an unofficial build. Please don't report its problems to LarpCity or Arc VI. Not affiliated with Microsoft,
Intel or any game publisher.
